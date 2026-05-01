--add column bags count in so management
--customer outstandings created days added copy grid 578
--add menu order n collection report in so menu

ALTER TABLE public.item_master
    ADD COLUMN item_barcode character varying COLLATE pg_catalog."default";
    
ALTER TABLE public.customers
    ADD COLUMN whatsapp_no character varying COLLATE pg_catalog."default";   
    
ALTER TABLE public.customers
    ADD COLUMN cust_notes character varying COLLATE pg_catalog."default";   
    
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (5, 559, $$lblWhatsApp$$, null, false, $$Whats App No$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (5, 560, $$lblNotes$$, null, false, $$Customer Notes$$, null);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (93, 'Customer ID', NULL);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (94, 'Whatsapp Url', NULL);
	
ALTER TABLE public.acc_ledgers
    ADD COLUMN whatsapp_no character varying COLLATE pg_catalog."default";	
    
ALTER TABLE public.suppliers
    ADD COLUMN whatsapp_no character varying COLLATE pg_catalog."default";  
    
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (183, 6, $$Addl Reports$$, null, true, 11, null, null, null, null);      	
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (184, 183, $$Monthwise Stock Balance$$, null, true, 1, null, null, null, null);	
	
update public.menu_master SET menu_name = $$SO Management$$ WHERE menu_id = 172;
update public.menu_widgets SET widget_visibility = false WHERE widget_no = 322;
	
UPDATE dropdown_list SET dropdown_sql = $$SELECT DISTINCT ITM.item_id, ITM.item_ename, ITM.item_code
	FROM public.sales_order_details SD
		 inner join public.item_master ITM ON ITM.item_id = SD.item_id
	WHERE SD.acc_year = 'iacc_year' AND SD.status = true AND SD.so_completed = false AND
		  CASE WHEN ivoucher_no = 0 THEN SD.status = true ELSE SD.voucher_no = ivoucher_no END
	ORDER BY ITM.item_ename;$$
WHERE dropdown_id = 5060;	
    
--test change selling bom items from purchase
    
--fchange selling

DROP FUNCTION public.fchange_selling;

CREATE OR REPLACE FUNCTION public.fchange_selling(
	iflag integer,
	iitem_id integer DEFAULT NULL::integer,
	iunit_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ieancode character varying DEFAULT NULL::character varying,
	ipricexml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE loyaltyPV   NUMERIC;
DECLARE icost_price NUMERIC;
DECLARE tempXML     XML;
DECLARE originalrec JSON;
DECLARE item_serial BIGINT;
DECLARE item_name   CHARACTER VARYING;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.batch_config, RATE.profit_type, RATE.roundoff, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			ITEM.item_tname, ITEM.item_ename, RATE.cost_price, RATE.sales_profita, RATE.sales_profitb, RATE.sales_profitc,
			RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.min_price, RATE.max_price, RATE.unit_id, UNIT.unit_desc,
			STK.stock AS curr_stock, EAN.ean_code AS barcode, RATE.child_conversion
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iunit_id != 0 THEN RATE.unit_id = iunit_id ELSE ITEM.item_status = true END)
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT unit_id, SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = iuser_id AND item_id = ITEM.item_id
						GROUP BY unit_id
				) AS STK ON STK.unit_id = RATE.unit_id
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = iitem_id LIMIT 1
				) EAN ON true
			WHERE
				ITEM.item_id = iitem_id
			ORDER BY
				ITEM.item_id, RATE.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE ITEM.status = true AND lower(EAN.ean_code) = lower(ieancode);
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--update
	THEN
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ipricexml))
		LOOP
			SELECT RATE.serial_id, ITEM.item_ename INTO item_serial, item_name
				FROM public.item_master ITEM
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				WHERE RATE.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND RATE.unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
				
			SELECT public.faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>item_serial) INTO originalrec;
		
			UPDATE public.item_unit_rates
				SET child_conversion = ((xpath('//conversion/text()', tempXML))[1]::text)::numeric,
					cost_price = ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric,
					sales_profita = ((xpath('//sales_profita/text()', tempXML))[1]::text)::numeric,
					sales_profitb = ((xpath('//sales_profitb/text()', tempXML))[1]::text)::numeric,
					sales_profitc = ((xpath('//sales_profitc/text()', tempXML))[1]::text)::numeric,
					sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
					sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
					sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
					min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric,
					max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
				
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>item_serial, ilog_keyname=>item_name, ioriginal_record=>originalrec, iuser_id=>iuser_id);						

			--IF EXISTS (SELECT 1 FROM public.item_master WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND batch_config = 1)
			--THEN
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE acc_year = iacc_year AND
						  item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;
			--END IF;

			loyaltyPV := (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
			IF (loyaltyPV > 0)
			THEN
				UPDATE public.item_master
					SET loyalty_pv = ((((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric - ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric) * loyaltyPV) / 100
					WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
			END IF;		
		END LOOP;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--purchase (used)
	THEN
		OPEN icursor FOR
		SELECT
			DISTINCT PD.item_slno, PD.item_id, PD.unit_id, UNIT.unit_desc, PD.cost_price, PD.sales_profita,
			PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb,
			PD.sales_pricec, PD.min_price, PD.max_price, RATE.profit_type, RATE.roundoff, ITEM.item_ename, ITEM.item_tname,
			RATE.cost_price AS old_cost, RATE.unit_slno, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
			FROM
				public.purchase_details PD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				PD.acc_year = iacc_year AND PD.voucher_no = iitem_id AND PD.status = true;
				--AND (PD.sales_pricea != PD.old_pricea OR PD.sales_priceb != PD.old_priceb OR PD.sales_pricec != PD.old_pricec);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--sub units (used)
	THEN
		OPEN icursor FOR
		WITH RECURSIVE CTE AS
		(   SELECT  t1.item_id,
         			t1.unit_id AS unit_from,
      				t2.unit_id AS unit_to,
       				CAST(t2.child_conversion AS DECIMAL(15, 2)) AS factor,
            		t1.child_conversion AS nextlevelfactor,
            		t1.unit_slno
    			FROM public.item_unit_rates t1
					INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno - 1 = t1.unit_slno
 				WHERE   t1.item_id = iitem_id

    		UNION ALL
    		SELECT  t1.item_id,
            		t2.unit_id as unit_from,
            		t1.unit_to AS unit_to,
            		CAST(t1.Factor * t1.nextlevelfactor AS DECIMAL(15, 2)) AS factor,
            		t2.child_conversion as nextlevelfactor,
            		t2.unit_slno
    			FROM    CTE t1
            		INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno = t1.unit_slno - 1
 				WHERE   t2.item_id = iitem_id
		)
		
		SELECT
			RATE.item_id, RATE.unit_id, UNIT.unit_desc, RATE.sales_profita, RATE.sales_profitb, ITEM.batch_config,
			RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.min_price,
			RATE.max_price, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.cost_price AS old_cost,
			CASE
				WHEN ipricexml::integer < RATE.unit_slno THEN CAST((ieancode::numeric / CTE.factor) AS DECIMAL(15,2))
				WHEN ipricexml::integer > RATE.unit_slno THEN CAST((ieancode::numeric * CTE.factor) AS DECIMAL(15,2))
			END AS cost_price
			FROM
				public.item_unit_rates RATE
				INNER JOIN public.item_master ITEM ON ITEM.item_id = RATE.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN CTE ON CTE.item_id = RATE.item_id 
						AND CASE
					   		WHEN ipricexml::integer < RATE.unit_slno THEN CTE.unit_from = iunit_id AND CTE.unit_to = RATE.unit_id
							WHEN ipricexml::integer > RATE.unit_slno THEN CTE.unit_from = RATE.unit_id AND CTE.unit_to = iunit_id
							END
			WHERE
				RATE.item_id = iitem_id AND RATE.unit_id != iunit_id
			ORDER BY
				RATE.unit_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--purchase (production items)
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PRODUCT.item_id, PRODUCT.unit_id, UNIT.unit_desc, ITEM.batch_config, RATE.profit_type,
			RATE.roundoff, RATE.sales_pricea, PUR.sales_profita, RATE.sales_priceb, PUR.sales_profitb, RATE.sales_pricec, PUR.sales_profitc,
			RATE.min_price, RATE.cost_price AS old_cost,
			((PUR.max_price * BOM.bom_qty) / PRODUCT.output_qty)::DECIMAL(15,2) AS max_price,
			((SUM(RAWUNIT.cost_price * RAW.bom_qty) / PRODUCT.output_qty) + PRODUCT.packing_cost + PRODUCT.other_charge)::DECIMAL(15,2) AS cost_price
		FROM
			public.purchase_details PUR
			INNER JOIN public.item_product_boms BOM ON BOM.bom_item_id = PUR.item_id AND BOM.bom_unit_id = PUR.unit_id
			INNER JOIN public.item_products PRODUCT ON PRODUCT.product_id = BOM.product_id
			INNER JOIN public.item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			 
			INNER JOIN public.item_product_boms RAW ON RAW.product_id = BOM.product_id
			INNER JOIN public.item_unit_rates RAWUNIT ON RAWUNIT.item_id = RAW.bom_item_id AND RAWUNIT.unit_id = RAW.bom_unit_id AND RAW.product_id = BOM.product_id
		WHERE
			PRODUCT.is_active = true AND PUR.acc_year = iacc_year AND PUR.voucher_no = iitem_id AND PUR.status = true
		GROUP BY
			PRODUCT.item_id, PRODUCT.unit_id, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PRODUCT.output_qty,
			BOM.bom_item_id, BOM.bom_qty, PRODUCT.packing_cost, PRODUCT.other_charge,
			RATE.sales_pricea, PUR.sales_profita, RATE.sales_priceb, PUR.sales_profitb, RATE.sales_pricec, PUR.sales_profitc,
			RATE.min_price, RATE.max_price, RATE.profit_type, RATE.roundoff, RATE.cost_price,
			PRODUCT.product_id, PUR.max_price,  ITEM.batch_config, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
		ORDER BY
			BOM.bom_item_id;--, PRODUCT.product_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--load items
	THEN
		OPEN icursor FOR
		SELECT RATE.item_id, RATE.unit_id
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			WHERE ITEM.status = true AND ITEM.item_status = true AND
				  CASE WHEN iitem_id > 0 THEN ITEM.item_group_id = iitem_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iunit_id > 0 THEN ITEM.item_category = iunit_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iuser_id > 0 THEN ITEM.item_section = iuser_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iacc_year::integer > 0 THEN ITEM.supplier_id = iacc_year::integer ELSE ITEM.item_status = true END AND
				  CASE WHEN iregional THEN ITEM.price_list = true ELSE ITEM.item_status = true END AND
				  CASE WHEN ipricexml::integer = 1 THEN RATE.unit_slno = 0 ELSE ITEM.item_status = true END
			ORDER BY ITEM.item_category, ITEM.item_group_id, ITEM.item_id, RATE.unit_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--change selling (purchase) used
	THEN
		OPEN icursor FOR
		SELECT
			PD.voucher_no, PD.item_id, PD.unit_id, ITEM.batch_config, PUR.invoice_no, PUR.invoice_date,
			RATE.profit_type, RATE.roundoff, RATE.unit_slno, SUP.sup_name,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			CASE WHEN iregional = true THEN ITEM.item_ename ELSE ITEM.item_tname END AS item_name,
			SUM(PD.recd_qty) AS recd_qty, UNIT.unit_desc, PD.cost_price, RATE.sales_profita, RATE.sales_pricea, RATE.child_conversion,
			RATE.sales_profitb, RATE.sales_priceb, RATE.sales_profitc, RATE.sales_pricec, PD.min_price, PD.max_price
			FROM
				public.purchase_details PD
				INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
				INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id				
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				PD.acc_year = iacc_year AND PUR.acc_year = iacc_year AND PD.status = true AND
				PUR.pur_date::date BETWEEN ieancode::date AND ipricexml::date
			GROUP BY
				PD.voucher_no, PD.item_id, PD.unit_id, ITEM.batch_config, PUR.invoice_no, PUR.invoice_date,
				RATE.profit_type, RATE.roundoff, RATE.unit_slno, SUP.sup_name, TAX.gst_rate, TAX.cess_perc,
				TAX.cess_unit, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PD.cost_price,
				RATE.sales_profita, RATE.sales_pricea, RATE.child_conversion, RATE.sales_profitb,
				RATE.sales_priceb, RATE.sales_profitc, RATE.sales_pricec, PD.min_price, PD.max_price, PD.item_slno
			ORDER BY
				PD.voucher_no, PD.item_slno;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 9)	--select mrp & price detail
	THEN
		OPEN icursor FOR
		SELECT cost_price, sales_pricea, sales_priceb, sales_pricec, max_price
			FROM public.stocks
			WHERE acc_year = iacc_year AND item_id = iitem_id AND unit_id = iunit_id AND max_price = ieancode::numeric
			ORDER BY stock_date DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--update bulk price level price
	THEN
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ipricexml))
		LOOP
			WITH RECURSIVE CTE AS (
				SELECT  t1.item_id, t2.unit_id AS unit_to,
       					CAST(t2.child_conversion AS DECIMAL(15, 2)) AS factor,
            			t1.child_conversion AS nextlevelfactor, t1.unit_slno
    				FROM public.item_unit_rates t1
						 INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno - 1 = t1.unit_slno
 					WHERE t1.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer

    			UNION ALL
				
    			SELECT  t1.item_id, t1.unit_to AS unit_to,
            			CAST(t1.Factor * t1.nextlevelfactor AS DECIMAL(15, 2)) AS factor,
            			t2.child_conversion as nextlevelfactor, t2.unit_slno
    				FROM CTE t1
            			 INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno = t1.unit_slno - 1
 					WHERE t2.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer
			)
			
			UPDATE public.item_unit_rates SET cost_price = (((xpath('//cost_price/text()', tempXML))[1]::text)::numeric/factor)::DECIMAL(15,2)
				FROM CTE
				WHERE CTE.unit_slno = 0 AND item_unit_rates.item_id = CTE.item_id AND item_unit_rates.unit_id = CTE.unit_to;
				
			UPDATE public.item_unit_rates SET cost_price = ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
		
			UPDATE public.item_unit_rates
				SET sales_pricea = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profita)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profita) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_pricea END,
					sales_priceb = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitb)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitb) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_priceb END,
					sales_pricec = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitc)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitc) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_pricec END,
					sales_priced = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitd)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitd) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_priced END
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
				
			UPDATE public.master_qtywise_rates
				SET sales_price = CASE WHEN IUR.profit_type = 'By %' THEN (ceil((IUR.cost_price + ((IUR.cost_price * profit_rate)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN IUR.profit_type = 'By Rs' THEN (ceil((IUR.cost_price + profit_rate) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_price END
				FROM public.item_unit_rates IUR
				WHERE master_qtywise_rates.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND IUR.item_id = master_qtywise_rates.item_id AND IUR.unit_id = master_qtywise_rates.unit_id;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--fpurchase   

DROP FUNCTION public.fpurchase;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no integer DEFAULT NULL::integer,
	ihold_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ipur_no character varying DEFAULT NULL::character varying,
	ipur_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipur_supplier integer DEFAULT NULL::integer,
	iinvoice_no character varying DEFAULT NULL::character varying,
	iinvoice_date date DEFAULT NULL::date,
	iinvoice_amt numeric DEFAULT NULL::numeric,
	ipo_voucher integer DEFAULT NULL::integer,
	ipo_no character varying DEFAULT NULL::character varying,
	ipo_date date DEFAULT NULL::date,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	ipaid_flag character varying DEFAULT NULL::character varying,
	ipay_due_date date DEFAULT NULL::date,
	ibill_type character varying DEFAULT NULL::character varying,
	igross_amt numeric DEFAULT NULL::numeric,
	itax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	isch_disc_amt numeric DEFAULT NULL::numeric,
	iaddl_disc_amt1 numeric DEFAULT NULL::numeric,
	iaddl_disc_amt2 numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ipayable_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	ipur_value numeric DEFAULT NULL::numeric,
	ipur_diff_amt numeric DEFAULT NULL::numeric,
	itransport_name character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	idriver_name character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	iloadman_bata_type character varying DEFAULT NULL::character varying,
	iloadman_bata numeric DEFAULT NULL::numeric,
	iloadman_bata_amt numeric DEFAULT NULL::numeric,
	ipur_agent integer DEFAULT NULL::integer,
	iagent_comm numeric DEFAULT NULL::numeric,
	iagent_comm_type character varying DEFAULT NULL::character varying,
	iagent_comm_amt numeric DEFAULT NULL::numeric,
	imiller_comm numeric DEFAULT NULL::numeric,
	imiller_comm_type character varying DEFAULT NULL::character varying,
	imiller_comm_amt numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iopp_ledger integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	idetailxml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iownfreight_charge numeric DEFAULT NULL::numeric,
	ireal_purchase boolean DEFAULT NULL::boolean,
	ifreight_affect_cd boolean DEFAULT NULL::boolean,
	ireverse_charge boolean DEFAULT NULL::boolean,
	iprepared character varying DEFAULT NULL::character varying,
	icdaffect_tax boolean DEFAULT NULL::boolean,
	itcs_perc numeric DEFAULT NULL::numeric,
	itcs_amt numeric DEFAULT NULL::numeric,
	ipurchase_rcid integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	itransporter_id integer DEFAULT NULL::integer,
	ilog_remarks character varying DEFAULT NULL::character varying,
	ipurchase_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE voucherslno INTEGER;
DECLARE purid       INTEGER;
DECLARE ixml		XML;
DECLARE batchxml	XML;

DECLARE purrec      RECORD;
DECLARE temprec     RECORD;
DECLARE tempstkrec  RECORD;
DECLARE purchaseqty NUMERIC;
DECLARE balanceqty  NUMERIC;
DECLARE stkarray    BIGINT[];

DECLARE otherstate  BOOLEAN;
DECLARE closeorder	BOOLEAN;
DECLARE loyaltypv	NUMERIC;
DECLARE godownid    INTEGER;

DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP, public.suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ipurchase_type = 'Inward') THEN MIN(godown_id) END FROM public.godowns, public.configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);

		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ihold_id;
		
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
			ipur_no = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
							 (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);
			SELECT false AS copy_status INTO purrec;
		
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 3, ivoucher_no, voucherslno, ipur_date,
						ipur_no, iinvoice_date, iinvoice_no, ipayable_amt, ipur_supplier, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.gate_inward_dtl
				SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
				FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
				WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
			UPDATE public.gate_inward
				SET gatinv_completed = false
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);				
			
			UPDATE public.purchase_order_details
				SET del_qty = del_qty - (PUR.recd_qty + PUR.free_qty),
					po_completed = CASE WHEN (del_qty - (PUR.recd_qty + PUR.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
				FROM public.purchase_details PUR
				WHERE purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PUR.po_detail_id AND
					  PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true;

			UPDATE public.purchase_orders
				SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
					del_items_count = POD.del_items_count
				FROM
					public.purchases PUR
					INNER JOIN LATERAL(
						SELECT coalesce(COUNT(*), 0) AS del_items_count
							FROM public.purchase_order_details
							WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
					) POD ON true
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true AND
					  purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
			UPDATE public.acc_voucher_header
				SET	voucher_date = ipur_date, bill_date	= iinvoice_date, bill_refno = iinvoice_no,
					bill_amount = ipayable_amt, ledger_code = ipur_supplier, user_id = iuser_id,
					counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
				
			SELECT * INTO purrec FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
		END IF;
		
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 29 AND conf_value = 'Yes' AND iremarks != '')
		THEN
			INSERT INTO public.acc_ledger_notes(
				voucher_no, voucher_date, ledger_code, ledger_notes, user_id, counter, status)
				VALUES (ivoucher_no, ipur_date, ipur_supplier, iremarks, iuser_id, icounter, true);
		END IF;
		
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id, purchase_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipur_date, ipur_no, ipur_supplier, ipo_voucher, ipo_no,
				   	ipo_date, iinvoice_no, iinvoice_date, iinvoice_amt, iitems_count, ibags_count, itotal_weight,
				   	igross_amt, itax_amt, icess_amt, iitem_disc_amt, isch_disc_amt, iaddl_disc_amt1,
				   	iaddl_disc_amt2, icash_disc_perc, icash_disc_amt, icdaffect_tax, iround_off, ipayable_amt,
				   	ifreight_charge, iownfreight_charge, ifreight_affect_cd, iloading_charge, iother_charge,
				   	string_to_array(iloadman_id, ',')::int[], iloadman_bata_type, iloadman_bata,
			 		iloadman_bata_amt, ipur_agent, iagent_comm, iagent_comm_type, iagent_comm_amt,
					imiller_comm, imiller_comm_type, imiller_comm_amt, ipur_value, ipur_diff_amt,
					itransport_name, ivehicle_no, idriver_name, ireal_purchase, ibill_type, ipaid_flag,
					ipay_due_date, ireverse_charge, iremarks, true, iuser_id, icounter, itcs_perc, itcs_amt,
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id, ipurchase_type) RETURNING pur_id INTO purid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					

		IF (ibill_type = 'Credit')
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status, user_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, 'P', 0, 'Cr', ivoucher_no,
						ipur_supplier, iinvoice_date, iinvoice_no, ipay_due_date, ipayable_amt, ipayable_amt,
						true, CASE WHEN ireal_purchase THEN 'A/C' ELSE '' END);
		END IF;

		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, iinvoice_date,
					   iinvoice_no, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;

		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml)) 
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.purchase_details(
					voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec, bag_amt, stk_avg_cost,
					calc_avg_cost, disc_qty, inward_no, inward_qty, service_item)
					VALUES(ivoucher_no, purid, iacc_year, ((xpath('//poid/text()', ixml))[1]::text)::integer,						   
					 	  	((xpath('//poqty/text()', ixml))[1]::text)::numeric, ((xpath('//porate/text()', ixml))[1]::text)::numeric,
					 	  	((xpath('//slno/text()', ixml))[1]::text)::integer, (xpath('//barcode/text()', ixml))[1],
					 	  	((xpath('//itemid/text()', ixml))[1]::text)::integer, ((xpath('//unitid/text()', ixml))[1]::text)::integer,
					 		((xpath('//weight/text()', ixml))[1]::text)::numeric,
						    (CASE WHEN ((xpath('//godownid/text()', batchxml))[1]::text)::integer = 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
						   --(CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
					 		((xpath('//stock/text()', ixml))[1]::text)::numeric, ((xpath('//batchdate/text()', batchxml))[1]::text)::date,
					 		(xpath('//batchno/text()', batchxml))[1], (xpath('//serialNo/text()', batchxml))[1], 
					 		((xpath('//expirydate/text()', batchxml))[1]::text)::date, ((xpath('//billqty/text()', ixml))[1]::text)::numeric,
					 		((xpath('//qty/text()', batchxml))[1]::text)::numeric, ((xpath('//freeqty/text()', batchxml))[1]::text)::numeric,
					 		((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//disperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//disamt/text()', ixml))[1]::text)::numeric, ((xpath('//schperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//schamt/text()', ixml))[1]::text)::numeric, ((xpath('//adisamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cdperc/text()', ixml))[1]::text)::numeric, ((xpath('//cdamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//gross/text()', ixml))[1]::text)::numeric, ((xpath('//taxperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//taxamt/text()', ixml))[1]::text)::numeric, 
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxamt/text()', ixml))[1]::text)::numeric END,
					 		((xpath('//cessperc/text()', ixml))[1]::text)::numeric, ((xpath('//cessunit/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric,
					 		((xpath('//diffqty/text()', ixml))[1]::text)::numeric, ((xpath('//diffamt/text()', ixml))[1]::text)::numeric,					 
					 		((xpath('//supfreight/text()', ixml))[1]::text)::numeric, ((xpath('//loading/text()', ixml))[1]::text)::numeric,
					 		((xpath('//unloading/text()', ixml))[1]::text)::numeric, ((xpath('//others/text()', ixml))[1]::text)::numeric,
					 		((xpath('//ownfreight/text()', ixml))[1]::text)::numeric, ((xpath('//commision/text()', ixml))[1]::text)::numeric,
					 		((xpath('//cost/text()', ixml))[1]::text)::numeric, ((xpath('//ratewot/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profita/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitc/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					 		((xpath('//mrp/text()', ixml))[1]::text)::numeric, ((xpath('//min/text()', ixml))[1]::text)::numeric,
					 		(xpath('//remarks/text()', ixml))[1], true, ((xpath('//old_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//old_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//old_pricec/text()', ixml))[1]::text)::numeric,
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric, ((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric,
						    ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//disc_qty/text()', ixml))[1]::text)::numeric,
						  	((xpath('//inward_no/text()', ixml))[1]::text)::bigint, ((xpath('//inward_qty/text()', ixml))[1]::text)::numeric,
						    (xpath('//service_item/text()', ixml))[1]::text);
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 3, ivoucher_no, icompany_id, ipur_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipur_date, ipur_no, 'N', ((xpath('//gross/text()', ixml))[1]::text)::numeric - CASE WHEN icdaffect_tax THEN ((xpath('//cdamt/text()', ixml))[1]::text)::numeric ELSE 0 END,
						((xpath('//taxperc/text()', ixml))[1]::text)::numeric, 
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//taxamt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ipayable_amt,
						((xpath('//slno/text()', ixml))[1]::text)::integer,
						((xpath('//itemid/text()', ixml))[1]::text)::integer,
						((xpath('//unitid/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cessperc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric, 0);
			--update pv
			IF (loyaltypv < 0) THEN
				UPDATE public.item_master SET loyalty_pv = ((xpath('//loyalty_pv/text()', ixml))[1]::text)::numeric WHERE item_id = ((xpath('//itemid/text()', ixml))[1]::text)::integer;
			END IF;
		END LOOP;
		
		IF (ipurchase_type = 'Direct')
		THEN
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 		PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 		PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 		PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks, (PD.recd_qty+PD.free_qty)
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM public.purchase_details PD
			 			 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND STK.voucher_no = PD.voucher_no
			 		WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND ITEM.service_item = false);
					
		ELSIF (ipurchase_type = 'Inward')
		THEN
			FOR temprow IN
				SELECT PD.pur_det_id, PD.inward_no, PD.item_id, PD.unit_id, PD.recd_qty, PD.inward_no, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				purchaseqty = temprow.recd_qty;
				balanceqty = 0;
				
				FOR tempstkrec IN
        			SELECT *, (inwdtl_qty+inwdtl_adj_qty) AS stock FROM public.gate_inward_dtl WHERE inwdtl_acc_year = iacc_year AND inwdtl_voucher_no = temprow.inward_no AND inwdtl_item_id = temprow.item_id AND inwdtl_unit_id = temprow.unit_id
				LOOP
					IF (purchaseqty <= tempstkrec.stock)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					UPDATE public.gate_inward_dtl
						SET inwdtl_adj_qty = (inwdtl_adj_qty - balanceqty),
							inwdtl_completed = CASE WHEN (inwdtl_qty + inwdtl_adj_qty - balanceqty) = 0 THEN true ELSE false END
						WHERE inwdtl_acc_year = iacc_year AND inwdtl_det_id = tempstkrec.inwdtl_det_id;
						
					INSERT INTO public.gate_inward_postings(
						post_date, post_acc_year, post_company_id, post_pur_voucher_no, post_pur_det_id, post_pur_godown_id, post_inw_voucher_no, post_inw_det_id, post_inw_qty)
						VALUES (NOW(), iacc_year, icompany_id, ivoucher_no, temprow.pur_det_id, tempstkrec.inwdtl_godown_id,
								temprow.inward_no, tempstkrec.inwdtl_det_id, -balanceqty);
				END LOOP;
				
				IF (purchaseqty > 0)
				THEN
					RAISE EXCEPTION  '%1 ==> inward qty is not sufficient to purchase', temprow.item_ename;
					RETURN;
				END IF;
				
			END LOOP;
			
			UPDATE public.gate_inward
				SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
				FROM (SELECT INW.inwdtl_voucher_no, count(*) filter (where INW.inwdtl_completed = false) AS status
					  	FROM public.purchase_details PD
					  		 INNER JOIN public.gate_inward_dtl INW ON INW.inwdtl_voucher_no = PD.inward_no
					  	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND INW.inwdtl_acc_year = iacc_year
					 	GROUP BY INW.inwdtl_voucher_no) AA
					WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no = AA.inwdtl_voucher_no;
				
		END IF;
		
		purchaseqty = 0;
		balanceqty = 0;
			
		IF (loyaltypv > 0)
		THEN
			UPDATE public.item_master
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND item_master.item_id = PD.item_id;
		END IF;
		
		UPDATE public.purchase_order_details
			SET del_qty = del_qty + (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty + (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
			WHERE purchase_order_details.acc_year = iacc_year AND PD.status = true AND
				  purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = CASE WHEN closeorder = true THEN true ELSE (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END) END,
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND
				purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;				

		--Update sales price automatically when purchase made
		iremarks := (SELECT price_fixing FROM public.companys WHERE comp_id = icompany_id);
		IF (iremarks = 'Update Sales Price When Purchase')
		THEN			
			FOR temprow IN
				SELECT PD.item_id, PD.unit_id, PD.cost_price, PD.sales_profita, PD.sales_profitb,
					   PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec, PD.max_price,
					   PD.min_price, RATE.serial_id, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				SELECT faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>temprow.serial_id) INTO originalrec;
				UPDATE public.item_unit_rates
					SET cost_price = temprow.cost_price, sales_profita = temprow.sales_profita,
						sales_profitb = temprow.sales_profitb, sales_profitc = temprow.sales_profitc,
						sales_pricea = temprow.sales_pricea, sales_priceb = temprow.sales_priceb,
						sales_pricec = temprow.sales_pricec, max_price = temprow.max_price,
						min_price = temprow.min_price
					WHERE item_id = temprow.item_id AND unit_id = temprow.unit_id;
				PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>temprow.serial_id, ilog_keyname=>temprow.item_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END LOOP;
		ELSIF (/*iremarks = 'Open Change Selling when Purchase' OR*/ iremarks = 'Update Only Cost Price When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = PD.cost_price
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no AND
				      item_unit_rates.item_id = PD.item_id AND item_unit_rates.unit_id = PD.unit_id;
		END IF;
		
		--change selling price of exisiting mrp based stocks
		UPDATE public.stocks
			SET sales_pricea = PD.sales_pricea, sales_priceb = PD.sales_priceb, sales_pricec = PD.sales_pricec
			FROM public.purchase_details PD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			WHERE PD.acc_year = iacc_year AND PD.status = true AND ITEM.batch_config != 2 AND
				  PD.voucher_no = ivoucher_no AND stocks.item_id = PD.item_id AND
				  stocks.unit_id = PD.unit_id AND stocks.max_price = PD.max_price;
				
		--packing item stock updation
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			FOR temprec IN
				SELECT PACK.item_id AS packing_itemid, PACK.item_ename, PD.recd_qty
					FROM public.purchase_details PD
					     INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
						 INNER JOIN public.item_master PACK ON PACK.item_id = ANY(ITEM.packing_item)
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.packing_item is not null
    		LOOP
				purchaseqty = temprec.recd_qty;
				balanceqty = 0;
				
				SELECT CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END,
					   STOCK.total_stock
					INTO stkarray, iround_off
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS total_stock
							FROM stocks
							WHERE acc_year = iacc_year AND godown_id = ipur_supplier AND item_id = temprec.packing_itemid
						)STOCK;
						
				IF (stkarray is null OR iround_off < purchaseqty) THEN
					RAISE EXCEPTION  '%1 ==> Packing item not having enough stock, available stock = %', temprec.item_ename, iround_off;
					RETURN;
				END IF;
						
				FOR tempstkrec IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (purchaseqty <= tempstkrec.stock OR stkarray[array_length(stkarray, 1)] = tempstkrec.stock_id)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					INSERT INTO public.delivery
						(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno,
						 bill_refno, stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price,
						 pur_price_wot, batch_no)
						VALUES (ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no,
								iinvoice_no, tempstkrec.stock_id, tempstkrec.godown_id, tempstkrec.item_id,
								tempstkrec.unit_id, -balanceqty, tempstkrec.cost_price, tempstkrec.sales_pricea,
								tempstkrec.pur_price_wot, tempstkrec.batch_no);
								
					UPDATE stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = iacc_year AND stock_id = tempstkrec.stock_id;
						
			 		EXIT WHEN purchaseqty = 0;
				END LOOP;
			END LOOP;
		END IF;
		
		--sticker printing from purchase entry
		ireal_purchase = false;
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 27 AND conf_value = 'Yes')
		THEN
			SELECT ITEM.barcode_sticker INTO ireal_purchase
				FROM public.purchase_details PUR
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND ITEM.barcode_sticker = true LIMIT 1;
		END IF;
		
		--change bom price from purchase entry
		ireverse_charge = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 15 AND conf_value = 'Yes')
		THEN
			SELECT true INTO ireverse_charge
				FROM public.purchase_details PUR
					 INNER JOIN public.item_product_boms RAW ON RAW.bom_item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no LIMIT 1;
		END IF;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO ipurchase_type
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', ipurchase_type;
			RETURN;
		END IF;
		
		--ACCOUNT PENDING VERIFICATION
		IF (ibill_type = 'Credit')
		THEN
			IF NOT EXISTS (SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND payable = ipayable_amt)
			THEN
				RAISE EXCEPTION  'ACCOUNT PENDING INSERT NOT FOUND';
				RETURN;
			END IF;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.recd_qty+DTL.free_qty) INTO ibags_count
			FROM public.purchase_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
		SELECT SUM(DEL.item_qty) INTO itotal_weight
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
		IF (ipurchase_type = 'Direct' AND (ibags_count != coalesce(itotal_weight,0)))
		THEN
			RAISE EXCEPTION  'Purchase Qty: %, Delivery Qty: %', ibags_count, itotal_weight;
			RETURN;
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ipur_no AS pur_no, ireal_purchase AS print_sticker,
			   ireverse_charge AS bom_price, (CASE WHEN iremarks = 'Open Change Selling when Purchase' THEN true ELSE false END) AS update_price;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) -- select purchase
	THEN
		OPEN icursor FOR
		SELECT PUR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS supplier_name,
			   LMAN.loadman_name, AGENT.agent_name			
			FROM public.purchases PUR
				 INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				 LEFT JOIN public.purchase_agents AGENT ON AGENT.agent_id = PUR.pur_agent
				 LEFT JOIN LATERAL (
					SELECT array_to_string(array_agg(emp_name), ',') AS loadman_name
						FROM public.employee_master WHERE emp_id = ANY(PUR.loadman_id)
				 ) LMAN ON true
			WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) -- purchase detail
	THEN
		OPEN icursor FOR
		SELECT PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
			   PD.billed_qty, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty, PD.unit_id, PD.item_rate,
			   PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
			   PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
			   PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
			   PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
			   PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
			   PD.stk_avg_cost, PD.calc_avg_cost, PD.disc_qty, PD.inward_qty, PD.inward_no,
			   PD.max_price, PD.min_price, PD.remarks, PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code,
			   ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count, RATE.profit_type, RATE.roundoff,
			   CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, PD.bag_amt,
			   PD.old_pricea, PD.old_priceb, PD.old_pricec, '' AS po_item_name, '' AS rate_kg, ITEM.item_code,
			   PD.service_item, NULLIF(count(*), 1) AS item_rows, ITEM.loyalty_pv
			FROM
				public.purchase_details PD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
			WHERE
				PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			GROUP BY
				PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
				PD.billed_qty, PD.unit_id, PD.item_rate, ITEM.item_tname, ITEM.item_ename, PD.old_pricea, PD.old_priceb,
				PD.old_pricec, PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
				PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
				PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
				PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
				PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
				ITEM.item_code, PD.stk_avg_cost, PD.calc_avg_cost, PD.max_price, PD.min_price, PD.remarks, ITEM.loyalty_pv,
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config, PD.disc_qty, PD.service_item,
				PD.inward_qty, PD.inward_no, UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count, ITEM.service_item
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) -- delete 
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
		UPDATE public.purchase_order_details
			SET del_qty = del_qty - (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty - (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
		UPDATE public.gate_inward_dtl
			SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
			FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
			WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
		UPDATE public.gate_inward
			SET gatinv_completed = false
			WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);								
				 
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
		
		--DELETE FROM purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 3, pur_date, invoice_no, payable_amt, pur_supplier, current_date, iremarks, user_id, iuser_id
				FROM purchases
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE public.purchase_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.purchases SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING invoice_no INTO iinvoice_no;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, iuser_id=>iuser_id, ilog_remarks=>iremarks);		

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
	
	ELSIF (iflag = 5) -- podetail ss
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS po_item_name,
			DETAIL.po_detail_id, DETAIL.batch_no, (DETAIL.po_qty - DETAIL.del_qty) AS pending_qty, DETAIL.unit_id, UNIT.unit_desc,
			(DETAIL.item_rate/DETAIL.item_weight) AS rate_kg, DETAIL.batch_no, to_char(DETAIL.batch_date, 'dd/MM/yyyy') AS batch_date
		FROM
			public.purchase_order_details DETAIL			
			INNER JOIN public.item_master ITEM ON ITEM.item_id = DETAIL.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = DETAIL.unit_id
		WHERE
			DETAIL.po_detail_id = icompany_id;
		RETURN NEXT icursor;
				 
	ELSIF (iflag = 6)	--Select Supplier
	THEN
		OPEN icursor FOR
		SELECT SUP.credit_days, SUP.cash_disc_perc,
			   (SELECT COUNT(*) FROM public.purchase_orders WHERE acc_year = iacc_year AND supplier_id = SUP.sup_id AND po_completed = false AND status = true) AS pocount,
			   (SELECT COUNT(*) FROM public.acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount
			FROM public.suppliers SUP
			WHERE SUP.sup_id = ipur_supplier;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 7)	--select po
	THEN
		OPEN icursor FOR
		SELECT 
			PO.voucher_no, PO.po_no, PO.po_date, PO.agent_id,
			(SELECT agent_name FROM purchase_agents WHERE agent_id = PO.agent_id)
			FROM 
				purchase_orders PO
			WHERE
				PO.acc_year = iacc_year AND PO.voucher_no = ipo_voucher AND PO.status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 8)	--select po detail
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, po_det_id
			FROM purchase_order_details
			WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND po_completed = false AND status = true
			ORDER BY item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 9) --find existing invoiceno
	THEN
		OPEN icursor FOR
		SELECT 1 FROM purchases WHERE acc_year = iacc_year AND company_id = icompany_id AND pur_supplier = ipur_supplier AND lower(invoice_no) = lower(iinvoice_no) AND voucher_no != ivoucher_no AND status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 10)	--item detail
	THEN
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			SELECT SUM(IUR.cost_price) AS cost_price INTO iother_charge
				FROM public.item_master ITEM
		 			 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ANY(ITEM.packing_item)
				WHERE ITEM.item_id = ibags_count;
		END IF;
	
		SELECT true INTO ifreight_affect_cd FROM public.ean_codes WHERE lower(ean_code) = lower(iinvoice_no);
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ipo_voucher > 0 THEN POD.item_rate ELSE PUR.item_rate END AS item_rate,
			CASE WHEN ipo_voucher > 0 THEN POD.disc_perc ELSE PUR.disc_perc END AS disc_perc,
			CASE WHEN ipo_voucher > 0 THEN POD.sch_disc_perc ELSE PUR.sch_disc_perc END AS sch_disc_perc,
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code, ITEM.loyalty_pv,
			ITEM.shortage_qty, ITEM.item_com_code, ITEM.batch_config, RATE.profit_type, RATE.sales_profita,
			RATE.sales_profitb, RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec,
			RATE.min_price, RATE.max_price, RATE.unit_id, RATE.roundoff, UNIT.unit_desc, UNIT.decimal_count,
			UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.godown_id, GDN.godown_name,
			ifreight_affect_cd AS eancode, EAN.ean_code AS barcode, STK.total_stock, STK.toal_cost, RATE.cost_price,
			iother_charge AS bag_cost, CASE WHEN ITEM.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND CASE WHEN iitems_count > 0 THEN RATE.unit_id = iitems_count ELSE RATE.unit_slno = 0 END
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
				LEFT JOIN LATERAL (
					SELECT PD.item_rate, PD.disc_perc, PD.sch_disc_perc
						FROM public.purchase_details PD
							 INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
						WHERE PUR.company_id = icompany_id AND PD.item_id = RATE.item_id AND unit_id = RATE.unit_id AND PUR.status = true
						ORDER BY PUR.invoice_date DESC LIMIT 1
				) PUR ON true
				LEFT JOIN LATERAL (
					SELECT (po_qty - del_qty) AS order_qty, free_qty, item_rate, disc_perc,
							sch_disc_perc, po_det_id
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND status = true AND
							  CASE WHEN ipayable_amt > 0 THEN po_det_id = ipayable_amt ELSE item_id = RATE.item_id AND unit_id = RATE.unit_id END
				) POD ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = ibags_count LIMIT 1
				) EAN ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS total_stock, CASE WHEN SUM(stock) > 0 THEN SUM(stock*cost_price)/SUM(stock) ELSE 0 END AS toal_cost
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_no != ivoucher_no AND item_id = RATE.item_id AND unit_id = RATE.unit_id
				) STK ON true
			WHERE
				ITEM.item_id = ibags_count;
					 
	ELSIF (iflag = 11)	--insert barcode
	THEN
		INSERT INTO public.ean_codes(
			item_id, item_unit, ean_code, status)
			VALUES (ibags_count, iitems_count, iinvoice_no, true);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	----existence of payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT PD.item_slno, PD.godown_id, GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date,
			   PD.expiry_date, PD.recd_qty, PD.free_qty
			FROM public.purchase_details PD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = PD.godown_id
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			ORDER BY PD.item_slno, PD.pur_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--copy invoice
	THEN
		IF EXISTS (SELECT 1 FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND copy_status = true)
		THEN
			RAISE EXCEPTION 'This invoice detail already copied';
			return;
		END IF;
		
		SELECT pur_supplier, pur_date, invoice_no INTO ipur_supplier, ipur_date, iinvoice_no FROM purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
		ipur_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);	
	
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			(SELECT acc_year, icompany_id, voucher_code, voucher_no, voucherslno, voucher_date,			 
				ipur_no, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter
			 	FROM acc_voucher_header
				WHERE acc_year = iacc_year AND trans_id = ipo_voucher) RETURNING trans_id INTO ivoucher_no;
						
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id)
			(SELECT ivoucher_no, acc_year, icompany_id, pur_date, ipur_no, pur_supplier, 0, 0, po_date,
				invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt,
			 	tax_amt, cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2,
			 	cash_disc_perc, cash_disc_amt, cdaffect_tax, round_off, payable_amt, freight_charge,
			 	ownfreight_charge, freight_affect_cd, loading_charge, other_charge, loadman_id,
			 	loadman_bata_type, loadman_bata, loadman_bata_amt, pur_agent, agent_comm, agent_comm_type,
			 	agent_comm_amt, miller_comm, miller_comm_type, miller_comm_amt, pur_value, pur_diff_amt,
			 	transport_name, vehicle_no, driver_name, true, bill_type, paid_flag, pay_due_date,
			 	reverse_charge, remarks, status, user_id, counter, tcs_perc, tcs_amt, purchase_rcid, session_id
				FROM purchases
				WHERE acc_year = iacc_year AND voucher_no = ipo_voucher) RETURNING pur_id INTO purid;			

			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, trans_type,
					on_acc_no, cr_dr, ivoucher_no, ledger_code, bill_date, bill_refno, due_date, bill_amount,
					payable, status
					FROM acc_pendings
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND cr_dr = 'Cr');
				
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id
					FROM acc_vouchers
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
				
			INSERT INTO public.purchase_details(
				voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
				item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
				expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
				sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
				cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
				cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
				other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
				sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
				min_price, remarks, status, old_pricea, old_priceb, old_pricec)
				(SELECT ivoucher_no, purid, acc_year, 0, 0, 0, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec
					FROM purchase_details
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
					
		INSERT INTO stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT ivoucher_no, acc_year, ipur_date, icompany_id, pur_det_id, ipur_no, item_eancode,
			 	godown_id, item_id, unit_id, (recd_qty+free_qty), cost_price, sales_pricea,
			 	sales_priceb, sales_pricec, max_price, min_price, pur_price_wot, batch_date,
			 	batch_no, serial_no, expiry_date, remarks
				FROM purchase_details
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM purchase_details PD
			 		 INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   											   STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		UPDATE purchases SET copy_status = true WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 21)	--complete ledger note
	THEN
		UPDATE acc_ledger_notes SET status = false WHERE note_id = icompany_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--copy company
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND comp_id != icompany_id ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_purchase, ITEM.item_ename, ITEM.item_status
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(iinvoice_no) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--check has return
	THEN
		OPEN icursor FOR
		SELECT true FROM public.purchase_return WHERE pur_voucherno = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--hold purchase
	THEN
		IF EXISTS (SELECT 1 FROM public.inv_hold_list WHERE hld_id = ivoucher_no)
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.inv_hold_list(
			hld_date, hld_id, hld_comp_id, hld_party_name, hld_refno, hld_lines, hld_user, hld_counter, hld_data, hld_status, hld_reason, hld_voucher)
			VALUES (NOW(), default, icompany_id, itransport_name, iinvoice_no, iitems_count, ivehicle_no,
					icounter, idetailxml::json, true, 'suspended', 3);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--select held list
	THEN
		OPEN icursor FOR
		SELECT * FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)	--auto populate hold invoice
	THEN
		OPEN icursor FOR
		SELECT hld_id FROM public.inv_hold_list WHERE hld_voucher = 3 AND hld_counter = icounter AND hld_status = true ORDER BY hld_date ASC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)	--delete hold invoice
	THEN
		DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29)	--check is any stock modified
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.stocks WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND stock != stock_recd;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;

 
--fschemeprogram
DROP FUNCTION public.fschemeprogram;

CREATE OR REPLACE FUNCTION public.fschemeprogram(
	iflag integer DEFAULT NULL::integer,
	ips_id integer DEFAULT NULL::integer,
	ips_name character varying DEFAULT NULL::character varying,
	ips_start timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ips_end timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ips_active boolean DEFAULT NULL::boolean,
	ips_type character varying DEFAULT NULL::character varying,
	ips_bill_type character varying DEFAULT NULL::character varying,
	ips_cust_settings character varying DEFAULT NULL::character varying,
	ips_customers character varying DEFAULT NULL::character varying,
	ips_company integer DEFAULT NULL::integer,
	ips_item_settings character varying DEFAULT NULL::character varying,
	iis_coupon boolean DEFAULT NULL::boolean,
	ips_min_qty numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	iitemxml character varying DEFAULT NULL::character varying,
	iofferxml character varying DEFAULT NULL::character varying,
	ips_apl_taxable boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.promotion_schemes WHERE ps_id = ips_id)
		THEN
			INSERT INTO public.promotion_schemes
				(ps_name, ps_active, ps_company, ps_start, ps_end, ps_bill_type, ps_type, ps_cust_settings,
				 ps_item_settings, ps_customers, ps_min_qty, is_coupon, ps_apl_taxable)
				VALUES (ips_name, ips_active, ips_company, ips_start, ips_end, ips_bill_type, ips_type, ips_cust_settings,
						ips_item_settings, string_to_array(ips_customers, ',')::int[], ips_min_qty, iis_coupon, ips_apl_taxable) RETURNING ps_id INTO ips_id;
		ELSE
			DELETE FROM public.promotion_items WHERE ps_id = ips_id;
			DELETE FROM public.promotion_offers WHERE ps_id = ips_id;
		
			UPDATE public.promotion_schemes
				SET ps_name = ips_name, ps_active = ips_active, ps_company = ips_company, ps_start = ips_start,
					ps_end = ips_end, ps_bill_type = ips_bill_type, ps_type = ips_type,
					ps_cust_settings = ips_cust_settings, ps_item_settings = ips_item_settings,
					ps_customers = string_to_array(ips_customers, ',')::int[], ps_min_qty = ips_min_qty,
					is_coupon = iis_coupon, ps_apl_taxable = ips_apl_taxable
				WHERE ps_id = ips_id;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitemxml))
		LOOP		
			INSERT INTO public.promotion_items
				(ps_id, promotion_item, promotion_uom, disc_qty)
				VALUES (ips_id, ((xpath('//promotion_item/text()', ixml))[1]::text)::integer, ((xpath('//promotion_uom/text()', ixml))[1]::text)::integer,
						((xpath('//disc_qty/text()', ixml))[1]::text)::NUMERIC);		
		END LOOP;
		
		FOREACH ixml in array xpath('//PrizeList', XMLPARSE(CONTENT iofferxml))
		LOOP
			INSERT INTO public.promotion_offers
				(ps_id, start_qty, end_qty, each_qty, ps_item, ps_unit, free_qty, disc_perc, disc_amt, is_repeated)
				VALUES (ips_id, ((xpath('//start_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//end_qty/text()', ixml))[1]::text)::numeric, ((xpath('//each_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//ps_item/text()', ixml))[1]::text)::integer, ((xpath('//ps_unit/text()', ixml))[1]::text)::integer,
						((xpath('//free_qty/text()', ixml))[1]::text)::numeric, ((xpath('//disc_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//is_repeated/text()', ixml))[1]::text)::boolean);
		END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 3) --select scheme detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.promotion_schemes WHERE ps_id = ips_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --select customer group
	THEN
		OPEN icursor FOR
		SELECT TMP.*
			FROM
				public.promotion_schemes SCHEME
				LEFT JOIN LATERAL (
					SELECT type_id AS group_id, type_name AS group_name FROM public.cust_types WHERE type_id = ANY(SCHEME.ps_customers) AND SCHEME.ps_cust_settings = 'Selected Types'
					UNION ALL
					SELECT area_id, area_name FROM public.area_master WHERE area_id = ANY(SCHEME.ps_customers) AND SCHEME.ps_cust_settings = 'Selected Areas'
					UNION ALL
					SELECT cust_id, cust_ename FROM public.customers WHERE cust_id = ANY(SCHEME.ps_customers) AND SCHEME.ps_cust_settings = 'Selected Customers'
				) TMP ON true
			WHERE
				SCHEME.ps_id = ips_id AND TMP.group_id > 0
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) --select item group
	THEN
		OPEN icursor FOR
		SELECT
			TMP.*, PI.promotion_item, PI.promotion_uom, PI.disc_qty
			FROM
				public.promotion_items PI
				INNER JOIN public.promotion_schemes SCHEME ON SCHEME.ps_id = PI.ps_id
				LEFT JOIN LATERAL (
					SELECT category_name AS group_name, '' AS unit_desc FROM public.item_categories WHERE category_id = PI.promotion_item AND SCHEME.ps_item_settings = 'Selected Brands'
					UNION ALL
					SELECT item_group_name, '' FROM public.item_group_master WHERE item_group_id =  PI.promotion_item AND SCHEME.ps_item_settings = 'Selected Groups'
					UNION ALL
					SELECT CASE WHEN ips_active THEN ITEM.item_tname ELSE ITEM.item_ename END AS group_name, UNIT.unit_desc FROM item_master ITEM LEFT JOIN units UNIT ON UNIT.unit_id = PI.promotion_uom WHERE ITEM.item_id =  PI.promotion_item AND SCHEME.ps_item_settings = 'Selected Items'
				)TMP ON true
			WHERE
				PI.ps_id = ips_id
			ORDER BY
				PI.serial_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) --select offer
	THEN
		OPEN icursor FOR		
		SELECT
			OFFER.*, CASE WHEN ips_active THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, UNIT.unit_desc
			FROM
				public.promotion_offers OFFER
				LEFT JOIN public.item_master ITEM ON ITEM.item_id = OFFER.ps_item
				LEFT JOIN public.units UNIT ON UNIT.unit_id = OFFER.ps_unit
			WHERE
				OFFER.ps_id = ips_id
			ORDER BY
				OFFER.serial_id;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 7)	--select item group
	THEN
		IF (ips_item_settings = 'Selected Items')
		THEN
			OPEN icursor FOR
			SELECT
				CASE WHEN ips_active THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				RATE.unit_id, UOM.unit_desc
				FROM
					public.item_master ITEM
					INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
					INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
				WHERE
					ITEM.item_id = ips_id;
		ELSIF (ips_item_settings = 'Selected Groups')
		THEN
			OPEN icursor FOR
			SELECT item_group_name AS item_name, '' AS item_unit, '' AS unit_desc
				FROM public.item_group_master
				WHERE item_group_id = ips_id;
		ELSIF (ips_item_settings = 'Selected Brands')
		THEN
			OPEN icursor FOR
			SELECT category_name AS item_name, '' AS item_unit, '' AS unit_desc
				FROM public.item_categories
				WHERE category_id = ips_id;
		END IF;
		
	ELSIF (iflag = 8)	--select customer group
	THEN
		IF (ips_item_settings = 'Selected Customers')
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN ips_active THEN cust_tname ELSE cust_ename END AS cust_name FROM public.customers WHERE cust_id = ips_id;
		ELSIF (ips_item_settings = 'Selected Types')
		THEN
			OPEN icursor FOR
			SELECT type_name AS cust_name FROM public.cust_types WHERE type_id = ips_id;
		ELSIF (ips_item_settings = 'Selected Areas')
		THEN
			OPEN icursor FOR
			SELECT area_name AS cust_name FROM public.area_master WHERE area_id = ips_id;
		END IF;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--free product
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN ips_active THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, RATE.unit_id, UOM.unit_desc
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
				 INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
			WHERE ITEM.item_id = ips_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--delete
	THEN
		UPDATE public.promotion_schemes SET ps_active = false WHERE ps_id = ips_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes list
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings,
			PS.ps_min_qty, PS.is_coupon, array_to_string(PS.ps_customers, ',') AS ps_customers,
			array_to_string(array_agg(PI.promotion_item order by PI.serial_id), ',') AS promotion_item, 
			array_to_string(array_agg(PI.promotion_uom order by PI.serial_id), ',') AS promotion_uom,
			array_to_string(array_AGG(PI.disc_qty order by PI.serial_id), ',') AS promotion_disc
			FROM
				public.promotion_schemes PS
				LEFT JOIN public.promotion_items PI ON PI.ps_id = PS.ps_id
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
			FROM public.promotion_offers OFFER
				 INNER JOIN public.promotion_schemes PS ON PS.ps_id = OFFER.ps_id
			WHERE PS.ps_active = true;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

--fdynamic query function (copy from ssdata)
CREATE OR REPLACE FUNCTION public.fdynamic_queries(
	iflag integer,
	idate1 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idate2 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iparam1 character varying DEFAULT NULL::character varying,
	iparam2 character varying DEFAULT NULL::character varying,
	iparam3 character varying DEFAULT NULL::character varying,
	iparam4 character varying DEFAULT NULL::character varying,
	iparam5 character varying DEFAULT NULL::character varying,
	iparam6 character varying DEFAULT NULL::character varying,
	iparam7 character varying DEFAULT NULL::character varying,
	iparam8 character varying DEFAULT NULL::character varying,
	iparam9 character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --month wise stock balance
	THEN
		PERFORM public.dynamic_pivot(
			'SELECT concat(stk.item_id,''#'',stk.unit_id) AS item_id, to_char(stk.stock_date, ''Mon''), CASE WHEN '''||iparam7||''' = true THEN NULLIF(SUM(stk.stock*stk.cost_price)::decimal(15,0),0) ELSE NULLIF(SUM(stk.stock)::decimal(15,0),0) END
				FROM public.stocks stk
					 inner join public.item_master itm on itm.item_id = stk.item_id
				WHERE stk.acc_year = '''||iparam1||''' AND stk.company_id = '||iparam2::integer||' and stk.stock_date::date between '''||idate1::date||''' and '''||idate2::date||''' AND
					  CASE WHEN '''||iparam3||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_group_id = any(string_to_array('''||iparam3||''','','')::integer[]) end AND
					  CASE WHEN '''||iparam4||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_category = any(string_to_array('''||iparam4||''','','')::integer[]) end AND
					  CASE WHEN '''||iparam5||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_section = any(string_to_array('''||iparam5||''','','')::integer[]) end
				GROUP BY stk.item_id, stk.unit_id, to_char(stk.stock_date, ''Mon'')
				UNION ALL
					SELECT concat(stk.item_id,''#'',stk.unit_id), ''Opn'', CASE WHEN '''||iparam7||''' = true THEN NULLIF(SUM(stk.stock*stk.cost_price),0) ELSE NULLIF(SUM(stk.stock),0) END
						FROM public.stocks stk
						     inner join public.item_master itm on itm.item_id = stk.item_id
						WHERE stk.acc_year = '''||iparam1||''' AND stk.company_id = '||iparam2::integer||' and stk.stock_date::date < '''||idate1::date||''' AND
					  		  CASE WHEN '''||iparam3||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_group_id = any(string_to_array('''||iparam3||''','','')::integer[]) end AND
					  		  CASE WHEN '''||iparam4||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_category = any(string_to_array('''||iparam4||''','','')::integer[]) end AND
					  		  CASE WHEN '''||iparam5||''' = ''0'' THEN stk.item_id > 0 ELSE itm.item_section = any(string_to_array('''||iparam5||''','','')::integer[]) end
						GROUP BY stk.item_id, stk.unit_id', 
			'SELECT ''Opn'' UNION ALL SELECT to_char(serial_date,''Mon'') FROM generate_series('''||idate1::date||''', '''||idate2::date||''', interval ''1 Month'') AS SERIAL_DATE'
			);			

		OPEN icursor FOR
		SELECT CASE WHEN iparam6 = 'Group wise' THEN ITM.item_group_id WHEN iparam6 = 'Brand wise' THEN ITM.item_category ELSE ITM.item_id END AS grouping_id,
			   CASE WHEN iparam6 = 'Group wise' THEN concat('Group Name: ', IGRP.item_group_name) WHEN iparam6 = 'Brand wise' THEN concat('Brand Name: ', IBRND.category_name) ELSE ITM.item_ename END AS grouping_name,
			   ITM.item_ename, UNT.unit_desc, TMP.*, TOT.clstk
			FROM mytemp_table TMP
		 		INNER JOIN public.item_unit_rates RAT ON RAT.item_id = split_part(TMP.item_id,'#',1)::int AND RAT.unit_id = split_part(TMP.item_id,'#',2)::int
		 		INNER JOIN public.item_master ITM ON ITM.item_id = RAT.item_id
		 		INNER JOIN public.item_group_master IGRP ON IGRP.item_group_id = ITM.item_group_id
		 		INNER JOIN public.item_categories IBRND ON IBRND.category_id = ITM.item_category
		 		INNER JOIN public.units UNT ON UNT.unit_id = RAT.unit_id
		 		INNER JOIN LATERAL (
			 		select item_id, sum(value::numeric) AS clstk
						from mytemp_table, json_each_text(row_to_json(mytemp_table)) with ordinality
						where ordinality > 1
						group by item_id
						having sum(value::numeric) != 0) TOT ON TOT.item_id = TMP.item_id	
			ORDER BY CASE WHEN iparam6 = 'Group wise' THEN ITM.item_group_id WHEN iparam6 = 'Brand wise' THEN ITM.item_category END,
					 ITM.item_ename;
		RETURN NEXT icursor;

	END IF;
END;
$BODY$;


--fcustomer function
DROP FUNCTION public.fcustomer;

CREATE OR REPLACE FUNCTION public.fcustomer(
	iflag integer DEFAULT NULL::integer,
	iledgercode integer DEFAULT NULL::integer,
	icompany integer DEFAULT NULL::integer,
	iareaid integer DEFAULT NULL::integer,
	icusttype integer DEFAULT NULL::integer,
	ienglishname character varying DEFAULT NULL::character varying,
	ishortcode character varying DEFAULT NULL::character varying,
	ienglishadd1 character varying DEFAULT NULL::character varying,
	ienglishadd2 character varying DEFAULT NULL::character varying,
	ienglishadd3 character varying DEFAULT NULL::character varying,
	ipincode character varying DEFAULT NULL::character varying,
	ilandmark character varying DEFAULT NULL::character varying,
	istatecode character varying DEFAULT NULL::character varying,
	igsttype character varying DEFAULT NULL::character varying,
	igstinno character varying DEFAULT NULL::character varying,
	imobileno1 character varying DEFAULT NULL::character varying,
	imobileno2 character varying DEFAULT NULL::character varying,
	itelephoneno character varying DEFAULT NULL::character varying,
	iemailid character varying DEFAULT NULL::character varying,
	iregionalname character varying DEFAULT NULL::character varying,
	iregionaladd1 character varying DEFAULT NULL::character varying,
	iregionaladd2 character varying DEFAULT NULL::character varying,
	iregionaladd3 character varying DEFAULT NULL::character varying,
	icreditallowed boolean DEFAULT NULL::boolean,
	icreditdays integer DEFAULT NULL::integer,
	icreditlimit numeric DEFAULT NULL::numeric,
	ibillslimit integer DEFAULT NULL::integer,
	isortorder integer DEFAULT NULL::integer,
	isms boolean DEFAULT NULL::boolean,
	ioverduebilling boolean DEFAULT NULL::boolean,
	ifreight boolean DEFAULT NULL::boolean,
	iloading boolean DEFAULT NULL::boolean,
	iunloading boolean DEFAULT NULL::boolean,
	idiscount boolean DEFAULT NULL::boolean,
	ipromotion boolean DEFAULT NULL::boolean,
	iloyalty boolean DEFAULT NULL::boolean,
	istatus boolean DEFAULT NULL::boolean,
	iloyaltycardno character varying DEFAULT NULL::character varying,
	isalesman character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	iaadhar_no character varying DEFAULT NULL::character varying,
	icust_disc_perc numeric DEFAULT NULL::numeric,
	iprice_level integer DEFAULT NULL::integer,
	itcs_applicable boolean DEFAULT NULL::boolean,
	iuserid integer DEFAULT NULL::integer,
	idistance_km integer DEFAULT NULL::integer,
	ibirth_date date DEFAULT NULL::date,
	istate_name character varying DEFAULT NULL::character varying,
	iitcoll_exempted boolean DEFAULT NULL::boolean,
	iitcoll_type character varying DEFAULT NULL::character varying,
	iwhatsapp_no character varying DEFAULT NULL::character varying,
	icust_notes character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

--Customer Master *** Customer QuickView

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code=iledgercode)
		THEN			
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email, ledger_tel,
				ledger_phone, ledger_phone1, bill_balance, gst_no, gst_type, state_code, active_status, status,
				ledger_entry, state_name, itcoll_exempted, itcoll_type, whatsapp_no)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name, iitcoll_exempted, iitcoll_type, iwhatsapp_no) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name, itcoll_type, itcoll_exempted, whatsapp_no, cust_notes)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name, iitcoll_type, iitcoll_exempted, iwhatsapp_no, icust_notes);
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		
			UPDATE public.acc_ledgers
				SET company_id = icompany, acc_group = iareaid, ledger_ename = ienglishname,
					ledger_short = ishortcode, ledger_eadd1 = ienglishadd1, ledger_eadd2 = ienglishadd2,
					ledger_eadd3 = ienglishadd3, ledger_pincode = ipincode, ledger_tname = iregionalname,
					ledger_tadd1 = iregionaladd1, ledger_tadd2 = iregionaladd2, ledger_tadd3 = iregionaladd3,
					ledger_email = iemailid, ledger_tel = itelephoneno, ledger_phone = imobileno1,
					ledger_phone1 = imobileno2, gst_no = igstinno, gst_type = igsttype,
					active_status = istatus, state_code = istatecode, status = true,
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no
				WHERE ledger_code = iledgercode;

			UPDATE public.customers
				SET cust_company = icompany, area_id = iareaid, cust_type = icusttype, cust_ename = ienglishname,
					cust_short = ishortcode, cust_eadd1 = ienglishadd1, cust_eadd2 = ienglishadd2,
					cust_eadd3 = ienglishadd3, cust_pin = ipincode, cust_landmark = ilandmark,
					state_code = istatecode, gst_type = igsttype, gst_no = igstinno, cust_tel = itelephoneno,
					cust_phone1 = imobileno1, cust_phone2 = imobileno2, cust_email = iemailid,
					cust_tname = iregionalname, cust_tadd1 = iregionaladd1, cust_tadd2 = iregionaladd2,
					cust_tadd3 = iregionaladd3, debit_allowed = icreditallowed, debit_limit = icreditlimit,
					debit_days = icreditdays, overdue_billing = ioverduebilling, overdue_sms = isms,
					bills_limit = ibillslimit, freight_charge = ifreight, cooly = iloading,
					sort_order = isortorder, allow_promotion = ipromotion, allow_loyalty = iloyalty,
					cust_code = iloyaltycardno, allow_discount = idiscount, active_status = istatus,
					default_salesman = string_to_array(isalesman, ',')::int[], distance_km = idistance_km,
					pan_no = ipan_no, aadhar_no = iaadhar_no, price_level = iprice_level, status = true,
					cust_disc_perc = icust_disc_perc, tcs_applicable = itcs_applicable, modified_on = NOW(),
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no, cust_notes = icust_notes
				WHERE cust_id = iledgercode;
				
			UPDATE public.sales_tranlog
				SET cust_name = ienglishname, cust_addr1 = ienglishadd1, cust_addr2 = ienglishadd2, cust_loc = ienglishadd3, cust_pin = NULLIF(ipincode, '')::integer
				WHERE cust_id = iledgercode;
				
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledgercode;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT
			CUST.*, AREA.area_name, CTYPE.type_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = CUST.default_salesman[1]) AS salesman_name
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			WHERE
				CUST.cust_id = iledgercode;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.customers SET active_status = false WHERE cust_id = iledgercode;
		UPDATE public.acc_ledgers SET active_status = false WHERE ledger_code = iledgercode;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 4)	--duplicate Mobile No
	THEN		
		OPEN icursor FOR
		SELECT 1 FROM customers WHERE cust_phone1 = imobileno1 AND cust_id != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 6)	--duplicate Customer Name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(ienglishname) AND ledger_code != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 7)	--customer bulk upload
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.area_master WHERE area_name = ilandmark)
		THEN
			SELECT city_id INTO isortorder FROM public.city_master LIMIT 1;
			PERFORM public.farea_master(iflag:=1, iarea_name:=ilandmark, icity_id:=isortorder, iuser_id:=iuserid);
			CLOSE icursor;
		END IF;
		SELECT area_id INTO iareaid FROM public.area_master WHERE area_name = ilandmark;
		SELECT type_id INTO icusttype FROM public.cust_types LIMIT 1;
		SELECT state_name INTO istate_name FROM public.state_codes WHERE state_code = istatecode LIMIT 1;

		PERFORM public.fcustomer(iflag:=1, iledgercode:=iledgercode, icompany:=icompany, iareaid:=iareaid,
								 icusttype:=icusttype, ienglishname:=ienglishname, ishortcode:=ishortcode,
								 ienglishadd1:=ienglishadd1, ienglishadd2:=ienglishadd2, ienglishadd3:=ienglishadd3,
								 ipincode:=ipincode, istatecode:=istatecode, igsttype:=igsttype, igstinno:=igstinno,
								 imobileno1:=imobileno1, imobileno2:=imobileno2, itelephoneno:=itelephoneno,
								 iregionalname:=iregionalname, iregionaladd1:=iregionaladd1, iregionaladd2:=iregionaladd2,
								 iregionaladd3:=iregionaladd3, icreditallowed:=icreditallowed,
						  		 icreditdays:=icreditdays, icreditlimit:=icreditlimit, ibillslimit:=ibillslimit,
						  		 isms:=isms, ioverduebilling:=ioverduebilling, ifreight:=ifreight, iloading:=iloading,
						  		 iunloading:=iunloading, idiscount:=idiscount, ipromotion:=ipromotion, iloyalty:=iloyalty,
								 istatus:=istatus,  iprice_level:=iprice_level, iuserid:=iuserid, 
						  		 istate_name:=istate_name, iitcoll_exempted:=iitcoll_exempted, iitcoll_type:=iitcoll_type);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--cash discount entry
	THEN
		UPDATE customers SET allow_discount = (CASE WHEN allow_discount = true THEN false ELSE true END) WHERE cust_id = iledgercode;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--update customer detail from cell phone
	THEN
		SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		UPDATE customers
			SET cust_phone1 = imobileno1, cust_phone2 = imobileno2, pan_no = ipan_no, aadhar_no = iaadhar_no
			WHERE cust_id = iledgercode RETURNING cust_ename INTO ienglishname;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 10)	--save template
	THEN
		UPDATE public.configs SET conf_value = ienglishname WHERE conf_id = 77;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)	--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 77;
		RETURN icursor;			
		
	END IF;
END;
$BODY$;


--fsales function
DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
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
DECLARE iewbxml           XML;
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
DECLARE allgdnstk         BOOLEAN;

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
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM public.users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'ddMonyy'), '/') END),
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
			UPDATE public.customers SET billed_date = isale_date::date WHERE cust_id = isale_cust_id;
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
				UPDATE public.sales_order_details
					SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
						so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
					FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
					WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
					UPDATE public.sales_orders
						SET billed_date  = null,
							so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
							del_items_count = (sales_orders.items_count - SOD.items_count)
						FROM
							public.sales SAL
							INNER JOIN LATERAL(
								SELECT COUNT(*) AS items_count
									FROM public.sales_order_details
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
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;						
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
					  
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
			RAISE EXCEPTION  'Sale Category No is Zero';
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
		
		iewbxml = XMLPARSE(CONTENT iewb_detail);
		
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val)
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
				    iagent_id, iagent_comm_amt,
				    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END) RETURNING sale_id INTO saleid;
					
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
					iremarks, isale_cust_id, (xpath('//cust_name/text()', iewbxml))[1]::text,
					(xpath('//cust_addr1/text()', iewbxml))[1]::text, (xpath('//cust_addr2/text()', iewbxml))[1]::text,
					(xpath('//cust_addr3/text()', iewbxml))[1]::text, (xpath('//cust_loc/text()', iewbxml))[1]::text,
					((xpath('//cust_pin/text()', iewbxml))[1]::text)::integer, (xpath('//cust_stdcd/text()', iewbxml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', iewbxml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', iewbxml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', iewbxml))[1]::text, ((xpath('//subsupply_type/text()', iewbxml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', iewbxml))[1]::text,
					((xpath('//ewb_transmode/text()', iewbxml))[1]::text)::integer, (xpath('//ewb_transid/text()', iewbxml))[1]::text,
					(xpath('//ewb_transnam/text()', iewbxml))[1]::text, ((xpath('//ewb_distance/text()', iewbxml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', iewbxml))[1]::text, ((xpath('//ewb_docdate/text()', iewbxml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', iewbxml))[1]::text, ((xpath('//ewb_tratype/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', iewbxml))[1]::text, (xpath('//ship_addr1/text()', iewbxml))[1]::text,
					(xpath('//ship_addr2/text()', iewbxml))[1]::text, (xpath('//ship_addr3/text()', iewbxml))[1]::text,
					(xpath('//ship_loc/text()', iewbxml))[1]::text, ((xpath('//ship_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', iewbxml))[1]::text, (xpath('//ship_gstin/text()', iewbxml))[1]::text,
					(xpath('//dispatch_trdnm/text()', iewbxml))[1]::text, (xpath('//dispatch_addr1/text()', iewbxml))[1]::text,
					(xpath('//dispatch_addr2/text()', iewbxml))[1]::text, (xpath('//dispatch_addr3/text()', iewbxml))[1]::text,
					(xpath('//dispatch_loc/text()', iewbxml))[1]::text, ((xpath('//dispatch_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', iewbxml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', iewbxml))[1]::text, (xpath('//dispatch_stnam/text()', iewbxml))[1]::text,
				    (xpath('//cust_stnam/text()', iewbxml))[1]::text);
					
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
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric * coalesce(NULLIF(((xpath('//qty_length/text()', ixml))[1]::text)::numeric,0),1); --* ((xpath('//qty_length/text()', ixml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
						  		  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
						  		  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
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
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id,
											    iitem_name:=(xpath('//item_name/text()', ixml))[1]::text, inegatvie_stock:=((xpath('//negative_stock/text()', ixml))[1]::text)::boolean);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  	  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
							    	  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  	  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  	  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  	  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
						  			     WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', batchxml))[1]::text
						  		      ELSE unit_id > 0 END) STOCK;
				END IF;
						
				IF ((xpath('//negative_stock/text()', ixml))[1]::text = 'false' AND saleqty > coalesce(avail_stock,0))
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								(xpath('//item_eancode/text()', ixml))[1],
								((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//cost_wot/text()', ixml))[1]::text)::numeric, 0)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY godown_id, stock_date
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
					 	salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot)
						VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, temprow.stock_id, temprow.batch_date,
					 			temprow.batch_no, temprow.serial_no, temprow.expiry_date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, temprow.godown_id,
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
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric,
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric END);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year AND stock_id = temprow.stock_id AND ((xpath('//service_item/text()', ixml))[1])::text = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
			
			--insert tax log
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 5, ivoucher_no, icompany_id, isale_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						ibill_refno, isale_date, isale_date, ibill_refno, 'N',
						(((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric - ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric),
						((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric, 
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ibill_amt,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cess_perc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate_btax/text()', ixml))[1]::text)::numeric,
						((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
					   	(((xpath('//item_discount/text()', ixml))[1]::text)::numeric + ((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric + ((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric + ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric));
						
			INSERT INTO public.sale_bill_items(
				bill_seq_id, bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id,
				bill_unit_id, bill_item_qty, bill_item_rate, bill_item_disc_perc, bill_item_disc_amt,
				bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
				VALUES (DEFAULT, NOW(), ivoucher_no, ibill_refno, isale_date, isale_cust_id,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					 	((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
						((xpath('//sold_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric,
					   	((xpath('//cost_price/text()', ixml))[1]::text)::numeric, icompany_id);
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
			UPDATE public.sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty + BOD.item_qty), supply_qty = null,
					so_completed = CASE WHEN (sales_order_details.item_del_qty + BOD.item_qty) >= sales_order_details.item_qty THEN true ELSE false END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;						
				
			UPDATE public.sales_orders
				SET billed_date = isale_date,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM ( SELECT COUNT(*) AS items_count
							FROM public.sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iso_id
					) SOD
				WHERE
					sales_orders.acc_year = iacc_year AND sales_orders.so_id = iso_id;
		ELSIF (iorder_type = 'Mobile Order')
		THEN
			UPDATE public.web_order_detail
				SET completed = true
				FROM sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no
					  AND web_order_detail.detail_id = sale_details.order_det_id;
					  
			UPDATE public.web_orders
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN true ELSE false END FROM web_order_detail WHERE completed = true AND order_id = web_orders.order_id) END
				WHERE order_id = iso_id;
		ELSIF (iorder_type = 'Quotation')
		THEN
			UPDATE public.quotations SET quote_completed = true WHERE acc_year = iacc_year AND voucher_no = iso_id;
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
		
	--CREDIT AND DEBIT VERIFICATION
	/*IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
	THEN
		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
			FROM public.acc_vouchers AV
	 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
			WHERE AV.voucher_no = ivoucher_no;
	
		RAISE EXCEPTION  '%', iremarks;
		RETURN;
	END IF;*/
		
	--STOCK DATA VERIFICATION
	SELECT SUM(DTL.item_qty) INTO ibags_count
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (ibags_count != -coalesce(igross_amt,0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', ibags_count, igross_amt;
		RETURN;
	END IF;		
	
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
		SELECT negstk_apl INTO ienable_loading FROM public.companys WHERE comp_id = icompany_id;
		
		OPEN icursor FOR
		SELECT
			SD.item_slno, SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id,
			GDN.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty)/coalesce(NULLIF(SD.qty_length,0),1) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, AVG(SD.cost_wot) AS cost_price_wot, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount,
			CASE WHEN SD.service_item = 'Y' THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id --CASE WHEN ienable_loading = true THEN QWS.godown_id ELSE  END
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
			GROUP BY
				SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id, GDN.godown_id,
				GDN.godown_name, SD.item_weight, SD.order_qty, SD.qty_length, SD.free_tag, SD.item_rate,
				SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty, SD.item_discount, SD.sch_disc_perc,
				SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc, SD.bill_schm_amt, SD.cash_disc_perc,
				SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax, SD.item_tax_perc, SD.item_tax_amt,
				SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight, SD.item_freight_amt, SD.item_cooly,
				SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price, SD.selling_price, SD.sold_price, 
				SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free, SD.salesman_id, SD.remarks, SD.service_item,
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname, ITEM.item_com_code,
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
			public.sale_details SD
			INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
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
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year=iacc_year AND voucher_no=ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type INTO tempstring FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (tempstring = 'Sales Order')
		THEN
			UPDATE public.sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
			UPDATE public.sales_orders
				SET billed_date  = null,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM
					public.sales SAL
					INNER JOIN LATERAL(
						SELECT COUNT(*) AS items_count
							FROM public.sales_order_details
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
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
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
			 cust_phone, so_id, so_no, so_date, sale_category, sale_no, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date,  isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, 0, iprice_level, iuser_refno,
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
			 	salesman_id, remarks, status, price_level, service_item, cost_wot)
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
					   	(xpath('//service_item/text()', ixml))[1], ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric);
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
			CON.contract_id, SAL.total_sales, LOYCRD.cust_points, CUST.state_name, concat((CURRENT_DATE - CUST.billed_date),' days : ', to_char(CUST.billed_date, 'dd/MM/yy')) AS billed_date,
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan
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
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.weigh_scale, UNIT.decimal_count, ITEM.batch_config,			
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code AS barcode,
			(REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock, QWS.json_qws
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
					WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND company_id = icompany_id AND
						  CASE WHEN ienable_loading = false THEN godown_id = GDN.godown_id ELSE godown_id > 0 END
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT ean_code FROM public.ean_codes WHERE item_id = isale_cust_id AND status = true LIMIT 1
			) EAN ON true
			LEFT JOIN LATERAL (
				SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
			LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id
						UNION ALL
						SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea),
																	json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb),
										   							json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec),
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, ITEM.item_status
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(icust_name) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings, PS.ps_apl_taxable,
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
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.delivery_status, SO.delivery_notes,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by, SO.remarks,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			(SELECT comp_name FROM public.companys WHERE comp_id = icompany_id) AS company_name
			FROM
				public.sales_orders SO
				INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
				LEFT JOIN LATERAL (
					SELECT COALESCE(SUM(other_charge), 0) AS other_charge
						FROM public.sales
						WHERE acc_year = iacc_year AND so_id = SO.so_id AND status = true
				) SAL ON true
			WHERE
				SO.acc_year = iacc_year AND SO.so_no = iso_no AND SO.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--sale order detail
	THEN
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 84);
	
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, IUR.cost_wot AS cost_without_tax,
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) >= STOCK.stock) THEN STOCK.stock ELSE coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) END AS order_qty,
			/*CASE WHEN SOD.supply_qty > 0 THEN SOD.supply_qty
				 WHEN (closeorder = true AND (SOD.item_qty - SOD.item_del_qty) >= STOCK.stock) THEN STOCK.stock
				 ELSE (SOD.item_qty - SOD.item_del_qty) END AS order_qty,*/
			ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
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
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = SOD.item_id AND unit_id = SOD.unit_id AND 
							  CASE WHEN allgdnstk = false THEN godown_id = SOD.godown_id ELSE godown_id > 0 END
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN public.item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year AND RSOD.so_id = iso_id AND RSOD.so_completed = false AND RSOD.so_canceled = false
						GROUP BY RSOD.item_id, RSOD.unit_id, RORD.min_level
				) REORDER ON REORDER.item_id = SOD.item_id AND REORDER.unit_id = SOD.unit_id
			WHERE
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false AND
				CASE WHEN closeorder = true THEN STOCK.stock > 0 ELSE SOD.status = true END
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
			
		SELECT acc_refno, -payable, voucher_date INTO iuser_refno, ibags_count, isale_date
			FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		--SELECT acc_refno, -payable INTO iuser_refno, ibags_count
			--FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_refno = ibill_refno AND cr_dr = 'Dr' LIMIT 1;			
			
		OPEN icursor FOR
		SELECT ienable_loyalty AS einvoice, ienable_promotion AS eway_bill, ienable_loading AS edit_einv, ienable_unloading AS edit_ewb,  iuser_refno AS acc_refno, ibags_count AS payable, isale_date AS voucher_date;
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
		SELECT true FROM public.sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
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
						) RCT ON RCT.origin_voucher = ACC.origin_voucher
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
			FROM public.item_qty_rates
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
					WHERE acc_year = iacc_year AND ledger_code = isale_cust_id AND status = true AND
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
			WHERE acc_year = iacc_year AND lower(bill_refno) = lower(ibill_refno);
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 53)	--select negative stock
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock
			FROM public.item_master ITEM
				 INNER JOIN public.godowns GDN ON GDN.godown_id = isale_no
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE ITEM.item_id = isale_cust_id;
		RETURN NEXT icursor;
	
	END IF;
END;
$BODY$;


--fsales return function
DROP FUNCTION public.fsales_return;

CREATE OR REPLACE FUNCTION public.fsales_return(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	isr_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	isr_cust_id integer DEFAULT NULL::integer,
	ireturn_refno character varying DEFAULT NULL::character varying,
	iprice_level integer DEFAULT NULL::integer,
	iadjustment_type character varying DEFAULT NULL::character varying,
	isalesman_id character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	idriver_id integer DEFAULT NULL::integer,
	isupervisor_id integer DEFAULT NULL::integer,
	ivehicle_id integer DEFAULT NULL::integer,
	ienable_loading boolean DEFAULT NULL::boolean,
	ienable_unloading boolean DEFAULT NULL::boolean,
	ienable_freight boolean DEFAULT NULL::boolean,
	isales_voucherno bigint DEFAULT NULL::bigint,
	isale_date date DEFAULT NULL::date,
	isale_refno character varying DEFAULT NULL::character varying,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	iitem_sch_disc numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_cooly numeric DEFAULT NULL::numeric,
	iitem_freight numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	isr_amount numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iprint_count integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	iitem_xml character varying DEFAULT NULL::character varying,
	isession_id bigint DEFAULT NULL::bigint,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iagent_id bigint DEFAULT NULL::bigint,
	ireturn_type character varying DEFAULT NULL::character varying,
	iewb_detail character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor          REFCURSOR DEFAULT 'cursor';
DECLARE source_json      JSON;
DECLARE var_xml          XML;
DECLARE var_serialno     BIGINT;
DECLARE var_cgst         BOOLEAN;
DECLARE var_prints       INTEGER;
DECLARE var_returnid     BIGINT;
DECLARE iewbxml          XML;

DECLARE var_temprow      RECORD;
DECLARE var_amount       NUMERIC DEFAULT 0;
DECLARE var_adjamount    NUMERIC DEFAULT 0;

DECLARE var_salesarray   BIGINT[];
DECLARE var_saledetid    BIGINT;
DECLARE var_stockid      BIGINT;
DECLARE var_returnqty    NUMERIC DEFAULT NULL;
DECLARE var_adjustqty    NUMERIC DEFAULT NULL;

DECLARE var_itemrow      RECORD;
DECLARE var_loyalty      BOOLEAN DEFAULT NULL;
DECLARE loyaltypv        NUMERIC DEFAULT 0;
DECLARE loyaltyamt       NUMERIC DEFAULT 0;
DECLARE loyarray         NUMERIC[];
DECLARE tmparray         NUMERIC[];

BEGIN
	IF (iflag = 1)	-- insert (OR) update
	THEN
		var_cgst = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT coalesce(max(voucher_slno), 0)+1 INTO var_serialno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 6;
				
			SELECT CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''), 
						  voucher_short, '/', var_serialno) INTO ireturn_refno
				FROM public.acc_voucher_types
				WHERE voucher_id = 6;
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, 6, ivoucher_no, var_serialno, isr_date::date,						
						ireturn_refno, isr_date, ireturn_refno, isr_amount, isr_cust_id, true, true, iuser_id,
						icounter, isession_id) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.sale_details
				SET return_qty = (return_qty - SRD.item_qty)
				FROM public.sale_return_details SRD
				WHERE sale_details.sale_det_id = SRD.sale_det_id AND
					  SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND SRD.status = true;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sale_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			
			UPDATE public.loyaltysch_tran_hdr
				SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
					ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = isr_date, bill_date = isr_date, bill_amount = isr_amount,
					ledger_code = isr_cust_id, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH var_xml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucher_xml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 6, isr_date, ireturn_refno, isr_date,
					   ireturn_refno, null, (xpath('//voucher_crdr/text()', var_xml))[1],
					   ((xpath('//ledger_code/text()', var_xml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', var_xml))[1]::text)::integer,
					   ((xpath('//amount/text()', var_xml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', var_xml))[1], true, isession_id);
		END LOOP;
		
		INSERT INTO public.sales_return(
			voucher_no, acc_year, company_id, sr_date, sr_cust_id, return_refno, price_level,
			adjustment_type, salesman_id, loadman_id, driver_id, vehicle_id, supervisor_id, enable_freight,
			enable_loading, sales_voucherno, sale_date, sale_refno, items_count, bags_count, gross_amt,
			item_disc_amt, item_tax_amt, cess_amt, item_cooly, item_freight, other_charge, round_off,
			sr_amount, print_count, status, user_id, counter, remarks, session_id, gst_type, state_code,
			agent_id, cgst_val, sgst_val, igst_val, return_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END,
				    ireturn_type) RETURNING sr_id INTO var_returnid;
					
		iewbxml = XMLPARSE(CONTENT iewb_detail);
		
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
			VALUES (ivoucher_no, iacc_year, icompany_id, var_returnid, isr_date, ireturn_refno, igross_amt,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END, icess_amt, 0,
					(iother_charge+iitem_cooly+iitem_freight), 0, iround_off, isr_amount,
					iremarks, isr_cust_id, (xpath('//cust_name/text()', iewbxml))[1]::text,
					(xpath('//cust_addr1/text()', iewbxml))[1]::text, (xpath('//cust_addr2/text()', iewbxml))[1]::text,
					(xpath('//cust_addr3/text()', iewbxml))[1]::text, (xpath('//cust_loc/text()', iewbxml))[1]::text,
					((xpath('//cust_pin/text()', iewbxml))[1]::text)::integer, (xpath('//cust_stdcd/text()', iewbxml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', iewbxml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', iewbxml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', iewbxml))[1]::text, ((xpath('//subsupply_type/text()', iewbxml))[1]::text)::integer,
					'CHL', (xpath('//ewb_vehno/text()', iewbxml))[1]::text,
					((xpath('//ewb_transmode/text()', iewbxml))[1]::text)::integer, (xpath('//ewb_transid/text()', iewbxml))[1]::text,
					(xpath('//ewb_transnam/text()', iewbxml))[1]::text, ((xpath('//ewb_distance/text()', iewbxml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', iewbxml))[1]::text, ((xpath('//ewb_docdate/text()', iewbxml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', iewbxml))[1]::text, ((xpath('//ewb_tratype/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', iewbxml))[1]::text, (xpath('//ship_addr1/text()', iewbxml))[1]::text,
					(xpath('//ship_addr2/text()', iewbxml))[1]::text, (xpath('//ship_addr3/text()', iewbxml))[1]::text,
					(xpath('//ship_loc/text()', iewbxml))[1]::text, ((xpath('//ship_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', iewbxml))[1]::text, (xpath('//ship_gstin/text()', iewbxml))[1]::text,
					(xpath('//dispatch_trdnm/text()', iewbxml))[1]::text, (xpath('//dispatch_addr1/text()', iewbxml))[1]::text,
					(xpath('//dispatch_addr2/text()', iewbxml))[1]::text, (xpath('//dispatch_addr3/text()', iewbxml))[1]::text,
					(xpath('//dispatch_loc/text()', iewbxml))[1]::text, ((xpath('//dispatch_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', iewbxml))[1]::text, true, iuser_id, 6,
				    (xpath('//ship_stnam/text()', iewbxml))[1]::text, (xpath('//dispatch_stnam/text()', iewbxml))[1]::text,
				    (xpath('//cust_stnam/text()', iewbxml))[1]::text);					
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;
					
		IF (iadjustment_type = 'Return Cash')
		THEN
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id)
				(SELECT iacc_year, 6, icompany_id, ivoucher_no, isr_date, ireturn_refno, isr_cust_id,
					    tender_type, tender_id, tender_ledger, isr_amount, 0, 0, iuser_id, true, isession_id
					FROM tender_master
					WHERE tender_type = 1 LIMIT 1);
		ELSE
			var_amount = isr_amount;
		END IF;

		IF (iadjustment_type = 'Adjust Balance' AND var_amount > 0)
		THEN
			FOR var_temprow IN
				SELECT origin_voucher, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = isr_cust_id AND company_id = icompany_id
					GROUP BY origin_voucher, bill_date
					HAVING SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) > 0
					ORDER BY (origin_voucher = isales_voucherno) DESC, bill_date, origin_voucher
			LOOP
				IF (var_amount <= var_temprow.balance)
				THEN
					var_adjamount = var_amount;
					var_amount = 0;
				ELSE
					var_adjamount = var_temprow.balance;
					var_amount = (var_amount - var_temprow.balance);
				END IF;
				
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 6, isr_date, voucher_refno, user_refno, 'R', 0, 'P', 'Dr',
					 	'Sales Return', origin_voucher, ledger_code, 100030, bill_date, bill_refno, due_date,
					 	bill_amount, -var_adjamount, 0, true, iremarks, true, iuser_id, ireturn_refno
					 	FROM acc_pendings
					 	WHERE acc_year = iacc_year AND ledger_code = isr_cust_id AND origin_voucher = var_temprow.origin_voucher AND cr_dr = 'Cr');
				EXIT WHEN var_amount = 0;
			END LOOP;
		END IF;
		
		IF (var_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 6, isr_date, ireturn_refno, isale_refno,
						'P', 1, 'P', 'Cr', 'Sales Return', ivoucher_no, isr_cust_id, 100030,
						isr_date, ireturn_refno, isr_date, var_amount, var_amount, 0, true,
						iremarks, true, iuser_id, ireturn_refno);
		END IF;
		
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			var_salesarray = (string_to_array((xpath('//sales_data/text()', var_xml))[1]::text, '#')::bigint[]);
			var_returnqty = ((xpath('//item_qty/text()', var_xml))[1]::text)::numeric;
			var_adjustqty = 0;
			
			IF ((xpath('//sales_data/text()', var_xml))[1] is null)
			THEN
				INSERT INTO public.stocks(
					voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code, godown_id, item_id,
					unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
					VALUES (ivoucher_no, iacc_year, isr_date, icompany_id, ireturn_refno,
							(xpath('//item_eancode/text()', var_xml))[1],
							((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', var_xml))[1]::text)::numeric,
							((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							(SELECT cost_wot FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', var_xml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', var_xml))[1]::text)::integer LIMIT 1), 0)
							RETURNING stock_id INTO var_stockid;
							
				SELECT 0 AS sale_det_id, var_stockid AS stock_id, 0 AS godown_id, 0 AS sale_qty,
					   '2000/01/01'::date AS batch_date, '' AS batch_no, '' AS serial_no,
					   '2000/01/01'::date AS expiry_date, ((xpath('//cost_price/text()', var_xml))[1]::text)::numeric AS cost_price
					   INTO var_temprow;
				var_salesarray = array_append(var_salesarray, var_stockid);
				var_adjustqty = var_returnqty;
				var_returnqty = 0;
			END IF;
			
			FOREACH var_saledetid IN ARRAY var_salesarray
			LOOP
				IF (isales_voucherno > 0)
				THEN					
					SELECT sale_det_id, godown_id, stock_id, (item_qty-return_qty) AS sale_qty,
						   batch_date, batch_no, serial_no, expiry_date, cost_price
						FROM sale_details INTO var_temprow
						WHERE sale_det_id = var_saledetid;					
						
					IF (var_returnqty >= var_temprow.sale_qty)
					THEN
						var_adjustqty = var_temprow.sale_qty;
						var_returnqty = (var_returnqty - var_temprow.sale_qty);
					ELSE
						var_adjustqty = var_returnqty;
						var_returnqty = 0;
					END IF;
					
					var_stockid = var_temprow.stock_id;
					--if sales and return is different godown
					IF (var_temprow.godown_id != ((xpath('//godown_id/text()', var_xml))[1]::text)::integer)
					THEN
						INSERT INTO public.stocks(
							voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
							godown_id, item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb,
							sales_pricec, max_price, min_price, pur_price_wot, batch_date, batch_no, serial_no,
							expiry_date, remarks, stock_recd)
							(SELECT
								ivoucher_no, iacc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
						 		((xpath('//godown_id/text()', var_xml))[1]::text)::integer, item_id, unit_id,
						 		0, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
						 		min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, 0
								FROM public.stocks
								WHERE stock_id = var_temprow.stock_id) RETURNING stock_id INTO var_stockid;
					END IF;
				ELSE
					var_salesarray = null;
				END IF;
				
				INSERT INTO public.sale_return_details(
					voucher_no, acc_year, sr_id, item_slno, stock_id, batch_date, batch_no, serial_no,
					expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, sale_qty,
					item_qty, item_rate, rate_btax, item_disc_perc, item_disc_qty, item_disc_amt, item_gross_amt,
					item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt,
					cess_perc, cess_unit, cess_amt, item_freight, item_freight_amt, item_cooly, item_cooly_amt,
					net_amount, sold_rate, return_rate, max_price, cost_price, status, remarks,
					sale_det_id, sales_data)
					VALUES (ivoucher_no, iacc_year, var_returnid, ((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
							var_stockid, var_temprow.batch_date, var_temprow.batch_no, var_temprow.serial_no, var_temprow.expiry_date,
							((xpath('//curr_stock/text()', var_xml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', var_xml))[1]::text, ((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, ((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_weight/text()', var_xml))[1]::text)::numeric, ((xpath('//sale_qty/text()', var_xml))[1]::text)::numeric,				
							var_adjustqty, ((xpath('//item_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_disc_qty/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric, 
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
							((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric, ((xpath('//cess_unit/text()', var_xml))[1]::text)::numeric,
							((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_freight/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_freight_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_cooly/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_cooly_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
							((xpath('//sold_rate/text()', var_xml))[1]::text)::numeric, ((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							var_temprow.cost_price, true, (xpath('//remarks/text()', var_xml))[1]::text, 
							var_temprow.sale_det_id, var_salesarray);
					EXIT WHEN var_returnqty = 0;
			END LOOP;
			
			--insert tax log
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, tax_note_date, tax_note_reason, tax_rev_chrg,
				tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val,
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status,
				tax_cgst_rate, tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 6, ivoucher_no, icompany_id, isr_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						isale_refno, isale_date, isr_date, ireturn_refno, ireturn_refno, isr_date, null, 'N',
						((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric,
						((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, isr_amount,
						((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
						((xpath('//item_id/text()', var_xml))[1]::text)::integer,
						((xpath('//unit_id/text()', var_xml))[1]::text)::integer,
						((xpath('//item_qty/text()', var_xml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', var_xml))[1]::text,
						(xpath('//service_item/text()', var_xml))[1]::text, true,
					   	CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
					    CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
						((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric,
						((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric);
		END LOOP;
		
		UPDATE public.sale_details
			SET return_qty = (return_qty + SRD.item_qty)
			FROM public.sale_return_details SRD
			WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND sale_details.sale_det_id = SRD.sale_det_id;
		
		IF (ireturn_type != 'Claim')
		THEN
			UPDATE public.stocks
				SET stock = (stock + SRD.item_qty)
				FROM (SELECT SD.stock_id, sum(SD.item_qty) AS item_qty 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;				
			
			--sinivasan maligai
			/*UPDATE public.stocks
				SET stock = (stock + SRD.item_qty), unit_id = SRD.split_unit_id
				FROM (SELECT SD.stock_id, sum(SD.item_qty*IUR.child_conversion) AS item_qty, IUR.split_unit_id 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
					  		 INNER JOIN LATERAL (
							 	SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion,
								 	   CASE WHEN GDN.split_stock = true THEN IUR.unit_id ELSE SD.unit_id END AS split_unit_id
									FROM public.item_unit_rates IUR
							     		 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
								WHERE item_id = SD.item_id
								ORDER BY IUR.unit_slno DESC LIMIT 1
							 ) IUR ON TRUE
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id, IUR.split_unit_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;*/			
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
					ivoucher_no, iacc_year, isr_date, isr_date, icompany_id, 6, ireturn_refno, isale_refno, STK.stock_id,
			 		SRD.godown_id, STK.item_id, STK.unit_id, SRD.item_qty, STK.cost_price, STK.sales_pricea,
			 		STK.pur_price_wot, STK.batch_no
			 		FROM public.sale_return_details SRD
			 			 INNER JOIN public.item_master ITM ON ITM.item_id = SRD.item_id
			 		 	 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SRD.stock_id
			 		WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITM.service_item = false);					
		END IF;

		--loyalty
		var_loyalty = (SELECT enable_loyalty FROM public.sales WHERE voucher_no = isales_voucherno);
		IF (var_loyalty = true OR var_loyalty is null)
		THEN
			FOR var_temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM public.loyaltysch_list SCHEME
						 INNER JOIN customers CUST ON CUST.cust_id = isr_cust_id
					WHERE
						((CASE WHEN SCHEME.ls_cust_type = 'Selected Areas' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.area_id] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Types' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.cust_type] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Customers' THEN SCHEME.ls_cust_codes @> ARRAY[isr_cust_id] END)
						 OR (SCHEME.ls_cust_type = 'All Customers'))
						 AND isr_date::date BETWEEN SCHEME.ls_start_date AND SCHEME.ls_end_date
						 AND SCHEME.ls_comp_id IN (0, icompany_id) AND SCHEME.ls_active = true
						 AND SCHEME.status = true
    		LOOP
				loyaltypv = 0;
				loyaltyamt = 0;
				loyarray = array[array[0,0,0,0], array[0,0,0,0]];
				
				IF (var_temprow.ls_type = 'Item Master PV')
				THEN
					SELECT SUM(ITEM.loyalty_pv * SRD.item_qty), SUM(SRD.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
						FROM public.sale_return_details SRD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
						WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
						
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (var_temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(SRD.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM public.sale_return_details SRD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
						WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
						
					SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
						FROM public.loyaltysch_points
						WHERE lspt_ls_id = var_temprow.ls_id
						ORDER BY lspt_slno LIMIT 1;
						
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
						
				ELSIF (var_temprow.ls_type = 'Invoice Item Amount')
				THEN
					FOR var_itemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = var_temprow.ls_id
					LOOP
						SELECT SUM(SRD.net_amount)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_return_details SRD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
							WHERE
								SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								CASE
									WHEN (var_temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = var_itemrow.lspt_item_id
									WHEN (var_temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = var_itemrow.lspt_item_id
									WHEN (var_temprow.ls_item_type = 'Selected Items') THEN SRD.item_id = var_itemrow.lspt_item_id AND SRD.unit_id = var_itemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = var_temprow.ls_id AND lspt_item_id = var_itemrow.lspt_item_id AND
								  lspt_unit_id = var_itemrow.lspt_unit_id
							ORDER BY lspt_slno LIMIT 1;
									
						loyarray := loyarray || array[var_itemrow.lspt_item_id, var_itemrow.lspt_unit_id, loyaltyamt, loyaltypv];
					END LOOP;						
					
				ELSIF (var_temprow.ls_type = 'Invoice Item Qty')
				THEN
					FOR var_itemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = var_temprow.ls_id
					LOOP
						SELECT SUM(SRD.item_qty)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_return_details SRD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
							WHERE
								SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								CASE
									WHEN (var_temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = var_itemrow.lspt_item_id
						    		WHEN (var_temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = var_itemrow.lspt_item_id
								 	WHEN (var_temprow.ls_item_type = 'Selected Items') THEN SRD.item_id = var_itemrow.lspt_item_id AND SRD.unit_id = var_itemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = var_temprow.ls_id AND lspt_item_id = var_itemrow.lspt_item_id AND
								  lspt_unit_id = var_itemrow.lspt_unit_id
							ORDER BY lspt_slno LIMIT 1;
												
						loyarray := loyarray || array[var_itemrow.lspt_item_id, var_itemrow.lspt_unit_id, loyaltyamt, loyaltypv];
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
							VALUES (var_temprow.ls_id, isr_cust_id, 5, isr_date, ivoucher_no, ireturn_refno,
									tmparray[1], tmparray[2], -tmparray[3], -tmparray[4], 0, NOW(), true);
						loyaltyamt := loyaltyamt + tmparray[3];
						loyaltypv := loyaltypv + tmparray[4];
 					END IF;							
   				END LOOP;
			
				IF (loyaltypv > 0)
				THEN
					UPDATE public.loyaltysch_tran_hdr
						SET ls_amount = ls_amount - loyaltyamt::DECIMAL(15,2),
							ls_points = ls_points - loyaltypv::DECIMAL(15,2)
						WHERE ls_id = var_temprow.ls_id AND ls_cust_id = isr_cust_id;
				END IF;
			END LOOP;
		END IF;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.item_qty) INTO igross_amt
			FROM public.sale_return_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND status = true;
			
		SELECT SUM(DEL.item_qty) INTO iitem_disc_amt
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		--IF (tmp_purqty != tmp_stkqty OR tmp_stkqty != tmp_delqty OR tmp_purqty != tmp_delqty)
		IF (igross_amt != iitem_disc_amt)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Return: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO iremarks
				FROM (SELECT ITEM.item_ename, SUM(DTL.item_qty) AS return_qty, DEL.del_qty
						FROM public.sale_return_details DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.item_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		SELECT CASE WHEN (igst_type = 'Regular' AND iitem_tax_amt > 0 AND
						  COMP.einvoice_applicable = true AND isr_date::date >= COMP.einvoice_date AND
						  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END AS einvoice_applicable,
				
				CASE WHEN (COMP.eway_applicable = true AND isr_date::date >= COMP.eway_date AND
						   ((COMP.state_code != istate_code AND isr_amount > COMP.eway_inter_limit)
							OR (COMP.state_code = istate_code AND COMP.eway_intra_apl = true AND isr_amount > COMP.eway_intra_limit)) AND
					  		(select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END
			INTO ienable_loading, ienable_freight
		FROM public.companys COMP WHERE COMP.comp_id = icompany_id;		
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ienable_loading AS einv_apl, ienable_freight AS eway_apl;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select return
	THEN
		OPEN icursor FOR
		SELECT SR.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.loadman_id) ) AS loadman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.driver_id) AS driver_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.supervisor_id) AS supervisor_name,
			(SELECT vehicle_no FROM public.vehicle_list WHERE vehicle_id = SR.vehicle_id) AS vehicle_no,
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SR.agent_id) AS agent_name
			FROM public.sales_return SR
			WHERE SR.acc_year = iacc_year AND SR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select return detail
	THEN
		OPEN icursor FOR
		SELECT
			SRD.curr_stock, SRD.item_eancode, SRD.item_id, SRD.unit_id, SRD.godown_id, SRD.item_weight,
			SRD.sale_qty, SUM(SRD.item_qty) AS item_qty, SRD.item_rate, SRD.rate_btax, SRD.item_disc_perc,
			SRD.item_disc_qty, SRD.item_disc_amt, SRD.item_gross_amt, SRD.item_tax_perc, SRD.item_tax_amt,
			SRD.cess_perc, SRD.cess_unit, SRD.cess_amt, SRD.item_freight, SRD.item_freight_amt, SRD.item_cooly,
			SRD.item_cooly_amt, SRD.net_amount, SRD.sold_rate, SRD.return_rate, SRD.max_price,
			AVG(SRD.cost_price) AS cost_price, SRD.remarks, ARRAY_TO_STRING(SRD.sales_data, '#') AS sales_data,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ITEM.add_freight, UNIT.unit_desc, UNIT.decimal_count, ITEM.batch_config, GDN.godown_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
			FROM
				public.sale_return_details SRD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SRD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SRD.godown_id
			WHERE
				SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no
			GROUP BY
				SRD.curr_stock, SRD.item_eancode, SRD.item_id, SRD.unit_id, SRD.godown_id, SRD.item_weight,
				SRD.sale_qty, SRD.item_rate, SRD.rate_btax, SRD.item_disc_perc, SRD.item_disc_qty,
				SRD.item_slno, SRD.sales_data, SRD.item_disc_amt, SRD.item_gross_amt, SRD.item_tax_perc,
				SRD.item_tax_amt, SRD.cess_perc, SRD.cess_unit, SRD.cess_amt, SRD.item_freight,
				SRD.item_freight_amt, SRD.item_cooly, SRD.item_cooly_amt, SRD.net_amount, SRD.sold_rate,
				SRD.return_rate, SRD.max_price, SRD.remarks, ITEM.item_tname, ITEM.item_ename,
				ITEM.add_freight, UNIT.unit_desc, UNIT.decimal_count, ITEM.batch_config, GDN.godown_name,
				ITEM.service_item, ITEM.item_com_code
			ORDER BY
				SRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select batch detail
	THEN
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN			
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
		UPDATE public.sale_details
			SET return_qty = (return_qty - SRD.item_qty)
			FROM sale_return_details SRD
			WHERE sale_details.sale_det_id = SRD.sale_det_id AND
				SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND SRD.status = true;
				
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;				
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;	
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM sale_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM sales_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 6, sr_date, return_refno, sr_amount, sr_cust_id, current_date, iremarks, user_id, iuser_id
				FROM sales_return
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);			
		
		UPDATE public.sale_return_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales_return SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING return_refno INTO ireturn_refno;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;		
		
		--data log history
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 6)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CUST.cust_id, CUST.area_id, CUST.freight_charge, CUST.cooly, CUST.price_level, CUST.default_salesman,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			RB.balance AS current_balance, AREA.distance_km, CUST.gst_type, CUST.gst_no, CUST.state_code, CUST.state_name,
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin
		FROM
			public.customers CUST
			INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			LEFT JOIN LATERAL (
				SELECT
					SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND company_id = icompany_id AND ledger_code = isr_cust_id
			) RB ON true
		WHERE
			CUST.cust_id = isr_cust_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE icompany_id BETWEEN from_km AND to_km ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--item detail
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sale_details WHERE voucher_no = isales_voucherno AND item_slno = isr_cust_id)
		THEN
			OPEN icursor FOR
			SELECT
				ITEM.item_id, ITEM.add_freight, RATE.max_price, RATE.unit_id, RATE.godown_id, GDN.godown_name,
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight, TAX.cess_perc, TAX.cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb WHEN iprice_level = 3 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
				CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount WHEN iprice_level = 2 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
				STOCK.stock, EAN.ean_code, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ITEM.item_id AND unit_id = RATE.unit_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
				) EAN ON true
			WHERE
				ITEM.item_id = isr_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);			
		ELSE
			OPEN icursor FOR
			SELECT
				SD.item_eancode AS ean_code, SD.item_id, ITEM.add_freight, SD.max_price, SD.unit_id,
				SD.ps_remarks, RATE.godown_id, GDN.godown_name, UNIT.unit_desc, UNIT.unit_weight,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
				TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SUM(SD.item_qty-SD.return_qty) AS sale_qty,
				SD.sold_price AS sales_price, AVG(SD.cost_price) AS cost_price,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				array_to_string(ARRAY_AGG(sale_det_id ORDER BY sale_det_id), '#') AS sales_data,
				STOCK.stock, 0 AS sch_discount, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item
				FROM
					public.sale_details SD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
					INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_id = SD.unit_id
					INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
					INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
					INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
					INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  item_id = ITEM.item_id AND unit_id = RATE.unit_id
				) STOCK ON true
				WHERE
					SD.voucher_no = isales_voucherno AND SD.item_slno = isr_cust_id
				GROUP BY
					SD.item_id, ITEM.add_freight, SD.max_price, SD.unit_id, SD.ps_remarks, SD.item_eancode,
					RATE.godown_id, GDN.godown_name, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
					TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SD.sold_price, ITEM.add_cooly,
					UNIT.unit_loading, ITEM.item_tname, ITEM.item_ename, STOCK.stock, COMP.gst_applicable,
					ITEM.item_com_code, ITEM.service_item;
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--barcode
	THEN		
		IF (isales_voucherno = 0)
		THEN
			OPEN icursor FOR
			SELECT EAN.item_id, EAN.item_unit, ITEM.allow_sales_return, ITEM.item_ename, ITEM.item_status
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id			
				WHERE EAN.status = true AND lower(EAN.ean_code) = lower(ireturn_refno);
		ELSE
			OPEN icursor FOR
			SELECT SD.item_slno AS item_id, '' AS item_unit, ITEM.allow_sales_return, ITEM.item_ename
				FROM sale_details SD
					 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
				WHERE SD.voucher_no = isales_voucherno AND SD.status = true AND lower(SD.item_eancode) = lower(ireturn_refno);
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--sale voucherno using billno
	THEN
		OPEN icursor FOR
		SELECT voucher_no FROM sales WHERE company_id = icompany_id AND lower(bill_refno) = lower(ireturn_refno) AND status = true ORDER BY voucher_no DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--sales detail
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading,
			SAL.enable_freight, SAL.bill_amt, SAL.salesman_id, SAL.supervisor_id, SAL.agent_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name,
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SAL.agent_id) AS agent_name
		FROM 
			public.sales SAL
			INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE
			SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--godown name
	THEN
		OPEN icursor FOR
		SELECT godown_name FROM godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	----Existence of Adjustment
	THEN
		SELECT CASE WHEN (einv_irn is not null and einv_canceled = 0) THEN true ELSE false END AS einvoice,
			   CASE WHEN (ewb_no is not null and ewb_canceled = 0) THEN true ELSE false END AS eway_bill,
			   CASE WHEN einv_irn is not null THEN true ELSE false END AS edit_einv,
			   CASE WHEN ewb_no is not null THEN true ELSE false END AS edit_ewb
			   INTO ienable_loading, ienable_unloading, ienable_freight, iregional
			FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
					
		SELECT acc_refno, -payable AS payable, voucher_date INTO ireturn_refno, ibags_count, isr_date
			FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		OPEN icursor FOR
		SELECT ienable_loading AS einvoice, ienable_unloading AS eway_bill, ienable_freight AS edit_einv, iregional AS edit_ewb,
			   ireturn_refno AS acc_refno, ibags_count AS payable, isr_date AS voucher_date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--cancel claim
	THEN
		UPDATE public.expiry_return_detail SET ret_status = 'Cancelled' WHERE ret_detid = ivoucher_no;
-- 		UPDATE public.expiry_return SET status = false WHERE expret_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--load claim
	THEN
		OPEN icursor FOR
		SELECT DET.ret_detid, DET.ret_type, DET.ret_item_id, DET.ret_unit_id, DET.ret_batch_no, DET.ret_batch_date, DET.ret_expiry_date,
			   DET.ret_qty, DET.ret_reamarks, IGROUP.item_tax_claim
			FROM public.expiry_return_detail DET
		 		 INNER JOIN public.expiry_return RET ON RET.expret_id = DET.ret_id
		 		 INNER JOIN public.item_master ITM ON ITM.item_id = DET.ret_item_id
		 		 INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITM.item_group_id
			WHERE DET.ret_status = 'Open'; --AND ITM.item_comp_id IN (0, icompany_id) AND RET.customer_id = isr_cust_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--for confirmation
	THEN
		OPEN icursor FOR
		SELECT DET.ret_detid, RET.expret_date, CUST.cust_ename, CUST.cust_eadd2, ITEM.item_ename, UNIT.unit_desc,
			   DET.ret_mrp, DET.ret_qty, DET.ret_price, DET.ret_disc_perc, DET.ret_disc_amt, DET.ret_amount,
	   		   DET.ret_batch_no, DET.ret_batch_date, DET.ret_expiry_date, DET.ret_type, DET.ret_status,
			   TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, IGROUP.item_tax_claim
			FROM public.expiry_return_detail DET
		 		 INNER JOIN public.expiry_return RET ON RET.expret_id = DET.ret_id
		 		 INNER JOIN public.item_master ITEM ON ITEM.item_id = DET.ret_item_id
				 INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				 INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id		 		 
				 INNER JOIN public.units UNIT ON UNIT.unit_id = DET.ret_unit_id
				 INNER JOIN public.customers CUST ON CUST.cust_id = RET.customer_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			WHERE RET.expret_date::date BETWEEN isale_date AND isr_date AND RET.status = true AND DET.ret_status != 'Cancelled' AND
		  		  CASE WHEN iitems_count != 0 THEN ITEM.item_group_id = iitems_count ELSE RET.status = TRUE END AND
		  		  CASE WHEN isr_cust_id != 0 THEN RET.customer_id = isr_cust_id ELSE RET.status = TRUE END AND
		  		  CASE WHEN ivehicle_id != 0 THEN CUST.area_id = ivehicle_id ELSE RET.status = TRUE END AND
		  		  CASE WHEN iprice_level != 0 THEN AREA.city_id = iprice_level ELSE RET.status = TRUE END
			ORDER BY DET.ret_detid;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 17)	--save expiry return
	THEN
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			UPDATE public.expiry_return_detail
				SET ret_qty = ((xpath('//qty/text()', var_xml))[1]::text)::numeric,
					ret_price = ((xpath('//rate/text()', var_xml))[1]::text)::numeric,
					ret_disc_perc = ((xpath('//dis_perc/text()', var_xml))[1]::text)::numeric,
					ret_disc_amt = ((xpath('//dis_amt/text()', var_xml))[1]::text)::numeric,
					ret_amount = ((xpath('//total/text()', var_xml))[1]::text)::numeric,
					ret_status = 'Confirmed'
				WHERE ret_detid = ((xpath('//claim_id/text()', var_xml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--return all items from sales entry
	THEN
		OPEN icursor FOR
		SELECT SD.item_slno, SUM(SD.item_qty - SD.return_qty) AS item_qty
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
			WHERE SD.voucher_no = ivoucher_no AND SD.status = true AND ITEM.item_status = true AND ITEM.allow_sales_return = true
			GROUP BY SD.item_slno, SD.item_id, SD.unit_id
			ORDER BY SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--fphysical stock
DROP FUNCTION public.fphysical_stock;

CREATE OR REPLACE FUNCTION public.fphysical_stock(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icompany_id integer DEFAULT NULL::integer,
	iphysical_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iphysical_refno character varying DEFAULT NULL::character varying,
	iphysical_amt numeric DEFAULT NULL::numeric,
	idetail xml DEFAULT NULL::xml,
	iuser_id integer DEFAULT NULL::integer,
	iemployee_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE voucherslno 	  INTEGER DEFAULT 0;
DECLARE ixml              XML;

DECLARE temprow           RECORD;
DECLARE stkarray          BIGINT[];
DECLARE physicalqty       NUMERIC DEFAULT 0;
DECLARE balanceqty        NUMERIC DEFAULT 0;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, ITEM.item_id, RATE.unit_id, ITEM.batch_config,
			UNIT.unit_desc, RATE.cost_price, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.max_price,
			GDN.godown_id, GDN.godown_name, STOCK.stock, BARCODE.ean_code
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iuser_id = 0 THEN RATE.unit_slno = 0 ELSE RATE.unit_id = iuser_id END)
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN iphysical_amt = 0 THEN RATE.godown_id ELSE iphysical_amt END)
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = ITEM.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND company_id = icompany_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes
						WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
				) BARCODE ON true
			WHERE
				ITEM.item_id = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 15);
			iphysical_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									 (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 15), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 15, voucherslno, iphysical_date, iphysical_refno,
						iphysical_date, iphysical_refno, iphysical_amt, 100136, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = iphysical_date, bill_date = iphysical_date, bill_amount = iphysical_amt,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
					
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.physical_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetail))
		LOOP
			IF (((xpath('//diff_qty/text()', ixml))[1]::text)::numeric < 0)
			THEN
				physicalqty = ((xpath('//diff_qty/text()', ixml))[1]::text)::numeric * -1;
				balanceqty = 0;
				stkarray = (SELECT CASE WHEN array_to_string(STOCK.stock_id,',') = '' THEN ARRAY[max_stockid] ELSE stock_id END
							 	FROM (SELECT ARRAY_AGG(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date) AS stock_id,
											 MAX(stock_id ORDER BY stock_date) AS max_stockid
											FROM public.stocks
											WHERE acc_year = iacc_year AND company_id = icompany_id AND
									 			  godown_id = ((xpath('//godown_id/text()', ixml))[1]::text)::integer AND
									 			  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
									 			  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
									 			  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END
									) STOCK);
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (physicalqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = physicalqty;
						physicalqty = 0;
					ELSE
						balanceqty = temprow.stock;
						physicalqty = physicalqty - temprow.stock;
					END IF;
					
					INSERT INTO public.physical_stock(
						acc_year, voucher_no, company_id, physical_date, physical_refno, item_slno, item_id, unit_id,
						godown_id, stock_id, stock_type, batch_no, serial_no, batch_date, expiry_date, curr_stock,
						physical_qty, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, status,
						user_id, counter, diff_qty, item_eancode, employee_id, remarks)
						VALUES (iacc_year, ivoucher_no, icompany_id, iphysical_date, iphysical_refno,
							   	((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	   		((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
					       		temprow.stock_id, (xpath('//stock_type/text()', ixml))[1], (xpath('//batch_no/text()', ixml))[1],
					       		(xpath('//serial_no/text()', ixml))[1], ((xpath('//batch_date/text()', ixml))[1]::text)::date,
					       		((xpath('//expiry_date/text()', ixml))[1]::text)::date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					       		balanceqty, ((xpath('//cost_price/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					       		((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					       		((xpath('//max_price/text()', ixml))[1]::text)::numeric, true, iuser_id, icounter,
						   		((xpath('//diff_qty/text()', ixml))[1]::text)::numeric,
								(xpath('//item_eancode/text()', ixml))[1], iemployee_id, (xpath('//remarks/text()', ixml))[1]);
					EXIT WHEN physicalqty = 0;
				END LOOP;
			ELSE
				INSERT INTO public.physical_stock(
					acc_year, voucher_no, company_id, physical_date, physical_refno, item_slno, item_id, unit_id,
					godown_id, stock_type, batch_no, serial_no, batch_date, expiry_date, curr_stock,
					physical_qty, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, status,
					user_id, counter, diff_qty, item_eancode, employee_id, remarks)
					VALUES (iacc_year, ivoucher_no, icompany_id, iphysical_date, iphysical_refno,
						   ((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	   ((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
					       (xpath('//stock_type/text()', ixml))[1], (xpath('//batch_no/text()', ixml))[1],
					       (xpath('//serial_no/text()', ixml))[1], ((xpath('//batch_date/text()', ixml))[1]::text)::date,
					       ((xpath('//expiry_date/text()', ixml))[1]::text)::date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					       ((xpath('//physical_qty/text()', ixml))[1]::text)::numeric, ((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
						   ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					       ((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					       ((xpath('//max_price/text()', ixml))[1]::text)::numeric, true, iuser_id, icounter,
						   ((xpath('//diff_qty/text()', ixml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', ixml))[1], iemployee_id, (xpath('//remarks/text()', ixml))[1]);
			END IF;
		END LOOP;
		
		--diff qty < 0
		UPDATE public.stocks
			SET stock = (stock - PSU.physical_qty)
			FROM (SELECT stock_id, SUM(physical_qty) AS physical_qty FROM public.physical_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND diff_qty < 0 GROUP BY stock_id) PSU
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = PSU.stock_id;
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
		 		ivoucher_no, iacc_year, iphysical_date, iphysical_date, icompany_id, 15, iphysical_refno,
		 		iphysical_refno, PSU.stock_id, PSU.godown_id, PSU.item_id, PSU.unit_id, -PSU.physical_qty,
		 		STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM public.physical_stock PSU
					 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PSU.stock_id
				WHERE PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty < 0);
					
		--diff qty > 0
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
			min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, stock_recd)
			(SELECT
				ivoucher_no, iacc_year, iphysical_date, icompany_id, PSU.physical_det_id,
				iphysical_refno, PSU.godown_id, PSU.item_id, PSU.unit_id, PSU.diff_qty,
				PSU.cost_price, PSU.sales_pricea, PSU.sales_priceb, PSU.sales_pricec, PSU.max_price, 0,
			 	round((PSU.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PSU.batch_date, PSU.batch_no, PSU.serial_no, PSU.expiry_date, PSU.diff_qty
				FROM
					public.physical_stock PSU
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
			 		INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE
					PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty > 0);
					
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, iphysical_date, iphysical_date, icompany_id, 15, iphysical_refno, iphysical_refno,
				STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
				STK.sales_pricea, STK.pur_price_wot, STK.batch_no
				FROM public.physical_stock PSU
					 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PSU.physical_det_id AND STK.voucher_no = PSU.voucher_no
				WHERE PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty > 0);
				
		SELECT SUM(PHY.diff_qty) INTO physicalqty FROM (SELECT DISTINCT DTL.item_slno, DTL.diff_qty
			FROM public.physical_stock DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no)PHY;				
				
		SELECT SUM(DEL.item_qty) INTO balanceqty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		IF (physicalqty != balanceqty)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Stock: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO icounter
				FROM (SELECT ITEM.item_ename, SUM(DTL.diff_qty) AS return_qty, DEL.del_qty
						FROM public.physical_stock DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.diff_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', icounter;
			RETURN;
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iphysical_refno AS physical_refno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --select
	THEN
		OPEN icursor FOR
		SELECT
			PSU.item_eancode, PSU.item_id, PSU.stock_type, PSU.batch_no, PSU.serial_no, PSU.batch_date, PSU.expiry_date,
			PSU.curr_stock, SUM(PSU.physical_qty) AS physical_qty, PSU.cost_price, PSU.sales_pricea,
			PSU.sales_priceb, PSU.sales_pricec, PSU.max_price, PSU.godown_id, PSU.unit_id,
			ITEM.item_tname, ITEM.item_ename,
			ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, PSU.physical_date, PSU.physical_refno,
			PSU.voucher_no, PSU.diff_qty, PSU.employee_id, EMP.emp_name, PSU.remarks
			FROM
				public.physical_stock PSU
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PSU.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = PSU.godown_id
				LEFT JOIN public.employee_master EMP ON EMP.emp_id = PSU.employee_id
			WHERE
				PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no
			GROUP BY
				PSU.item_id, PSU.stock_type, PSU.batch_no, PSU.serial_no, PSU.batch_date, PSU.expiry_date,
				PSU.curr_stock, PSU.cost_price, PSU.sales_pricea, PSU.sales_priceb, PSU.sales_pricec,
				PSU.max_price, PSU.godown_id, PSU.unit_id, PSU.item_slno, ITEM.item_tname, ITEM.item_ename,
				ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, PSU.physical_date, PSU.physical_refno,
				PSU.voucher_no, PSU.item_eancode, PSU.diff_qty, PSU.employee_id, EMP.emp_name, PSU.remarks
			ORDER BY
				PSU.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) --delete
	THEN
		UPDATE stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.physical_stock SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;		
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.item_status
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--select mrp & price detail
	THEN
		OPEN icursor FOR
		SELECT cost_price, sales_pricea, sales_priceb, sales_pricec, max_price
			FROM public.stocks
			WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ivoucher_no AND
				  unit_id = iuser_id AND max_price = iphysical_amt
			ORDER BY stock_date DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--bulk select
	THEN
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, SUM(STK.stock) AS stock
			FROM public.item_master ITEM
		 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITEM.item_id
		 		 INNER JOIN public.stocks STK ON STK.item_id = IUR.item_id AND STK.unit_id = IUR.unit_id
			WHERE ITEM.status = true AND ITEM.item_status = true AND
				  STK.acc_year = iacc_year AND STK.company_id = icompany_id AND STK.godown_id = ivoucher_no AND 
				  CASE WHEN iphysical_refno::int != 0 THEN ITEM.item_group_id = iphysical_refno::int ELSE ITEM.status = true END AND
				  CASE WHEN iphysical_amt != 0 THEN ITEM.item_category = iphysical_amt ELSE ITEM.status = true END AND
				  CASE WHEN iuser_id != 0 THEN ITEM.item_section = iuser_id ELSE ITEM.status = true END AND
				  CASE WHEN iemployee_id != 0 THEN ITEM.supplier_id = iemployee_id ELSE ITEM.status = true END
			GROUP BY IUR.item_id, IUR.unit_id, ITEM.item_ename
			HAVING CASE WHEN icounter = 'Show Only Negative Stock' THEN SUM(STK.stock) < 0
						WHEN icounter = 'Show Only ZERO Stock' THEN SUM(STK.stock) = 0
					ELSE IUR.item_id != 0 END
			ORDER BY ITEM.item_ename;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--select max date of item
	THEN
		OPEN icursor FOR
		SELECT max(physical_date) AS physical_date FROM public.physical_stock WHERE acc_year = iacc_year AND item_id = ivoucher_no AND unit_id = icompany_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--select non batch stock detail
	THEN
		IF (ivoucher_no = 0)
		THEN
			OPEN icursor FOR
			SELECT UNT.unit_desc, GDN.godown_name, STK.stock, GDN.godown_id, RAT.unit_id, '' as max_price, '' as sale_price
				FROM public.item_unit_rates RAT
					 INNER JOIN public.units UNT ON UNT.unit_id = RAT.unit_id
					 INNER JOIN public.godowns GDN ON GDN.godown_id > 0					 
					 LEFT JOIN LATERAL (
						 SELECT unit_id, godown_id, SUM(stock) AS stock
						 	FROM public.stocks
						 	WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = iuser_id
						 	GROUP BY unit_id, godown_id
					 ) STK ON STK.unit_id = RAT.unit_id AND STK.godown_id = GDN.godown_id
				WHERE RAT.item_id = iuser_id AND CASE WHEN iregional = false THEN STK.stock != 0 ELSE RAT.unit_id is not null END
				ORDER BY RAT.unit_slno, GDN.godown_id;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT UNT.unit_desc, GDN.godown_name, STOCK.max_price, SUM(STOCK.stock) AS stock, STOCK.sales_pricea AS sale_price, STOCK.godown_id, STOCK.unit_id
				FROM public.stocks STOCK
		 			 INNER JOIN public.godowns GDN ON GDN.godown_id = STOCK.godown_id
					 INNER JOIN public.units UNT ON UNT.unit_id = STOCK.unit_id
				WHERE STOCK.acc_year = iacc_year AND STOCK.company_id = icompany_id AND STOCK.item_id = iuser_id
				GROUP BY STOCK.item_id, STOCK.unit_id, STOCK.godown_id, GDN.godown_name, STOCK.max_price, STOCK.sales_pricea, UNT.unit_desc
				HAVING CASE WHEN iregional = false THEN SUM(STOCK.stock) != 0 ELSE STOCK.item_id > 0 END
				ORDER BY STOCK.godown_id, STOCK.max_price;
			RETURN NEXT icursor;
		END IF;
	END IF;
END;
$BODY$;

--fproduction
DROP FUNCTION public.fproduction;

CREATE OR REPLACE FUNCTION public.fproduction(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	iproduction_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iproduction_type character varying DEFAULT NULL::character varying,
	iproduction_refno character varying DEFAULT NULL::character varying,
	igodown_id integer DEFAULT NULL::integer,
	iemployee_id character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iproductxml character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor 		refcursor DEFAULT 'cursor';
	voucherslno 	BIGINT;
	productionid	BIGINT;
	ixml           	XML;
	bomxml          XML;

	temprow         RECORD;
	stkarray        BIGINT[];
	bomqty          NUMERIC DEFAULT 0;
	balanceqty      NUMERIC DEFAULT 0;
	ALLSTOCK        BOOLEAN;	

BEGIN
	ALLSTOCK = (SELECT conf_value::boolean FROM configs WHERE conf_id = 69);

	IF (iflag = 1) --select products
	THEN		
		OPEN icursor FOR
		SELECT
			DISTINCT PRODUCT.product_id, PRODUCT.item_id, PRODUCT.unit_id,
			PRODUCT.packing_cost, PRODUCT.other_charge, UNIT.unit_desc, UNIT.unit_weight,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			TO_CHAR(CURRENT_DATE + (interval '1 Day') * ITEM.expiry_days, 'dd/MM/yyyy') AS expiry_date,
			STK.total_stock, RATE.sales_pricea, RATE.max_price
		FROM
			item_product_boms BOMS
			INNER JOIN item_products PRODUCT ON PRODUCT.product_id = BOMS.product_id
			INNER JOIN item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			LEFT JOIN LATERAL (
				SELECT SUM(STOCK.stock) AS total_stock
				FROM stocks STOCK
				WHERE STOCK.acc_year = iacc_year AND STOCK.item_id = PRODUCT.item_id AND STOCK.unit_id = PRODUCT.unit_id AND STOCK.godown_id = igodown_id AND CASE WHEN ALLSTOCK = TRUE THEN STOCK.acc_year = iacc_year ELSE STOCK.company_id = icompany_id END
		) AS STK ON true
		WHERE
			PRODUCT.status = true AND PRODUCT.is_active = true AND (CASE WHEN iproduction_refno = 'BOM' THEN BOMS.bom_item_id = ivoucher_no ELSE BOMS.product_id = ivoucher_no END)
			AND PRODUCT.product_id != ALL(string_to_array(iemployee_id, ',')::int[])
		ORDER BY
			PRODUCT.product_id;
		RETURN NEXT icursor;

	ELSIF(iflag = 2) --select rawmaterials
	THEN
		OPEN icursor FOR
		SELECT
			BOMS.bom_item_id, BOMS.bom_unit_id, (BOMS.bom_qty/PRODUCT.output_qty) AS bom_qty, 
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UNIT.unit_desc, BOMSTOCK.total_stock, RATE.cost_price, ITEM.allow_negative_stock
		FROM
			item_product_boms BOMS
			INNER JOIN item_master ITEM ON ITEM.item_id = BOMS.bom_item_id
			INNER JOIN units UNIT ON UNIT.unit_id = BOMS.bom_unit_id
			INNER JOIN item_products PRODUCT ON PRODUCT.product_id = BOMS.product_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = BOMS.bom_item_id AND RATE.unit_id = BOMS.bom_unit_id
			LEFT JOIN LATERAL (
				SELECT SUM(STOCK.stock) AS total_stock
				FROM public.stocks STOCK
				WHERE STOCK.acc_year = iacc_year AND STOCK.item_id = BOMS.bom_item_id AND
					  STOCK.unit_id = BOMS.bom_unit_id AND STOCK.godown_id = igodown_id AND
					  CASE WHEN ALLSTOCK = TRUE THEN STOCK.acc_year = iacc_year ELSE STOCK.company_id = icompany_id END
		) AS BOMSTOCK ON true
		WHERE
			BOMS.product_id = ivoucher_no
		ORDER BY
			BOMS.serial_id;
		RETURN NEXT icursor;

	ELSIF(iflag = 3) --packing insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 17);
			iproduction_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									   (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, bill_amount, ledger_code, voucher_status, status, user_id, counter)
				VALUES (iacc_year, icompany_id, 17, voucherslno, iproduction_date, iproduction_refno,
						iproduction_date, iproduction_refno, 0, 100135, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.stock_id = post.stock_id;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = iproduction_date, bill_date = iproduction_date,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
				
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iproductxml))
		LOOP
			INSERT INTO public.production(
				voucher_no, acc_year, company_id, production_date, production_refno, production_godown,
				employee_id, production_type, item_slno, product_id, item_id, unit_id,
				production_qty, curr_stock, bom_cost, packing_charge, labour_charge, other_charge,
				cost_price, batch_no, batch_date, expiry_date, status, user_id, counter, remarks,
				sales_price, max_price)
				VALUES (ivoucher_no, iacc_year, icompany_id, iproduction_date, iproduction_refno, igodown_id,
						string_to_array(iemployee_id, ',')::int[], iproduction_type,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//product_id/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//production_qty/text()', ixml))[1]::text)::numeric, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
						((xpath('//bom_cost/text()', ixml))[1]::text)::numeric, ((xpath('//packing_charge/text()', ixml))[1]::text)::numeric,
						((xpath('//labour_charge/text()', ixml))[1]::text)::numeric, ((xpath('//other_charge/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric, (xpath('//batch_no/text()', ixml))[1],
						((xpath('//batch_date/text()', ixml))[1]::text)::date, ((xpath('//expiry_date/text()', ixml))[1]::text)::date,
						true, iuser_id, icounter, iremarks, ((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric) RETURNING production_id INTO productionid;
						
			FOREACH bomxml in array xpath('//MaterialList', ixml)
			LOOP
				bomqty = ((xpath('//bom_qty/text()', bomxml))[1]::text)::numeric;
				balanceqty = 0;
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
					INTO stkarray
					FROM (
						SELECT
							array_to_string(array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND
								  CASE WHEN ALLSTOCK = TRUE THEN acc_year = iacc_year ELSE company_id = icompany_id END AND
								  godown_id = igodown_id AND
								  item_id = ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer AND
								  unit_id = ((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer
						) STOCK;
						
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						(SELECT ivoucher_no, iacc_year, iproduction_date, icompany_id, iproduction_refno,
								igodown_id, ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
								((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer, 0,
								cost_price, sales_pricea, max_price, cost_wot, 0
							   FROM public.item_unit_rates
							   WHERE item_id = ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer AND unit_id = ((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer)
							   RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (bomqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = bomqty;
						bomqty = 0;
					ELSE
						balanceqty = temprow.stock;
						bomqty = bomqty - temprow.stock;
					END IF;
					
					INSERT INTO public.production_consumption
						(acc_year, production_id, voucher_no, mat_lineno, cons_mat_id, cons_mat_unit,
						 mat_norm_qty, mat_cons_qty, mat_cons_cost, mat_stock_bal, mat_stock_data, status)
						VALUES (iacc_year, productionid, ivoucher_no, ((xpath('//mat_bom_id/text()', ixml))[1]::text)::integer, 
								((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
								((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer,
								((xpath('//mat_norm_qty/text()', bomxml))[1]::text)::numeric,
								balanceqty, temprow.cost_price, ((xpath('//mat_stock_bal/text()', bomxml))[1]::text)::numeric,
								temprow.stock_id, true);
					EXIT WHEN bomqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
		
		UPDATE public.stocks
			SET stock = (stock - CONS.mat_cons_qty)
			FROM (SELECT mat_stock_data, SUM(mat_cons_qty) AS mat_cons_qty FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY mat_stock_data) CONS
			WHERE stocks.stock_id = CONS.mat_stock_data;
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -CONS.mat_cons_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		public.production_consumption CONS
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = CONS.mat_stock_data
				WHERE
					CONS.acc_year = iacc_year AND CONS.voucher_no = ivoucher_no);
					
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, expiry_date, stock_recd)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, icompany_id, PD.production_id, PD.production_refno,
			 	PD.production_godown, PD.item_id, PD.unit_id, PD.production_qty, PD.cost_price, PD.cost_price,
			 	PD.cost_price, PD.cost_price, 0, 0,
			 	round((PD.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PD.batch_date, PD.batch_no, PD.expiry_date, 0
				FROM public.production PD
			 		 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		 INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		IF EXISTS (SELECT 1 FROM public.companys WHERE comp_id = icompany_id AND price_fixing != 'Do not Update When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = production.cost_price
				FROM public.production
				WHERE item_unit_rates.item_id = production.item_id AND item_unit_rates.unit_id = production.unit_id AND production.acc_year = iacc_year AND production.voucher_no = ivoucher_no;
		END IF;
					
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PD.production_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
			 	FROM public.production PD			 	
			 		 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.voucher_no = PD.voucher_no AND STK.pur_data = PD.production_id
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
					
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, iproduction_refno AS production_refno, (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 27) AS print_sticker;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 4) --select production items
	THEN
		OPEN icursor FOR
		SELECT
			PRDN.item_id, PRDN.unit_id, SUM(PRDN.production_qty) AS production_qty, PRDN.batch_no,
			PRDN.batch_date, PRDN.expiry_date, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
			PRDN.product_id, PRDN.curr_stock, UNIT.unit_desc, UNIT.unit_weight, PRDN.sales_price, PRDN.max_price,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name
			FROM
				production PRDN
				INNER JOIN item_master ITEM ON ITEM.item_id = PRDN.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRDN.unit_id
			WHERE
				PRDN.acc_year = iacc_year AND PRDN.voucher_no = ivoucher_no
			GROUP BY
				PRDN.item_id, PRDN.unit_id, PRDN.batch_no, PRDN.batch_date,
				PRDN.expiry_date, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
				PRDN.product_id, PRDN.curr_stock, ITEM.item_tname, ITEM.item_ename,
				UNIT.unit_desc, UNIT.unit_weight, PRDN.item_slno, PRDN.sales_price, PRDN.max_price
			ORDER BY
				PRDN.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) --select BOM
	THEN
		OPEN icursor FOR
		SELECT
			CONS.mat_lineno, CONS.cons_mat_id, CONS.cons_mat_unit, CONS.mat_norm_qty, SUM(CONS.mat_cons_qty) AS mat_cons_qty,
			CONS.mat_stock_bal, UNIT.unit_desc, RATE.cost_price,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, ITEM.allow_negative_stock
			FROM
				production_consumption CONS
				INNER JOIN item_master ITEM ON ITEM.item_id = CONS.cons_mat_id
				INNER JOIN units UNIT ON UNIT.unit_id = CONS.cons_mat_unit
				INNER JOIN item_unit_rates RATE ON RATE.item_id = CONS.cons_mat_id AND RATE.unit_id = CONS.cons_mat_unit
			WHERE
				CONS.acc_year = iacc_year AND CONS.voucher_no = ivoucher_no
			GROUP BY
				CONS.mat_lineno, CONS.cons_mat_id, CONS.cons_mat_unit, CONS.mat_norm_qty, CONS.mat_stock_bal,
				ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, RATE.cost_price, CONS.production_id, ITEM.allow_negative_stock
			ORDER BY
				CONS.production_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) --select production
	THEN
		OPEN icursor FOR
		SELECT
			PRODN.voucher_no, PRODN.production_refno, PRODN.production_date, PRODN.production_godown,
			PRODN.production_type, PRODN.employee_id, PRODN.company_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE concat(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(PRODN.employee_id) ) AS employee_name
			FROM
				production PRODN
			WHERE
				PRODN.acc_year = iacc_year AND PRODN.voucher_no = ivoucher_no
			LIMIT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 7) --remove
	THEN
		UPDATE production_consumption SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE production SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.stock_id = post.stock_id;
		DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF(iflag = 9) --repack insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 17);
			iproduction_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									   (SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, bill_amount, ledger_code, voucher_status, status, user_id, counter)
				VALUES (iacc_year, icompany_id, 17, voucherslno, iproduction_date, iproduction_refno,
						iproduction_date, iproduction_refno, 0, 100135, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			UPDATE stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.stock_id = post.stock_id;
			DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE acc_voucher_header
				SET	voucher_date = iproduction_date, bill_date = iproduction_date,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iproductxml))
		LOOP
			bomqty = ((xpath('//production_qty/text()', ixml))[1]::text)::numeric;
			balanceqty = 0;
			SELECT
				CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
				INTO stkarray
				FROM (
					SELECT
						array_to_string(array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date), ',') AS stock_id,
						max(stock_id ORDER BY stock_date) AS max_stockid
						FROM
							stocks
						WHERE
							acc_year = iacc_year AND company_id = icompany_id AND godown_id = igodown_id AND
							item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
							unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer
					) STOCK;
					
			FOR temprow IN
        		SELECT * FROM stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    		LOOP
				IF (bomqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
				THEN
					balanceqty = bomqty;
					bomqty = 0;
				ELSE
					balanceqty = temprow.stock;
					bomqty = bomqty - temprow.stock;
				END IF;
				
				INSERT INTO public.production(
					voucher_no, acc_year, company_id, production_date, production_refno, production_godown,
					employee_id, production_type, item_slno, product_id, item_id, unit_id,
					production_qty, stock_data, curr_stock, bom_cost, packing_charge, labour_charge, other_charge,
					cost_price, batch_no, batch_date, expiry_date, status, user_id, counter, remarks, sales_price, max_price)
					VALUES (ivoucher_no, iacc_year, icompany_id, iproduction_date, iproduction_refno, igodown_id,
							string_to_array(iemployee_id, ',')::int[], iproduction_type,
							((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//product_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							balanceqty, temprow.stock_id, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//bom_cost/text()', ixml))[1]::text)::numeric, ((xpath('//packing_charge/text()', ixml))[1]::text)::numeric,
							((xpath('//labour_charge/text()', ixml))[1]::text)::numeric, ((xpath('//other_charge/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric, (xpath('//batch_no/text()', ixml))[1],
							((xpath('//batch_date/text()', ixml))[1]::text)::date, ((xpath('//expiry_date/text()', ixml))[1]::text)::date,
							true, iuser_id, icounter, iremarks, ((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
						   ((xpath('//max_price/text()', ixml))[1]::text)::numeric) RETURNING production_id INTO productionid;
				EXIT WHEN bomqty = 0;
			END LOOP;
			
			FOREACH bomxml in array xpath('//MaterialList', ixml)
			LOOP
				INSERT INTO public.production_consumption
					(acc_year, production_id, voucher_no, mat_lineno, cons_mat_id, cons_mat_unit,
					mat_norm_qty, mat_cons_qty, mat_cons_cost, mat_stock_bal, status)
					VALUES (iacc_year, productionid, ivoucher_no, ((xpath('//mat_bom_id/text()', ixml))[1]::text)::integer,
							((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
							((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer,
							((xpath('//mat_norm_qty/text()', bomxml))[1]::text)::numeric,
							((xpath('//bom_qty/text()', bomxml))[1]::text)::numeric,
							((xpath('//mat_cons_cost/text()', bomxml))[1]::text)::numeric,
							((xpath('//mat_stock_bal/text()', bomxml))[1]::text)::numeric, true);
			END LOOP;
		END LOOP;
		
		--minus stock
		UPDATE stocks
			SET stock = (stock - PRODN.production_qty)
			FROM (SELECT stock_data, SUM(production_qty) AS production_qty FROM production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_data) PRODN
			WHERE stocks.stock_id = PRODN.stock_data;
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -PROD.production_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		production PROD
					INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PROD.stock_data
				WHERE
					PROD.acc_year = iacc_year AND PROD.voucher_no = ivoucher_no);
				
		--plus stock
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, icompany_id, PD.consumption_serial_id,
			 	iproduction_refno, igodown_id, PD.cons_mat_id, PD.cons_mat_unit, PD.mat_cons_qty,
			 	PD.mat_cons_cost, PD.mat_cons_cost, PD.mat_cons_cost, PD.mat_cons_cost, 0, 0, 0
				FROM
					production_consumption PD
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
					
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PROD.mat_cons_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		production_consumption PROD
					INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.voucher_no = ivoucher_no AND STK.pur_data = PROD.consumption_serial_id
				WHERE
					PROD.acc_year = iacc_year AND PROD.voucher_no = ivoucher_no);

		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iproduction_refno AS production_refno, false AS print_sticker;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--fwhatsapp
CREATE OR REPLACE FUNCTION public.fwhatsapp(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1)	--select config value
	THEN
		OPEN icursor FOR
		SELECT (SELECT conf_value FROM public.configs WHERE conf_id = 94) AS whatsapp_url,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 93) AS customer_id;
		RETURN icursor;
		
	ELSIF (iflag = 2)	--select voucher detail
	THEN
		OPEN icursor FOR
		SELECT AVH.bill_date, AVH.bill_amount, AVH.bill_refno, AVT.voucher_desc, AVH.voucher_code, coalesce(NULLIF(CUST.whatsapp_no,''), CUST.ledger_phone) AS whatsapp_no,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 94) AS whatsapp_url,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 93) AS customer_id
			FROM public.acc_voucher_header AVH
		 		 INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AVH.voucher_code
				 INNER JOIN public.acc_ledgers CUST ON CUST.ledger_code = AVH.ledger_code
			WHERE AVH.acc_year = iacc_year AND AVH.trans_id = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--select whatsapp no
	THEN
		OPEN icursor FOR
		SELECT coalesce(NULLIF(whatsapp_no,''), ledger_phone) AS whatsapp_no
			FROM public.acc_ledgers
			WHERE ledger_code = ivoucher_no;
		RETURN icursor;

	END IF;
END;
$BODY$;


--fsupplier_master
DROP FUNCTION public.fsupplier_master;

CREATE OR REPLACE FUNCTION public.fsupplier_master(
	iflag integer,
	isup_company integer DEFAULT NULL::integer,
	isup_group integer DEFAULT NULL::integer,
	isup_id integer DEFAULT NULL::integer,
	isup_name text DEFAULT NULL::text,
	isup_address1 text DEFAULT NULL::text,
	isup_address2 text DEFAULT NULL::text,
	isup_address3 text DEFAULT NULL::text,
	istate_code character varying DEFAULT NULL::character varying,
	ipincode text DEFAULT NULL::text,
	isup_short text DEFAULT NULL::text,
	isup_tel text DEFAULT NULL::text,
	isup_phone text DEFAULT NULL::text,
	imail_id text DEFAULT NULL::text,
	iwebsite_address character varying DEFAULT NULL::character varying,
	icheque_pre_name text DEFAULT NULL::text,
	icredit_days integer DEFAULT NULL::integer,
	ipurchase_type integer DEFAULT NULL::integer,
	isup_status boolean DEFAULT NULL::boolean,
	igst_type character varying DEFAULT NULL::character varying,
	igst_no character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	iis_customer boolean DEFAULT NULL::boolean,
	icollection_days character varying DEFAULT NULL::character varying,
	iregional_name character varying DEFAULT NULL::character varying,
	iregional_address1 character varying DEFAULT NULL::character varying,
	iregional_address2 character varying DEFAULT NULL::character varying,
	iregional_address3 character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iis_godown boolean DEFAULT NULL::boolean,
	istate_name character varying DEFAULT NULL::character varying,
	iwhatsapp_no character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code = isup_id)
		THEN
			INSERT INTO public.acc_ledgers
				(company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				 ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email,
				 ledger_tel, ledger_phone, bill_balance, gst_no, pan_no, gst_type, state_code, active_status,
				 status, ledger_entry, is_godown, state_name, whatsapp_no)
				VALUES (isup_company, 49, isup_name, isup_short, isup_address1, isup_address2, isup_address3,
						ipincode, iregional_name, iregional_address1, iregional_address2, iregional_address3,
						imail_id, isup_tel, isup_phone, true, igst_no, ipan_no, igst_type, istate_code,
						isup_status, true, false, iis_godown, istate_name, iwhatsapp_no) RETURNING ledger_code INTO isup_id;

			INSERT INTO public.suppliers
				(sup_id, sup_name, sup_address1, sup_address2, sup_address3, pincode, state_code, sup_short,
				 sup_tel, sup_phone, mail_id, credit_days, purchase_type, active_status, sup_group, sup_company,
				 website_address, cash_disc_perc, is_customer, collection_days, gst_no, pan_no, gst_type,
				 regional_name, regional_address1, regional_address2, regional_address3, status,
				 is_godown, state_name, whatsapp_no)
				VALUES (isup_id, isup_name, isup_address1, isup_address2, isup_address3, ipincode, istate_code,
				 		isup_short, isup_tel, isup_phone, imail_id, icredit_days, ipurchase_type, isup_status,
				 		isup_group, isup_company, iwebsite_address, icash_disc_perc, iis_customer, icollection_days,
				 		igst_no, ipan_no, igst_type, iregional_name, iregional_address1, iregional_address2,
				 		iregional_address3, true, iis_godown, istate_name, iwhatsapp_no);
						
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);						
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>10, ilog_keyno=>isup_id) INTO source_json;
			
			UPDATE public.acc_ledgers
				SET company_id = isup_company, ledger_ename = isup_name, ledger_short = isup_short,
					ledger_eadd1 = isup_address1, ledger_eadd2 = isup_address2, ledger_eadd3 = isup_address3,
					ledger_pincode = ipincode, state_code = istate_code, ledger_tname = iregional_name,
					ledger_tadd1 = iregional_address1, ledger_tadd2 = iregional_address2,
					ledger_tadd3 = iregional_address3, ledger_email = imail_id, ledger_tel = isup_tel,
					ledger_phone = isup_phone, gst_no = igst_no,  pan_no = ipan_no,  gst_type = igst_type,
					is_godown = iis_godown, active_status = isup_status, state_name = istate_name, whatsapp_no = iwhatsapp_no
				WHERE ledger_code  = isup_id;

			UPDATE public.suppliers
				SET sup_name = isup_name, sup_address1 = isup_address1,  sup_address2 = isup_address2, 
					sup_address3 = isup_address3, pincode = ipincode, state_code = istate_code,
					sup_short = isup_short, sup_tel = isup_tel, sup_phone = isup_phone, mail_id = imail_id,
					credit_days = icredit_days, purchase_type = ipurchase_type, active_status = isup_status, 
					sup_group = isup_group, sup_company = isup_company, website_address = iwebsite_address, 
					cash_disc_perc = icash_disc_perc, is_customer = iis_customer, collection_days = icollection_days,
					gst_no = igst_no, pan_no = ipan_no, gst_type = igst_type, regional_name = iregional_name, 
					regional_address1 = iregional_address1, regional_address2 = iregional_address2, 
					regional_address3 = iregional_address3, is_godown = iis_godown, state_name = istate_name, whatsapp_no = iwhatsapp_no
				WHERE sup_id = isup_id;
				
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		OPEN icursor FOR 
		SELECT isup_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.suppliers WHERE sup_id = isup_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers SET active_status = false WHERE ledger_code = isup_id;
		UPDATE public.suppliers SET active_status = false WHERE sup_id = isup_id RETURNING sup_name INTO isup_name;		
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	ELSIF (iflag = 4)	--duplicate supplier name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_ledgers WHERE lower(ledger_ename) = lower(isup_name) AND ledger_code != isup_id AND status = true;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--supplier bulk upload
	THEN
		SELECT group_id INTO isup_group FROM public.supplier_groups LIMIT 1;
		SELECT state_name INTO istate_name FROM public.state_codes WHERE state_code = istate_code LIMIT 1;

		PERFORM public.fsupplier_master(iflag:=1, isup_company:=isup_company, isup_group:=isup_group, isup_id:=isup_id,
						  isup_name:=isup_name, isup_address1:=isup_address1, isup_address2:=isup_address2,
						  isup_address3:=isup_address3, ipincode:=ipincode, istate_code:=istate_code,
						  isup_short:=isup_short, isup_tel:=isup_tel, isup_phone:=isup_phone, imail_id:=imail_id,
						  iwebsite_address:=iwebsite_address, icredit_days:=icredit_days, ipurchase_type:=ipurchase_type,
						  isup_status:=isup_status, igst_type:=igst_type, igst_no:=igst_no,
						  ipan_no:=ipan_no, icash_disc_perc:=icash_disc_perc, iregional_name:=iregional_name,
						  iregional_address1:=iregional_address1, iregional_address2:=iregional_address2,
						  iregional_address3:=iregional_address3, iuser_id:=iuser_id,
						  iis_godown:=iis_godown, istate_name:=istate_name);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;		
	END IF;
END;
$BODY$;

--update stylesheet from ssdata
UPDATE style_sheets SET style_css = $$/*WIDGET CSS*/
QDialog {
	background:white;
}
QComboBox QAbstractItemView {
	selection-background-color: &&STYLE_COLOR&&;
	selection-color: white;
}
QToolButton {
	qproperty-iconSize: &&STYLE_ICON_SIZE&&px;
}
QPushButton {
	font-weight:bold;
}
QFrame[voucher_entry="true"] QFrame::disabled{
	background:none;color:black;
}
QGroupBox[voucher_entry="true"] QGroupBox::disabled{
	background:none;color:black;
}
QLineEdit::disabled, QComboBox::disabled, QDateTimeEdit::disabled, QTextEdit::disabled {
	background:white;color:black;
}
QLabel[mainWindow="true"] {
	font-weight:bold;
	padding:5 0 5 5px;
	background:#4682B4;
	color:white;
}
#lblEntryFormTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	background:&&STYLE_TITLE_BGCOLOR&&;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
	font-weight:bold;
	padding:2px; 
}

/*FOCUS
QComboBox::focus{
	border:2px solid red;
	border-style:outset
}
QLineEdit::focus{
	border:2px solid red;
	border-style:outset
}*/

/*SALES SCREEN CSS*/
#lESalePV {
	font:25pt;
	font-weight:bold;
	color:#00aa00;
}
QLineEdit[invoiceamount="true"] {
	background:transparent;
	font: 40pt;
	font-weight:bold
}
QLineEdit[bill_total="true"] {
	background:transparent;
	font: 60pt;
	font-weight:bold
}

/*SALES RETURN CSS*/
QLineEdit[returnamount="true"] {
	background:transparent;
	font: 75 45pt "Univers Condensed";
	font-weight:bold
}

/*MESSAGEBOX CSS*/
QMessageBox {background-color: &&STYLE_COLOR&&;}
QMessageBox QLabel {font-weight:bold;color:white}
QMessageBox QAbstractButton {font-weight:bold;padding:5px;}
QMessageBox QAbstractButton::focus {background-color: black;color:white}

/*MENU CSS*/
QMenuBar {background-color: &&STYLE_MENU_COLOR&&; color: white;}
QMenuBar::item:selected {border: 1px solid white;}
QMenuBar::item:pressed {border: 1px solid white; color: white;}
QMenu {background-color: &&STYLE_MENU_COLOR&&;}
QMenu::icon {margin: 5px;}
QMenu::item {padding: 5px 15px 5px 10px; background:white;border-left:25px solid #dfdfdf;}
QMenu::item:selected {color: white; padding: 4px 14px 4px 32px; background-color: &&STYLE_MENU_COLOR&&; border: 1px solid white;}
QMenu::separator {height: 1px; border-left:25px solid #dfdfdf;border-right:5px solid white;}
QMenu::indicator {width: 18px;height: 18px;}

/*TABLE CSS*/
QHeaderView::section:horizontal {
	height: &&STYLE_TABLE_HEADER_HEIGHT&&px;
	background: &&STYLE_TABLE_HEADER_COLOR&&;
	color:black;
	font-weight:bold;
	border: 2px solid #A9A9A9;
	border-left:none;
}
	
QHeaderView::section:vertical {
	width: 40px;
}

QHeaderView {
	background:&&STYLE_TABLE_BGCOLOR&&;
}

QTableView {
	background:&&STYLE_TABLE_BGCOLOR&&;
	alternate-background-color: &&STYLE_TABLE_ALT_BGCOLOR&&;
	gridline-color: #b6b6b6;
	border: 1px solid #A9A9A9;
	border-top:none
}

QTableView::item:selected {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

QTableWidget QLineEdit{
	border:none;
}

/*QTableView::item:focus {background-color: &&STYLE_FOCUS_BGCOLOR&&; color:white;}*/

/*TRANSACTION TABLE CSS*/
QTableView::item:selected[transaction=true] {
	background-color: &&STYLE_TRA_TABLE_SELECT_COLOR&&;
	color:black;
}
QTableView::item:focus[transaction=true] {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

/*REPORT CSS*/
#fReportSearch {
	background:#efebe7;
	border:1px solid silver;
	border-right:0px;
}
QFrame[MyReport = true] QPushButton {
	font-weight:bold;
}
QFrame[MyReport = true], QDialog[MyReport = true] {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}
#lblReportTitle {
	font:12pt;
	font-weight:bold;
	padding:5px;
	padding-top:10px;
	padding-bottom:10px;
}
#lblCondition {
	padding:10px;
	padding-top:0px;
	padding-bottom:5px;
}
#FCondition {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}

/*MAINVIEW CSS*/
QFrame#fMainviewButtons {
	border:2px solid #E8E8E8;
	border-left:transparent;
	border-right:transparent;
	border-top:transparent;
}
QLabel#labelMainViewTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	font-weight: bold;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
}$$;





---version update addition to ss
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (320, 561, $$chkUnLoading$$, 12, false, $$CheckBox UnLoading$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (282, 562, $$chkUnLoading$$, 12, false, $$CheckBox UnLoading$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (369, 563, $$chkUnLoading$$, null, false, $$CheckBox UnLoading$$, null);	
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (38, 564, $$chkBoxUnLoading$$, null, false, $$CheckBox UnLoading$$, null);	
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (408, 565, $$chkUnLoading$$, null, false, $$CheckBox UnLoading$$, null);	
	
UPDATE public.customers SET unloading_charge = false;

ALTER TABLE public.sales_return
    ADD COLUMN enable_unloading boolean;
    
ALTER TABLE public.quotations
    ADD COLUMN enable_unloading boolean;
        
UPDATE public.sales_return SET enable_unloading = false;

UPDATE public.grid_details SET grid_sql = $$SELECT 
	unit_id, unit_desc, unit_code, decimal_count, unit_weight
FROM
	units
WHERE
	status = true
ORDER BY 
	unit_desc$$
	
WHERE grid_id = 512;

DELETE FROM public.grid_columns WHERE grid_id = 512;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	512,	0,	$$Text$$,	$$Unit ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	512,	1,	$$Text$$,	$$Unit Name$$,	25,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	512,	2,	$$Text$$,	$$Decimals$$,	25,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	512,	3,	$$Text$$,	$$Weight$$,	25,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	512,	4,	$$Text$$,	$$Loading Charge$$,	25,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


--update fsales
DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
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
DECLARE iewbxml           XML;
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
DECLARE allgdnstk         BOOLEAN;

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
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM public.users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'ddMonyy'), '/') END),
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
			UPDATE public.customers SET billed_date = isale_date::date WHERE cust_id = isale_cust_id;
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
				UPDATE public.sales_order_details
					SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
						so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
					FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
					WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
					UPDATE public.sales_orders
						SET billed_date  = null,
							so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
							del_items_count = (sales_orders.items_count - SOD.items_count)
						FROM
							public.sales SAL
							INNER JOIN LATERAL(
								SELECT COUNT(*) AS items_count
									FROM public.sales_order_details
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
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;						
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
					  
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
			RAISE EXCEPTION  'Sale Category No is Zero';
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
		
		iewbxml = XMLPARSE(CONTENT iewb_detail);
		
		INSERT INTO public.sales(
			voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			vehicle_tripno, enable_loading, enable_unloading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			user_id, counter, remarks, surcharge_amt, session_id, tender_amt, refund_amt, tcs_perc, tcs_amt,
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type, cust_address,
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date, isale_no, isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_unloading, ienable_freight, ienable_loyalty, ienable_promotion,
			 		ienable_commision, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
			 		ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
			 		icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ibill_amt, isale_profit,
			 		string_to_array(idisc_brands,',')::int[], icash_amount, ibank_amount, icredit_amount,
					ibank_account, CASE WHEN printcount is null THEN string_to_array('0,0,0', ',')::int[] ELSE string_to_array(printcount, ',')::int[] END,
			 		CASE WHEN chitno is null THEN 0 ELSE chitno END, deltaken, false, false, true, iuser_id,
			 		icounter, iremarks, isurcharge_amt, isession_id, itender_amt, irefund_amt, itcs_perc,
					itcs_amt, itotal_weight, idispatch_id, igst_type, istate_code,
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address,
				    iagent_id, iagent_comm_amt,
				    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END) RETURNING sale_id INTO saleid;
					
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
					iremarks, isale_cust_id, (xpath('//cust_name/text()', iewbxml))[1]::text,
					(xpath('//cust_addr1/text()', iewbxml))[1]::text, (xpath('//cust_addr2/text()', iewbxml))[1]::text,
					(xpath('//cust_addr3/text()', iewbxml))[1]::text, (xpath('//cust_loc/text()', iewbxml))[1]::text,
					((xpath('//cust_pin/text()', iewbxml))[1]::text)::integer, (xpath('//cust_stdcd/text()', iewbxml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', iewbxml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', iewbxml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', iewbxml))[1]::text, ((xpath('//subsupply_type/text()', iewbxml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', iewbxml))[1]::text,
					((xpath('//ewb_transmode/text()', iewbxml))[1]::text)::integer, (xpath('//ewb_transid/text()', iewbxml))[1]::text,
					(xpath('//ewb_transnam/text()', iewbxml))[1]::text, ((xpath('//ewb_distance/text()', iewbxml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', iewbxml))[1]::text, ((xpath('//ewb_docdate/text()', iewbxml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', iewbxml))[1]::text, ((xpath('//ewb_tratype/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', iewbxml))[1]::text, (xpath('//ship_addr1/text()', iewbxml))[1]::text,
					(xpath('//ship_addr2/text()', iewbxml))[1]::text, (xpath('//ship_addr3/text()', iewbxml))[1]::text,
					(xpath('//ship_loc/text()', iewbxml))[1]::text, ((xpath('//ship_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', iewbxml))[1]::text, (xpath('//ship_gstin/text()', iewbxml))[1]::text,
					(xpath('//dispatch_trdnm/text()', iewbxml))[1]::text, (xpath('//dispatch_addr1/text()', iewbxml))[1]::text,
					(xpath('//dispatch_addr2/text()', iewbxml))[1]::text, (xpath('//dispatch_addr3/text()', iewbxml))[1]::text,
					(xpath('//dispatch_loc/text()', iewbxml))[1]::text, ((xpath('//dispatch_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', iewbxml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', iewbxml))[1]::text, (xpath('//dispatch_stnam/text()', iewbxml))[1]::text,
				    (xpath('//cust_stnam/text()', iewbxml))[1]::text);
					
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
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric * coalesce(NULLIF(((xpath('//qty_length/text()', ixml))[1]::text)::numeric,0),1); --* ((xpath('//qty_length/text()', ixml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
						  		  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
						  		  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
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
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id,
											    iitem_name:=(xpath('//item_name/text()', ixml))[1]::text, inegatvie_stock:=((xpath('//negative_stock/text()', ixml))[1]::text)::boolean);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  	  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
							    	  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  	  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  	  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  	  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
						  			     WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', batchxml))[1]::text
						  		      ELSE unit_id > 0 END) STOCK;
				END IF;
						
				IF ((xpath('//negative_stock/text()', ixml))[1]::text = 'false' AND saleqty > coalesce(avail_stock,0))
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								(xpath('//item_eancode/text()', ixml))[1],
								((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//cost_wot/text()', ixml))[1]::text)::numeric, 0)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY godown_id, stock_date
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
					 	salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot)
						VALUES (ivoucher_no, iacc_year, saleid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					 			((xpath('//order_det_id/text()', ixml))[1]::text)::integer, temprow.stock_id, temprow.batch_date,
					 			temprow.batch_no, temprow.serial_no, temprow.expiry_date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					 			(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					 			((xpath('//unit_id/text()', ixml))[1]::text)::integer, temprow.godown_id,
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
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric,
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric END);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year AND stock_id = temprow.stock_id AND ((xpath('//service_item/text()', ixml))[1])::text = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
			
			--insert tax log
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 5, ivoucher_no, icompany_id, isale_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						ibill_refno, isale_date, isale_date, ibill_refno, 'N',
						(((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric - ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric),
						((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric, 
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', ixml))[1]::text)::numeric, ibill_amt,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cess_perc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate_btax/text()', ixml))[1]::text)::numeric,
						((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
					   	(((xpath('//item_discount/text()', ixml))[1]::text)::numeric + ((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric + ((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric + ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric));
						
			INSERT INTO public.sale_bill_items(
				bill_seq_id, bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id,
				bill_unit_id, bill_item_qty, bill_item_rate, bill_item_disc_perc, bill_item_disc_amt,
				bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
				VALUES (DEFAULT, NOW(), ivoucher_no, ibill_refno, isale_date, isale_cust_id,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					 	((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
						((xpath('//sold_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric,
					   	((xpath('//cost_price/text()', ixml))[1]::text)::numeric, icompany_id);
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
			UPDATE public.sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty + BOD.item_qty), supply_qty = null,
					so_completed = CASE WHEN (sales_order_details.item_del_qty + BOD.item_qty) >= sales_order_details.item_qty THEN true ELSE false END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;						
				
			UPDATE public.sales_orders
				SET billed_date = isale_date,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM ( SELECT COUNT(*) AS items_count
							FROM public.sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iso_id
					) SOD
				WHERE
					sales_orders.acc_year = iacc_year AND sales_orders.so_id = iso_id;
		ELSIF (iorder_type = 'Mobile Order')
		THEN
			UPDATE public.web_order_detail
				SET completed = true
				FROM sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no
					  AND web_order_detail.detail_id = sale_details.order_det_id;
					  
			UPDATE public.web_orders
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN true ELSE false END FROM web_order_detail WHERE completed = true AND order_id = web_orders.order_id) END
				WHERE order_id = iso_id;
		ELSIF (iorder_type = 'Quotation')
		THEN
			UPDATE public.quotations SET quote_completed = true WHERE acc_year = iacc_year AND voucher_no = iso_id;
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
		
	--CREDIT AND DEBIT VERIFICATION
	/*IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
	THEN
		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
			FROM public.acc_vouchers AV
	 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
			WHERE AV.voucher_no = ivoucher_no;
	
		RAISE EXCEPTION  '%', iremarks;
		RETURN;
	END IF;*/
		
	--STOCK DATA VERIFICATION
	SELECT SUM(DTL.item_qty) INTO ibags_count
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (ibags_count != -coalesce(igross_amt,0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', ibags_count, igross_amt;
		RETURN;
	END IF;		
	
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
		SELECT negstk_apl INTO ienable_loading FROM public.companys WHERE comp_id = icompany_id;
		
		OPEN icursor FOR
		SELECT
			SD.item_slno, SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id,
			GDN.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty)/coalesce(NULLIF(SD.qty_length,0),1) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, AVG(SD.cost_wot) AS cost_price_wot, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount,
			CASE WHEN SD.service_item = 'Y' THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id --CASE WHEN ienable_loading = true THEN QWS.godown_id ELSE  END
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
			GROUP BY
				SD.order_det_id, SD.curr_stock, SD.item_eancode, SD.item_id, SD.unit_id, GDN.godown_id,
				GDN.godown_name, SD.item_weight, SD.order_qty, SD.qty_length, SD.free_tag, SD.item_rate,
				SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty, SD.item_discount, SD.sch_disc_perc,
				SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc, SD.bill_schm_amt, SD.cash_disc_perc,
				SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax, SD.item_tax_perc, SD.item_tax_amt,
				SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight, SD.item_freight_amt, SD.item_cooly,
				SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price, SD.selling_price, SD.sold_price, 
				SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free, SD.salesman_id, SD.remarks, SD.service_item,
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname, ITEM.item_com_code,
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
			public.sale_details SD
			INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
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
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year=iacc_year AND voucher_no=ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type INTO tempstring FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (tempstring = 'Sales Order')
		THEN
			UPDATE public.sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty - BOD.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty - BOD.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
				FROM (SELECT order_det_id, SUM(item_qty) AS item_qty FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY order_det_id) BOD
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = BOD.order_det_id;											
				
			UPDATE public.sales_orders
				SET billed_date  = null,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = (sales_orders.items_count - SOD.items_count)
				FROM
					public.sales SAL
					INNER JOIN LATERAL(
						SELECT COUNT(*) AS items_count
							FROM public.sales_order_details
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
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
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
			 cust_phone, so_id, so_no, so_date, sale_category, sale_no, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date,  isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, 0, iprice_level, iuser_refno,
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
			 	salesman_id, remarks, status, price_level, service_item, cost_wot)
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
					   	(xpath('//service_item/text()', ixml))[1], ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric);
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
			CUST.debit_allowed, AREA.distance_km, CUST.cust_phone1, CUST.cooly, CUST.allow_promotion, CUST.unloading_charge,
			CUST.allow_loyalty, CUST.price_level, CUST.allow_discount, CUST.overdue_billing, CUST.cust_disc_perc,
			CUST.default_salesman[1] AS salesman_id, EMP.salesman_name, CUST.debit_limit,
			COMP.tcs_applicable AS tcs_company, CUST.gst_type, CUST.state_code,
			CON.contract_id, SAL.total_sales, LOYCRD.cust_points, CUST.state_name, concat((CURRENT_DATE - CUST.billed_date),' days : ', to_char(CUST.billed_date, 'dd/MM/yy')) AS billed_date,
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan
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
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.weigh_scale, UNIT.decimal_count, ITEM.batch_config,			
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code AS barcode,
			(REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock, QWS.json_qws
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
					WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND company_id = icompany_id AND
						  CASE WHEN ienable_loading = false THEN godown_id = GDN.godown_id ELSE godown_id > 0 END
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT ean_code FROM public.ean_codes WHERE item_id = isale_cust_id AND status = true LIMIT 1
			) EAN ON true
			LEFT JOIN LATERAL (
				SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
			LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id
						UNION ALL
						SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea),
																	json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb),
										   							json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec),
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, ITEM.item_status
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(icust_name) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings, PS.ps_apl_taxable,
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
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.enable_unloading, SO.delivery_status, SO.delivery_notes,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by, SO.remarks,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			(SELECT comp_name FROM public.companys WHERE comp_id = icompany_id) AS company_name
			FROM
				public.sales_orders SO
				INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
				LEFT JOIN LATERAL (
					SELECT COALESCE(SUM(other_charge), 0) AS other_charge
						FROM public.sales
						WHERE acc_year = iacc_year AND so_id = SO.so_id AND status = true
				) SAL ON true
			WHERE
				SO.acc_year = iacc_year AND SO.so_no = iso_no AND SO.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--sale order detail
	THEN
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 84);
		ienable_loading = (SELECT negstk_apl FROM public.companys WHERE comp_id = icompany_id);
	
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, IUR.cost_wot AS cost_without_tax,
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) >= STOCK.stock) THEN STOCK.stock ELSE coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) END AS order_qty,
			/*CASE WHEN SOD.supply_qty > 0 THEN SOD.supply_qty
				 WHEN (closeorder = true AND (SOD.item_qty - SOD.item_del_qty) >= STOCK.stock) THEN STOCK.stock
				 ELSE (SOD.item_qty - SOD.item_del_qty) END AS order_qty,*/
			ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock,
			ITEM.item_com_code, (REORDER.min_level - STOCK.stock) AS reorder_qty
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = SOD.item_id AND unit_id = SOD.unit_id AND 
							  CASE WHEN allgdnstk = false THEN godown_id = SOD.godown_id ELSE godown_id > 0 END
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN public.item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year AND RSOD.so_id = iso_id AND RSOD.so_completed = false AND RSOD.so_canceled = false
						GROUP BY RSOD.item_id, RSOD.unit_id, RORD.min_level
				) REORDER ON REORDER.item_id = SOD.item_id AND REORDER.unit_id = SOD.unit_id
			WHERE
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false AND
				CASE WHEN closeorder = true THEN STOCK.stock > 0 ELSE SOD.status = true END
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
			
		SELECT acc_refno, -payable, voucher_date INTO iuser_refno, ibags_count, isale_date
			FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		--SELECT acc_refno, -payable INTO iuser_refno, ibags_count
			--FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_refno = ibill_refno AND cr_dr = 'Dr' LIMIT 1;			
			
		OPEN icursor FOR
		SELECT ienable_loyalty AS einvoice, ienable_promotion AS eway_bill, ienable_loading AS edit_einv, ienable_unloading AS edit_ewb,  iuser_refno AS acc_refno, ibags_count AS payable, isale_date AS voucher_date;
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
		SELECT true FROM public.sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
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
						) RCT ON RCT.origin_voucher = ACC.origin_voucher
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
			FROM public.item_qty_rates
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
					WHERE acc_year = iacc_year AND ledger_code = isale_cust_id AND status = true AND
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
			WHERE acc_year = iacc_year AND lower(bill_refno) = lower(ibill_refno);
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 53)	--select negative stock
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock
			FROM public.item_master ITEM
				 INNER JOIN public.godowns GDN ON GDN.godown_id = isale_no
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE ITEM.item_id = isale_cust_id;
		RETURN NEXT icursor;
	
	END IF;
END;
$BODY$;


DROP FUNCTION public.fsalesorder;

CREATE OR REPLACE FUNCTION public.fsalesorder(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	iso_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idelivery_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iso_no bigint DEFAULT NULL::bigint,
	iso_refno character varying DEFAULT NULL::character varying,
	iso_cust_id integer DEFAULT NULL::integer,
	icust_name text DEFAULT NULL::text,
	icust_place text DEFAULT NULL::text,
	icust_phone character varying DEFAULT NULL::character varying,
	iorder_id bigint DEFAULT NULL::bigint,
	iorder_date date DEFAULT NULL::date,
	iprice_level integer DEFAULT NULL::integer,
	isalesman_id character varying DEFAULT NULL::character varying,
	ipacked_by character varying DEFAULT NULL::character varying,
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
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ipayable_amt numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	iitemsxml character varying DEFAULT NULL::character varying,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	iprint_count integer DEFAULT NULL::integer,
	iremarks character varying DEFAULT NULL::character varying,
	itotal_weight numeric DEFAULT NULL::numeric,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iquick_del boolean DEFAULT NULL::boolean,
	imerge_voucher character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor      refcursor DEFAULT 'cursor';
DECLARE voucherslno  INTEGER;
DECLARE ixml   	     XML;
DECLARE amountlimit  NUMERIC DEFAULT 0;
DECLARE billlimit    INTEGER DEFAULT 0;
DECLARE soid         BIGINT;
DECLARE temprow      RECORD;
DECLARE source_json  JSON;

BEGIN
	IF (iflag = 1)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			CUST.cust_id, CUST.area_id, CON.contract_id, CUST.cust_type, CUST.freight_charge, CUST.cooly, CUST.unloading_charge, CUST.overdue_billing,
			CUST.allow_promotion, CUST.allow_loyalty, CUST.price_level, CUST.debit_allowed, CUST.allow_discount, concat((CURRENT_DATE - CUST.billed_date),' days : ', to_char(CUST.billed_date, 'dd/MM/yy')) AS billed_date,
			AREA.distance_km, CUST.debit_limit, MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			COUNT(RB.*) filter (WHERE RB.balance > 0) AS total_bills, COUNT(RB.*) filter (WHERE RB.balance > 0 AND RB.due_date <= current_date) AS due_bills,
			SUM(RB.balance) AS total_balance, SUM(CASE WHEN RB.due_date <= current_date THEN RB.balance ELSE 0 END) AS due_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.debit_limit > 0) THEN (CUST.debit_limit - COALESCE(SUM(RB.balance), 0)) END AS available_balance,
			CASE WHEN (CUST.debit_allowed AND CUST.bills_limit > 0) THEN (CUST.bills_limit - COALESCE(COUNT(RB.*) filter (where RB.balance > 0), 0)) END AS available_bills			
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				LEFT JOIN (
					SELECT origin_voucher, bill_date, due_date, (current_date - bill_date) AS days,
						   SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND ledger_code = iso_cust_id AND status = true AND
							  CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END
						GROUP BY origin_voucher, bill_date, due_date
				) RB ON true
				LEFT JOIN (
					SELECT contract_id FROM public.contracts WHERE customer_id = iso_cust_id AND active_status = true AND status = true LIMIT 1
				) CON ON true
			WHERE
				CUST.cust_id = iso_cust_id
			GROUP BY
				CUST.cust_tname, CUST.cust_ename, CUST.cust_tadd1, CUST.cust_tadd2, CUST.cust_tadd3,
				AREA.distance_km, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_id,
				CUST.area_id, CUST.cust_type, CON.contract_id, CUST.freight_charge, CUST.cooly, CUST.unloading_charge,
				CUST.allow_promotion, CUST.allow_loyalty, CUST.overdue_billing, CUST.price_level,
				CUST.debit_allowed, CUST.allow_discount, CUST.debit_limit, CUST.bills_limit, CUST.billed_date;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item details
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename,
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.allow_negative_so, UNIT.decimal_count,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
			COALESCE(STOCK.stock, 0) - COALESCE(PENDING.order_qty, 0) AS stock,
			(REORDER.min_level - STOCK.stock) AS reorder_qty, QWS.json_qws
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN iorder_id > 0 THEN iorder_id ELSE RATE.godown_id END)
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT SUM(item_qty-item_del_qty) AS order_qty
						FROM public.sales_order_details
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND so_completed = false AND so_canceled = false
				) PENDING ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
				) REORDER ON TRUE
				LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id
						UNION ALL
						SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea),
																	json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb),
										   							json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec),
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
			WHERE
				ITEM.item_id = iso_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE icompany_id BETWEEN from_km AND to_km ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings, PS.ps_apl_taxable,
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

	ELSIF (iflag = 6)	--promotion offers
	THEN
		OPEN icursor FOR
		SELECT OFFER.*
			FROM promotion_offers OFFER
				 INNER JOIN promotion_schemes PS ON PS.ps_id = OFFER.ps_id
			WHERE PS.ps_active = true;
		RETURN NEXT icursor;
																	   
	ELSIF (iflag = 7)	--web orders
	THEN
		OPEN icursor FOR
		SELECT
			WO.*, (SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM web_orders WO
			WHERE WO.order_id = iorder_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--web order detail
	THEN
		OPEN icursor FOR
		SELECT WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			   WOD.disc_amount, WOD.detail_id, WOD.promo_flag, WOD.order_id
			FROM public.web_order_detail WOD				
				 INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE WOD.order_id = iorder_id AND WOD.status = true
			ORDER BY ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
																					   
	ELSIF (iflag = 9)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT
				COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 12 AND status = true;
				
			SELECT 
				COALESCE(max(so_no),0)+1 INTO iso_no
				FROM public.sales_orders
				WHERE acc_year = iacc_year;
				
			iso_refno = concat('SO/', iso_no);
			
			UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(imerge_voucher,',')::integer[]);
			UPDATE public.sales_orders SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(imerge_voucher,',')::integer[]);
			
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno,
				bill_date, bill_amount, bill_refno, ledger_code, voucher_status, sms, status, user_id, counter)
				VALUES (iso_date, iacc_year, icompany_id, 12, voucherslno, iso_date, iso_refno, iso_date,
						ipayable_amt, iso_refno, iso_cust_id, true, false, true, iuser_id, icounter)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>23, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			DELETE FROM public.sales_order_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_orders WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			
			UPDATE acc_voucher_header
				SET trans_date = iso_date, voucher_date = iso_date, bill_date = iso_date,
					bill_amount = ipayable_amt, ledger_code = iso_cust_id, user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.sales_orders(
			voucher_no, acc_year, company_id, so_no, so_refno, so_date, delivery_date,
			so_cust_id, cust_name, cust_place, cust_phone, order_id, order_date, price_level,
			salesman_id, enable_loading, enable_unloading, enable_freight, enable_loyalty, enable_promotion, items_count,
			bags_count, gross_amt, item_disc_amt, sch_disc_amt, bill_sch_disc, item_tax_amt, cess_amt,
			item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge, round_off,
			payable_amt, print_count, so_completed, so_canceled, status, user_id, counter, remarks, total_weight,
			packed_by, quick_del, delivery_status)
			VALUES (ivoucher_no, iacc_year, icompany_id, iso_no, iso_refno, iso_date, idelivery_date,
					iso_cust_id, icust_name, icust_place, icust_phone, iorder_id, iorder_date, iprice_level,
					string_to_array(isalesman_id,',')::int[], ienable_loading, ienable_unloading, ienable_freight, ienable_loyalty,
					ienable_promotion, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
					ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
					icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ipayable_amt, iprint_count,
					false, false, true, iuser_id, icounter, iremarks, itotal_weight,
					string_to_array(ipacked_by,',')::int[], iquick_del, true)
					RETURNING so_id INTO soid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>23, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iso_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					
			
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitemsxml)) 
		LOOP
			INSERT INTO public.sales_order_details(
				voucher_no, acc_year, so_id, item_slno, item_id, unit_id, godown_id, item_weight, curr_stock,
				free_tag, item_qty, qty_length, item_rate, rate_btax, item_disc_perc, item_disc_qty,
				item_disc_amt, sch_disc_perc, sch_disc_qty, sch_disc_amt, bill_sch_perc, bill_sch_disc,
				cash_disc_perc, cash_disc_amt, item_gross_amt, item_tax_perc, item_tax_amt, cess_perc,
				cess_unit, cess_amt, item_total_amt, item_freight, item_freight_amt, item_cooly, item_cooly_amt,
				is_free, ps_id, ps_remarks, cost_price, max_price, min_price, selling_price, sold_price,
				status, so_canceled, so_completed, remarks, supply_qty)
				VALUES (ivoucher_no, iacc_year, soid, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,						
						((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//godown_id/text()', ixml))[1]::text)::integer, ((xpath('//item_weight/text()', ixml))[1]::text)::numeric,
						((xpath('//curr_stock/text()', ixml))[1]::text)::numeric, (xpath('//free_tag/text()', ixml))[1],
						((xpath('//item_qty/text()', ixml))[1]::text)::numeric, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
						((xpath('//item_rate/text()', ixml))[1]::text)::numeric, ((xpath('//rate_btax/text()', ixml))[1]::text)::numeric,
						((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//item_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_disc/text()', ixml))[1]::text)::numeric,
						((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cess_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//cess_unit/text()', ixml))[1]::text)::numeric, ((xpath('//cess_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//item_total_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//item_freight/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//item_cooly/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric,
						(xpath('//is_free/text()', ixml))[1], ((xpath('//ps_id/text()', ixml))[1]::text)::integer,
						(xpath('//ps_remarks/text()', ixml))[1], ((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric, ((xpath('//min_price/text()', ixml))[1]::text)::numeric,
						((xpath('//selling_price/text()', ixml))[1]::text)::numeric, ((xpath('//sold_price/text()', ixml))[1]::text)::numeric,
						true, false, false, (xpath('//remarks/text()', ixml))[1], null);
		END LOOP;
		
		UPDATE public.web_orders SET completed = true WHERE order_id = iorder_id;
		UPDATE public.web_order_detail SET completed = true WHERE order_id = iorder_id;
		
		--salesman commission
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 40 AND conf_value = 'Yes')
		THEN
			PERFORM public.fsalesman_commision(1, iacc_year, 'SO', ivoucher_no);
		END IF;
				
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iso_no AS order_no, iorder_id AS order_id, CASE WHEN (active_status AND auto_sms) THEN true ELSE false END AS auto_sms FROM sms_settings WHERE sms_id = 1;
		RETURN NEXT icursor;
																				 
	ELSIF (iflag = 10)	--select so
	THEN
		OPEN icursor FOR
		SELECT
			SO.*, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, USR.user_name,
			(SELECT CASE WHEN SO.salesman_id IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN SO.packed_by IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name
			FROM public.sales_orders SO
				 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
				 INNER JOIN public.users_list USR ON USR.user_id = SO.user_id
			WHERE SO.acc_year = iacc_year AND SO.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 11)	--so detail
	THEN
		OPEN icursor FOR
		SELECT SOD.*, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			   ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name
			FROM public.sales_order_details SOD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				 INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
			WHERE SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no
			ORDER BY SOD.so_det_id;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 12)	--cancel so
	THEN
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user, deleted_counter)
			(SELECT acc_year, voucher_no, 12, so_date, so_refno, payable_amt, so_cust_id, current_date, iremarks, user_id, iuser_id, icounter
				FROM public.sales_orders
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);	
				
		UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales_orders SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING so_refno INTO iso_refno;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>23, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iso_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 13)	--cancel so item
	THEN
		UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND so_det_id = ivoucher_no RETURNING so_id INTO iorder_id;
		UPDATE public.sales_orders
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = SOD.items_count
			FROM (
				SELECT COUNT(*) AS items_count
					FROM public.sales_order_details
					WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iorder_id
				) SOD
			WHERE sales_orders.acc_year = iacc_year AND sales_orders.so_id = iorder_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 14)	--delivery Status
	THEN
		OPEN icursor FOR
		SELECT SO.packed_by, SOD.items
			FROM sales_orders SO
				 INNER JOIN LATERAL (
			 		SELECT COUNT(*) AS items 
			 			FROM sales_order_details 
			 			WHERE acc_year = iacc_year AND voucher_no = SO.voucher_no AND item_del_qty > 0) SOD ON TRUE
			WHERE SO.acc_year = iacc_year AND SO.voucher_no = ivoucher_no;
		--SELECT COUNT(*) AS items FROM sales_order_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND item_del_qty > 0;
		RETURN NEXT icursor;

	ELSIF (iflag = 15)	--print styles
	THEN
		OPEN icursor FOR
		SELECT voucher_id, voucher_desc FROM acc_voucher_types WHERE voucher_id IN (2004, 12) AND print_flag = 'Y' ORDER BY voucher_id ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--item vs cusomer order
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, SUM(STK.stock) AS stock
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITEM.item_id AND CASE WHEN iso_cust_id > 0 THEN RAT.unit_id = iso_cust_id ELSE RAT.unit_slno = 0 END
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RAT.unit_id
				 LEFT JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.item_id = ITEM.item_id AND STK.unit_id = RAT.unit_id --AND STK.company_id = icompany_id
			WHERE ITEM.item_id = ivoucher_no
			GROUP BY ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--so check sheet
	THEN
		SELECT so_no, delivery_status, so_completed, so_canceled INTO temprow
			FROM public.sales_orders
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		UPDATE public.sales_orders
			SET delivery_status = true
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		OPEN icursor FOR
		SELECT temprow.so_no, temprow.delivery_status, temprow.so_completed, temprow.so_canceled;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--so uncheck sheet
	THEN
		UPDATE public.sales_orders SET delivery_status = false WHERE acc_year = iacc_year;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--pick list (ODP)
	THEN
		INSERT INTO public.sales_order_picklist(
			picklist_time, loadman_id, supervisor_id, vehicle_id, driver_id, order_no, user_id, counter)
			VALUES (iso_date, string_to_array(isalesman_id,',')::int[], iorder_id, iprice_level, iitems_count,
					string_to_array(iremarks,',')::int[], iuser_id, icounter);
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--picklist detail
	THEN
		OPEN icursor FOR
		SELECT  PICK.*, VEH.vehicle_no,
				(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(PICK.loadman_id) ) AS loadman_name,
				(SELECT emp_name FROM employee_master WHERE emp_id = PICK.driver_id) AS driver_name,
				(SELECT emp_name FROM employee_master WHERE emp_id = PICK.supervisor_id) AS supervisor_name	
			FROM public.sales_order_picklist PICK
				 LEFT JOIN public.vehicle_list VEH ON VEH.vehicle_id = PICK.vehicle_id
			WHERE PICK.picklist_id = iorder_id;
			
		DELETE FROM public.sales_order_picklist WHERE picklist_id = iorder_id;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM public.contract_items WHERE contract_id = iso_cust_id ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--sales order list (tree widget)
	THEN
		OPEN icursor FOR
		SELECT
			SAL.*, MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			CONCAT(CASE WHEN (SAL.debit_limit > 0 AND (SAL.debit_limit - SUM(RB.balance) - SAL.item_value) < 0) THEN 'Credit Limit Reached ' END,
				   CASE WHEN (SAL.bills_limit > 0 AND (SAL.bills_limit - COUNT(RB.*) filter (where RB.balance > 0) - 1) < 0) THEN 'Bill Limit Reached' END) AS cust_log
			FROM (
				SELECT SO.voucher_no, SO.so_id, SO.so_date, SO.billed_date, SO.so_no, SO.so_cust_id, SO.remarks, SO.print_count, SO.quick_del,
					   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.debit_limit, CUST.bills_limit,			   		  				
					   SOD.items_count, SOD.item_weight, SOD.item_value, SOD.rate_count,
					   CASE WHEN SOD.big_count = SOD.items_count THEN 'Packed' WHEN SO.packed_by != null THEN 'Packed' ELSE 'Pending' END AS packing,
					   CASE WHEN SO.billed_date IS NULL THEN 'Fresh' ELSE 'Pending' END AS order_status			   		
					FROM public.sales_orders SO
		 		 		 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
						 INNER JOIN LATERAL (
						 	SELECT SOD.voucher_no, COUNT(SOD.*) AS items_count, SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * UNIT.unit_weight)::decimal(15,2) AS item_weight,
							       SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * SOD.item_rate)::decimal(15,2) AS item_value,
								   COUNT(SOD.*) filter (where IUR.big_unit = true) AS big_count,
							 	   COUNT(SOD.*) filter (where SOD.item_rate != SOD.selling_price) AS rate_count
								FROM public.sales_order_details SOD
									 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
								 	 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
								 WHERE SOD.acc_year = iacc_year AND SOD.so_completed = false AND
							 		   CASE WHEN iso_no > 0 THEN SOD.item_id = iso_no ELSE SOD.status = true END
								 GROUP BY SOD.voucher_no
							 ) SOD ON SOD.voucher_no = SO.voucher_no
					WHERE SO.acc_year = iacc_year AND SO.status = true AND SO.so_completed = false AND SO.so_canceled = false AND
				  		  CASE WHEN iso_cust_id > 0 THEN SO.so_cust_id = iso_cust_id ELSE SO.status = true END AND
				  		  CASE WHEN ienable_freight = true THEN SO.quick_del = true ELSE SO.status = true END AND				  
				  		  CASE WHEN iso_refno = 'Pending' THEN SO.billed_date IS NOT NULL ELSE SO.status = true END AND
				  		  CASE WHEN icust_name != '' THEN CUST.area_id = ANY(string_to_array(icust_name,',')::integer[]) ELSE SO.status = true END
					ORDER BY SO.so_date DESC) SAL
			LEFT JOIN LATERAL (
				SELECT origin_voucher, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = SAL.so_cust_id
					GROUP BY origin_voucher, bill_date
			) RB ON true
			GROUP BY SAL.voucher_no, SAL.so_id, SAL.so_date, SAL.billed_date, SAL.so_no, SAL.so_cust_id, SAL.quick_del,
					 SAL.cust_ename, SAL.cust_eadd2, SAL.cust_tname, SAL.cust_tadd2, SAL.cust_phone1, SAL.debit_limit, SAL.bills_limit,
			   		 SAL.order_status, SAL.items_count, SAL.item_weight, SAL.item_value, SAL.packing, SAL.remarks, SAL.print_count, SAL.rate_count
			ORDER BY SAL.billed_date DESC, SAL.so_no DESC;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 23)	--so management
	THEN
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitemsxml))
		LOOP
			UPDATE public.sales_order_details
				SET item_rate = ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					supply_qty = CASE WHEN (xpath('//supply_qty/text()', ixml))[1]::text = '' THEN null ELSE ((xpath('//supply_qty/text()', ixml))[1]::text)::numeric END
				WHERE so_det_id = ((xpath('//so_det_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--items order vs customer
	THEN
		OPEN icursor FOR
		SELECT SOD.so_det_id, CUST.cust_id, CUST.cust_tname, CUST.cust_ename, CUST.cust_tadd2, CUST.cust_eadd2, CUST.cust_phone1,
			   (SOD.item_qty-SOD.item_del_qty) AS pending, SOD.supply_qty, SOD.item_rate
			FROM public.sales_order_details SOD
		 		 inner join public.sales_orders SO ON SO.voucher_no = SOD.voucher_no
		 		 inner join public.customers CUST ON CUST.cust_id = SO.so_cust_id
			WHERE SOD.acc_year = iacc_year AND SO.acc_year = iacc_year AND SO.voucher_no = ANY(string_to_array(iso_refno,',')::bigint[]) AND
				  SOD.so_completed = false  AND SOD.item_id = iso_no AND SOD.unit_id = iso_cust_id
			ORDER BY CUST.area_id, CUST.sort_order;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--order items for modification
	THEN
		OPEN icursor FOR
		SELECT SOD.item_id, SOD.unit_id, SOD.so_det_id, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, UNIT.unit_weight,
			   SOD.item_qty AS order_qty, (SOD.item_qty - SOD.item_del_qty) AS item_qty, SOD.supply_qty, SOD.item_rate, SOD.max_price,
			   SUM(STK.stock) AS stock, (SOD.item_rate - SOD.selling_price) AS diff
			FROM public.sales_order_details SOD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SOD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				 LEFT JOIN public.stocks STK ON STK.item_id = SOD.item_id AND STK.unit_id = SOD.unit_id AND STK.acc_year = iacc_year
			WHERE SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no AND SOD.so_completed = false
			GROUP BY SOD.item_id, SOD.unit_id, SOD.so_det_id, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, UNIT.unit_weight,
			   		 SOD.item_qty, SOD.item_del_qty, SOD.supply_qty, SOD.item_rate, SOD.max_price, SOD.item_slno, SOD.selling_price			
			ORDER BY SOD.item_slno;
			
	ELSIF (iflag = 26)	--area tree
	THEN
		OPEN icursor FOR
		SELECT CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name, COUNT(SO.*) AS so_count,
			   --(SUM(SOD.item_weight)/25)::DECIMAL(15,2) AS so_count,
			   (SUM(SOD.item_weight)/1000)::DECIMAL(15,2) AS so_weight
		FROM public.sales_orders SO	
			 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
			 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			 INNER JOIN public.city_master CITY ON CITY.city_id = AREA.city_id
			 INNER JOIN LATERAL (
				SELECT SOD.voucher_no, SUM((SOD.item_qty - SOD.item_del_qty) * UNIT.unit_weight) AS item_weight
					FROM public.sales_order_details SOD
				 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
					WHERE SOD.acc_year = iacc_year AND SOD.status = true AND SOD.so_completed = false AND
				 		  CASE WHEN iso_no > 0 THEN SOD.item_id = iso_no ELSE SOD.status = true END
					GROUP BY SOD.voucher_no
			) SOD ON SOD.voucher_no = SO.voucher_no
		WHERE SO.acc_year = iacc_year AND SO.status = true AND SO.so_completed = false AND SO.so_canceled = false
		GROUP BY CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name
		ORDER BY CITY.city_order, AREA.area_sort;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)		--merge orders
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, SUM(item_qty - item_del_qty) AS item_qty, item_rate, item_disc_perc, item_disc_qty
			FROM public.sales_order_details
			WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iso_refno,',')::integer[]) AND so_completed = false AND status = true
			GROUP BY item_id, unit_id, item_rate, item_disc_perc, item_disc_qty
			ORDER BY item_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)		--delivery status
	THEN
		IF (ienable_loading = true)
		THEN
			OPEN icursor FOR
			SELECT delivery_status, delivery_notes FROM public.sales_orders WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			RETURN NEXT icursor;
		ELSE
			UPDATE public.sales_orders
				SET delivery_status = (CASE WHEN delivery_status = true THEN false ELSE true END), delivery_notes = iremarks
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		END IF;
	
		
	ELSIF (iflag = 29)	--get actual weight
	THEN
		OPEN icursor FOR
		SELECT SUM(order_weight)::decimal(15,0) AS actual_weight FROM (
			SELECT SOD.item_id, SOD.unit_id,
	   			CASE WHEN coalesce(STK.stock,0) <= SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)))
	   	 			 THEN STK.stock * UNIT.unit_weight
					 ELSE SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * UNIT.unit_weight)::decimal(15,2) END AS order_weight
				FROM public.sales_order_details SOD
		 			 inner join public.units UNIT ON UNIT.unit_id = SOD.unit_id
		 			 left join lateral (
			 			select sum(stock) as stock from public.stocks where acc_year = iacc_year AND item_id = SOD.item_id AND unit_id = SOD.unit_id
		 			 ) STK on true
			WHERE SOD.acc_year = iacc_year AND SOD.so_completed = false AND SOD.status = true AND
		  		  SOD.voucher_no = ANY(string_to_array(icust_name,',')::bigint[])
			GROUP BY SOD.item_id, SOD.unit_id, STK.stock, UNIT.unit_weight
			HAVING STK.stock > 0
		) ORD;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 30)		--quick delivery status
	THEN
		UPDATE public.sales_orders
			SET quick_del = (CASE WHEN quick_del = true THEN false ELSE true END)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

DROP FUNCTION public.fcustomer;

CREATE OR REPLACE FUNCTION public.fcustomer(
	iflag integer DEFAULT NULL::integer,
	iledgercode integer DEFAULT NULL::integer,
	icompany integer DEFAULT NULL::integer,
	iareaid integer DEFAULT NULL::integer,
	icusttype integer DEFAULT NULL::integer,
	ienglishname character varying DEFAULT NULL::character varying,
	ishortcode character varying DEFAULT NULL::character varying,
	ienglishadd1 character varying DEFAULT NULL::character varying,
	ienglishadd2 character varying DEFAULT NULL::character varying,
	ienglishadd3 character varying DEFAULT NULL::character varying,
	ipincode character varying DEFAULT NULL::character varying,
	ilandmark character varying DEFAULT NULL::character varying,
	istatecode character varying DEFAULT NULL::character varying,
	igsttype character varying DEFAULT NULL::character varying,
	igstinno character varying DEFAULT NULL::character varying,
	imobileno1 character varying DEFAULT NULL::character varying,
	imobileno2 character varying DEFAULT NULL::character varying,
	itelephoneno character varying DEFAULT NULL::character varying,
	iemailid character varying DEFAULT NULL::character varying,
	iregionalname character varying DEFAULT NULL::character varying,
	iregionaladd1 character varying DEFAULT NULL::character varying,
	iregionaladd2 character varying DEFAULT NULL::character varying,
	iregionaladd3 character varying DEFAULT NULL::character varying,
	icreditallowed boolean DEFAULT NULL::boolean,
	icreditdays integer DEFAULT NULL::integer,
	icreditlimit numeric DEFAULT NULL::numeric,
	ibillslimit integer DEFAULT NULL::integer,
	isortorder integer DEFAULT NULL::integer,
	isms boolean DEFAULT NULL::boolean,
	ioverduebilling boolean DEFAULT NULL::boolean,
	ifreight boolean DEFAULT NULL::boolean,
	iloading boolean DEFAULT NULL::boolean,
	iunloading boolean DEFAULT NULL::boolean,
	idiscount boolean DEFAULT NULL::boolean,
	ipromotion boolean DEFAULT NULL::boolean,
	iloyalty boolean DEFAULT NULL::boolean,
	istatus boolean DEFAULT NULL::boolean,
	iloyaltycardno character varying DEFAULT NULL::character varying,
	isalesman character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	iaadhar_no character varying DEFAULT NULL::character varying,
	icust_disc_perc numeric DEFAULT NULL::numeric,
	iprice_level integer DEFAULT NULL::integer,
	itcs_applicable boolean DEFAULT NULL::boolean,
	iuserid integer DEFAULT NULL::integer,
	idistance_km integer DEFAULT NULL::integer,
	ibirth_date date DEFAULT NULL::date,
	istate_name character varying DEFAULT NULL::character varying,
	iitcoll_exempted boolean DEFAULT NULL::boolean,
	iitcoll_type character varying DEFAULT NULL::character varying,
	iwhatsapp_no character varying DEFAULT NULL::character varying,
	icust_notes character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

--Customer Master *** Customer QuickView

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code=iledgercode)
		THEN			
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email, ledger_tel,
				ledger_phone, ledger_phone1, bill_balance, gst_no, gst_type, state_code, active_status, status,
				ledger_entry, state_name, itcoll_exempted, itcoll_type, whatsapp_no)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name, iitcoll_exempted, iitcoll_type, iwhatsapp_no) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name, itcoll_type, itcoll_exempted, whatsapp_no, cust_notes, unloading_charge)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name, iitcoll_type, iitcoll_exempted, iwhatsapp_no, icust_notes, iunloading);
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		
			UPDATE public.acc_ledgers
				SET company_id = icompany, acc_group = iareaid, ledger_ename = ienglishname,
					ledger_short = ishortcode, ledger_eadd1 = ienglishadd1, ledger_eadd2 = ienglishadd2,
					ledger_eadd3 = ienglishadd3, ledger_pincode = ipincode, ledger_tname = iregionalname,
					ledger_tadd1 = iregionaladd1, ledger_tadd2 = iregionaladd2, ledger_tadd3 = iregionaladd3,
					ledger_email = iemailid, ledger_tel = itelephoneno, ledger_phone = imobileno1,
					ledger_phone1 = imobileno2, gst_no = igstinno, gst_type = igsttype,
					active_status = istatus, state_code = istatecode, status = true,
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no
				WHERE ledger_code = iledgercode;

			UPDATE public.customers
				SET cust_company = icompany, area_id = iareaid, cust_type = icusttype, cust_ename = ienglishname,
					cust_short = ishortcode, cust_eadd1 = ienglishadd1, cust_eadd2 = ienglishadd2,
					cust_eadd3 = ienglishadd3, cust_pin = ipincode, cust_landmark = ilandmark,
					state_code = istatecode, gst_type = igsttype, gst_no = igstinno, cust_tel = itelephoneno,
					cust_phone1 = imobileno1, cust_phone2 = imobileno2, cust_email = iemailid,
					cust_tname = iregionalname, cust_tadd1 = iregionaladd1, cust_tadd2 = iregionaladd2,
					cust_tadd3 = iregionaladd3, debit_allowed = icreditallowed, debit_limit = icreditlimit,
					debit_days = icreditdays, overdue_billing = ioverduebilling, overdue_sms = isms,
					bills_limit = ibillslimit, freight_charge = ifreight, cooly = iloading, unloading_charge = iunloading,
					sort_order = isortorder, allow_promotion = ipromotion, allow_loyalty = iloyalty,
					cust_code = iloyaltycardno, allow_discount = idiscount, active_status = istatus,
					default_salesman = string_to_array(isalesman, ',')::int[], distance_km = idistance_km,
					pan_no = ipan_no, aadhar_no = iaadhar_no, price_level = iprice_level, status = true,
					cust_disc_perc = icust_disc_perc, tcs_applicable = itcs_applicable, modified_on = NOW(),
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no, cust_notes = icust_notes
				WHERE cust_id = iledgercode;
				
			UPDATE public.sales_tranlog
				SET cust_name = ienglishname, cust_addr1 = ienglishadd1, cust_addr2 = ienglishadd2, cust_loc = ienglishadd3, cust_pin = NULLIF(ipincode, '')::integer
				WHERE cust_id = iledgercode;
				
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledgercode;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT
			CUST.*, AREA.area_name, CTYPE.type_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = CUST.default_salesman[1]) AS salesman_name
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			WHERE
				CUST.cust_id = iledgercode;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.customers SET active_status = false WHERE cust_id = iledgercode;
		UPDATE public.acc_ledgers SET active_status = false WHERE ledger_code = iledgercode;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 4)	--duplicate Mobile No
	THEN		
		OPEN icursor FOR
		SELECT 1 FROM customers WHERE cust_phone1 = imobileno1 AND cust_id != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 6)	--duplicate Customer Name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(ienglishname) AND ledger_code != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 7)	--customer bulk upload
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.area_master WHERE area_name = ilandmark)
		THEN
			SELECT city_id INTO isortorder FROM public.city_master LIMIT 1;
			PERFORM public.farea_master(iflag:=1, iarea_name:=ilandmark, icity_id:=isortorder, iuser_id:=iuserid);
			CLOSE icursor;
		END IF;
		SELECT area_id INTO iareaid FROM public.area_master WHERE area_name = ilandmark;
		SELECT type_id INTO icusttype FROM public.cust_types LIMIT 1;
		SELECT state_name INTO istate_name FROM public.state_codes WHERE state_code = istatecode LIMIT 1;

		PERFORM public.fcustomer(iflag:=1, iledgercode:=iledgercode, icompany:=icompany, iareaid:=iareaid,
								 icusttype:=icusttype, ienglishname:=ienglishname, ishortcode:=ishortcode,
								 ienglishadd1:=ienglishadd1, ienglishadd2:=ienglishadd2, ienglishadd3:=ienglishadd3,
								 ipincode:=ipincode, istatecode:=istatecode, igsttype:=igsttype, igstinno:=igstinno,
								 imobileno1:=imobileno1, imobileno2:=imobileno2, itelephoneno:=itelephoneno,
								 iregionalname:=iregionalname, iregionaladd1:=iregionaladd1, iregionaladd2:=iregionaladd2,
								 iregionaladd3:=iregionaladd3, icreditallowed:=icreditallowed,
						  		 icreditdays:=icreditdays, icreditlimit:=icreditlimit, ibillslimit:=ibillslimit,
						  		 isms:=isms, ioverduebilling:=ioverduebilling, ifreight:=ifreight, iloading:=iloading,
						  		 iunloading:=iunloading, idiscount:=idiscount, ipromotion:=ipromotion, iloyalty:=iloyalty,
								 istatus:=istatus,  iprice_level:=iprice_level, iuserid:=iuserid, 
						  		 istate_name:=istate_name, iitcoll_exempted:=iitcoll_exempted, iitcoll_type:=iitcoll_type);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--cash discount entry
	THEN
		UPDATE customers SET allow_discount = (CASE WHEN allow_discount = true THEN false ELSE true END) WHERE cust_id = iledgercode;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--update customer detail from cell phone
	THEN
		SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		UPDATE customers
			SET cust_phone1 = imobileno1, cust_phone2 = imobileno2, pan_no = ipan_no, aadhar_no = iaadhar_no
			WHERE cust_id = iledgercode RETURNING cust_ename INTO ienglishname;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 10)	--save template
	THEN
		UPDATE public.configs SET conf_value = ienglishname WHERE conf_id = 77;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)	--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 77;
		RETURN icursor;			
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fsales_return;

CREATE OR REPLACE FUNCTION public.fsales_return(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	isr_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	isr_cust_id integer DEFAULT NULL::integer,
	ireturn_refno character varying DEFAULT NULL::character varying,
	iprice_level integer DEFAULT NULL::integer,
	iadjustment_type character varying DEFAULT NULL::character varying,
	isalesman_id character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	idriver_id integer DEFAULT NULL::integer,
	isupervisor_id integer DEFAULT NULL::integer,
	ivehicle_id integer DEFAULT NULL::integer,
	ienable_loading boolean DEFAULT NULL::boolean,
	ienable_unloading boolean DEFAULT NULL::boolean,
	ienable_freight boolean DEFAULT NULL::boolean,
	isales_voucherno bigint DEFAULT NULL::bigint,
	isale_date date DEFAULT NULL::date,
	isale_refno character varying DEFAULT NULL::character varying,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	iitem_sch_disc numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_cooly numeric DEFAULT NULL::numeric,
	iitem_freight numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	isr_amount numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iprint_count integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	iitem_xml character varying DEFAULT NULL::character varying,
	isession_id bigint DEFAULT NULL::bigint,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iagent_id bigint DEFAULT NULL::bigint,
	ireturn_type character varying DEFAULT NULL::character varying,
	iewb_detail character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor          REFCURSOR DEFAULT 'cursor';
DECLARE source_json      JSON;
DECLARE var_xml          XML;
DECLARE var_serialno     BIGINT;
DECLARE var_cgst         BOOLEAN;
DECLARE var_prints       INTEGER;
DECLARE var_returnid     BIGINT;
DECLARE iewbxml          XML;

DECLARE var_temprow      RECORD;
DECLARE var_amount       NUMERIC DEFAULT 0;
DECLARE var_adjamount    NUMERIC DEFAULT 0;

DECLARE var_salesarray   BIGINT[];
DECLARE var_saledetid    BIGINT;
DECLARE var_stockid      BIGINT;
DECLARE var_returnqty    NUMERIC DEFAULT NULL;
DECLARE var_adjustqty    NUMERIC DEFAULT NULL;

DECLARE var_itemrow      RECORD;
DECLARE var_loyalty      BOOLEAN DEFAULT NULL;
DECLARE loyaltypv        NUMERIC DEFAULT 0;
DECLARE loyaltyamt       NUMERIC DEFAULT 0;
DECLARE loyarray         NUMERIC[];
DECLARE tmparray         NUMERIC[];

BEGIN
	IF (iflag = 1)	-- insert (OR) update
	THEN
		var_cgst = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT coalesce(max(voucher_slno), 0)+1 INTO var_serialno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 6;
				
			SELECT CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''), 
						  voucher_short, '/', var_serialno) INTO ireturn_refno
				FROM public.acc_voucher_types
				WHERE voucher_id = 6;
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, 6, ivoucher_no, var_serialno, isr_date::date,						
						ireturn_refno, isr_date, ireturn_refno, isr_amount, isr_cust_id, true, true, iuser_id,
						icounter, isession_id) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.sale_details
				SET return_qty = (return_qty - SRD.item_qty)
				FROM public.sale_return_details SRD
				WHERE sale_details.sale_det_id = SRD.sale_det_id AND
					  SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND SRD.status = true;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sale_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			
			UPDATE public.loyaltysch_tran_hdr
				SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
					ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = isr_date, bill_date = isr_date, bill_amount = isr_amount,
					ledger_code = isr_cust_id, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH var_xml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucher_xml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 6, isr_date, ireturn_refno, isr_date,
					   ireturn_refno, null, (xpath('//voucher_crdr/text()', var_xml))[1],
					   ((xpath('//ledger_code/text()', var_xml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', var_xml))[1]::text)::integer,
					   ((xpath('//amount/text()', var_xml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', var_xml))[1], true, isession_id);
		END LOOP;
		
		INSERT INTO public.sales_return(
			voucher_no, acc_year, company_id, sr_date, sr_cust_id, return_refno, price_level,
			adjustment_type, salesman_id, loadman_id, driver_id, vehicle_id, supervisor_id, enable_freight,
			enable_loading, sales_voucherno, sale_date, sale_refno, items_count, bags_count, gross_amt,
			item_disc_amt, item_tax_amt, cess_amt, item_cooly, item_freight, other_charge, round_off,
			sr_amount, print_count, status, user_id, counter, remarks, session_id, gst_type, state_code,
			agent_id, cgst_val, sgst_val, igst_val, return_type, enable_unloading)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END,
				    ireturn_type, ienable_unloading) RETURNING sr_id INTO var_returnid;
					
		iewbxml = XMLPARSE(CONTENT iewb_detail);
		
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
			VALUES (ivoucher_no, iacc_year, icompany_id, var_returnid, isr_date, ireturn_refno, igross_amt,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END, icess_amt, 0,
					(iother_charge+iitem_cooly+iitem_freight), 0, iround_off, isr_amount,
					iremarks, isr_cust_id, (xpath('//cust_name/text()', iewbxml))[1]::text,
					(xpath('//cust_addr1/text()', iewbxml))[1]::text, (xpath('//cust_addr2/text()', iewbxml))[1]::text,
					(xpath('//cust_addr3/text()', iewbxml))[1]::text, (xpath('//cust_loc/text()', iewbxml))[1]::text,
					((xpath('//cust_pin/text()', iewbxml))[1]::text)::integer, (xpath('//cust_stdcd/text()', iewbxml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', iewbxml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', iewbxml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', iewbxml))[1]::text, ((xpath('//subsupply_type/text()', iewbxml))[1]::text)::integer,
					'CHL', (xpath('//ewb_vehno/text()', iewbxml))[1]::text,
					((xpath('//ewb_transmode/text()', iewbxml))[1]::text)::integer, (xpath('//ewb_transid/text()', iewbxml))[1]::text,
					(xpath('//ewb_transnam/text()', iewbxml))[1]::text, ((xpath('//ewb_distance/text()', iewbxml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', iewbxml))[1]::text, ((xpath('//ewb_docdate/text()', iewbxml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', iewbxml))[1]::text, ((xpath('//ewb_tratype/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', iewbxml))[1]::text, (xpath('//ship_addr1/text()', iewbxml))[1]::text,
					(xpath('//ship_addr2/text()', iewbxml))[1]::text, (xpath('//ship_addr3/text()', iewbxml))[1]::text,
					(xpath('//ship_loc/text()', iewbxml))[1]::text, ((xpath('//ship_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', iewbxml))[1]::text, (xpath('//ship_gstin/text()', iewbxml))[1]::text,
					(xpath('//dispatch_trdnm/text()', iewbxml))[1]::text, (xpath('//dispatch_addr1/text()', iewbxml))[1]::text,
					(xpath('//dispatch_addr2/text()', iewbxml))[1]::text, (xpath('//dispatch_addr3/text()', iewbxml))[1]::text,
					(xpath('//dispatch_loc/text()', iewbxml))[1]::text, ((xpath('//dispatch_pin/text()', iewbxml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', iewbxml))[1]::text, true, iuser_id, 6,
				    (xpath('//ship_stnam/text()', iewbxml))[1]::text, (xpath('//dispatch_stnam/text()', iewbxml))[1]::text,
				    (xpath('//cust_stnam/text()', iewbxml))[1]::text);					
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;
					
		IF (iadjustment_type = 'Return Cash')
		THEN
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id)
				(SELECT iacc_year, 6, icompany_id, ivoucher_no, isr_date, ireturn_refno, isr_cust_id,
					    tender_type, tender_id, tender_ledger, isr_amount, 0, 0, iuser_id, true, isession_id
					FROM tender_master
					WHERE tender_type = 1 LIMIT 1);
		ELSE
			var_amount = isr_amount;
		END IF;

		IF (iadjustment_type = 'Adjust Balance' AND var_amount > 0)
		THEN
			FOR var_temprow IN
				SELECT origin_voucher, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = isr_cust_id AND company_id = icompany_id
					GROUP BY origin_voucher, bill_date
					HAVING SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) > 0
					ORDER BY (origin_voucher = isales_voucherno) DESC, bill_date, origin_voucher
			LOOP
				IF (var_amount <= var_temprow.balance)
				THEN
					var_adjamount = var_amount;
					var_amount = 0;
				ELSE
					var_adjamount = var_temprow.balance;
					var_amount = (var_amount - var_temprow.balance);
				END IF;
				
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 6, isr_date, voucher_refno, user_refno, 'R', 0, 'P', 'Dr',
					 	'Sales Return', origin_voucher, ledger_code, 100030, bill_date, bill_refno, due_date,
					 	bill_amount, -var_adjamount, 0, true, iremarks, true, iuser_id, ireturn_refno
					 	FROM acc_pendings
					 	WHERE acc_year = iacc_year AND ledger_code = isr_cust_id AND origin_voucher = var_temprow.origin_voucher AND cr_dr = 'Cr');
				EXIT WHEN var_amount = 0;
			END LOOP;
		END IF;
		
		IF (var_amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 6, isr_date, ireturn_refno, isale_refno,
						'P', 1, 'P', 'Cr', 'Sales Return', ivoucher_no, isr_cust_id, 100030,
						isr_date, ireturn_refno, isr_date, var_amount, var_amount, 0, true,
						iremarks, true, iuser_id, ireturn_refno);
		END IF;
		
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			var_salesarray = (string_to_array((xpath('//sales_data/text()', var_xml))[1]::text, '#')::bigint[]);
			var_returnqty = ((xpath('//item_qty/text()', var_xml))[1]::text)::numeric;
			var_adjustqty = 0;
			
			IF ((xpath('//sales_data/text()', var_xml))[1] is null)
			THEN
				INSERT INTO public.stocks(
					voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code, godown_id, item_id,
					unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
					VALUES (ivoucher_no, iacc_year, isr_date, icompany_id, ireturn_refno,
							(xpath('//item_eancode/text()', var_xml))[1],
							((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', var_xml))[1]::text)::numeric,
							((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							(SELECT cost_wot FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', var_xml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', var_xml))[1]::text)::integer LIMIT 1), 0)
							RETURNING stock_id INTO var_stockid;
							
				SELECT 0 AS sale_det_id, var_stockid AS stock_id, 0 AS godown_id, 0 AS sale_qty,
					   '2000/01/01'::date AS batch_date, '' AS batch_no, '' AS serial_no,
					   '2000/01/01'::date AS expiry_date, ((xpath('//cost_price/text()', var_xml))[1]::text)::numeric AS cost_price
					   INTO var_temprow;
				var_salesarray = array_append(var_salesarray, var_stockid);
				var_adjustqty = var_returnqty;
				var_returnqty = 0;
			END IF;
			
			FOREACH var_saledetid IN ARRAY var_salesarray
			LOOP
				IF (isales_voucherno > 0)
				THEN					
					SELECT sale_det_id, godown_id, stock_id, (item_qty-return_qty) AS sale_qty,
						   batch_date, batch_no, serial_no, expiry_date, cost_price
						FROM sale_details INTO var_temprow
						WHERE sale_det_id = var_saledetid;					
						
					IF (var_returnqty >= var_temprow.sale_qty)
					THEN
						var_adjustqty = var_temprow.sale_qty;
						var_returnqty = (var_returnqty - var_temprow.sale_qty);
					ELSE
						var_adjustqty = var_returnqty;
						var_returnqty = 0;
					END IF;
					
					var_stockid = var_temprow.stock_id;
					--if sales and return is different godown
					IF (var_temprow.godown_id != ((xpath('//godown_id/text()', var_xml))[1]::text)::integer)
					THEN
						INSERT INTO public.stocks(
							voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
							godown_id, item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb,
							sales_pricec, max_price, min_price, pur_price_wot, batch_date, batch_no, serial_no,
							expiry_date, remarks, stock_recd)
							(SELECT
								ivoucher_no, iacc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
						 		((xpath('//godown_id/text()', var_xml))[1]::text)::integer, item_id, unit_id,
						 		0, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
						 		min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, 0
								FROM public.stocks
								WHERE stock_id = var_temprow.stock_id) RETURNING stock_id INTO var_stockid;
					END IF;
				ELSE
					var_salesarray = null;
				END IF;
				
				INSERT INTO public.sale_return_details(
					voucher_no, acc_year, sr_id, item_slno, stock_id, batch_date, batch_no, serial_no,
					expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, sale_qty,
					item_qty, item_rate, rate_btax, item_disc_perc, item_disc_qty, item_disc_amt, item_gross_amt,
					item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt,
					cess_perc, cess_unit, cess_amt, item_freight, item_freight_amt, item_cooly, item_cooly_amt,
					net_amount, sold_rate, return_rate, max_price, cost_price, status, remarks,
					sale_det_id, sales_data)
					VALUES (ivoucher_no, iacc_year, var_returnid, ((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
							var_stockid, var_temprow.batch_date, var_temprow.batch_no, var_temprow.serial_no, var_temprow.expiry_date,
							((xpath('//curr_stock/text()', var_xml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', var_xml))[1]::text, ((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, ((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_weight/text()', var_xml))[1]::text)::numeric, ((xpath('//sale_qty/text()', var_xml))[1]::text)::numeric,				
							var_adjustqty, ((xpath('//item_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_disc_qty/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric, 
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
							((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric, ((xpath('//cess_unit/text()', var_xml))[1]::text)::numeric,
							((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_freight/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_freight_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_cooly/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_cooly_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
							((xpath('//sold_rate/text()', var_xml))[1]::text)::numeric, ((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							var_temprow.cost_price, true, (xpath('//remarks/text()', var_xml))[1]::text, 
							var_temprow.sale_det_id, var_salesarray);
					EXIT WHEN var_returnqty = 0;
			END LOOP;
			
			--insert tax log
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, tax_note_date, tax_note_reason, tax_rev_chrg,
				tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val,
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status,
				tax_cgst_rate, tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 6, ivoucher_no, icompany_id, isr_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						isale_refno, isale_date, isr_date, ireturn_refno, ireturn_refno, isr_date, null, 'N',
						((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric,
						((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, isr_amount,
						((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
						((xpath('//item_id/text()', var_xml))[1]::text)::integer,
						((xpath('//unit_id/text()', var_xml))[1]::text)::integer,
						((xpath('//item_qty/text()', var_xml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', var_xml))[1]::text,
						(xpath('//service_item/text()', var_xml))[1]::text, true,
					   	CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
					    CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
						((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric,
						((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric);
		END LOOP;
		
		UPDATE public.sale_details
			SET return_qty = (return_qty + SRD.item_qty)
			FROM public.sale_return_details SRD
			WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND sale_details.sale_det_id = SRD.sale_det_id;
		
		IF (ireturn_type != 'Claim')
		THEN
			UPDATE public.stocks
				SET stock = (stock + SRD.item_qty)
				FROM (SELECT SD.stock_id, sum(SD.item_qty) AS item_qty 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;				
			
			--sinivasan maligai
			/*UPDATE public.stocks
				SET stock = (stock + SRD.item_qty), unit_id = SRD.split_unit_id
				FROM (SELECT SD.stock_id, sum(SD.item_qty*IUR.child_conversion) AS item_qty, IUR.split_unit_id 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
					  		 INNER JOIN LATERAL (
							 	SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion,
								 	   CASE WHEN GDN.split_stock = true THEN IUR.unit_id ELSE SD.unit_id END AS split_unit_id
									FROM public.item_unit_rates IUR
							     		 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
								WHERE item_id = SD.item_id
								ORDER BY IUR.unit_slno DESC LIMIT 1
							 ) IUR ON TRUE
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id, IUR.split_unit_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;*/			
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
					ivoucher_no, iacc_year, isr_date, isr_date, icompany_id, 6, ireturn_refno, isale_refno, STK.stock_id,
			 		SRD.godown_id, STK.item_id, STK.unit_id, SRD.item_qty, STK.cost_price, STK.sales_pricea,
			 		STK.pur_price_wot, STK.batch_no
			 		FROM public.sale_return_details SRD
			 			 INNER JOIN public.item_master ITM ON ITM.item_id = SRD.item_id
			 		 	 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SRD.stock_id
			 		WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITM.service_item = false);					
		END IF;

		--loyalty
		var_loyalty = (SELECT enable_loyalty FROM public.sales WHERE voucher_no = isales_voucherno);
		IF (var_loyalty = true OR var_loyalty is null)
		THEN
			FOR var_temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM public.loyaltysch_list SCHEME
						 INNER JOIN customers CUST ON CUST.cust_id = isr_cust_id
					WHERE
						((CASE WHEN SCHEME.ls_cust_type = 'Selected Areas' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.area_id] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Types' THEN SCHEME.ls_cust_codes @> ARRAY[CUST.cust_type] END)
						 OR (CASE WHEN SCHEME.ls_cust_type = 'Selected Customers' THEN SCHEME.ls_cust_codes @> ARRAY[isr_cust_id] END)
						 OR (SCHEME.ls_cust_type = 'All Customers'))
						 AND isr_date::date BETWEEN SCHEME.ls_start_date AND SCHEME.ls_end_date
						 AND SCHEME.ls_comp_id IN (0, icompany_id) AND SCHEME.ls_active = true
						 AND SCHEME.status = true
    		LOOP
				loyaltypv = 0;
				loyaltyamt = 0;
				loyarray = array[array[0,0,0,0], array[0,0,0,0]];
				
				IF (var_temprow.ls_type = 'Item Master PV')
				THEN
					SELECT SUM(ITEM.loyalty_pv * SRD.item_qty), SUM(SRD.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
						FROM public.sale_return_details SRD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
						WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
						
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (var_temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(SRD.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM public.sale_return_details SRD
							 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
						WHERE SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
						
					SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
						FROM public.loyaltysch_points
						WHERE lspt_ls_id = var_temprow.ls_id
						ORDER BY lspt_slno LIMIT 1;
						
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
						
				ELSIF (var_temprow.ls_type = 'Invoice Item Amount')
				THEN
					FOR var_itemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = var_temprow.ls_id
					LOOP
						SELECT SUM(SRD.net_amount)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_return_details SRD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
							WHERE
								SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								CASE
									WHEN (var_temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = var_itemrow.lspt_item_id
									WHEN (var_temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = var_itemrow.lspt_item_id
									WHEN (var_temprow.ls_item_type = 'Selected Items') THEN SRD.item_id = var_itemrow.lspt_item_id AND SRD.unit_id = var_itemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = var_temprow.ls_id AND lspt_item_id = var_itemrow.lspt_item_id AND
								  lspt_unit_id = var_itemrow.lspt_unit_id
							ORDER BY lspt_slno LIMIT 1;
									
						loyarray := loyarray || array[var_itemrow.lspt_item_id, var_itemrow.lspt_unit_id, loyaltyamt, loyaltypv];
					END LOOP;						
					
				ELSIF (var_temprow.ls_type = 'Invoice Item Qty')
				THEN
					FOR var_itemrow IN
						SELECT lspt_item_id, lspt_unit_id FROM public.loyaltysch_points WHERE lspt_ls_id = var_temprow.ls_id
					LOOP
						SELECT SUM(SRD.item_qty)::decimal(15,2) INTO loyaltyamt
							FROM public.sale_return_details SRD
								 INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
							WHERE
								SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								CASE
									WHEN (var_temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = var_itemrow.lspt_item_id
						    		WHEN (var_temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = var_itemrow.lspt_item_id
								 	WHEN (var_temprow.ls_item_type = 'Selected Items') THEN SRD.item_id = var_itemrow.lspt_item_id AND SRD.unit_id = var_itemrow.lspt_unit_id
								END;

						SELECT (lspt_factor * loyaltyamt)::decimal(15,2) INTO loyaltypv
							FROM public.loyaltysch_points
							WHERE lspt_ls_id = var_temprow.ls_id AND lspt_item_id = var_itemrow.lspt_item_id AND
								  lspt_unit_id = var_itemrow.lspt_unit_id
							ORDER BY lspt_slno LIMIT 1;
												
						loyarray := loyarray || array[var_itemrow.lspt_item_id, var_itemrow.lspt_unit_id, loyaltyamt, loyaltypv];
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
							VALUES (var_temprow.ls_id, isr_cust_id, 5, isr_date, ivoucher_no, ireturn_refno,
									tmparray[1], tmparray[2], -tmparray[3], -tmparray[4], 0, NOW(), true);
						loyaltyamt := loyaltyamt + tmparray[3];
						loyaltypv := loyaltypv + tmparray[4];
 					END IF;							
   				END LOOP;
			
				IF (loyaltypv > 0)
				THEN
					UPDATE public.loyaltysch_tran_hdr
						SET ls_amount = ls_amount - loyaltyamt::DECIMAL(15,2),
							ls_points = ls_points - loyaltypv::DECIMAL(15,2)
						WHERE ls_id = var_temprow.ls_id AND ls_cust_id = isr_cust_id;
				END IF;
			END LOOP;
		END IF;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.item_qty) INTO igross_amt
			FROM public.sale_return_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND status = true;
			
		SELECT SUM(DEL.item_qty) INTO iitem_disc_amt
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		--IF (tmp_purqty != tmp_stkqty OR tmp_stkqty != tmp_delqty OR tmp_purqty != tmp_delqty)
		IF (igross_amt != iitem_disc_amt)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Return: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO iremarks
				FROM (SELECT ITEM.item_ename, SUM(DTL.item_qty) AS return_qty, DEL.del_qty
						FROM public.sale_return_details DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.item_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		SELECT CASE WHEN (igst_type = 'Regular' AND iitem_tax_amt > 0 AND
						  COMP.einvoice_applicable = true AND isr_date::date >= COMP.einvoice_date AND
						  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END AS einvoice_applicable,
				
				CASE WHEN (COMP.eway_applicable = true AND isr_date::date >= COMP.eway_date AND
						   ((COMP.state_code != istate_code AND isr_amount > COMP.eway_inter_limit)
							OR (COMP.state_code = istate_code AND COMP.eway_intra_apl = true AND isr_amount > COMP.eway_intra_limit)) AND
					  		(select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END
			INTO ienable_loading, ienable_freight
		FROM public.companys COMP WHERE COMP.comp_id = icompany_id;		
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ienable_loading AS einv_apl, ienable_freight AS eway_apl;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select return
	THEN
		OPEN icursor FOR
		SELECT SR.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.loadman_id) ) AS loadman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.driver_id) AS driver_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.supervisor_id) AS supervisor_name,
			(SELECT vehicle_no FROM public.vehicle_list WHERE vehicle_id = SR.vehicle_id) AS vehicle_no,
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SR.agent_id) AS agent_name
			FROM public.sales_return SR
			WHERE SR.acc_year = iacc_year AND SR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select return detail
	THEN
		OPEN icursor FOR
		SELECT
			SRD.curr_stock, SRD.item_eancode, SRD.item_id, SRD.unit_id, SRD.godown_id, SRD.item_weight,
			SRD.sale_qty, SUM(SRD.item_qty) AS item_qty, SRD.item_rate, SRD.rate_btax, SRD.item_disc_perc,
			SRD.item_disc_qty, SRD.item_disc_amt, SRD.item_gross_amt, SRD.item_tax_perc, SRD.item_tax_amt,
			SRD.cess_perc, SRD.cess_unit, SRD.cess_amt, SRD.item_freight, SRD.item_freight_amt, SRD.item_cooly,
			SRD.item_cooly_amt, SRD.net_amount, SRD.sold_rate, SRD.return_rate, SRD.max_price,
			AVG(SRD.cost_price) AS cost_price, SRD.remarks, ARRAY_TO_STRING(SRD.sales_data, '#') AS sales_data,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ITEM.add_freight, UNIT.unit_desc, UNIT.decimal_count, ITEM.batch_config, GDN.godown_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
			FROM
				public.sale_return_details SRD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SRD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SRD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SRD.godown_id
			WHERE
				SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no
			GROUP BY
				SRD.curr_stock, SRD.item_eancode, SRD.item_id, SRD.unit_id, SRD.godown_id, SRD.item_weight,
				SRD.sale_qty, SRD.item_rate, SRD.rate_btax, SRD.item_disc_perc, SRD.item_disc_qty,
				SRD.item_slno, SRD.sales_data, SRD.item_disc_amt, SRD.item_gross_amt, SRD.item_tax_perc,
				SRD.item_tax_amt, SRD.cess_perc, SRD.cess_unit, SRD.cess_amt, SRD.item_freight,
				SRD.item_freight_amt, SRD.item_cooly, SRD.item_cooly_amt, SRD.net_amount, SRD.sold_rate,
				SRD.return_rate, SRD.max_price, SRD.remarks, ITEM.item_tname, ITEM.item_ename,
				ITEM.add_freight, UNIT.unit_desc, UNIT.decimal_count, ITEM.batch_config, GDN.godown_name,
				ITEM.service_item, ITEM.item_com_code
			ORDER BY
				SRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select batch detail
	THEN
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN			
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
		UPDATE public.sale_details
			SET return_qty = (return_qty - SRD.item_qty)
			FROM sale_return_details SRD
			WHERE sale_details.sale_det_id = SRD.sale_det_id AND
				SRD.acc_year = iacc_year AND SRD.voucher_no = ivoucher_no AND SRD.status = true;
				
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;				
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;	
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM sale_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM sales_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 6, sr_date, return_refno, sr_amount, sr_cust_id, current_date, iremarks, user_id, iuser_id
				FROM sales_return
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);			
		
		UPDATE public.sale_return_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales_return SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING return_refno INTO ireturn_refno;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;		
		
		--data log history
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 6)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CUST.cust_id, CUST.area_id, CUST.freight_charge, CUST.cooly, CUST.unloading_charge, CUST.price_level, CUST.default_salesman,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			RB.balance AS current_balance, AREA.distance_km, CUST.gst_type, CUST.gst_no, CUST.state_code, CUST.state_name,
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin
		FROM
			public.customers CUST
			INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			LEFT JOIN LATERAL (
				SELECT
					SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND company_id = icompany_id AND ledger_code = isr_cust_id
			) RB ON true
		WHERE
			CUST.cust_id = isr_cust_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE icompany_id BETWEEN from_km AND to_km ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--item detail
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sale_details WHERE voucher_no = isales_voucherno AND item_slno = isr_cust_id)
		THEN
			OPEN icursor FOR
			SELECT
				ITEM.item_id, ITEM.add_freight, RATE.max_price, RATE.unit_id, RATE.godown_id, GDN.godown_name,
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight, TAX.cess_perc, TAX.cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb WHEN iprice_level = 3 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
				CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount WHEN iprice_level = 2 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
				STOCK.stock, EAN.ean_code, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ITEM.item_id AND unit_id = RATE.unit_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
				) EAN ON true
			WHERE
				ITEM.item_id = isr_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);			
		ELSE
			OPEN icursor FOR
			SELECT
				SD.item_eancode AS ean_code, SD.item_id, ITEM.add_freight, SD.max_price, SD.unit_id,
				SD.ps_remarks, RATE.godown_id, GDN.godown_name, UNIT.unit_desc, UNIT.unit_weight,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
				TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SUM(SD.item_qty-SD.return_qty) AS sale_qty,
				SD.sold_price AS sales_price, AVG(SD.cost_price) AS cost_price,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				array_to_string(ARRAY_AGG(sale_det_id ORDER BY sale_det_id), '#') AS sales_data,
				STOCK.stock, 0 AS sch_discount, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item
				FROM
					public.sale_details SD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
					INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_id = SD.unit_id
					INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
					INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
					INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
					INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  item_id = ITEM.item_id AND unit_id = RATE.unit_id
				) STOCK ON true
				WHERE
					SD.voucher_no = isales_voucherno AND SD.item_slno = isr_cust_id
				GROUP BY
					SD.item_id, ITEM.add_freight, SD.max_price, SD.unit_id, SD.ps_remarks, SD.item_eancode,
					RATE.godown_id, GDN.godown_name, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
					TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SD.sold_price, ITEM.add_cooly,
					UNIT.unit_loading, ITEM.item_tname, ITEM.item_ename, STOCK.stock, COMP.gst_applicable,
					ITEM.item_com_code, ITEM.service_item;
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--barcode
	THEN		
		IF (isales_voucherno = 0)
		THEN
			OPEN icursor FOR
			SELECT EAN.item_id, EAN.item_unit, ITEM.allow_sales_return, ITEM.item_ename, ITEM.item_status
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id			
				WHERE EAN.status = true AND lower(EAN.ean_code) = lower(ireturn_refno);
		ELSE
			OPEN icursor FOR
			SELECT SD.item_slno AS item_id, '' AS item_unit, ITEM.allow_sales_return, ITEM.item_ename
				FROM sale_details SD
					 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
				WHERE SD.voucher_no = isales_voucherno AND SD.status = true AND lower(SD.item_eancode) = lower(ireturn_refno);
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--sale voucherno using billno
	THEN
		OPEN icursor FOR
		SELECT voucher_no FROM sales WHERE company_id = icompany_id AND lower(bill_refno) = lower(ireturn_refno) AND status = true ORDER BY voucher_no DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--sales detail
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading, SAL.enable_unloading,
			SAL.enable_freight, SAL.bill_amt, SAL.salesman_id, SAL.supervisor_id, SAL.agent_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name,
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SAL.agent_id) AS agent_name
		FROM 
			public.sales SAL
			INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE
			SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--godown name
	THEN
		OPEN icursor FOR
		SELECT godown_name FROM godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	----Existence of Adjustment
	THEN
		SELECT CASE WHEN (einv_irn is not null and einv_canceled = 0) THEN true ELSE false END AS einvoice,
			   CASE WHEN (ewb_no is not null and ewb_canceled = 0) THEN true ELSE false END AS eway_bill,
			   CASE WHEN einv_irn is not null THEN true ELSE false END AS edit_einv,
			   CASE WHEN ewb_no is not null THEN true ELSE false END AS edit_ewb
			   INTO ienable_loading, ienable_unloading, ienable_freight, iregional
			FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
					
		SELECT acc_refno, -payable AS payable, voucher_date INTO ireturn_refno, ibags_count, isr_date
			FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		OPEN icursor FOR
		SELECT ienable_loading AS einvoice, ienable_unloading AS eway_bill, ienable_freight AS edit_einv, iregional AS edit_ewb,
			   ireturn_refno AS acc_refno, ibags_count AS payable, isr_date AS voucher_date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--cancel claim
	THEN
		UPDATE public.expiry_return_detail SET ret_status = 'Cancelled' WHERE ret_detid = ivoucher_no;
-- 		UPDATE public.expiry_return SET status = false WHERE expret_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--load claim
	THEN
		OPEN icursor FOR
		SELECT DET.ret_detid, DET.ret_type, DET.ret_item_id, DET.ret_unit_id, DET.ret_batch_no, DET.ret_batch_date, DET.ret_expiry_date,
			   DET.ret_qty, DET.ret_reamarks, IGROUP.item_tax_claim
			FROM public.expiry_return_detail DET
		 		 INNER JOIN public.expiry_return RET ON RET.expret_id = DET.ret_id
		 		 INNER JOIN public.item_master ITM ON ITM.item_id = DET.ret_item_id
		 		 INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITM.item_group_id
			WHERE DET.ret_status = 'Open'; --AND ITM.item_comp_id IN (0, icompany_id) AND RET.customer_id = isr_cust_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--for confirmation
	THEN
		OPEN icursor FOR
		SELECT DET.ret_detid, RET.expret_date, CUST.cust_ename, CUST.cust_eadd2, ITEM.item_ename, UNIT.unit_desc,
			   DET.ret_mrp, DET.ret_qty, DET.ret_price, DET.ret_disc_perc, DET.ret_disc_amt, DET.ret_amount,
	   		   DET.ret_batch_no, DET.ret_batch_date, DET.ret_expiry_date, DET.ret_type, DET.ret_status,
			   TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, IGROUP.item_tax_claim
			FROM public.expiry_return_detail DET
		 		 INNER JOIN public.expiry_return RET ON RET.expret_id = DET.ret_id
		 		 INNER JOIN public.item_master ITEM ON ITEM.item_id = DET.ret_item_id
				 INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				 INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id		 		 
				 INNER JOIN public.units UNIT ON UNIT.unit_id = DET.ret_unit_id
				 INNER JOIN public.customers CUST ON CUST.cust_id = RET.customer_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			WHERE RET.expret_date::date BETWEEN isale_date AND isr_date AND RET.status = true AND DET.ret_status != 'Cancelled' AND
		  		  CASE WHEN iitems_count != 0 THEN ITEM.item_group_id = iitems_count ELSE RET.status = TRUE END AND
		  		  CASE WHEN isr_cust_id != 0 THEN RET.customer_id = isr_cust_id ELSE RET.status = TRUE END AND
		  		  CASE WHEN ivehicle_id != 0 THEN CUST.area_id = ivehicle_id ELSE RET.status = TRUE END AND
		  		  CASE WHEN iprice_level != 0 THEN AREA.city_id = iprice_level ELSE RET.status = TRUE END
			ORDER BY DET.ret_detid;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 17)	--save expiry return
	THEN
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			UPDATE public.expiry_return_detail
				SET ret_qty = ((xpath('//qty/text()', var_xml))[1]::text)::numeric,
					ret_price = ((xpath('//rate/text()', var_xml))[1]::text)::numeric,
					ret_disc_perc = ((xpath('//dis_perc/text()', var_xml))[1]::text)::numeric,
					ret_disc_amt = ((xpath('//dis_amt/text()', var_xml))[1]::text)::numeric,
					ret_amount = ((xpath('//total/text()', var_xml))[1]::text)::numeric,
					ret_status = 'Confirmed'
				WHERE ret_detid = ((xpath('//claim_id/text()', var_xml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--return all items from sales entry
	THEN
		OPEN icursor FOR
		SELECT SD.item_slno, SUM(SD.item_qty - SD.return_qty) AS item_qty
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
			WHERE SD.voucher_no = ivoucher_no AND SD.status = true AND ITEM.item_status = true AND ITEM.allow_sales_return = true
			GROUP BY SD.item_slno, SD.item_id, SD.unit_id
			ORDER BY SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--fquotation
DROP FUNCTION public.fquotation;

CREATE OR REPLACE FUNCTION public.fquotation(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	iquote_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iquote_no integer DEFAULT NULL::integer,
	iquote_refno character varying DEFAULT NULL::character varying,
	iorder_type character varying DEFAULT NULL::character varying,
	iorder_id bigint DEFAULT NULL::bigint,
	iorder_no bigint DEFAULT NULL::bigint,
	iorder_date date DEFAULT NULL::date,
	iquote_cust_id integer DEFAULT NULL::integer,
	icust_area_id integer DEFAULT NULL::integer,
	icust_name text DEFAULT NULL::text,
	icust_place text DEFAULT NULL::text,
	icust_phone character varying DEFAULT NULL::character varying,
	iexpiry_date date DEFAULT NULL::date,
	ienable_freight boolean DEFAULT NULL::boolean,
	ienable_loading boolean DEFAULT NULL::boolean,
	ienable_unloading boolean DEFAULT NULL::boolean,
	ienable_promotion boolean DEFAULT NULL::boolean,
	ienable_loyalty boolean DEFAULT NULL::boolean,
	iprice_level integer DEFAULT NULL::integer,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	iitem_sch_disc numeric DEFAULT NULL::numeric,
	ibill_sch_disc numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	iitem_cess_amt numeric DEFAULT NULL::numeric,
	iitem_cooly numeric DEFAULT NULL::numeric,
	iitem_freight numeric DEFAULT NULL::numeric,
	icd_perc numeric DEFAULT NULL::numeric,
	icd_amt numeric DEFAULT NULL::numeric,
	ifree_disc_amt numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ibill_amount numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	ivoucherxml character varying DEFAULT NULL::character varying,
	isalesxml character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iprint_count integer DEFAULT NULL::integer,
	iinclusive_tax boolean DEFAULT NULL::boolean,
	isalesman_id character varying DEFAULT NULL::character varying,
	icust_gst_no character varying DEFAULT NULL::character varying,
	icust_stcd character varying DEFAULT NULL::character varying,
	icust_stnam character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor     refcursor DEFAULT 'cursor';
	voucherslno BIGINT;
	quoteid     BIGINT;
	ixml        XML;
	otherstate  BOOLEAN;

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		--closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 19);
		otherstate = (SELECT CASE WHEN icust_stcd = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT
				coalesce(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 22;
			
			SELECT
				COALESCE(max(quote_no),0)+1 INTO iquote_no
				FROM public.quotations
				WHERE acc_year = iacc_year;
				
			iquote_refno = concat('Quote/', iquote_no);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 22, voucherslno, iquote_date, iquote_refno, iquote_date,
						iquote_refno, ibill_amount, iquote_cust_id, true, true, iuser_id, icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			IF EXISTS (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND order_type = 'Sales Order')
			THEN
				UPDATE public.sales_order_details
					SET item_del_qty = (sales_order_details.item_del_qty - QDET.item_qty),
						so_completed = CASE WHEN (sales_order_details.item_del_qty - QDET.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
					FROM quote_details QDET
					WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = QDET.order_det_id AND QDET.voucher_no = ivoucher_no;
				
					UPDATE public.sales_orders
						SET billed_date  = null,
							so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
							del_items_count = SOD.items_count
						FROM
							public.quotations QUOT
							INNER JOIN LATERAL(
								SELECT COUNT(*) AS items_count
									FROM public.sales_order_details
									WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = QUOT.order_id
							) SOD ON true
						WHERE
							QUOT.acc_year = iacc_year AND QUOT.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = QUOT.order_id;
			END IF;
			
			DELETE FROM public.quote_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.quotations WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = iquote_date, bill_date = iquote_date, bill_refno = iquote_refno,
					bill_amount = ibill_amount, ledger_code = iquote_cust_id, user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.quotations(
			voucher_no, acc_year, company_id, quote_date, quote_no, quote_refno, order_type, order_id, order_no,
			order_date, quote_cust_id, cust_area_id, cust_name, cust_place, cust_phone, expiry_date,
			enable_freight, enable_loading, enable_loyalty, enable_promotion, price_level, items_count,
			bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt, item_cess_amt,
			item_cooly, item_freight, cd_perc, cd_amt, other_charge, round_off, bill_amount, status, user_id,
			counter, remarks, quote_completed, print_count, free_disc_amt, salesman_id, cust_gst_no,
			cust_stcd, cust_stnam, cgst_val, sgst_val, igst_val, enable_unloading)
			VALUES (ivoucher_no, iacc_year, icompany_id, iquote_date, iquote_no, iquote_refno, iorder_type,
					iorder_id, iorder_no, iorder_date, iquote_cust_id, icust_area_id, icust_name, icust_place,
					icust_phone, iexpiry_date, ienable_freight, ienable_loading, ienable_loyalty,
					ienable_promotion, iprice_level, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_sch_disc, ibill_sch_disc, iitem_tax_amt, iitem_cess_amt, iitem_cooly, iitem_freight,
					icd_perc, icd_amt, iother_charge, iround_off, ibill_amount, true, iuser_id, icounter,
					iremarks, false, iprint_count, ifree_disc_amt, string_to_array(isalesman_id,',')::int[],
				    icust_gst_no, icust_stcd, icust_stnam,
				    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN otherstate = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END, ienable_unloading) RETURNING quote_id INTO quoteid;
					
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT isalesxml))
		LOOP
			INSERT INTO public.quote_details(
				voucher_no, acc_year, quote_id, order_det_id, price_level, item_slno, item_eancode, item_id,
				unit_id, item_weight, curr_stock, order_qty, item_qty, qty_length, free_tag, item_rate,
				rate_btax, item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty,
				sch_disc_amt, bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt,
				inclusive_tax, item_tax_perc, item_tax_amt, cess_perc, cess_unit, cess_amt, item_freight,
				item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price, min_price,
				quote_price, selling_price, ps_id, ps_remarks, is_free, remarks, completed, status,
				cgst_perc, cgst_val, sgst_perc, sgst_val, igst_perc, igst_val)
				VALUES (ivoucher_no, iacc_year, quoteid, ((xpath('//order_det_id/text()', ixml))[1]::text)::bigint,
					   ((xpath('//price_level/text()', ixml))[1]::text)::integer, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   (xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::bigint,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//item_weight/text()', ixml))[1]::text)::numeric,
					   ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric, ((xpath('//order_qty/text()', ixml))[1]::text)::numeric,
					   ((xpath('//item_qty/text()', ixml))[1]::text)::numeric, ((xpath('//qty_length/text()', ixml))[1]::text)::numeric,
					   (xpath('//free_tag/text()', ixml))[1], ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					   ((xpath('//rate_btax/text()', ixml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//item_disc_qty/text()', ixml))[1]::text)::numeric, ((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
					   ((xpath('//sch_disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_disc_qty/text()', ixml))[1]::text)::numeric,
					   ((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//bill_sch_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cash_disc_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric, ((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
					   ((xpath('//inclusive_tax/text()', ixml))[1]::text)::boolean, ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric, ((xpath('//cess_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric, ((xpath('//cess_amt/text()', ixml))[1]::text)::numeric,
					   ((xpath('//item_freight/text()', ixml))[1]::text)::numeric, ((xpath('//item_freight_amt/text()', ixml))[1]::text)::numeric,
					   ((xpath('//item_cooly/text()', ixml))[1]::text)::numeric, ((xpath('//item_cooly_amt/text()', ixml))[1]::text)::numeric,
					   ((xpath('//net_amount/text()', ixml))[1]::text)::numeric, ((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
					   ((xpath('//max_price/text()', ixml))[1]::text)::numeric, ((xpath('//min_price/text()', ixml))[1]::text)::numeric,
					   ((xpath('//quote_price/text()', ixml))[1]::text)::numeric, ((xpath('//selling_price/text()', ixml))[1]::text)::numeric,
					   ((xpath('//ps_id/text()', ixml))[1]::text)::integer,
					   (xpath('//ps_remarks/text()', ixml))[1], (xpath('//is_free/text()', ixml))[1],
					   (xpath('//remarks/text()', ixml))[1], false, true,
					   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
					   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
					   CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
					   CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', ixml))[1]::text)::numeric,12) END);
		END LOOP;
		
		--sales order
		IF (iorder_type = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty + QUOT.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty + QUOT.item_qty) >= sales_order_details.item_qty THEN true ELSE false END
				FROM quote_details QUOT
				WHERE QUOT.acc_year = iacc_year AND QUOT.voucher_no = ivoucher_no 
						AND sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = QUOT.order_det_id;
				
			UPDATE sales_orders
				SET billed_date = iquote_date,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = SOD.items_count
				FROM
					(SELECT COUNT(*) AS items_count
						FROM sales_order_details
						WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iorder_id
					) SOD
				WHERE
					sales_orders.acc_year = iacc_year AND sales_orders.so_id = iorder_id;
		ELSIF (iorder_type = 'Mobile Order')
		THEN
			UPDATE android_import_detail
				SET order_status = 'N'
				FROM sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no
					  AND android_import_detail.detail_id = sale_details.order_det_id;
					  
			UPDATE android_imports 
				SET order_status = CASE WHEN closeorder = true THEN 'N' ELSE (SELECT CASE WHEN count(*) > 0 THEN 'Y' ELSE 'N' END FROM android_import_detail WHERE order_status = 'Y' AND serial_id = android_imports.serial_id) END
				WHERE serial_id = iso_id;
		END IF;
	
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, iquote_refno AS quote_refno, iorder_no AS order_no;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2)	--select quotation
	THEN
		OPEN icursor FOR
		SELECT QUOT.*, EMP.emp_name AS salesman_name
			FROM quotations QUOT
				 LEFT JOIN employee_master EMP ON EMP.emp_id = QUOT.salesman_id[1]
			WHERE QUOT.acc_year = iacc_year AND QUOT.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select quotation detail
	THEN
		OPEN icursor FOR
		SELECT
			QUOT.*, 
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, UNIT.unit_desc, UNIT.decimal_count
			FROM
				quote_details QUOT
				INNER JOIN item_master ITEM ON ITEM.item_id = QUOT.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = QUOT.unit_id
			WHERE
				QUOT.acc_year = iacc_year AND QUOT.voucher_no = ivoucher_no
			ORDER BY
				QUOT.item_slno;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 4)	--delete
	THEN
		IF EXISTS (SELECT 1 FROM quotations WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND order_type = 'Sales Order')
		THEN
			UPDATE sales_order_details
				SET item_del_qty = (sales_order_details.item_del_qty - QDET.item_qty),
					so_completed = CASE WHEN (sales_order_details.item_del_qty - QDET.item_qty) <= sales_order_details.item_qty THEN false ELSE true END
				FROM quote_details QDET
				WHERE sales_order_details.acc_year = iacc_year AND sales_order_details.so_det_id = QDET.order_det_id AND QDET.voucher_no = ivoucher_no;
				
			UPDATE sales_orders
				SET billed_date  = null,
					so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
					del_items_count = SOD.items_count
				FROM
					quotations QUOT
					INNER JOIN LATERAL(
						SELECT COUNT(*) AS items_count
							FROM sales_order_details
							WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = QUOT.order_id
					) SOD ON true
				WHERE
					QUOT.acc_year = iacc_year AND QUOT.voucher_no = ivoucher_no AND sales_orders.acc_year = iacc_year AND sales_orders.so_id = QUOT.order_id;
		END IF;

		UPDATE quote_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE quotations SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 5)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CONCAT(CUST.cust_tadd1, E'\n', CUST.cust_tadd2, E'\n', CUST.cust_tadd3)
				ELSE CONCAT(CUST.cust_eadd1, E'\n', CUST.cust_eadd2, E'\n', CUST.cust_eadd3) END AS customer_address,
			CUST.cust_id, CUST.area_id, CUST.cust_type, CUST.freight_charge, CUST.cooly,
			CUST.allow_promotion, CUST.allow_loyalty, CUST.price_level, CUST.debit_allowed, CUST.allow_discount
			FROM 
				customers CUST
			WHERE
				CUST.cust_id = iquote_cust_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT * FROM freight_charges WHERE area_id = icompany_id ORDER BY freight_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, ITEM.batch_config,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
			TAX.cess_unit, UNIT.decimal_count,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code
		FROM
			item_master ITEM
			INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
			INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			LEFT JOIN LATERAL (
				SELECT SUM(stock) AS stock
					FROM stocks
					WHERE acc_year = iacc_year AND item_id = ITEM.item_id AND unit_id = RATE.unit_id AND company_id = icompany_id
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT ean_code FROM ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
			) EAN ON true
		WHERE
			ITEM.item_id = iquote_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;		
				
	ELSIF (iflag = 8)	--mobile orders
	THEN
	ELSIF (iflag = 9)	--mobile order detail
	THEN
	ELSIF (iflag = 10)	--sale orders
	THEN
		OPEN icursor FOR
		SELECT
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.enable_unloading,
			SO.enable_freight, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, 
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employees WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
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
				SO.acc_year = iacc_year AND SO.so_no = iorder_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--sale order detail
	THEN
		OPEN icursor FOR
		SELECT
			SOD.*, (SOD.item_qty - SOD.item_del_qty) AS order_qty, ITEM.add_freight, ITEM.item_group_id,
			ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name
			FROM
				sales_order_details SOD
				INNER JOIN item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id = SOD.godown_id
				LEFT JOIN LATERAL (
					SELECT
						SUM(stock) AS stock
						FROM stocks
						WHERE acc_year = iacc_year AND item_id = SOD.item_id AND unit_id = SOD.unit_id
								AND godown_id = SOD.godown_id AND company_id = icompany_id
			) STOCK ON true
			WHERE
				SOD.so_id = iorder_id --AND ITEM.item_comp_id IN (0, icompany_id)
				AND SOD.so_completed = false AND SOD.so_canceled = false
			ORDER BY
				SOD.so_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--barcode
	THEN
		OPEN icursor FOR
		SELECT
			EAN.item_id, EAN.item_unit, ITEM.batch_config
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE ITEM.item_status = true AND ITEM.allow_sales = true AND lower(EAN.ean_code) = lower(icust_name);
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;


--fimport voucher
DROP FUNCTION public.fimport_voucher;

CREATE OR REPLACE FUNCTION public.fimport_voucher(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	idata_xml1 character varying DEFAULT NULL::character varying,
	idata_xml2 character varying DEFAULT NULL::character varying,
	idata_xml3 character varying DEFAULT NULL::character varying,
	idata_xml4 character varying DEFAULT NULL::character varying,
	idata_xml5 character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --sales item detail
	THEN
		OPEN icursor FOR
		SELECT
			SD.item_eancode, SD.item_id, SD.unit_id, SD.godown_id, SD.item_weight,
			SUM(SD.item_qty) AS item_qty, ITEM.item_ename,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.inclusive_tax,
			TAX.gst_rate AS item_tax_perc, TAX.cess_perc, TAX.cess_unit, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price, SD.is_free, ITEM.batch_config, SD.price_level,
			SD.service_item, AVG(SD.cost_price) AS cost_price, SD.salesman_id, SD.selling_wot, SD.remarks
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.status = true AND ITEM.item_comp_id = 0
			GROUP BY
				SD.item_slno, SD.item_eancode, SD.item_id, SD.unit_id, SD.godown_id, SD.item_weight,
				SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.inclusive_tax,
				TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, SD.max_price, SD.min_price,
				SD.selling_price, SD.sold_price, SD.is_free, SD.salesman_id, SD.remarks,
				ITEM.batch_config, SD.service_item, ITEM.item_ename, SD.price_level, SD.selling_wot
			ORDER BY
				SD.item_slno;
		RETURN icursor;		
		
	ELSIF (iflag = 2)  --select sales detail
	THEN	
		OPEN icursor FOR
		SELECT SAL.*
			FROM public.sales SAL
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN icursor;		
		
	ELSIF (iflag = 4)	--select category
	THEN
		OPEN icursor FOR
		SELECT CAT.category_id, 2 AS dest_company
			FROM public.companys COMP
				 INNER JOIN public.sales_categories CAT ON CAT.category_group = 2
			WHERE COMP.comp_id = icompany_id AND CAT.category_status = 'Y'
			LIMIT 1;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--has valid items
	THEN
		SELECT to_vchno, to_vchref INTO icompany_id, idata_xml1 FROM public.voucher_copies WHERE frm_vchno = ivoucher_no;
		IF (SELECT 1 FROM public.configs WHERE conf_id = 81 AND conf_value = 'No' AND icompany_id is not null)
		THEN
			SELECT 0 INTO iuser_id;
			SELECT 0 INTO icompany_id;
		ELSE
			SELECT 1 INTO iuser_id
		 		FROM public.sale_details SD
		 			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
		 		WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.status = true AND ITM.item_comp_id = 0
				LIMIT 1;
			DELETE FROM public.voucher_copies WHERE frm_vchno = ivoucher_no;
		END IF;
			
		OPEN icursor FOR
		SELECT icompany_id AS dest_vchno, idata_xml1 AS dest_vchref, iuser_id AS dest_flag;
		RETURN icursor;
		
	ELSIF (iflag = 6)	--mapping entry
	THEN
		INSERT INTO public.voucher_copies(
			acc_year, vch_type, frm_vchref, frm_comp, frm_vchno, to_vchref, to_comp, to_vchno, user_id, counter)
			VALUES (iacc_year, 5, idata_xml1, null, ivoucher_no, idata_xml2, null, icompany_id, iuser_id, null);
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	END IF;
END;
$BODY$;


--ffinancial entry (copy to next version also)
DROP FUNCTION public.ffinancial_entry;

CREATE OR REPLACE FUNCTION public.ffinancial_entry(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_code integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::date,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iledger_code bigint DEFAULT NULL::bigint,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	ipayment_mode character varying DEFAULT NULL::character varying,
	ibank_refno character varying DEFAULT NULL::character varying,
	icheque_no character varying DEFAULT NULL::character varying,
	icheque_date date DEFAULT NULL::date,
	iparty_bank character varying DEFAULT NULL::character varying,
	iparty_accno character varying DEFAULT NULL::character varying,
	iparty_bankifsc character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	invoicexml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE voucherslno BIGINT;
DECLARE ixml        XML;
DECLARE vouchercrdr CHARACTER VARYING;
DECLARE slno_method CHARACTER VARYING;
DECLARE itraflag    CHARACTER(1);
DECLARE ibillpen    NUMERIC;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			slno_method := (SELECT conf_value FROM public.configs WHERE conf_id = 61);
			itraflag := (SELECT CASE WHEN ivoucher_code = 1 THEN 'R' ELSE 'P' END);
		
			 SELECT coalesce(max(voucher_slno), 0)+1 INTO voucherslno
			 	FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code AND
				      CASE WHEN slno_method = 'Daily' THEN voucher_date::date = ivoucher_date::date
					  	   WHEN slno_method = 'Monthly' THEN to_char(voucher_date, 'yyyy/MM') = to_char(ivoucher_date, 'yyyy/MM')
						   WHEN slno_method = 'Yearly' THEN company_id = icompany_id END;
					  
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '-', voucherslno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, ledger_code, opp_ledger_code, bill_amount, voucher_status,
				remarks, status, user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, ivoucher_code, voucherslno, ivoucher_date::date,
						ivoucher_refno, ivoucher_date, ivoucher_refno, iuser_refno, iledger_code, iopp_ledger_code,
						ivoucher_amount, true, iremarks, true, iuser_id, icounter, isession_id)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date, bill_date = ivoucher_date, bill_amount = ivoucher_amount,
					ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code,
					remarks = iremarks, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, payment_mode, voucher_amount,
			cheque_no, cheque_date, remarks, user_id, status, user_refno, voucher_code,
			session_id, bank_refno, party_bank, party_accno, party_bankifsc)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, ipayment_mode,
					ivoucher_amount, icheque_no, icheque_date, iremarks, iuser_id, true, iuser_refno,
					ivoucher_code, isession_id, ibank_refno, iparty_bank, iparty_accno, iparty_bankifsc);
		
		/*IF (ipayment_mode = 'Cheque')
		THEN
			vouchercrdr := (SELECT voucher_crdr FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code);
			INSERT INTO public.acc_cheque_details(
				acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code,
				cheque_no, cheque_date, cheque_amount, cheque_status, cheque_printed,
				remarks, status, voucher_code)
				VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
						iopp_ledger_code, icheque_no, icheque_date, ivoucher_amount,
					   	case when vouchercrdr = 'Dr' then 'Issued' else 'Received' end, 'N',
						concat('Cheque No ', icheque_no, case when vouchercrdr = 'Dr' then 'Issued On ' else 'Received on' end, to_char(ivoucher_date, 'dd/MM/yy')),
						true, ivoucher_code);
		END IF;*/
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, user_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, ivoucher_code, ivoucher_date, ivoucher_refno,
						ivoucher_date, iuser_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id, iuser_id);
		END LOOP;
		
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			IF (((xpath('//onacc/text()', ixml))[1]::text)::int = 0)
			THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
					user_refno, trans_type, on_acc_no, paid_flag, cr_dr, origin_voucher,
					ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
					volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, ivoucher_code, ivoucher_date, voucher_refno,
				 		user_refno, trans_type, 0, paid_flag, 'Dr', origin_voucher, ledger_code,
					 	((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
				 		bill_date, bill_refno, due_date, bill_amount, ((xpath('//payable/text()', ixml))[1]::text)::numeric,
				 		0, true, iremarks, true, iuser_id, ivoucher_refno
				 		FROM public.acc_pendings
				 		WHERE acc_year = iacc_year AND ledger_code = ((xpath('//ledger_code/text()', ixml))[1]::text)::integer AND origin_voucher = ((xpath('//voucherno/text()', ixml))[1]::text)::bigint AND cr_dr = 'Cr');
			ELSE
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
					user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
					ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
					volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno)
					VALUES (ivoucher_no, iacc_year, icompany_id, ivoucher_code, ivoucher_date, ivoucher_refno,
							ivoucher_refno, (xpath('//trans_type/text()', ixml))[1]::text, 1, 'P', 'Cr', ipayment_mode, ivoucher_no,
							((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
							((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
							ivoucher_date, ivoucher_refno, ivoucher_date,
							((xpath('//payable/text()', ixml))[1]::text)::numeric,
							((xpath('//payable/text()', ixml))[1]::text)::numeric, 0, true, iremarks,
							CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
			END IF;
		END LOOP;
		
		FOREACH ixml in array xpath('//CheckList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			SELECT SUM(CASE WHEN trans_type = 'R' THEN (-payable -volume_disc) ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ibillpen
				FROM public.acc_pendings
				WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id;
			SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO ivoucher_amount
				FROM public.acc_vouchers
				WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id;
			IF (ivoucher_amount != ibillpen) THEN
				RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', ivoucher_amount, ibillpen;
				RETURN;
			END IF;
		END LOOP;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN acc_vouchers.amount ELSE -acc_vouchers.amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
				FROM public.acc_vouchers AV
	 				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		FOR temprow IN
			select bill_refno, origin_voucher, bill_amount, sum(payable) as payable
				from public.acc_pendings
				where acc_year = iacc_year and origin_voucher in (select origin_voucher from acc_pendings where acc_year = iacc_year and voucher_no = ivoucher_no)
				group by bill_refno, origin_voucher, bill_amount
		LOOP
			IF (temprow.payable < 0) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', temprow.bill_refno, temprow.payable;
				RETURN;
			END IF;
		END LOOP;		
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select header
	THEN
		OPEN icursor FOR
		SELECT * FROM acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select transactions
	THEN
		OPEN icursor FOR
		SELECT
			AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, AV.remarks, AV.amount,
			SUM(CASE WHEN OPN.voucher_crdr = 'Dr' THEN OPN.amount ELSE -OPN.amount END) AS balance
			FROM
				acc_vouchers AV
				INNER JOIN acc_ledgers ALS ON ALS.ledger_code = AV.ledger_code
				INNER JOIN acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				LEFT JOIN acc_vouchers OPN ON OPN.acc_year = iacc_year AND OPN.ledger_code = AV.ledger_code AND
					      OPN.company_id = AV.company_id AND OPN.bill_date < AV.voucher_date::date
			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no AND AV.voucher_crdr = AVT.voucher_crdr
			GROUP BY AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, AV.remarks, AV.amount, AV.tra_no
			ORDER BY AV.tra_no;
		RETURN NEXT icursor;
	
		
	ELSIF (iflag = 4)	--select bill adjustments
	THEN
		OPEN icursor FOR
		SELECT ledger_code, origin_voucher, payable, volume_disc, on_acc_no
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--account detail
	THEN
		OPEN icursor FOR
		SELECT ALS.ledger_tname, ALS.ledger_ename, ALS.bill_balance, AG.group_type, BAL.balance
			FROM
				public.acc_ledgers ALS
				INNER JOIN public.acc_groups AG ON AG.group_id = ALS.acc_group
				LEFT JOIN LATERAL (SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
								   	FROM public.acc_vouchers
								  	WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id AND bill_date <= ivoucher_date) BAL ON TRUE
			WHERE ALS.ledger_code = iledger_code;
		RETURN NEXT icursor;
		
	ELSIF(iflag = 6)	--balance detail
	THEN
		OPEN icursor FOR
		SELECT
			INV.company_id, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			(current_date - INV.bill_date) AS days, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc)  ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = ivoucher_refno THEN -(ACC.payable + ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,
					SUM(-ACC.volume_disc) AS total_disc
				FROM public.acc_pendings ACC
				WHERE ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code AND ACC.voucher_no != ivoucher_no AND ACC.company_id = icompany_id
				GROUP BY ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher
				) AS INV
			WHERE
				INV.balance != 0 OR INV.cheque_amount != 0
			ORDER BY
				INV.bill_date, INV.origin_voucher;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 7)	--voucher detail
	THEN
		OPEN icursor FOR
		SELECT voucher_id, voucher_desc, voucher_crdr FROM public.acc_voucher_types WHERE voucher_id = icompany_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--select oppsite ledger transaction
	THEN
		OPEN icursor FOR
		SELECT
			AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, SUM(AV.amount) AS amount,
			OPN.balance
			FROM
				public.acc_vouchers AV
				INNER JOIN public.acc_ledgers ALS ON ALS.ledger_code = AV.ledger_code
				INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				LEFT JOIN LATERAL (
					SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
						FROM public.acc_vouchers
						WHERE acc_year = iacc_year AND ledger_code = AV.ledger_code AND company_id = AV.company_id AND bill_date < AV.voucher_date::date
				) OPN ON true
			WHERE
				AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no AND AV.voucher_crdr != AVT.voucher_crdr
			GROUP BY
				AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, OPN.balance;		
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 9)	--delete
	THEN
		DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--ledger group type
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Dr' THEN 'R'
				    WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Cr' THEN 'P'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Dr' THEN 'R'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Cr' THEN 'P' END AS group_type
			FROM public.acc_ledgers ACC
				 INNER JOIN public.acc_groups AG ON AG.group_id = ACC.acc_group
			WHERE ACC.ledger_code = icompany_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--fitem
DROP FUNCTION public.fitem;

CREATE OR REPLACE FUNCTION public.fitem(
	iflag integer,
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
	iauto_break boolean DEFAULT NULL::boolean,
	istk_comp_id integer DEFAULT NULL::integer,
	iitem_barcode character varying DEFAULT NULL::character varying)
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
		IF NOT EXISTS (SELECT 1 FROM public.item_master WHERE item_id = iitem_id)
		THEN
			--bulk import flag also used to insert item master datas
			INSERT INTO public.item_master
				(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make,
				 auto_break, stk_comp_id, item_barcode)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[], iauto_make, iauto_break, istk_comp_id, iitem_barcode) RETURNING item_id INTO iitem_id;
						
			PERFORM public.faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);						
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>2, ilog_keyno=>iitem_id) INTO originalrec;		
			DELETE FROM public.item_reorders WHERE item_id = iitem_id;
			DELETE FROM public.ean_codes WHERE item_id = iitem_id;
			DELETE FROM public.item_qty_rates WHERE item_id = iitem_id;
			
			--bulk import flag also used to insert item master datas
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
					auto_make = iauto_make, auto_break = iauto_break, stk_comp_id = istk_comp_id, item_barcode = iitem_barcode
				WHERE item_id = iitem_id;
				
			PERFORM public.faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
		END IF;			
		
		FOREACH tempXML in array xpath('//UnitList', XMLPARSE(CONTENT iunitxml))
		LOOP
			IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer)
			THEN
				INSERT INTO public.item_unit_rates(					
					unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit,
					unit_rmks, cost_wot, sales_profitd, sales_priced)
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
						    ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean,
							(xpath('//unit_rmks/text()', tempxml))[1]::text, ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric,
						    ((xpath('//sales_profitd/text()', tempxml))[1]::text)::numeric, ((xpath('//sales_priced/text()', tempxml))[1]::text)::numeric) RETURNING serial_id INTO iitem_group_id;
							
				PERFORM public.faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>3, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
			ELSE
				SELECT public.faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer) INTO originalrec;
				
				--update unit id through out db
				IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer)
				THEN
					SELECT unit_id INTO iitem_group_id FROM public.item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
					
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
					SET unit_slno = ((xpath('//unit_slno/text()', tempxml))[1]::text)::integer,					
						unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
						godown_id = ((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
						cost_price = ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						cost_wot = ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric,
						child_conversion= ((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
						sales_profita = ((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric,
						sales_pricea = ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
						sales_profitb = ((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
						sales_profitc = ((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
						sales_profitd = ((xpath('//sales_profitd/text()', tempxml))[1]::text)::numeric,
						sales_priced = ((xpath('//sales_priced/text()', tempxml))[1]::text)::numeric,
						max_price = ((xpath('//max_price/text()', tempxml))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
						disc_perc = ((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
						disc_qty = ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
						addl_cess = ((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric,
						profit_type = (xpath('//profit_type/text()', tempxml))[1]::text,
						roundoff = ((xpath('//roundoff/text()', tempxml))[1]::text)::numeric,
						big_unit = ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean,
						unit_rmks = (xpath('//unit_rmks/text()', tempxml))[1]::text
					WHERE
						serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
						
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE item_id = iitem_id AND ibatch_config = 0 AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;						
						
				PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END IF;
		END LOOP;
		
		IF (ibarcodexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//BarcodeList', XMLPARSE(CONTENT ibarcodexml))
			LOOP
				INSERT INTO public.ean_codes 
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
				INSERT INTO	public.item_reorders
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
				INSERT INTO public.item_qty_rates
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
			ITEM.*, TAX.gst_rate AS taxp_gst_rate, TAX.cess_perc AS taxp_cess_rate, TAX.cess_unit AS taxp_cess_qty,
			(SELECT sup_name FROM public.suppliers WHERE sup_id = ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM public.item_group_master WHERE item_group_id = ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM public.item_categories WHERE category_id = ITEM.item_category) AS brand_name,
			(SELECT section_name FROM public.item_sections WHERE section_id = ITEM.item_section) AS section_name,
			(SELECT CASE WHEN ITEM.packing_item IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(item_ename), ','), ',') END FROM public.item_master WHERE item_id = ANY(ITEM.packing_item)) AS packing_name,
			(SELECT CASE WHEN ITEM.cust_types IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(type_name), ','), ',') END FROM public.cust_types WHERE type_id = ANY(ITEM.cust_types)) AS type_name
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				ITEM.item_id = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --unit detail
	THEN
		OPEN icursor FOR		
		SELECT IUR.*, concat(UNIT.unit_desc, case when UNIT.unit_weight > 0 then concat('-',UNIT.unit_weight) end) AS unit_desc, GDN.godown_name
			FROM public.item_unit_rates IUR
				 INNER JOIN public.units UNIT ON UNIT.unit_id  = IUR.unit_id			
				 INNER JOIN public.godowns GDN ON GDN.godown_id = IUR.godown_id
			WHERE IUR.item_id = iitem_id
			ORDER BY IUR.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)  --qtywise sellings
	THEN
		OPEN icursor FOR		
		SELECT * FROM public.item_qty_rates WHERE item_id = iitem_id ORDER BY serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 5)  --reorder level
	THEN
		OPEN icursor FOR		
		SELECT REORDER.*, UNIT.unit_desc, GDN.godown_name
			FROM public.item_reorders REORDER
				 INNER JOIN public.units UNIT ON UNIT.unit_id = REORDER.unit_id
				 INNER JOIN public.godowns GDN ON GDN.godown_id = REORDER.godown_id
			WHERE REORDER.item_id = iitem_id
			ORDER BY REORDER.serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 6)  --select barcodes
	THEN
		OPEN icursor FOR
		SELECT EAN.*, UNIT.unit_desc
			FROM public.ean_codes EAN
				 INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE EAN.item_id = iitem_id
			ORDER BY EAN.ean_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --delete
	THEN
		iitem_status := (SELECT CASE WHEN item_status = false THEN true ELSE false END FROM public.item_master WHERE item_id = iitem_id);
	
		UPDATE public.item_master SET item_status = iitem_status WHERE item_id = iitem_id RETURNING item_ename INTO iitem_ename;
		UPDATE public.item_reorders SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.ean_codes SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.item_qty_rates SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.item_unit_rates SET status = iitem_status WHERE item_id = iitem_id;
		PERFORM faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 8)  --update price list status
	THEN		
		UPDATE public.item_master
			SET price_list = CASE WHEN price_list = false THEN true ELSE false END,
				modified_on = NOW()
			WHERE item_id = iitem_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)  --update template
	THEN
		/*UPDATE public.item_master
			SET item_group_id = iitem_group_id, item_category = iitem_category, item_section = iitem_section,
				supplier_id = isupplier_id, sort_order = itax_id, batch_based = ibatch_based, 
				add_cooly = iadd_cooly, allow_sales = iallow_sales, allow_purchase = iallow_purchase, 
				allow_sales_return = iallow_sales_return, allow_negative_stock = iallow_negative_stock,
				item_retail_item = iitem_retail_item, add_freight = iadd_freight, price_list = iprice_list,
				batch_config = ibatch_config, allow_negative_so = iallow_negative_so, item_status = false,
				allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, inclusive_tax = iinclusive_tax,
				barcode_sticker = ibarcode_sticker, profit_type = iitem_ename, profit_roundoff = ishortage_qty
			WHERE item_id = iitem_id;
		DELETE FROM item_unit_rates WHERE item_id = iitem_id;*/
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			 
	ELSIF (iflag = 10) --duplicate item name
	THEN
		OPEN icursor FOR
		--SELECT 1 FROM item_master WHERE regexp_replace(lower(item_ename), '[^a-zA-Z0-9]', '', 'g') = regexp_replace(lower(iitem_ename), '[^a-zA-Z0-9]', '', 'g') AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		SELECT 1 FROM public.item_master WHERE lower(item_ename) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 13)	--delete unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN
			DELETE FROM public.item_unit_rates WHERE item_id = iitem_id AND unit_id = iitem_comp_id;
			UPDATE public.item_unit_rates SET unit_slno = unit_slno - 1 WHERE item_id = iitem_id AND unit_slno > isupplier_id;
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
		SELECT 1 FROM public.ean_codes WHERE lower(ean_code) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--bulk import
	THEN
		godownid:= (SELECT max(godown_id) FROM public.godowns WHERE status = true);
	
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ifieldxml))
		LOOP
			IF ((xpath('//comp_name/text()', tempxml))[1]::text != '') THEN
				IF NOT EXISTS (SELECT 1 FROM public.companys WHERE lower(comp_name) = lower((xpath('//comp_name/text()', tempxml))[1]::text)) THEN
					RAISE EXCEPTION  'Row No: % ==> Company Name not Found', (xpath('//row_no/text()', tempxml))[1]::text;
					RETURN;
				END IF;
			END IF;
			
			SELECT comp_id INTO istk_comp_id FROM public.companys WHERE lower(comp_name) = lower((xpath('//comp_name/text()', tempxml))[1]::text);
			istk_comp_id := coalesce(istk_comp_id, 0);
			
			IF EXISTS (SELECT 1 FROM public.item_master ITM
						   	inner join public.item_unit_rates RAT ON RAT.item_id = ITM.item_id
						   	inner join public.units UNT ON UNT.unit_id = RAT.unit_id
						   WHERE lower(ITM.item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND lower(UNT.unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text) AND ITM.item_comp_id IN (0, istk_comp_id))
			THEN
				RAISE EXCEPTION  'Row No: % ==> Item & Uom Already Exists', (xpath('//row_no/text()', tempxml))[1];
				RETURN;
			END IF;

			
			IF NOT EXISTS (SELECT 1 FROM public.units WHERE lower(unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text)) THEN
				PERFORM public.funit_master(iflag:=1, iunit_desc:=(xpath('//uom/text()', tempxml))[1]::text, iunit_weight:=0, idecimal_count:=2, iuser_id:=iuser_id, iunit_code:='PAC-PACKS');
				CLOSE icursor;
			END IF;
			SELECT unit_id INTO isupplier_id FROM public.units WHERE lower(unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text);
					
			IF EXISTS (SELECT 1 FROM public.item_master WHERE lower(item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND item_comp_id IN (0, istk_comp_id))
			THEN
				iitem_id:= (SELECT item_id FROM public.item_master WHERE lower(item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND item_comp_id IN (0, istk_comp_id));
				isort_order:= (SELECT max(unit_slno)+1 FROM public.item_unit_rates WHERE item_id = iitem_id);
				iloyalty_pv:=((xpath('//conversion/text()', tempxml))[1]::text)::numeric;
				
				IF (((xpath('//conversion/text()', tempxml))[1]::text)::numeric = 0) THEN
					RAISE EXCEPTION  'Row No: % ==> Need Unit Conversion', (xpath('//row_no/text()', tempxml))[1];
					RETURN;
				END IF;
				
			ELSE
				isort_order:=0;
				iloyalty_pv:=1;
				
				IF NOT EXISTS (SELECT 1 FROM public.item_group_master WHERE lower(item_group_name) = lower((xpath('//group_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_group_master(iflag:=1, iitem_group_name:=(xpath('//group_name/text()', tempxml))[1]::text, iitem_group_short:=(xpath('//group_name/text()', tempxml))[1]::text, iuser_id:=iuser_id, iitem_tax_claim:=false);
					CLOSE icursor;
				END IF;
		
				IF NOT EXISTS (SELECT 1 FROM public.item_categories WHERE lower(category_name) = lower((xpath('//brand_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_categories(iflag:=1, icategory_name:=(xpath('//brand_name/text()', tempxml))[1]::text, icategory_short:=(xpath('//brand_name/text()', tempxml))[1]::text, icategory_position:=0, iuser_id:=iuser_id);
					CLOSE icursor;
				END IF;
			
				IF NOT EXISTS (SELECT 1 FROM public.item_sections WHERE lower(section_name) = lower((xpath('//section_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_section(iflag:=1, isection_name:=(xpath('//section_name/text()', tempxml))[1]::text, isection_short:=(xpath('//section_name/text()', tempxml))[1]::text, isection_position:=0, iuser_id:=iuser_id);
					CLOSE icursor;
				END IF;		
			
				IF NOT EXISTS (SELECT 1 FROM public.item_tax_master WHERE gst_rate = ((xpath('//gst_perc/text()', tempxml))[1]::text)::numeric AND cess_perc = ((xpath('//cess_perc/text()', tempxml))[1]::text)::numeric) THEN
					RAISE EXCEPTION  'Row No: % ==> Tax Values not found in Tax Master', (xpath('//row_no/text()', tempxml))[1];
					RETURN;
				END IF;				
				
				SELECT item_group_id INTO iitem_group_id FROM public.item_group_master WHERE lower(item_group_name) = lower((xpath('//group_name/text()', tempxml))[1]::text);
				SELECT category_id INTO iitem_category FROM public.item_categories WHERE lower(category_name) = lower((xpath('//brand_name/text()', tempxml))[1]::text);
				SELECT section_id INTO iitem_section FROM public.item_sections WHERE lower(section_name) = lower((xpath('//section_name/text()', tempxml))[1]::text);
				SELECT tax_id INTO itax_id FROM public.item_tax_master WHERE gst_rate = ((xpath('//gst_perc/text()', tempxml))[1]::text)::numeric AND cess_perc = ((xpath('//cess_perc/text()', tempxml))[1]::text)::numeric;
			
				INSERT INTO public.item_master
					(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 	batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 	item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 	item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 	allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 	inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make,
				 	auto_break, stk_comp_id)
					VALUES (istk_comp_id, (xpath('//search_code/text()', tempxml))[1]::text, (xpath('//item_ename/text()', tempxml))[1]::text,
							(xpath('//item_tname/text()', tempxml))[1]::text, iitem_group_id, (xpath('//hsn_code/text()', tempxml))[1]::text,
							iitem_category, false, true, true, true, true, coalesce(((xpath('//neg_stock/text()', tempxml))[1]::text)::bool, true),
							false, true, false, ((xpath('//batch_conf/text()', tempxml))[1]::text)::integer,
							0, 0, null, iitem_section, false, false, true, false, true, coalesce(((xpath('//promotion/text()', tempxml))[1]::text)::bool, true),
							coalesce(((xpath('//loyalty/text()', tempxml))[1]::text)::bool, true), 0, 0, false, false, 0, true, itax_id, false, true, null,
					    	0, null, false, false, iitem_comp_id) RETURNING item_id INTO iitem_id;
			END IF;
			
			--unit table insertion
			INSERT INTO public.item_unit_rates(					
				unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
				sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
				min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit,
				unit_rmks, cost_wot)
				VALUES (isort_order, iitem_id, isupplier_id, godownid, ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						iloyalty_pv, ((xpath('//profit_a/text()', tempxml))[1]::text)::numeric, ((xpath('//price_a/text()', tempxml))[1]::text)::numeric,
						((xpath('//profit_b/text()', tempxml))[1]::text)::numeric, ((xpath('//price_b/text()', tempxml))[1]::text)::numeric,
						((xpath('//profit_c/text()', tempxml))[1]::text)::numeric, ((xpath('//price_c/text()', tempxml))[1]::text)::numeric,
						((xpath('//mrp/text()', tempxml))[1]::text)::numeric, ((xpath('//min/text()', tempxml))[1]::text)::numeric,
						0, 0, 0, coalesce((xpath('//profit_type/text()', tempxml))[1]::text, 'By User'),
						coalesce(nullif(((xpath('//round_off/text()', tempxml))[1]::text)::numeric, 0), 0.01), true, false,
						null, ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric);
			
			--barcode insertion
			IF ((xpath('//barcode/text()', tempxml))[1]::text != '')
			THEN
				IF EXISTS (SELECT 1 FROM public.ean_codes WHERE ean_code = (xpath('//barcode/text()', tempxml))[1]::text)
				THEN
					RAISE EXCEPTION  'Row No: % ==> barcode already exists', (xpath('//row_no/text()', tempxml))[1]::text;
					RETURN;
				ELSE
					INSERT INTO public.ean_codes
						(item_id, ean_code, item_unit, status)
						VALUES (iitem_id, (xpath('//barcode/text()', tempxml))[1]::text, isupplier_id, true);
				END IF;
			END IF;
							
		END LOOP;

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
		SELECT UNIT.unit_desc, SUM(coalesce(STK.stock,0)) AS stock
			FROM public.stocks STK
				 INNER JOIN public.units UNIT ON UNIT.unit_id = STK.unit_id
			WHERE STK.acc_year = iitem_code AND STK.item_id = iitem_id
			GROUP BY UNIT.unit_desc
			HAVING SUM(coalesce(STK.stock,0)) != 0			
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--check duplicate search code
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.item_master WHERE lower(item_code) = lower(iitem_code) AND item_id != iitem_id AND status = true AND item_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--company list
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys	WHERE is_active = true
		UNION ALL
		SELECT 0, 'All Company' FROM public.configs WHERE conf_id = 65 AND conf_value = 'No'
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --tax list
	THEN 		
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM public.item_tax_master WHERE status = true ORDER BY tax_id;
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
		
	ELSIF (iflag = 24)	--select unit detail
	THEN
		OPEN icursor FOR
		SELECT unit_id, concat(unit_desc, case when unit_weight > 0 then concat('-',unit_weight) end) AS unit_desc FROM public.units WHERE unit_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25) --tax detail
	THEN
		OPEN icursor FOR
		SELECT gst_rate, cess_perc, cess_unit FROM public.item_tax_master WHERE tax_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITM.item_id, ITM.item_ename, RAT.unit_id, UNT.unit_desc
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITM.item_id
				 INNER JOIN public.units UNT ON UNT.unit_id = RAT.unit_id
			WHERE ITM.item_id = iitem_id AND RAT.unit_slno = 0;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, UNIT.unit_desc
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(iitem_ename) AND ITEM.item_comp_id IN (0, iitem_comp_id);
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;




--Afetr jan31
--fpurchase_agent_entry
DROP FUNCTION public.fpurchase_agent_master;

CREATE OR REPLACE FUNCTION public.fpurchase_agent_master(
	iflag integer DEFAULT NULL::integer,
	iagent_id integer DEFAULT NULL::integer,
	iagent_name character varying DEFAULT NULL::character varying,
	iagent_code character varying DEFAULT NULL::character varying,
	iagent_address character varying DEFAULT NULL::character varying,
	iagent_place character varying DEFAULT NULL::character varying,
	iagent_city character varying DEFAULT NULL::character varying,
	ipin_code character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	istate_name character varying DEFAULT NULL::character varying,
	imobile_no1 character varying DEFAULT NULL::character varying,
	imobile_no2 character varying DEFAULT NULL::character varying,
	itelephone_no character varying DEFAULT NULL::character varying,
	imail_id character varying DEFAULT NULL::character varying,
	iactive_status boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code = iagent_id)
		THEN			
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email, ledger_tel,
				ledger_phone, bill_balance, gst_no, gst_type, state_code, state_name, active_status, status, ledger_entry)
				VALUES (0, 50, concat(iagent_name, ' (Agent)'), iagent_code, iagent_address, iagent_place, iagent_city,
						ipin_code, iagent_name, iagent_address, iagent_place, iagent_city, imail_id,
						itelephone_no, imobile_no1, false, null, 'UnRegistered', istate_code, istate_name, true, true, false)
						RETURNING ledger_code INTO iagent_id;
						
			INSERT INTO public.purchase_agents(
				agent_id, agent_code, agent_name, agent_address, agent_place, agent_city, pin_code, state_code,
				mobile_no1, mobile_no2, telephone_no, mail_id, active_status, status)
				VALUES (iagent_id, iagent_code, iagent_name, iagent_address, iagent_place, iagent_city,
						ipin_code, istate_code, imobile_no1, imobile_no2, itelephone_no, imail_id, true, true);
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>18, ilog_keyno=>iagent_id, ilog_keyname=>iagent_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>18, ilog_keyno=>iagent_id) INTO source_json;
			
			UPDATE acc_ledgers
				SET ledger_ename = concat(iagent_name, ' (Agent)'), ledger_short = iagent_code, ledger_eadd1 = iagent_address,
					ledger_eadd2 = iagent_place, ledger_eadd3 = iagent_city, ledger_pincode = ipin_code,
					ledger_tname = iagent_name, ledger_tadd1 = iagent_address, ledger_tadd2 = iagent_place,
					ledger_tadd3 = iagent_city, ledger_email = imail_id, ledger_tel = itelephone_no,
					ledger_phone = imobile_no1, state_code = istate_code, state_name = istate_name, active_status = iactive_status
				WHERE ledger_code = iagent_id;
				
			UPDATE purchase_agents
				SET agent_code = iagent_code, agent_name = iagent_name, agent_address = iagent_address,
					agent_place = iagent_place, agent_city = iagent_city, pin_code = ipin_code,
					state_code = istate_code, mobile_no1 = imobile_no1, mobile_no2 = imobile_no2,
					telephone_no = itelephone_no, mail_id = imail_id, active_status = iactive_status
				WHERE agent_id = iagent_id;

			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>18, ilog_keyno=>iagent_id, ilog_keyname=>iagent_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;

		OPEN icursor FOR
		SELECT iagent_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM purchase_agents WHERE agent_id = iagent_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers SET status = false WHERE ledger_code = iagent_id;
		UPDATE purchase_agents SET status = false WHERE agent_id = iagent_id RETURNING agent_name INTO iagent_name;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>18, ilog_keyno=>iagent_id, ilog_keyname=>iagent_name, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM purchase_agents WHERE lower(agent_name) = lower(iagent_name) AND agent_id != iagent_id AND status = true;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--fpurchase
DROP FUNCTION public.fpurchase;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no integer DEFAULT NULL::integer,
	ihold_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ipur_no character varying DEFAULT NULL::character varying,
	ipur_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipur_supplier integer DEFAULT NULL::integer,
	iinvoice_no character varying DEFAULT NULL::character varying,
	iinvoice_date date DEFAULT NULL::date,
	iinvoice_amt numeric DEFAULT NULL::numeric,
	ipo_voucher integer DEFAULT NULL::integer,
	ipo_no character varying DEFAULT NULL::character varying,
	ipo_date date DEFAULT NULL::date,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	ipaid_flag character varying DEFAULT NULL::character varying,
	ipay_due_date date DEFAULT NULL::date,
	ibill_type character varying DEFAULT NULL::character varying,
	igross_amt numeric DEFAULT NULL::numeric,
	itax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	isch_disc_amt numeric DEFAULT NULL::numeric,
	iaddl_disc_amt1 numeric DEFAULT NULL::numeric,
	iaddl_disc_amt2 numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ipayable_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	ipur_value numeric DEFAULT NULL::numeric,
	ipur_diff_amt numeric DEFAULT NULL::numeric,
	itransport_name character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	idriver_name character varying DEFAULT NULL::character varying,
	iloadman_id character varying DEFAULT NULL::character varying,
	iloadman_bata_type character varying DEFAULT NULL::character varying,
	iloadman_bata numeric DEFAULT NULL::numeric,
	iloadman_bata_amt numeric DEFAULT NULL::numeric,
	ipur_agent integer DEFAULT NULL::integer,
	iagent_comm numeric DEFAULT NULL::numeric,
	iagent_comm_type character varying DEFAULT NULL::character varying,
	iagent_comm_amt numeric DEFAULT NULL::numeric,
	imiller_comm numeric DEFAULT NULL::numeric,
	imiller_comm_type character varying DEFAULT NULL::character varying,
	imiller_comm_amt numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iopp_ledger integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	idetailxml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iownfreight_charge numeric DEFAULT NULL::numeric,
	ireal_purchase boolean DEFAULT NULL::boolean,
	ifreight_affect_cd boolean DEFAULT NULL::boolean,
	ireverse_charge boolean DEFAULT NULL::boolean,
	iprepared character varying DEFAULT NULL::character varying,
	icdaffect_tax boolean DEFAULT NULL::boolean,
	itcs_perc numeric DEFAULT NULL::numeric,
	itcs_amt numeric DEFAULT NULL::numeric,
	ipurchase_rcid integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	itransporter_id integer DEFAULT NULL::integer,
	ilog_remarks character varying DEFAULT NULL::character varying,
	ipurchase_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE voucherslno INTEGER;
DECLARE purid       INTEGER;
DECLARE ixml		XML;
DECLARE batchxml	XML;

DECLARE purrec      RECORD;
DECLARE temprec     RECORD;
DECLARE tempstkrec  RECORD;
DECLARE purchaseqty NUMERIC;
DECLARE balanceqty  NUMERIC;
DECLARE stkarray    BIGINT[];

DECLARE otherstate  BOOLEAN;
DECLARE closeorder	BOOLEAN;
DECLARE loyaltypv	NUMERIC;
DECLARE godownid    INTEGER;

DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP, public.suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ipurchase_type = 'Inward') THEN MIN(godown_id) END FROM public.godowns, public.configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);

		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ihold_id;
		
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
			ipur_no = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
							 (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);
			SELECT false AS copy_status INTO purrec;
		
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 3, ivoucher_no, voucherslno, ipur_date,
						ipur_no, iinvoice_date, iinvoice_no, ipayable_amt, ipur_supplier, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.gate_inward_dtl
				SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
				FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
				WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
			UPDATE public.gate_inward
				SET gatinv_completed = false
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);				
			
			UPDATE public.purchase_order_details
				SET del_qty = del_qty - (PUR.recd_qty + PUR.free_qty),
					po_completed = CASE WHEN (del_qty - (PUR.recd_qty + PUR.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
				FROM public.purchase_details PUR
				WHERE purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PUR.po_detail_id AND
					  PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true;

			UPDATE public.purchase_orders
				SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
					del_items_count = POD.del_items_count
				FROM
					public.purchases PUR
					INNER JOIN LATERAL(
						SELECT coalesce(COUNT(*), 0) AS del_items_count
							FROM public.purchase_order_details
							WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
					) POD ON true
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true AND
					  purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
			UPDATE public.acc_voucher_header
				SET	voucher_date = ipur_date, bill_date	= iinvoice_date, bill_refno = iinvoice_no,
					bill_amount = ipayable_amt, ledger_code = ipur_supplier, user_id = iuser_id,
					counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
				
			SELECT * INTO purrec FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
		END IF;
		
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 29 AND conf_value = 'Yes' AND iremarks != '')
		THEN
			INSERT INTO public.acc_ledger_notes(
				voucher_no, voucher_date, ledger_code, ledger_notes, user_id, counter, status)
				VALUES (ivoucher_no, ipur_date, ipur_supplier, iremarks, iuser_id, icounter, true);
		END IF;
		
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id, purchase_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipur_date, ipur_no, ipur_supplier, ipo_voucher, ipo_no,
				   	ipo_date, iinvoice_no, iinvoice_date, iinvoice_amt, iitems_count, ibags_count, itotal_weight,
				   	igross_amt, itax_amt, icess_amt, iitem_disc_amt, isch_disc_amt, iaddl_disc_amt1,
				   	iaddl_disc_amt2, icash_disc_perc, icash_disc_amt, icdaffect_tax, iround_off, ipayable_amt,
				   	ifreight_charge, iownfreight_charge, ifreight_affect_cd, iloading_charge, iother_charge,
				   	string_to_array(iloadman_id, ',')::int[], iloadman_bata_type, iloadman_bata,
			 		iloadman_bata_amt, ipur_agent, iagent_comm, iagent_comm_type, iagent_comm_amt,
					imiller_comm, imiller_comm_type, imiller_comm_amt, ipur_value, ipur_diff_amt,
					itransport_name, ivehicle_no, idriver_name, ireal_purchase, ibill_type, ipaid_flag,
					ipay_due_date, ireverse_charge, iremarks, true, iuser_id, icounter, itcs_perc, itcs_amt,
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id, ipurchase_type) RETURNING pur_id INTO purid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					

		IF (ibill_type = 'Credit')
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status, user_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, 'P', 0, 'Cr', ivoucher_no,
						ipur_supplier, iinvoice_date, iinvoice_no, ipay_due_date, ipayable_amt, ipayable_amt,
						true, CASE WHEN ireal_purchase THEN 'A/C' ELSE '' END);
		END IF;

		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 3, ipur_date, ipur_no, iinvoice_date,
					   iinvoice_no, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;

		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml)) 
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.purchase_details(
					voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec, bag_amt, stk_avg_cost,
					calc_avg_cost, disc_qty, inward_no, inward_qty, service_item)
					VALUES(ivoucher_no, purid, iacc_year, ((xpath('//poid/text()', ixml))[1]::text)::integer,						   
					 	  	((xpath('//poqty/text()', ixml))[1]::text)::numeric, ((xpath('//porate/text()', ixml))[1]::text)::numeric,
					 	  	((xpath('//slno/text()', ixml))[1]::text)::integer, (xpath('//barcode/text()', ixml))[1],
					 	  	((xpath('//itemid/text()', ixml))[1]::text)::integer, ((xpath('//unitid/text()', ixml))[1]::text)::integer,
					 		((xpath('//weight/text()', ixml))[1]::text)::numeric,
						    (CASE WHEN ((xpath('//godownid/text()', batchxml))[1]::text)::integer = 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
						   --(CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
					 		((xpath('//stock/text()', ixml))[1]::text)::numeric, ((xpath('//batchdate/text()', batchxml))[1]::text)::date,
					 		(xpath('//batchno/text()', batchxml))[1], (xpath('//serialNo/text()', batchxml))[1], 
					 		((xpath('//expirydate/text()', batchxml))[1]::text)::date, ((xpath('//billqty/text()', ixml))[1]::text)::numeric,
					 		((xpath('//qty/text()', batchxml))[1]::text)::numeric, ((xpath('//freeqty/text()', batchxml))[1]::text)::numeric,
					 		((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//disperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//disamt/text()', ixml))[1]::text)::numeric, ((xpath('//schperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//schamt/text()', ixml))[1]::text)::numeric, ((xpath('//adisamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cdperc/text()', ixml))[1]::text)::numeric, ((xpath('//cdamt/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//gross/text()', ixml))[1]::text)::numeric, ((xpath('//taxperc/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//taxamt/text()', ixml))[1]::text)::numeric, 
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
					 		CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxamt/text()', ixml))[1]::text)::numeric END,
					 		((xpath('//cessperc/text()', ixml))[1]::text)::numeric, ((xpath('//cessunit/text()', ixml))[1]::text)::numeric, 
					 		((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric,
					 		((xpath('//diffqty/text()', ixml))[1]::text)::numeric, ((xpath('//diffamt/text()', ixml))[1]::text)::numeric,					 
					 		((xpath('//supfreight/text()', ixml))[1]::text)::numeric, ((xpath('//loading/text()', ixml))[1]::text)::numeric,
					 		((xpath('//unloading/text()', ixml))[1]::text)::numeric, ((xpath('//others/text()', ixml))[1]::text)::numeric,
					 		((xpath('//ownfreight/text()', ixml))[1]::text)::numeric, ((xpath('//commision/text()', ixml))[1]::text)::numeric,
					 		((xpath('//cost/text()', ixml))[1]::text)::numeric, ((xpath('//ratewot/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profita/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric,
					 		((xpath('//sales_profitc/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					 		((xpath('//mrp/text()', ixml))[1]::text)::numeric, ((xpath('//min/text()', ixml))[1]::text)::numeric,
					 		(xpath('//remarks/text()', ixml))[1], true, ((xpath('//old_pricea/text()', ixml))[1]::text)::numeric,
					 		((xpath('//old_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//old_pricec/text()', ixml))[1]::text)::numeric,
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric, ((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric,
						    ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//disc_qty/text()', ixml))[1]::text)::numeric,
						  	((xpath('//inward_no/text()', ixml))[1]::text)::bigint, ((xpath('//inward_qty/text()', ixml))[1]::text)::numeric,
						    (xpath('//service_item/text()', ixml))[1]::text);
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 3, ivoucher_no, icompany_id, ipur_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipur_date, ipur_no, 'N', ((xpath('//gross/text()', ixml))[1]::text)::numeric - CASE WHEN icdaffect_tax THEN ((xpath('//cdamt/text()', ixml))[1]::text)::numeric ELSE 0 END,
						((xpath('//taxperc/text()', ixml))[1]::text)::numeric, 
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//taxamt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ipayable_amt,
						((xpath('//slno/text()', ixml))[1]::text)::integer,
						((xpath('//itemid/text()', ixml))[1]::text)::integer,
						((xpath('//unitid/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cessperc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric, 0);
			--update pv
			IF (loyaltypv < 0) THEN
				UPDATE public.item_master SET loyalty_pv = ((xpath('//loyalty_pv/text()', ixml))[1]::text)::numeric WHERE item_id = ((xpath('//itemid/text()', ixml))[1]::text)::integer;
			END IF;
		END LOOP;
		
		IF (ipurchase_type = 'Direct')
		THEN
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 		PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 		PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 		PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks, (PD.recd_qty+PD.free_qty)
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM public.purchase_details PD
			 			 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND STK.voucher_no = PD.voucher_no
			 		WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND ITEM.service_item = false);
					
		ELSIF (ipurchase_type = 'Inward')
		THEN
			FOR temprow IN
				SELECT PD.pur_det_id, PD.inward_no, PD.item_id, PD.unit_id, PD.recd_qty, PD.inward_no, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				purchaseqty = temprow.recd_qty;
				balanceqty = 0;
				
				FOR tempstkrec IN
        			SELECT *, (inwdtl_qty+inwdtl_adj_qty) AS stock FROM public.gate_inward_dtl WHERE inwdtl_acc_year = iacc_year AND inwdtl_voucher_no = temprow.inward_no AND inwdtl_item_id = temprow.item_id AND inwdtl_unit_id = temprow.unit_id
				LOOP
					IF (purchaseqty <= tempstkrec.stock)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					UPDATE public.gate_inward_dtl
						SET inwdtl_adj_qty = (inwdtl_adj_qty - balanceqty),
							inwdtl_completed = CASE WHEN (inwdtl_qty + inwdtl_adj_qty - balanceqty) = 0 THEN true ELSE false END
						WHERE inwdtl_acc_year = iacc_year AND inwdtl_det_id = tempstkrec.inwdtl_det_id;
						
					INSERT INTO public.gate_inward_postings(
						post_date, post_acc_year, post_company_id, post_pur_voucher_no, post_pur_det_id, post_pur_godown_id, post_inw_voucher_no, post_inw_det_id, post_inw_qty)
						VALUES (NOW(), iacc_year, icompany_id, ivoucher_no, temprow.pur_det_id, tempstkrec.inwdtl_godown_id,
								temprow.inward_no, tempstkrec.inwdtl_det_id, -balanceqty);
				END LOOP;
				
				IF (purchaseqty > 0)
				THEN
					RAISE EXCEPTION  '%1 ==> inward qty is not sufficient to purchase', temprow.item_ename;
					RETURN;
				END IF;
				
			END LOOP;
			
			UPDATE public.gate_inward
				SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
				FROM (SELECT INW.inwdtl_voucher_no, count(*) filter (where INW.inwdtl_completed = false) AS status
					  	FROM public.purchase_details PD
					  		 INNER JOIN public.gate_inward_dtl INW ON INW.inwdtl_voucher_no = PD.inward_no
					  	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND INW.inwdtl_acc_year = iacc_year
					 	GROUP BY INW.inwdtl_voucher_no) AA
					WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no = AA.inwdtl_voucher_no;
				
		END IF;
		
		purchaseqty = 0;
		balanceqty = 0;
			
		IF (loyaltypv > 0)
		THEN
			UPDATE public.item_master
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND item_master.item_id = PD.item_id;
		END IF;
		
		UPDATE public.purchase_order_details
			SET del_qty = del_qty + (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty + (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
			WHERE purchase_order_details.acc_year = iacc_year AND PD.status = true AND
				  purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = CASE WHEN closeorder = true THEN true ELSE (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END) END,
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND
				purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;				

		--Update sales price automatically when purchase made
		iremarks := (SELECT price_fixing FROM public.companys WHERE comp_id = icompany_id);
		IF (iremarks = 'Update Sales Price When Purchase')
		THEN			
			FOR temprow IN
				SELECT PD.item_id, PD.unit_id, PD.cost_price, PD.sales_profita, PD.sales_profitb,
					   PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec, PD.max_price,
					   PD.min_price, RATE.serial_id, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				SELECT faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>temprow.serial_id) INTO originalrec;
				UPDATE public.item_unit_rates
					SET cost_price = temprow.cost_price, sales_profita = temprow.sales_profita,
						sales_profitb = temprow.sales_profitb, sales_profitc = temprow.sales_profitc,
						sales_pricea = temprow.sales_pricea, sales_priceb = temprow.sales_priceb,
						sales_pricec = temprow.sales_pricec, max_price = temprow.max_price,
						min_price = temprow.min_price
					WHERE item_id = temprow.item_id AND unit_id = temprow.unit_id;
				PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>temprow.serial_id, ilog_keyname=>temprow.item_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END LOOP;
		ELSIF (/*iremarks = 'Open Change Selling when Purchase' OR*/ iremarks = 'Update Only Cost Price When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = PD.cost_price
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no AND
				      item_unit_rates.item_id = PD.item_id AND item_unit_rates.unit_id = PD.unit_id;
		END IF;
		
		--change selling price of exisiting mrp based stocks
		UPDATE public.stocks
			SET sales_pricea = PD.sales_pricea, sales_priceb = PD.sales_priceb, sales_pricec = PD.sales_pricec
			FROM public.purchase_details PD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			WHERE PD.acc_year = iacc_year AND PD.status = true AND ITEM.batch_config != 2 AND
				  PD.voucher_no = ivoucher_no AND stocks.item_id = PD.item_id AND
				  stocks.unit_id = PD.unit_id AND stocks.max_price = PD.max_price;
				
		--packing item stock updation
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			FOR temprec IN
				SELECT PACK.item_id AS packing_itemid, PACK.item_ename, PD.recd_qty
					FROM public.purchase_details PD
					     INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
						 INNER JOIN public.item_master PACK ON PACK.item_id = ANY(ITEM.packing_item)
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.packing_item is not null
    		LOOP
				purchaseqty = temprec.recd_qty;
				balanceqty = 0;
				
				SELECT CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END,
					   STOCK.total_stock
					INTO stkarray, iround_off
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS total_stock
							FROM stocks
							WHERE acc_year = iacc_year AND godown_id = ipur_supplier AND item_id = temprec.packing_itemid
						)STOCK;
						
				IF (stkarray is null OR iround_off < purchaseqty) THEN
					RAISE EXCEPTION  '%1 ==> Packing item not having enough stock, available stock = %', temprec.item_ename, iround_off;
					RETURN;
				END IF;
						
				FOR tempstkrec IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (purchaseqty <= tempstkrec.stock OR stkarray[array_length(stkarray, 1)] = tempstkrec.stock_id)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					INSERT INTO public.delivery
						(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno,
						 bill_refno, stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price,
						 pur_price_wot, batch_no)
						VALUES (ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no,
								iinvoice_no, tempstkrec.stock_id, tempstkrec.godown_id, tempstkrec.item_id,
								tempstkrec.unit_id, -balanceqty, tempstkrec.cost_price, tempstkrec.sales_pricea,
								tempstkrec.pur_price_wot, tempstkrec.batch_no);
								
					UPDATE stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = iacc_year AND stock_id = tempstkrec.stock_id;
						
			 		EXIT WHEN purchaseqty = 0;
				END LOOP;
			END LOOP;
		END IF;
		
		--sticker printing from purchase entry
		ireal_purchase = false;
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 27 AND conf_value = 'Yes')
		THEN
			SELECT ITEM.barcode_sticker INTO ireal_purchase
				FROM public.purchase_details PUR
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND ITEM.barcode_sticker = true LIMIT 1;
		END IF;
		
		--change bom price from purchase entry
		ireverse_charge = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 15 AND conf_value = 'Yes')
		THEN
			SELECT true INTO ireverse_charge
				FROM public.purchase_details PUR
					 INNER JOIN public.item_product_boms RAW ON RAW.bom_item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no LIMIT 1;
		END IF;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO ipurchase_type
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', ipurchase_type;
			RETURN;
		END IF;
		
		--ACCOUNT PENDING VERIFICATION
		IF (ibill_type = 'Credit')
		THEN
			IF NOT EXISTS (SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND payable = ipayable_amt)
			THEN
				RAISE EXCEPTION  'ACCOUNT PENDING INSERT NOT FOUND';
				RETURN;
			END IF;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.recd_qty+DTL.free_qty) INTO ibags_count
			FROM public.purchase_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
		SELECT SUM(DEL.item_qty) INTO itotal_weight
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
		IF (ipurchase_type = 'Direct' AND (ibags_count != coalesce(itotal_weight,0)))
		THEN
			RAISE EXCEPTION  'Purchase Qty: %, Delivery Qty: %', ibags_count, itotal_weight;
			RETURN;
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ipur_no AS pur_no, ireal_purchase AS print_sticker,
			   ireverse_charge AS bom_price, (CASE WHEN iremarks = 'Open Change Selling when Purchase' THEN true ELSE false END) AS update_price;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) -- select purchase
	THEN
		OPEN icursor FOR
		SELECT PUR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS supplier_name,
			   LMAN.loadman_name, AGENT.agent_name			
			FROM public.purchases PUR
				 INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				 LEFT JOIN public.purchase_agents AGENT ON AGENT.agent_id = PUR.pur_agent
				 LEFT JOIN LATERAL (
					SELECT array_to_string(array_agg(emp_name), ',') AS loadman_name
						FROM public.employee_master WHERE emp_id = ANY(PUR.loadman_id)
				 ) LMAN ON true
			WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) -- purchase detail
	THEN
		OPEN icursor FOR
		SELECT PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
			   PD.billed_qty, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty, PD.unit_id, PD.item_rate,
			   PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
			   PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
			   PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
			   PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
			   PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
			   PD.stk_avg_cost, PD.calc_avg_cost, PD.disc_qty, PD.inward_qty, PD.inward_no,
			   PD.max_price, PD.min_price, PD.remarks, PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code,
			   ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count, RATE.profit_type, RATE.roundoff,
			   CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, PD.bag_amt,
			   PD.old_pricea, PD.old_priceb, PD.old_pricec, '' AS po_item_name, '' AS rate_kg, ITEM.item_code,
			   PD.service_item, NULLIF(count(*), 1) AS item_rows, ITEM.loyalty_pv,
			   CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led
			FROM
				public.purchase_details PD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
			WHERE
				PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			GROUP BY
				PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
				PD.billed_qty, PD.unit_id, PD.item_rate, ITEM.item_tname, ITEM.item_ename, PD.old_pricea, PD.old_priceb,
				PD.old_pricec, PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
				PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
				PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
				PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
				PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
				ITEM.item_code, PD.stk_avg_cost, PD.calc_avg_cost, PD.max_price, PD.min_price, PD.remarks, ITEM.loyalty_pv,
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config, PD.disc_qty, PD.service_item,
				PD.inward_qty, PD.inward_no, UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count, ITEM.service_item
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) -- delete 
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
		UPDATE public.purchase_order_details
			SET del_qty = del_qty - (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty - (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PD.po_detail_id;
				
		UPDATE public.purchase_orders
			SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
				del_items_count = POD.del_items_count
			FROM
				public.purchases PUR
				INNER JOIN LATERAL(
					SELECT coalesce(COUNT(*), 0) AS del_items_count
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
				) POD ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
		UPDATE public.gate_inward_dtl
			SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
			FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
			WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
		UPDATE public.gate_inward
			SET gatinv_completed = false
			WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);								
				 
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
		
		--DELETE FROM purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 3, pur_date, invoice_no, payable_amt, pur_supplier, current_date, iremarks, user_id, iuser_id
				FROM purchases
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE public.purchase_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.purchases SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING invoice_no INTO iinvoice_no;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iinvoice_no, iuser_id=>iuser_id, ilog_remarks=>iremarks);		

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
	
	ELSIF (iflag = 5) -- podetail ss
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS po_item_name,
			DETAIL.po_detail_id, DETAIL.batch_no, (DETAIL.po_qty - DETAIL.del_qty) AS pending_qty, DETAIL.unit_id, UNIT.unit_desc,
			(DETAIL.item_rate/DETAIL.item_weight) AS rate_kg, DETAIL.batch_no, to_char(DETAIL.batch_date, 'dd/MM/yyyy') AS batch_date
		FROM
			public.purchase_order_details DETAIL			
			INNER JOIN public.item_master ITEM ON ITEM.item_id = DETAIL.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = DETAIL.unit_id
		WHERE
			DETAIL.po_detail_id = icompany_id;
		RETURN NEXT icursor;
				 
	ELSIF (iflag = 6)	--Select Supplier
	THEN
		OPEN icursor FOR
		SELECT SUP.credit_days, SUP.cash_disc_perc,
			   (SELECT COUNT(*) FROM public.purchase_orders WHERE acc_year = iacc_year AND supplier_id = SUP.sup_id AND po_completed = false AND status = true) AS pocount,
			   (SELECT COUNT(*) FROM public.acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount
			FROM public.suppliers SUP
			WHERE SUP.sup_id = ipur_supplier;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 7)	--select po
	THEN
		OPEN icursor FOR
		SELECT 
			PO.voucher_no, PO.po_no, PO.po_date, PO.agent_id,
			(SELECT agent_name FROM purchase_agents WHERE agent_id = PO.agent_id)
			FROM 
				purchase_orders PO
			WHERE
				PO.acc_year = iacc_year AND PO.voucher_no = ipo_voucher AND PO.status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 8)	--select po detail
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, po_det_id
			FROM purchase_order_details
			WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND po_completed = false AND status = true
			ORDER BY item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 9) --find existing invoiceno
	THEN
		OPEN icursor FOR
		SELECT 1 FROM purchases WHERE acc_year = iacc_year AND company_id = icompany_id AND pur_supplier = ipur_supplier AND lower(invoice_no) = lower(iinvoice_no) AND voucher_no != ivoucher_no AND status = true;
		RETURN NEXT icursor;
					 
	ELSIF (iflag = 10)	--item detail
	THEN
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 35 AND conf_value = 'Yes')
		THEN
			SELECT SUM(IUR.cost_price) AS cost_price INTO iother_charge
				FROM public.item_master ITEM
		 			 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ANY(ITEM.packing_item)
				WHERE ITEM.item_id = ibags_count;
		END IF;
	
		SELECT true INTO ifreight_affect_cd FROM public.ean_codes WHERE lower(ean_code) = lower(iinvoice_no);
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ipo_voucher > 0 THEN POD.item_rate ELSE PUR.item_rate END AS item_rate,
			CASE WHEN ipo_voucher > 0 THEN POD.disc_perc ELSE 0 END AS disc_perc, --PUR.disc_perc
			CASE WHEN ipo_voucher > 0 THEN POD.sch_disc_perc ELSE 0 END AS sch_disc_perc, --PUR.sch_disc_perc
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code, ITEM.loyalty_pv,
			ITEM.shortage_qty, ITEM.item_com_code, ITEM.batch_config, RATE.profit_type, RATE.sales_profita,
			RATE.sales_profitb, RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec,
			RATE.min_price, RATE.max_price, RATE.unit_id, RATE.roundoff, UNIT.unit_desc, UNIT.decimal_count,
			UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.godown_id, GDN.godown_name,
			ifreight_affect_cd AS eancode, EAN.ean_code AS barcode, STK.total_stock, STK.toal_cost, RATE.cost_price,
			iother_charge AS bag_cost, CASE WHEN ITEM.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND CASE WHEN iitems_count > 0 THEN RATE.unit_id = iitems_count ELSE RATE.unit_slno = 0 END
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = RATE.godown_id
				LEFT JOIN LATERAL (
					SELECT PD.item_rate, PD.disc_perc, PD.sch_disc_perc
						FROM public.purchase_details PD
							 INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
						WHERE PUR.company_id = icompany_id AND PD.item_id = RATE.item_id AND unit_id = RATE.unit_id AND PUR.status = true
						ORDER BY PUR.invoice_date DESC LIMIT 1
				) PUR ON true
				LEFT JOIN LATERAL (
					SELECT (po_qty - del_qty) AS order_qty, free_qty, item_rate, disc_perc,
							sch_disc_perc, po_det_id
						FROM public.purchase_order_details
						WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND status = true AND
							  CASE WHEN ipayable_amt > 0 THEN po_det_id = ipayable_amt ELSE item_id = RATE.item_id AND unit_id = RATE.unit_id END
				) POD ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = ibags_count LIMIT 1
				) EAN ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS total_stock, CASE WHEN SUM(stock) > 0 THEN SUM(stock*cost_price)/SUM(stock) ELSE 0 END AS toal_cost
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_no != ivoucher_no AND item_id = RATE.item_id AND unit_id = RATE.unit_id
				) STK ON true
			WHERE
				ITEM.item_id = ibags_count;
					 
	ELSIF (iflag = 11)	--insert barcode
	THEN
		INSERT INTO public.ean_codes(
			item_id, item_unit, ean_code, status)
			VALUES (ibags_count, iitems_count, iinvoice_no, true);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	----existence of payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT PD.item_slno, PD.godown_id, GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date,
			   PD.expiry_date, PD.recd_qty, PD.free_qty
			FROM public.purchase_details PD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = PD.godown_id
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			ORDER BY PD.item_slno, PD.pur_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--copy invoice
	THEN
		IF EXISTS (SELECT 1 FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND copy_status = true)
		THEN
			RAISE EXCEPTION 'This invoice detail already copied';
			return;
		END IF;
		
		SELECT pur_supplier, pur_date, invoice_no INTO ipur_supplier, ipur_date, iinvoice_no FROM purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
		ipur_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);	
	
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			(SELECT acc_year, icompany_id, voucher_code, voucher_no, voucherslno, voucher_date,			 
				ipur_no, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter
			 	FROM acc_voucher_header
				WHERE acc_year = iacc_year AND trans_id = ipo_voucher) RETURNING trans_id INTO ivoucher_no;
						
		INSERT INTO public.purchases(
			voucher_no, acc_year, company_id, pur_date, pur_no, pur_supplier, po_voucher, po_no, po_date,
			invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt, tax_amt,
			cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2, cash_disc_perc, cash_disc_amt,
			cdaffect_tax, round_off, payable_amt, freight_charge, ownfreight_charge, freight_affect_cd,
			loading_charge, other_charge, loadman_id, loadman_bata_type, loadman_bata, loadman_bata_amt,
			pur_agent, agent_comm, agent_comm_type, agent_comm_amt, miller_comm, miller_comm_type,
			miller_comm_amt, pur_value, pur_diff_amt, transport_name, vehicle_no, driver_name, real_purchase,
			bill_type, paid_flag, pay_due_date, reverse_charge, remarks, status, user_id, counter,
			tcs_perc, tcs_amt, purchase_rcid, session_id)
			(SELECT ivoucher_no, acc_year, icompany_id, pur_date, ipur_no, pur_supplier, 0, 0, po_date,
				invoice_no, invoice_date, invoice_amt, items_count, bags_count, total_weight, gross_amt,
			 	tax_amt, cess_amt, item_disc_amt, sch_disc_amt, addl_disc_amt1, addl_disc_amt2,
			 	cash_disc_perc, cash_disc_amt, cdaffect_tax, round_off, payable_amt, freight_charge,
			 	ownfreight_charge, freight_affect_cd, loading_charge, other_charge, loadman_id,
			 	loadman_bata_type, loadman_bata, loadman_bata_amt, pur_agent, agent_comm, agent_comm_type,
			 	agent_comm_amt, miller_comm, miller_comm_type, miller_comm_amt, pur_value, pur_diff_amt,
			 	transport_name, vehicle_no, driver_name, true, bill_type, paid_flag, pay_due_date,
			 	reverse_charge, remarks, status, user_id, counter, tcs_perc, tcs_amt, purchase_rcid, session_id
				FROM purchases
				WHERE acc_year = iacc_year AND voucher_no = ipo_voucher) RETURNING pur_id INTO purid;			

			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, trans_type,
				on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount,
				payable, status)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, trans_type,
					on_acc_no, cr_dr, ivoucher_no, ledger_code, bill_date, bill_refno, due_date, bill_amount,
					payable, status
					FROM acc_pendings
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND cr_dr = 'Cr');
				
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				(SELECT ivoucher_no, acc_year, icompany_id, voucher_code, voucher_date, ipur_no, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id
					FROM acc_vouchers
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
				
			INSERT INTO public.purchase_details(
				voucher_no, pur_id, acc_year, po_detail_id, po_qty, po_rate, item_slno, item_eancode,
				item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
				expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
				sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
				cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
				cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
				other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
				sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
				min_price, remarks, status, old_pricea, old_priceb, old_pricec)
				(SELECT ivoucher_no, purid, acc_year, 0, 0, 0, item_slno, item_eancode,
					item_id, unit_id, item_weight, godown_id, curr_stock, batch_date, batch_no, serial_no,
					expiry_date, billed_qty, recd_qty, free_qty, item_rate, disc_perc, disc_amt, sch_disc_perc,
					sch_disc_amt, addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt,
					cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit,
					cess_amt, net_amount, diff_qty, diff_amt, freight_chrg, loading_chrg, unloading_chrg,
					other_chrg, ownfreight_chrg, agent_commision, cost_price, pur_price_wot, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, remarks, status, old_pricea, old_priceb, old_pricec
					FROM purchase_details
					WHERE acc_year = iacc_year AND voucher_no = ipo_voucher);
					
		INSERT INTO stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT ivoucher_no, acc_year, ipur_date, icompany_id, pur_det_id, ipur_no, item_eancode,
			 	godown_id, item_id, unit_id, (recd_qty+free_qty), cost_price, sales_pricea,
			 	sales_priceb, sales_pricec, max_price, min_price, pur_price_wot, batch_date,
			 	batch_no, serial_no, expiry_date, remarks
				FROM purchase_details
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM purchase_details PD
			 		 INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   											   STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		UPDATE purchases SET copy_status = true WHERE acc_year = iacc_year AND voucher_no = ipo_voucher;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 21)	--complete ledger note
	THEN
		UPDATE acc_ledger_notes SET status = false WHERE note_id = icompany_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--copy company
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND comp_id != icompany_id ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_purchase, ITEM.item_ename, ITEM.item_status
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(iinvoice_no) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--check has return
	THEN
		OPEN icursor FOR
		SELECT true FROM public.purchase_return WHERE pur_voucherno = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--hold purchase
	THEN
		IF EXISTS (SELECT 1 FROM public.inv_hold_list WHERE hld_id = ivoucher_no)
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.inv_hold_list(
			hld_date, hld_id, hld_comp_id, hld_party_name, hld_refno, hld_lines, hld_user, hld_counter, hld_data, hld_status, hld_reason, hld_voucher)
			VALUES (NOW(), default, icompany_id, itransport_name, iinvoice_no, iitems_count, ivehicle_no,
					icounter, idetailxml::json, true, 'suspended', 3);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--select held list
	THEN
		OPEN icursor FOR
		SELECT * FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)	--auto populate hold invoice
	THEN
		OPEN icursor FOR
		SELECT hld_id FROM public.inv_hold_list WHERE hld_voucher = 3 AND hld_counter = icounter AND hld_status = true ORDER BY hld_date ASC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)	--delete hold invoice
	THEN
		DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29)	--check is any stock modified
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.stocks WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND stock != stock_recd;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;


--fpurchase order
DROP FUNCTION public.fpurchase_order;

CREATE OR REPLACE FUNCTION public.fpurchase_order(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ipo_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipo_no character varying DEFAULT NULL::character varying,
	ipo_del_date date DEFAULT NULL::date,
	ipo_prepared integer DEFAULT NULL::integer,
	ipo_verified integer DEFAULT NULL::integer,
	ipo_authorised integer DEFAULT NULL::integer,
	isupplier_id integer DEFAULT NULL::integer,
	isup_contactperson character varying DEFAULT NULL::character varying,
	isup_contactno character varying DEFAULT NULL::character varying,
	isup_refno character varying DEFAULT NULL::character varying,
	iagent_id integer DEFAULT NULL::integer,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	isch_disc_amt numeric DEFAULT NULL::numeric,
	iaddl_disc_amt1 numeric DEFAULT NULL::numeric,
	iitem_tax_amt numeric DEFAULT NULL::numeric,
	icess_amt numeric DEFAULT NULL::numeric,
	ifreight_charge numeric DEFAULT NULL::numeric,
	iloading_charge numeric DEFAULT NULL::numeric,
	iunloading_charge numeric DEFAULT NULL::numeric,
	iother_charge numeric DEFAULT NULL::numeric,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	icash_disc_amt numeric DEFAULT NULL::numeric,
	iround_off numeric DEFAULT NULL::numeric,
	ipayable_amt numeric DEFAULT NULL::numeric,
	ishipping_terms character varying DEFAULT NULL::character varying,
	ihas_expiry boolean DEFAULT NULL::boolean,
	iexpiry_date date DEFAULT NULL::date,
	iexpiry_cd_perc numeric DEFAULT NULL::numeric,
	icredit_days integer DEFAULT NULL::integer,
	ipay_due_perc numeric DEFAULT NULL::numeric,
	iagent_comm_type character varying DEFAULT NULL::character varying,
	iagent_comm numeric DEFAULT NULL::numeric,
	iagent_comm_amt numeric DEFAULT NULL::numeric,
	iremarks character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	idetailxml character varying DEFAULT NULL::character varying,
	iclonedpo character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE voucherslno 	  BIGINT;
DECLARE poid         	  BIGINT;
DECLARE tempxml		   	  XML;

BEGIN

	IF (iflag = 1) --insert
	THEN
		IF (iclonedpo != '')
		THEN
			UPDATE purchase_orders 
				SET status = false, po_canceled = true, cancel_remarks =  'Transfered to Other Supplier'
				WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iclonedpo, ',')::int[]);
								 
			UPDATE purchase_order_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iclonedpo, ',')::int[]);
			UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ANY(string_to_array(iclonedpo, ',')::int[]);
		END IF;
	
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 11);
			ipo_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 11), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno,
				bill_date, bill_amount, bill_refno, ledger_code, voucher_status, sms, status, user_id, counter)
				VALUES(ipo_date, iacc_year, icompany_id, 11, voucherslno, ipo_date, ipo_no, ipo_date,
					   ipayable_amt, ipo_no, isupplier_id, true, false, true, iuser_id, icounter)
				RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM purchase_orders WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM purchase_order_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_ledger_notes WHERE voucher_no = ivoucher_no;
			UPDATE acc_voucher_header
				SET	voucher_date = ipo_date, bill_date = ipo_date, bill_amount = ipayable_amt,
					ledger_code = isupplier_id, user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 29 AND conf_value = 'Yes' AND iremarks != '')
		THEN
			INSERT INTO public.acc_ledger_notes(
				voucher_no, voucher_date, ledger_code, ledger_notes, user_id, counter, status)
				VALUES (ivoucher_no, ipo_date, isupplier_id, iremarks, iuser_id, icounter, true);
		END IF;		
				
		INSERT INTO public.purchase_orders(
			voucher_no, acc_year, company_id, po_date, po_no, po_del_date, po_prepared, supplier_id,
			sup_contactperson, sup_contactno, agent_id, items_count, del_items_count, bags_count, gross_amt,
			item_disc_amt, sch_disc_amt, addl_disc_amt1, item_tax_amt, cess_amt, freight_charge, loading_charge,
			unloading_charge, other_charge, cash_disc_perc, cash_disc_amt, round_off, payable_amt, remarks,
			print_count, status, user_id, counter)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipo_date, ipo_no, ipo_del_date, ipo_prepared, isupplier_id,
				isup_contactperson, isup_contactno, iagent_id, iitems_count, 0, ibags_count, igross_amt,
				iitem_disc_amt, isch_disc_amt, iaddl_disc_amt1, iitem_tax_amt, icess_amt, ifreight_charge,
				iloading_charge, iunloading_charge, iother_charge, icash_disc_perc, icash_disc_amt, iround_off,
				ipayable_amt, iremarks, 0, true, iuser_id, icounter) RETURNING po_id INTO poid;
		
		FOREACH tempxml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			INSERT INTO public.purchase_order_details(
				voucher_no, acc_year, po_id, item_slno, item_id, unit_id, item_weight, item_eancode,
				po_qty, free_qty, del_qty, item_rate, disc_perc, disc_amt, sch_disc_perc, sch_disc_amt, 
				addl_disc_amt1, cash_disc_perc, cash_disc_amt, gross_amt, tax_perc, tax_amt, cess_perc, 
				cess_unit, cess_amt, cost_price, remarks, item_amount, stock_qty, max_price, po_completed, status)
				VALUES (ivoucher_no, iacc_year, poid, ((xpath('//item_slno/text()', tempxml))[1]::text)::integer,						
						((xpath('//item_id/text()', tempxml))[1]::text)::integer, ((xpath('//unit_id/text()', tempxml))[1]::text)::integer, 
						((xpath('//item_weight/text()', tempxml))[1]::text)::numeric, (xpath('//item_eancode/text()', tempxml))[1]::text, 
						((xpath('//po_qty/text()', tempxml))[1]::text)::numeric, ((xpath('//free_qty/text()', tempxml))[1]::text)::numeric, 
						0, ((xpath('//item_rate/text()', tempxml))[1]::text)::numeric, ((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
						((xpath('//disc_amt/text()', tempxml))[1]::text)::numeric, ((xpath('//sch_disc_perc/text()', tempxml))[1]::text)::numeric,
						((xpath('//sch_disc_amt/text()', tempxml))[1]::text)::numeric, ((xpath('//addl_disc_amt1/text()', tempxml))[1]::text)::numeric,
						((xpath('//cash_disc_perc/text()', tempxml))[1]::text)::numeric, ((xpath('//cash_disc_amt/text()', tempxml))[1]::text)::numeric, 
						((xpath('//gross_amt/text()', tempxml))[1]::text)::numeric, ((xpath('//tax_perc/text()', tempxml))[1]::text)::numeric, 
						((xpath('//tax_amt/text()', tempxml))[1]::text)::numeric, ((xpath('//cess_perc/text()', tempxml))[1]::text)::numeric, 
						((xpath('//cess_unit/text()', tempxml))[1]::text)::numeric, ((xpath('//cess_amt/text()', tempxml))[1]::text)::numeric, 
						((xpath('//cost_price/text()', tempxml))[1]::text)::numeric, (xpath('//remarks/text()', tempxml))[1],
						((xpath('//item_amount/text()', tempxml))[1]::text)::numeric, 
						((xpath('//stock_qty/text()', tempxml))[1]::text)::numeric,
						((xpath('//max_price/text()', tempxml))[1]::text)::numeric, false, true);
		END LOOP;

		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ipo_no AS po_no;
		RETURN NEXT icursor;	
					
	ELSIF (iflag = 2)  --select po
	THEN
		OPEN icursor FOR		
		SELECT
			PO.*, SUP.sup_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = PO.po_prepared) AS emp_name,
			(SELECT agent_name FROM purchase_agents WHERE agent_id = PO.agent_id) AS agent_name
			FROM
				purchase_orders PO
				INNER JOIN suppliers SUP ON SUP.sup_id = PO.supplier_id
			WHERE
				PO.acc_year = iacc_year AND PO.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select po detail
	THEN 
		OPEN icursor FOR
		SELECT 
			POD.*, CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, 
			ITEM.item_com_code, UNIT.unit_desc, RATE.max_price, RATE.sales_pricea
			FROM
				purchase_order_details POD
				INNER JOIN item_master ITEM ON ITEM.item_id = POD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = POD.unit_id
				INNER JOIN item_unit_rates RATE ON RATE.item_id = POD.item_id AND RATE.unit_id = POD.unit_id
			WHERE
				POD.acc_year = iacc_year AND POD.voucher_no = ivoucher_no
			ORDER BY
				POD.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --cancel po
	THEN
		UPDATE purchase_orders 
			SET status = false, po_canceled = true, cancel_remarks = iremarks
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		UPDATE purchase_order_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		DELETE FROM acc_ledger_notes WHERE voucher_no = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
																		
	ELSIF (iflag = 5) --clone
	THEN
		OPEN icursor FOR
		SELECT 
			POD.*, (POD.po_qty - POD.del_qty) AS pending_qty,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UNIT.unit_desc, ITEM.item_com_code, RATE.max_price, RATE.sales_pricea
			FROM
				purchase_order_details POD
				INNER JOIN item_master ITEM ON ITEM.item_id = POD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = POD.unit_id
				INNER JOIN item_unit_rates RATE ON RATE.item_id = POD.item_id AND RATE.unit_id = POD.unit_id
			WHERE
				POD.acc_year = iacc_year AND POD.voucher_no = ANY(string_to_array(ipo_no, ',')::int[]) AND POD.status = true AND POD.po_completed = false
			ORDER BY
				POD.po_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_com_code, ITEM.item_tname, ITEM.item_ename, RATE.sales_pricea, RATE.max_price, RATE.unit_id, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate,
			TAX.cess_perc, TAX.cess_unit, PUR.item_rate, PUR.disc_perc, PUR.sch_disc_perc, ITEM.item_barcode, STOCK.stock
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND CASE WHEN iitems_count > 0 THEN RATE.unit_id = iitems_count ELSE RATE.unit_slno = 0 END
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				LEFT JOIN LATERAL(
					SELECT PD.item_rate, PD.disc_perc, PD.sch_disc_perc
						FROM public.purchase_details PD
							 INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
						WHERE PUR.company_id = icompany_id AND PD.item_id = RATE.item_id AND unit_id = RATE.unit_id AND PUR.status = true
						ORDER BY PUR.invoice_date DESC LIMIT 1
				) PUR ON TRUE
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND company_id = icompany_id
			) STOCK ON true
			WHERE
				ITEM.item_id = ibags_count;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--Select Barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND
				  lower(EAN.ean_code) = lower(ipo_no) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--delivery check
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.purchase_order_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true AND po_completed = false AND del_qty > 0;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--supplier detail
	THEN
		OPEN icursor FOR
		SELECT
			sup_id,
			CASE WHEN iregional = true THEN regional_name ELSE sup_name END AS sup_name,
			CASE WHEN iregional = true THEN regional_address1 ELSE sup_address1 END AS sup_address1,
			CASE WHEN iregional = true THEN regional_address2 ELSE sup_address2 END AS sup_address2
			FROM public.suppliers
			WHERE sup_id = isupplier_id;
		RETURN NEXT icursor;
	END IF;
	
END;
$BODY$;


--feinvoice system
DROP FUNCTION public.feinvoice_system;

CREATE OR REPLACE FUNCTION public.feinvoice_system(
	iflag integer,
	igsp_id integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ieinv_qrcode character varying DEFAULT NULL::character varying,
	ieinv_irn character varying DEFAULT NULL::character varying,
	ieinv_ackno character varying DEFAULT NULL::character varying,
	ieinv_ackdate timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iewb_no character varying DEFAULT NULL::character varying,
	iewb_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iewb_valid timestamp without time zone DEFAULT NULL::timestamp without time zone,
	itransit_type character varying DEFAULT NULL::character varying,
	iconsignment_status character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   xml;

BEGIN		
	IF (iflag = 1)	--gsp client detail
	THEN
		OPEN icursor FOR
		SELECT GSP.*, COMP.comp_gst_no
			FROM public.gsp_master GSP
				 INNER JOIN public.companys COMP ON COMP.comp_id = GSP.company_id
			WHERE GSP.company_id = icompany_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--update token validity
	THEN
		UPDATE public.gsp_master
			SET eauth_token = ieinv_ackno, eauth_token_validity = ieinv_ackdate
			WHERE company_id = icompany_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 3)	--einvoice enabled companys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true AND einvoice_applicable = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --invoice detail
	THEN
		OPEN icursor FOR
		SELECT SAL.*, COMP.comp_gst_no
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5)	--check einv preparation
	THEN
		OPEN icursor FOR
		SELECT SAL.*, GSP.gsp_route, COMP.comp_gst_no, COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_pin
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--check einv preparation item
	THEN
		OPEN icursor FOR
		SELECT ITM.item_ename, ITM.item_com_code, split_part(UNIT.unit_code,'-',1) AS unit_code
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
			WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--update irn detail
	THEN
		UPDATE public.sales_tranlog
			SET einv_qrcode = ieinv_qrcode, einv_irn = ieinv_irn, einv_ackno = ieinv_ackno,
				einv_ackdate = ieinv_ackdate
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
		UPDATE public.sales_tranlog
			SET ewb_no = iewb_no, ewb_date = iewb_date, ewb_valid = iewb_valid
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ewb_no is null;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 8)	--cancel IRN
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'Irn', SAL.einv_irn,
						'CnlRsn', ieinv_ackno,
						'CnlRem', iewb_no)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--save canceled IRN
	THEN
		UPDATE public.sales_tranlog SET einv_canceled=1, einv_canreason=ieinv_ackno, einv_candate=ieinv_ackdate WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--generate eway bill using IRN
	THEN
		UPDATE public.sales_tranlog
			SET ewb_vehno=ieinv_ackno, ewb_transid=ieinv_qrcode, ewb_transnam=ieinv_irn, ewb_distance=icompany_id
			WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
			
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'Irn', SAL.einv_irn,
						'Distance', SAL.ewb_distance,
						'TransMode', SAL.ewb_transmode::text,
						'TransId', SAL.ewb_transid,
						'TransName', CASE WHEN SAL.ewb_transnam = '' THEN NULL ELSE SAL.ewb_transnam END,
						'TransDocDt', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
						'TransDocNo', SAL.ewb_docno,
						'VehNo', SAL.ewb_vehno,
						'VehType', SAL.ewb_vehtype)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 11)	--save generated e-way bill	detail
	THEN
		UPDATE public.sales_tranlog
			SET ewb_no = iewb_no, ewb_date = iewb_date, ewb_valid = iewb_valid
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--cancel e-Way Bill
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'ewbNo', SAL.ewb_no::bigint,
						'cancelRsnCode', ieinv_ackno::integer,
						'cancelRmrk', iewb_no)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 13)	--save canceled e-Way Bill
	THEN
		UPDATE public.sales_tranlog SET ewb_canceled=1, ewb_canreason=ieinv_ackno, ewb_candate=ieinv_ackdate WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 14)	--generate sales e-Invoice JSON
	THEN			
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_agg(json_build_object('Version','1.1',
						'TranDtls', json_build_object (
										'TaxSch', 'GST',
										'SupTyp', 'B2B',
										'IgstOnIntra', SAL.igston_intra,
										'RegRev', SAL.reverse_charge,
										'EcmGstin', null),
						 'DocDtls', json_build_object (
							       		'Typ', CASE WHEN SAL.supply_type = 'I' THEN 'CRN' ELSE 'INV' END,
      									'No', SAL.bill_refno,
      									'Dt', to_char(SAL.sale_date, 'dd/MM/yyyy')),
						  'SellerDtls', json_build_object (
      									'Gstin', COMP.comp_gst_no,
      									'LglNm', COMP.comp_name,
      									'Addr1', COMP.comp_address1,
      									'Addr2', COMP.comp_address2,
      									'Loc', COMP.comp_address3,
      									'Pin', CASE WHEN COMP.comp_pin = '' THEN null ELSE COMP.comp_pin::int END,
      									'Stcd', COMP.state_code,
      									'Ph', null,
      									'Em', null),
						 'BuyerDtls', json_build_object (
      									'Gstin', SAL.cust_gstin,
      									'LglNm', SAL.cust_name,
      									'Addr1', SAL.cust_addr1,
      									'Addr2', SAL.cust_addr2,
      									'Loc', SAL.cust_loc,
      									'Pin', SAL.cust_pin,
      									'Pos', SAL.cust_stcd,
      									'Stcd', SAL.cust_stcd,
      									'Ph', null,
      									'Em', null),
						   'DispDtls', CASE WHEN SAL.ewb_tratype IN (1, 2) then null ELSE json_build_object (
							   			'Nm', SAL.dispatch_trdnm,
							   			'Addr1', SAL.dispatch_addr1,
							   			'Addr2', SAL.dispatch_addr2,
							   			'Loc', SAL.dispatch_loc,
							   			'Pin', CASE WHEN SAL.dispatch_pin = 0 THEN null ELSE SAL.dispatch_pin END,
							   			'Stcd', SAL.dispatch_stcd) END,
  							'ShipDtls', CASE WHEN SAL.ewb_tratype IN (1, 3) then null ELSE json_build_object (
    									'Gstin', SAL.ship_gstin,
    									'LglNm', SAL.ship_trdnm,
    									'TrdNm', SAL.ship_trdnm,
    									'Addr1', SAL.ship_addr1,
    									'Addr2', SAL.ship_addr2,
    									'Loc', SAL.ship_loc,
    									'Pin', CASE WHEN SAL.ship_pin = 0 THEN null ELSE SAL.ship_pin END,
    									'Stcd', SAL.ship_stcd) END,
						   'ValDtls', json_build_object (
      									'AssVal', ROUND(SAL.gross_value-SAL.discount,2),
      									'IgstVal', ROUND(SAL.igst_value,2),
      									'CgstVal', ROUND(SAL.cgst_value,2),
      									'SgstVal', ROUND(SAL.sgst_value,2),
      									'CesVal', ROUND(SAL.cess_value,2),
      									'StCesVal', ROUND(SAL.stcess_value,2),
      									'Discount', 0,
      									'OthChrg', ROUND(SAL.tcs_value + SAL.other_charge, 2),
      									'RndOffAmt', ROUND(SAL.round_off,2),
      									'TotInvVal', SAL.bill_value),
						   'RefDtls', json_build_object (
      									'InvRm', 'VKSOFTWARES'),
							
							'ItemList', (SELECT json_agg(item.param)
									FROM (SELECT json_build_object(
										'SlNo', SD.tax_row_slno::text,
                        				'PrdDesc', ITEM.item_ename,
                        				'IsServc', SD.tax_service_item,
                        				--'HsnCd', left(ITEM.item_com_code,4),
										'HsnCd', ITEM.item_com_code,
					 					'Qty', ROUND(SD.tax_item_qty,3),
										'FreeQty', 0,
					 					'Unit', split_part(UNIT.unit_code,'-',1),
					 					'UnitPrice', ROUND(SD.tax_item_rate,3),
					 					--'TotAmt', ROUND(SUM(SD.item_qty) * SD.rate_btax,2),
					 					--'Discount', ROUND(SD.item_discount+SD.sch_disc_amt+SD.bill_schm_amt+SD.cash_disc_amt, 2),										
					 					'TotAmt', ROUND(SD.tax_taxable_val,2),
					 					'Discount', 0,
										'PreTaxVal', 0,
										'AssAmt', ROUND(SD.tax_taxable_val, 2),
										'GstRt', ROUND(SD.tax_rate, 3),
										'IgstAmt', ROUND(SD.tax_igst_val,2),
										'CgstAmt', ROUND(SD.tax_cgst_val,2),
										'SgstAmt', ROUND(SD.tax_sgst_val,2),
										'CesRt', ROUND(SD.tax_cess_rate, 2),
										'CesAmt', ROUND(SD.tax_cess_val, 2),
										'CesNonAdvlAmt', 0,
										'StateCesRt', 0,
										'StateCesAmt', 0,
										'StateCesNonAdvlAmt', 0,
										'OthChrg', 0,
										'TotItemVal', SD.tax_item_val) AS param
									FROM
										public.voucher_taxlog SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.tax_item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.tax_unit_id
									WHERE
										SD.tax_acc_year = iacc_year AND SD.tax_vch_no = SAL.voucher_no AND SD.tax_status = true
									ORDER BY SD.tax_row_slno) item),
							'EwbDtls', CASE WHEN (SAL.ewb_vehno is not null and SAL.ewb_no is not null) THEN json_build_object (
      									'Transid', SAL.ewb_transid,
      									'Transname', SAL.ewb_transnam,
      									'Distance', SAL.ewb_distance,
      									'Transdocno', SAL.ewb_docno,
      									'TransdocDt', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
      									'Vehno', SAL.ewb_vehno,
      									'Vehtype', SAL.ewb_vehtype,
      									'TransMode', SAL.ewb_transmode::text) END)
				)) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true
		GROUP BY
			SAL.company_id, COMP.comp_gst_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 15)	--select only eway bill ompanys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true AND eway_applicable = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	-- eway bill generation
	THEN
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
					'supplyType', SAL.supply_type,
					'subSupplyType', SAL.subsupply_type::text,
					'subSupplyDesc', '',
					'docType', SAL.doc_type,
					'docNo', SAL.bill_refno,
					'docDate', to_char(SAL.sale_date, 'dd/MM/yyyy'),
				
					'fromGstin', CASE WHEN SAL.supply_type = 'O' THEN COMP.comp_gst_no ELSE (CASE WHEN SAL.cust_gsttype = 'UnRegistered' THEN 'URP' ELSE SAL.cust_gstin END) END,
					'fromTrdName', CASE WHEN SAL.supply_type = 'O' THEN COMP.comp_name ELSE SAL.cust_name END,
					'fromAddr1', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_addr1, COMP.comp_address1) ELSE coalesce(SAL.dispatch_addr1, SAL.cust_addr1) END,
					'fromAddr2', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_addr2, COMP.comp_address2) ELSE coalesce(SAL.dispatch_addr2, SAL.cust_addr2) END,
					'fromPlace', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_loc, COMP.comp_address3) ELSE coalesce(SAL.dispatch_loc, SAL.cust_loc) END,
					'fromPincode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_pin::text, COMP.comp_pin)::int ELSE coalesce(SAL.dispatch_pin, SAL.cust_pin) END,
					'fromStateCode', CASE WHEN SAL.supply_type = 'O' THEN COMP.state_code::int ELSE SAL.cust_stcd::int END,
					'actFromStateCode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_stcd, COMP.state_code)::int ELSE coalesce(SAL.dispatch_stcd, SAL.cust_stcd)::int END,
				
					'toGstin', CASE WHEN SAL.supply_type = 'O' THEN (CASE WHEN SAL.cust_gsttype = 'UnRegistered' THEN 'URP' ELSE SAL.cust_gstin END) ELSE COMP.comp_gst_no END,
					'toTrdName', CASE WHEN SAL.supply_type = 'O' THEN SAL.cust_name ELSE COMP.comp_name END,
					'toAddr1', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_addr1, SAL.cust_addr1) ELSE coalesce(SAL.ship_addr1, COMP.comp_address1) END,
					'toAddr2', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_addr2, SAL.cust_addr2) ELSE coalesce(SAL.ship_addr2, COMP.comp_address2) END,
					'toPlace', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_loc, SAL.cust_loc) ELSE coalesce(SAL.ship_loc, COMP.comp_address3) END,
					'toPincode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_pin, SAL.cust_pin) ELSE coalesce(SAL.ship_pin::text, COMP.comp_pin)::int END,
					'toStateCode', CASE WHEN SAL.supply_type = 'O' THEN SAL.cust_stcd::int ELSE COMP.state_code::int END,
					'actToStateCode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_stcd, SAL.cust_stcd)::int ELSE coalesce(SAL.ship_stcd, COMP.state_code)::int END,
				
					'totalValue', ROUND(SAL.gross_value,2),
					'cgstValue', ROUND(SAL.cgst_value,2),
					'sgstValue', ROUND(SAL.sgst_value,2),
					'igstValue', ROUND(SAL.igst_value,2),
					'cessValue', ROUND(SAL.cess_value,2),
					--'TotNonAdvolVal', 0,
					--'OthValue', 0,
					'otherValue', 0,
					'totInvValue', SAL.bill_value,
				
					'transactionType', SAL.ewb_tratype,
					'dispatchFromGSTIN', SAL.dispatch_gstin,
					'dispatchFromTradeName', SAL.dispatch_trdnm,
					'shipToGSTIN', SAL.ship_gstin,
					'shipToTradeName', SAL.ship_trdnm,
				
					'transMode', SAL.ewb_transmode::text,
					'transDistance', SAL.ewb_distance::text,
					'transporterName', SAL.ewb_transnam,
					'transporterId', SAL.ewb_transid,
					'transDocNo', SAL.ewb_docno,
					'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
					'vehicleNo', SAL.ewb_vehno,
					'vehicleType', SAL.ewb_vehtype,
					--'mainHsnCode', '',
					'itemList', (SELECT json_agg(item.param) FROM (
									SELECT json_build_object(
										'itemNo', SD.tax_row_slno,
                    			    	'productName', ITEM.item_ename,
                        				'productDesc', ITEM.item_ename,
                        				--'hsnCode', left(ITEM.item_com_code,4),
										'hsnCode', ITEM.item_com_code,
					 					'quantity', ROUND(SD.tax_item_qty,3),
										'qtyUnit', split_part(UNIT.unit_code,'-',1),
					 					'taxableAmount', ROUND(SD.tax_taxable_val,2),
					 					'sgstRate', ROUND(SD.tax_sgst_rate,2),
					 					'cgstRate', ROUND(SD.tax_cgst_rate,2),
					 					'igstRate', ROUND(SD.tax_igst_rate,2),
										'cessRate', ROUND(SD.tax_cess_rate,2),
										'cessNonAdvol', 0) AS param
									FROM
										public.voucher_taxlog SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.tax_item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.tax_unit_id
									WHERE
										SD.tax_acc_year = iacc_year AND SD.tax_vch_no = SAL.voucher_no AND SD.tax_status = true
									ORDER BY
										SD.tax_row_slno) item
						) ) ) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--part b updation
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'ewbNo', SAL.ewb_no::bigint,
						'vehicleNo', ieinv_qrcode,
						'fromPlace', COMP.comp_address3,
						'fromState', COMP.state_code::int,
						'reasonCode', ieinv_irn,
						'reasonRem', ieinv_ackno,
						'transDocNo', SAL.ewb_docno,
						'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
						'transMode', SAL.ewb_transmode::text,
						'vehicleType', SAL.ewb_vehtype)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--save part b
	THEN
		UPDATE public.sales_tranlog SET ewb_vehno = ieinv_ackno WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--extension
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
				'ewbNo', SAL.ewb_no::bigint,
 				'vehicleNo', SAL.ewb_vehno,		
 				'fromPlace', iewb_no,
 				'fromState', ieinv_qrcode::int,
 				'remainingDistance', icompany_id,
 				'transDocNo', SAL.ewb_docno,
 				'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
 				'transMode', SAL.ewb_transmode::text,
 				'extnRsnCode', igsp_id,
 				'extnRemarks', ieinv_ackno,
 				'fromPincode', ieinv_irn::int,
 				'consignmentStatus', iconsignment_status,
 				--'transitType', itransit_type,
 				'addressLine1', null,
 				'addressLine2', null,
 				'addressLine3', null)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--update eway detail
	THEN
		ixml = XMLPARSE(CONTENT ieinv_irn);
		
		UPDATE public.sales_tranlog
			SET ewb_vehno = (xpath('//ewb_vehno/text()', ixml))[1]::text,
				ewb_transmode = ((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer,
				ewb_transid = (xpath('//ewb_transid/text()', ixml))[1]::text,
				ewb_transnam = (xpath('//ewb_transnam/text()', ixml))[1]::text,
				ewb_distance = ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
				ewb_docno = (xpath('//ewb_docno/text()', ixml))[1]::text,
				ewb_docdate = ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
				ewb_vehtype = (xpath('//ewb_vehtype/text()', ixml))[1]::text,
				ewb_tratype = ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
				ship_trdnm = (xpath('//ship_trdnm/text()', ixml))[1]::text,
				ship_addr1 = (xpath('//ship_addr1/text()', ixml))[1]::text,
				ship_addr2 = (xpath('//ship_addr2/text()', ixml))[1]::text,
				ship_addr3 = (xpath('//ship_addr3/text()', ixml))[1]::text,
				ship_loc = (xpath('//ship_loc/text()', ixml))[1]::text,
				ship_pin = ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
				ship_stcd = (xpath('//ship_stcd/text()', ixml))[1]::text,
				ship_gstin = (xpath('//ship_gstin/text()', ixml))[1]::text,
				dispatch_trdnm = (xpath('//dispatch_trdnm/text()', ixml))[1]::text,
				dispatch_addr1 = (xpath('//dispatch_addr1/text()', ixml))[1]::text,
				dispatch_addr2 = (xpath('//dispatch_addr2/text()', ixml))[1]::text,
				dispatch_addr3 = (xpath('//dispatch_addr3/text()', ixml))[1]::text,
				dispatch_loc = (xpath('//dispatch_loc/text()', ixml))[1]::text,
				dispatch_pin = ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
				dispatch_stcd = (xpath('//dispatch_stcd/text()', ixml))[1]::text,
				ship_stnam = (xpath('//ship_stnam/text()', ixml))[1]::text,
				dispatch_stnam = (xpath('//dispatch_stnam/text()', ixml))[1]::text
		WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--is valid to gen einvoice
	THEN
		OPEN icursor FOR
		SELECT GSP.gsp_route, CASE WHEN (cust_gsttype = 'Regular' AND (cgst_value > 0 OR igst_value > 0) AND
				  COMP.einvoice_applicable = true AND sale_date::date >= COMP.einvoice_date) THEN true ELSE false END AS einv_apl
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 22)	--is valid to gen eway bill
	THEN
		OPEN icursor FOR
		SELECT GSP.gsp_route, CASE WHEN (COMP.eway_applicable = true AND sale_date::date >= COMP.eway_date) THEN true ELSE false END AS eway_apl
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;


--ffiscal_year
DROP FUNCTION public.ffiscal_year;

CREATE OR REPLACE FUNCTION public.ffiscal_year(
	iflag integer,
	icomp_id integer DEFAULT NULL::integer,
	iprev_year character varying DEFAULT NULL::character varying,
	inew_year character varying DEFAULT NULL::character varying,
	ibegin_date date DEFAULT NULL::date,
	iend_date date DEFAULT NULL::date,
	iuser_id integer DEFAULT NULL::integer,
	icarry_lgrbal boolean DEFAULT NULL::boolean,
	icarry_itmbal boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor      refcursor DEFAULT 'cursor';
DECLARE ipart_txt    VARCHAR;
DECLARE iyear_id     BIGINT;
DECLARE temprow      RECORD;
DECLARE islno        INTEGER;
DECLARE ivoucher_no  BIGINT;
DECLARE cheque_vch   BIGINT[];
DECLARE tmpchq_vch   BIGINT[];

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.fiscal_years WHERE year_name = inew_year)
		THEN
			ipart_txt := replace(inew_year,'-','_');
			EXECUTE format(E'CREATE TABLE acc_cheque_details_%s PARTITION OF public.acc_cheque_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE acc_pendings_%s PARTITION OF public.acc_pendings FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE acc_tender_detail_%s PARTITION OF public.acc_tender_detail FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE acc_voucher_detail_%s PARTITION OF public.acc_voucher_detail FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE acc_voucher_header_%s PARTITION OF public.acc_voucher_header FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE acc_vouchers_%s PARTITION OF public.acc_vouchers FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'CREATE TABLE delivery_%s PARTITION OF public.delivery FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE gate_inward_%s PARTITION OF public.gate_inward FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE gate_inward_dtl_%s PARTITION OF public.gate_inward_dtl FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE gate_inward_postings_%s PARTITION OF public.gate_inward_postings FOR VALUES IN (''%s'')', ipart_txt, inew_year);			
			EXECUTE format(E'CREATE TABLE opening_stock_%s PARTITION OF public.opening_stock FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE physical_stock_%s PARTITION OF public.physical_stock FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'CREATE TABLE production_%s PARTITION OF public.production FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE production_consumption_%s PARTITION OF public.production_consumption FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE purchase_details_%s PARTITION OF public.purchase_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE purchase_order_details_%s PARTITION OF public.purchase_order_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE purchase_orders_%s PARTITION OF public.purchase_orders FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE purchase_return_%s PARTITION OF public.purchase_return FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE purchase_return_details_%s PARTITION OF public.purchase_return_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);			
			EXECUTE format(E'CREATE TABLE purchases_%s PARTITION OF public.purchases FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'CREATE TABLE quotations_%s PARTITION OF public.quotations FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE quote_details_%s PARTITION OF public.quote_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);			
			EXECUTE format(E'CREATE TABLE sale_details_%s PARTITION OF public.sale_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE sale_return_details_%s PARTITION OF public.sale_return_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);		
			EXECUTE format(E'CREATE TABLE sales_%s PARTITION OF public.sales FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE sales_dispatch_%s PARTITION OF public.sales FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE sales_dispatch_bills_%s PARTITION OF public.sales_dispatch_bills FOR VALUES IN (''%s'')', ipart_txt, inew_year);			
			EXECUTE format(E'CREATE TABLE sales_order_details_%s PARTITION OF public.sales_order_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE sales_orders_%s PARTITION OF public.sales_orders FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'CREATE TABLE sales_return_%s PARTITION OF public.sales_return FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE sales_tranlog_%s PARTITION OF public.sales_tranlog FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE split_stock_%s PARTITION OF public.split_stock FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE stock_transfer_%s PARTITION OF public.stock_transfer FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE stock_transfer_details_%s PARTITION OF public.stock_transfer_details FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE stocks_%s PARTITION OF public.stocks FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE voucher_taxdtl_%s PARTITION OF public.voucher_taxdtl FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'CREATE TABLE voucher_taxlog_%s PARTITION OF public.voucher_taxlog FOR VALUES IN (''%s'')', ipart_txt, inew_year);
		END IF;
	
		IF NOT EXISTS (SELECT 1 FROM public.fiscal_years WHERE year_name = inew_year AND comp_id = icomp_id)
		THEN
			iyear_id := (SELECT coalesce(max(year_id), 0)+1 FROM public.fiscal_years);			
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id)
				VALUES (iyear_id, inew_year, ibegin_date, iend_date, icomp_id);
		ELSE
			SELECT voucher_no, cheques INTO ivoucher_no, cheque_vch FROM public.fiscal_years WHERE year_name = inew_year AND comp_id = icomp_id;
			DELETE FROM public.acc_pendings WHERE acc_year = inew_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = inew_year AND voucher_no = ivoucher_no;
			UPDATE public.acc_voucher_header SET remarks = CONCAT(remarks,NOW()::text) WHERE acc_year = inew_year AND trans_id = ivoucher_no;
			
			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = inew_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = inew_year AND stocks.stock_id = SAL.stock_id;
				
			--DELETE FROM public.stocks WHERE acc_year = inew_year AND voucher_no = ivoucher_no AND stock = 0;
			DELETE FROM public.delivery WHERE acc_year = inew_year AND voucher_no = ivoucher_no;
			--DELETE FROM public.acc_voucher_header WHERE acc_year = inew_year AND trans_id = ivoucher_no;
			
 			DELETE FROM public.acc_cheque_details WHERE acc_year = inew_year AND voucher_no = ANY(cheque_vch);
 			DELETE FROM public.acc_vouchers WHERE acc_year = inew_year AND voucher_no = ANY(cheque_vch);
 			DELETE FROM public.acc_pendings WHERE acc_year = inew_year AND voucher_no = ANY(cheque_vch);
 			DELETE FROM public.acc_voucher_detail WHERE acc_year = inew_year AND voucher_no = ANY(cheque_vch);
			DELETE FROM public.acc_voucher_header WHERE acc_year = inew_year AND trans_id = ANY(cheque_vch);
			cheque_vch = null;
		END IF;
		
		INSERT INTO public.acc_voucher_header(
			trans_date, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date, bill_refno,
			remarks, voucher_status, status, user_id)
			VALUES (ibegin_date, inew_year, icomp_id, 0, ibegin_date, CONCAT('Opn-',ivoucher_no::text), ibegin_date, 'Opn',
					'Auto Synced Data', false, true, iuser_id)
					RETURNING trans_id INTO ivoucher_no;
		
		islno := 1;
		
		FOR temprow IN
        	SELECT * FROM public.sales_orders WHERE acc_year = iprev_year AND company_id = icomp_id AND status = true AND so_completed = false ORDER BY voucher_no
		LOOP
			UPDATE public.sales_orders
				SET acc_year = inew_year, so_no = islno, so_refno = concat('SO/', islno)
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.sales_order_details
				SET acc_year = inew_year
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.acc_voucher_header
				SET acc_year = inew_year, voucher_slno = islno
				WHERE acc_year = iprev_year AND trans_id = temprow.voucher_no;
			islno := islno+1;
		END LOOP;
		
		islno := 1;
		
		FOR temprow IN
        	SELECT * FROM public.purchase_orders WHERE acc_year = iprev_year AND company_id = icomp_id AND po_completed = false ORDER BY voucher_no
		LOOP
			UPDATE public.purchase_orders
				SET acc_year = inew_year, po_no = concat('PO/', islno)
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.purchase_order_details
				SET acc_year = inew_year
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.acc_voucher_header
				SET acc_year = inew_year, voucher_slno = islno
				WHERE acc_year = iprev_year AND trans_id = temprow.voucher_no;
			islno := islno+1;
		END LOOP;
		
		islno := 1;
		
		FOR temprow IN
        	SELECT * FROM public.quotations WHERE acc_year = iprev_year AND company_id = icomp_id AND quote_completed = false ORDER BY voucher_no
		LOOP
			UPDATE public.quotations
				SET acc_year = inew_year, quote_no = islno, quote_refno = concat('Quote/', islno)
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.quote_details
				SET acc_year = inew_year
				WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
			UPDATE public.acc_voucher_header
				SET acc_year = inew_year, voucher_slno = islno
				WHERE acc_year = iprev_year AND trans_id = temprow.voucher_no;
			islno := islno+1;
		END LOOP;
			
		tmpchq_vch:= array_append(tmpchq_vch, -2::bigint);
		IF (icarry_lgrbal = true)
		THEN
			FOR temprow IN
        		SELECT voucher_no FROM public.acc_cheque_details WHERE acc_year = iprev_year AND company_id = icomp_id AND cheque_status IN ('Received', 'Deposited', 'Bounced', 'Issued') ORDER BY voucher_no
			LOOP
				INSERT INTO public.acc_voucher_header(
					trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
					voucher_refno, bill_date, bill_amount, bill_refno, user_refno, ledger_code, opp_ledger_code,
					remarks, employee_id, voucher_status, sms, print_count, status, user_id, counter, session_id)
					(SELECT ibegin_date, inew_year, company_id, voucher_code, voucher_no, voucher_slno,
					 		voucher_date, CONCAT('Opn-',voucher_refno), ibegin_date, bill_amount, bill_refno, user_refno,
					 		ledger_code, opp_ledger_code, remarks, employee_id, voucher_status, sms, print_count,
					 		status, user_id, counter, session_id
						FROM public.acc_voucher_header
					 	WHERE acc_year = iprev_year AND trans_id = temprow.voucher_no) RETURNING trans_id INTO iyear_id;
						
				cheque_vch:= array_append(cheque_vch, iyear_id);
				tmpchq_vch:= array_append(tmpchq_vch, temprow.voucher_no);
	
				INSERT INTO public.acc_cheque_details(
					acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code, cheque_printname, cheque_no, cheque_date, deposit_date, cleared_date, cheque_status, cheque_printed, remarks, status, cheque_amount, voucher_code, cheque_accpayable, session_id)
					(SELECT inew_year, company_id, iyear_id, ibegin_date, voucher_refno, ledger_code, opp_ledger_code,
					 		cheque_printname, cheque_no, cheque_date, deposit_date, cleared_date, cheque_status, cheque_printed,
					 		remarks, status, cheque_amount, voucher_code, cheque_accpayable, session_id
						FROM public.acc_cheque_details
						WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no);
						
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date, bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr, voucher_disc, remarks, ft_remarks, status, session_id, user_id)
					(SELECT iyear_id, inew_year, company_id, voucher_code, ibegin_date, voucher_refno, ibegin_date, bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr, voucher_disc, remarks, ft_remarks, status, session_id, user_id FROM public.acc_vouchers WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no);
					
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno, session_id, narration)
					(SELECT iyear_id, inew_year, company_id, voucher_code, ibegin_date, voucher_refno, user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno, session_id, narration FROM public.acc_pendings WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no);
					
				INSERT INTO public.acc_voucher_detail(
					acc_year, company_id, voucher_no, voucher_date, voucher_refno, payment_mode, voucher_amount, advance_amount, ledger_code, opp_ledger_code, bank_commision, cheque_no, cheque_date, cheque_printname, remarks, user_id, status, user_refno, employee_id, voucher_code, cheque_accpayable, session_id, bank_refno, party_bank, party_accno, party_bankifsc, tds_amount, adjust_mode)
					(SELECT inew_year, company_id, iyear_id, ibegin_date, voucher_refno, payment_mode, voucher_amount, advance_amount, ledger_code, opp_ledger_code, bank_commision, cheque_no, cheque_date, cheque_printname, remarks, user_id, status, user_refno, employee_id, voucher_code, cheque_accpayable, session_id, bank_refno, party_bank, party_accno, party_bankifsc, tds_amount, adjust_mode FROM public.acc_voucher_detail WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no);
					
					
	
-- 				UPDATE public.acc_cheque_details SET acc_year = inew_year WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
-- 				UPDATE public.acc_vouchers SET acc_year = inew_year WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
-- 				UPDATE public.acc_pendings SET acc_year = inew_year WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
-- 				UPDATE public.acc_voucher_detail SET acc_year = inew_year WHERE acc_year = iprev_year AND voucher_no = temprow.voucher_no;
-- 				UPDATE public.acc_voucher_header SET acc_year = inew_year WHERE acc_year = iprev_year AND trans_id = temprow.voucher_no;
			END LOOP;
			
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno, trans_type,
				on_acc_no, paid_flag, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date, bill_amount, 
				payable, status)
				SELECT
					ivoucher_no, inew_year, INV.company_id, 0, ibegin_date, INV.voucher_refno, INV.user_refno, INV.trans_type, 0, 
					INV.paid_flag, CASE WHEN INV.payable > 0 THEN 'Cr' ELSE 'Dr' END, INV.origin_voucher, INV.ledger_code, INV.bill_date, 
					INV.bill_refno, INV.due_date, INV.bill_amount, INV.payable, INV.status
					FROM (
						SELECT ACC.company_id, ACC.voucher_refno, ACC.user_refno, ACC.trans_type, 0,
								ACC.paid_flag, ACC.origin_voucher, ACC.ledger_code, ACC.bill_date, 
								ACC.bill_refno, ACC.due_date, ACC.bill_amount, 
								SUM(ACC.payable + ACC.volume_disc) AS payable, ACC.status
							FROM public.acc_pendings ACC				
							WHERE ACC.acc_year = iprev_year AND ACC.company_id = icomp_id AND NOT (voucher_no = ANY(tmpchq_vch))
							GROUP BY
								ACC.company_id, ACC.voucher_refno, ACC.user_refno, ACC.paid_flag, ACC.trans_type, 
								ACC.origin_voucher, ACC.ledger_code, ACC.bill_date, 		
								ACC.bill_refno, ACC.due_date, ACC.bill_amount, ACC.status) AS INV
					WHERE INV.payable != 0 
					ORDER BY INV.bill_date, INV.origin_voucher;
		
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date, 
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr, 
				voucher_disc, status)
				SELECT 
					ivoucher_no, inew_year, icomp_id, 0, ibegin_date, 'Opn', ibegin_date, 'Opn', 1, 
					CASE WHEN LEDG.amount > 0 THEN 'Dr' ELSE 'Cr' END, LEDG.ledger_code, 100144,
					CASE WHEN LEDG.amount > 0 THEN LEDG.amount ELSE -LEDG.amount END, 'Y', 0, true
					FROM (
						SELECT ledger_code, SUM(CASE WHEN voucher_crdr = 'Cr' THEN -amount ELSE (amount) END) AS amount 	 
						FROM public.acc_vouchers
						WHERE acc_year = iprev_year AND company_id = icomp_id AND NOT (voucher_no = ANY(tmpchq_vch))
						GROUP BY ledger_code) AS LEDG
				WHERE LEDG.amount != 0
				ORDER BY LEDG.ledger_code;
		END IF;	
			
		IF (icarry_itmbal = true)
		THEN
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, voucher_refno, godown_id, item_id, unit_id, stock, 
				cost_price, sales_pricea, max_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date)
				(SELECT ivoucher_no, inew_year, ibegin_date, icomp_id, 'Opn', godown_id, item_id, unit_id, sum(stock) AS stock,
	 					SUM(stock*cost_price) AS cost_price, sales_pricea, max_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date
	 				FROM public.stocks
	 				WHERE acc_year = iprev_year AND company_id = icomp_id
	 				GROUP BY item_id, unit_id, godown_id, sales_pricea, max_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date
				 	HAVING SUM(stock) != 0
	 				ORDER BY item_id);
			UPDATE public.stocks SET cost_price = (cost_price/stock)::decimal(25,2) WHERE acc_year = inew_year AND voucher_no = ivoucher_no;
				
			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, company_id, voucher_code, voucher_refno, bill_refno, stock_id, godown_id, 
				item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, sale_price_wot, batch_no, bill_date)
				(SELECT ivoucher_no, inew_year, stock_date, company_id, 0, voucher_refno, voucher_refno, stock_id, godown_id, 
	 					item_id, unit_id, stock, cost_price, sales_pricea, pur_price_wot, sale_price_wot, batch_no, stock_date 
	 				FROM public.stocks
	 				WHERE acc_year = inew_year AND company_id = icomp_id AND voucher_no = ivoucher_no
	 				ORDER BY stock_id);
		END IF;
		
		UPDATE public.fiscal_years SET voucher_no = ivoucher_no, cheques = cheque_vch WHERE comp_id = icomp_id AND year_name = inew_year;
 
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, array_to_string(cheque_vch,',') AS chq_vouchers;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select fiscal years
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.fiscal_years ORDER BY year_id DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select companys
	THEN 
		OPEN icursor FOR
		SELECT comp_id, comp_name, stylesheet_id
			FROM public.companys
			WHERE comp_id != 0 AND
				is_active = true AND CASE WHEN icarry_lgrbal = true THEN is_active = true ELSE nrm_user_apl IN (true, null) END
			ORDER BY (comp_default = true) DESC, comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --select stylesheet
	THEN
		OPEN icursor FOR
		SELECT * FROM public.style_sheets WHERE style_id = inew_year::int;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)
	THEN
		OPEN icursor FOR
		SELECT * FROM public.fiscal_years WHERE year_name = iprev_year;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--company fiscal years
	THEN
		OPEN icursor FOR
		SELECT * FROM public.fiscal_years WHERE comp_id = icomp_id ORDER BY year_id DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select data diff
	THEN
		OPEN icursor FOR
		SELECT * FROM
			(SELECT LGR.ledger_code, LGR.ledger_ename, LGR.bill_balance, coalesce(L1BAL.ledger_amount,0) AS col1, coalesce(B1BAL.bill_amount,0) AS col2, coalesce(L2BAL.ledger_amount,0) AS col3, coalesce(B2BAL.bill_amount,0) AS col4
				FROM public.acc_ledgers LGR
			 		 INNER JOIN public.acc_groups AG ON AG.group_id = LGR.acc_group
		 	 		 LEFT JOIN LATERAL(
						SELECT SUM(CASE WHEN AG.group_type = voucher_crdr THEN amount ELSE -amount END)::decimal(15,2) AS ledger_amount
							FROM public.acc_vouchers
							WHERE acc_year = iprev_year AND company_id = icomp_id AND ledger_code = LGR.ledger_code
							GROUP BY ledger_code
		 			 ) L1BAL ON true
		 			 LEFT JOIN LATERAL(
						SELECT ledger_code, SUM(CASE WHEN AG.group_type = 'Cr' AND trans_type = 'R' THEN -payable
													  WHEN AG.group_type = 'Dr' AND trans_type = 'P' THEN -payable ELSE (payable + volume_disc)END)::decimal(15,2) AS bill_amount
							FROM public.acc_pendings
							WHERE acc_year = iprev_year AND company_id = icomp_id AND ledger_code = LGR.ledger_code
							GROUP BY ledger_code
		 			 ) B1BAL ON true
		 			 LEFT JOIN LATERAL(
						SELECT SUM(CASE WHEN AG.group_type = voucher_crdr THEN amount ELSE -amount END)::decimal(15,2) AS ledger_amount
							FROM public.acc_vouchers
							WHERE acc_year = inew_year AND company_id = icomp_id AND ledger_code = LGR.ledger_code --AND voucher_no = iuser_id
							GROUP BY ledger_code
		 			 ) L2BAL ON true
		 			 LEFT JOIN LATERAL(
					 	SELECT ledger_code, SUM(CASE WHEN AG.group_type = 'Cr' AND trans_type = 'R' THEN -payable
													  WHEN AG.group_type = 'Dr' AND trans_type = 'P' THEN -payable ELSE (payable + volume_disc)END)::decimal(15,2) AS bill_amount
							FROM public.acc_pendings
							WHERE acc_year = inew_year AND company_id = icomp_id AND ledger_code = LGR.ledger_code --AND voucher_no = iuser_id
							GROUP BY ledger_code
		 			 ) B2BAL ON true
		ORDER BY LGR.ledger_code) ABC
		WHERE col1 != col3 OR col2 != col4;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--detach partion
	THEN
		--IF NOT EXISTS (SELECT 1 FROM public.fiscal_years WHERE year_name = inew_year)
		--THEN
			ipart_txt := replace(inew_year,'-','_');
			EXECUTE format(E'ALTER TABLE public.acc_cheque_details DETACH PARTITION acc_cheque_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.acc_pendings DETACH PARTITION acc_pendings_%s', ipart_txt);			
			EXECUTE format(E'ALTER TABLE public.acc_tender_detail DETACH PARTITION acc_tender_detail_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.acc_voucher_detail DETACH PARTITION acc_voucher_detail_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.acc_voucher_header DETACH PARTITION acc_voucher_header_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.acc_vouchers DETACH PARTITION acc_vouchers_%s', ipart_txt);
			
			EXECUTE format(E'ALTER TABLE public.delivery DETACH PARTITION delivery_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.gate_inward DETACH PARTITION gate_inward_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.gate_inward_dtl DETACH PARTITION gate_inward_dtl_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.gate_inward_postings DETACH PARTITION gate_inward_postings_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.opening_stock DETACH PARTITION opening_stock_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.physical_stock DETACH PARTITION physical_stock_%s', ipart_txt);
			
			EXECUTE format(E'ALTER TABLE public.production DETACH PARTITION production_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.production_consumption DETACH PARTITION production_consumption_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchase_details DETACH PARTITION purchase_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchase_order_details DETACH PARTITION purchase_order_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchase_orders DETACH PARTITION purchase_orders_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchase_return DETACH PARTITION purchase_return_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchase_return_details DETACH PARTITION purchase_return_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.purchases DETACH PARTITION purchases_%s', ipart_txt);
			
			EXECUTE format(E'ALTER TABLE public.quotations DETACH PARTITION quotations_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.quote_details DETACH PARTITION quote_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sale_details DETACH PARTITION sale_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sale_return_details DETACH PARTITION sale_return_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales DETACH PARTITION sales_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales_dispatch DETACH PARTITION sales_dispatch_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales_dispatch_bills DETACH PARTITION sales_dispatch_bills_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales_order_details DETACH PARTITION sales_order_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales_orders DETACH PARTITION sales_orders_%s', ipart_txt);
			
			EXECUTE format(E'ALTER TABLE public.sales_return DETACH PARTITION sales_return_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.sales_tranlog DETACH PARTITION sales_tranlog_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.split_stock DETACH PARTITION split_stock_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.stock_transfer DETACH PARTITION stock_transfer_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.stock_transfer_details DETACH PARTITION stock_transfer_details_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.stocks DETACH PARTITION stocks_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.voucher_taxdtl DETACH PARTITION voucher_taxdtl_%s', ipart_txt);
			EXECUTE format(E'ALTER TABLE public.voucher_taxlog DETACH PARTITION voucher_taxlog_%s', ipart_txt);			
		--END IF;
		UPDATE public.fiscal_years SET detached = true WHERE year_name = inew_year;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--attach partition
	THEN
		--IF NOT EXISTS (SELECT 1 FROM public.fiscal_years WHERE year_name = inew_year)
		--THEN
			ipart_txt := replace(inew_year,'-','_');
			
			EXECUTE format(E'ALTER TABLE public.acc_cheque_details ATTACH PARTITION acc_cheque_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.acc_pendings ATTACH PARTITION acc_pendings_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.acc_tender_detail ATTACH PARTITION acc_tender_detail_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.acc_voucher_detail ATTACH PARTITION acc_voucher_detail_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.acc_voucher_header ATTACH PARTITION acc_voucher_header_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.acc_vouchers ATTACH PARTITION acc_vouchers_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'ALTER TABLE public.delivery ATTACH PARTITION delivery_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.gate_inward ATTACH PARTITION gate_inward_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.gate_inward_dtl ATTACH PARTITION gate_inward_dtl_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.gate_inward_postings ATTACH PARTITION gate_inward_postings_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.opening_stock ATTACH PARTITION opening_stock_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.physical_stock ATTACH PARTITION physical_stock_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'ALTER TABLE public.production ATTACH PARTITION production_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.production_consumption ATTACH PARTITION production_consumption_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchase_details ATTACH PARTITION purchase_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchase_order_details ATTACH PARTITION purchase_order_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchase_orders ATTACH PARTITION purchase_orders_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchase_return ATTACH PARTITION purchase_return_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchase_return_details ATTACH PARTITION purchase_return_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.purchases ATTACH PARTITION purchases_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'ALTER TABLE public.quotations ATTACH PARTITION quotations_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.quote_details ATTACH PARTITION quote_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sale_details ATTACH PARTITION sale_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sale_return_details ATTACH PARTITION sale_return_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales ATTACH PARTITION sales_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales_dispatch ATTACH PARTITION sales_dispatch_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales_dispatch_bills ATTACH PARTITION sales_dispatch_bills_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales_order_details ATTACH PARTITION sales_order_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales_orders ATTACH PARTITION sales_orders_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			
			EXECUTE format(E'ALTER TABLE public.sales_return ATTACH PARTITION sales_return_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.sales_tranlog ATTACH PARTITION sales_tranlog_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.split_stock ATTACH PARTITION split_stock_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.stock_transfer ATTACH PARTITION stock_transfer_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.stock_transfer_details ATTACH PARTITION stock_transfer_details_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.stocks ATTACH PARTITION stocks_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.voucher_taxdtl ATTACH PARTITION voucher_taxdtl_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
			EXECUTE format(E'ALTER TABLE public.voucher_taxlog ATTACH PARTITION voucher_taxlog_%s FOR VALUES IN (''%s'')', ipart_txt, inew_year);
		--END IF;
		UPDATE public.fiscal_years SET detached = false WHERE year_name = inew_year;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--stylesheet default
update style_sheets set style_css = $$/*WIDGET CSS*/
QDialog {
	background:white;
}
QComboBox QAbstractItemView {
	selection-background-color: &&STYLE_COLOR&&;
	selection-color: white;
}
QToolButton {
	qproperty-iconSize: &&STYLE_ICON_SIZE&&px;
}
QPushButton {
	font-weight:bold;
}
QFrame[voucher_entry="true"] QFrame::disabled{
	background:none;color:black;
}
QGroupBox[voucher_entry="true"] QGroupBox::disabled{
	background:none;color:black;
}
QLineEdit::disabled, QComboBox::disabled, QDateTimeEdit::disabled, QTextEdit::disabled {
	background:white;color:black;
}
QLabel[mainWindow="true"] {
	font-weight:bold;
	padding:5 0 5 5px;
	background:#4682B4;
	color:white;
}
#lblEntryFormTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	background:&&STYLE_TITLE_BGCOLOR&&;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
	font-weight:bold;
	padding:2px; 
}

/*FOCUS
QComboBox::focus{
	border:2px solid red;
	border-style:outset
}
QLineEdit::focus{
	border:2px solid red;
	border-style:outset
}*/

/*SALES SCREEN CSS*/
#lESalePV {
	font:25pt;
	font-weight:bold;
	color:#00aa00;
}
QLineEdit[invoiceamount="true"] {
	background:transparent;
	font: 40pt;
	font-weight:bold
}
QLineEdit[bill_total="true"] {
	background:transparent;
	font: 60pt;
	font-weight:bold
}

/*SALES RETURN CSS*/
QLineEdit[returnamount="true"] {
	background:transparent;
	font: 75 45pt "Univers Condensed";
	font-weight:bold
}

/*MESSAGEBOX CSS*/
QMessageBox {background-color: &&STYLE_COLOR&&;}
QMessageBox QLabel {font-weight:bold;color:white}
QMessageBox QAbstractButton {font-weight:bold;padding:5px;}
QMessageBox QAbstractButton::focus {background-color: black;color:white}

/*MENU CSS*/
QMenuBar {background-color: &&STYLE_MENU_COLOR&&; color: white;}
QMenuBar::item:selected {border: 1px solid white;}
QMenuBar::item:pressed {border: 1px solid white; color: white;}
QMenu {background-color: &&STYLE_MENU_COLOR&&;}
QMenu::icon {margin: 5px;}
QMenu::item {padding: 5px 15px 5px 10px; background:white;border-left:25px solid #dfdfdf;}
QMenu::item:selected {color: white; padding: 4px 14px 4px 32px; background-color: &&STYLE_MENU_COLOR&&; border: 1px solid white;}
QMenu::separator {height: 1px; border-left:25px solid #dfdfdf;border-right:5px solid white;}
QMenu::indicator {width: 18px;height: 18px;}

/*TABLE CSS*/
QHeaderView::section:horizontal {
	height: &&STYLE_TABLE_HEADER_HEIGHT&&px;
	background: &&STYLE_TABLE_HEADER_COLOR&&;
	color:black;
	font-weight:bold;
	border: 2px solid #A9A9A9;
	border-left:none;
}
	
QHeaderView::section:vertical {
	width: 40px;
}

QHeaderView {
	background:&&STYLE_TABLE_BGCOLOR&&;
}

QTableView {
	background:&&STYLE_TABLE_BGCOLOR&&;
	alternate-background-color: &&STYLE_TABLE_ALT_BGCOLOR&&;
	gridline-color: #b6b6b6;
	border: 1px solid #A9A9A9;
	border-top:none
}

QTableView::item:selected {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

QTableWidget QLineEdit{
	border:none;
}

/*QTableView::item:focus {background-color: &&STYLE_FOCUS_BGCOLOR&&; color:white;}*/

/*TRANSACTION TABLE CSS*/
QTableView::item:selected[transaction=true] {
	background-color: &&STYLE_TRA_TABLE_SELECT_COLOR&&;
	color:black;
}
QTableView::item:focus[transaction=true] {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

/*REPORT CSS*/
#fReportSearch {
	background:#efebe7;
	border:1px solid silver;
	border-right:0px;
}
QFrame[MyReport = true] QPushButton {
	font-weight:bold;
}
QFrame[MyReport = true], QDialog[MyReport = true] {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}
#lblReportTitle {
	font:12pt;
	font-weight:bold;
	padding:5px;
	padding-top:10px;
	padding-bottom:10px;
}
#lblCondition {
	padding:10px;
	padding-top:5px;
	padding-left:5px;
	padding-bottom:5px;
}
#FCondition {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}

/*MAINVIEW CSS*/
QFrame#fMainviewButtons {
	border:2px solid #E8E8E8;
	border-left:transparent;
	border-right:transparent;
	border-top:transparent;
}
QLabel#labelMainViewTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	font-weight: bold;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
}$$;


--drop and create grid 666
update public.grid_details set grid_sql = $$SELECT group_id, group_ledger, group_name, debit, credit,
	   case when debit > credit then concat(debit-credit, ' Dr') else concat(credit-debit, ' Cr') end
	   --case when group_type = 'Dr' then concat(debit-credit, ' Dr') else concat(credit-debit, ' Cr') end
FROM (
	SELECT
		AG.group_id, 'Group' AS group_ledger, AG.group_type, AG.group_name,
		SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE 0 END) AS debit,
		SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE 0 END) AS credit
		FROM
			public.acc_groups AG
			INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(string_to_array(AG.sub_group_codes, ',')::int[])
			INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
		WHERE
			AV.acc_year = 'iacc_year' AND AV.status = true AND AG.parent_group = igroup_id AND
			AV.bill_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
			CASE WHEN icompany_id > 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
		GROUP BY
			AG.group_id, AG.group_type, AG.group_name

	UNION

	SELECT
		AL.ledger_code, 'Ledger', AG.group_type, AL.ledger_ename,
		SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE 0 END) AS debit,
		SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE 0 END) AS credit
		FROM
			public.acc_vouchers AV
			INNER JOIN public.acc_ledgers AL ON AL.ledger_code = AV.ledger_code
			INNER JOIN public.acc_groups AG ON AG.group_id = AL.acc_group
		WHERE
			AV.acc_year = 'iacc_year' AND AV.status = true AND AL.acc_group = igroup_id AND
			AV.bill_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
			CASE WHEN icompany_id > 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
		GROUP BY
			AG.group_type, AL.ledger_code, AL.ledger_ename) BAL
WHERE
	coalesce(debit,0) != coalesce(credit,0)
ORDER BY
	group_name$$, print_xml = $$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsTop="40" orientation="0" border="0" watermarkPixmap="" watermark="0" pageFormat="A4" watermarkOpacity="0" pageWidth="840" marginsBottom="40" marginsLeft="40" borderStyle="solid" borderWidth="1" pageNo="1" pageHeight="1188" marginsRight="40" borderColor="">
    <ReportBand name="PageHeaderBand1" bandNo="1" width="760" height="122" type="PageHeader">
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field1" aligmentV="vCenter" fontStrikeout="0" textWrap="1" fontSize="10" borderRight="rgba(255,255,255,255)" width="759" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="33" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Account Group Summary" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field2" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="628" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[igroup_name]" rotate="0" left="132" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="39" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field3" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="9" borderRight="rgba(0,0,0,255)" width="422" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="&lt;UserName> / &lt;DateTime>" rotate="0" left="338" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field4" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="54" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="S.No" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field5" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="374" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Particulars" rotate="0" left="54" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field6" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Debit" rotate="0" left="427" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field7" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Credit" rotate="0" left="538" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field8" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="111" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Balance" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field14" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="9" borderRight="rgba(255,255,255,255)" width="207" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="&lt;Page> of &lt;TotalPages>" rotate="0" left="132" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field15" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="628" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[ifrom_date] - [ito_date]" rotate="0" left="132" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="59" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field18" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="132" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Group Name : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="39" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field19" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="132" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Date : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="59" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field20" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="132" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Page No : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" startNewNumeration="0" groupingField="" bandNo="1" width="760" startNewPage="0" height="24" type="MasterData">
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field9" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="111" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Balance]" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field10" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Credit]" rotate="0" left="538" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field11" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Debit]" rotate="0" left="427" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field12" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="374" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Particulars]" rotate="0" left="54" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field13" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="54" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="&lt;LineNo>" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" bandNo="1" width="760" height="24" type="ReportSummary">
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field16" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="122" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Total: " rotate="0" left="528" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field17" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Total_Balance]" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
  </Report>
</Reports>
$$
where grid_id = 666;

delete from public.grid_columns where grid_id = 666;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	0,	$$Text$$,	$$Group ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	1,	$$Text$$,	$$Key$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	2,	$$Text$$,	$$Particulars$$,	44.79,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	3,	$$NumericTS$$,	$$Debit$$,	18.76,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	4,	$$NumericTS$$,	$$Credit$$,	17.84,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	666,	5,	$$NumericTSText$$,	$$Balance$$,	18.76,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);


--drop and create grid 664
update grid_details set grid_sql = $$WITH myconstants (iopening_balance, iledger_crdr, iopening_txt) AS (
	SELECT
		AV.amount, AG.group_type, AV.op_amount
	FROM
		public.acc_ledgers LEDGER
		INNER JOIN public.acc_groups AG ON AG.group_id = LEDGER.acc_group
		LEFT JOIN LATERAL (
			SELECT COALESCE(SUM(CASE WHEN voucher_crdr = AG.group_type THEN amount ELSE -amount END), 0) as amount,
				   COALESCE(SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END), 0) as op_amount
				FROM public.acc_vouchers 
				WHERE acc_year = 'iacc_year' AND bill_date::date < 'ifrom_date' AND ledger_code = LEDGER.ledger_code AND CASE WHEN icompany_id = 0 THEN status = true ELSE company_id = icompany_id END
		) AV ON TRUE
	WHERE
		LEDGER.ledger_code = iledger_code
	GROUP BY
		AV.amount, AG.group_type, AV.op_amount
)

--SELECT 0, '', 'Opening Balance', 0, 0, iopening_balance FROM myconstants
SELECT 0, '', 'Opening Balance', 0, 0, case when iopening_txt > 0 then concat(iopening_txt, ' Dr') else concat(iopening_txt, ' Cr') end FROM myconstants
	
UNION ALL

SELECT
	row_number() OVER(ORDER BY mon.mon::date), to_char(mon.mon::date, '01/MM/yyyy') AS mon_year, to_char(mon.mon::date, 'Month') AS month_name, AV.debit, AV.credit,
	--(OB.iopening_balance + (SUM(AV.debit-AV.credit) OVER (ORDER BY AV.row_no))),
	case when (OB.iopening_txt + (SUM(AV.debit-AV.credit) OVER (ORDER BY AV.row_no))) > 0
		 then concat((OB.iopening_txt + (SUM(AV.debit-AV.credit) OVER (ORDER BY AV.row_no))), ' Dr')
		 else concat((OB.iopening_txt + (SUM(AV.credit-AV.debit) OVER (ORDER BY AV.row_no))), ' Cr') end AS balance
FROM
	generate_series('ifrom_date', 'ito_date', interval '1 month') AS mon(mon)
	LEFT JOIN myconstants OB ON true
	LEFT JOIN LATERAL (
		SELECT row_number() OVER(ORDER BY mon.mon::date) AS row_no,
				to_char(mon.mon::date, 'MM/yyyy') AS bill_date,
			   SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE 0 END) AS debit,
			   SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE 0 END) AS credit
		FROM generate_series('ifrom_date', 'ito_date', interval '1 month') AS mon(mon)
			 LEFT JOIN public.acc_vouchers on to_char(bill_date,'MM/yyyy') = to_char(mon.mon::date, 'MM/yyyy') AND acc_year = 'iacc_year' AND (CASE WHEN icompany_id = 0 THEN company_id > 0 ELSE company_id = icompany_id END) AND ledger_code = iledger_code AND bill_date::date BETWEEN 'ifrom_date' AND 'ito_date'
		GROUP BY mon.mon::date
		ORDER BY 1
	) AV ON AV.bill_date = to_char(mon.mon::date, 'MM/yyyy')
ORDER BY
	1$$, print_xml = $$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsTop="40" orientation="0" border="0" watermarkPixmap="" watermark="0" pageFormat="A4" watermarkOpacity="0" pageWidth="840" marginsBottom="40" marginsLeft="40" borderStyle="solid" borderWidth="1" pageNo="1" pageHeight="1188" marginsRight="40" borderColor="">
    <ReportBand name="PageHeaderBand1" bandNo="1" width="760" height="122" type="PageHeader">
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field1" aligmentV="vCenter" fontStrikeout="0" textWrap="222" fontSize="10" borderRight="rgba(255,255,255,255)" width="759" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="33" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Month wise Account Summary" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field2" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="651" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[iaccount_name]" rotate="0" left="109" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="39" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field3" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="9" borderRight="rgba(0,0,0,255)" width="384" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="&lt;UserName> / &lt;DateTime>" rotate="0" left="376" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field4" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="54" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="S.No" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field5" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="374" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Particulars" rotate="0" left="54" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field6" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Debit" rotate="0" left="427" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field7" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Credit" rotate="0" left="538" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field8" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Balance" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="99" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field14" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="9" borderRight="rgba(255,255,255,255)" width="268" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Page: &lt;Page> of &lt;TotalPages>" rotate="0" left="109" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field15" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="651" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[ifrom_date] - [ito_date]" rotate="0" left="109" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="59" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field18" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="109" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Account Name : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="39" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field19" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="109" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Date : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="59" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field20" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="109" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="20" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Page No : " rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="79" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" startNewNumeration="0" groupingField="" bandNo="1" width="760" startNewPage="0" height="24" type="MasterData">
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field9" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Balance]" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field10" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Credit]" rotate="0" left="538" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field11" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Debit]" rotate="0" left="427" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field12" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="374" fontColor="rgba(0,0,0,255)" aligmentH="hLeft" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Particulars]" rotate="0" left="54" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" autoHeight="0" input_format="" name="field13" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(0,0,0,255)" width="54" fontColor="rgba(0,0,0,255)" aligmentH="hCenter" fontItalic="0" height="23" fontBold="0" type="label" format="" borderLeft="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="&lt;LineNo>" rotate="0" left="1" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(0,0,0,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" bandNo="1" width="760" height="24" type="ReportSummary">
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field16" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="Closing Balance : " rotate="0" left="538" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" autoHeight="0" input_format="" name="field17" aligmentV="vCenter" fontStrikeout="0" textWrap="0" fontSize="10" borderRight="rgba(255,255,255,255)" width="112" fontColor="rgba(0,0,0,255)" aligmentH="hRight" fontItalic="0" height="23" fontBold="1" type="label" format="" borderLeft="rgba(255,255,255,255)" backgroundColor="rgba(255,255,255,255)" renderingMode="0" printing="1" groupName="" value="[Total_Balance]" rotate="0" left="649" highlighting="" borderColor="rgba(0,0,0,255)" fontUnderline="0" fontFamily="Arial" borderWidth="2px" top="1" borderTop="rgba(255,255,255,255)" ZValue="11" borderStyle="solid"/>
    </ReportBand>
  </Report>
</Reports>
$$
where grid_id = 664;
delete from grid_columns where grid_id = 664;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	1,	$$Text$$,	$$Month$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	2,	$$Text$$,	$$Particulars$$,	43.57,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	3,	$$NumericTS$$,	$$Debit$$,	21.59,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	4,	$$NumericTS$$,	$$Credit$$,	18.15,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	664,	5,	$$NumericTSText$$,	$$Balance$$,	16.84,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


--drop and create grid 649
update grid_details set grid_sql = $$SELECT
	AVH.trans_id, AVH.voucher_date, LEDGER.ledger_ename, AVT.voucher_desc, AVH.bill_refno,
	CASE WHEN AVT.voucher_crdr = 'Dr' THEN AVH.bill_amount END AS debit,
	CASE WHEN AVT.voucher_crdr = 'Cr' THEN AVH.bill_amount END AS credit,
	USR.user_name
FROM
	public.acc_voucher_header AVH
	INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AVH.voucher_code
	INNER JOIN public.acc_ledgers LEDGER ON LEDGER.ledger_code = AVH.ledger_code
	INNER JOIN public.users_list USR ON USR.user_id = AVH.user_id
WHERE
	AVH.status = true AND AVH.voucher_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
	CASE WHEN icompany_id > 0 THEN AVH.company_id = icompany_id ELSE AVH.status = true END AND
	CASE WHEN 'itype_id' != '0' THEN AVH.voucher_code = itype_id ELSE AVH.status = true END
ORDER BY
	AVH.voucher_date;$$,
	print_xml = $$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report pageNo="1" marginsLeft="40" border="0" marginsTop="40" borderWidth="1" marginsBottom="40" watermarkPixmap="" pageWidth="840" pageHeight="1188" borderStyle="solid" watermarkOpacity="0" marginsRight="40" watermark="0" orientation="0" borderColor="" pageFormat="A4">
    <ReportBand height="122" width="760" bandNo="1" type="PageHeader" name="PageHeaderBand1">
      <TContainerField height="33" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="1" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" aligmentH="hCenter" printing="1" left="1" name="field1" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="759" value="Day book" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(255,255,255,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="39" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" aligmentH="hLeft" printing="1" left="132" name="field2" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="628" value="[icompany_name]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(255,255,255,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="9" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="79" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" aligmentH="hRight" printing="1" left="338" name="field3" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="422" value="&lt;UserName> / &lt;DateTime>" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="1" name="field4" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="41" value="S.No" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="131" name="field5" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="251" value="Particulars" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="381" name="field6" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="111" value="Type" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="595" name="field7" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="83" value="Debit" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="677" name="field8" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="83" value="Credit" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="9" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="79" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" aligmentH="hLeft" printing="1" left="132" name="field14" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="207" value="&lt;Page> of &lt;TotalPages>" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="59" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" aligmentH="hLeft" printing="1" left="132" name="field15" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="628" value="[ifrom_date] - [ito_date]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(255,255,255,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="39" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" aligmentH="hRight" printing="1" left="1" name="field18" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="132" value="Company Name : " borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(255,255,255,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="59" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" aligmentH="hRight" printing="1" left="1" name="field19" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="132" value="Date : " borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(255,255,255,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="20" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="79" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" aligmentH="hRight" printing="1" left="1" name="field20" borderTop="rgba(255,255,255,255)" fontFamily="Arial" width="132" value="Page No : " borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="41" name="field21" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="91" value="Date" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="99" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="491" name="field22" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="105" value="Refno" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
    </ReportBand>
    <ReportBand startNewNumeration="0" height="24" groupingField="" width="760" dataSourceName="" startNewPage="0" bandNo="1" type="MasterData" name="MasterDataBand1">
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hRight" printing="1" left="677" name="field10" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="83" value="[Credit]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hRight" printing="1" left="595" name="field11" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="83" value="[Debit]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hLeft" printing="1" left="131" name="field12" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="251" value="[Particulars]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="1"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="1" name="field13" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="41" value="&lt;LineNo>" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="10" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hLeft" printing="1" left="41" name="field23" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="91" value="[Date]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="9" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="1" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hCenter" printing="1" left="381" name="field24" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="111" value="[Type]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
      <TContainerField height="23" backgroundColor="rgba(255,255,255,255)" groupName="" borderColor="rgba(0,0,0,255)" fontSize="9" format="" ZValue="11" fontColor="rgba(0,0,0,255)" top="1" fontStrikeout="0" textWrap="0" aligmentV="vCenter" renderingMode="0" borderLeft="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" aligmentH="hLeft" printing="1" left="491" name="field9" borderTop="rgba(0,0,0,255)" fontFamily="Arial" width="105" value="[Refno]" borderWidth="2px" type="label" borderStyle="solid" autoHeight="0" rotate="0" highlighting="" input_format="" fontUnderline="0" borderBottom="rgba(0,0,0,255)" fontItalic="0" fontBold="0"/>
    </ReportBand>
  </Report>
</Reports>
$$
where grid_id = 649;
delete from grid_columns where grid_id = 649;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	0,	$$Text$$,	$$Voucher_No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	1,	$$Date$$,	$$Date$$,	8.03,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	2,	$$Text$$,	$$Particulars$$,	33.26,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	3,	$$Text$$,	$$Type$$,	15.98,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	4,	$$Text$$,	$$Refno$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	5,	$$NumericTS$$,	$$Debit$$,	9.94,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	6,	$$NumericTS$$,	$$Credit$$,	9.94,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	649,	7,	$$Text$$,	$$User$$,	13.07,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


update public.menu_master set dialog_name = null, grid_id = 0 where menu_id = 124;

ALTER TABLE public.fiscal_years
    ADD COLUMN detached boolean DEFAULT false;
    
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (95, $$Maintain Bill Balance$$, 'true');

INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1537, 506, 71, $$Batch$$, 3.6, false, false, 0, false, 0, 0);
	
	DROP FUNCTION public.fwhatsapp;

CREATE OR REPLACE FUNCTION public.fwhatsapp(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1)	--select config value
	THEN
		OPEN icursor FOR
		SELECT (SELECT conf_value FROM public.configs WHERE conf_id = 94) AS whatsapp_url,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 93) AS customer_id;
		RETURN icursor;
		
	ELSIF (iflag = 2)	--select voucher detail
	THEN
		OPEN icursor FOR
		SELECT AVH.bill_date, AVH.bill_amount, AVH.bill_refno, AVT.voucher_desc, AVH.voucher_code, coalesce(NULLIF(CUST.whatsapp_no,''), CUST.ledger_phone) AS whatsapp_no,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 94) AS whatsapp_url,
			   (SELECT conf_value FROM public.configs WHERE conf_id = 93) AS customer_id
			FROM public.acc_voucher_header AVH
		 		 INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AVH.voucher_code
				 INNER JOIN public.acc_ledgers CUST ON CUST.ledger_code = AVH.ledger_code
			WHERE AVH.acc_year = iacc_year AND AVH.trans_id = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--select whatsapp no
	THEN
		OPEN icursor FOR
		SELECT coalesce(NULLIF(whatsapp_no,''), ledger_phone) AS whatsapp_no
			FROM public.acc_ledgers
			WHERE ledger_code = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--select whatsapp no from cust types
	THEN
		OPEN icursor FOR
		SELECT type_short AS whatsapp_no
			FROM public.cust_types
			WHERE type_id = ivoucher_no;
		RETURN icursor;		

	END IF;
END;
$BODY$;

	
--update to thirumurugan mohanur
--add table 571

INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (571, $$Customer Bill Entry$$, false);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1538,	571,	0,	$$voucher_no$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1539,	571,	1,	$$comp_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1540,	571,	2,	$$Company$$,	24.81,	$$t$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1541,	571,	3,	$$Bill No$$,	33.74,	$$t$$,	$$t$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1542,	571,	4,	$$Date$$,	20.44,	$$f$$,	$$f$$,	0,	$$f$$,	5,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1543,	571,	5,	$$Bill Amount$$,	35.10,	$$t$$,	$$t$$,	0,	$$f$$,	0,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1544,	571,	6,	$$Remarks$$,	26.06,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);


--fthird party bills
DROP FUNCTION public.fthird_party_bills;

CREATE OR REPLACE FUNCTION public.fthird_party_bills(
	iflag integer,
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
		--swathi agency
		/*SELECT DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, DSR.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, '' AS second_id, '' AS second_name, '' AS second_add1, '' AS second_add2, '' AS sman_id, '' AS sman_name
		 	FROM public.customers CUST
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN LATERAL (
					 SELECT sale_cust_id, sale_date, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
			WHERE CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END --AND
				  --CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;*/
			
		SELECT DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, DSR.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, SECCUST.cust_id AS second_id, SECCUST.cust_ename AS second_name,
			   SECCUST.cust_eadd1 AS second_add1, SECCUST.cust_eadd2 AS second_add2, '' AS sman_id, '' AS sman_name
		 	FROM public.sales SAL
		    	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN LATERAL (
					 SELECT sale_cust_id, sale_date, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
				 LEFT JOIN public.customers SECCUST ON SECCUST.cust_id = DSR.session_id
			WHERE SAL.acc_year = iacc_year AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END AND
				  CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
		 	GROUP BY DSR.voucher_no, DSR.bill_refno, DSR.sale_date, DSR.bill_amt, CUST.cust_id, CUST.cust_ename,
					 CUST.cust_eadd1, CUST.cust_eadd2, AREA.area_sort, CUST.sort_order,
					 SECCUST.cust_id, SECCUST.cust_ename, SECCUST.cust_eadd1, SECCUST.cust_eadd2
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;
			
		--NEIVELI ITC
		/*SELECT SAL.voucher_no, SAL.bill_refno, SAL.bill_amt, SAL.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, '' AS second_id, '' AS second_name,
			   '' AS second_add1, '' AS second_add2, SAL.salesman_id[1] AS sman_id,
			   (SELECT emp_name FROM public.employee_master WHERE emp_id = SAL.salesman_id[1]) AS sman_name
		 	FROM public.sales SAL
		    	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 /*LEFT JOIN LATERAL (
					 SELECT sale_cust_id, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
				 LEFT JOIN public.customers SECCUST ON SECCUST.cust_id = DSR.session_id*/
			WHERE SAL.acc_year = iacc_year AND company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END AND
				  CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
		 	/*GROUP BY DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, CUST.cust_id, CUST.cust_ename,
					 CUST.cust_eadd1, CUST.cust_eadd2, AREA.area_sort, CUST.sort_order,
					 SECCUST.cust_id, SECCUST.cust_ename, SECCUST.cust_eadd1, SECCUST.cust_eadd2, SAL.salesman_id
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;*/
			ORDER BY SAL.voucher_no;*/
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --save bills
	THEN	
		FOREACH ixml in array xpath('//BillsList', XMLPARSE(CONTENT ibill_xml))
		LOOP
			SELECT category_id INTO isale_category
				FROM public.sales_categories
				WHERE category_group = ((xpath('//company_id/text()', ixml))[1]::text)::integer AND category_status = 'Y' LIMIT 1;
			
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = ((xpath('//company_id/text()', ixml))[1]::text)::integer AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id)
				VALUES (((xpath('//bill_date/text()', ixml))[1]::text)::date, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, voucherslno,
						((xpath('//bill_date/text()', ixml))[1]::text)::date,
						(xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::date,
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
			VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					((xpath('//bill_date/text()', ixml))[1]::text)::date, 0,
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
			 		null, null, 0, 0, 0, 0, 0, string_to_array((xpath('//sman_id/text()', ixml))[1]::text,',')::int[],
				   ((xpath('//session_id/text()', ixml))[1]::text)::integer, 'UnRegistered', '33');
						
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
						(xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Cr',
					   100020, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					   (xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Dr',
					   ((xpath('//customer_id/text()', ixml))[1]::text)::integer, 100020,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
						(xpath('//bill_refno/text()', ixml))[1], '', 'R', 0, 'Cr',
						ivoucher_no, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
						((xpath('//bill_date/text()', ixml))[1]::text)::date, (xpath('//bill_refno/text()', ixml))[1],
						((xpath('//bill_date/text()', ixml))[1]::text)::date + (interval '1 day' * 1),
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
		--NEIVELI ITC
		SELECT comp_id, comp_name FROM companys WHERE is_active = true /*and comp_id IN (3,4)*/ ORDER BY comp_id;
		--SELECT comp_id, comp_name FROM companys WHERE is_active = true and comp_id IN (3,4) ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	----Existence of Payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = iuser_id AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete bill
	THEN
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = iuser_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select customer
	THEN
		OPEN icursor FOR
		SELECT cust_id, cust_ename, cust_eadd1, cust_eadd2, cust_phone1 FROM public.customers WHERE cust_id = iuser_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select customer using name
	THEN
		OPEN icursor FOR
		SELECT cust.cust_id, cust.cust_ename, cust.cust_eadd1, cust.cust_eadd2, emp.emp_id, emp.emp_name
			FROM public.customers cust
				 inner join public.employee_master emp on lower(emp.emp_name) = lower(isalesman_id)
			WHERE lower(cust.cust_ename) = lower(iacc_year);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)
	THEN
		OPEN icursor FOR
		select comp.comp_id, comp.comp_short, bill.voucher_no, bill.bill_refno, bill.sale_date, bill.bill_amt
			from public.companys comp
	 			 left join lateral (select voucher_no, company_id, bill_refno, sale_date, bill_amt from public.sales where sale_cust_id = iuser_id and sale_date::date = ifrom_date order by voucher_no) bill on bill.company_id = comp.comp_id
			where comp.is_active = true
			order by comp_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--fgstr system
DROP FUNCTION public.fgstr_report;

CREATE OR REPLACE FUNCTION public.fgstr_report(
	iflag integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	iuser_id integer DEFAULT NULL::integer,
	igstn_no character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --outward taxable supplies (other than zero rated, nil rated and exempted)
	THEN
		OPEN icursor FOR
		SELECT SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.igst_amt)::DECIMAL(15,2) AS igst,
			   SUM(SD.cgst_amt)::DECIMAL(15,2) AS cgst, SUM(SD.sgst_amt)::DECIMAL(15,2) AS sgst,
			   SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
			FROM
				public.sales SAL
				INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				INNER JOIN LATERAL (
					SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
						FROM public.sale_details SD
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND (SD.item_tax_perc > 0 OR SD.cess_amt > 0)
				) SD ON SD.voucher_no = SAL.voucher_no
			WHERE
				SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND
				SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.gst_type = 'Regular';
		RETURN icursor;
		
	ELSIF (iflag = 2) --outward taxable supplies (zero rated)
	THEN 
		OPEN icursor FOR
		SELECT SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
			FROM public.sales SAL
				 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN LATERAL (
					SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
						FROM public.sale_details SD
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND SD.item_tax_perc = 0
				) SD ON SD.voucher_no = SAL.voucher_no
			WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND
				  SAL.sale_date::date BETWEEN ifrom_date AND ito_date;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--inward supplies (liable to reverse charge)
	THEN
		OPEN icursor FOR
		SELECT
			SUM(PD.gross_amt) AS taxable, SUM(PD.igst_amt) AS igst, sum(PD.cgst_amt) AS cgst,
			SUM(PD.sgst_amt) AS sgst, SUM(PD.cess_amt) AS cess
		FROM
			purchases PUR			
			INNER JOIN LATERAL (
				SELECT DISTINCT PD.item_slno, PD.voucher_no, PD.gross_amt, PD.cgst_amt, PD.sgst_amt, PD.igst_amt, PD.cess_amt
					FROM purchase_details PD
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = PUR.voucher_no AND PD.status = true AND PD.tax_perc > 0
			) PD ON PD.voucher_no = PUR.voucher_no
		WHERE
			PUR.acc_year = iacc_year AND PUR.company_id = icompany_id AND PUR.status = true AND
			PUR.invoice_date BETWEEN ifrom_date AND ito_date AND PUR.reverse_charge = true;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--Supplies made to Unregistered Persons
	THEN
		OPEN icursor FOR
		SELECT
			SC.state_name, SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.igst_amt)::DECIMAL(15,2) AS igst,
			SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
		FROM
			sales SAL
			INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
			INNER JOIN state_codes SC ON SC.state_code = SAL.state_code
			INNER JOIN LATERAL (
				SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
					FROM sale_details SD
					WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND SD.item_tax_perc > 0
			) SD ON SD.voucher_no = SAL.voucher_no
		WHERE
			SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND
			SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true AND
			SAL.gst_type = 'UnRegistered' AND SAL.state_code != COMP.state_code
		GROUP BY
			SC.state_name;		
		RETURN icursor;
		
	ELSIF (iflag = 5)	--Supplies made to Composition Taxable Persons
	THEN
		OPEN icursor FOR
		SELECT
			SC.state_name, SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.igst_amt)::DECIMAL(15,2) AS igst,
			SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
		FROM
			sales SAL
			INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
			INNER JOIN state_codes SC ON SC.state_code = SAL.state_code
			INNER JOIN LATERAL (
				SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
					FROM sale_details SD
					WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND SD.item_tax_perc > 0
			) SD ON SD.voucher_no = SAL.voucher_no
		WHERE
			SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND
			SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true AND
			SAL.gst_type = 'Composition' AND SAL.state_code != COMP.state_code
		GROUP BY
			SC.state_name;		
		RETURN icursor;
		
	ELSIF (iflag = 6)	--all other ITC
	THEN
		OPEN icursor FOR
		SELECT
			SUM(PD.igst_amt)::DECIMAL(15,2) AS igst, SUM(PD.cgst_amt)::DECIMAL(15,2) AS cgst,
			SUM(PD.sgst_amt)::DECIMAL(15,2) AS sgst, SUM(PD.cess_amt)::DECIMAL(15,2) AS cess
		FROM
			purchases PUR
			INNER JOIN LATERAL (
				SELECT DISTINCT PD.item_slno, PD.voucher_no, PD.gross_amt, PD.cgst_amt, PD.sgst_amt, PD.igst_amt, PD.cess_amt
					FROM purchase_details PD
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = PUR.voucher_no AND PD.status = true
			) PD ON PD.voucher_no = PUR.voucher_no
		WHERE
			PUR.acc_year = iacc_year AND PUR.company_id = icompany_id AND
			PUR.invoice_date BETWEEN ifrom_date AND ito_date AND PUR.status = true;
		RETURN icursor;
		
	ELSIF (iflag = 7)	--supplier under composition scheme, Exempt and Nil rated supply
	THEN
		OPEN icursor FOR
		SELECT
			SUM(CASE WHEN SUP.state_code != COMP.state_code THEN PD.gross_amt END) AS inter_state,
			SUM(CASE WHEN SUP.state_code = COMP.state_code THEN PD.gross_amt END) AS intra_state
		FROM
			purchases PUR
			INNER JOIN suppliers SUP ON SUP.sup_id = PUR.pur_supplier
			INNER JOIN companys COMP ON COMP.comp_id = PUR.company_id
			INNER JOIN LATERAL (
				SELECT DISTINCT PD.item_slno, PD.voucher_no, PD.gross_amt, PD.cgst_amt, PD.sgst_amt, PD.igst_amt, PD.cess_amt
					FROM purchase_details PD
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = PUR.voucher_no AND PD.status = true AND PD.tax_perc = 0
			) PD ON PD.voucher_no = PUR.voucher_no			
		WHERE
			PUR.acc_year = iacc_year AND PUR.company_id = icompany_id AND PUR.status = true AND
			PUR.invoice_date BETWEEN ifrom_date AND ito_date;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--gstr1 json export
	THEN
		OPEN icursor FOR
		SELECT json_strip_nulls(json_build_object('gstin', igstn_no, 'fp', to_char(ifrom_date,'MMyyyy'), 'version', 'GST3.1.7', 'hash', 'hash',
			 	'b2b', (
					SELECT json_agg(json_build_object('ctin', SAL.gst_no, 'inv', SAL.sub_task))
						FROM (
							SELECT CUST.gst_no, json_agg(json_build_object('inum', SAL.bill_refno, 'idt', to_char(SAL.sale_date, 'dd-MM-yyyy'), 'val', SAL.bill_amt, 'pos', SAL.state_code, 'rchrg', 'N', 'inv_typ', 'R', 'itms', SD.inv_items)) AS sub_task
								FROM public.sales SAL											
									 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
							 		 INNER JOIN LATERAL (
						 				SELECT json_agg(json_build_object('num', (SALDET.item_tax_perc*100)+1, 'itm_det', SALDET.item_det)) AS inv_items
					 						FROM (
												SELECT SALITEM.item_tax_perc, json_strip_nulls(json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'camt', SUM(SALITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SALITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SALITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2))) AS item_det
													FROM (SELECT DISTINCT item_slno, item_tax_perc, item_gross_amt, NULLIF(cgst_amt,0) AS cgst_amt, NULLIF(sgst_amt,0) AS sgst_amt, NULLIF(igst_amt,0) AS igst_amt, cess_amt
											  				FROM public.sale_details
															WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND item_tax_perc != 0) SALITEM
					 										GROUP BY SALITEM.item_tax_perc
															ORDER BY SALITEM.item_tax_perc) SALDET
				 		 				) SD ON true
								WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.gst_type = 'Regular' AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true
								GROUP BY CUST.gst_no
								ORDER BY CUST.gst_no) SAL),
			'b2cs', (
				SELECT json_agg(SAL.json_obj)
					FROM (
						SELECT json_strip_nulls(json_build_object('sply_ty', CASE WHEN COMP.state_code = SAL.state_code THEN 'INTRA' ELSE 'INTER' END, 'rt', SD.item_tax_perc, 'typ', 'OE', 'pos', SAL.state_code, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SD.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2))) AS json_obj
							FROM public.sales SAL
						 		 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id	
						 		 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
						 		 INNER JOIN LATERAL (
									SELECT DISTINCT item_slno, voucher_no, item_gross_amt, item_tax_perc, NULLIF(cgst_amt,0) AS cgst_amt, NULLIF(sgst_amt,0) AS sgst_amt, NULLIF(igst_amt,0) AS igst_amt, cess_amt
										FROM public.sale_details
										WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND status = true AND item_tax_perc != 0
						 		 ) SD ON SD.voucher_no = SAL.voucher_no
							WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.gst_type != 'Regular' AND ((COMP.state_code != SAL.state_code AND SAL.bill_amt <= 250000) OR (COMP.state_code = SAL.state_code))
							GROUP BY SD.item_tax_perc, SAL.state_code, COMP.state_code
							ORDER BY SD.item_tax_perc) SAL),
			'b2cl', (
				SELECT json_agg(json_build_object('pos', SAL.state_code, 'inv', SAL.sub_task))
					FROM (
						SELECT SAL.state_code, json_agg(json_build_object('inum', SAL.bill_refno, 'idt', to_char(SAL.sale_date, 'dd-MM-yyyy'), 'val', SAL.bill_amt, 'itms', SD.inv_items)) AS sub_task
							FROM public.sales SAL
				 				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('num', (SALDET.item_tax_perc*100)+1, 'itm_det', SALDET.item_det)) AS inv_items
					 					FROM (
											SELECT SALITEM.item_tax_perc, json_strip_nulls(json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'iamt', SUM(SALITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2))) AS item_det
												FROM (
													SELECT DISTINCT item_slno, item_tax_perc, item_gross_amt, NULLIF(igst_amt,0) AS igst_amt, NULLIF(cess_amt,0) AS cess_amt
									  					FROM public.sale_details
					 									WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND item_tax_perc != 0) SALITEM
												GROUP BY SALITEM.item_tax_perc
												ORDER BY SALITEM.item_tax_perc) SALDET
				 				  ) SD ON true
					WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND COMP.state_code != SAL.state_code AND SAL.bill_amt > 250000 AND SAL.gst_type != 'Regular' AND SAL.status = true		
					GROUP BY SAL.state_code
					ORDER BY SAL.state_code) SAL),
			'cdnr', (
				SELECT json_agg(json_build_object('ctin', SR.gst_no, 'nt', SR.sub_task))
					FROM (
						SELECT CUST.gst_no, json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'pos', SR.state_code, 'rchrg', 'N', 'itms', SRD.inv_items, 'inv_typ', 'R')) AS sub_task
							FROM public.sales_return SR
				 				 INNER JOIN public.customers CUST ON CUST.cust_id = SR.sr_cust_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 					FROM (
											SELECT SRITEM.item_tax_perc, json_strip_nulls(json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'camt', SUM(SRITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SRITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2))) AS item_det
												FROM (
													SELECT DISTINCT item_slno, item_tax_perc, item_gross_amt, NULLIF(cgst_amt,0) AS cgst_amt, NULLIF(sgst_amt,0) AS sgst_amt, NULLIF(igst_amt,0) AS igst_amt, cess_amt
									  					FROM public.sale_return_details
					 									WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 					GROUP BY SRITEM.item_tax_perc
										ORDER BY SRITEM.item_tax_perc) SRDET
				 				  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type = 'Regular' AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true					
					GROUP BY CUST.gst_no
					ORDER BY CUST.gst_no) SR),
			'cdnur', (
				SELECT json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'typ', 'B2CL', 'itms', SRD.inv_items, 'pos', SR.state_code)) AS sub_task
					FROM public.sales_return SR
				 		 INNER JOIN public.companys COMP ON COMP.comp_id = SR.company_id
				 		 INNER JOIN LATERAL (
					 		SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 			FROM (
									SELECT SRITEM.item_tax_perc, json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2)) AS item_det
										FROM (
											SELECT DISTINCT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
									  			FROM public.sale_return_details
					 							WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 				GROUP BY SRITEM.item_tax_perc
									ORDER BY SRITEM.item_tax_perc) SRDET
				 		  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type != 'Regular' AND COMP.state_code != SR.state_code AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true),
			'nil', (
				WITH NILRATE AS (
					SELECT
						json_build_object('sply_ty', 'INTRB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code != SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2B, 
						json_build_object('sply_ty', 'INTRAB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code = SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2B,
						json_build_object('sply_ty', 'INTRB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code != SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2C,
    					json_build_object('sply_ty', 'INTRAB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code = SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2C
						FROM (
							SELECT DISTINCT SD.item_slno, SD.net_amount, SAL.gst_type, SAL.state_code, COMP.state_code AS comp_state_code, SD.item_tax_perc
								FROM public.sale_details SD
					 				 INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
				 	 				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
								WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true
						) SD)
				SELECT json_build_object('inv', json_agg(DAT.param))
					FROM(
						SELECT intrb2b AS param FROM NILRATE
	 						UNION ALL
	 					SELECT intrab2b FROM NILRATE
	 						UNION ALL
	 					SELECT INTRB2C FROM NILRATE
	 						UNION ALL
	 					SELECT INTRAB2C FROM NILRATE) DAT
				),
			'hsn', (
				SELECT json_build_object('data', json_agg(DAT.param))
					FROM (
						SELECT json_build_object('num', row_number() over(), 'hsn_sc', SD.item_com_code, 'uqc', split_part(SD.unit_code,'-',1), 'qty', SUM(SD.item_qty)::DECIMAL(15,2), 'rt', SD.item_tax_perc, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'iamt', SUM(SD.igst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)) AS param
							FROM (
								SELECT SD.voucher_no, SD.item_slno, ITEM.item_com_code, SUM(CASE WHEN ITEM.service_item = true THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty, SD.item_tax_perc,
							   		   SD.net_amount, SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, CASE WHEN ITEM.service_item = true THEN 'NA-NA' ELSE UNIT.unit_code END AS unit_code
									FROM public.sale_details SD
							 			INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							 			INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date --AND SD.item_tax_perc > 0
									GROUP BY SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount, SD.item_gross_amt, SD.igst_amt,  SD.cgst_amt, SD.sgst_amt, SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item) SD
						GROUP BY SD.item_com_code, SD.item_tax_perc, SD.unit_code
						ORDER BY SD.item_com_code) DAT)));
		RETURN icursor;
		
	ELSIF (iflag = 9)	--select gstno
	THEN
		OPEN icursor FOR
		SELECT comp_name, comp_gst_no FROM companys WHERE comp_id = icompany_id;
		RETURN icursor;
		
	END IF;
END;
$BODY$;
	



