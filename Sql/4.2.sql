update table_columns set column_name = $$Pay Type (F9)$$ where serial_id = 2268;

ALTER TABLE public.item_unit_rates
    ADD COLUMN pricea_wot numeric(15,4) DEFAULT 0;
    ALTER TABLE public.item_unit_rates
    ADD COLUMN priceb_wot numeric(15,4) DEFAULT 0;
    
    ALTER TABLE public.item_unit_rates
    ADD COLUMN pricec_wot numeric(15,4) DEFAULT 0;
    
    ALTER TABLE public.item_unit_rates
    ADD COLUMN priced_wot numeric(15,4) DEFAULT 0;
    
    
ALTER TABLE public.item_unit_rates
    ADD COLUMN pricea_mar numeric(15,4) DEFAULT 0;
    
    ALTER TABLE public.item_unit_rates
    ADD COLUMN priceb_mar numeric(15,4) DEFAULT 0;
    
    ALTER TABLE public.item_unit_rates
    ADD COLUMN pricec_mar numeric(15,4) DEFAULT 0;
    
    ALTER TABLE public.item_unit_rates
    ADD COLUMN priced_mar numeric(15,4) DEFAULT 0;
    

--add table 596
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (596, $$Change Selling Price$$, true);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2439,	596,	0,	$$Id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2440,	596,	1,	$$Conv$$,	11.37,	$$t$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2441,	596,	2,	$$Packing$$,	13.16,	$$t$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2442,	596,	3,	$$Stock$$,	10.95,	$$t$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2443,	596,	4,	$$Godown$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2444,	596,	5,	$$Cost.Wot$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2445,	596,	6,	$$Cost Price$$,	13.79,	$$t$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2446,	596,	7,	$$Profit Type$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2447,	596,	8,	$$Round Off$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2448,	596,	9,	$$Profit$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2449,	596,	10,	$$PriceAWot$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	11,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2450,	596,	11,	$$PriceA$$,	18.11,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2451,	596,	12,	$$MarginA$$,	14.53,	$$t$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2452,	596,	13,	$$Profit$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2453,	596,	14,	$$PriceBWot$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2454,	596,	15,	$$PriceB$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2455,	596,	16,	$$MarginB$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2456,	596,	17,	$$Profit$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2457,	596,	18,	$$PriceCWot$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2458,	596,	19,	$$PriceC$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2459,	596,	20,	$$MarginC$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2460,	596,	21,	$$Profit$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2461,	596,	22,	$$PriceDWot$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2462,	596,	23,	$$PriceD$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2463,	596,	24,	$$MarginD$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2464,	596,	25,	$$M.R.P$$,	17.89,	$$t$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2465,	596,	26,	$$MIN$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2466,	596,	27,	$$Dis.Perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2467,	596,	28,	$$Dis.Qty$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2468,	596,	29,	$$Big.Unit$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2469,	596,	30,	$$Remarks$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2470,	596,	31,	$$AddlCess$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2471,	596,	32,	$$UnitId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2472,	596,	33,	$$GodownId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	11);
	
	
--add report 832
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (832, $$Last Purchase Detail of an Item$$, null, $$SELECT
	PUR.company_id,
	PUR.voucher_no,
	PUR.invoice_date,
	SUP.sup_name,
	SUM(PD.recd_qty) AS recd_qty,
	PD.item_rate,
	PD.cost_price,
	PD.max_price
FROM
	public.purchase_details PD
	INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
	INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
WHERE
	PD.item_id = :iitem_id
	AND PUR.status = true	
	AND PD.voucher_no != :ivoucher_no
GROUP BY
	PUR.company_id,
	PUR.voucher_no,
	PUR.invoice_date,
	SUP.sup_name,
	PD.item_rate,
	PD.cost_price,
	PD.max_price
ORDER BY 
	PUR.invoice_date DESC, PUR.voucher_no DESC
LIMIT 10;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	2,	$$Date$$,	$$Date$$,	13.11,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	3,	$$Text$$,	$$Supplier$$,	33.92,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	4,	$$Number$$,	$$Qty$$,	11.45,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	5,	$$NumericTS$$,	$$B.Tax Rate$$,	11.89,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	6,	$$NumericTS$$,	$$Cost$$,	13.55,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	832,	7,	$$NumericTS$$,	$$M.R.P$$,	14.10,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);



DROP FUNCTION app_utils.fm_printing_grids;

CREATE OR REPLACE FUNCTION app_utils.fm_printing_grids(
	iflag integer,
	istyl_id integer DEFAULT NULL::integer,
	istyl_rpt_id integer DEFAULT NULL::integer,
	istyl_name character varying DEFAULT NULL::character varying,
	istyl_size character varying DEFAULT NULL::character varying,
	istyl_method character varying DEFAULT NULL::character varying,
	istyl_media character varying DEFAULT NULL::character varying,
	istyl_xml character varying DEFAULT NULL::character varying,
	istyl_machine character varying DEFAULT NULL::character varying,
	istyl_sql character varying DEFAULT NULL::character varying,
	istyl_role character varying DEFAULT NULL::character varying,
	istyl_preview boolean DEFAULT NULL::boolean,
	istyl_status boolean DEFAULT NULL::boolean,
	istyl_default boolean DEFAULT NULL::boolean,
	istyl_platform character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE prt_id  INTEGER;
DECLARE def_id  INTEGER;

BEGIN
	IF (iflag = 1)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.printing_report_style WHERE rpt_styl_id = istyl_id)
		THEN
			istyl_id := (select coalesce(max(rpt_styl_id),0)+1 from public.printing_report_style where rpt_styl_id < 5000);
			
			INSERT INTO public.printing_report_style(
				rpt_styl_id, rpt_styl_rpt_id, rpt_styl_name, rpt_styl_size, rpt_styl_method, rpt_styl_media, rpt_styl_xml,
				rpt_styl_machine, rpt_styl_sql, rpt_styl_role, rpt_styl_preview, rpt_styl_status, rpt_styl_default,
				created_on, created_by, rpt_styl_platform)
				VALUES (istyl_id, istyl_rpt_id, istyl_name, istyl_size, istyl_method, istyl_media, istyl_xml, istyl_machine,
						istyl_sql, istyl_role, istyl_preview, istyl_status, istyl_default, NOW(), iuser_name, istyl_platform);
		ELSE
			UPDATE public.printing_report_style
				SET rpt_styl_rpt_id = istyl_rpt_id,
					rpt_styl_name = istyl_name,
					rpt_styl_size = istyl_size,
					rpt_styl_method = istyl_method,
					rpt_styl_media = istyl_media,
					rpt_styl_xml = istyl_xml,
					rpt_styl_machine = istyl_machine,
					rpt_styl_sql = istyl_sql,
					rpt_styl_role = istyl_role,
					rpt_styl_preview = istyl_preview,
					rpt_styl_status = istyl_status,
					rpt_styl_default = istyl_default,
					modified_on = NOW(),
					modified_by = iuser_name,
					rpt_styl_platform = istyl_platform
				WHERE rpt_styl_id = istyl_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2) THEN		--select	 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) THEN		--select grid columns
		OPEN icursor FOR
		SELECT column_name, data_type, column_alignment FROM public.grid_columns WHERE grid_id = istyl_id ORDER BY column_no;
		RETURN icursor;
		
	ELSIF (iflag = 4) THEN		--select list	 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_rpt_id = istyl_rpt_id ORDER BY rpt_styl_id;
		RETURN icursor;
		
	ELSIF (iflag = 5) THEN		-- select print util	
		OPEN icursor FOR
		SELECT rpt_styl_method, rpt_styl_media, rpt_styl_xml, rpt_styl_machine
			FROM public.printing_report_style
			WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 6) THEN		 --select active style of group
		OPEN icursor FOR
		SELECT rpt_styl_id, rpt_styl_name, rpt_styl_default
			FROM public.printing_report_style
			WHERE rpt_styl_rpt_id = istyl_rpt_id
			ORDER BY rpt_styl_name;
		RETURN icursor;

	END IF;
END;
$BODY$;
	
	
	
DROP FUNCTION public.fline_receipt;
	
--fchange selling function
DROP FUNCTION public.fchange_selling;

