--add item_tax_master columns which doesn't have
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_perc numeric;
    
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_pur_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_sal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_saltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_retsal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_retsaltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_pur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_purtax_lgr bigint;

ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_retpur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN sgst_retpurtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_pur_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_sal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_saltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_retsal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_retsaltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_pur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_purtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_retpur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cgst_retpurtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_pur_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_sal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_saltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_retsal_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_retsaltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_pur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_purtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_retpur_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN igst_retpurtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_per numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_pur_perc numeric;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_saltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_retsaltax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_purtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_retpurtax_lgr bigint;
ALTER TABLE public.item_tax_master
    ADD COLUMN taxability_type character varying COLLATE pg_catalog."default";
ALTER TABLE public.item_tax_master
    ADD COLUMN cess_pur_unit numeric;
    
UPDATE public.item_tax_master
	SET  sgst_perc = (gst_rate/2)::decimal(15,2),
		 sgst_pur_perc=(gst_rate/2)::decimal(15,2),
		 sgst_sal_lgr = 100020,
		 sgst_saltax_lgr = 100092,
		 sgst_retsal_lgr = 100030,
		 sgst_retsaltax_lgr = 100092,
		 sgst_pur_lgr = 100025,
		 sgst_purtax_lgr = 100092,
		 sgst_retpur_lgr = 100055,
		 sgst_retpurtax_lgr = 100092,
		 cgst_perc = (gst_rate/2)::decimal(15,2),
		 cgst_pur_perc = (gst_rate/2)::decimal(15,2),
		 cgst_sal_lgr = 100020,
		 cgst_saltax_lgr = 100092,
		 cgst_retsal_lgr = 100030,
		 cgst_retsaltax_lgr = 100092,
		 cgst_pur_lgr = 100025,
		 cgst_purtax_lgr = 100092,
		 cgst_retpur_lgr = 100055,
		 cgst_retpurtax_lgr = 100092,
		 igst_perc = gst_rate,
		 igst_pur_perc = gst_rate,
		 igst_sal_lgr = 100020,
		 igst_saltax_lgr = 100092,
		 igst_retsal_lgr = 100030,
		 igst_retsaltax_lgr = 100092,
		 igst_pur_lgr = 100025,
		 igst_purtax_lgr = 100092,
		 igst_retpur_lgr = 100055,
		 igst_retpurtax_lgr = 100092,
		 cess_per = cess_perc,
		 cess_pur_perc = cess_perc,
		 cess_saltax_lgr = 100139,
		 cess_retsaltax_lgr = 100139,
		 cess_purtax_lgr = 100139,
		 cess_retpurtax_lgr = 100139,
		 taxability_type = $$Taxable$$,
		 cess_pur_unit = cess_unit;    
                                                                                                                                                        

--create app_utils.fm_item_tax_master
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
				igst_retpurtax_lgr, cess_perc, cess_pur_perc, cess_unit, cess_pur_unit, cess_saltax_lgr, cess_retsaltax_lgr, cess_purtax_lgr,
				cess_retpurtax_lgr, active_status, created_on, created_by, taxability_type)
				VALUES (itax_id, itax_name, iigst_perc, icess_type, icess_perc, icess_unit, isgst_perc, isgst_pur_perc, isgst_sal_lgr, isgst_saltax_lgr,
						isgst_retsal_lgr, isgst_retsaltax_lgr, isgst_pur_lgr, isgst_purtax_lgr, isgst_retpur_lgr, isgst_retpurtax_lgr,
						icgst_perc, icgst_pur_perc, icgst_sal_lgr, icgst_saltax_lgr, icgst_retsal_lgr, icgst_retsaltax_lgr, icgst_pur_lgr, icgst_purtax_lgr, icgst_retpur_lgr, icgst_retpurtax_lgr,
						iigst_perc, iigst_pur_perc, iigst_sal_lgr, iigst_saltax_lgr, iigst_retsal_lgr, iigst_retsaltax_lgr, iigst_pur_lgr, iigst_purtax_lgr, iigst_retpur_lgr, iigst_retpurtax_lgr,
						icess_perc, icess_pur_perc, icess_unit, icess_pur_unit, icess_saltax_lgr, icess_retsaltax_lgr, icess_purtax_lgr, icess_retpurtax_lgr,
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




--drop and add dropdowns 5063, 5064, 5065
DELETE FROM public.dropdown_list WHERE dropdown_id IN (5063, 5064, 5065);
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5063, $$Ledgers List (Purchase Acc)$$, $$SELECT 
	ledger_code, ledger_ename
FROM 
	public.acc_ledgers
WHERE 
	status = true AND active_status = true AND 
	acc_group = ANY(ARRAY(SELECT sub_group_codes 
						  FROM public.acc_groups 
						  WHERE group_id =  6))
ORDER BY 
	ledger_ename;$$, $$1$$, $$A$$, $$1$$, $$1$$, 10, false, 0);
	
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5064, $$Ledger List (Sales Acc)$$, $$SELECT 
	ledger_code, ledger_ename
