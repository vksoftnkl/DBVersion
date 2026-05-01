ALTER TABLE public.sales_categories
    ADD CONSTRAINT fkey_comp_id FOREIGN KEY (category_group)
    REFERENCES public.companys (comp_id) MATCH SIMPLE
    ON UPDATE NO ACTION
    ON DELETE NO ACTION;
    
CREATE INDEX idx_fkey_comp_id
    ON public.sales_categories USING btree
    (category_group ASC NULLS LAST)
    TABLESPACE pg_default;    


update dropdown_list SET dropdown_sql = $$SELECT
	AGC.group_id, AGC.group_name, AGC.group_short
FROM
	acc_groups AG
	INNER JOIN acc_groups AGC ON AGC.group_id = ANY(string_to_array(AG.sub_group_codes,',')::int[])
WHERE
	AG.status = true AND AG.group_id IN (49,53) 
ORDER BY
	AG.group_name;$$
WHERE dropdown_id = 5032;

--delete and add report 730
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (730, $$Item Exchange History$$, null, $$--step1 (select opening && transaction)

WITH myconstants (item_id, unit_id, ob_qty) AS (
	SELECT
		RATE.item_id, RATE.unit_id, COALESCE(SUM(-DEL.item_qty), 0)
	FROM
		public.item_unit_rates RATE
		LEFT JOIN public.delivery DEL ON DEL.acc_year = 'iacc_year' AND DEL.item_id = RATE.item_id AND DEL.unit_id = RATE.unit_id AND DEL.del_date::date < 'ifrom_date' AND
				  DEL.company_id = icompany_id AND DEL.voucher_code IN (37,38) AND DEL.godown_id != iledger_code
		LEFT JOIN public.acc_voucher_header AVH ON AVH.trans_id = DEL.voucher_no AND AVH.ledger_code = iledger_code
	WHERE
		RATE.item_id = iitem_id AND RATE.unit_id = iunit_id
	GROUP BY
		RATE.item_id, RATE.unit_id),
DELIVERY AS (
	SELECT
		DEL.voucher_no, DEL.del_date, VT.voucher_short, DEL.voucher_refno, LEDGER.ledger_ename,
		GDN.ledger_ename AS godown_name,  SUM(DEL.item_qty) AS item_qty
	FROM
		public.delivery DEL
		INNER JOIN public.acc_voucher_types VT ON VT.voucher_id = DEL.voucher_code
		INNER JOIN public.acc_voucher_header AVH ON AVH.trans_id = DEL.voucher_no
		INNER JOIN public.acc_ledgers LEDGER ON LEDGER.ledger_code = AVH.ledger_code
		INNER JOIN public.acc_ledgers GDN ON GDN.ledger_code = DEL.godown_id		
	WHERE
		DEL.acc_year = 'iacc_year' AND DEL.godown_id != iledger_code AND
		DEL.del_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
		DEL.item_id = iitem_id AND DEL.unit_id = iunit_id AND
		DEL.company_id = icompany_id AND
		DEL.voucher_code IN (37,38) AND
		AVH.ledger_code = iledger_code
	GROUP BY
		DEL.voucher_no, DEL.del_date, LEDGER.ledger_ename,
		GDN.ledger_ename, VT.voucher_short, DEL.voucher_refno
ORDER BY
	DEL.del_date, DEL.voucher_no
)		

--step2 (union selected statements)

SELECT
	0 AS voucher_no, 'ifrom_date', 'Opening' AS voucher_desc, '' AS voucher_refno, 0 AS in_qty, 
	0 AS out_qty, OB.ob_qty AS cb_qty
FROM
	myconstants OB

UNION

SELECT
	DEL.voucher_no, DEL.del_date, DEL.voucher_short, DEL.voucher_refno,	
	CASE WHEN DEL.item_qty > 0 THEN DEL.item_qty ELSE 0 END AS in_qty, 
	CASE WHEN DEL.item_qty < 0 THEN -DEL.item_qty ELSE 0 END AS out_qty,	
	(SUM(-DEL.item_qty) OVER (ORDER BY DEL.del_date, DEL.voucher_no) + OB.ob_qty) AS cb_qty
FROM	
	myconstants OB
	INNER JOIN DELIVERY DEL ON true
GROUP BY
	DEL.voucher_no, DEL.del_date, DEL.voucher_short,
	DEL.voucher_refno, OB.ob_qty, DEL.item_qty
ORDER BY
	2, 1;$$, $$QtRPT$$, null, -1, null, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (731, $$Claim Summary$$, null, $$SELECT CUST.cust_id, CUST.cust_ename, CUST.cust_eadd2, SUM(DET.ret_qty), SUM(DET.ret_amount)
	FROM public.expiry_return_detail DET
		 INNER JOIN public.item_master ITEM ON ITEM.item_id = DET.ret_item_id
		 INNER JOIN public.expiry_return RET ON RET.expret_id = DET.ret_id
		 INNER JOIN public.customers CUST ON CUST.cust_id = RET.customer_id
		 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
	WHERE RET.status = TRUE AND RET.expret_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND DET.ret_status = 'Confirmed' AND
		  CASE WHEN igroup_id != 0 THEN ITEM.item_group_id = igroup_id ELSE RET.status = TRUE END AND		  		  
		  CASE WHEN iarea_id != 0 THEN CUST.area_id = iarea_id ELSE RET.status = TRUE END AND
		  CASE WHEN icity_id != 0 THEN AREA.city_id = icity_id ELSE RET.status = TRUE END AND
		  CASE WHEN icompany_id != 0 THEN ITEM.item_comp_id = icompany_id ELSE RET.status = TRUE END
	GROUP BY CUST.cust_id, CUST.cust_ename, CUST.cust_eadd2
	ORDER BY CUST.cust_ename;$$, $$QtRPT$$, null, -1, null, true, null);
	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	1,	$$DateTime$$,	$$Date$$,	33.47,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	2,	$$Text$$,	$$Type$$,	18.62,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	3,	$$Text$$,	$$No.$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	4,	$$NumberTS$$,	$$In$$,	15.27,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	5,	$$NumberTS$$,	$$Out$$,	12.97,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	730,	6,	$$NumberTS$$,	$$CB$$,	19.66,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	731,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	731,	1,	$$Text$$,	$$Customer$$,	29.901,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	731,	2,	$$Text$$,	$$Place$$,	27.525,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	731,	3,	$$Text$$,	$$Qty$$,	21.386,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	731,	4,	$$NumericTS$$,	$$Total$$,	21.188,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
		
--delete and add report 731


delete from user_menus where menu_id = 146;
delete from menu_master where menu_id = 146;
update menu_master set menu_name = 'Stock Exchange' WHERE menu_id = 145;

ALTER TABLE public.item_group_master
    ADD COLUMN item_tax_claim boolean;
    

--insert table 568
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (568, 'Claim Detail', null);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1412,	568,	0,	$$claim_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1413,	568,	1,	$$Date$$,	5.75,	$$t$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1414,	568,	2,	$$Customer$$,	15.12,	$$t$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1415,	568,	3,	$$Place$$,	9.96,	$$f$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1416,	568,	4,	$$Item$$,	18.66,	$$t$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1417,	568,	5,	$$Pack$$,	4.50,	$$t$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1418,	568,	6,	$$M.R.P$$,	4.28,	$$t$$,	$$f$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1419,	568,	7,	$$Qty$$,	5.16,	$$t$$,	$$t$$,	0,	$$f$$,	9,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1420,	568,	8,	$$B.Price$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	9,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1421,	568,	9,	$$Price$$,	5.83,	$$t$$,	$$t$$,	0,	$$f$$,	10,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1422,	568,	10,	$$Dis %$$,	4.87,	$$t$$,	$$t$$,	0,	$$f$$,	0,	9);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1423,	568,	11,	$$Disc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1424,	568,	12,	$$Tax %$$,	9.96,	$$f$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1425,	568,	13,	$$Tax$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1426,	568,	14,	$$Total$$,	7.01,	$$t$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1427,	568,	15,	$$Batch No$$,	6.27,	$$t$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1428,	568,	16,	$$Batch Date$$,	6.49,	$$t$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1429,	568,	17,	$$Exp.Date$$,	5.31,	$$t$$,	$$f$$,	0,	$$f$$,	0,	10);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1430,	568,	18,	$$Type$$,	7.67,	$$t$$,	$$f$$,	0,	$$f$$,	0,	10);
	

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (179, 5, 'Claim Management', null, false, 14, null, null, null, null);