CREATE OR REPLACE FUNCTION public.fchange_selling(
	iflag integer,
	iitem_id integer DEFAULT NULL::integer,
	iunit_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ieancode character varying DEFAULT NULL::character varying,
	ipricexml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';

DECLARE icost_price NUMERIC;
DECLARE tempXML     XML;
DECLARE originalrec JSON;
DECLARE item_serial BIGINT;
DECLARE item_name   CHARACTER VARYING;
DECLARE loyaltyPV   NUMERIC;

DECLARE
    v_loy_pv numeric;
    v_item_id integer;
    v_sales_pricea numeric;
    v_cost_price numeric;
	
	item JSONB;  -- Variable to hold each JSON object
	jdetail JSONB;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_id, ITEM.batch_config, RATE.profit_type, RATE.roundoff, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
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
		SELECT EAN.item_id, EAN.item_unit, ITEM.item_status
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE ITEM.status = true AND lower(EAN.ean_code) = lower(ieancode);
		RETURN NEXT icursor;

	ELSIF (iflag = 3) THEN	--update selling price	
	
		jdetail := ijson_data->'ItemJSON';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			SELECT public.faudit_log(iflag=>2,
									 ilog_screen=>3,
									 ilog_keyno=>(item->>'serial_id')::bigint) INTO originalrec;
			--RAISE EXCEPTION 'Missing big_unit: %', item->>'big_unit';
									 
			UPDATE public.item_unit_rates
				SET child_conversion = (item->>'conv')::numeric,
					cost_price = (item->>'cost_price')::numeric,
					cost_wot = (item->>'cost_wot')::numeric,
					sales_profita = (item->>'sales_profita')::numeric,
					sales_profitb = (item->>'sales_profitb')::numeric,
					sales_profitc = (item->>'sales_profitc')::numeric,
					sales_profitd = (item->>'sales_profitd')::numeric,
					sales_pricea = (item->>'sales_pricea')::numeric,
					sales_priceb = (item->>'sales_priceb')::numeric,
					sales_pricec = (item->>'sales_pricec')::numeric,
					sales_priced = (item->>'sales_priced')::numeric,
					min_price = (item->>'min_price')::numeric,
					max_price = (item->>'max_price')::numeric,
					disc_perc = (item->>'disc_perc')::numeric,
					disc_qty = (item->>'disc_qty')::numeric,
					pricea_wot = (item->>'pricea_wot')::numeric,
					priceb_wot = (item->>'priceb_wot')::numeric,
					pricec_wot = (item->>'pricec_wot')::numeric,
					priced_wot = (item->>'priced_wot')::numeric,
					profit_type = item->>'profit_type',
					roundoff = (item->>'round_off')::numeric,
					pricea_mar = (item->>'pricea_mar')::numeric,
					priceb_mar = (item->>'priceb_mar')::numeric,
					pricec_mar = (item->>'pricec_mar')::numeric,
					priced_mar = (item->>'priced_mar')::numeric,
					unit_rmks = item->>'unit_rmks',
					big_unit = (item->>'big_unit' = 'Yes')::boolean,
					modified_on = NOW()
				WHERE serial_id = (item->>'serial_id')::bigint;
				
			PERFORM public.faudit_log(iflag=>1,
									  ilog_type=>'Edit',
									  ilog_screen=>3,
									  ilog_keyno=>(item->>'serial_id')::bigint,
									  ilog_keyname=>item->>'item_name',
									  ioriginal_record=>originalrec,
									  iuser_id=>iuser_id);
									  
			PERFORM public.faudit_log(iflag=>1,
									  ilog_type=>'Edit',
									  ilog_screen=>2,
									  ilog_keyno=>(item->>'item_id')::int,
									  ilog_keyname=>item->>'item_name',
									  iuser_id=>iuser_id);
			UPDATE public.stocks
				SET sales_pricea = (item->>'sales_pricea')::numeric,
					sale_price_wot = (item->>'pricea_wot')::numeric,
					sales_priceb = (item->>'sales_priceb')::numeric,
					sales_pricec = (item->>'sales_pricec')::numeric,
					min_price = (item->>'min_price')::numeric
				WHERE acc_year = iacc_year
					  AND item_id = (item->>'item_id')::int
					  AND unit_id = (item->>'unit_id')::int
					  AND max_price = (item->>'max_price')::numeric;

			v_loy_pv := (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
			IF v_loy_pv > 0 AND (item->>'unit_slno')::int = 1 THEN
        		SELECT (item->>'item_id')::int,
               			(item->>'sales_pricea')::numeric,
               			(item->>'cost_price')::numeric
				INTO v_item_id, v_sales_pricea, v_cost_price;

        		UPDATE public.item_master
        			SET loyalty_pv = ((v_sales_pricea - v_cost_price) * v_loy_pv / 100),
            			modified_on = NOW()
        		WHERE item_id = v_item_id;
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
		
	ELSIF (iflag = 11) THEN		--item detail
		OPEN icursor FOR
		SELECT
			IM.item_ename,
			IM.item_barcode,
			IM.item_com_code,
			TM.tax_name,
			TM.igst_perc,
			TM.cess_perc,
			TM.cess_unit
		FROM public.item_master IM
	 		INNER JOIN public.item_tax_master TM ON TM.tax_id = IM.tax_id
		WHERE IM.item_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12) THEN		--price levels
		OPEN icursor FOR
		SELECT level_id, level_uname FROM public.price_levels WHERE level_status = true AND level_id < 5 ORDER BY level_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13) THEN 	--unit detail	
		OPEN icursor FOR		
		SELECT IUR.*,
			concat(UNIT.unit_desc, case when UNIT.unit_weight > 0 then concat('-',UNIT.unit_weight) end) AS unit_desc,
			GDN.godown_name,
			STK.total_stock
		FROM
			public.item_unit_rates IUR
			INNER JOIN public.units UNIT ON UNIT.unit_id  = IUR.unit_id			
			INNER JOIN public.godowns GDN ON GDN.godown_id = IUR.godown_id
			LEFT JOIN LATERAL (
				SELECT unit_id, SUM(stock) AS total_stock
					FROM public.stocks
					WHERE branch_id = 1
						AND acc_year = iacc_year
						AND item_id = iitem_id
					GROUP BY unit_id
			 ) STK ON STK.unit_id = IUR.unit_id
		WHERE IUR.item_id = iitem_id
		ORDER BY IUR.unit_slno;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 14)	--update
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
					max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric,
					modified_on = NOW()
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
				
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>item_serial, ilog_keyname=>item_name, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>2, ilog_keyno=>((xpath('//item_id/text()', tempXML))[1]::text)::integer, ilog_keyname=>item_name, iuser_id=>iuser_id);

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
					SET loyalty_pv = ((((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric - ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric) * loyaltyPV) / 100,
						modified_on = NOW()
					WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
			END IF;		
		END LOOP;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;


--fm_common_calls
DROP FUNCTION app_utils.fm_common_calls;

CREATE OR REPLACE FUNCTION app_utils.fm_common_calls(
	iflag integer,
	istr_param1 character varying DEFAULT NULL::character varying,
	istr_param2 character varying DEFAULT NULL::character varying,
	istr_param3 character varying DEFAULT NULL::character varying,
	istr_param4 character varying DEFAULT NULL::character varying,
	istr_param5 character varying DEFAULT NULL::character varying,
	iint_param1 integer DEFAULT NULL::integer,
	iint_param2 integer DEFAULT NULL::integer,
	iint_param3 integer DEFAULT NULL::integer,
	iint_param4 integer DEFAULT NULL::integer,
	iint_param5 integer DEFAULT NULL::integer,
	idbl_param1 numeric DEFAULT NULL::numeric,
	idbl_param2 numeric DEFAULT NULL::numeric,
	idbl_param3 numeric DEFAULT NULL::numeric,
	idbl_param4 numeric DEFAULT NULL::numeric,
	idbl_param5 numeric DEFAULT NULL::numeric,
	ibol_param1 boolean DEFAULT NULL::boolean,
	ibol_param2 boolean DEFAULT NULL::boolean,
	ibol_param3 boolean DEFAULT NULL::boolean,
	ibol_param4 boolean DEFAULT NULL::boolean,
	idat_param1 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param2 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param3 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param4 timestamp without time zone DEFAULT NULL::timestamp without time zone)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN	
	IF (iflag = 1) THEN		--previous transaction
		OPEN icursor FOR
		SELECT MAX(trans_id) AS voucher_no
			FROM public.acc_voucher_header
			WHERE branch_id = iint_param1
  				  AND company_id = iint_param2
  				  AND acc_year = istr_param1
  				  AND voucher_code = iint_param3
  				  AND status = true
  				  AND (iint_param4 <= 0 OR trans_id < iint_param4);
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 2) THEN		--next transaction	
		OPEN icursor FOR
		SELECT MAX(trans_id) AS voucher_no
			FROM public.acc_voucher_header
			WHERE branch_id = iint_param1
  				  AND company_id = iint_param2
  				  AND acc_year = istr_param1
  				  AND voucher_code = iint_param3
				  AND trans_id > iint_param4
  				  AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN		--branch list
		OPEN icursor FOR
		SELECT branch_id, branch_name
			FROM public.branch_master
			WHERE active_status = true
			ORDER BY branch_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) THEN		--companys list
		OPEN icursor FOR
		SELECT comp_id, comp_name
			FROM public.companys
			WHERE is_active = true
			ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) THEN			--godown list
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_active = 'Y' ORDER BY godown_name;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--app_utils.fx_customer_receipt
DROP FUNCTION app_utils.fx_customer_receipt;