FROM 
	public.acc_ledgers
WHERE 
	status = true AND active_status = true AND 
	acc_group = ANY(ARRAY(SELECT sub_group_codes 
						  FROM public.acc_groups
						  WHERE group_id =  7))
ORDER BY 
	ledger_ename;$$, $$1$$, $$A$$, $$1$$, $$1$$, 10, false, 0);
	
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5065, $$Ledgers List (Duties & Tax)$$, $$SELECT 
	ledger_code, ledger_ename, ledger_short
FROM 
	public.acc_ledgers
WHERE 
	status = true AND active_status = true 
	AND acc_group = ANY(ARRAY(SELECT sub_group_codes 
							  FROM public.acc_groups
							  WHERE group_id =  21))
ORDER BY 
	ledger_ename;$$, $$1$$, $$A$$, $$1$$, $$1,2$$, 10, false, 0);
	
DELETE FROM public.dropdown_columns WHERE dropdown_id IN (5063, 5064, 5065);
	
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5065,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5065,	1,	$$Text$$,	$$Ledger Name$$,	0,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5065,	2,	$$Text$$,	$$Short$$,	0,	false,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5064,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5064,	1,	$$Text$$,	$$Ledger Name$$,	0,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5063,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5063,	1,	$$Text$$,	$$Ledger Name$$,	0,	true,	$$Left$$,	true);
	


--drop and add 513 report
DELETE FROM public.grid_columns WHERE grid_id = 513;
DELETE FROM public.grid_details WHERE grid_id = 513;
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (513, $$Tax List$$, null, $$SELECT
	tax_id, tax_name, taxability_type, sgst_perc, cgst_perc, igst_perc, cess_perc, cess_unit
FROM
	public.item_tax_master
WHERE
	status = TRUE
ORDER BY
	tax_id;$$, $$QtRPT$$, null, 0, $$Ascending$$, true, null);
	

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	1,	$$Text$$,	$$Tax Name$$,	19.968,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	2,	$$Text$$,	$$Type$$,	10.596,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	3,	$$Number$$,	$$SGST %$$,	12.513,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	4,	$$Number$$,	$$CGST %$$,	14.696,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	5,	$$Number$$,	$$IGST %$$,	11.821,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	6,	$$Number$$,	$$CESS %$$,	17.359,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	513,	7,	$$Number$$,	$$CESS UOM$$,	11.555,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);


