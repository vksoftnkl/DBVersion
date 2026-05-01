

UPDATE grid_details SET grid_sql = $$SELECT LEDGER.ledger_ename, CONCAT(SUM(STK.stock), ' ',UNIT.unit_desc)
FROM public.stocks STK
	 INNER JOIN public.acc_ledgers LEDGER ON LEDGER.ledger_code = STK.godown_id
     INNER JOIN public.units UNIT ON UNIT.unit_id = STK.unit_id
WHERE STK.acc_year = 'iacc_year' AND STK.item_id = iitem_id AND STK.unit_id = iunit_id AND
	  CASE WHEN icompany_id != 0 THEN STK.company_id = icompany_id ELSE STK.item_id = iitem_id END
GROUP BY LEDGER.ledger_ename, UNIT.unit_desc
HAVING SUM(STK.stock) != 0
ORDER BY LEDGER.ledger_ename;$$
WHERE grid_id = 703;

INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (80, $$Fiscal Year Maintenance$$, $$Yes$$);

INSERT INTO public.acc_ledgers(
	ledger_code, company_id, acc_group, ledger_short, ledger_ename, state_code, gst_type,
	ledger_tname, bill_balance, enable_sms, status, active_status, ledger_entry,
	tcs_applicable, state_name, itcoll_type, itcoll_exempted)
	VALUES (100161, 0, 18, $$TDS on Payment$$, $$TDS on Payment$$, '33', 'UnRegistered',
			$$TDS on Payment$$, false, false, true, true, false, false, $$Tamil Nadu$$, null, false);
			
INSERT INTO public.acc_ledgers(
	ledger_code, company_id, acc_group, ledger_short, ledger_ename, state_code, gst_type,
	ledger_tname, bill_balance, enable_sms, status, active_status, ledger_entry,
	tcs_applicable, state_name, itcoll_type, itcoll_exempted)
	VALUES (100162, 0, 11, $$TDS on Receipt$$, $$TDS on Receipt$$, '33', 'UnRegistered',
			$$TDS on Receipt$$, false, false, true, true, false, false, $$Tamil Nadu$$, null, false);			
			
ALTER TABLE public.acc_voucher_detail
    ADD COLUMN tds_amount numeric;			

ALTER TABLE public.item_master
    ADD COLUMN auto_break boolean DEFAULT false;
	
ALTER TABLE public.item_master
    ADD COLUMN auto_make boolean DEFAULT false;
    
ALTER TABLE public.stocks ALTER COLUMN stock SET NOT NULL;
ALTER TABLE public.delivery ALTER COLUMN item_qty SET NOT NULL;  

INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (111, 535, $$chkBreak$$, null, true, $$CheckBox Auto Break$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (111, 536, $$chkAutomake$$, null, true, $$CheckBox Auto Make$$, null);	   
	
DROP FUNCTION public.fthird_party_bills;

CREATE OR REPLACE FUNCTION public.fthird_party_bills(
	iflag integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	icity_id character varying DEFAULT NULL::character varying,
	iarea_id character varying DEFAULT NULL::character varying,
	icustomer_id integer DEFAULT NULL::integer,
	isalesman_id character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ibill_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml           XML;
DECLARE voucherslno    BIGINT;
DECLARE ivoucher_no    BIGINT;
DECLARE isale_category INTEGER;

BEGIN
	IF (iflag = 1) 	--select customers
	THEN
		OPEN icursor FOR
		SELECT DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, SECCUST.cust_id AS second_id, SECCUST.cust_ename AS second_name,
			   SECCUST.cust_eadd1 AS second_add1, SECCUST.cust_eadd2 AS second_add2
		 	FROM public.sales SAL
		    	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN LATERAL (
					 SELECT sale_cust_id, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = false AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
				 LEFT JOIN public.customers SECCUST ON SECCUST.cust_id = DSR.session_id
			WHERE SAL.acc_year = iacc_year AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END AND
				  CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
		 	GROUP BY DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, CUST.cust_id, CUST.cust_ename,
					 CUST.cust_eadd1, CUST.cust_eadd2, AREA.area_sort, CUST.sort_order,
					 SECCUST.cust_id, SECCUST.cust_ename, SECCUST.cust_eadd1, SECCUST.cust_eadd2
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --save bills
	THEN
		SELECT category_id INTO isale_category
			FROM public.sales_categories
			WHERE category_group = icompany_id AND category_status = 'Y'
			LIMIT 1;
			
		FOREACH ixml in array xpath('//BillsList', XMLPARSE(CONTENT ibill_xml))
		LOOP
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id)
				VALUES (ito_date, iacc_year, icompany_id, 5, voucherslno, ito_date::date,						
						(xpath('//bill_refno/text()', ixml))[1], ito_date,
						(xpath('//bill_refno/text()', ixml))[1],
						((xpath('//bill_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//customer_id/text()', ixml))[1]::text)::integer, true, true, iuser_id)
						RETURNING trans_id INTO ivoucher_no;
						
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, surcharge_amt, tender_amt, refund_amt, tcs_perc,
			 tcs_amt, salesman_id, session_id, gst_type, state_code)
			VALUES (ivoucher_no, iacc_year, icompany_id, ito_date, null,
					((xpath('//customer_id/text()', ixml))[1]::text)::integer, null,
					null, null, null, null, null, isale_category, 1, null,
					(xpath('//bill_refno/text()', ixml))[1], 'Third Party', 'Credit', 0, null,
			 		null,
			 		null, null, null,
			 		null, null, null, null, null,
			 		null, 0, 0, 0, 0, 0,
			 		0, 0, 0, 0, 0, 0,
			 		0, 0, 0, 0, ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 0,
			 		null, 0, 0, 0,
					null, null,
			 		null, null, false, false, true, iuser_id,
			 		null, null, 0, 0, 0, 0, 0, string_to_array(isalesman_id,',')::int[],
				   ((xpath('//session_id/text()', ixml))[1]::text)::integer, 'UnRegistered', '33');
						
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, ito_date,
						(xpath('//bill_refno/text()', ixml))[1], ito_date,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Cr',
					   100020, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, ito_date,
					   (xpath('//bill_refno/text()', ixml))[1], ito_date,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Dr',
					   ((xpath('//customer_id/text()', ixml))[1]::text)::integer, 100020,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, ito_date::date,
						(xpath('//bill_refno/text()', ixml))[1], '', 'R', 0, 'Cr',
						ivoucher_no, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
						ito_date::date, (xpath('//bill_refno/text()', ixml))[1],
						ito_date::date + (interval '1 day' * 1),
				 		((xpath('//bill_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, true,
						(xpath('//bill_refno/text()', ixml))[1], null, iuser_id, null);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--companys list
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true and comp_id IN (2) ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	----Existence of Payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = iuser_id AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete bill
	THEN
		DELETE FROM acc_vouchers WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM acc_pendings WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = iuser_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select customer
	THEN
		OPEN icursor FOR
		SELECT cust_id, cust_ename, cust_eadd1, cust_eadd2 FROM customers WHERE cust_id = iuser_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


DROP FUNCTION public.fsplit_stock;

CREATE OR REPLACE FUNCTION public.fsplit_stock(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	isplit_refno character varying DEFAULT NULL::character varying,
	isplit_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	igodown_id integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	ifrom_unit integer DEFAULT NULL::integer,
	ito_unit integer DEFAULT NULL::integer,
	isplit_qty numeric DEFAULT NULL::numeric,
	ioutput_qty numeric DEFAULT NULL::numeric,
	iconversion_factor numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor      REFCURSOR DEFAULT 'cursor';
DECLARE voucherslno  BIGINT;
DECLARE inputunit    INT;
DECLARE outputunit   INT;

DECLARE stkarray     BIGINT[];
DECLARE saleqty      NUMERIC DEFAULT 0;
DECLARE balanceqty   NUMERIC DEFAULT 0;
DECLARE temprow      RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
--		IF NOT EXISTS(SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
--		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 16);
			isplit_refno = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 16), '-', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 16, ivoucher_no, voucherslno, isplit_date::date,						
						isplit_refno, isplit_date, isplit_refno, 0, 100134, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
						
			SELECT CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
				INTO stkarray
				FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
					         max(stock_id ORDER BY stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND godown_id = igodown_id
						  		  AND item_id = iitem_id AND unit_id = ifrom_unit) STOCK;
								  
			IF (stkarray is null)
			THEN
				INSERT INTO public.stocks
					(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
					godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
					(SELECT ivoucher_no, iacc_year, isplit_date, icompany_id, 'Opn', null,
							igodown_id, iitem_id, ifrom_unit, 0, cost_price,  sales_pricea,
							max_price, sales_pricea FROM public.item_unit_rates WHERE item_id = iitem_id AND unit_id = ifrom_unit)
							RETURNING ARRAY[stock_id] INTO stkarray;
			END IF;
							
			saleqty = isplit_qty;
			balanceqty = 0;						
						
			FOR temprow IN
        		SELECT * FROM public.stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    		LOOP
				IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
				THEN
					balanceqty = saleqty;
					saleqty = 0;
				ELSE
					balanceqty = temprow.stock;
					saleqty = saleqty - temprow.stock;
				END IF;
					
				INSERT INTO public.split_stock(
					acc_year, voucher_no, company_id, split_date, split_refno, godown_id, item_id,
					from_unit, split_qty, conversion_factor, to_unit, output_qty, stock_id, cost_price,
					max_price, user_id, status)
					VALUES (iacc_year, ivoucher_no, icompany_id, isplit_date, isplit_refno, igodown_id,
							iitem_id, ifrom_unit, balanceqty, iconversion_factor, ito_unit, ioutput_qty,
							temprow.stock_id, temprow.cost_price, temprow.max_price, iuser_id, true);
				EXIT WHEN saleqty = 0;
			END LOOP;
			
			UPDATE public.stocks
				SET stock = (stock - SAL.item_qty)
				FROM (SELECT stock_id, SUM(split_qty) AS item_qty FROM split_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
				 	ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, isplit_refno,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -SD.split_qty, STK.cost_price, STK.cost_price,
			 		STK.pur_price_wot, STK.batch_no
			 		FROM split_stock SD
			 			 INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SD.stock_id
			 		WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no);
					
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
				(SELECT 
			 		ivoucher_no, iacc_year, isplit_date, icompany_id, split_id, isplit_refno,
			 		null, godown_id, item_id, to_unit, (split_qty*conversion_factor), (cost_price/conversion_factor)::DECIMAL(15,2),
			 		0, 0, 0, max_price, 0, null, null, null, null, null, null
			 		FROM split_stock
					WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);

			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, 
			 		isplit_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM split_stock STD
			 			 INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = STD.split_id
			 			 AND STK.voucher_no = STD.voucher_no
			 		WHERE STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no);													   
		--END IF;
													   
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
		IF (iregional)
		THEN
			CLOSE icursor;
		END IF;
			
														
	ELSIF (iflag = 4) --select unit of measure
	THEN 
		OPEN icursor FOR
		SELECT RATE.unit_id, UNIT.unit_desc
			FROM item_unit_rates RATE
				 INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
			WHERE RATE.item_id = ivoucher_no
			ORDER BY RATE.unit_slno DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--godowns
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM godowns WHERE godown_active = 'Y' AND split_stock = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--factor
	THEN		
		SELECT unit_slno INTO inputUnit  FROM item_unit_rates WHERE item_id = ivoucher_no AND unit_id = iuser_id;
		SELECT unit_slno INTO outputUnit FROM item_unit_rates WHERE item_id = ivoucher_no AND unit_id = icompany_id;
		isplit_qty := 1;

		IF (outputUnit > inputUnit)
		THEN
			FOR temprow IN
				SELECT child_conversion, 0 AS method FROM item_unit_rates WHERE item_id = ivoucher_no AND unit_slno BETWEEN inputUnit+1 AND outputUnit ORDER BY unit_slno ASC
			LOOP
				isplit_qty = isplit_qty * temprow.child_conversion;
			END LOOP;
			
			OPEN icursor FOR	
			SELECT isplit_qty AS split_qty;
			RETURN NEXT icursor;
		ELSE
			FOR temprow IN
				SELECT child_conversion, 1 AS method FROM item_unit_rates WHERE item_id = ivoucher_no AND unit_slno BETWEEN outputUnit+1 AND inputUnit ORDER BY unit_slno DESC
			LOOP
				isplit_qty = isplit_qty / temprow.child_conversion;
			END LOOP;
			
			OPEN icursor FOR
			SELECT isplit_qty AS split_qty;
			RETURN NEXT icursor;
		END IF;		

	ELSIF (iflag = 7)	--stock detail
	THEN
		OPEN icursor FOR
		SELECT SUM(stock) AS total_stock
			FROM stocks
			WHERE acc_year = iacc_year AND item_id = iitem_id AND unit_id = ifrom_unit AND company_id = icompany_id AND godown_id = igodown_id;
		RETURN NEXT icursor;
	END IF;

END;
$BODY$;


DROP FUNCTION public.fitem;

CREATE OR REPLACE FUNCTION public.fitem(
	iflag integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	iitem_comp_id integer DEFAULT NULL::integer,
	iitem_ename character varying DEFAULT NULL::character varying,
	iitem_tname character varying DEFAULT NULL::character varying,
	iitem_code character varying DEFAULT NULL::character varying,
	isupplier_id integer DEFAULT NULL::integer,
	iitem_group_id integer DEFAULT NULL::integer,
	iitem_category integer DEFAULT NULL::integer,
	iitem_section integer DEFAULT NULL::integer,
	ibatch_based boolean DEFAULT NULL::boolean,
	ibatch_config integer DEFAULT NULL::integer,
	iservice_item boolean DEFAULT NULL::boolean,
	iadd_cooly boolean DEFAULT NULL::boolean,
	iadd_freight boolean DEFAULT NULL::boolean,
	iitem_com_code character varying DEFAULT NULL::character varying,
	iproduct_image character varying DEFAULT NULL::character varying,
	iallow_purchase boolean DEFAULT NULL::boolean,
	iallow_sales boolean DEFAULT NULL::boolean,
	iallow_sales_return boolean DEFAULT NULL::boolean,
	iprice_list boolean DEFAULT NULL::boolean,
	iitem_retail_item boolean DEFAULT NULL::boolean,
	iallow_negative_stock boolean DEFAULT NULL::boolean,
	iallow_negative_so boolean DEFAULT NULL::boolean,
	idamagable_product boolean DEFAULT NULL::boolean,
	iexpiry_days integer DEFAULT NULL::integer,
	ihasoffer boolean DEFAULT NULL::boolean,
	iunitxml character varying DEFAULT NULL::character varying,
	ipricexml character varying DEFAULT NULL::character varying,
	ireorderxml character varying DEFAULT NULL::character varying,
	ibarcodexml character varying DEFAULT NULL::character varying,
	iitem_status boolean DEFAULT NULL::boolean,
	iallow_promo boolean DEFAULT NULL::boolean,
	iallow_loyalty boolean DEFAULT NULL::boolean,
	ishortage_qty numeric DEFAULT NULL::numeric,
	imin_saleqty numeric DEFAULT NULL::numeric,
	iweigh_scale boolean DEFAULT NULL::boolean,
	iproduct boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	iloyalty_pv numeric DEFAULT NULL::numeric,
	ifieldxml character varying DEFAULT NULL::character varying,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	itax_id integer DEFAULT NULL::integer,
	ibarcode_sticker boolean DEFAULT NULL::boolean,
	ipacking_item character varying DEFAULT NULL::character varying,
	icust_types character varying DEFAULT NULL::character varying,
	isort_order integer DEFAULT NULL::integer,
	iauto_make boolean DEFAULT NULL::boolean,
	iauto_break boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE tempxml			  XML;
DECLARE godownid          INTEGER;

DECLARE import_item_id    INTEGER;
DECLARE import_group_id   INTEGER;
DECLARE import_brand_id   INTEGER;
DECLARE import_unit_id    INTEGER;

DECLARE originalrec JSON;

BEGIN
	IF (iflag = 1)  --insert
	THEN               
		IF NOT EXISTS (SELECT 1 FROM item_master WHERE item_id = iitem_id)
		THEN
			INSERT INTO public.item_master
				(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make, auto_break)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[], iauto_make, iauto_break) RETURNING item_id INTO iitem_id;
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);						
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>2, ilog_keyno=>iitem_id) INTO originalrec;
		
			DELETE FROM public.item_reorders WHERE item_id = iitem_id;
			DELETE FROM public.ean_codes WHERE item_id = iitem_id;
			DELETE FROM public.item_qty_rates WHERE item_id = iitem_id;
			
			UPDATE public.item_master
				SET item_comp_id = iitem_comp_id, item_code = iitem_code, item_ename = iitem_ename, 
					item_tname = iitem_tname,  item_group_id = iitem_group_id, item_com_code = iitem_com_code, 
					item_category = iitem_category, batch_based = ibatch_based, add_cooly = iadd_cooly, 
					allow_sales = iallow_sales, allow_purchase = iallow_purchase, allow_sales_return = iallow_sales_return, 
					allow_negative_stock = iallow_negative_stock, item_retail_item = iitem_retail_item, 
					add_freight = iadd_freight, price_list = iprice_list, batch_config = ibatch_config,
					supplier_id = isupplier_id, expiry_days = iexpiry_days, product_image = iproduct_image, 
					item_section = iitem_section, service_item = iservice_item, damagable_product = idamagable_product, 
					allow_negative_so = iallow_negative_so, hasoffer = ihasoffer, item_status = iitem_status,
					allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, shortage_qty = ishortage_qty,
					min_saleqty = imin_saleqty, weigh_scale = iweigh_scale, product = iproduct,
					loyalty_pv = iloyalty_pv, inclusive_tax = iinclusive_tax, tax_id = itax_id, 
					barcode_sticker = ibarcode_sticker, packing_item = string_to_array(ipacking_item,',')::int[],
					modified_on = NOW(), sort_order = isort_order, cust_types = string_to_array(icust_types,',')::int[],
					auto_make = iauto_make, auto_break = iauto_break
				WHERE item_id = iitem_id;
				
			PERFORM faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
		END IF;			
		
		FOREACH tempXML in array xpath('//UnitList', XMLPARSE(CONTENT iunitxml))
		LOOP
			IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer)
			THEN
				INSERT INTO item_unit_rates(					
					unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit)					
					VALUES (((xpath('//unit_slno/text()', tempxml))[1]::text)::integer, iitem_id, ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
							((xpath('//godown_id/text()', tempxml))[1]::text)::integer, ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
							((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
							((xpath('//max_price/text()', tempxml))[1]::text)::numeric, ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
							((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric, ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
							((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric, (xpath('//profit_type/text()', tempxml))[1]::text,
							((xpath('//roundoff/text()', tempxml))[1]::text)::numeric, true,
						    ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean) RETURNING serial_id INTO iitem_group_id;
							
				PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>3, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
			ELSE
				SELECT faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer) INTO originalrec;
				
				--update unit id through out db
				IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer)
				THEN
					SELECT unit_id INTO iitem_group_id FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
					
					--UPDATE item_products SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE item_product_boms SET bom_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE bom_item_id = iitem_id AND bom_unit_id = iitem_group_id;
					--UPDATE item_reorders SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					UPDATE public.loyaltysch_gift SET gift_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE gift_item_id = iitem_id AND gift_unit_id = iitem_group_id;
					UPDATE public.loyaltysch_points SET lspt_unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE lspt_item_id = iitem_id AND lspt_unit_id = iitem_group_id;					
					UPDATE public.promotion_items SET promotion_uom = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE promotion_item = iitem_id AND promotion_uom = iitem_group_id;
					UPDATE public.promotion_offers SET ps_unit = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE ps_item = iitem_id AND ps_unit = iitem_group_id;
					UPDATE public.salesman_scheme_items SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE contract_items SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;

					--UPDATE physical_stock SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE production SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE production_consumption SET cons_mat_unit = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE cons_mat_id = iitem_id AND cons_mat_unit = iitem_group_id;
					--UPDATE delivery SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_order_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE purchase_return_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE quote_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sale_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sale_return_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE sales_order_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;					
					--UPDATE stock_transfer_details SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					--UPDATE stocks SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
				END IF;
				
				UPDATE public.item_unit_rates
					SET unit_slno       = ((xpath('//unit_slno/text()', tempxml))[1]::text)::integer,					
						unit_id         = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
						godown_id       = ((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
						cost_price      = ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						child_conversion= ((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
						sales_profita   = ((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric,
						sales_pricea    = ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
						sales_profitb   = ((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric,
						sales_priceb    = ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
						sales_profitc   = ((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric,
						sales_pricec    = ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
						max_price       = ((xpath('//max_price/text()', tempxml))[1]::text)::numeric,
						min_price       = ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
						disc_perc       = ((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
						disc_qty        = ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
						addl_cess       = ((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric,
						profit_type     = (xpath('//profit_type/text()', tempxml))[1]::text,
						roundoff        = ((xpath('//roundoff/text()', tempxml))[1]::text)::numeric,
						big_unit        = ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean
					WHERE
						serial_id       = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
						
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE item_id = iitem_id AND ibatch_config = 0 AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;						
						
					PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END IF;
		END LOOP;
		
		IF (ibarcodexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//BarcodeList', XMLPARSE(CONTENT ibarcodexml))
			LOOP
				INSERT INTO ean_codes 
					(item_id, ean_code, item_unit, status)
					VALUES (iitem_id, (xpath('//ean_code/text()', tempxml))[1],
							((xpath('//item_unit/text()', tempxml))[1]::text)::integer, true);
			END LOOP;
		END IF;

		IF (ireorderxml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//ReorderList', XMLPARSE(CONTENT ireorderxml))
			LOOP
				INSERT INTO	item_reorders
					(godown_id, unit_id, min_level, max_level, reorder_level, reorder_type, item_id, status)
					VALUES (((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
							((xpath('//unit_id/text()', tempxml))[1]::text)::integer, 
							((xpath('//min_level/text()', tempxml))[1]::text)::numeric,
							((xpath('//max_level/text()', tempxml))[1]::text)::numeric,
							((xpath('//reorder_level/text()', tempxml))[1]::text)::numeric,
							(xpath('//reorder_type/text()', tempxml))[1], iitem_id, true);
			END LOOP;
		END IF;
		
		IF (ipricexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//QtyList', XMLPARSE(CONTENT ipricexml))
			LOOP
				INSERT INTO item_qty_rates
					(item_id, start_qty, end_qty, sales_pricea, sales_priceb, sales_pricec, status)
					VALUES (iitem_id, ((xpath('//start_qty/text()', tempxml))[1]::text)::numeric,
							((xpath('//end_qty/text()', tempxml))[1]::text)::numeric, 
							((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric, true);
			END LOOP;
		END IF;
		
	OPEN icursor FOR
	SELECT iitem_id;
	RETURN NEXT icursor;

	ELSIF (iflag = 2)  --select Item
	THEN
		OPEN icursor FOR		
		SELECT
			ITEM.*,
			(SELECT sup_name FROM suppliers WHERE sup_id = ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM item_group_master WHERE item_group_id = ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM item_categories WHERE category_id = ITEM.item_category) AS brand_name,
			(SELECT section_name FROM item_sections WHERE section_id = ITEM.item_section) AS section_name,
			(SELECT CASE WHEN ITEM.packing_item IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(item_ename), ','), ',') END FROM item_master WHERE item_id = ANY(ITEM.packing_item)) AS packing_name,
			(SELECT CASE WHEN ITEM.cust_types IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(type_name), ','), ',') END FROM cust_types WHERE type_id = ANY(ITEM.cust_types)) AS type_name
			FROM
				item_master ITEM
			WHERE
				ITEM.item_id = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --unit detail
	THEN
		OPEN icursor FOR		
		SELECT IUR.*, concat(UNIT.unit_desc, case when UNIT.unit_weight > 0 then concat('-',UNIT.unit_weight) end) AS unit_desc, GDN.godown_name
			FROM
				item_unit_rates IUR
				INNER JOIN units UNIT ON UNIT.unit_id  = IUR.unit_id			
				INNER JOIN godowns GDN ON GDN.godown_id = IUR.godown_id
			WHERE
				IUR.item_id = iitem_id
			ORDER BY
				IUR.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)  --qtywise sellings
	THEN
		OPEN icursor FOR		
		SELECT * FROM item_qty_rates WHERE item_id = iitem_id ORDER BY serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 5)  --reorder level
	THEN
		OPEN icursor FOR		
		SELECT
			REORDER.*, UNIT.unit_desc, GDN.godown_name
			FROM
				item_reorders REORDER
				INNER JOIN units UNIT ON UNIT.unit_id=REORDER.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id=REORDER.godown_id
			WHERE
				REORDER.item_id=iitem_id
			ORDER BY
				REORDER.serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 6)  --select barcodes
	THEN
		OPEN icursor FOR
		SELECT
			EAN.*, UNIT.unit_desc
			FROM
				ean_codes EAN
				INNER JOIN units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE
				EAN.item_id = iitem_id
			ORDER BY
				EAN.ean_id;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --delete
	THEN		
		UPDATE item_master SET item_status = false WHERE item_id = iitem_id;
		UPDATE item_reorders SET status = false WHERE item_id = iitem_id;
		UPDATE ean_codes SET status = false WHERE item_id = iitem_id;
		UPDATE item_qty_rates SET status = false WHERE item_id = iitem_id;
		UPDATE item_unit_rates SET status = false WHERE item_id = iitem_id;		
		PERFORM faudit_log(iflag=>1, ilog_type=> 'Delete', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 8)  --update price list status
	THEN		
		UPDATE item_master
			SET price_list = CASE WHEN price_list = false THEN true ELSE false END,
				modified_on = NOW()
			WHERE item_id = iitem_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)  --update template
	THEN
		UPDATE item_master
			SET item_group_id = iitem_group_id, item_category = iitem_category, item_section = iitem_section,
				supplier_id = isupplier_id, sort_order = itax_id, batch_based = ibatch_based, 
				add_cooly = iadd_cooly, allow_sales = iallow_sales, allow_purchase = iallow_purchase, 
				allow_sales_return = iallow_sales_return, allow_negative_stock = iallow_negative_stock,
				item_retail_item = iitem_retail_item, add_freight = iadd_freight, price_list = iprice_list,
				batch_config = ibatch_config, allow_negative_so = iallow_negative_so, item_status = false,
				allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, inclusive_tax = iinclusive_tax,
				barcode_sticker = ibarcode_sticker, profit_type = iitem_ename, profit_roundoff = ishortage_qty
			WHERE item_id = iitem_id;
		DELETE FROM item_unit_rates WHERE item_id = iitem_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			 
	ELSIF (iflag = 10) --duplicate item name
	THEN
		OPEN icursor FOR
		--SELECT 1 FROM item_master WHERE regexp_replace(lower(item_ename), '[^a-zA-Z0-9]', '', 'g') = regexp_replace(lower(iitem_ename), '[^a-zA-Z0-9]', '', 'g') AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		SELECT 1 FROM item_master WHERE lower(item_ename) = lower(iitem_ename) AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 13)	--delete unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN
			DELETE FROM item_unit_rates WHERE item_id = iitem_id AND unit_id = iitem_comp_id;
			UPDATE item_unit_rates SET unit_slno = unit_slno - 1 WHERE item_id = iitem_id AND unit_slno > isupplier_id;
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT 2;
			RETURN NEXT icursor;
		END IF;

	ELSIF (iflag = 14)	--validate duplicate barcode
	THEN
		OPEN icursor FOR
		SELECT 1 FROM ean_codes WHERE lower(ean_code) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--bulk import
	THEN		
		iitem_group_id := (SELECT item_group_id FROM item_group_master WHERE item_group_name = (xpath('//item_group_name/text()', fieldXML))[1]::text);
		iitem_category := (SELECT category_id FROM item_categories WHERE category_name = (xpath('//item_brand_name/text()', fieldXML))[1]::text);
		iitem_section := (SELECT unit_id FROM units WHERE unit_desc = (xpath('//unit_of_measure/text()', fieldXML))[1]::text);
		itax_id := (SELECT tax_id FROM item_tax_master WHERE gst_rate = ((xpath('//tax_rate/text()', fieldXML))[i]::text)::numeric);
		

		IF (iitem_group_id is null) THEN
			INSERT INTO 
				item_group_master (item_group_name)
			VALUES 
				((xpath('//item_group_name/text()', fieldXML))[1]::text) RETURNING item_group_id INTO iitem_group_id;
		END IF;
		IF (iitem_category is null) THEN
			INSERT INTO 
				item_categories (category_name)
			VALUES 
				((xpath('//item_brand_name/text()', fieldXML))[1]::text) RETURNING category_id INTO iitem_category;
		END IF;
		IF (iitem_section is null) THEN
			INSERT INTO 
				units (unit_desc, decimal_count)
			VALUES 
				((xpath('//unit_of_measure/text()', fieldXML))[1]::text, 4) RETURNING unit_id INTO iitem_section;
		END IF;
		IF (itax_id is null) THEN
			SELECT COALESCE(max(tax_id),0)+1 INTO itax_id FROM item_tax_master;
			INSERT INTO 
				item_tax_master (tax_id, tax_name, gst_rate)
			VALUES 
				(itax_id, CONCAT('GST ', (xpath('//tax_rate/text()', fieldXML))[1]::text, '%'), ((xpath('//tax_rate/text()', fieldXML))[i]::text)::numeric) RETURNING tax_id INTO itax_id;
		END IF;
			
		INSERT INTO
			item_master
			(item_comp_id, item_code, item_ename, item_tname, item_group_id, tax_id, item_com_code, item_category, batch_config)
		VALUES
			(0, (xpath('//item_code/text()', fieldXML))[1]::text, (xpath('//item_ename/text()', fieldXML))[1]::text,
			(xpath('//item_tname/text()', fieldXML))[1]::text, iitem_group_id, itax_id, 
			(xpath('//hsn_code/text()', fieldXML))[1]::text, iitem_category, 0) RETURNING item_id INTO iitem_id;	

		INSERT INTO
			item_unit_rates 
			(item_id, item_unit, cost_rate, ws_rate, ret_rate, bulk_rate, mrp_rate, min_rate, child_conversion, godown_id, unit_slno)
		VALUES
			(iitem_id, iitem_section, ((xpath('//purchase_rate/text()', fieldXML))[i]::text)::numeric, ((xpath('//selling_rate/text()', fieldXML))[i]::text)::numeric,
			((xpath('//selling_rate1/text()', fieldXML))[i]::text)::numeric, ((xpath('//selling_rate2/text()', fieldXML))[i]::text)::numeric,
			((xpath('//mrp_rate/text()', fieldXML))[i]::text)::numeric, ((xpath('//min_rate/text()', fieldXML))[i]::text)::numeric, 
			((xpath('//conversion_qty/text()', fieldXML))[i]::text)::numeric, 1, 0);

		IF ((xpath('//barcode/text()', fieldXML))[1]::text != '') THEN
			INSERT INTO
				ean_codes(item_id, ean_code, item_unit)
			VALUES
				(iitem_id, (xpath('//barcode/text()', fieldXML))[1]::text, iitem_section);
		END IF;

		IF (((xpath('//stock/text()', fieldXML))[1]::text)::numeric != 0) THEN
			INSERT INTO
				stocks
				(godown, item_id, unit_id, stock, ws_rate, ret_rate, bulk_rate, cost_rate, mrp_rate, batch_no, expiry_date, 
				min_rate, recd_stock, comp_id)
			VALUES
				(1, iitem_id, iitem_section, 
				((xpath('//stock/text()', fieldXML))[1]::text)::numeric, ((xpath('//selling_rate/text()', fieldXML))[1]::text)::numeric, 
				((xpath('//selling_rate1/text()', fieldXML))[1]::text)::numeric, ((xpath('//selling_rate2/text()', fieldXML))[1]::text)::numeric, 
				((xpath('//purchase_rate/text()', fieldXML))[1]::text)::numeric, ((xpath('//mrp_rate/text()', fieldXML))[1]::text)::numeric, 
				(xpath('//batch_no/text()', fieldXML))[1]::text, 
				CASE WHEN (xpath('//expiry_date/text()', fieldXML))[1]::text   = 'NULL' THEN NULL ELSE ((xpath('//expiry_date/text()', fieldXML))[1]::text)::date END,
				((xpath('//min_rate/text()', fieldXML))[1]::text)::numeric, ((xpath('//stock/text()', fieldXML))[1]::text)::numeric, 1);
		END IF;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16) --template
	THEN
		OPEN icursor FOR
		SELECT 
			ITEM.*,
			(SELECT sup_name FROM suppliers WHERE sup_id=ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM item_group_master WHERE item_group_id=ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM item_categories WHERE category_id=ITEM.item_category) AS brand_name,
			(SELECT section_name FROM item_sections WHERE section_id=ITEM.item_section) AS section_name,
			(SELECT unit_desc FROM units WHERE unit_id=ITEM.sort_order) AS unit_desc
			FROM item_master ITEM
			WHERE ITEM.item_id = -1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--update unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN			
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT 2;
			RETURN NEXT icursor;					
		END IF;
		
	ELSIF (iflag = 18)	--get current stock
	THEN
		OPEN icursor FOR
		SELECT UNIT.unit_desc, SUM(STK.stock) AS stock
			FROM stocks STK
				 INNER JOIN units UNIT ON UNIT.unit_id = STK.unit_id
			WHERE STK.acc_year = iitem_code AND STK.item_id = iitem_id
			GROUP BY UNIT.unit_desc
			HAVING SUM(STK.stock) > 0
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--check duplicate search code
	THEN
		OPEN icursor FOR
		SELECT 1 FROM item_master WHERE lower(item_code) = lower(iitem_code) AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--company list
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys	WHERE is_active = true
		UNION ALL
		SELECT 0, 'All Company' FROM configs WHERE conf_id = 65 AND conf_value = 'No'
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --tax list
	THEN 		
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM item_tax_master WHERE status = true ORDER BY tax_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--save template
	THEN
		UPDATE public.configs SET conf_value = iitem_ename WHERE conf_id = 78;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23)	--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 78;
		RETURN NEXT icursor;		
		
	END IF;
		
END;
$BODY$;


DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	isale_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	isale_no integer DEFAULT NULL::integer,
	isale_cust_id integer DEFAULT NULL::integer,
	icust_name text DEFAULT NULL::text,
	icust_address text DEFAULT NULL::text,
	icust_place text DEFAULT NULL::text,
	icust_phone character varying DEFAULT NULL::character varying,
	icust_gstno character varying DEFAULT NULL::character varying,
	iso_id bigint DEFAULT NULL::bigint,
	iso_no bigint DEFAULT NULL::bigint,
	iso_date date DEFAULT NULL::date,
	isale_category integer DEFAULT NULL::integer,
	iprice_level integer DEFAULT NULL::integer,
	iuser_refno character varying DEFAULT NULL::character varying,
	iuser_date date DEFAULT NULL::date,
	ibill_refno character varying DEFAULT NULL::character varying,
	iorder_type character varying DEFAULT NULL::character varying,
	isale_type character varying DEFAULT NULL::character varying,
	idue_days integer DEFAULT NULL::integer,
	isalesman_id character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	idriver_id character varying DEFAULT NULL::character varying,
	isupervisor_id character varying DEFAULT NULL::character varying,
	ibroker_id character varying DEFAULT NULL::character varying,
	ivehicle_id character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	ivehicle_tripno integer DEFAULT NULL::integer,
	ienable_loading boolean DEFAULT NULL::boolean,
	ienable_unloading boolean DEFAULT NULL::boolean,
	ienable_freight boolean DEFAULT NULL::boolean,
	ienable_loyalty boolean DEFAULT NULL::boolean,
	ienable_promotion boolean DEFAULT NULL::boolean,
	ienable_commision boolean DEFAULT NULL::boolean,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	iitem_sch_disc numeric DEFAULT NULL::numeric,
	ibill_sch_disc numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_cooly numeric DEFAULT NULL::numeric,
	iitem_freight numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	ifree_disc_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ibill_amt numeric DEFAULT NULL::numeric,
	icredit_amount numeric DEFAULT NULL::numeric,
	isale_profit numeric DEFAULT NULL::numeric,
	idisc_brands character varying DEFAULT NULL::character varying,
	icash_amount numeric DEFAULT NULL::numeric,
	ibank_amount numeric DEFAULT NULL::numeric,
	ibank_account integer DEFAULT NULL::integer,
	ibill_del boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	ivoucherxml character varying DEFAULT NULL::character varying,
	isalesxml character varying DEFAULT NULL::character varying,
	itenderxml character varying DEFAULT NULL::character varying,
	irrnxml character varying DEFAULT NULL::character varying,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	iremarks character varying DEFAULT NULL::character varying,
	isurcharge_amt numeric DEFAULT NULL::numeric,
	isession_id bigint DEFAULT NULL::bigint,
	itender_amt numeric DEFAULT NULL::numeric,
	irefund_amt numeric DEFAULT NULL::numeric,
	itcs_perc numeric DEFAULT NULL::numeric,
	itcs_amt numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ipacked_by character varying DEFAULT NULL::character varying,
	iedit_remarks character varying DEFAULT NULL::character varying,
	iewb_detail character varying DEFAULT NULL::character varying,
	idoc_type character varying DEFAULT NULL::character varying,
	itmpcredit_detail character varying DEFAULT NULL::character varying,
	iagent_id integer DEFAULT NULL::integer,
	iagent_comm_amt numeric DEFAULT NULL::numeric)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml              XML;
DECLARE tenderxml         XML;
DECLARE voucherXML        XML;
DECLARE batchxml          XML;
DECLARE billnotype        CHARACTER VARYING;
DECLARE prefix            CHARACTER VARYING;
DECLARE voucherslno       BIGINT;
DECLARE chitno            INTEGER;
DECLARE idispatch_id      INTEGER;

DECLARE deltaken          BOOLEAN;
DECLARE otherstate        BOOLEAN;
DECLARE closeorder        BOOLEAN;
DECLARE mastercost        BOOLEAN;

DECLARE printcount        CHARACTER VARYING;
DECLARE saleid            BIGINT;
DECLARE tempstring        CHARACTER VARYING;

DECLARE stkarray          BIGINT[];
DECLARE avail_stock       NUMERIC DEFAULT 0;
DECLARE saleqty           NUMERIC DEFAULT 0;
DECLARE balanceqty        NUMERIC DEFAULT 0;
DECLARE temprow           RECORD;
DECLARE tempitemrow       RECORD;

DECLARE loyaltypv         NUMERIC DEFAULT 0;
DECLARE loyaltyamt        NUMERIC DEFAULT 0;
DECLARE loyarray          NUMERIC[];
DECLARE tmparray          NUMERIC[];

DECLARE inputUnitID       INTEGER;
DECLARE inputSlno         INTEGER;
DECLARE outputSlno        INTEGER;
DECLARE convFactor        NUMERIC;
DECLARE splitQty          NUMERIC;

DECLARE auditjson JSON;

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 32);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM public.users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'MM-dd-yy'), '/') END),
					invoice_no_type INTO prefix, billnotype
				FROM public.sales_categories
				WHERE category_id = isale_category;
			
			SELECT COALESCE(max(sale_no),0)+1 INTO isale_no
				FROM public.sales
				WHERE acc_year = iacc_year AND company_id = icompany_id AND sale_category = isale_category AND
					  CASE WHEN billnotype = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN billnotype = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN billnotype = 'User Wise' THEN user_id = iuser_id
						   ELSE sale_no > 0 END;

			ibill_refno = CONCAT(prefix, isale_no::text);
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id)
				VALUES (isale_date, iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
						ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, true, iuser_id,
						icounter, isession_id) RETURNING trans_id INTO ivoucher_no;
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO auditjson;
			
			SELECT session_id, del_chit_no, del_taken, array_to_string(print_count, ','),
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id
				INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id
				FROM public.sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			IF (tempstring = 'Mobile Order')
			THEN
				UPDATE public.web_order_detail
					SET completed = false
					FROM sale_details
					WHERE sale_details.acc_year = iacc_year AND web_order_detail.detail_id = sale_details.order_det_id AND
					      sale_details.status = true AND sale_details.voucher_no = ivoucher_no;						  
			ELSIF (tempstring = 'Sales Order')
			THEN
				UPDATE sales_order_details
					SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
						so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
					FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
					WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
					UPDATE sales_orders
						SET billed_date  = null,
							so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
							del_items_count = (sales_orders.items_count - SOD.items_count)
						FROM
							sales SAL
							INNER JOIN LATERAL(
								SELECT COUNT(*) AS items_count
									FROM sales_order_details
									WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = SAL.so_id
							) SOD ON true
						WHERE
							SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = SAL.so_id;
			/*ELSIF (tempstring = 'Quotation')
			THEN
				UPDATE quotations SET quote_completed = false WHERE acc_year = iacc_year AND voucher_no = SAL.so_id;
				*/
			END IF;

			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;						
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
					  
			UPDATE public.loyaltysch_tran_hdr
				SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
					ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = isale_date, bill_date = isale_date, bill_amount = ibill_amt,
					ledger_code = isale_cust_id, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		IF (ibill_refno = '') THEN
			RAISE EXCEPTION  'Bill No is Empty';
			RETURN;
		END IF;
		
		IF (isale_no = 0) THEN
			RAISE EXCEPTION  'Sale Categoey No is Zero';
			RETURN;
		END IF;
		
		IF (icredit_amount > 0)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks, narration)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date::date, ibill_refno, '', 'R', 0, 'Cr',
						ivoucher_no, isale_cust_id, isale_date::date, ibill_refno, isale_date::date + (interval '1 day' * idue_days),
				 		ibill_amt, icredit_amount, true, ibill_refno, isession_id, iuser_id, iremarks, itmpcredit_detail);
		END IF;
		
		--tender list
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv FROM public.loyaltysch_list WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0,
							-((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
							-(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2),
							0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						ls_points = ls_points - (((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2)
					WHERE ls_id = 1 AND ls_cust_id = isale_cust_id;
					
				loyaltypv := 0;
						
			ELSIF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 5)	--sales return redemption
			THEN
				FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, 5, isale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 	0, true, iremarks, true, iuser_id, isession_id, ibill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, icompany_id, ivoucher_no, isale_date, ibill_refno, isale_cust_id,
					   ((xpath('//tender_type/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						iuser_id, true, isession_id, icounter,
					   (xpath('//card_bank/text()', ixml))[1], (xpath('//card_no/text()', ixml))[1],
					   ((xpath('//card_expiry/text()', ixml))[1]::text)::date, (xpath('//card_payrefno/text()', ixml))[1]);
		END LOOP;
		
		ixml = XMLPARSE(CONTENT iewb_detail);
		
		INSERT INTO public.sales(
			voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			user_id, counter, remarks, surcharge_amt, session_id, tender_amt, refund_amt, tcs_perc, tcs_amt,
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type, cust_address,
			agent_id, agent_comm_amt)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date, isale_no, isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_freight, ienable_loyalty, ienable_promotion,
			 		ienable_commision, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
			 		ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
			 		icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ibill_amt, isale_profit,
			 		string_to_array(idisc_brands,',')::int[], icash_amount, ibank_amount, icredit_amount,
					ibank_account, CASE WHEN printcount is null THEN string_to_array('0,0,0', ',')::int[] ELSE string_to_array(printcount, ',')::int[] END,
			 		CASE WHEN chitno is null THEN 0 ELSE chitno END, deltaken, false, false, true, iuser_id,
			 		icounter, iremarks, isurcharge_amt, isession_id, itender_amt, irefund_amt, itcs_perc,
					itcs_amt, itotal_weight, idispatch_id, igst_type, istate_code,
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address,
				    iagent_id, iagent_comm_amt) RETURNING sale_id INTO saleid;
					
		INSERT INTO public.sales_tranlog(
			voucher_no, acc_year, company_id, sale_id, sale_date, bill_refno, gross_value, cgst_value, sgst_value,
			igst_value, cess_value, tcs_value, other_charge, discount, round_off, bill_value,
			bill_remarks, cust_id, cust_name, cust_addr1, cust_addr2, cust_addr3, cust_loc, cust_pin, cust_stcd,
			cust_gsttype, cust_gstin, cust_ecom_gstin, reverse_charge, igston_intra, supply_type, subsupply_type,
			doc_type, ewb_vehno, ewb_transmode, ewb_transid, ewb_transnam,
			ewb_distance, ewb_docno, ewb_docdate, ewb_vehtype, ewb_tratype, ship_trdnm, ship_addr1, ship_addr2,
			ship_addr3, ship_loc, ship_pin, ship_stcd, ship_gstin, dispatch_trdnm, dispatch_addr1, dispatch_addr2,
			dispatch_addr3, dispatch_loc, dispatch_pin, dispatch_stcd, status, user_id, voucher_type,
			ship_stnam, dispatch_stnam, cust_stnam)
			VALUES (ivoucher_no, iacc_year, icompany_id, saleid, isale_date, ibill_refno, igross_amt,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN otherstate = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END, icess_amt, itcs_amt,
					(iother_charge+iitem_cooly+iitem_freight), icash_disc_amt, iround_off, ibill_amt,
					iremarks, isale_cust_id, (xpath('//cust_name/text()', ixml))[1]::text,
					(xpath('//cust_addr1/text()', ixml))[1]::text, (xpath('//cust_addr2/text()', ixml))[1]::text,
					(xpath('//cust_addr3/text()', ixml))[1]::text, (xpath('//cust_loc/text()', ixml))[1]::text,
					((xpath('//cust_pin/text()', ixml))[1]::text)::integer, (xpath('//cust_stdcd/text()', ixml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', ixml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', ixml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', ixml))[1]::text, ((xpath('//subsupply_type/text()', ixml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', ixml))[1]::text,
					((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer, (xpath('//ewb_transid/text()', ixml))[1]::text,
					(xpath('//ewb_transnam/text()', ixml))[1]::text, ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', ixml))[1]::text, ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', ixml))[1]::text, ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', ixml))[1]::text, (xpath('//ship_addr1/text()', ixml))[1]::text,
					(xpath('//ship_addr2/text()', ixml))[1]::text, (xpath('//ship_addr3/text()', ixml))[1]::text,
					(xpath('//ship_loc/text()', ixml))[1]::text, ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', ixml))[1]::text, (xpath('//ship_gstin/text()', ixml))[1]::text,
					(xpath('//dispatch_trdnm/text()', ixml))[1]::text, (xpath('//dispatch_addr1/text()', ixml))[1]::text,
					(xpath('//dispatch_addr2/text()', ixml))[1]::text, (xpath('//dispatch_addr3/text()', ixml))[1]::text,
					(xpath('//dispatch_loc/text()', ixml))[1]::text, ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', ixml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', ixml))[1]::text, (xpath('//dispatch_stnam/text()', ixml))[1]::text,
				    (xpath('//cust_stnam/text()', ixml))[1]::text);
					
		IF (auditjson is not null) THEN
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, ioriginal_record=>auditjson, iuser_id=>iuser_id, ilog_remarks=>iedit_remarks);
		END IF;
			 
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date, ibill_refno, isale_date,
					   ibill_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT isalesxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
							      godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
						  			   WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', batchxml))[1]::text
						  		  ELSE unit_id > 0 END) STOCK;
								  
				IF EXISTS (SELECT 1 FROM public.item_unit_rates IUR
						   			 INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
						   		WHERE IUR.item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND IUR.unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND IUR.unit_slno != 0 AND ITM.batch_config = 0 AND ITM.auto_break = true AND saleqty > coalesce(avail_stock,0))
				THEN
					SELECT unit_id FROM public.item_unit_rates INTO inputUnitID
						WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
							  unit_slno = (SELECT unit_slno-1 FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer);
							  
					SELECT unit_slno INTO inputSlno  FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = inputUnitID;
					SELECT unit_slno INTO outputSlno FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer;
					convFactor := 1;
					FOR temprow IN
						SELECT child_conversion FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_slno BETWEEN inputSlno+1 AND outputSlno ORDER BY unit_slno ASC
					LOOP
						convFactor = convFactor * temprow.child_conversion;
					END LOOP;
					
					splitQty := CEIL((saleqty - coalesce(avail_stock,0))/convFactor);

					PERFORM public.fsplit_stock(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, iregional:=true, isplit_date:=isale_date,
												igodown_id:=((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
											    iitem_id:=((xpath('//item_id/text()', ixml))[1]::text)::integer,
											    ifrom_unit:=inputUnitID,
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year AND company_id = icompany_id AND
							    	  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
								  	  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  	  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  	  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
						  			     WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', batchxml))[1]::text
						  		      ELSE unit_id > 0 END) STOCK;
				END IF;
						
				IF ((xpath('//negative_stock/text()', ixml))[1]::text = 'false' AND saleqty > avail_stock)
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								(xpath('//item_eancode/text()', ixml))[1],
								((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//selling_wot/text()', ixml))[1]::text)::numeric)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = saleqty;
						saleqty = 0;
					ELSE
						balanceqty = temprow.stock;
						saleqty = saleqty - temprow.stock;
					END IF;
						
					INSERT INTO public.sale_details
						(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no,
					 	serial_no, expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id,
					 	item_weight, order_qty, item_qty, qty_length, free_tag, item_rate, rate_btax,
					 	item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
					 	bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt,
					 	inclusive_tax, item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt,
					 	igst_perc, igst_amt, cess_perc, cess_unit, cess_amt, item_freight,
					 	item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price,
					 	min_price, selling_price, sold_price, item_profit, ps_id, ps_remarks, is_free,
					 	salesman_id, remarks, status, price_level, service_item, selling_wot)
						VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, temprow.stock_id, temprow.batch_date,
					 			temprow.batch_no, temprow.serial_no, temprow.expiry_date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
					 			((xpath('//item_weight/text()', ixml))[1]::text)::numeric, ((xpath('//order_qty/text()', ixml))[1]::text)::numeric,
					 			balanceqty, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
					 			(xpath('//free_tag/text()', ixml))[1], ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					 			((xpath('//rate_btax/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
					 			((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric,
					 			((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
					 			iinclusive_tax, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
					 			((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,
	 				 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					 			CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					 			CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
						 		CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						 		((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
						 		((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight/text()', ixml))[1]::text)::numeric,
								((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly/text()', ixml))[1]::text)::numeric,
								((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.cost_price WHEN (mastercost = false) THEN temprow.cost_price ELSE ((xpath('//cost_price/text()', ixml))[1]::text)::numeric END,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//min_price/text()', ixml))[1]::text)::numeric, ((xpath('//selling_price/text()', ixml))[1]::text)::numeric,
								((xpath('//sold_price/text()', ixml))[1]::text)::numeric, ((xpath('//item_profit/text()', ixml))[1]::text)::numeric,
								((xpath('//ps_id/text()', ixml))[1]::text)::integer, (xpath('//ps_remarks/text()', ixml))[1],
								(xpath('//is_free/text()', ixml))[1], ((xpath('//salesman_id/text()', ixml))[1]::text)::integer,
								(xpath('//remarks/text()', ixml))[1], true, ((xpath('//price_level/text()', ixml))[1]::text)::integer,
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year AND stock_id = temprow.stock_id AND ((xpath('//service_item/text()', ixml))[1])::text = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
		
		/*UPDATE stocks
			SET stock = (stock - SAL.item_qty)
			FROM (SELECT stock_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;*/
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
			(SELECT
				ivoucher_no, iacc_year, isale_date, isale_date, icompany_id, 5, ibill_refno, ibill_refno,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -SD.item_qty, STK.cost_price, SD.sold_price,
			 	STK.pur_price_wot, STK.batch_no
			 	FROM
			 		public.sale_details SD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
			 		INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SD.stock_id
			 	WHERE
					SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.service_item = 'N');
				
		--sales order
		IF (iorder_type = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty + BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty + BOD.item_qty) >= sales_order_details.item_qty THEN true ELSE false END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;						
				
			UPDATE sales_orders
				SET billed_date = isale_date,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM ( SELECT COUNT(*) AS items_count
							FROM sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iso_id
					) SOD
				WHERE
					sales_orders.acc_year = iacc_year AND sales_orders.so_id = iso_id;
		ELSIF (iorder_type = 'Mobile Order')
		THEN
			UPDATE web_order_detail
				SET completed = true
				FROM sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no
					  AND web_order_detail.detail_id = sale_details.order_det_id;
					  
			UPDATE web_orders
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN true ELSE false END FROM web_order_detail WHERE completed = true AND order_id = web_orders.order_id) END
				WHERE order_id = iso_id;
		ELSIF (iorder_type = 'Quotation')
		THEN
			UPDATE quotations SET quote_completed = true WHERE acc_year = iacc_year AND voucher_no = iso_id;
		END IF;

		--loyalty
		IF (ienable_loyalty = true)
		THEN
			FOR temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM
						public.loyaltysch_list SCHEME
						INNER JOIN customers CUST ON CUST.cust_id = isale_cust_id
					WHERE
						((CASE WHEN SCHEME.ls_cust_type = 'Selected Areas' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.area_id] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Types' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.cust_type] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Customers' THEN SCHEME.ls_cust_codes @> ARRAY[isale_cust_id] END)
						 OR (SCHEME.ls_cust_type = 'All Customers'))
						 AND isale_date::date BETWEEN SCHEME.ls_start_date::date AND SCHEME.ls_end_date::date
						 AND SCHEME.ls_bill_type IN ('All', isale_type)
						 AND SCHEME.ls_comp_id IN (0, icompany_id) AND SCHEME.ls_active = true
						 AND SCHEME.status = true
    		LOOP
				loyaltypv = 0;
				loyaltyamt = 0;
				loyarray = array[array[0,0,0,0], array[0,0,0,0]];
				
				IF (temprow.ls_type = 'Item Master PV')
				THEN
					SELECT SUM(ITEM.loyalty_pv * SD.item_qty)::decimal(15,2), SUM(SD.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
						FROM public.sale_details SD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
											
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(SD.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM public.sale_details SD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
				
					SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
						FROM public.loyaltysch_points
						WHERE lspt_exceeds <= loyaltyamt AND lspt_ls_id = temprow.ls_id
						ORDER BY lspt_slno DESC LIMIT 1;
					
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
						
				ELSIF (temprow.ls_type = 'Invoice Item Amount')
				THEN
					FOR tempitemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = temprow.ls_id
					LOOP
						SELECT SUM(SD.net_amount)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_details SD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								  CASE
									WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = temprow.ls_id AND lspt_item_id = tempitemrow.lspt_item_id AND
								  lspt_unit_id = tempitemrow.lspt_unit_id AND lspt_exceeds <= loyaltyamt
							ORDER BY lspt_slno DESC LIMIT 1;

						loyarray := loyarray || array[tempitemrow.lspt_item_id, tempitemrow.lspt_unit_id, loyaltyamt, loyaltypv];
					END LOOP;						
					
				ELSIF (temprow.ls_type = 'Invoice Item Qty')
				THEN
					FOR tempitemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = temprow.ls_id
					LOOP
						SELECT SUM(SD.item_qty)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_details SD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								  CASE
								  	WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
						    		WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
								 	WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
								  END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = temprow.ls_id AND lspt_item_id = tempitemrow.lspt_item_id AND
								  lspt_unit_id = tempitemrow.lspt_unit_id AND lspt_exceeds <= loyaltyamt
							ORDER BY lspt_slno DESC LIMIT 1;
												
						loyarray := loyarray || array[tempitemrow.lspt_item_id, tempitemrow.lspt_unit_id, loyaltyamt, loyaltypv];
						
					END LOOP;
				END IF;
				   
				loyaltyamt := 0;
				loyaltypv := 0;
				FOREACH tmparray SLICE 1 IN ARRAY loyarray
   				LOOP					
 					IF (tmparray[4] > 0)
 					THEN
						INSERT INTO public.loyaltysch_tran_dtl(
							ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
							ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
							VALUES (temprow.ls_id, isale_cust_id, 5, isale_date, ivoucher_no, ibill_refno,
									tmparray[1], tmparray[2], tmparray[3], tmparray[4], 0, NOW(), true);
						loyaltyamt := loyaltyamt + tmparray[3];
						loyaltypv := loyaltypv + tmparray[4];
 					END IF;
   				END LOOP;
				
				IF (loyaltypv > 0)
				THEN
					IF NOT EXISTS (SELECT 1 FROM public.loyaltysch_tran_hdr WHERE ls_id = temprow.ls_id AND ls_cust_id = isale_cust_id)
					THEN					
						INSERT INTO public.loyaltysch_tran_hdr(
							ls_id, ls_cust_id, ls_amount, ls_points, ls_start_date, ls_end_date, ls_redeem_date, ls_redeem_no, ls_redeem_points, ts_status, ts_date)
							VALUES (temprow.ls_id, isale_cust_id, loyaltyamt::DECIMAL(15,2), loyaltypv::DECIMAL(15,2), NOW(), NOW(), NOW(), 0, 0, true, NOW());
					ELSE
						UPDATE public.loyaltysch_tran_hdr
							SET ls_amount = ls_amount + loyaltyamt::DECIMAL(15,2),
								ls_points = ls_points + loyaltypv::DECIMAL(15,2)
							WHERE ls_id = temprow.ls_id AND ls_cust_id = isale_cust_id;
					END IF;					
				END IF;
				
			END LOOP;
		END IF;
		
	--perform salesman commission
	IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 40 AND conf_value = 'Yes')
	THEN
		PERFORM fsalesman_commision(2, iacc_year, 'Sales', ivoucher_no);
	END IF;
		
	--eInvoice generation
	SELECT CASE WHEN (igst_type = 'Regular' AND idoc_type = 'Tax Invoice' AND
					  COMP.einvoice_applicable = true AND isale_date::date >= COMP.einvoice_date AND
				   	  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
				THEN true ELSE false END AS einvoice_applicable,
			CASE WHEN (COMP.eway_applicable = true AND isale_date::date >= COMP.eway_date AND
					  ((COMP.state_code != istate_code AND ibill_amt > COMP.eway_inter_limit)
			 			OR (COMP.state_code = istate_code AND COMP.eway_intra_apl = true AND ibill_amt > COMP.eway_intra_limit)) AND
					  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
				THEN true ELSE false END, sms_applicable, data_exp_apl
			INTO ienable_loyalty, ienable_freight, ienable_promotion, iregional
	FROM public.companys COMP WHERE COMP.comp_id = icompany_id;
	
	--sms sending
	SELECT CASE WHEN (auto_sms AND active_status AND ienable_promotion) THEN true ELSE false END INTO ienable_promotion
		FROM sms_settings WHERE sms_id = 2;
	
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, ibill_refno AS bill_refno, iso_id AS so_no, iregional AS data_exp_apl,
		   ienable_loyalty AS einvoice, ienable_freight AS eway_bill, ienable_promotion AS auto_sms;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2)	--select sales
	THEN
		OPEN icursor FOR
		SELECT
			SAL.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(category_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(category_name), ','), ',') END FROM item_categories WHERE category_id = ANY(SAL.disc_brands)) AS discbrand_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.loadman_id) ) AS loadman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SAL.packed_by) ) AS packed_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.driver_id)) AS driver_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name,
			(SELECT agent_name FROM sales_agents WHERE agent_id = SAL.agent_id) AS agent_name
			FROM
				public.sales SAL
			WHERE
				SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select sale detail
	THEN
		OPEN icursor FOR
		SELECT
			SD.item_slno, SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id,
			SD.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN true ELSE ITEM.allow_negative_stock END AS allow_negative_stock,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
			AVG(SD.cost_price) AS cost_price, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id				
				INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
			GROUP BY
				SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id, SD.godown_id,
				GDN.godown_name, SD.item_weight, SD.order_qty, SD.qty_length, SD.free_tag, SD.item_rate,
				SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty, SD.item_discount, SD.sch_disc_perc,
				SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc, SD.bill_schm_amt, SD.cash_disc_perc,
				SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax, SD.item_tax_perc, SD.item_tax_amt,
				SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight, SD.item_freight_amt, SD.item_cooly,
				SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price, SD.selling_price, SD.sold_price, 
				SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free, SD.salesman_id, SD.remarks, SD.service_item,
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname,
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level
			ORDER BY
				SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select batch detail
	THEN
		OPEN icursor FOR
		SELECT
			SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date, GDN.godown_name, SD.godown_id,
			SD.unit_id, UNIT.unit_desc, SUM(SD.item_qty) AS item_qty, SD.item_slno,
			'' AS stock_id, SUM(SD.curr_stock+SD.item_qty) AS stock
		FROM
			sale_details SD
			INNER JOIN godowns GDN ON GDN.godown_id = SD.godown_id
			INNER JOIN units UNIT ON UNIT.unit_id = SD.unit_id
		WHERE
			SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
		GROUP BY
			GDN.godown_name, SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date,
			SD.godown_id, SD.unit_id, UNIT.unit_desc, SD.item_slno
		ORDER BY
			SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year=iacc_year AND voucher_no=ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type INTO tempstring FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (tempstring = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
			UPDATE sales_orders
				SET billed_date  = null,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM
					sales SAL
					INNER JOIN LATERAL(
						SELECT COUNT(*) AS items_count
							FROM sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = SAL.so_id
					) SOD ON true
				WHERE
					SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = SAL.so_id;
		ELSIF (tempstring = 'Quotation')
		THEN
			UPDATE public.quotations
				SET quote_completed = false
				FROM public.sales SAL
				WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND
					  quotations.acc_year = iacc_year AND quotations.voucher_no = SAL.so_id;
		END IF;
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
		
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code,
			deleted_date, deleted_remarks, created_user, deleted_user, deleted_counter)
			(SELECT acc_year, voucher_no, 5, sale_date, bill_refno, bill_amt, sale_cust_id, current_date,
			 	iremarks, user_id, iuser_id, icounter
				FROM sales
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE sale_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE sales_tranlog SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE sales SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING bill_refno INTO ibill_refno;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);		

		OPEN icursor FOR
		SELECT data_exp_apl FROM public.companys WHERE comp_id = icompany_id;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 6)	--hold sales
	THEN
		IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING sale_date INTO isale_date;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		ibill_refno := CONCAT('Hold/', (SELECT coalesce(max(sale_id)+1, 0) FROM sales WHERE sales_held = true));
		
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			VALUES (iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
					ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, false, iuser_id,
					icounter) RETURNING trans_id INTO ivoucher_no;
					
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date,  isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_freight, ienable_loyalty, ienable_promotion,
			 		ienable_commision, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
			 		ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
			 		icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ibill_amt, isale_profit,
			 		string_to_array(idisc_brands,',')::int[], icash_amount, ibank_amount, icredit_amount,
					ibank_account, string_to_array('0,0,0', ',')::int[], 0, false, true, false, false,
					iuser_id, icounter, iremarks, igst_type, istate_code) RETURNING sale_id INTO saleid;
					
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT isalesxml))
		LOOP
			 INSERT INTO public.sale_details
				(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no,
			 	serial_no, expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id,
			 	item_weight, order_qty, item_qty, qty_length, free_tag, item_rate, rate_btax,
			 	item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
			 	bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt,
			 	inclusive_tax, item_tax_perc, item_tax_amt, cess_perc, cess_unit, cess_amt, item_freight,
			 	item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price,
			 	min_price, selling_price, sold_price, item_profit, ps_id, ps_remarks, is_free,
			 	salesman_id, remarks, status, price_level, service_item)
				VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
			 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, null, null,
			 			null, null, null, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
			 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
			 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
			 			((xpath('//item_weight/text()', ixml))[1]::text)::numeric, ((xpath('//order_qty/text()', ixml))[1]::text)::numeric,
			 			((xpath('//itemqty/text()', ixml))[1]::text)::numeric, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
			 			(xpath('//free_tag/text()', ixml))[1], ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
			 			((xpath('//rate_btax/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
			 			((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric,
			 			((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
			 			iinclusive_tax, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
			 			((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,
				 		((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
				 		((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight/text()', ixml))[1]::text)::numeric,
						((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly/text()', ixml))[1]::text)::numeric,
						((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric, ((xpath('//max_price/text()', ixml))[1]::text)::numeric,
						((xpath('//min_price/text()', ixml))[1]::text)::numeric, ((xpath('//selling_price/text()', ixml))[1]::text)::numeric,
						((xpath('//sold_price/text()', ixml))[1]::text)::numeric, ((xpath('//item_profit/text()', ixml))[1]::text)::numeric,
						((xpath('//ps_id/text()', ixml))[1]::text)::integer, (xpath('//ps_remarks/text()', ixml))[1],
						(xpath('//is_free/text()', ixml))[1], ((xpath('//salesman_id/text()', ixml))[1]::text)::integer,
						(xpath('//remarks/text()', ixml))[1], false, ((xpath('//price_level/text()', ixml))[1]::text)::integer,
					   	(xpath('//service_item/text()', ixml))[1]);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 7)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin,
			CUST.gst_no, CUST.cust_id, CUST.area_id, CUST.cust_type, CUST.debit_days, CUST.freight_charge,
			CUST.debit_allowed, AREA.distance_km, CUST.cust_phone1, CUST.cooly, CUST.allow_promotion,
			CUST.allow_loyalty, CUST.price_level, CUST.allow_discount, CUST.overdue_billing, CUST.cust_disc_perc,
			CUST.default_salesman[1] AS salesman_id, EMP.salesman_name, CUST.debit_limit,
			COMP.tcs_applicable AS tcs_company, CUST.gst_type, CUST.state_code,
			CON.contract_id, SAL.total_sales, LOYCRD.cust_points, CUST.state_name,
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer,
			true AS cust_pan
			--CASE WHEN CUST.gst_type = 'UnRegistered' AND CUST.aadhar_no::text = '' THEN false ELSE true END AS cust_pan
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT ls_points AS cust_points
						FROM public.loyaltysch_tran_hdr
						WHERE ls_cust_id = isale_cust_id AND ls_id = 1
				) LOYCRD ON true
				LEFT JOIN LATERAL(
					SELECT contract_id FROM public.contracts WHERE customer_id = CUST.cust_id AND active_status = true AND status = true LIMIT 1
				) CON ON true
				LEFT JOIN LATERAL (
					SELECT emp_name AS salesman_name FROM public.employee_master WHERE emp_id = CUST.default_salesman[1]
				) EMP ON true
				LEFT JOIN LATERAL (
					SELECT SUM(bill_amt) AS total_sales
						FROM public.sales
						WHERE COMP.tcs_applicable = true AND acc_year = iacc_year AND company_id = icompany_id AND sale_cust_id = isale_cust_id AND status = true AND sale_date < isale_date--voucher_no != ivoucher_no
				) SAL ON true
			WHERE
				CUST.cust_id = isale_cust_id;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE icompany_id BETWEEN from_km AND to_km ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.weigh_scale, UNIT.decimal_count, ITEM.batch_config,			
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code AS barcode,
			(REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.service_item = true THEN true ELSE ITEM.allow_negative_stock END AS allow_negative_stock
		FROM
			public.item_master ITEM
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN isale_no > 0 THEN isale_no ELSE RATE.godown_id END)
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			LEFT JOIN LATERAL (
				SELECT SUM(stock) AS stock
					FROM public.stocks
					WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND company_id = icompany_id
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT ean_code FROM public.ean_codes WHERE item_id = isale_cust_id AND status = true LIMIT 1
			) EAN ON true
			LEFT JOIN LATERAL (
				SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(icust_name) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings,
			PS.ps_min_qty, PS.is_coupon, array_to_string(PS.ps_customers, ',') AS ps_customers,
			array_to_string(array_agg(PI.promotion_item order by PI.serial_id), ',') AS promotion_item, 
			array_to_string(array_agg(PI.promotion_uom order by PI.serial_id), ',') AS promotion_uom,
			array_to_string(array_AGG(PI.disc_qty order by PI.serial_id), ',') AS promotion_disc
			FROM
				promotion_schemes PS
				LEFT JOIN promotion_items PI ON PI.ps_id = PS.ps_id
			WHERE
				PS.ps_active = true
			GROUP BY
				PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_customers,
				PS.ps_item_settings, PS.ps_min_qty
			ORDER BY
				CASE PS.ps_type	WHEN 'Discount On Items' THEN 1
      							WHEN 'Free On Items' THEN 2
      							WHEN 'Discount On Bill Amount' THEN 3
      							WHEN 'Free On Bill Amount' THEN 4
      							ELSE 5 --needed only is no IN clause above. eg when = 'b'
   				END, ps_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 12)	--promotion offers
	THEN
		OPEN icursor FOR
		SELECT OFFER.*
			FROM promotion_offers OFFER
				 INNER JOIN promotion_schemes PS ON PS.ps_id = OFFER.ps_id
			WHERE PS.ps_active = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--mobile orders
	THEN
		OPEN icursor FOR
		SELECT
			WO.*, (SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM web_orders WO
			WHERE WO.order_id = ivoucher_no;			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--mobile order detail
	THEN
		OPEN icursor FOR
		SELECT 
			WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			WOD.disc_amount, WOD.detail_id, WOD.promo_flag
			FROM
				web_order_detail WOD				
				INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE
				WOD.order_id = ivoucher_no AND ITEM.item_comp_id IN (0, icompany_id) AND WOD.status = true
			ORDER BY
				ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--sale orders
	THEN
		OPEN icursor FOR
		SELECT
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by, SO.remarks,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place
			FROM
				sales_orders SO
				INNER JOIN customers CUST ON CUST.cust_id = SO.so_cust_id
				LEFT JOIN LATERAL (
					SELECT COALESCE(SUM(other_charge), 0) AS other_charge
						FROM sales
						WHERE acc_year = iacc_year AND so_id = SO.so_id AND status = true
				) SAL ON true
			WHERE
				SO.acc_year = iacc_year AND SO.so_no = iso_no AND SO.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--sale order detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, (SOD.item_qty - SOD.item_del_qty) AS order_qty, ITEM.add_freight,
			ITEM.item_group_id, ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			(REORDER.min_level - STOCK.stock) AS reorder_qty
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				LEFT JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = SOD.item_id AND unit_id = SOD.unit_id AND godown_id = SOD.godown_id AND company_id = icompany_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year AND RSOD.so_id = iso_id AND RSOD.so_completed = false AND RSOD.so_canceled = false
						GROUP BY RSOD.item_id, RSOD.unit_id, RORD.min_level
				) REORDER ON REORDER.item_id = SOD.item_id AND REORDER.unit_id = SOD.unit_id
			WHERE
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false
			ORDER BY
				SOD.so_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--cancel so
	THEN
		UPDATE sales_order_details
			SET so_completed = true, so_canceled  = true
			WHERE acc_year = iacc_year AND so_det_id = icompany_id;
			
		UPDATE sales_orders		
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = (sales_orders.items_count - SOD.items_count)
			FROM ( SELECT COUNT(*) AS items_count
						FROM sales_order_details
						WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = ivoucher_no
				 ) SOD
			WHERE
				sales_orders.acc_year = iacc_year AND sales_orders.so_id = ivoucher_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 18)	--cancel mobile order
	THEN
		/*UPDATE web_order_detail
			SET canceled = true
			WHERE detail_id = icompany_id;
					  
		UPDATE android_imports 
			SET order_status = (SELECT CASE WHEN count(*) > 0 THEN 'Y' ELSE 'N' END FROM android_import_detail WHERE order_status = 'Y' AND serial_id = android_imports.serial_id)
			WHERE serial_id = iso_id;*/
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	----Existence of Payment
	THEN
		SELECT CASE WHEN (einv_irn is not null and einv_canceled = 0) THEN true ELSE false END AS einvoice,
			   CASE WHEN (ewb_no is not null and ewb_canceled = 0) THEN true ELSE false END AS eway_bill,
			   CASE WHEN einv_irn is not null THEN true ELSE false END AS edit_einv,
			   CASE WHEN ewb_no is not null THEN true ELSE false END AS edit_ewb
			   INTO ienable_loyalty, ienable_promotion, ienable_loading , ienable_unloading
			FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		SELECT acc_refno, -payable INTO iuser_refno, ibags_count
			FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		OPEN icursor FOR
		SELECT ienable_loyalty AS einvoice, ienable_promotion AS eway_bill, ienable_loading AS edit_einv, ienable_unloading AS edit_ewb,  iuser_refno AS acc_refno, ibags_count AS payable;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--quotation
	THEN
		OPEN icursor FOR
		SELECT * FROM quotations WHERE voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--quotation detail
	THEN
		OPEN icursor FOR
		SELECT QUOTED.* --, STK.total_stock
			FROM quote_details QUOTED
				 INNER JOIN item_master ITEM ON ITEM.item_id = QUOTED.item_id
				 /*LEFT JOIN LATERAL (
					 SELECT SUM(stock) AS total_stock
					 	FROM stocks
					 	WHERE ITEM.batch_config = 1 AND acc_year = iacc_year AND item_id = QUOTED.item_id AND unit_id = QUOTED.unit_id AND max_price = QUOTED.max_price
				 ) STK ON true*/
			WHERE QUOTED.voucher_no = ivoucher_no AND ITEM.item_comp_id IN (0, icompany_id)
			ORDER BY QUOTED.quote_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--check has return
	THEN
		OPEN icursor FOR
		SELECT true FROM sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 23)	--vehicle trip no
	THEN
		OPEN icursor FOR
		SELECT DISTINCT(vehicle_tripno) FROM sales WHERE acc_year = iacc_year AND sale_date::date = current_date AND vehicle_id[1] = ivehicle_id::int
		UNION ALL
		SELECT COALESCE(max(vehicle_tripno),0)+1  FROM sales WHERE acc_year = iacc_year AND sale_date::date = current_date AND vehicle_id[1] = ivehicle_id::int;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--delete hold bill
	THEN
		DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--tender types
	THEN
		OPEN icursor FOR
		SELECT TENDER.*, LEDGER.ledger_ename
			FROM tender_master TENDER
			     INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = TENDER.tender_ledger
			WHERE TENDER.active_status = true
			ORDER BY TENDER.display_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--select tender detail
	THEN
		OPEN icursor FOR
		SELECT TENDER.*, LEDGER.ledger_ename
			FROM acc_tender_detail TENDER
				 INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = TENDER.tender_ledger
			WHERE TENDER.acc_year = iacc_year AND TENDER.voucher_no = ivoucher_no
			ORDER BY TENDER.detail_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)	--select return redemption
	THEN
		OPEN icursor FOR
		SELECT
			INV.origin_voucher, INV.bill_refno, INV.bill_amount, INV.paid, INV.balance, INV.adjusted
			FROM (
				SELECT
					ACC.bill_refno, ACC.bill_amount, ACC.origin_voucher, -RCT.payable AS receipt, -RCT.volume_disc AS discount,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					-RCT.payable AS adjusted
					FROM
						acc_pendings ACC
						LEFT JOIN LATERAL (
							SELECT	origin_voucher, payable, volume_disc
								FROM acc_pendings
								WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND is_voucher_entry = true
						) RCT ON true
					WHERE
						ACC.acc_year = iacc_year AND ACC.ledger_code = isale_cust_id
						AND ACC.voucher_no != ivoucher_no AND ACC.company_id = icompany_id
					GROUP BY
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher, RCT.payable, RCT.volume_disc
				) AS INV
			WHERE
				INV.balance < 0
			ORDER BY
				INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)	--loyalty redemption
	THEN
		OPEN icursor FOR
		SELECT
			SAL.ls_points, GIFT.gift_points, SCHEME.ls_point_inr
			FROM public.loyaltysch_tran_hdr SAL
				 INNER JOIN public.loyaltysch_list SCHEME ON SCHEME.ls_id = SAL.ls_id
				 INNER JOIN public.loyaltysch_gift GIFT ON GIFT.gift_ls_id = SAL.ls_id
			WHERE SAL.ls_cust_id = isale_cust_id AND SAL.ls_id = 1
			ORDER BY GIFT.gift_slno
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29)	--sales verification (sales validation screen, sales main screen)
	THEN
		UPDATE sales SET sales_valid = ienable_loading WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 30)	--update delivery status (sales validation screen, pick list screen)
	THEN		
		UPDATE public.sales
			SET del_taken = true, bill_del = true, del_chit_no = -1,
				loadman_id = string_to_array(iloadman_id,',')::int[],
				driver_id = string_to_array(idriver_id,',')::int[],
			 	supervisor_id = string_to_array(isupervisor_id,',')::int[],
				vehicle_id = string_to_array(ivehicle_id,',')::int[],
				vehicle_no = ivehicle_no
			WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iuser_refno,',')::int[]);
		OPEN icursor FOR
		SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END AS godown_list FROM public.configs WHERE conf_id = 68;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 31)	--sales order to invoice
	THEN
		OPEN icursor FOR
		SELECT ORD.so_no, SO.item_comp_id AS item_comp_id
			FROM sales_orders ORD
			LEFT JOIN LATERAL (
				SELECT CASE WHEN ITEM.item_comp_id = 0 THEN 1 ELSE ITEM.item_comp_id END AS item_comp_id, SO.so_no
					FROM sales_orders SO
				 	INNER JOIN sales_order_details SOD ON SOD.acc_year = iacc_year AND SOD.so_id = SO.so_id
				 	INNER JOIN item_master ITEM ON ITEM.item_id = SOD.item_id
				WHERE SO.acc_year = iacc_year AND SO.so_no = ANY(string_to_array(iremarks, ',')::int[])
				GROUP BY ITEM.item_comp_id, SO.so_no
			) SO ON SO.so_no = ORD.so_no
		WHERE ORD.acc_year = iacc_year AND ORD.so_no = ANY(string_to_array(iremarks, ',')::int[])
		GROUP BY ORD.so_no, SO.item_comp_id
		ORDER BY sort_arrayidx(string_to_array(iremarks, ',')::bigint[], ORD.so_no), SO.item_comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 32)	--select customer using mobile no
	THEN
		OPEN icursor FOR
		SELECT cust_id FROM customers WHERE REPLACE(cust_phone1,' ','') = REPLACE(icust_phone,' ','') AND status = true AND active_status = true LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 33)	--counter receivable bills
	THEN
		UPDATE sales SET del_date = NOW(), bill_del = true WHERE voucher_no = ANY(string_to_array(ibill_refno,',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 34)	--tcs master
	THEN
		OPEN icursor FOR
		SELECT * FROM tcs_master WHERE tcs_id = 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 35)	--copy company
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND comp_id != icompany_id ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 36)	--qty based rate
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN iprice_level = 0 THEN sales_pricea WHEN iprice_level = 1 THEN sales_priceb ELSE sales_pricec END AS sales_price
			FROM item_qty_rates
			WHERE item_id = isale_no AND ibill_amt BETWEEN start_qty AND end_qty;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 37)	--select sales
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, CUST.cust_ename, CUST.cust_eadd2, SAL.bill_amt, USR.user_name,
			SAL.status, SAL.sale_type, SAL.bill_del, SAL.sale_cust_id, SAL.company_id, ACC.acc_refno, ACC.payable,
			ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',' ) AS salesman_name, SAL.sales_valid, CUST.debit_allowed
			FROM
				public.sales SAL
				INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				INNER JOIN public.users_list USR ON USR.user_id = SAL.user_id
				LEFT JOIN public.employee_master EMP ON EMP.emp_id = ANY(SAL.salesman_id)
				LEFT JOIN LATERAL (
					SELECT acc_refno, -payable AS payable
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND origin_voucher = SAL.voucher_no AND cr_dr = 'Dr' LIMIT 1
				) ACC ON true
			WHERE
				SAL.acc_year = iacc_year AND SAL.bill_refno = ANY(string_to_array(ibill_refno,','))
			GROUP BY
				SAL.voucher_no, SAL.bill_refno, SAL.sale_date, CUST.cust_ename, CUST.cust_eadd2, SAL.bill_amt,
				USR.user_name, SAL.status, SAL.sale_type, SAL.bill_del, SAL.sale_cust_id, SAL.company_id,
				ACC.acc_refno, ACC.payable, SAL.sales_valid, CUST.debit_allowed;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 38)	--bulk tender entry
	THEN
		FOREACH ixml in array xpath('//BillList', XMLPARSE(CONTENT isalesxml))
		LOOP
			SELECT * INTO temprow FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint;
			DELETE FROM public.acc_pendings WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;			
			DELETE FROM public.acc_vouchers WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
			DELETE FROM public.acc_vouchers WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no AND ledger_code IN (SELECT tender_ledger FROM public.acc_tender_detail WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no);
			DELETE FROM public.acc_tender_detail WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;
			DELETE FROM public.loyalty_sales WHERE voucher_no = temprow.voucher_no;
			
			UPDATE public.sales
				SET credit_amount = ((xpath('//credit_amount/text()', ixml))[1]::text)::numeric,
					surcharge_amt = ((xpath('//surcharge_amt/text()', ixml))[1]::text)::numeric,
					tender_amt = ((xpath('//tender_amt/text()', ixml))[1]::text)::numeric,
					refund_amt = 0
				WHERE acc_year = temprow.acc_year AND voucher_no = temprow.voucher_no;
			
			IF (((xpath('//credit_amount/text()', ixml))[1]::text)::numeric > 0)
			THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				 	VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5,
							temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
							temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date,
							temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
				 			temprow.bill_amt, ((xpath('//credit_amount/text()', ixml))[1]::text)::numeric,
					 		true, temprow.bill_refno, temprow.session_id, temprow.user_id, temprow.remarks);
			END IF;
			
			FOREACH tenderxml in array xpath('//TenderList', XMLPARSE(CONTENT ixml))
			LOOP
				IF (((xpath('//tender_type/text()', tenderxml))[1]::text)::integer = 6)	--loyalty redemption
				THEN
					INSERT INTO public.loyalty_sales(
						voucher_no, ls_id, customer_id, bill_pv, sale_date, crdr, remarks, status)
						(SELECT
							temprow.voucher_no, ls_id, temprow.sale_cust_id, -(((xpath('//tender_amount/text()', tenderxml))[1]::text)::numeric/amount_eachpv)::numeric(7,2),
							temprow.sale_date, 'Dr', 'Redeem from Sales', true
							FROM loyalty_schemes WHERE ls_id = 1);
				/*ELSIF (((xpath('//tender_type/text()', tenderxml))[1]::text)::integer = 5)	--sales return redemption
				THEN
					FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
					LOOP
						INSERT INTO public.acc_pendings(
							voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
							user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
							ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
							volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
						(SELECT
				 			temprow.voucher_no, acc_year, company_id, 5, temprow.sale_date, voucher_refno, user_refno, 'P', 0,
					 		'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 		due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 		0, true, iremarks, true, temprow.user_id, temprow.session_id, temprow.bill_refno
				 			FROM acc_pendings
				 			WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
					END LOOP;*/
				END IF;
			
				INSERT INTO public.acc_tender_detail(
					acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
					tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
					user_id, status, session_id, counter)
					VALUES (temprow.acc_year, 5, temprow.company_id, temprow.voucher_no, temprow.sale_date,
							temprow.bill_refno, temprow.sale_cust_id,
					   		((xpath('//tender_type/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_id/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_ledger/text()', tenderxml))[1]::text)::integer,
					   		((xpath('//tender_amount/text()', tenderxml))[1]::text)::numeric,
					   		((xpath('//surcharge_perc/text()', tenderxml))[1]::text)::numeric,
					   		((xpath('//surcharge_amount/text()', tenderxml))[1]::text)::numeric,
							temprow.user_id, true, temprow.session_id, temprow.counter);
			END LOOP;
			
			FOREACH voucherXML in array xpath('//VoucherList', XMLPARSE(CONTENT ixml)) 
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES(temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date,
						   temprow.bill_refno, temprow.sale_date, temprow.bill_refno, null,
						   (xpath('//voucher_crdr/text()', voucherXML))[1],
						   ((xpath('//ledger_code/text()', voucherXML))[1]::text)::integer,
					   	   ((xpath('//opp_ledger_code/text()', voucherXML))[1]::text)::integer,
					   	   ((xpath('//amount/text()', voucherXML))[1]::text)::numeric, 'Y',
					   	   (xpath('//remarks/text()', voucherXML))[1], true, temprow.session_id);
			END LOOP;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 39)	--select compliment gift
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN SAL.sale_date is null THEN GIFT.comsch_item_id ELSE 0 END AS comsch_item_id, GIFT.comsch_name, SAL.sale_date, SAL.bill_refno
			FROM public.compsch_list GIFT
				 LEFT JOIN LATERAL (
					 SELECT SAL.sale_date, SAL.bill_refno
					 	FROM public.sales SAL
					 	     INNER JOIN public.sale_details SD ON SD.voucher_no = SAL.voucher_no
					 	WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND
					 		  SAL.sale_cust_id = isale_cust_id AND SAL.status = true AND SD.item_id = GIFT.comsch_item_id
				 ) SAL ON true
			WHERE iso_date BETWEEN GIFT.comsch_begin_date AND GIFT.comsch_end_date AND GIFT.comsch_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 40)	--select item with search code
	THEN
		IF (length(iacc_year) <= 1)
		THEN
			OPEN icursor FOR
			SELECT CONCAT(lpad(item_group_id::text, 2, '0'), ' : ', item_group_name) AS item_name FROM public.item_group_master WHERE status = true ORDER BY item_group_id;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT concat(substring(item_code, 3, 10), ' : ', item_tname) AS item_name
				FROM public.item_master
				WHERE item_group_id = left(iacc_year,2)::integer AND item_status = true AND status = true
				ORDER BY item_code;
			RETURN NEXT icursor;
		END IF;
		
	ELSIF (iflag = 41)
	THEN
		OPEN icursor FOR
		SELECT item_id FROM item_master WHERE item_code = iacc_year AND status = true AND item_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 42)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM contract_items WHERE contract_id = ivoucher_no ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 43)	--einvoice detail
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN (SAL.gstn_json is null AND COMP.einvoice_applicable AND CUST.gst_type = 'Regular') THEN true ELSE false END AS einvoice
			FROM sales SAL
				 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		--SELECT bill_refno, gstn_json FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 44)	--update einvoice detail
	THEN
		UPDATE sales SET gstn_json = iremarks::json WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 45)	--(49) customer balance detail (change flag 49 for parallel field change)
	THEN
		OPEN icursor FOR
		SELECT
			CUST.debit_limit, CUST.debit_allowed, CUST.debit_days, CUST.overdue_billing,
			MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			COUNT(RB.*) filter (WHERE RB.balance > 0) AS total_bills,
			COUNT(RB.*) filter (WHERE RB.balance > 0 AND RB.due_date <= current_date) AS due_bills,
			SUM(RB.balance) AS total_balance,
			SUM(CASE WHEN RB.due_date <= current_date THEN RB.balance ELSE 0 END) AS due_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.debit_limit > 0) THEN (CUST.debit_limit - COALESCE(SUM(RB.balance), 0)) END AS available_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.bills_limit > 0) THEN (CUST.bills_limit - COALESCE(COUNT(RB.*) filter (where RB.balance > 0), 0)) END AS available_bills
		FROM 
			public.customers CUST
			LEFT JOIN LATERAL (
				SELECT origin_voucher, bill_date, due_date, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = isale_cust_id AND
					CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END AND origin_voucher != ivoucher_no
					GROUP BY origin_voucher, bill_date, due_date
			) RB ON true
		WHERE
			CUST.cust_id = isale_cust_id
		GROUP BY
			CUST.debit_allowed, CUST.debit_limit, CUST.bills_limit, CUST.debit_days, CUST.overdue_billing;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 46)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM contract_items WHERE contract_id = ivoucher_no ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 47)	--update delivery status (sales validation screen)
	THEN		
		UPDATE sales
			SET del_taken = true, bill_del = true,
				packed_by = string_to_array(ipacked_by,',')::int[],
			 	supervisor_id = string_to_array(isupervisor_id,',')::int[]
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 48)	--mainwindow.cpp  tender entry
	THEN
		SELECT * INTO temprow FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true;
		
		isession_id := (SELECT CASE WHEN conf_value = 'Yes' THEN isession_id ELSE temprow.session_id END FROM public.configs WHERE conf_id = 79);
	
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (SELECT tender_ledger FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
		
		UPDATE public.sales
			SET credit_amount = icredit_amount, surcharge_amt = isurcharge_amt,
				tender_amt = itender_amt, refund_amt = irefund_amt, sales_valid = true, session_id = isession_id
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (icredit_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
			 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
			 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
			 	VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5,
						temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
						temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date,
						temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
			 			temprow.bill_amt, icredit_amount, true, temprow.bill_refno,
						isession_id, temprow.user_id, temprow.remarks);
		END IF;			
			
		FOREACH voucherXML in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES(temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date,
					   temprow.bill_refno, temprow.sale_date, temprow.bill_refno, null,
					   (xpath('//voucher_crdr/text()', voucherXML))[1],
					   ((xpath('//ledger_code/text()', voucherXML))[1]::text)::integer,
				   	   ((xpath('//opp_ledger_code/text()', voucherXML))[1]::text)::integer,
				   	   ((xpath('//amount/text()', voucherXML))[1]::text)::numeric, 'Y',
				   	   (xpath('//remarks/text()', voucherXML))[1], true, isession_id);
		END LOOP;
			
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv FROM public.loyaltysch_list WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0,
							-((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
							-(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2),
							0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						ls_points = ls_points - (((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/loyaltypv)::numeric(15,2)
					WHERE ls_id = 1 AND ls_cust_id = isale_cust_id;						
						
			ELSIF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 5)	--sales return redemption
			THEN
				FOREACH batchxml in array xpath('//RRNList', XMLPARSE(CONTENT irrnxml))
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		temprow.voucher_no, acc_year, company_id, 5, temprow.sale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -((xpath('//adjust_amount/text()', batchxml))[1]::text)::numeric,
					 	0, true, remarks, true, temprow.user_id, isession_id, temprow.bill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, temprow.company_id, temprow.voucher_no, temprow.sale_date,
						temprow.bill_refno, temprow.sale_cust_id,
					    ((xpath('//tender_type/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_id/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
					    ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
					    ((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						temprow.user_id, true, isession_id, temprow.counter,
					  	(xpath('//card_bank/text()', ixml))[1],
						(xpath('//card_no/text()', ixml))[1],
					  	((xpath('//card_expiry/text()', ixml))[1]::text)::date,
						(xpath('//card_payrefno/text()', ixml))[1]);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 49)	-- credit limit based on customer type
	THEN
		OPEN icursor FOR
		SELECT
			CTYPE.debit_limit, CTYPE.debit_allowed, CTYPE.debit_days, CTYPE.overdue_billing,
			MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			COUNT(RB.*) filter (WHERE RB.balance > 0) AS total_bills,
			COUNT(RB.*) filter (WHERE RB.balance > 0 AND RB.due_date <= current_date) AS due_bills,
			SUM(RB.balance) AS total_balance,
			SUM(CASE WHEN RB.due_date <= current_date THEN RB.balance ELSE 0 END) AS due_balance,
			CASE WHEN (CTYPE.debit_allowed AND CTYPE.debit_limit > 0) THEN (CTYPE.debit_limit - COALESCE(SUM(RB.balance), 0)) END AS available_balance,
			CASE WHEN (CTYPE.debit_allowed AND CTYPE.bills_limit > 0) THEN (CTYPE.bills_limit - COALESCE(COUNT(RB.*) filter (where RB.balance > 0), 0)) END AS available_bills
		FROM 
			public.customers CUST
			INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			LEFT JOIN LATERAL (
				SELECT origin_voucher, bill_date, due_date, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code IN (SELECT cust_id FROM customers WHERE cust_type = CUST.cust_type) AND
					CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END AND origin_voucher != ivoucher_no
					GROUP BY origin_voucher, bill_date, due_date
			) RB ON true
		WHERE
			CUST.cust_id = isale_cust_id
		GROUP BY
			CTYPE.debit_allowed, CTYPE.debit_limit, CTYPE.bills_limit, CTYPE.debit_days, CTYPE.overdue_billing;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 50)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 51)	--select last counter bill
	THEN
		OPEN icursor FOR
		SELECT voucher_no FROM public.sales WHERE acc_year=iacc_year AND counter=icounter AND status = true ORDER BY voucher_no DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 52)	--select voucher no using bill no
	THEN
		OPEN icursor FOR
		SELECT voucher_no, status, sales_valid, sale_type, sale_cust_id, company_id
			FROM public.sales
			WHERE acc_year = iacc_year AND bill_refno = ibill_refno;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

DROP FUNCTION public.fbillwise_payment;

CREATE OR REPLACE FUNCTION public.fbillwise_payment(
	iflag integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	iledger_code bigint DEFAULT NULL::bigint,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iadvance_amount numeric DEFAULT NULL::numeric,
	ipayment_mode character varying DEFAULT NULL::character varying,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	ibank_commision numeric DEFAULT NULL::numeric,
	icheque_no character varying DEFAULT NULL::character varying,
	icheque_date date DEFAULT NULL::date,
	icheque_printname character varying DEFAULT NULL::character varying,
	icheque_accpayable boolean DEFAULT NULL::boolean,
	iremarks character varying DEFAULT NULL::character varying,
	invoicexml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	itds_amount numeric DEFAULT NULL::numeric)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE ixml        XML;
DECLARE voucherslno bigint;
DECLARE source_json JSON;

BEGIN
	IF(iflag = 1)	--balance detail
	THEN
		OPEN icursor FOR
		SELECT
			INV.company_id, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			current_date - INV.bill_date AS days, INV.receipt, INV.discount,
			INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher, -RCT.payable AS receipt, -RCT.volume_disc AS discount,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = 'R' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,				
					SUM(-ACC.volume_disc) AS total_disc
					FROM
						acc_pendings ACC
						LEFT JOIN LATERAL (
							SELECT	origin_voucher, payable, volume_disc
								FROM acc_pendings
								WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND is_voucher_entry = true
						) RCT ON RCT.origin_voucher = ACC.origin_voucher
					WHERE
						ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code
						AND ACC.voucher_no != ivoucher_no AND CASE WHEN iregional = false THEN ACC.company_id = icompany_id ELSE ACC.company_id > 0 END
					GROUP BY
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher, RCT.payable, RCT.volume_disc
				) AS INV
			WHERE
				INV.balance != 0 OR INV.cheque_amount != 0
			ORDER BY
				INV.balance < 0 DESC, INV.bill_date, INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--ledger address
	THEN
		OPEN icursor FOR
		SELECT
			COMP.tcs_applicable,
			CASE WHEN iregional = true THEN LEDGER.ledger_tname ELSE LEDGER.ledger_ename END AS ledger_name,
			CASE WHEN iregional = true THEN LEDGER.ledger_tadd1 ELSE LEDGER.ledger_eadd1 END AS ledger_address,
			CASE WHEN iregional = true THEN LEDGER.ledger_tadd2 ELSE LEDGER.ledger_eadd2 END AS ledger_place/*,
			CASE WHEN iregional = true THEN CONCAT(LEDGER.ledger_tadd1, E'\n', LEDGER.ledger_tadd2, E'\n', LEDGER.ledger_tadd3)
				 WHEN iregional = false THEN CONCAT(LEDGER.ledger_eadd1, E'\n', LEDGER.ledger_eadd2, E'\n', LEDGER.ledger_eadd3) END AS ledger_address*/
			FROM public.acc_ledgers LEDGER
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE LEDGER.ledger_code = iledger_code;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 1);
			ivoucher_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 1), '-', voucherslno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, 1, voucherslno, ivoucher_date::date, ivoucher_refno,
						ivoucher_date, ivoucher_refno, iuser_refno, ivoucher_amount, iledger_code,
						iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date, bill_date = ivoucher_date, bill_amount = ivoucher_amount,
					ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code, remarks = iremarks,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno, ivoucher_date,
					   ivoucher_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;
		
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, user_refno, payment_mode,
			voucher_amount, advance_amount, ledger_code, opp_ledger_code, bank_commision, cheque_no, cheque_date,
			remarks, user_id, status, employee_id, cheque_printname, cheque_accpayable, voucher_code, tds_amount)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iuser_refno, ipayment_mode,
					ivoucher_amount, iadvance_amount, iledger_code, iopp_ledger_code, ibank_commision,
					icheque_no, icheque_date, iremarks, iuser_id, true, string_to_array(iemployee_id, ',')::int[],
				    icheque_printname, icheque_accpayable, 1, itds_amount);
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					
		
		IF (ipayment_mode = 'Cheque')
		THEN
			INSERT INTO public.acc_cheque_details(
				acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code,
				cheque_printname, cheque_no, cheque_date, cheque_amount, cheque_status, cheque_printed,
				cheque_accpayable, remarks, status, voucher_code)
				VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
						iopp_ledger_code, icheque_printname, icheque_no, icheque_date, (ivoucher_amount-itds_amount),
					   	'Issued', 'N', icheque_accpayable, CONCAT('Cheque No ', icheque_no, ' Issued On ', to_char(ivoucher_date, 'dd/MM/yy')),
						true, 1);
		END IF;
		
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT invoicexml))
		LOOP
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					    1, ivoucher_date, (xpath('//voucher_refno/text()', ixml))[1],
					    CASE WHEN (xpath('//user_refno/text()', ixml))[1]::text is null THEN '' ELSE (xpath('//user_refno/text()', ixml))[1]::text END,
						'P', 0, 'P', 'Dr', ipayment_mode,
					    ((xpath('//origin_voucher/text()', ixml))[1]::text)::bigint,
					    iledger_code, iopp_ledger_code, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					    (xpath('//bill_refno/text()', ixml))[1], ((xpath('//due_date/text()', ixml))[1]::text)::date,
					    ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, ((xpath('//payable/text()', ixml))[1]::text)::numeric,
					    -((xpath('//volume_disc/text()', ixml))[1]::text)::numeric, true, iremarks,
					    CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
		END LOOP;
		
		IF (iadvance_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno,
						CASE WHEN iuser_refno is null THEN '' ELSE iuser_refno END,
						'R', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
						ivoucher_date, ivoucher_refno, ivoucher_date, iadvance_amount, iadvance_amount, 0,
						true, iremarks, CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END,
						iuser_id, ivoucher_refno);
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno;
--		SELECT ivoucher_no AS voucher_no, sms_name, CASE WHEN (is_active AND is_auto) THEN true ELSE false END AS autosms FROM sms_settings WHERE sms_name = CASE WHEN ivouchercode = 2 THEN 'Receipt' ELSE 'Payment' END;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)  --select
	THEN
		OPEN icursor FOR
		SELECT
			AVD.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(AVD.employee_id)) AS employee_name
			FROM acc_voucher_detail AVD
			WHERE AVD.acc_year = iacc_year AND AVD.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)  --delete
	THEN		
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);
		
		DELETE FROM acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select payment acc
	THEN
		OPEN icursor FOR
		SELECT LEDGER.ledger_code, LEDGER.ledger_ename
			FROM acc_ledgers LEDGER
				 INNER JOIN acc_groups ACCGROUP ON LEDGER.acc_group = any(string_to_array(ACCGROUP.sub_group_codes, ',')::int[])
			WHERE LEDGER.status = true AND LEDGER.active_status = true AND
				  ACCGROUP.group_id = CASE WHEN ivoucher_no = 0 THEN 13 ELSE 12 END AND
				  LEDGER.company_id IN (0, icompany_id)
			ORDER BY CASE LEDGER.ledger_code WHEN 100013 THEN 1 ELSE 2 END, LEDGER.ledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --duplicate check no
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_cheque_details WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND cheque_no = icheque_no AND cheque_status != 'Cheque Returned' AND status = true;
		RETURN NEXT icursor;
					
	ELSIF (iflag = 8) --clear cheque
	THEN 				
		UPDATE acc_cheque_details
			SET cheque_status = 'Cleared',
				cleared_date = ivoucher_date,
				remarks = CONCAT(remarks, E'\n', 'Cheque Cleared On ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE
				acc_year = iacc_year AND voucher_no = ivoucher_no
			RETURNING opp_ledger_code INTO iopp_ledger_code;

		UPDATE acc_vouchers
			SET voucher_date = ivoucher_date, bill_date = ivoucher_date, status = true
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		UPDATE acc_vouchers
			SET ledger_code = iopp_ledger_code
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code = 100002;

		UPDATE acc_vouchers
			SET opp_ledger_code = iopp_ledger_code
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND opp_ledger_code = 100002;			

		UPDATE acc_pendings
			SET voucher_date = ivoucher_date, status = true
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		UPDATE acc_voucher_detail
			SET voucher_date = ivoucher_date
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			
		UPDATE acc_voucher_header
			SET voucher_date = ivoucher_date, bill_date = ivoucher_date
			WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)  --cheque return from supplier
	THEN
		UPDATE acc_cheque_details
			SET cheque_status = 'Canceled', status = false,
				remarks = CONCAT(remarks, E'\n', 'Cheque Canceled & Returned ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		DELETE FROM acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_pendings WHERE  acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT '' AS acc_refno;
		--SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 11)	--ledger closing balance
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS total_balance
			FROM public.acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id AND bill_date < ivoucher_date;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