CREATE OR REPLACE FUNCTION app_utils.fx_customer_receipt(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ireceipt_type character varying DEFAULT NULL::character varying,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	itender_id integer DEFAULT NULL::integer,
	itender_type integer DEFAULT NULL::integer,
	iledger_code bigint DEFAULT NULL::bigint,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	iadjust_mode character varying DEFAULT NULL::character varying,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iadvance_amount numeric DEFAULT NULL::numeric,
	itds_amount numeric DEFAULT NULL::numeric,
	irefund_amt numeric DEFAULT NULL::numeric,
	ipayment_mode character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iweb_rctid bigint DEFAULT NULL::bigint,
	iuser_name character varying DEFAULT NULL::character varying,
	iauto_adjust boolean DEFAULT NULL::boolean,
	idevice_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor REFCURSOR DEFAULT 'cursor';
	item JSONB;  -- Variable to hold each JSON object
	jdetail JSONB;
	tmp_vch_slno BIGINT;
	source_json JSON;
	allow_sms BOOLEAN;
	temprow RECORD;
	
	var_amount NUMERIC;
	var_adjamount NUMERIC;
	json_result JSONB := '[]'::jsonb;

BEGIN
	IF (iflag = 1)	THEN	--balance detail	
		OPEN icursor FOR
		SELECT
    		INV.company_id, COMP.comp_short, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date, (CURRENT_DATE - INV.bill_date) AS days,
    		INV.receipt, INV.discount, SAL.sale_profit, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
		FROM (
    		SELECT
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		-RCT.payable AS receipt,
				-RCT.volume_disc AS discount,
        		SUM(CASE WHEN ACC.status = TRUE AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0  END) AS paid,
        		SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable  ELSE (ACC.payable + ACC.volume_disc) END ) AS balance,
        		SUM(CASE WHEN ACC.status = FALSE AND ACC.cr_dr = 'Dr' THEN -ACC.payable 
                		 WHEN ACC.status = FALSE AND ACC.cr_dr = 'Cr' THEN ACC.payable 
                		 ELSE 0 END
				   ) AS cheque_amount,
        		SUM(-ACC.volume_disc) AS total_disc
    		FROM
				public.acc_pendings ACC
    			LEFT JOIN LATERAL (
        			SELECT origin_voucher, payable, volume_disc
        			FROM public.acc_pendings
        			WHERE acc_year = iacc_year
            				AND voucher_no = ivoucher_no 
            				AND is_voucher_entry = TRUE
    			) RCT ON RCT.origin_voucher = ACC.origin_voucher
    		WHERE
        		ACC.acc_year = iacc_year
        		AND ACC.ledger_code = iledger_code
        		AND ACC.voucher_no != ivoucher_no
				AND (isession_id = 0 OR ACC.origin_voucher = isession_id)
        		AND (CASE WHEN iregional = FALSE THEN ACC.company_id = icompany_id  ELSE ACC.company_id > 0 END)
    		GROUP BY
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		RCT.payable, RCT.volume_disc
			) AS INV
			INNER JOIN public.companys COMP ON COMP.comp_id = INV.company_id
			LEFT JOIN public.sales SAL  ON SAL.acc_year = iacc_year AND SAL.voucher_no = INV.origin_voucher
		WHERE
    		INV.balance != 0  OR INV.cheque_amount != 0
		ORDER BY
    		INV.balance < 0 DESC,
    		INV.bill_date,
    		INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	THEN	--ledger address
		OPEN icursor FOR
		SELECT
			COMP.tcs_applicable,
			CASE WHEN iregional THEN LGR.ledger_tname ELSE LGR.ledger_ename END AS ledger_name,
			CASE WHEN iregional THEN LGR.ledger_tadd1 ELSE LGR.ledger_eadd1 END AS ledger_address,
			CASE WHEN iregional THEN LGR.ledger_tadd2 ELSE LGR.ledger_eadd2 END AS ledger_place,
			CONCAT_WS(', ', NULLIF(LGR.ledger_phone, ''), NULLIF(LGR.ledger_phone1, '')) AS contact_numbers
			FROM
				public.acc_ledgers LGR
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE
				LGR.ledger_code = iledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN		--Cash Tender Id
		OPEN icursor FOR
		SELECT tender_id, tender_name
			FROM public.tender_master
			WHERE active_status = true
				AND (ibranch_id = 0 OR tender_id = (SELECT conf_value::int FROM public.configs WHERE conf_id = 109))
			  	AND tender_type NOT IN (5, 6, 7, 8)	--Return(5), Loyalty(6), Temp Cr(7), Credit(8)
			ORDER BY display_position;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 4) THEN		--tender detail
		OPEN icursor FOR
		SELECT TM.*, TT.type_description, LGR.ledger_ename, LGR.company_id
			FROM public.tender_master TM
				 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TM.tender_ledger
			WHERE TM.tender_id = ibranch_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN 		--insert
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header
					   		WHERE branch_id = ibranch_id
					   				AND acc_year = iacc_year
					   				AND company_id = icompany_id
					   				AND trans_id = ivoucher_no)
		THEN
			tmp_vch_slno = (SELECT COALESCE(max(voucher_slno), 0) + 1
								FROM public.acc_voucher_header
								WHERE branch_id = ibranch_id
									  AND company_id = icompany_id
									  AND acc_year = iacc_year
									  AND voucher_code = 2);
									  
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/')
									 	FROM public.companys
									 	WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 2), '-', tmp_vch_slno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id, employee_id, branch_id)
				VALUES (iacc_year, icompany_id, 2, tmp_vch_slno, ivoucher_date, ivoucher_refno, ibill_date, ivoucher_refno, iuser_refno,
						ivoucher_amount, iledger_code, iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id,
						string_to_array(iemployee_id,',')::integer[], ibranch_id) RETURNING trans_id INTO ivoucher_no;
						
			INSERT INTO public.acc_voucher_trxs(
				avt_branch_id, avt_tenant_id, avt_comp_id, avt_acc_year, avt_sess_id, avt_exp_type, avt_vchr_type, avt_vchr_no, avt_vchr_date, avt_bill_date,
				avt_vchr_refno, avt_bill_refno, avt_user_refno, avt_employee_id, avt_tender_id, avt_tender_type, avt_pay_mode, avt_adj_mode, avt_vchr_amount, avt_adv_amount,
				avt_tds_amount, avt_lgr_code, avt_opplgr_code, avt_pay_notes, avt_user_id, avt_pay_status, avt_act_history,
				avt_created_on, avt_created_by, avt_refund_amt, avt_device_type)
				VALUES (ibranch_id, itenant_id, icompany_id, iacc_year, isession_id, ireceipt_type, 2, ivoucher_no, ivoucher_date, ibill_date,
						ivoucher_refno, ivoucher_refno, iuser_refno, string_to_array(iemployee_id,',')::BIGINT[], itender_id, itender_type, ipayment_mode,
						iadjust_mode, ivoucher_amount, iadvance_amount, itds_amount, iledger_code, iopp_ledger_code, iremarks, iuser_id, TRUE,
						CONCAT(TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Created By ', iuser_name, ' @ ', icounter), NOW(), iuser_name, irefund_amt, idevice_type);
		ELSE
			--data log history
			--SELECT faudit_log(iflag=>2, ilog_screen=>21, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			/*DELETE FROM public.acc_voucher_cheques
				WHERE chq_branch_id = ibranch_id
						AND chq_comp_id = icompany_id
						AND chq_acc_year = iacc_year
						AND chq_vchr_no = ivoucher_no;*/
						
			DELETE FROM public.acc_cheque_details
				WHERE acc_year = iacc_year
						AND voucher_no = ivoucher_no;
						
			DELETE FROM public.acc_sess_tenders
				WHERE atd_branch_id = ibranch_id
						AND atd_comp_id = icompany_id
						AND atd_acc_year = iacc_year
						AND atd_vchr_no = ivoucher_no;
						
			DELETE FROM public.acc_vouchers
				WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND voucher_no = ivoucher_no;
			
			DELETE FROM public.acc_pendings
				WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date,
					bill_amount = ivoucher_amount,
					ledger_code = iledger_code,
					opp_ledger_code = iopp_ledger_code,
					remarks = iremarks,
					user_id = iuser_id,
					user_refno = iuser_refno,
					modified_on = NOW(),
					modified_by = iuser_name
				WHERE
					branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND trans_id = ivoucher_no
				RETURNING session_id INTO isession_id;
				
			UPDATE public.acc_voucher_trxs
				SET avt_vchr_date = ivoucher_date, avt_bill_date = ivoucher_date, avt_user_refno = iuser_refno, avt_exp_type = ireceipt_type,
					avt_employee_id = string_to_array(iemployee_id,',')::BIGINT[], avt_tender_id = itender_id, avt_tender_type = itender_type,
					avt_pay_mode = ipayment_mode, avt_adj_mode = iadjust_mode, avt_vchr_amount = ivoucher_amount, avt_adv_amount = iadvance_amount,
					avt_tds_amount = itds_amount, avt_lgr_code = iledger_code, avt_opplgr_code = iopp_ledger_code, avt_pay_notes = iremarks,
					avt_user_id = iuser_id, avt_pay_status = TRUE,
					avt_act_history = CONCAT(avt_act_history, E'\n', TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Updated By ', iuser_name, ' @ ', icounter),
					avt_updated_on = NOW(), avt_updated_by = iuser_name, avt_refund_amt = irefund_amt, avt_device_type = idevice_type
				WHERE avt_branch_id = ibranch_id
					  AND avt_comp_id = icompany_id
					  AND avt_acc_year = iacc_year
					  AND avt_vchr_no = ivoucher_no;
		END IF;
		
		--complete web receipts			
		UPDATE public.line_colln_list 
			SET clst_status = false
			WHERE clst_det_no = iweb_rctid
			RETURNING clst_coll_no INTO iweb_rctid;
		
		UPDATE public.line_colln
			SET colln_sync_date = NOW(),
				colln_sync_user = iuser_id,
				colln_status = CASE WHEN SOD.items_count > 0 THEN true ELSE false END
			FROM (SELECT COUNT(*) AS items_count
						FROM public.line_colln_detail
						WHERE colln_no = iweb_rctid AND status = true
				) SOD
			WHERE line_colln.colln_no = iweb_rctid;			
				
		jdetail := ijson_data->'VoucherJson'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, branch_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, ivoucher_date,
					   	ivoucher_refno, null, item->>'CrDr',
					   	(item->>'LgrCode')::BIGINT,
					   	(item->>'OppLgrCode')::BIGINT,
					   	(item->>'Amount')::NUMERIC, 'Y',
					   	item->>'Notes', true, isession_id, ibranch_id);
		END LOOP;
		
		jdetail := ijson_data->'TenderJson';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			
			INSERT INTO public.acc_sess_tenders(
				atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code, atd_vchr_no, atd_vchr_date, atd_vchr_refno,
				atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger, atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt,
				atd_refund_amt, atd_card_bank, atd_card_no, atd_card_expiry, atd_card_refno, atd_chq_bank, atd_chq_no, atd_chq_date, atd_chq_print,
				atd_chq_apay, atd_user_id, atd_counter, atd_status, atd_appvd, atd_notes, created_on, created_by)
				VALUES (icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 2, ivoucher_no, ivoucher_date, ivoucher_refno,
						iledger_code, (item->>'Type')::INT, (item->>'Id')::INT, (item->>'Lgr')::BIGINT, (item->>'Amt')::NUMERIC,
						(item->>'SChrg')::NUMERIC, (item->>'SAmt')::NUMERIC, (item->>'Total')::NUMERIC, (item->>'Refund')::NUMERIC,
						item->>'Bank', item->>'CardNo', NULLIF(item ->> 'Date', '')::DATE, NULL, NULL, NULL, NULL, 'N',
						NULL, iuser_id, icounter, TRUE, FALSE, item->>'Notes', NOW(), iuser_name);
						
			IF ((item->>'Type')::INT = 2) THEN	--Cheque
				INSERT INTO public.acc_cheque_details(
					acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, cheque_no,
					cheque_amount, cheque_date, cheque_status, remarks, status, voucher_code)
					VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
							item->>'CardNo', (item->>'Total')::NUMERIC, (item->>'Date')::DATE, 'Received',
							CONCAT('Cheque No ', item->>'CardNo', ' Received On ', to_char(ivoucher_date, 'dd/MM/yy')), true, 2);
							
				/*INSERT INTO public.acc_voucher_cheques(
					chq_branch_id, chq_tenant_id, chq_comp_id, chq_sess_id, chq_acc_year, chq_vchr_type, chq_vchr_no, chq_vchr_date, chq_vchr_refno,
					chq_lgr_code, chq_amount, chq_number, chq_cheque_date, chq_bank_name, chq_payee_name, chq_acc_payable, chq_is_printed,
					chq_status, chq_notes, chq_history, chq_active, chq_created_on)
					VALUES (ibranch_id, itenant_id, icompany_id, isession_id, iacc_year, 2, ivoucher_no, ivoucher_date, ivoucher_refno,
							iledger_code, (item->>'Total')::NUMERIC, item->>'CardNo', (item->>'Date')::DATE, item->>'BankName', NULL, NULL, 'N',
							'Received', item->>'Notes', CONCAT(TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Received By ', iuser_name, ' @ ', icounter),
							TRUE, NOW());*/
			END IF;
		END LOOP;
		
		jdetail := ijson_data->'InvoiceJson'; -- Extract the JSON array		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			IF ((item->>'OnAcc')::INTEGER = 1) THEN		--here advance entry for line receipt only			
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno,
							item->>'UsrRefNo', 'P', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
							ivoucher_date, ivoucher_refno, ivoucher_date, -(item->>'Payable')::NUMERIC, -(item->>'Payable')::NUMERIC, 0,
							true, iremarks, (item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			ELSE
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, (item->>'CompId')::INTEGER,
						    2, ivoucher_date, item->>'VchRefNo',
					   		CASE WHEN item->>'UsrRefNo' IS NULL THEN '' ELSE item->>'UsrRefNo' END,
							'R', 0, 'P', 'Dr', ipayment_mode,
					    	(item->>'OrginVoucher')::BIGINT,
					    	iledger_code, iopp_ledger_code, (item->>'BillDate')::DATE,
					    	item->>'BillRefNo', (item->>'DueDate')::DATE,
					    	(item->>'BillAmount')::NUMERIC, (item->>'Payable')::NUMERIC,
					    	(item->>'Disc')::NUMERIC, true, iremarks,
					    	(item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			END IF;
		END LOOP;
		
		IF (iauto_adjust) THEN
			var_amount := ivoucher_amount;
			
			FOR temprow IN
				SELECT origin_voucher, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND ledger_code = iledger_code
					GROUP BY origin_voucher, bill_date
					HAVING SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) > 0
					ORDER BY bill_date, origin_voucher
			LOOP
				IF (var_amount <= temprow.balance)
				THEN
					var_adjamount = var_amount;
					var_amount = 0;
				ELSE
					var_adjamount = temprow.balance;
					var_amount = (var_amount - temprow.balance);
				END IF;
				
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 2, ivoucher_date, voucher_refno, user_refno, 'R', 0, 'P', 'Dr',
					 	ipayment_mode, origin_voucher, ledger_code, iopp_ledger_code, bill_date, bill_refno, due_date,
					 	bill_amount, -var_adjamount, 0, true, iremarks, true, iuser_id, ivoucher_refno, ibranch_id
					 	FROM public.acc_pendings
					 	WHERE branch_id = ibranch_id
					 		AND company_id = icompany_id
					 		AND acc_year = iacc_year
					 		AND ledger_code = iledger_code
					 		AND origin_voucher = temprow.origin_voucher
					 		AND cr_dr = 'Cr');
				EXIT WHEN var_amount = 0;
			END LOOP;
			
			--RAISE EXCEPTION 'here %', iopp_ledger_code;
			
			
			IF (var_amount > 0) THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno, trans_type, on_acc_no, paid_flag,
					cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
					volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, ivoucher_refno, 'P', 1, 'P', 'Cr', ipayment_mode,
							ivoucher_no, iledger_code, iopp_ledger_code, ivoucher_date, ivoucher_refno, ivoucher_date, var_amount, var_amount, 0, true,
							iremarks, true, iuser_id, ivoucher_refno, ibranch_id);
			END IF;
		END IF;
		
		
		
		--allow_sms := (SELECT sms_applicable FROM public.companys WHERE comp_id = icompany_id);
		
		SELECT SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE branch_id = ibranch_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		SELECT SUM(CASE WHEN voucher_crdr = 'Cr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		/*IF (ivoucher_amount != iadvance_amount) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;*/
		
		FOR temprow IN
			SELECT bill_refno, origin_voucher, bill_amount, SUM(payable) as payable
				FROM public.acc_pendings
				WHERE branch_id = ibranch_id
					AND acc_year = iacc_year
					AND origin_voucher IN (SELECT origin_voucher FROM public.acc_pendings
										   		WHERE branch_id = ibranch_id
										   			AND acc_year = iacc_year
													AND voucher_no = ivoucher_no)
				GROUP BY bill_refno, origin_voucher, bill_amount
		LOOP
			IF (temprow.payable < 0 AND iregional = false) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', temprow.bill_refno, temprow.payable;
				RETURN;
			END IF;
		END LOOP;

		OPEN icursor FOR
		SELECT
			COMP.comp_id,
    		ivoucher_no AS voucher_no,
			ivoucher_refno AS voucher_refno,
    		(COMP.sms_applicable AND WAPP.wap_vchr_enbl AND WAPP.wap_on_create) AS is_wapp_apl
		FROM
    		public.companys COMP
    		JOIN public.wapp_settings WAPP ON WAPP.wap_vchr_code = 2
		WHERE
    		COMP.comp_id = icompany_id;
		RETURN NEXT icursor;		

	ELSIF (iflag = 6) THEN		--select transaction detail
		OPEN icursor FOR
		SELECT
			TRX.*, COMP.comp_short,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)) AS employee_name
			FROM public.acc_voucher_trxs TRX
				 INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
			WHERE TRX.avt_branch_id = ibranch_id
					AND TRX.avt_comp_id = icompany_id
					AND TRX.avt_acc_year = iacc_year
					AND TRX.avt_vchr_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN		--select tender detail
		OPEN icursor FOR
		SELECT
			TDR.atd_tndr_id, TDR.atd_tndr_type, TDR.atd_tndr_ledger, TDR.atd_tndr_amt, TDR.atd_schrg_perc, TDR.atd_schrg_amt, TDR.atd_total_amt,
			TDR.atd_refund_amt, TDR.atd_card_bank, TDR.atd_card_no, TDR.atd_card_expiry, TDR.atd_card_refno, TDR.atd_notes, LGR.company_id,
			LGR.ledger_ename, TM.tender_name, TM.edit_ledger, TT.type_description
			FROM public.acc_sess_tenders TDR
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TDR.atd_tndr_ledger
				 INNER JOIN public.tender_master TM ON TM.tender_id = TDR.atd_tndr_id
				 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
			WHERE TDR.atd_branch_id = ibranch_id
				  AND TDR.atd_comp_id = icompany_id
				  AND TDR.atd_acc_year = iacc_year
				  AND TDR.atd_vchr_no = ivoucher_no
			ORDER BY TDR.atd_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) THEN 		--delete transaction
		/*DELETE FROM public.acc_voucher_cheques
			WHERE chq_branch_id = ibranch_id
					AND chq_comp_id = icompany_id
					AND chq_acc_year = iacc_year
					AND chq_vchr_no = ivoucher_no;*/
					
		DELETE FROM public.acc_cheque_details
			WHERE acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_sess_tenders
			WHERE atd_branch_id = ibranch_id
			  	  AND atd_comp_id = icompany_id
				  AND atd_acc_year = iacc_year
				  AND atd_vchr_no = ivoucher_no;					
						
		DELETE FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_voucher_trxs
				WHERE avt_branch_id = ibranch_id
						AND avt_comp_id = icompany_id
						AND avt_acc_year = iacc_year
						AND avt_vchr_no = ivoucher_no;
			
		DELETE FROM public.acc_pendings
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_voucher_header
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 9) THEN  	--duplicate check no
		OPEN icursor FOR
		SELECT 1 WHERE 1 = 0;
		/*SELECT 1
			FROM public.acc_voucher_cheques
			WHERE chq_branch_id = ibranch_id
					AND chq_comp_id = icompany_id
					AND chq_acc_year = iacc_year
					AND cheque_no = icheque_no
					AND chq_vchr_no != ivoucher_no
					AND chq_status != 'Cheque Returned'
					AND chq_active = TRUE;*/
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10) THEN		--chk duplicate amount entry found on same date
		OPEN icursor FOR
		SELECT 1
			FROM public.acc_voucher_trxs
			WHERE avt_branch_id = ibranch_id
				AND avt_acc_year = iacc_year
				AND avt_vchr_type = 2
				AND avt_lgr_code = iledger_code
				AND avt_vchr_date::date = ivoucher_date::date
				AND avt_vchr_amount = ivoucher_amount
				AND avt_vchr_no != ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11) THEN		--Existence of Adjustment against this voucher to allow edit	
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date
			FROM public.acc_pendings
			WHERE branch_id = branch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no != ivoucher_no
					AND origin_voucher = ivoucher_no
					AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12) THEN		--select payment account
		OPEN icursor FOR
		SELECT
    		LGR.ledger_code,
    		LGR.company_id,
    		CONCAT(LGR.ledger_ename, CASE WHEN iregional = true AND COMP.comp_id IS NOT NULL THEN CONCAT(' -- ', COMP.comp_short) ELSE '' END) AS ledger_ename
		FROM
			public.acc_ledgers LGR
			LEFT JOIN public.companys COMP ON COMP.comp_id = LGR.company_id
			INNER JOIN public.acc_groups AG ON LGR.acc_group = ANY(AG.sub_group_codes)
		WHERE
    		LGR.status = TRUE
    		AND LGR.active_status = TRUE
    		AND AG.group_id = ivoucher_no
    		AND ((iregional = FALSE AND LGR.company_id IN (0, icompany_id))
        			OR (iregional = TRUE AND LGR.status = TRUE))
		ORDER BY
    		CASE WHEN LGR.ledger_code = 100013 THEN 1 ELSE 2 END,
    		LGR.ledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13) THEN		--is allow to adjust advance
		OPEN icursor FOR
		SELECT 1 FROM public.acc_pendings
			WHERE branch_id = ibranch_id
				  AND company_id = icompany_id
				  AND acc_year = iacc_year
				  AND voucher_no = ivoucher_no
				  AND voucher_code NOT IN (5, 3) AND cr_dr = 'Cr';
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 14) THEN		--update print count
		UPDATE public.acc_voucher_trxs
			SET avt_print_count = avt_print_count + 1
			WHERE avt_branch_id = ibranch_id
				AND avt_comp_id = icompany_id
				AND avt_acc_year = iacc_year
				AND avt_vchr_no = ANY(string_to_array(iuser_name, ',')::BIGINT[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15) THEN			--collection manual approval
		OPEN icursor FOR
		SELECT CLN.*, 
			(SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(CLN.clst_coll_emp)) AS salesman_name,
				(SELECT CASE WHEN conf_value = 'Collected Date' THEN CLN.clst_coll_date ELSE current_timestamp END FROM public.configs WHERE conf_id = 98) AS mbcolln_date
			FROM public.line_colln_list CLN
			WHERE CLN.clst_det_no = ivoucher_no AND CLN.clst_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16) THEN				--save bulk receipt
		jdetail := ijson_data->'JsonData';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			PERFORM app_utils.fx_customer_receipt(
			iflag=>5,
			ibranch_id=>ibranch_id,
			itenant_id=>itenant_id,
			iacc_year=>iacc_year,
			icompany_id=>(item->>'CompId')::INT,
			ivoucher_no=>ivoucher_no,
			ivoucher_date=>ivoucher_date,
			ibill_date=>ibill_date,
			ivoucher_refno=>ivoucher_refno,
			iuser_refno=>iuser_refno,
			iemployee_id=>iemployee_id,
			iledger_code=>iledger_code,
			iopp_ledger_code=>(item->>'PaidAcc')::BIGINT,
			iadjust_mode=>iadjust_mode,
			ivoucher_amount=>(item->>'RctAmount')::NUMERIC,
			iadvance_amount=>(item->>'AdvAmount')::NUMERIC,
			itds_amount=>itds_amount,
			irefund_amt=>irefund_amt,
			ipayment_mode=>(item->>'PayMode')::VARCHAR,
			iremarks=>iremarks,
			ijson_data=>(item->>'ReceiptJson')::JSON,
			iuser_id=>iuser_id,
			icounter=>icounter,
			isession_id=>isession_id,
			ilog_remarks=>ilog_remarks,
			iweb_rctid=>iweb_rctid,
			iregional=>TRUE,
			iuser_name=>iuser_name,
			idevice_type=>idevice_type);
			
			FETCH icursor INTO temprow;
			json_result := json_result || json_build_array(
				json_build_object('voucher_no', temprow.voucher_no,
								  'company_id', temprow.comp_id,
								  'voucher_refno', temprow.voucher_refno,
								  'is_wapp_apl', temprow.is_wapp_apl))::jsonb;
			CLOSE icursor;
		END LOOP;
		
		OPEN icursor FOR
		SELECT json_result;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17) THEN				--select tender data from json
		OPEN icursor FOR
		SELECT
    		dat.elem ->> 'Id'        AS atd_tndr_id,
    		dat.elem ->> 'Amt'       AS atd_tndr_amt,
    		dat.elem ->> 'Lgr'       AS atd_tndr_ledger,
			dat.elem ->> 'SChrg'     AS atd_schrg_perc,
			dat.elem ->> 'SAmt'      AS atd_schrg_amt,
    		dat.elem ->> 'Bank'      AS atd_card_bank,
			dat.elem ->> 'CardNo'    AS atd_card_no,
    		dat.elem ->> 'Date'      AS atd_card_expiry,
    		dat.elem ->> 'Type'      AS atd_tndr_type,
    		dat.elem ->> 'Notes'     AS atd_notes,
    		dat.elem ->> 'Total'     AS atd_total_amt,
			LGR.company_id, LGR.ledger_ename,
			TM.tender_name, TM.edit_ledger, TT.type_description	
		FROM public.line_colln_list i,
     		 jsonb_array_elements(i.clst_json_data::jsonb -> 'TenderJson') AS dat(elem)
	 		 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = (dat.elem ->> 'Lgr')::BIGINT
	 		 INNER JOIN public.tender_master TM ON TM.tender_id = (dat.elem ->> 'Id')::INT
	 		 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
		WHERE i.clst_det_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18) THEN			--update default tender id
		UPDATE public.configs
			SET conf_value = ivoucher_refno WHERE conf_id = 109;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;


