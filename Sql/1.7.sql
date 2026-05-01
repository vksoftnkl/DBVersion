INSERT INTO public.audit_screens(
	screen_id, screen_name, is_master, audit_sql)
	VALUES (25, $$User Master$$, true, $$SELECT json_build_object(
	'User Name', USR.user_name,
	'Password', USR.user_password,
	'Prefix Text', USR.invoice_prefix,
	'Type', USR.user_type,
	'Change Date', CASE WHEN USR.edit_date THEN 'Yes' ELSE 'No' END,
	'Change Entry', CASE WHEN USR.edit_entry THEN 'Yes' ELSE 'No' END,
	'Change Rate', CASE WHEN USR.edit_rate THEN 'Yes' ELSE 'No' END,
	'Active', CASE WHEN USR.active_status THEN 'Yes' ELSE 'No' END)
FROM public.users_list USR
WHERE USR.user_id = ivoucher_no;$$);

ALTER TABLE public.users_list
    ADD CONSTRAINT users_list_uniquekey UNIQUE (user_name);
    
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (76, 'Capture Void Sales', 'No');  
	
DROP TABLE public.tmp_sal_itm_del;

CREATE TABLE public.tmp_sal_itm_del
(
    ts_code bigint NOT NULL,
    ts_date timestamp without time zone,
    bill_custnam character varying COLLATE pg_catalog."default" NOT NULL,
    bill_refno character varying COLLATE pg_catalog."default",
    bill_date timestamp without time zone,
    bill_type character varying COLLATE pg_catalog."default" NOT NULL,
    bill_usrcod bigint NOT NULL,
    bill_cntrcod character varying COLLATE pg_catalog."default",
    bill_shiftcod bigint,
	item_del_code integer NOT NULL,
    item_slno integer NOT NULL,
    item_id bigint NOT NULL,
    item_barcode character varying COLLATE pg_catalog."default",
    item_stk numeric,
    item_qty numeric,
    item_rate numeric,
    item_mrp numeric,
    item_total numeric
)

TABLESPACE pg_default;

ALTER TABLE public.tmp_sal_itm_del
    OWNER to postgres;	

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
	isort_order integer DEFAULT NULL::integer)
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
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[]) RETURNING item_id INTO iitem_id;
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);						
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>2, ilog_keyno=>iitem_id) INTO originalrec;
		
			DELETE FROM item_reorders WHERE item_id = iitem_id;
			DELETE FROM ean_codes WHERE item_id = iitem_id;
			DELETE FROM item_qty_rates WHERE item_id = iitem_id;
			
			UPDATE item_master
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
					modified_on = NOW(), sort_order = isort_order, cust_types = string_to_array(icust_types,',')::int[]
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
					--UPDATE loyalty_sales SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
					UPDATE promotion_items SET promotion_uom = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE promotion_item = iitem_id AND promotion_uom = iitem_group_id;
					UPDATE promotion_offers SET ps_unit = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE ps_item = iitem_id AND ps_unit = iitem_group_id;
					UPDATE salesman_scheme_items SET unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer WHERE item_id = iitem_id AND unit_id = iitem_group_id;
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
		SELECT comp_id, comp_name FROM companys	WHERE (is_active = true OR comp_id = (SELECT 0 FROM configs WHERE conf_id = 65 AND conf_value = 'No')) ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --tax list
	THEN 		
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM item_tax_master WHERE status = true ORDER BY tax_id;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;

 DROP FUNCTION public.fusersettings;