DROP FUNCTION public.fbillwise_receipt;

CREATE OR REPLACE FUNCTION public.fbillwise_receipt(
	iflag integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	iledger_code bigint DEFAULT NULL::bigint,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iadvance_amount numeric DEFAULT NULL::numeric,
	ipayment_mode character varying DEFAULT NULL::character varying,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	ibank_commision numeric DEFAULT NULL::numeric,
	icheque_no character varying DEFAULT NULL::character varying,
	icheque_date date DEFAULT NULL::date,
	iremarks character varying DEFAULT NULL::character varying,
	invoice_xml character varying DEFAULT NULL::character varying,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	itds_amount numeric DEFAULT NULL::numeric)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE ixml        XML;
DECLARE voucherslno BIGINT;
DECLARE source_json JSON;
DECLARE allow_sms   BOOLEAN;

BEGIN
	IF(iflag = 1)	--balance detail
	THEN
		OPEN icursor FOR
		SELECT
			INV.company_id, COMP.comp_short, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			(current_date - INV.bill_date) AS days, INV.receipt, INV.discount,
			INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher, -RCT.payable AS receipt, -RCT.volume_disc AS discount,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,				
					SUM(-ACC.volume_disc) AS total_disc
					FROM
						public.acc_pendings ACC
						LEFT JOIN LATERAL (
							SELECT	origin_voucher, payable, volume_disc
								FROM public.acc_pendings
								WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND is_voucher_entry = true
						) RCT ON RCT.origin_voucher = ACC.origin_voucher
					WHERE
						ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code AND
						ACC.voucher_no != ivoucher_no AND
						CASE WHEN iregional = false THEN ACC.company_id = icompany_id ELSE ACC.company_id > 0 END
					GROUP BY 
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher, RCT.payable, RCT.volume_disc
				) AS INV
				INNER JOIN public.companys COMP ON COMP.comp_id = INV.company_id
			WHERE
				INV.balance != 0 OR INV.cheque_amount != 0
			ORDER BY
				INV.balance < 0 DESC, INV.bill_date, INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--ledger address
	THEN
		OPEN icursor FOR
		SELECT
			COMP.tcs_applicable,
			CASE WHEN iregional = true THEN LEDGER.ledger_tname ELSE LEDGER.ledger_ename END AS ledger_name,
			CASE WHEN iregional = true THEN LEDGER.ledger_tadd1 ELSE LEDGER.ledger_eadd1 END AS ledger_address,
			CASE WHEN iregional = true THEN LEDGER.ledger_tadd2 ELSE LEDGER.ledger_eadd2 END AS ledger_place
			/*CASE WHEN iregional = true THEN CONCAT(LEDGER.ledger_tadd1, E'\n', LEDGER.ledger_tadd2, E'\n', LEDGER.ledger_tadd3)
				 WHEN iregional = false THEN CONCAT(LEDGER.ledger_eadd1, E'\n', LEDGER.ledger_eadd2, E'\n', LEDGER.ledger_eadd3) END AS ledger_address*/
			FROM public.acc_ledgers LEDGER
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE LEDGER.ledger_code = iledger_code;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 2);
			ivoucher_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 2), '-', voucherslno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id, employee_id)
				VALUES (iacc_year, icompany_id, 2, voucherslno, ivoucher_date, ivoucher_refno,
						ibill_date, ivoucher_refno, iuser_refno, ivoucher_amount, iledger_code,
						iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id, string_to_array(iemployee_id,',')::integer[])
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>21, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date, bill_amount = ivoucher_amount,
					ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code, remarks = iremarks,
					user_id = iuser_id, user_refno = iuser_refno
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucher_xml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, ivoucher_date,
					   ivoucher_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;		
		
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, user_refno, payment_mode,
			voucher_amount, advance_amount, ledger_code, opp_ledger_code, bank_commision, cheque_no, cheque_date, remarks,
			user_id, status, employee_id, voucher_code, tds_amount)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iuser_refno, ipayment_mode,
					ivoucher_amount, iadvance_amount, iledger_code, iopp_ledger_code, ibank_commision,
					icheque_no, icheque_date, iremarks, iuser_id, true, string_to_array(iemployee_id, ',')::int[], 2, itds_amount);
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>21, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;
		
		IF (ipayment_mode = 'Cheque')
		THEN
			INSERT INTO public.acc_cheque_details(
				acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, cheque_no,
				cheque_amount, cheque_date, cheque_status, remarks, status, voucher_code)
				VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
						icheque_no, (ivoucher_amount-itds_amount), icheque_date, 'Received',
						CONCAT('Cheque No ', icheque_no, ' Received On ', to_char(ivoucher_date, 'dd/MM/yy')),
						true, 2);
		END IF;
		
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT invoice_xml))
		LOOP
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					    2, ivoucher_date, (xpath('//voucher_refno/text()', ixml))[1],
					   	CASE WHEN (xpath('//user_refno/text()', ixml))[1]::text is null THEN '' ELSE (xpath('//user_refno/text()', ixml))[1] END,
						'R', 0, 'P', 'Dr', ipayment_mode,
					    ((xpath('//origin_voucher/text()', ixml))[1]::text)::bigint,
					    iledger_code, iopp_ledger_code, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					    (xpath('//bill_refno/text()', ixml))[1], ((xpath('//due_date/text()', ixml))[1]::text)::date,
					    ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, ((xpath('//payable/text()', ixml))[1]::text)::numeric,
					    -((xpath('//volume_disc/text()', ixml))[1]::text)::numeric, true, iremarks,
					    CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
		END LOOP;
		
		IF (iadvance_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, 
						CASE WHEN iuser_refno is null THEN '' ELSE iuser_refno END,
						'P', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
						ivoucher_date, ivoucher_refno, ivoucher_date, iadvance_amount, iadvance_amount, 0,
						true, iremarks, CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
		END IF;
		
		allow_sms := (SELECT sms_applicable FROM public.companys WHERE comp_id = icompany_id);
				
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno, CASE WHEN (allow_sms = true AND auto_sms = true) THEN true ELSE false END AS auto_sms FROM sms_settings WHERE sms_id = 7;
		RETURN NEXT icursor;
		
		IF (iregional)
		THEN
			CLOSE icursor;
		END IF;

	ELSIF (iflag = 4)  --select
	THEN
		OPEN icursor FOR
		SELECT
			AVD.*, COMP.comp_short, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(AVD.employee_id)) AS employee_name			
			FROM public.acc_voucher_detail AVD
				 INNER JOIN public.companys COMP ON COMP.comp_id = AVD.company_id
			WHERE AVD.acc_year = iacc_year AND AVD.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)  --delete
	THEN
		--create log
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>21, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);
		
		DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;	

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select payment acc
	THEN
		OPEN icursor FOR
		SELECT LEDGER.ledger_code, LEDGER.company_id, CONCAT(LEDGER.ledger_ename, CASE WHEN iregional = true AND COMP.comp_id is not null THEN CONCAT(' -- ',COMP.comp_short) END) AS ledger_ename
			FROM public.acc_ledgers LEDGER
				 LEFT JOIN public.companys COMP ON COMP.comp_id = LEDGER.company_id
				 INNER JOIN public.acc_groups ACCGROUP ON LEDGER.acc_group = any(string_to_array(ACCGROUP.sub_group_codes, ',')::int[])
			WHERE LEDGER.status = true AND LEDGER.active_status = true AND
				  ACCGROUP.group_id = CASE WHEN ivoucher_no = 0 THEN 13 WHEN ivoucher_no = 1 THEN 28 ELSE 12 END AND
				  CASE WHEN iregional = false THEN LEDGER.company_id IN (0, icompany_id) ELSE LEDGER.status END
			ORDER BY CASE LEDGER.ledger_code WHEN 100013 THEN 1 ELSE 2 END, LEDGER.ledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --duplicate check no
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND cheque_no = icheque_no AND cheque_status != 'Cheque Returned' AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) --deposit cheque
	THEN
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Deposited',
				deposit_date = ivoucher_date,
				opp_ledger_code = iopp_ledger_code,
				remarks = CONCAT(remarks, E'\n','Cheque Deposited On ', to_char(ivoucher_date, 'dd/MM/yy'), ' to Bank Acc :', (SELECT ledger_ename FROM acc_ledgers WHERE ledger_code = iopp_ledger_code), iremarks)
			WHERE
				acc_year = iacc_year AND voucher_no = ANY(string_to_array(iemployee_id,',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 9) --clear cheque
	THEN 				
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Cleared',
				cleared_date = ivoucher_date,
				remarks = CONCAT(remarks, E'\n', 'Cheque Cleared On ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE
				acc_year = iacc_year AND voucher_no = ivoucher_no
			RETURNING opp_ledger_code INTO iopp_ledger_code;

		UPDATE public.acc_vouchers
			SET voucher_date = ivoucher_date, bill_date = ivoucher_date, status = true
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		UPDATE public.acc_vouchers
			SET ledger_code = iopp_ledger_code
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code = 100002;

		UPDATE public.acc_vouchers
			SET opp_ledger_code = iopp_ledger_code
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND opp_ledger_code = 100002;

		UPDATE public.acc_pendings
			SET voucher_date = ivoucher_date, status = true
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		UPDATE public.acc_voucher_detail
			SET voucher_date = ivoucher_date
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			
		UPDATE public.acc_voucher_header
			SET voucher_date = ivoucher_date, bill_date = ivoucher_date
			WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 10)  --cheque bounced
	THEN
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Bounced',
				remarks = CONCAT(remarks, E'\n', 'Cheque Bounced ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 11)  --cheque return to customer
	THEN
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Canceled', status = false,
				remarks = CONCAT(remarks, E'\n', 'Cheque Canceled & Returned to Customer', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_pendings WHERE  acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--ledger closing balance
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS total_balance
			FROM public.acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id AND bill_date < ibill_date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--cheque bounce (journal entry)
	THEN
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Bounced',
				remarks = CONCAT(remarks, E'\n', 'Cheque Bounced ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			RETURNING ledger_code,  opp_ledger_code INTO iledger_code, iopp_ledger_code;
			
		voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 7);
		ivoucher_refno = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 7), '-', voucherslno);
	
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
			bill_refno, user_refno, ledger_code, opp_ledger_code, bill_amount, voucher_status,
			remarks, status, user_id, counter, session_id)
			VALUES (iacc_year, icompany_id, 7, voucherslno, ivoucher_date, ivoucher_refno, ivoucher_date,
					ivoucher_refno, ivoucher_refno, iledger_code, iopp_ledger_code, ivoucher_amount,
					true, iremarks, true, iuser_id, icounter, isession_id) RETURNING trans_id INTO ivoucher_no;
					
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, payment_mode, voucher_amount,
			cheque_no, cheque_date, remarks, user_id, status, user_refno, voucher_code,
			session_id, bank_refno, party_bank, party_accno, party_bankifsc)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, 'Cash',
					ivoucher_amount, '', ivoucher_date, iremarks, iuser_id, true, iuser_refno,
					7, isession_id, null, null, null, null);

		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucher_xml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, user_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 7, ivoucher_date, ivoucher_refno,
						ivoucher_date, ivoucher_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id, iuser_id);
		END LOOP;
		
		IF (iadvance_amount > 0)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, icompany_id, 7, ivoucher_date, ivoucher_refno, '', 'R', 0,
						'Cr', ivoucher_no, iledger_code, ivoucher_date, ivoucher_refno, ivoucher_date,
						iadvance_amount, iadvance_amount, true, ivoucher_refno, isession_id, iuser_id, iremarks);
		END IF;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
				
	ELSIF (iflag = 14)	--select cheque detail
	THEN
		OPEN icursor FOR
		SELECT * FROM acc_cheque_details WHERE voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


	