--acc group names
Update acc_groups set group_name = 'Direct Expenses' WHERE group_id = 	5	;
Update acc_groups set group_name = 'Purchase Accounts' WHERE group_id = 	6	;
Update acc_groups set group_name = 'Sales Accounts' WHERE group_id = 	7	;
Update acc_groups set group_name = 'Indirect Expenses' WHERE group_id = 	8	;
Update acc_groups set group_name = 'Branch / Divisions' WHERE group_id = 	9	;
Update acc_groups set group_name = 'Fixed Assets' WHERE group_id = 	10	;
Update acc_groups set group_name = 'Current Assets' WHERE group_id = 	11	;
Update acc_groups set group_name = 'Bank Accounts' WHERE group_id = 	12	;
Update acc_groups set group_name = 'Cash-in-Hand' WHERE group_id = 	13	;
Update acc_groups set group_name = 'Investments' WHERE group_id = 	14	;
Update acc_groups set group_name = 'Loans & Advances (Asset)' WHERE group_id = 	15	;
Update acc_groups set group_name = 'Sundry Debtors' WHERE group_id = 	16	;
Update acc_groups set group_name = 'Account Receivable' WHERE group_id = 	17	;
Update acc_groups set group_name = 'Current Liabilities' WHERE group_id = 	18	;
Update acc_groups set group_name = 'Loans (Liability)' WHERE group_id = 	19	;
Update acc_groups set group_name = 'Capital Account' WHERE group_id = 	20	;
Update acc_groups set group_name = 'Duties & Taxes' WHERE group_id = 	21	;
Update acc_groups set group_name = 'Provisions' WHERE group_id = 	22	;
Update acc_groups set group_name = 'Sundry Creditors' WHERE group_id = 	23	;
Update acc_groups set group_name = 'Account Payable' WHERE group_id = 	24	;
Update acc_groups set group_name = 'Bank OD A/c' WHERE group_id = 	25	;
Update acc_groups set group_name = 'Indirect Incomes' WHERE group_id = 	26	;
Update acc_groups set group_name = 'Direct Incomes' WHERE group_id = 	27	;
Update acc_groups set group_name = 'Cheques-in-hand' WHERE group_id = 	28	;
Update acc_groups set group_name = 'Coupon Vendor' WHERE group_id = 	29	;
Update acc_groups set group_name = 'Furniture and Fixtures' WHERE group_id = 	30	;
Update acc_groups set group_name = 'Plant and Machinery' WHERE group_id = 	31	;
Update acc_groups set group_name = 'Deposits (Asset)' WHERE group_id = 	32	;
Update acc_groups set group_name = 'Admin Expenses' WHERE group_id = 	33	;
Update acc_groups set group_name = 'Employee Expenses' WHERE group_id = 	34	;
Update acc_groups set group_name = 'Printing and Stationery' WHERE group_id = 	35	;
Update acc_groups set group_name = 'Repair and Maintenance' WHERE group_id = 	36	;
Update acc_groups set group_name = 'Telephone and Fax' WHERE group_id = 	37	;
Update acc_groups set group_name = 'Other Income' WHERE group_id = 	38	;
Update acc_groups set group_name = 'Other Expenses' WHERE group_id = 	39	;
Update acc_groups set group_name = 'Discount Receivables' WHERE group_id = 	40	;
Update acc_groups set group_name = 'Discount Payables' WHERE group_id = 	41	;
Update acc_groups set group_name = 'Reserves & Surplus' WHERE group_id = 	42	;
Update acc_groups set group_name = 'Bank/Cash Credit' WHERE group_id = 	43	;
Update acc_groups set group_name = 'Current Liabilities and Provision' WHERE group_id = 	44	;
Update acc_groups set group_name = 'Stock-in-Hand' WHERE group_id = 	45	;
Update acc_groups set group_name = 'Miscelaneous Expenditure' WHERE group_id = 	46	;
Update acc_groups set group_name = 'Depreciation' WHERE group_id = 	47	;
Update acc_groups set group_name = 'Provision for Tax' WHERE group_id = 	48	;
Update acc_groups set group_name = 'Suppliers' WHERE group_id = 	49	;
Update acc_groups set group_name = 'Other Suppliers' WHERE group_id = 	50	;
Update acc_groups set group_name = 'Secured Loans' WHERE group_id = 	51	;
Update acc_groups set group_name = 'UnSecured Loans' WHERE group_id = 	52	;
Update acc_groups set group_name = 'Customers' WHERE group_id = 	53	;
Update acc_groups set group_name = 'Vehicles' WHERE group_id = 	54	;
Update acc_groups set group_name = 'Loans(Assets)' WHERE group_id = 	55	;
Update acc_groups set group_name = 'Secured Creditors' WHERE group_id = 	56	;
Update acc_groups set group_name = 'Other Customers' WHERE group_id = 	57	;
Update acc_groups set group_name = 'Outstanding Liabilities' WHERE group_id = 	58	;
Update acc_groups set group_name = 'Branch Outwards' WHERE group_id = 	59	;
Update acc_groups set group_name = 'Branch Inwards' WHERE group_id = 	60	;
Update acc_groups set group_name = 'Land and Buildings' WHERE group_id = 	61	;
Update acc_groups set group_name = 'Third Party Finance' WHERE group_id = 	62	;
Update acc_groups set group_name = 'Transporters' WHERE group_id = 	63	;
Update acc_groups set group_name = 'Service Income' WHERE group_id = 	64	;