DROP FUNCTION public.fstock_transfer;

CREATE OR REPLACE FUNCTION public.fstock_transfer(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_code integer DEFAULT NULL::integer,
	itransfer_no character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	itransfer_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	itotal_value numeric DEFAULT NULL::numeric,
	ienable_loading boolean DEFAULT NULL::boolean,
	iload_loadmanid character varying DEFAULT NULL::character varying,
	iload_driverid character varying DEFAULT NULL::character varying,
	iload_vehicleid character varying DEFAULT NULL::character varying,
	iload_supervisorid character varying DEFAULT NULL::character varying,
	iloading_charge numeric DEFAULT NULL::numeric,
	iunload_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ienable_unloading boolean DEFAULT NULL::boolean,
	iunload_loadmanid character varying DEFAULT NULL::character varying,
	iunload_supervisorid character varying DEFAULT NULL::character varying,
	iunloading_charge numeric DEFAULT NULL::numeric,
	iregional boolean DEFAULT NULL::boolean,
	iremarks text DEFAULT NULL::text,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	idetailxml character varying DEFAULT NULL::character varying,
	iledger_code integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE transferid  BIGINT;
DECLARE voucherslno BIGINT;
DECLARE ixml        XML;
DECLARE batchxml    XML;

DECLARE temprow     RECORD;
DECLARE stkarray    BIGINT[];
DECLARE transferqty NUMERIC DEFAULT 0;
DECLARE balanceqty  NUMERIC DEFAULT 0;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_id, ITEM.batch_config, RATE.max_price, UNIT.unit_weight, ITEM.item_tname, ITEM.item_ename,
			CASE WHEN ITEM.add_cooly THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			RATE.unit_id, RATE.cost_price, RATE.sales_pricea, UNIT.unit_desc, ITEM.allow_negative_stock,
			STK.stock, STK.godown_id, STK.godown_name
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				 LEFT JOIN LATERAL (
					SELECT SUM(STK.stock) AS stock, GDN.godown_id, GDN.godown_name
						FROM public.stocks STK
							 INNER JOIN public.godowns GDN ON GDN.godown_id = STK.godown_id
						WHERE STK.acc_year = iacc_year AND STK.company_id = icompany_id AND
							  STK.item_id = RATE.item_id AND STK.unit_id = RATE.unit_id AND
							  STK.godown_id = CASE WHEN ivoucher_code > 0 THEN ivoucher_code ELSE RATE.godown_id END
						GROUP BY GDN.godown_id, GDN.godown_name
				) STK ON true
			WHERE
				ITEM.item_id = ivoucher_no AND CASE WHEN iuser_id > 0 THEN RATE.unit_id = iuser_id ELSE RATE.unit_slno = 0 END;
	RETURN NEXT icursor;

	ELSIF (iflag = 3) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT coalesce(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code);
			itransfer_no = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, ivoucher_code, ivoucher_no, voucherslno, itransfer_date::date,						
						itransfer_no, itransfer_date, itransfer_no, 0, iledger_code, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - DLVRY.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;

			DELETE FROM public.stock_transfer_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.stock_transfer WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = itransfer_date, bill_date = itransfer_date, ledger_code = iledger_code,
					user_id	= iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.stock_transfer(
			voucher_no, acc_year, voucher_code, company_id, transfer_date, transfer_no, items_count, bags_count,
			total_weight, enable_loading, load_loadmanid, load_driverid, load_vehicleid, load_supervisorid,
			loading_charge, enable_unloading, unload_date, unload_loadmanid, unload_supervisorid,
			unloading_charge, remarks, completed, status, user_id, counter, total_value)
			VALUES (ivoucher_no, iacc_year, ivoucher_code, icompany_id, itransfer_date, itransfer_no,
					iitems_count, ibags_count, itotal_weight, ienable_loading, string_to_array(iload_loadmanid, ',')::int[],
					string_to_array(iload_driverid, ',')::int[], string_to_array(iload_vehicleid, ',')::int[],
					string_to_array(iload_supervisorid, ',')::int[], iloading_charge, ienable_unloading,
					iunload_date, string_to_array(iunload_loadmanid, ',')::int[], string_to_array(iunload_supervisorid, ',')::int[],
					iunloading_charge, iremarks, true, true, iuser_id, icounter, itotal_value) RETURNING transfer_id INTO transferid;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				transferqty = ((xpath('//item_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				
				SELECT
					CASE WHEN array_to_string(STOCK.stock_id,',') = '' THEN ARRAY[max_stockid] ELSE stock_id END
					INTO stkarray
					FROM (SELECT
							array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date) AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  godown_id = ((xpath('//from_godown/text()', ixml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END
							) STOCK;
							
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
						(SELECT
						 	ivoucher_no, iacc_year, itransfer_date, icompany_id, 'Opn',
						 	(xpath('//item_eancode/text()', ixml))[1],
							((xpath('//from_godown/text()', ixml))[1]::text)::integer,
						 	((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
						 	cost_price, sales_pricea,
						 	((xpath('//max_price/text()', ixml))[1]::text)::numeric, 0
							FROM item_unit_rates
							WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer)
							RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;					
						
				FOR temprow IN
        			SELECT * FROM stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (transferqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = transferqty;
						transferqty = 0;
					ELSE
						balanceqty = temprow.stock;
						transferqty = transferqty - temprow.stock;
					END IF;
					
					INSERT INTO public.stock_transfer_details(
						voucher_no, transfer_id, acc_year, item_slno, item_eancode, item_id, unit_id,
						item_weight, from_godown, to_godown, item_qty, curr_stock, max_price, stock_id,
						batch_date, batch_no, serial_no, expiry_date, cooly, cooly_amt, status,
						cost_price, sales_price)
						VALUES (ivoucher_no, transferid, iacc_year, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							  	(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
							  	((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//item_weight/text()', ixml))[1]::text)::numeric,
							  	((xpath('//from_godown/text()', ixml))[1]::text)::integer, ((xpath('//to_godown/text()', ixml))[1]::text)::integer,
							   	balanceqty, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric, ((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							   	temprow.stock_id, temprow.batch_date,temprow.batch_no, temprow.serial_no,
							   	temprow.expiry_date, ((xpath('//cooly/text()', ixml))[1]::text)::numeric,
							   	((xpath('//cooly_amt/text()', ixml))[1]::text)::numeric, true,
							   	((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							   	((xpath('//sales_price/text()', ixml))[1]::text)::numeric);
				EXIT WHEN transferqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
					
		--source godown stock updates
		UPDATE public.stocks
			SET stock = (stock - TRANSFER.item_qty)
			FROM (SELECT stock_id, SUM(item_qty) AS item_qty FROM public.stock_transfer_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) TRANSFER
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = TRANSFER.stock_id;
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, itransfer_date, itransfer_date, icompany_id, ivoucher_code, itransfer_no,
			 	itransfer_no, ST.stock_id, ST.from_godown, ST.item_id, ST.unit_id, -ST.item_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id
				WHERE
					ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);
		--source godown stock updates
		
		--desitination godown stock (sinivasan maligai)
		/*INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
			(SELECT 
			 	ivoucher_no, iacc_year, itransfer_date, icompany_id, ST.transfer_detail_id, itransfer_no,
			 	ST.item_eancode, ST.to_godown, STK.item_id, STK.unit_id, (ST.item_qty*IUR.child_conversion)::DECIMAL(15,2),
			 	(STK.cost_price/coalesce(IUR.child_conversion,1))::DECIMAL(15,2),
			 	STK.sales_pricea, STK.sales_priceb, STK.sales_pricec, STK.max_price, STK.min_price,
			 	(STK.pur_price_wot/coalesce(IUR.child_conversion,1))::DECIMAL(15,2), STK.batch_date, STK.batch_no, STK.serial_no, STK.expiry_date, STK.remarks
			 	FROM
					public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id
			 		LEFT JOIN LATERAL (
						SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion
							FROM public.item_unit_rates IUR
							     INNER JOIN public.godowns GDN ON GDN.godown_id = ST.to_godown
							WHERE item_id = STK.item_id
							ORDER BY IUR.unit_slno DESC LIMIT 1
					) IUR ON TRUE
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);	*/	
				
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
			(SELECT 
			 	ivoucher_no, iacc_year, itransfer_date, icompany_id, ST.transfer_detail_id, itransfer_no,
			 	ST.item_eancode, ST.to_godown, STK.item_id, STK.unit_id, ST.item_qty, STK.cost_price,
			 	STK.sales_pricea, STK.sales_priceb, STK.sales_pricec, STK.max_price, STK.min_price,
			 	STK.pur_price_wot, STK.batch_date, STK.batch_no, STK.serial_no, STK.expiry_date, STK.remarks
			 	FROM
					public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id			 		
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);

		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, itransfer_date, itransfer_date, icompany_id, ivoucher_code, itransfer_no, 
			 	itransfer_no, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM public.stock_transfer_details STD
			 		 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = STD.transfer_detail_id AND STK.voucher_no = STD.voucher_no
			 	WHERE STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no);
				
	OPEN icursor FOR
	SELECT itransfer_no AS transfer_no, ivoucher_no AS voucher_no;
	RETURN NEXT icursor;

	ELSIF (iflag = 4)	--Select Stock Transfer
	THEN
		OPEN icursor FOR
		SELECT
			ST.*,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(ST.load_loadmanid)) AS loadman_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.load_driverid[1]) AS driver_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.load_supervisorid[1]) AS supervisor_name,
			(SELECT vehicle_no FROM vehicle_list WHERE vehicle_id = ST.load_vehicleid[1]) AS vehicle_no,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(ST.unload_loadmanid)) AS unloadman_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.unload_supervisorid[1]) AS unloadsupervisor_name
			FROM
				public.stock_transfer ST
			WHERE
				ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 5)	--transfer detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_tname, ITEM.item_ename, ST.item_eancode, ST.item_id, ST.unit_id, ST.item_weight,
			   ST.from_godown, ST.to_godown, SUM(ST.item_qty) AS item_qty, ST.curr_stock, ST.max_price,
			   ST.cooly, ST.cooly_amt, ITEM.batch_config,  UNIT.unit_desc, ITEM.allow_negative_stock,
			   FGDN.ledger_ename AS fgodown_name, TGDN.ledger_ename AS tgodown_name, ST.cost_price, ST.sales_price
			FROM
				public.stock_transfer_details ST
				INNER JOIN public.item_master ITEM ON ITEM.item_id = ST.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = ST.unit_id
				INNER JOIN public.acc_ledgers FGDN ON FGDN.ledger_code = ST.from_godown
				INNER JOIN public.acc_ledgers TGDN ON TGDN.ledger_code = ST.to_godown
			WHERE
				ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no
			GROUP BY
				ST.item_eancode, ST.item_id, ST.unit_id, ST.item_weight, ST.from_godown, ST.to_godown,
				ST.curr_stock, ST.max_price, ST.cooly, ST.cooly_amt, ITEM.batch_config, ITEM.item_tname,
				ITEM.item_ename, UNIT.unit_desc, FGDN.ledger_ename, TGDN.ledger_ename, ST.item_slno,
				ITEM.allow_negative_stock, ST.cost_price, ST.sales_price
			ORDER BY
				ST.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, STD.batch_no, STD.serial_no, STD.batch_date, STD.expiry_date,
			STD.from_godown, STD.unit_id, UNIT.unit_desc, SUM(STD.item_qty) AS item_qty, STD.item_slno,
			array_to_string(array_agg(STD.stock_id), '#') AS stock_data, SUM(STK.stock+STD.item_qty) AS stock
			FROM
				public.stock_transfer_details STD
				INNER JOIN public.godowns GDN ON GDN.godown_id = STD.from_godown
				INNER JOIN public.units UNIT ON UNIT.unit_id = STD.unit_id
				INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = STD.stock_id
			WHERE
				STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no
			GROUP BY
				GDN.godown_name, STD.batch_no, STD.serial_no, STD.batch_date, STD.expiry_date,
				STD.from_godown, STD.unit_id, UNIT.unit_desc, STD.item_slno
			ORDER BY
				STD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--delete transfer
	THEN
		UPDATE public.stocks
			SET stock = (stock - DLVRY.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;

		UPDATE public.stock_transfer_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.stock_transfer SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--godown name
	THEN
		OPEN icursor FOR
		SELECT
			LEDGER.ledger_code, LEDGER.ledger_ename, STK.stock
			FROM acc_ledgers LEDGER
				 LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = iitems_count AND
					 		  unit_id = ibags_count AND godown_id = ivoucher_no
				) STK ON true
			WHERE LEDGER.ledger_code = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)		--select ledger detail
	THEN
		OPEN icursor FOR
		SELECT ledger_tname, ledger_ename, ledger_tadd1, ledger_eadd1, ledger_tadd2,ledger_eadd2
			FROM public.acc_ledgers
			WHERE ledger_code = icompany_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fitem_group_master;

CREATE OR REPLACE FUNCTION public.fitem_group_master(
	iflag integer,
	iitem_group_id integer DEFAULT NULL::integer,
	iitem_group_name character varying DEFAULT NULL::character varying,
	iitem_group_short character varying DEFAULT NULL::character varying,
	iitem_group_sort integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	iitem_tax_claim boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE ixml   	    XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.item_group_master WHERE item_group_id = iitem_group_id)
		THEN
			INSERT INTO public.item_group_master
				(item_group_name, item_group_short, item_group_sort, status, item_tax_claim)
				VALUES (iitem_group_name, iitem_group_short, iitem_group_sort, true, iitem_tax_claim)
				RETURNING item_group_id INTO iitem_group_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>5, ilog_keyno=>iitem_group_id) INTO source_json;
			
			UPDATE public.item_group_master
				SET item_group_name = iitem_group_name, item_group_short = iitem_group_short,
					item_group_sort = iitem_group_sort, modified_on = NOW(), item_tax_claim = iitem_tax_claim
				WHERE item_group_id = iitem_group_id;

			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;

		OPEN icursor FOR 
		SELECT iitem_group_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.item_group_master WHERE item_group_id = iitem_group_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.item_group_master SET status = false WHERE item_group_id = iitem_group_id RETURNING item_group_name INTO iitem_group_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM public.item_group_master WHERE lower(item_group_name) = lower(iitem_group_name) AND item_group_id != iitem_group_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select group discounts
	THEN
		OPEN icursor FOR
		SELECT
			IGROUP.item_group_id, IGROUP.item_group_name, IGROUP.pricea_discount, IGROUP.priceb_discount,
			IGROUP.pricec_discount
			FROM
				item_master ITEM
				INNER JOIN item_categories BRAND ON BRAND.category_id = ITEM.item_category
		 		INNER JOIN item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			WHERE
				BRAND.category_id = iitem_group_id
			GROUP BY
				IGROUP.item_group_id, IGROUP.item_group_name, IGROUP.pricea_discount, IGROUP.priceb_discount,
				IGROUP.pricec_discount
			ORDER BY
				IGROUP.item_group_sort;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--save group price
	THEN
		FOREACH ixml in array xpath('//ItemGroupList', XMLPARSE(CONTENT iitem_group_name))
		LOOP
			UPDATE item_group_master
				SET pricea_discount = ((xpath('//pricea/text()', ixml))[1]::text)::numeric,
					priceb_discount = ((xpath('//priceb/text()', ixml))[1]::text)::numeric,
					pricec_discount = ((xpath('//pricec/text()', ixml))[1]::text)::numeric
				WHERE item_group_id = ((xpath('//group_id/text()', ixml))[1]::text)::int;
		END LOOP;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;



/*24.08.2023*/
DELETE FROM public.grid_columns WHERE grid_id = 720;
DELETE FROM public.grid_details WHERE grid_id = 720;
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (720, $$ItemOrders Vs Customers $$, null, $$SELECT SOD.item_id, SOD.unit_id, ITM.item_ename, UNIT.unit_desc, SUM(SOD.item_qty-SOD.item_del_qty) AS order_qty, STK.stock, (STK.stock - SUM(SOD.item_qty-SOD.item_del_qty)) AS balance,
	   SUM((SOD.item_qty-SOD.item_del_qty) * UNIT.unit_weight) AS weight
	FROM public.sales_order_details SOD
		 inner join public.sales_orders SO ON SO.voucher_no = SOD.voucher_no
		 inner join public.customers CUST ON CUST.cust_id = SO.so_cust_id
		 inner join public.item_master ITM ON ITM.item_id = SOD.item_id
		 inner join public.units UNIT ON UNIT.unit_id = SOD.unit_id
		 left join lateral(
			 select sum(stock) as stock from public.stocks where acc_year = 'iacc_year' AND item_id = SOD.item_id AND unit_id = SOD.unit_id
		 ) STK on true
	WHERE SOD.acc_year = 'iacc_year' AND SO.acc_year = 'iacc_year' AND SOD.so_completed = false AND SO.status = true AND
		  CASE WHEN 'iarea_id' != '' THEN SO.voucher_no = ANY(string_to_array('ivoucher_list',',')::bigint[]) ELSE SO.status = true END
	GROUP BY SOD.item_id, SOD.unit_id, ITM.item_ename, UNIT.unit_desc, STK.stock, UNIT.unit_weight
	HAVING CASE WHEN 'istock' = 'Short' THEN SUM(SOD.item_qty-SOD.item_del_qty) > STK.stock ELSE SOD.item_id > 0 END
	ORDER BY ITM.item_ename;$$, $$QtRPT$$, null, -1, null, true, null);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	0,	$$Text$$,	$$Item#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	1,	$$Text$$,	$$Unit#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	2,	$$Text$$,	$$Item Name$$,	45.040,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	3,	$$Text$$,	$$Packing$$,	15.87,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	4,	$$Number$$,	$$Ord$$,	11.310,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	5,	$$Number$$,	$$Stk$$,	12.897,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	6,	$$Number$$,	$$Bal$$,	14.484,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	7,	$$Number$$,	$$Weight$$,	16.270,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (732, $$unBilled Customers$$, null, $$SELECT cust_id, cust_ename, cust_eadd1, cust_eadd2, cust_phone1, cust_phone2
	FROM public.customers
	WHERE active_status = true AND status = true AND cust_id NOT IN (SELECT sale_cust_id FROM public.sales WHERE acc_year = 'iacc_year' AND del_taken = false AND status = true) AND
	CASE WHEN 'iarea_list' != '' THEN area_id = ANY(string_to_array('iarea_list',',')::integer[]) ELSE status = true END AND
	CASE WHEN icust_type != 0 THEN cust_type = icust_type ELSE status = true END
	ORDER BY cust_id;$$, $$QtRPT$$, null, -1, null, true, null);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	1,	$$Text$$,	$$Customer$$,	28.647,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	2,	$$Text$$,	$$Address$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	3,	$$Text$$,	$$Place$$,	23.653,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	4,	$$Text$$,	$$Mobile No1$$,	22.865,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	732,	5,	$$Text$$,	$$Mobile No2$$,	24.836,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
ALTER TABLE price_levels ADD COLUMN level_admin boolean;
UPDATE price_levels SET level_admin = false;

INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (89, $$Accept only Total Amount as Receipt Amount$$, $$Yes$$);

DROP FUNCTION public.fsales_packdtl;

CREATE OR REPLACE FUNCTION public.fsales_packdtl(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ibill_refno character varying DEFAULT NULL::character varying,
	ibill_del boolean DEFAULT NULL::boolean,
	ipacked_by character varying DEFAULT NULL::character varying,
	isupervisor_id character varying DEFAULT NULL::character varying,
	iunit_xml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;

BEGIN
	IF (iflag = 1)		--employee list
	THEN
		OPEN icursor FOR
		SELECT emp_name, emp_photo FROM public.employee_master WHERE emp_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--bill detail
	THEN
		OPEN icursor FOR
		SELECT SAL.bill_refno, SAL.sales_valid, SAL.sale_type, CUST.cust_tname, CUST.cust_tadd1, CUST.cust_tadd2, SAL.voucher_no, SAL.status, SAL.del_date, SAL.bill_del,
			   SAL.packed_by[1] AS packed_by, SAL.supervisor_id[1] AS supervisor_id, EMP.emp_name, EMP.emp_photo, AREA.distance_km
			FROM public.sales SAL
				 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN public.employee_master EMP ON EMP.emp_id = SAL.packed_by[1]
		    WHERE SAL.acc_year = iacc_year AND SAL.bill_refno = ibill_refno AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--unit detail
	THEN
		OPEN icursor FOR
		SELECT unit_id, unit_desc, unit_remarks, unit_weight, (unit_loading*2) AS loading_charge
			FROM public.units WHERE is_packunit = true AND status = true
			ORDER BY unit_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--update sales
	THEN
		UPDATE public.sales
			SET bill_del = ibill_del, del_taken = ibill_del, del_date = NOW(),
				packed_by = string_to_array(ipacked_by,',')::int[], supervisor_id = string_to_array(isupervisor_id,',')::int[]
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		--DELETE FROM public.sale_dtl_pack WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		FOREACH ixml in array xpath('//UnitList', XMLPARSE(CONTENT iunit_xml))
		LOOP
			INSERT INTO public.sale_dtl_pack(
				acc_year, voucher_no, bill_refno, unit_id, unit_count, pack_time, loading_chrg, freight_chrg)
				VALUES (iacc_year, ivoucher_no, ibill_refno, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_count/text()', ixml))[1]::text)::integer, NOW(),
					   ((xpath('//loading_chrg/text()', ixml))[1]::text)::numeric,
					   ((xpath('//freight_chrg/text()', ixml))[1]::text)::numeric);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select packing list
	THEN
		OPEN icursor FOR
		SELECT unit_id, unit_count
			FROM public.sale_dtl_pack
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--freight detail
	THEN
		OPEN icursor FOR
		SELECT UNIT.unit_id, FRT.freight_chrg
			FROM public.units UNIT
				 LEFT JOIN public.freight_charges FRT ON UNIT.unit_weight BETWEEN FRT.from_weight AND FRT.to_weight AND ivoucher_no BETWEEN FRT.from_km AND FRT.to_km
			WHERE UNIT.is_packunit = true
			ORDER BY UNIT.unit_id;
		RETURN NEXT icursor;

	END IF;
END;
$BODY$;


--function sales order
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
			CUST.cust_id, CUST.area_id, CON.contract_id, CUST.cust_type, CUST.freight_charge, CUST.cooly, CUST.overdue_billing,
			CUST.allow_promotion, CUST.allow_loyalty, CUST.price_level, CUST.debit_allowed, CUST.allow_discount,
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
						WHERE acc_year = iacc_year AND ledger_code = iso_cust_id AND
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
				CUST.area_id, CUST.cust_type, CON.contract_id, CUST.freight_charge, CUST.cooly,
				CUST.allow_promotion, CUST.allow_loyalty, CUST.overdue_billing, CUST.price_level,
				CUST.debit_allowed, CUST.allow_discount, CUST.debit_limit, CUST.bills_limit;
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
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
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
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id) x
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
			salesman_id, enable_loading, enable_freight, enable_loyalty, enable_promotion, items_count,
			bags_count, gross_amt, item_disc_amt, sch_disc_amt, bill_sch_disc, item_tax_amt, cess_amt,
			item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge, round_off,
			payable_amt, print_count, so_completed, so_canceled, status, user_id, counter, remarks, total_weight,
			packed_by, quick_del)
			VALUES (ivoucher_no, iacc_year, icompany_id, iso_no, iso_refno, iso_date, idelivery_date,
					iso_cust_id, icust_name, icust_place, icust_phone, iorder_id, iorder_date, iprice_level,
					string_to_array(isalesman_id,',')::int[], ienable_loading, ienable_freight, ienable_loyalty,
					ienable_promotion, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
					ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
					icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ipayable_amt, iprint_count,
					false, false, true, iuser_id, icounter, iremarks, itotal_weight,
					string_to_array(ipacked_by,',')::int[], iquick_del)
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
			SO.*, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1,
			(SELECT CASE WHEN SO.salesman_id IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN SO.packed_by IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name
			FROM public.sales_orders SO
				 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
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
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 12, so_date, so_refno, payable_amt, so_cust_id, current_date, iremarks, user_id, iuser_id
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
		SELECT case when iregional then ITEM.item_tname else ITEM.item_ename end as item_name, sum(STK.stock) as stock
			FROM public.item_master ITEM
				 LEFT JOIN stocks STK ON STK.acc_year = iacc_year AND STK.item_id = ITEM.item_id
			WHERE ITEM.item_id = ivoucher_no
			GROUP BY ITEM.item_tname, ITEM.item_ename;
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
			   (SOD.item_qty - SOD.item_del_qty) AS item_qty, SOD.supply_qty, SOD.item_rate, SOD.max_price,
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
		SELECT CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name, COUNT(SO.*) AS so_count, (SUM(SOD.item_weight)/1000)::DECIMAL(15,2) AS so_weight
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
		ORDER BY CITY.city_name, AREA.area_sort;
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
		UPDATE public.sales_orders SET delivery_status = (CASE WHEN delivery_status = true THEN false ELSE true END)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
	
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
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
		
	END IF;
END;
$BODY$;

--function fusersettings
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
		SELECT USR.*, ULH.log_counter, PS.session_id
			FROM public.users_list USR
				 LEFT JOIN LATERAL (
					 SELECT log_counter
					 	FROM public.login_history WHERE log_usernam = USR.user_name AND log_outdate is null LIMIT 1
					) ULH ON true
				 LEFT JOIN public.pos_sessions PS ON PS.cashier_code = iuser_name AND PS.status = true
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
		SELECT lpad((count(*)+1)::text, 7, '0') INTO iuser_type FROM public.login_history WHERE log_usernam = iuser_name;
	
		INSERT INTO public.login_history(log_usernam, log_counter, log_indate, log_outdate, log_keyno)
			VALUES (iuser_name, iuser_password, current_timestamp, null, iuser_type);
			
		OPEN icursor FOR
		SELECT iuser_type AS login_key;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--logout history
	THEN
		UPDATE public.login_history
			SET log_outdate = current_timestamp
			WHERE log_keyno = iuser_name;
			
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
		
	ELSIF (iflag = 16)	--version info
	THEN
		OPEN icursor FOR
		SELECT version_no FROM version_update ORDER BY update_date DESC, update_time DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--logout from all
	THEN
		UPDATE public.login_history
			SET log_outdate = current_timestamp
			WHERE log_usernam = (SELECT user_name FROM public.users_list WHERE user_id = iuser_id);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 18)	--active price levels
	THEN
		OPEN icursor FOR
		SELECT COUNT(*) FROM public.price_levels WHERE level_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--price levels
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name, level_uname,
			   case when level_status = true then 'Y' else 'N' end AS level_status,
			   case when level_admin = true then 'Y' else 'N' end AS level_admin
		   FROM public.price_levels
		   ORDER BY level_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 20)	--update price levels
	THEN
		FOREACH ixml in array xpath('//LEVELDATA', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE public.price_levels
				SET level_name = (xpath('//level_name/text()', ixml))[1]::text,
					level_uname = (xpath('//level_uname/text()', ixml))[1]::text,
					level_status = CASE WHEN (xpath('//level_status/text()', ixml))[1]::text = 'Y' THEN true ELSE false END,
					level_admin = CASE WHEN (xpath('//level_admin/text()', ixml))[1]::text = 'Y' THEN true ELSE false END
				WHERE level_id = ((xpath('//level_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--function fcommondetail
DROP FUNCTION public.fcommondetail;

CREATE OR REPLACE FUNCTION public.fcommondetail(
	iflag integer DEFAULT NULL::integer,
	icompany integer DEFAULT NULL::integer,
	iuniquecode bigint DEFAULT NULL::bigint,
	idatetime timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iregional boolean DEFAULT NULL::boolean,
	iaccyear character varying DEFAULT NULL::character varying,
	ivouchercode integer DEFAULT NULL::integer,
	iuserid integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE unitno        integer DEFAULT 0;
DECLARE ledgerbalance numeric DEFAULT 0;

BEGIN	
	IF (iflag = 14) --active company List	//used
	THEN 		
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iFlag = 18) --Select Unit Of Measure	//used
	THEN 		
		OPEN icursor FOR	
		SELECT unit_id, concat(unit_desc, case when unit_weight > 0 then concat('-',unit_weight) end) FROM units WHERE status = true ORDER BY unit_desc;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --Select Print Style
	THEN 		
		OPEN icursor FOR
		SELECT print_style FROM acc_voucher_types WHERE voucher_id = iuniquecode;
		RETURN NEXT icursor;

	ELSIF (iflag = 22) --Select Units	//Used
	THEN 		
		OPEN icursor FOR
		SELECT unit_id, unit_desc FROM units ORDER BY unit_desc;
		RETURN NEXT icursor;

	ELSIF (iFlag = 23) --Select Godowns	//Used
	THEN 		
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM godowns WHERE status = true ORDER BY godown_sort;
		RETURN NEXT icursor;

	ELSIF (iflag = 25) --Select Invoice Categories	//used
	THEN 		
		OPEN icursor FOR
		SELECT category_id, category_name
			FROM sales_categories
			WHERE category_group = icompany AND category_status = 'Y'
			ORDER BY category_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 26) --Select item Units	//Used
	THEN 		
		OPEN icursor FOR
		SELECT RATE.unit_id, UNIT.unit_desc
			FROM item_unit_rates RATE
				 INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
			WHERE RATE.item_id = icompany
			ORDER BY RATE.unit_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 32) --invoice print styles //Used
	THEN 		
		OPEN icursor FOR
		SELECT style_id, style_name FROM print_styles WHERE voucher_type = 'Sales' AND active_status=true ORDER BY style_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 33) --price levels	//used
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name
			FROM public.price_levels
			WHERE level_status = true AND CASE WHEN icompany = 0 THEN level_admin = false ELSE level_status = true END
			ORDER BY level_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 34) --style sheets	//used
	THEN
		OPEN icursor FOR
		SELECT style_id, style_name FROM style_sheets ORDER BY style_id;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 35)	--select voucher type	//used
	THEN
		OPEN icursor FOR
		SELECT AVT.voucher_id, HDR.company_id
			FROM acc_voucher_header HDR
				 INNER JOIN acc_voucher_types AVT ON AVT.voucher_id = HDR.voucher_code
			WHERE HDR.acc_year = iaccyear AND HDR.trans_id = iuniquecode;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 36)	--change unit	//used
	THEN
		SELECT unit_slno INTO unitno FROM item_unit_rates WHERE item_id = iuniquecode AND unit_id = icompany;
		IF EXISTS (SELECT 1 FROM item_unit_rates WHERE item_id = iuniquecode AND unit_slno = unitno-1)
		THEN
			OPEN icursor FOR
			SELECT unit_id FROM item_unit_rates WHERE item_id = iuniquecode AND unit_slno = unitno-1;
		ELSE
			OPEN icursor FOR
			SELECT unit_id FROM item_unit_rates WHERE item_id = iuniquecode AND unit_slno < 10 ORDER BY unit_slno DESC LIMIT 1;
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 37)	--previous bill		//used
	THEN
		OPEN icursor FOR
		SELECT MAX(trans_id) AS voucher_no
			FROM acc_voucher_header
			WHERE acc_year = iaccyear AND voucher_code = ivouchercode AND company_id = icompany AND --user_id = iuserid AND
				  status = true AND CASE WHEN iuniquecode > 0 THEN trans_id < iuniquecode ELSE status = true END;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 38)	--next voucherno	//used
	THEN
		OPEN icursor FOR
		SELECT MIN(trans_id) AS voucher_no
			FROM acc_voucher_header
			WHERE acc_year = iaccyear AND voucher_code = ivouchercode AND company_id = icompany AND --user_id = iuserid AND
				  status = true AND trans_id > iuniquecode;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 39)	--item detail using barcode	//used
	THEN
		OPEN icursor FOR		
		SELECT EAN.item_id, EAN.item_unit
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(iaccyear) AND ITEM.item_comp_id IN (0, icompany);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 40)	--state list	//used
	THEN
		OPEN icursor FOR
		SELECT state_code, state_name FROM state_codes ORDER BY state_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 41) --all company list	//used
	THEN 		
		OPEN icursor FOR
		SELECT 0, 'All Company'
		UNION ALL
		SELECT comp_id, comp_name FROM companys	WHERE is_active = true
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 42) --supplier groups	//used
	THEN 		
		OPEN icursor FOR
		SELECT group_id, group_name FROM supplier_groups ORDER BY group_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 43) --customer types	//used
	THEN 		
		OPEN icursor FOR
		SELECT type_id, type_name FROM cust_types WHERE status=true ORDER BY type_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 44) --tax list	//used
	THEN 		
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM item_tax_master WHERE status=true ORDER BY tax_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 45) --tender types	//used
	THEN 		
		OPEN icursor FOR
		SELECT type_id, type_description FROM tender_types WHERE status=true ORDER BY type_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 46) --ledger closing balance	//used
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS total_balance
			FROM acc_vouchers
			WHERE acc_year = iaccyear AND ledger_code = iuniquecode AND
			      (CASE WHEN icompany = 0 THEN company_id > 0 ELSE company_id = icompany END) AND
				  bill_date < idatetime;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 47) --customer type closing balance	//used
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE -AV.amount END) AS total_balance
			FROM acc_vouchers AV
				 INNER JOIN customers CUST ON CUST.cust_id = AV.ledger_code
				 INNER JOIN cust_types CTYPE ON CTYPE.type_id = CUST.cust_type			
			WHERE AV.acc_year = iaccyear AND CTYPE.type_id = iuniquecode AND AV.status = true AND
				  CASE WHEN icompany = 0 THEN AV.company_id > 0 ELSE AV.company_id = icompany END AND
				  AV.bill_date < idatetime::date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 48) --bank list	//used
	THEN 		
		OPEN icursor FOR
		SELECT bank_id, CONCAT(bank_name, ' (', acc_number, ')') FROM bank_details WHERE status = true ORDER BY bank_name;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