--app_utils.fx_supplier_payment	
DROP FUNCTION app_utils.fx_supplier_payment;

CREATE OR REPLACE FUNCTION app_utils.fx_supplier_payment(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	iledger_code bigint DEFAULT NULL::bigint,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	iadjust_mode character varying DEFAULT NULL::character varying,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iadvance_amount numeric DEFAULT NULL::numeric,
	itds_amount numeric DEFAULT NULL::numeric,
	ipayment_mode character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying,
	idevice_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor REFCURSOR DEFAULT 'cursor';
	item JSONB;  -- Variable to hold each JSON object
	jdetail JSONB;
	tmp_vch_slno BIGINT;
	source_json JSON;
	allow_sms BOOLEAN;
	temprow RECORD;
	
	var_amount NUMERIC;
	var_adjamount NUMERIC;
	json_result JSONB := '[]'::jsonb;

BEGIN
	IF (iflag = 1)	THEN	--balance detail
		OPEN icursor FOR
		SELECT
    		INV.company_id, COMP.comp_short, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date, (CURRENT_DATE - INV.bill_date) AS days,
    		INV.receipt, INV.discount, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
		FROM (
    		SELECT
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		-RCT.payable AS receipt,
				-RCT.volume_disc AS discount,
        		SUM(CASE WHEN ACC.status = TRUE AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0  END) AS paid,
        		SUM(CASE WHEN ACC.trans_type = 'R' THEN -ACC.payable  ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
        		SUM(CASE WHEN ACC.status = FALSE AND ACC.cr_dr = 'Dr' THEN -ACC.payable 
                		 WHEN ACC.status = FALSE AND ACC.cr_dr = 'Cr' THEN ACC.payable 
                		 ELSE 0 END
				   ) AS cheque_amount,
        		SUM(-ACC.volume_disc) AS total_disc
    		FROM
				public.acc_pendings ACC
    			LEFT JOIN LATERAL (
        			SELECT origin_voucher, payable, volume_disc
        			FROM public.acc_pendings
        			WHERE branch_id = ibranch_id
							AND company_id = icompany_id
							AND acc_year = iacc_year
            				AND voucher_no = ivoucher_no 
            				AND is_voucher_entry = TRUE
    			) RCT ON RCT.origin_voucher = ACC.origin_voucher
    		WHERE
				ACC.branch_id = ibranch_id
				AND ACC.company_id = icompany_id
        		AND ACC.acc_year = iacc_year
        		AND ACC.ledger_code = iledger_code
        		AND ACC.voucher_no != ivoucher_no
    		GROUP BY
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		RCT.payable, RCT.volume_disc
			) AS INV
			INNER JOIN public.companys COMP ON COMP.comp_id = INV.company_id
		WHERE
    		INV.balance != 0 OR INV.cheque_amount != 0
		ORDER BY
    		INV.balance < 0 DESC,
    		INV.bill_date,
    		INV.origin_voucher;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	THEN	--ledger address
		OPEN icursor FOR
		SELECT
			COMP.tcs_applicable,
			CASE WHEN iregional THEN LGR.ledger_tname ELSE LGR.ledger_ename END AS ledger_name,
			CASE WHEN iregional THEN LGR.ledger_tadd1 ELSE LGR.ledger_eadd1 END AS ledger_address,
			CASE WHEN iregional THEN LGR.ledger_tadd2 ELSE LGR.ledger_eadd2 END AS ledger_place,
			CONCAT_WS(', ', NULLIF(LGR.ledger_phone, ''), NULLIF(LGR.ledger_phone1, '')) AS contact_numbers
			FROM
				public.acc_ledgers LGR
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE
				LGR.ledger_code = iledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN		--Cash Tender Id
		OPEN icursor FOR
		SELECT tender_id, tender_name
			FROM public.tender_master
			WHERE active_status = true
				AND (ibranch_id = 0 OR tender_id = (SELECT conf_value::int FROM public.configs WHERE conf_id = 110))
			  	AND tender_type NOT IN (5, 6, 7, 8)	--Return(5), Loyalty(6), Temp Cr(7), Credit(8)
			ORDER BY display_position;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 4) THEN		--tender detail
		OPEN icursor FOR
		SELECT TM.*, TT.type_description, LGR.ledger_ename, LGR.company_id
			FROM public.tender_master TM
				 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TM.tender_ledger
			WHERE TM.tender_id = ibranch_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN 		--insert
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header
					   		WHERE branch_id = ibranch_id
					   				AND acc_year = iacc_year
					   				AND company_id = icompany_id
					   				AND trans_id = ivoucher_no)
		THEN
			tmp_vch_slno = (SELECT COALESCE(max(voucher_slno), 0)+1
								FROM public.acc_voucher_header
								WHERE branch_id = ibranch_id
									  AND company_id = icompany_id
									  AND acc_year = iacc_year
									  AND voucher_code = 1);
									  
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/')
									 	FROM public.companys
									 	WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 1), '-', tmp_vch_slno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id, employee_id, branch_id)
				VALUES (iacc_year, icompany_id, 1, tmp_vch_slno, ivoucher_date, ivoucher_refno, ibill_date, ivoucher_refno, iuser_refno,
						ivoucher_amount, iledger_code, iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id,
						string_to_array(iemployee_id,',')::integer[], ibranch_id) RETURNING trans_id INTO ivoucher_no;
						
			INSERT INTO public.acc_voucher_trxs(
				avt_branch_id, avt_tenant_id, avt_comp_id, avt_acc_year, avt_sess_id, avt_vchr_type, avt_vchr_no, avt_vchr_date, avt_bill_date,
				avt_vchr_refno, avt_bill_refno, avt_user_refno, avt_employee_id, /*avt_tender_id, avt_tender_type,*/ avt_pay_mode, avt_adj_mode, avt_vchr_amount, avt_adv_amount,
				avt_tds_amount, avt_lgr_code, avt_opplgr_code, avt_pay_notes, avt_user_id, avt_pay_status, avt_act_history,
				avt_created_on, avt_created_by, avt_refund_amt, avt_device_type)
				VALUES (ibranch_id, itenant_id, icompany_id, iacc_year, isession_id, 1, ivoucher_no, ivoucher_date, ibill_date,
						ivoucher_refno, ivoucher_refno, iuser_refno, string_to_array(iemployee_id,',')::BIGINT[], /*itender_id, itender_type,*/ ipayment_mode,
						iadjust_mode, ivoucher_amount, iadvance_amount, itds_amount, iledger_code, iopp_ledger_code, iremarks, iuser_id, TRUE,
						CONCAT(TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Created By ', iuser_name, ' @ ', icounter), NOW(), iuser_name, 0, idevice_type);
		ELSE
			--data log history
			--SELECT faudit_log(iflag=>2, ilog_screen=>21, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			/*DELETE FROM public.acc_voucher_cheques
				WHERE chq_branch_id = ibranch_id
						AND chq_comp_id = icompany_id
						AND chq_acc_year = iacc_year
						AND chq_vchr_no = ivoucher_no;*/
						
			DELETE FROM public.acc_cheque_details
				WHERE acc_year = iacc_year
						AND voucher_no = ivoucher_no;
						
			DELETE FROM public.acc_sess_tenders
				WHERE atd_branch_id = ibranch_id
						AND atd_comp_id = icompany_id
						AND atd_acc_year = iacc_year
						AND atd_vchr_no = ivoucher_no;
						
			DELETE FROM public.acc_vouchers
				WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND voucher_no = ivoucher_no;
			
			DELETE FROM public.acc_pendings
				WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date,
					bill_amount = ivoucher_amount,
					ledger_code = iledger_code,
					opp_ledger_code = iopp_ledger_code,
					remarks = iremarks,
					user_id = iuser_id,
					user_refno = iuser_refno,
					modified_on = NOW(),
					modified_by = iuser_name
				WHERE
					branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND trans_id = ivoucher_no
				RETURNING session_id INTO isession_id;
				
			UPDATE public.acc_voucher_trxs
				SET avt_vchr_date = ivoucher_date, avt_bill_date = ivoucher_date, avt_user_refno = iuser_refno,
					avt_employee_id = string_to_array(iemployee_id,',')::BIGINT[],
					avt_pay_mode = ipayment_mode, avt_adj_mode = iadjust_mode, avt_vchr_amount = ivoucher_amount, avt_adv_amount = iadvance_amount,
					avt_tds_amount = itds_amount, avt_lgr_code = iledger_code, avt_opplgr_code = iopp_ledger_code, avt_pay_notes = iremarks,
					avt_user_id = iuser_id, avt_pay_status = TRUE,
					avt_act_history = CONCAT(avt_act_history, E'\n', TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Updated By ', iuser_name, ' @ ', icounter),
					avt_updated_on = NOW(), avt_updated_by = iuser_name, avt_refund_amt = 0, avt_device_type = idevice_type
				WHERE avt_branch_id = ibranch_id
					  AND avt_comp_id = icompany_id
					  AND avt_acc_year = iacc_year
					  AND avt_vchr_no = ivoucher_no;
		END IF;
				
		jdetail := ijson_data->'VoucherJson'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, branch_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno, ivoucher_date,
					   	ivoucher_refno, null, item->>'CrDr',
					   	(item->>'LgrCode')::BIGINT,
					   	(item->>'OppLgrCode')::BIGINT,
					   	(item->>'Amount')::NUMERIC, 'Y',
					   	item->>'Notes', true, isession_id, ibranch_id);
		END LOOP;
		
		jdetail := ijson_data->'TenderJson';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.acc_sess_tenders(
				atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code, atd_vchr_no, atd_vchr_date, atd_vchr_refno,
				atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger, atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt,
				atd_refund_amt, atd_card_bank, atd_card_no, atd_card_expiry, atd_card_refno, atd_chq_bank, atd_chq_no, atd_chq_date, atd_chq_print,
				atd_chq_apay, atd_user_id, atd_counter, atd_status, atd_appvd, atd_notes, created_on, created_by)
				VALUES (icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 1, ivoucher_no, ivoucher_date, ivoucher_refno,
						iledger_code, (item->>'Type')::INT, (item->>'Id')::INT, (item->>'Lgr')::BIGINT, (item->>'Amt')::NUMERIC,
						(item->>'SChrg')::NUMERIC, (item->>'SAmt')::NUMERIC, (item->>'Total')::NUMERIC, (item->>'Refund')::NUMERIC,
						item->>'Bank', item->>'CardNo', NULLIF(item ->> 'Date', '')::DATE, NULL, NULL, NULL, NULL, 'N',
						NULL, iuser_id, icounter, TRUE, FALSE, item->>'Notes', NOW(), iuser_name);
						
			IF ((item->>'Type')::INT = 2) THEN	--Cheque
				INSERT INTO public.acc_cheque_details(
					acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code, cheque_no,
					cheque_amount, cheque_date, cheque_status, remarks, status, voucher_code)
					VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code, (item->>'Lgr')::BIGINT,
							item->>'CardNo', (item->>'Total')::NUMERIC, (item->>'Date')::DATE, 'Issued',
							CONCAT('Cheque No ', item->>'CardNo', ' Issued On ', to_char(ivoucher_date, 'dd/MM/yy')), true, 1);
							
				/*INSERT INTO public.acc_voucher_cheques(
					chq_branch_id, chq_tenant_id, chq_comp_id, chq_sess_id, chq_acc_year, chq_vchr_type, chq_vchr_no, chq_vchr_date, chq_vchr_refno,
					chq_lgr_code, chq_amount, chq_number, chq_cheque_date, chq_bank_name, chq_payee_name, chq_acc_payable, chq_is_printed,
					chq_status, chq_notes, chq_history, chq_active, chq_created_on)
					VALUES (ibranch_id, itenant_id, icompany_id, isession_id, iacc_year, 2, ivoucher_no, ivoucher_date, ivoucher_refno,
							iledger_code, (item->>'Total')::NUMERIC, item->>'CardNo', (item->>'Date')::DATE, item->>'BankName', NULL, NULL, 'N',
							'Received', item->>'Notes', CONCAT(TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Received By ', iuser_name, ' @ ', icounter),
							TRUE, NOW());*/
			END IF;
		END LOOP;
		
		jdetail := ijson_data->'InvoiceJson'; -- Extract the JSON array		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			IF ((item->>'OnAcc')::INTEGER = 1) THEN		--here advance entry for line receipt only			
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno,
							item->>'UsrRefNo', 'R', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
							ivoucher_date, ivoucher_refno, ivoucher_date, -(item->>'Payable')::NUMERIC, -(item->>'Payable')::NUMERIC, 0,
							true, iremarks, (item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			ELSE
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, (item->>'CompId')::INTEGER,
						    1, ivoucher_date, item->>'VchRefNo',
					   		CASE WHEN item->>'UsrRefNo' IS NULL THEN '' ELSE item->>'UsrRefNo' END,
							'P', 0, 'P', 'Dr', ipayment_mode,
					    	(item->>'OrginVoucher')::BIGINT,
					    	iledger_code, iopp_ledger_code, (item->>'BillDate')::DATE,
					    	item->>'BillRefNo', (item->>'DueDate')::DATE,
					    	(item->>'BillAmount')::NUMERIC, (item->>'Payable')::NUMERIC,
					    	(item->>'Disc')::NUMERIC, true, iremarks,
					    	(item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			END IF;
		END LOOP;
		
		SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE branch_id = ibranch_id
				AND company_id = icompany_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
				AND company_id = icompany_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		IF (COALESCE(ivoucher_amount, 0) != COALESCE(iadvance_amount, 0)) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;
		
		FOR temprow IN
			SELECT bill_refno, origin_voucher, bill_amount, SUM(payable) as payable
				FROM public.acc_pendings
				WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND origin_voucher IN (SELECT origin_voucher FROM public.acc_pendings
										   		WHERE branch_id = ibranch_id
										   			AND company_id = icompany_id
										   			AND acc_year = iacc_year
													AND voucher_no = ivoucher_no)
				GROUP BY bill_refno, origin_voucher, bill_amount
		LOOP
			IF (temprow.payable < 0 AND iregional = false) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', temprow.bill_refno, temprow.payable;
				RETURN;
			END IF;
		END LOOP;

		OPEN icursor FOR
		SELECT
			COMP.comp_id,
    		ivoucher_no AS voucher_no,
			ivoucher_refno AS voucher_refno,
    		(COMP.sms_applicable AND WAPP.wap_vchr_enbl AND WAPP.wap_on_create) AS is_wapp_apl
		FROM
    		public.companys COMP
    		JOIN public.wapp_settings WAPP ON WAPP.wap_vchr_code = 1
		WHERE
    		COMP.comp_id = icompany_id;
		RETURN NEXT icursor;		

	ELSIF (iflag = 6) THEN		--select transaction detail
		OPEN icursor FOR
		SELECT
			TRX.*, COMP.comp_short,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)) AS employee_name
			FROM public.acc_voucher_trxs TRX
				 INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
			WHERE TRX.avt_branch_id = ibranch_id
					AND TRX.avt_comp_id = icompany_id
					AND TRX.avt_acc_year = iacc_year
					AND TRX.avt_vchr_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN		--select tender detail
		OPEN icursor FOR
		SELECT
			TDR.atd_tndr_id, TDR.atd_tndr_type, TDR.atd_tndr_ledger, TDR.atd_tndr_amt, TDR.atd_schrg_perc, TDR.atd_schrg_amt, TDR.atd_total_amt,
			TDR.atd_refund_amt, TDR.atd_card_bank, TDR.atd_card_no, TDR.atd_card_expiry, TDR.atd_card_refno, TDR.atd_notes, LGR.company_id,
			LGR.ledger_ename, TM.tender_name, TM.edit_ledger, TT.type_description
			FROM public.acc_sess_tenders TDR
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TDR.atd_tndr_ledger
				 INNER JOIN public.tender_master TM ON TM.tender_id = TDR.atd_tndr_id
				 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
			WHERE TDR.atd_branch_id = ibranch_id
				  AND TDR.atd_comp_id = icompany_id
				  AND TDR.atd_acc_year = iacc_year
				  AND TDR.atd_vchr_no = ivoucher_no
			ORDER BY TDR.atd_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) THEN 		--delete transaction
		/*DELETE FROM public.acc_voucher_cheques
			WHERE chq_branch_id = ibranch_id
					AND chq_comp_id = icompany_id
					AND chq_acc_year = iacc_year
					AND chq_vchr_no = ivoucher_no;*/
					
		DELETE FROM public.acc_cheque_details
			WHERE acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_sess_tenders
			WHERE atd_branch_id = ibranch_id
			  	  AND atd_comp_id = icompany_id
				  AND atd_acc_year = iacc_year
				  AND atd_vchr_no = ivoucher_no;					
						
		DELETE FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_voucher_trxs
			WHERE avt_branch_id = ibranch_id
				AND avt_comp_id = icompany_id
				AND avt_acc_year = iacc_year
				AND avt_vchr_no = ivoucher_no;
			
		DELETE FROM public.acc_pendings
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no = ivoucher_no;
					
		DELETE FROM public.acc_voucher_header
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 9) THEN  	--duplicate check no
		OPEN icursor FOR
		SELECT 1 WHERE 1 = 0;
		/*SELECT 1
			FROM public.acc_voucher_cheques
			WHERE chq_branch_id = ibranch_id
					AND chq_comp_id = icompany_id
					AND chq_acc_year = iacc_year
					AND cheque_no = icheque_no
					AND chq_vchr_no != ivoucher_no
					AND chq_status != 'Cheque Returned'
					AND chq_active = TRUE;*/
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10) THEN		--chk duplicate amount entry found on same date
		OPEN icursor FOR
		SELECT 1
			FROM public.acc_voucher_trxs
			WHERE avt_branch_id = ibranch_id
				AND avt_acc_year = iacc_year
				AND avt_vchr_type = 2
				AND avt_lgr_code = iledger_code
				AND avt_vchr_date::date = ivoucher_date::date
				AND avt_vchr_amount = ivoucher_amount
				AND avt_vchr_no != ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11) THEN		--Existence of Adjustment against this voucher to allow edit	
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date
			FROM public.acc_pendings
			WHERE branch_id = branch_id
				AND company_id = icompany_id
				AND acc_year = iacc_year
				AND voucher_no != ivoucher_no
				AND origin_voucher = ivoucher_no
				AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12) THEN		--select payment account
		OPEN icursor FOR
		SELECT
    		LGR.ledger_code,
    		LGR.company_id,
    		CONCAT(LGR.ledger_ename, CASE WHEN iregional = true AND COMP.comp_id IS NOT NULL THEN CONCAT(' -- ', COMP.comp_short) ELSE '' END) AS ledger_ename
		FROM
			public.acc_ledgers LGR
			LEFT JOIN public.companys COMP ON COMP.comp_id = LGR.company_id
			INNER JOIN public.acc_groups AG ON LGR.acc_group = ANY(AG.sub_group_codes)
		WHERE
    		LGR.status = TRUE
    		AND LGR.active_status = TRUE
    		AND AG.group_id = ivoucher_no
    		AND LGR.company_id IN (0, icompany_id)
		ORDER BY
    		CASE WHEN LGR.ledger_code = 100013 THEN 1 ELSE 2 END,
    		LGR.ledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13) THEN		--is allow to adjust advance
		OPEN icursor FOR
		SELECT 1 FROM public.acc_pendings
			WHERE branch_id = ibranch_id
				 AND company_id = icompany_id
				 AND acc_year = iacc_year
				 AND voucher_no = ivoucher_no
				 AND voucher_code NOT IN (5, 3) AND cr_dr = 'Cr';
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 14) THEN		--update print count
		UPDATE public.acc_voucher_trxs
			SET avt_print_count = avt_print_count + 1
			WHERE avt_branch_id = ibranch_id
				AND avt_comp_id = icompany_id
				AND avt_acc_year = iacc_year
				AND avt_vchr_no = ANY(string_to_array(iuser_name, ',')::BIGINT[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17) THEN				--select tender data from json
		OPEN icursor FOR
		SELECT
    		dat.elem ->> 'Id'        AS atd_tndr_id,
    		dat.elem ->> 'Amt'       AS atd_tndr_amt,
    		dat.elem ->> 'Lgr'       AS atd_tndr_ledger,
			dat.elem ->> 'SChrg'     AS atd_schrg_perc,
			dat.elem ->> 'SAmt'      AS atd_schrg_amt,
    		dat.elem ->> 'Bank'      AS atd_card_bank,
			dat.elem ->> 'CardNo'    AS atd_card_no,
    		dat.elem ->> 'Date'      AS atd_card_expiry,
    		dat.elem ->> 'Type'      AS atd_tndr_type,
    		dat.elem ->> 'Notes'     AS atd_notes,
    		dat.elem ->> 'Total'     AS atd_total_amt,
			LGR.company_id, LGR.ledger_ename,
			TM.tender_name, TM.edit_ledger, TT.type_description	
		FROM public.line_colln_list i,
     		 jsonb_array_elements(i.clst_json_data::jsonb -> 'TenderJson') AS dat(elem)
	 		 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = (dat.elem ->> 'Lgr')::BIGINT
	 		 INNER JOIN public.tender_master TM ON TM.tender_id = (dat.elem ->> 'Id')::INT
	 		 INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
		WHERE i.clst_det_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18) THEN			--update default tender id
		UPDATE public.configs
			SET conf_value = ivoucher_refno WHERE conf_id = 110;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;