CREATE OR REPLACE FUNCTION public.fusersettings(
	iflag integer,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	iuser_password character varying DEFAULT NULL::character varying,
	iinvoice_prefix character varying DEFAULT NULL::character varying,
	iuser_type character varying DEFAULT NULL::character varying,
	iedit_date boolean DEFAULT NULL::boolean,
	iedit_entry boolean DEFAULT NULL::boolean,
	iedit_rate boolean DEFAULT NULL::boolean,
	iuser_status boolean DEFAULT NULL::boolean,
	imodulexml character varying DEFAULT NULL::character varying,
	ineed_session boolean DEFAULT NULL::boolean,
	isession_user integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml     XML;
DECLARE temptype CHARACTER VARYING;
DECLARE source_json JSON;

BEGIN
	IF (iflag=1) --select modules & menus
	THEN		
		OPEN icursor FOR 
		SELECT
			MO.menu_id AS module_id, MO.menu_name AS module_name, MO.menu_visibility AS module_visibility,
			ME.menu_id, ME.menu_name, ME.menu_visibility,
			SME.menu_id AS submenu_id, SME.menu_name AS submenu_name, ME.menu_visibility AS submenu_visibility
			FROM
				menu_master MO
				LEFT JOIN menu_master ME ON ME.menu_group = MO.menu_id AND ME.menu_visibility = TRUE
				LEFT JOIN menu_master SME ON SME.menu_group = ME.menu_id AND SME.menu_visibility = TRUE
			WHERE
				MO.menu_group = 0 AND MO.menu_visibility = true
			ORDER BY
				MO.menu_position, MO.menu_name, ME.menu_position, ME.menu_name, SME.menu_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM users_list WHERE user_id = iuser_id)
		THEN
			INSERT INTO public.users_list(
				user_id, user_name, user_password, invoice_prefix, user_type, edit_date, edit_entry,
				edit_rate, active_status, status, need_session)
				VALUES (iuser_id, iuser_name, iuser_password, iinvoice_prefix, iuser_type, iedit_date,
						iedit_entry, iedit_rate, iuser_status, true, ineed_session);
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>25, ilog_keyno=>iuser_id, ilog_keyname=>iuser_name, iuser_id=>isession_user);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>25, ilog_keyno=>iuser_id) INTO source_json;
			
			DELETE FROM user_menus WHERE user_id = iuser_id;
			temptype = (SELECT user_type FROM users_list WHERE user_id = iuser_id);
			iuser_type = (SELECT CASE WHEN temptype = 'Super' THEN temptype ELSE iuser_type END);
			
			UPDATE users_list
				SET user_name=iuser_name, user_password=iuser_password, invoice_prefix=iinvoice_prefix,
					user_type=iuser_type, edit_date=iedit_date, edit_entry=iedit_entry, edit_rate=iedit_rate,
					active_status=iuser_status, need_session=ineed_session
				WHERE user_id=iuser_id;
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>25, ilog_keyno=>iuser_id, ilog_keyname=>iuser_name, ioriginal_record=>source_json, iuser_id=>isession_user);
		END IF;
		
		FOREACH ixml in array xpath('//Detail', XMLPARSE(CONTENT imodulexml))
		LOOP
			INSERT INTO user_menus(
				user_id, menu_id, visibility, favourite)
				VALUES (iuser_id, ((xpath('//menu_id/text()', ixml))[1]::text)::integer, true,
					   ((xpath('//favourite/text()', ixml))[1]::text)::boolean);
		END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select user detail
	THEN
		OPEN icursor FOR
		SELECT USR.*, EMP.emp_name
			FROM
				users_list USR
				INNER JOIN employee_master EMP ON EMP.emp_id = USR.user_id
			WHERE
				user_id = iuser_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select edit menus
	THEN
		OPEN icursor FOR
		SELECT
			MO.menu_id AS module_id, MO.menu_name AS module_name, USRMO.visibility AS module_visibility,
			ME.menu_id, ME.menu_name, USRME.visibility AS menu_visibility, USRME.favourite AS menu_favourite,
			SME.menu_id AS submenu_id, SME.menu_name AS submenu_name, USRSME.visibility AS submenu_visibility, USRSME.favourite AS submenu_favourite
			FROM
				menu_master MO
				LEFT JOIN menu_master ME ON ME.menu_group = MO.menu_id AND ME.menu_visibility = TRUE
				LEFT JOIN menu_master SME ON SME.menu_group = ME.menu_id AND SME.menu_visibility = TRUE
				LEFT JOIN user_menus USRMO ON USRMO.menu_id = MO.menu_id AND USRMO.user_id = iuser_id
				LEFT JOIN user_menus USRME ON USRME.menu_id = ME.menu_id AND USRME.user_id = iuser_id
				LEFT JOIN user_menus USRSME ON USRSME.menu_id = SME.menu_id AND USRSME.user_id = iuser_id
			WHERE
				MO.menu_group = 0 AND MO.menu_visibility = true
			ORDER BY
				MO.menu_position, MO.menu_name, ME.menu_position, ME.menu_name, SME.menu_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--duplicate user name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM users_list WHERE lower(user_name) = lower(iuser_name) AND user_id != iuser_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--check login details
	THEN
		OPEN icursor FOR
		SELECT USR.*, PS.session_id
			FROM public.users_list USR
				 LEFT JOIN public.pos_sessions PS ON PS.counter_code = iuser_type AND PS.status = true
			WHERE USR.user_name = iuser_name AND USR.active_status = true AND USR.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select user menus
	THEN
		OPEN icursor FOR
		SELECT
			MO.menu_id AS module_id, MO.menu_name AS module_name, MO.icon_location AS module_icon, MO.add_seperator AS module_sep,
			ME.menu_id, ME.menu_name, ME.menu_shortcut, ME.dialog_name AS menu_dialog, ME.icon_location AS menu_icon, ME.add_seperator AS menu_sep, ME.grid_id AS menu_gridid, USRME.favourite AS menu_favourite,
			SME.menu_id AS submenu_id, SME.menu_name AS submenu_name, SME.menu_shortcut AS submenu_shortcut, SME.dialog_name AS submenu_dialog, SME.icon_location AS submenu_icon, SME.add_seperator AS submenu_sep, SME.grid_id AS submenu_gridid, USRSME.favourite AS submenu_favourite
			FROM
				menu_master MO
				LEFT JOIN menu_master ME ON ME.menu_group = MO.menu_id AND ME.menu_visibility = TRUE
				LEFT JOIN menu_master SME ON SME.menu_group = ME.menu_id AND SME.menu_visibility = TRUE
				LEFT JOIN user_menus USRMO ON USRMO.menu_id = MO.menu_id AND USRMO.user_id = iuser_id
				LEFT JOIN user_menus USRME ON USRME.menu_id = ME.menu_id AND USRME.user_id = iuser_id
				LEFT JOIN user_menus USRSME ON USRSME.menu_id = SME.menu_id AND USRSME.user_id = iuser_id
			WHERE
				MO.menu_group = 0-- AND (USRME.visibility = TRUE OR USRSME.visibility = TRUE)
				 AND CASE WHEN SME.menu_id > 0 THEN USRSME.visibility = true ELSE (USRME.visibility = TRUE OR USRSME.visibility = TRUE) END
			ORDER BY
				MO.menu_position, MO.menu_name, ME.menu_position, ME.menu_name, SME.menu_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--deactivate User
	THEN
		--UPDATE users_list SET status = false AND active_status = false WHERE user_id = iuser_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select global configs
	THEN
		OPEN icursor FOR
		SELECT * FROM configs ORDER BY conf_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--update global configs
	THEN
		FOREACH ixml in array xpath('//ConfigList', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE configs SET conf_value = (xpath('//conf_value/text()', ixml))[1]
				WHERE conf_id = ((xpath('//conf_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--login history
	THEN
		INSERT INTO public.user_login_history(user_id, login_time, counter, status)
			VALUES (iuser_id, current_timestamp, iuser_name, true);
			
		UPDATE users_list SET login_status = true WHERE user_id = iuser_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--logout history
	THEN
		UPDATE public.user_login_history
			SET logout_time = current_timestamp, status = false
			WHERE user_id = iuser_id AND status = true;
		UPDATE users_list SET login_status = false WHERE user_id = iuser_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--add to favourite
	THEN
		UPDATE user_menus
			SET favourite = (case when favourite = true then false else true end)
			WHERE user_id = iuser_id AND menu_id = iuser_name::integer;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--change password
	THEN				
		--data log history
		SELECT faudit_log(iflag=>2, ilog_screen=>25, ilog_keyno=>iuser_id) INTO source_json;
		UPDATE users_list SET user_password = iuser_password WHERE user_id = iuser_id RETURNING user_name INTO iuser_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>25, ilog_keyno=>iuser_id, ilog_keyname=>iuser_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--old password checking
	THEN				
		OPEN icursor FOR
		SELECT user_password FROM public.users_list WHERE user_id = iuser_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

CREATE OR REPLACE FUNCTION public.ftmp_sal_del(
	iflag integer,
	ibill_custnam character varying DEFAULT NULL::character varying,
	ibill_refno character varying DEFAULT NULL::character varying,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_type character varying DEFAULT NULL::character varying,
	ibill_usrcod bigint DEFAULT NULL::bigint,
	ibill_cntrcod character varying DEFAULT NULL::character varying,
	ibill_value numeric DEFAULT NULL::numeric,
	ibill_shiftcod bigint DEFAULT NULL::bigint,
	iitem_del_code integer DEFAULT NULL::integer,
	idata_xml character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml    XML;
DECLARE its_cod BIGINT;

BEGIN
	IF (iflag = 1) --insert OR update
	THEN
		/*INSERT INTO public.tmp_sal_hdr_del(
			ts_date, bill_custnam, bill_refno, bill_date, bill_type, bill_usrcod, bill_cntrcod,
			bill_value, bill_shiftcod)
			VALUES (NOW(), ibill_custnam, ibill_refno, ibill_date, ibill_type, ibill_usrcod, ibill_cntrcod,
					ibill_value, ibill_shiftcod) RETURNING ts_code INTO its_cod;*/
		SELECT COALESCE(max(ts_code),0)+1 INTO its_cod FROM public.tmp_sal_itm_del;
		
			
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idata_xml))
		LOOP
			INSERT INTO public.tmp_sal_itm_del(
				ts_code, ts_date, bill_custnam, bill_refno, bill_date, bill_type, bill_usrcod, bill_cntrcod,
				bill_shiftcod, item_del_code, item_slno, item_id, item_barcode, item_stk, item_qty,
				item_rate, item_mrp, item_total)
				VALUES (its_cod, NOW(), ibill_custnam, ibill_refno, ibill_date, ibill_type, ibill_usrcod,ibill_cntrcod,
						ibill_shiftcod, iitem_del_code,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	(xpath('//item_barcode/text()', ixml))[1]::text,
					   	((xpath('//item_stk/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_qty/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_mrp/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_total/text()', ixml))[1]::text)::numeric);
		END LOOP;			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;