update acc_groups set group_default = true where group_id < 65;

update public.dropdown_list set dropdown_sql = $$SELECT
	group_id,
	group_name,
	group_short
FROM
	public.acc_groups
WHERE
	status = true
	AND parent_group != 0
ORDER BY
	group_name;$$ WHERE dropdown_id = 5025;


--upadte public.facc_groups
DROP FUNCTION public.facc_groups;

CREATE OR REPLACE FUNCTION public.facc_groups(
	iflag integer,
	igroup_id integer DEFAULT NULL::integer,
	igroup_name character varying DEFAULT NULL::character varying,
	igroup_short character varying DEFAULT NULL::character varying,
	iparent_group integer DEFAULT NULL::integer,
	igroup_sort integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE crdr        CHARACTER(2);
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		SELECT group_type INTO crdr FROM public.acc_groups WHERE group_id = iparent_group;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = igroup_id)
		THEN
			INSERT INTO public.acc_groups(
				group_name, parent_group, group_sort, group_company, group_type, group_short, status, sub_group_codes)
				VALUES (igroup_name, iparent_group, igroup_sort, 0, crdr, igroup_short, true, ARRAY[0])
						RETURNING group_id INTO igroup_id;
				
			UPDATE public.acc_groups
				SET sub_group_codes = ARRAY[igroup_id]
				WHERE group_id = igroup_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, iuser_id=>iuser_id);				
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>16, ilog_keyno=>igroup_id) INTO source_json;
			
			with RECURSIVE cte (group_id, parent_group) AS (
  		 		SELECT 0, parent_group
					FROM public.acc_groups
					WHERE group_id = igroup_id
				
  		 		UNION ALL
				
  		 		SELECT acc.group_id, acc.parent_group
					FROM public.acc_groups acc
					INNER JOIN cte ON acc.group_id = cte.parent_group
			)
			
			UPDATE public.acc_groups
				SET sub_group_codes = array_remove(sub_group_codes, igroup_id)
				WHERE group_id IN (SELECT group_id FROM cte);
				
			UPDATE public.acc_groups
				SET group_name = igroup_name, parent_group = iparent_group, group_sort = igroup_sort, 
					group_short = igroup_short, group_type = crdr
				WHERE group_id = igroup_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT group_id, parent_group
				FROM public.acc_groups
				WHERE group_id = iparent_group
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || igroup_id
			WHERE group_id IN (SELECT group_id FROM cte);		
		
		OPEN icursor FOR 
		SELECT igroup_id;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) THEN 		--select	 
		IF EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = igroup_id AND group_default = true)
		THEN
			RAISE EXCEPTION 'Default account group cannot be edited';
			return;
		END IF;

		OPEN icursor FOR
		SELECT AG.*, PG.group_name AS parent_name
			FROM public.acc_groups AG
				 INNER JOIN public.acc_groups PG ON PG.group_id = AG.parent_group
			WHERE AG.group_id = igroup_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN		--delete	
		IF EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = igroup_id AND group_default = true) 
		THEN
			RAISE EXCEPTION 'Default account group cannot be deleted';
			return;
		END IF;
		
		UPDATE public.acc_groups SET status = false WHERE group_id = igroup_id RETURNING group_name INTO igroup_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, iuser_id=>iuser_id);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5) THEN			--duplicate	
		OPEN icursor FOR
		SELECT 1 FROM public.acc_groups
			WHERE lower(group_name) = lower(igroup_name)
				AND group_id != igroup_id;
				--AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) THEN			--update recursive group nos
		FOR temprow IN
			select group_id from public.acc_groups order by group_id
		LOOP
			with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT 0, parent_group
				FROM public.acc_groups
				WHERE group_id = temprow.group_id
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || temprow.group_id
			WHERE group_id IN (SELECT group_id FROM cte);
		END LOOP;
		
	END IF;
END;
$BODY$;