--app_utils.fm_item_tax_master
DROP FUNCTION app_utils.fm_item_tax_master;

CREATE OR REPLACE FUNCTION app_utils.fm_item_tax_master(
	iflag integer,
	itax_id integer DEFAULT NULL::integer,
	itax_name character varying DEFAULT NULL::character varying,
	icess_type character varying DEFAULT NULL::character varying,
	itaxability_type character varying DEFAULT NULL::character varying,
	isgst_perc numeric DEFAULT NULL::numeric,
	isgst_pur_perc numeric DEFAULT NULL::numeric,
	isgst_sal_lgr bigint DEFAULT NULL::bigint,
	isgst_saltax_lgr bigint DEFAULT NULL::bigint,
	isgst_retsal_lgr bigint DEFAULT NULL::bigint,
	isgst_retsaltax_lgr bigint DEFAULT NULL::bigint,
	isgst_pur_lgr bigint DEFAULT NULL::bigint,
	isgst_purtax_lgr bigint DEFAULT NULL::bigint,
	isgst_retpur_lgr bigint DEFAULT NULL::bigint,
	isgst_retpurtax_lgr bigint DEFAULT NULL::bigint,
	icgst_perc numeric DEFAULT NULL::numeric,
	icgst_pur_perc numeric DEFAULT NULL::numeric,
	icgst_sal_lgr bigint DEFAULT NULL::bigint,
	icgst_saltax_lgr bigint DEFAULT NULL::bigint,
	icgst_retsal_lgr bigint DEFAULT NULL::bigint,
	icgst_retsaltax_lgr bigint DEFAULT NULL::bigint,
	icgst_pur_lgr bigint DEFAULT NULL::bigint,
	icgst_purtax_lgr bigint DEFAULT NULL::bigint,
	icgst_retpur_lgr bigint DEFAULT NULL::bigint,
	icgst_retpurtax_lgr bigint DEFAULT NULL::bigint,
	iigst_perc numeric DEFAULT NULL::numeric,
	iigst_pur_perc numeric DEFAULT NULL::numeric,
	iigst_sal_lgr bigint DEFAULT NULL::bigint,
	iigst_saltax_lgr bigint DEFAULT NULL::bigint,
	iigst_retsal_lgr bigint DEFAULT NULL::bigint,
	iigst_retsaltax_lgr bigint DEFAULT NULL::bigint,
	iigst_pur_lgr bigint DEFAULT NULL::bigint,
	iigst_purtax_lgr bigint DEFAULT NULL::bigint,
	iigst_retpur_lgr bigint DEFAULT NULL::bigint,
	iigst_retpurtax_lgr bigint DEFAULT NULL::bigint,
	icess_perc numeric DEFAULT NULL::numeric,
	icess_pur_perc numeric DEFAULT NULL::numeric,
	icess_unit numeric DEFAULT NULL::numeric,
	icess_pur_unit numeric DEFAULT NULL::numeric,
	icess_saltax_lgr bigint DEFAULT NULL::bigint,
	icess_retsaltax_lgr bigint DEFAULT NULL::bigint,
	icess_purtax_lgr bigint DEFAULT NULL::bigint,
	icess_retpurtax_lgr bigint DEFAULT NULL::bigint,
	iactive_status boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) THEN			--insert
		IF NOT EXISTS (SELECT 1 FROM public.item_tax_master WHERE tax_id = itax_id)
		THEN
			itax_id := (SELECT COALESCE(max(tax_id),0)+1 FROM public.item_tax_master);
			
			INSERT INTO public.item_tax_master(
				tax_id, tax_name, gst_rate, cess_type, cess_perc, cess_unit, sgst_perc, sgst_pur_perc, sgst_sal_lgr, sgst_saltax_lgr, sgst_retsal_lgr, sgst_retsaltax_lgr,
				sgst_pur_lgr, sgst_purtax_lgr, sgst_retpur_lgr, sgst_retpurtax_lgr, cgst_perc, cgst_pur_perc, cgst_sal_lgr, cgst_saltax_lgr,
				cgst_retsal_lgr, cgst_retsaltax_lgr, cgst_pur_lgr, cgst_purtax_lgr, cgst_retpur_lgr, cgst_retpurtax_lgr, igst_perc, igst_pur_perc,
				igst_sal_lgr, igst_saltax_lgr, igst_retsal_lgr, igst_retsaltax_lgr, igst_pur_lgr, igst_purtax_lgr, igst_retpur_lgr,
				igst_retpurtax_lgr, cess_pur_perc, cess_pur_unit, cess_saltax_lgr, cess_retsaltax_lgr, cess_purtax_lgr,
				cess_retpurtax_lgr, status, created_on, created_by, taxability_type)
				VALUES (itax_id, itax_name, iigst_perc, icess_type, icess_perc, icess_unit, isgst_perc, isgst_pur_perc, isgst_sal_lgr, isgst_saltax_lgr,
						isgst_retsal_lgr, isgst_retsaltax_lgr, isgst_pur_lgr, isgst_purtax_lgr, isgst_retpur_lgr, isgst_retpurtax_lgr,
						icgst_perc, icgst_pur_perc, icgst_sal_lgr, icgst_saltax_lgr, icgst_retsal_lgr, icgst_retsaltax_lgr, icgst_pur_lgr, icgst_purtax_lgr, icgst_retpur_lgr, icgst_retpurtax_lgr,
						iigst_perc, iigst_pur_perc, iigst_sal_lgr, iigst_saltax_lgr, iigst_retsal_lgr, iigst_retsaltax_lgr, iigst_pur_lgr, iigst_purtax_lgr, iigst_retpur_lgr, iigst_retpurtax_lgr,
						icess_pur_perc, icess_pur_unit, icess_saltax_lgr, icess_retsaltax_lgr, icess_purtax_lgr, icess_retpurtax_lgr,
						true, NOW(), iuser_name, itaxability_type);
		ELSE
			UPDATE public.item_tax_master
				SET tax_name = itax_name, gst_rate = iigst_perc, cess_type = icess_type, cess_perc = icess_perc, cess_unit = icess_unit, sgst_perc = isgst_perc, sgst_pur_perc = isgst_pur_perc, sgst_sal_lgr = isgst_sal_lgr, sgst_saltax_lgr = isgst_saltax_lgr,
					sgst_retsal_lgr = isgst_retsal_lgr, sgst_retsaltax_lgr = isgst_retsaltax_lgr, sgst_pur_lgr = isgst_pur_lgr, sgst_purtax_lgr = isgst_purtax_lgr, sgst_retpur_lgr = isgst_retpur_lgr, sgst_retpurtax_lgr = isgst_retpurtax_lgr,
					cgst_perc = icgst_perc, cgst_pur_perc = icgst_pur_perc, cgst_sal_lgr = icgst_sal_lgr, cgst_saltax_lgr = icgst_saltax_lgr, cgst_retsal_lgr = icgst_retsal_lgr, cgst_retsaltax_lgr = icgst_retsaltax_lgr, cgst_pur_lgr = icgst_pur_lgr, cgst_purtax_lgr = icgst_purtax_lgr, cgst_retpur_lgr = icgst_retpur_lgr, cgst_retpurtax_lgr = icgst_retpurtax_lgr,
					igst_perc = iigst_perc, igst_pur_perc = iigst_pur_perc, igst_sal_lgr = iigst_sal_lgr, igst_saltax_lgr = iigst_saltax_lgr, igst_retsal_lgr = iigst_retsal_lgr, igst_retsaltax_lgr = iigst_retsaltax_lgr, igst_pur_lgr = iigst_pur_lgr, igst_purtax_lgr = iigst_purtax_lgr, igst_retpur_lgr = iigst_retpur_lgr, igst_retpurtax_lgr = iigst_retpurtax_lgr,
					cess_pur_perc = icess_pur_perc, cess_pur_unit = icess_pur_unit, cess_saltax_lgr = icess_saltax_lgr, cess_retsaltax_lgr = icess_retsaltax_lgr, cess_purtax_lgr = icess_purtax_lgr, cess_retpurtax_lgr = icess_retpurtax_lgr, modified_on = NOW(), modified_by = iuser_name,
					taxability_type = itaxability_type
				WHERE tax_id = itax_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT itax_id AS tax_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) THEN			--select 
		OPEN icursor FOR
		SELECT tax_id, tax_name, sgst_perc, sgst_pur_perc, taxability_type,
				sgst_sal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_sal_lgr) AS sgst_sal_lgr_name,
				sgst_saltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_saltax_lgr) AS sgst_saltax_lgr_name,
				sgst_retsal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_retsal_lgr) AS sgst_retsal_lgr_name,
				sgst_retsaltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_retsaltax_lgr) AS sgst_retsaltax_lgr_name,
				sgst_pur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_pur_lgr) AS sgst_pur_lgr_name,
				sgst_purtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_purtax_lgr) AS sgst_purtax_lgr_name,
				sgst_retpur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_retpur_lgr) AS sgst_retpur_lgr_name,
				sgst_retpurtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = sgst_retpurtax_lgr) AS sgst_retpurtax_lgr_name,
				
				cgst_perc, cgst_pur_perc,
				cgst_sal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_sal_lgr) AS cgst_sal_lgr_name,
				cgst_saltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_saltax_lgr) AS cgst_saltax_lgr_name,
				cgst_retsal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_retsal_lgr) AS cgst_retsal_lgr_name,
				cgst_retsaltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_retsaltax_lgr) AS cgst_retsaltax_lgr_name,
				cgst_pur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_pur_lgr) AS cgst_pur_lgr_name,
				cgst_purtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_purtax_lgr) AS cgst_purtax_lgr_name,
				cgst_retpur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cgst_retpur_lgr) AS cgst_retpur_lgr_name,
				cgst_retpurtax_lgr,(select ledger_ename from public.acc_ledgers where ledger_code = cgst_retpurtax_lgr) AS cgst_retpurtax_lgr_name,
				
				igst_perc, igst_pur_perc,
				igst_sal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_sal_lgr) AS igst_sal_lgr_name,
				igst_saltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_saltax_lgr) AS igst_saltax_lgr_name,
				igst_retsal_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_retsal_lgr) AS igst_retsal_lgr_name,
				igst_retsaltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_retsaltax_lgr) AS igst_retsaltax_lgr_name,
				igst_pur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_pur_lgr) AS igst_pur_lgr_name,
				igst_purtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_purtax_lgr) AS igst_purtax_lgr_name,
				igst_retpur_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_retpur_lgr) AS igst_retpur_lgr_name,
				igst_retpurtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = igst_retpurtax_lgr) AS igst_retpurtax_lgr_name,
				
				cess_perc, cess_pur_perc, cess_unit,
				cess_saltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cess_saltax_lgr) AS cess_saltax_lgr_name,
				cess_retsaltax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cess_retsaltax_lgr) AS cess_retsaltax_lgr_name,
				cess_purtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cess_purtax_lgr) AS cess_purtax_lgr_name,
				cess_retpurtax_lgr, (select ledger_ename from public.acc_ledgers where ledger_code = cess_retpurtax_lgr) AS cess_retpurtax_lgr_name
			FROM public.item_tax_master
			WHERE tax_id = itax_id;
		RETURN icursor;

	ELSIF (iflag = 3) THEN			--delete
		UPDATE public.item_tax_master
			SET status = false,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE tax_id = itax_id
			RETURNING tax_name INTO itax_name;
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4) THEN			--duplicate
		OPEN icursor FOR
		SELECT 1 FROM public.item_tax_master
			WHERE lower(tax_name) = lower(itax_name)
				AND tax_id != itax_id
				AND status = true;
		RETURN icursor;
		
	ELSIF (iflag = 5) THEN			--duplicate	tax detail
		OPEN icursor FOR
		SELECT 1 FROM public.item_tax_master
			WHERE sgst_perc = isgst_perc
				AND sgst_pur_perc = sgst_pur_perc
				AND igst_perc = iigst_perc
				AND igst_pur_perc = iigst_pur_perc
				AND cess_perc = icess_perc
				AND cess_pur_perc = icess_pur_perc
				AND tax_id != itax_id
				AND status = true;
		RETURN icursor;

	END IF;