--function sales return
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
	ireturn_type character varying DEFAULT NULL::character varying)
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
				FROM acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 6;
				
			SELECT CONCAT(voucher_short, '/', var_serialno) INTO ireturn_refno
				FROM acc_voucher_types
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
					unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
					VALUES (ivoucher_no, iacc_year, isr_date, icompany_id, ireturn_refno,
							(xpath('//item_eancode/text()', var_xml))[1],
							((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', var_xml))[1]::text)::numeric,
							((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric, 0)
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
							expiry_date, remarks)
							(SELECT
								ivoucher_no, iacc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
						 		((xpath('//godown_id/text()', var_xml))[1]::text)::integer, item_id, unit_id,
						 		0, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
						 		min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks
								FROM stocks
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
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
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
						(xpath('//service_item/text()', var_xml))[1]::text, true);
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
				SET stock = (stock + SRD.item_qty)
				FROM (SELECT SD.stock_id, sum(SD.item_qty*IUR.child_conversion) AS item_qty 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
					  		 INNER JOIN LATERAL (
							 	SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion
									FROM public.item_unit_rates IUR
							     		 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
								WHERE item_id = SD.item_id
								ORDER BY IUR.unit_slno DESC LIMIT 1
							 ) IUR ON TRUE
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;*/			
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
					ivoucher_no, iacc_year, isr_date, isr_date, icompany_id, 6, ireturn_refno, isale_refno, STK.stock_id,
			 		SRD.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price, STK.sales_pricea,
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
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select return
	THEN
		OPEN icursor FOR
		SELECT
			SR.*,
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
			RB.balance AS current_balance, AREA.distance_km, CUST.gst_type, CUST.state_code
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
		IF NOT EXISTS (SELECT 1 FROM sale_details WHERE voucher_no = isales_voucherno AND item_slno = isr_cust_id)
		THEN
			OPEN icursor FOR
			SELECT
				ITEM.item_id, ITEM.add_freight, RATE.max_price, RATE.unit_id, RATE.godown_id, GDN.godown_name,
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight, TAX.cess_perc, TAX.cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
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
			SELECT EAN.item_id, EAN.item_unit, ITEM.allow_sales_return, ITEM.item_ename
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id			
				WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(ireturn_refno);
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
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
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
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fcompany_master;

CREATE OR REPLACE FUNCTION public.fcompany_master(
	iflag integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	icomp_name character varying DEFAULT NULL::character varying,
	icomp_address1 character varying DEFAULT NULL::character varying,
	icomp_address2 character varying DEFAULT NULL::character varying,
	icomp_address3 character varying DEFAULT NULL::character varying,
	icomp_tname character varying DEFAULT NULL::character varying,
	icomp_taddress1 character varying DEFAULT NULL::character varying,
	icomp_taddress2 character varying DEFAULT NULL::character varying,
	icomp_taddress3 character varying DEFAULT NULL::character varying,
	icomp_short character varying DEFAULT NULL::character varying,
	icomp_tel character varying DEFAULT NULL::character varying,
	icomp_phone character varying DEFAULT NULL::character varying,
	icomp_mail character varying DEFAULT NULL::character varying,
	istate_name character varying DEFAULT NULL::character varying,
	iis_active boolean DEFAULT NULL::boolean,
	iwebsite_name character varying DEFAULT NULL::character varying,
	icomp_gst_no character varying DEFAULT NULL::character varying,
	icomp_pin character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	istylesheet_id integer DEFAULT NULL::integer,
	ibank_id integer DEFAULT NULL::integer,
	igst_applicable boolean DEFAULT NULL::boolean,
	itcs_applicable boolean DEFAULT NULL::boolean,
	icomp_default boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	ibill_greeting text DEFAULT NULL::text,
	ifssai_no text DEFAULT NULL::text,
	ipan_no text DEFAULT NULL::text,
	iprice_fixing text DEFAULT NULL::text,
	ieinvoice_applicable boolean DEFAULT NULL::boolean,
	ieinvoice_date date DEFAULT NULL::date,
	ieinvoice_incl_eway boolean DEFAULT NULL::boolean,
	ieway_applicable boolean DEFAULT NULL::boolean,
	ieway_date date DEFAULT NULL::date,
	ieway_inter_limit numeric DEFAULT NULL::numeric,
	ieway_intra_apl boolean DEFAULT NULL::boolean,
	ieway_intra_limit numeric DEFAULT NULL::numeric,
	inegstk_apl boolean DEFAULT NULL::boolean)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert (OR) update
	THEN
		IF NOT EXISTS (SELECT 1 FROM companys WHERE comp_id = icomp_id)
		THEN		
			INSERT INTO public.companys(
				comp_name, comp_address1, comp_address2, comp_address3, comp_tname, comp_taddress1,
				comp_taddress2, comp_taddress3, comp_short, comp_tel, comp_phone, comp_mail, state_name,
				is_active, website_name, comp_gst_no, comp_pin, state_code, stylesheet_id, bank_id,
				gst_applicable, tcs_applicable, bill_greeting, comp_default, fssai_no, pan_no, price_fixing,
				einvoice_applicable, comp_remarks, einvoice_date, eway_applicable, eway_date, eway_inter_limit,
				einvoice_incl_eway, eway_intra_apl, eway_intra_limit, negstk_apl)
				VALUES (icomp_name, icomp_address1, icomp_address2, icomp_address3, icomp_tname,
						icomp_taddress1, icomp_taddress2, icomp_taddress3, icomp_short, icomp_tel,
						icomp_phone, icomp_mail, istate_name, true, iwebsite_name, icomp_gst_no, icomp_pin,
						istate_code, istylesheet_id, ibank_id, igst_applicable, itcs_applicable,
						ibill_greeting, icomp_default, ifssai_no, ipan_no, iprice_fixing, ieinvoice_applicable, ' ',
					    ieinvoice_date, ieway_applicable, ieway_date, ieway_inter_limit, ieinvoice_incl_eway,
					   	ieway_intra_apl, ieway_intra_limit, inegstk_apl) RETURNING comp_id INTO icomp_id;
						
			SELECT style_id INTO ibank_id FROM print_styles WHERE voucher_code = 5 LIMIT 1;
			PERFORM public.fsales_categories(iflag:=1, icategory_name:='Default Sale Category', icategory_short:='',
											 icategory_status:='Y', icategory_group:=icomp_id, icategory_config:='N',
											 iinvoice_print_copies:=1, iinvoice_crprint_copies:=1,
											 iinvoice_no_type:='Continuous', istarting_billno:=-1,
											 iinvoice_print_style:=ibank_id,
											 iprint_style:=concat(ibank_id,',',ibank_id,',',ibank_id, ',',ibank_id));
											 
			SELECT coalesce(max(year_id),0)+1 INTO ibank_id FROM public.fiscal_years; 
			SELECT date_part('year', current_date) INTO istylesheet_id;
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id, voucher_no, cheques)
				VALUES (ibank_id, concat(istylesheet_id,'-', istylesheet_id+1),
						make_date(istylesheet_id,04,01), make_date(istylesheet_id+1,03,31), icomp_id, null, null);
											 
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>24, ilog_keyno=>icomp_id, ilog_keyname=>icomp_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>24, ilog_keyno=>icomp_id) INTO source_json;
			
			UPDATE public.companys
				SET comp_name = icomp_name, comp_address1 = icomp_address1, comp_address2 = icomp_address2,
					comp_address3 = icomp_address3, comp_tname = icomp_tname, comp_taddress1 = icomp_taddress1,
					comp_taddress2 = icomp_taddress2, comp_taddress3 = icomp_taddress3, comp_short = icomp_short,
					comp_tel = icomp_tel, comp_phone = icomp_phone, comp_mail = icomp_mail, state_name = istate_name,
					website_name = iwebsite_name, comp_gst_no = icomp_gst_no, comp_pin = icomp_pin, state_code = istate_code,
					stylesheet_id  = istylesheet_id, bank_id = ibank_id, gst_applicable = igst_applicable,
					tcs_applicable = itcs_applicable, bill_greeting = ibill_greeting, comp_default = icomp_default,
					fssai_no = ifssai_no, pan_no = ipan_no, modified_on = NOW(), price_fixing = iprice_fixing,
					einvoice_applicable = ieinvoice_applicable, einvoice_date = ieinvoice_date,
					eway_applicable = ieway_applicable, eway_date = ieway_date, eway_inter_limit = ieway_inter_limit,
					einvoice_incl_eway = ieinvoice_incl_eway, eway_intra_apl = ieway_intra_apl,
					eway_intra_limit = ieway_intra_limit, negstk_apl = inegstk_apl
				WHERE comp_id = icomp_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>24, ilog_keyno=>icomp_id, ilog_keyname=>icomp_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		OPEN icursor FOR
		SELECT icomp_id AS comp_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.companys WHERE comp_id = icomp_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN		
		UPDATE public.companys SET is_active = false WHERE comp_id = icomp_id;			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;