END;
$BODY$;

--fm printiing grid
DROP FUNCTION app_utils.fm_printing_grids;

CREATE OR REPLACE FUNCTION app_utils.fm_printing_grids(
	iflag integer,
	istyl_id integer DEFAULT NULL::integer,
	istyl_rpt_id integer DEFAULT NULL::integer,
	istyl_name character varying DEFAULT NULL::character varying,
	istyl_size character varying DEFAULT NULL::character varying,
	istyl_method character varying DEFAULT NULL::character varying,
	istyl_media character varying DEFAULT NULL::character varying,
	istyl_xml character varying DEFAULT NULL::character varying,
	istyl_machine character varying DEFAULT NULL::character varying,
	istyl_sql character varying DEFAULT NULL::character varying,
	istyl_role character varying DEFAULT NULL::character varying,
	istyl_preview boolean DEFAULT NULL::boolean,
	istyl_status boolean DEFAULT NULL::boolean,
	istyl_default boolean DEFAULT NULL::boolean,
	istyl_platform character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE prt_id  INTEGER;
DECLARE def_id  INTEGER;

BEGIN
	IF (iflag = 1)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.printing_report_style WHERE rpt_styl_id = istyl_id)
		THEN
			istyl_id := (select coalesce(max(rpt_styl_id),0)+1 from public.printing_report_style where rpt_styl_id < 5000);
			
			INSERT INTO public.printing_report_style(
				rpt_styl_id, rpt_styl_rpt_id, rpt_styl_name, rpt_styl_size, rpt_styl_method, rpt_styl_media, rpt_styl_xml,
				rpt_styl_machine, rpt_styl_sql, rpt_styl_role, rpt_styl_preview, rpt_styl_status, rpt_styl_default,
				created_on, created_by, rpt_styl_platform)
				VALUES (istyl_id, istyl_rpt_id, istyl_name, istyl_size, istyl_method, istyl_media, istyl_xml, istyl_machine,
						istyl_sql, istyl_role, istyl_preview, istyl_status, istyl_default, NOW(), iuser_name, istyl_platform);
		ELSE
			UPDATE public.printing_report_style
				SET rpt_styl_rpt_id = istyl_rpt_id,
					rpt_styl_name = istyl_name,
					rpt_styl_size = istyl_size,
					rpt_styl_method = istyl_method,
					rpt_styl_media = istyl_media,
					rpt_styl_xml = istyl_xml,
					rpt_styl_machine = istyl_machine,
					rpt_styl_sql = istyl_sql,
					rpt_styl_role = istyl_role,
					rpt_styl_preview = istyl_preview,
					rpt_styl_status = istyl_status,
					rpt_styl_default = istyl_default,
					modified_on = NOW(),
					modified_by = iuser_name,
					rpt_styl_platform = istyl_platform
				WHERE rpt_styl_id = istyl_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2) THEN		--select	 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) THEN		--select grid columns
		OPEN icursor FOR
		SELECT column_name, data_type, column_alignment FROM public.grid_columns WHERE grid_id = istyl_id ORDER BY column_no;
		RETURN icursor;
		
	ELSIF (iflag = 4) THEN		--select list	 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_rpt_id = istyl_rpt_id ORDER BY rpt_styl_id;
		RETURN icursor;
		
	ELSIF (iflag = 5) THEN		-- select print util	
		OPEN icursor FOR
		SELECT rpt_styl_method, rpt_styl_media, rpt_styl_xml, rpt_styl_machine
			FROM public.printing_report_style
			WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 6) THEN		 --select active style of group
		OPEN icursor FOR
		SELECT rpt_styl_id, rpt_styl_name, rpt_styl_default
			FROM public.printing_report_style
			WHERE rpt_styl_rpt_id = istyl_rpt_id
			ORDER BY rpt_styl_name;
		RETURN icursor;

	END IF;
END;
$BODY$;

