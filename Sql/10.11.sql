--UUID OPERATIONS




--add grid 834

--drop and insert tables 586

--add drop down 5076
--CREATE TYPE app_utils.t_sales_ctx AS

--CREATE OR REPLACE FUNCTION app_utils.fx_sales_ewaybill;

CREATE SCHEMA inventory
    AUTHORIZATION postgres;
    
CREATE SCHEMA sales
    AUTHORIZATION postgres;
    
CREATE SCHEMA accounts
    AUTHORIZATION postgres;        


--add grid 835
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (835, $$ePosGo - Stock(Batch = 0)$$, null, $$SELECT
    gdn.godown_name,
    ''  AS batch_no,
    ''  AS serial_no,
    ''  AS batch_date,
    ''  AS expiry_date,
    ''  AS max_price,
    SUM(s.stock) AS stock_qty,
    u.unit_desc,
    ''  AS rate,
    ''  AS remarks,
    ''  AS min_price,
    s.unit_id,
    s.godown_id,
    ''  AS stock_data
FROM public.stocks  AS s
JOIN public.godowns AS gdn ON gdn.godown_id = s.godown_id
JOIN public.units   AS u   ON u.unit_id    = s.unit_id
WHERE
    s.acc_year = ':iacc_year'
    AND s.item_id = :iitem_id
    AND (:iunit_id     = 0 OR s.unit_id    = :iunit_id)
    AND (:icompany_id  = 0 OR s.company_id = :icompany_id)
GROUP BY
    gdn.godown_name,
    s.unit_id,
    s.godown_id,
    u.unit_desc
HAVING
    SUM(s.stock) <> 0
ORDER BY
    s.unit_id,
    s.godown_id;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
    
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	0,	$$Text$$,	$$Godown$$,	45.824,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	1,	$$Text$$,	$$Batch No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	2,	$$Text$$,	$$Serial No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	3,	$$Text$$,	$$Mfg Date$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	4,	$$Text$$,	$$Exp Date$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	5,	$$NumberTS$$,	$$Mrp$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	6,	$$NumericTS$$,	$$Stock$$,	25.268,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	7,	$$Text$$,	$$Packing$$,	28.908,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	8,	$$NumberTS$$,	$$Rate$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	9,	$$Text$$,	$$Remarks$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	10,	$$NumberTS$$,	$$Min$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	11,	$$Text$$,	$$Unit ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	12,	$$Text$$,	$$Godown ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	835,	13,	$$Text$$,	$$Stock ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
    
    
--add grid 836
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (836, $$ePosGo - Stock(Mrp&Selling)$$, null, $$SELECT
    gdn.godown_name,
    '' AS batch_no,
    '' AS serial_no,
    '' AS batch_date,
    '' AS expiry_date,

    s.max_price,
    SUM(s.stock) AS stock_qty,

    u.unit_desc,

    CASE :iprice_level
        WHEN 1 THEN s.sales_pricea
        WHEN 2 THEN s.sales_priceb
        WHEN 3 THEN s.sales_pricec
        WHEN 5 THEN s.max_price
        WHEN 6 THEN s.min_price
        WHEN 7 THEN MAX(s.cost_price)
    END AS selling_price,

    s.remarks,
    s.min_price,
    s.unit_id,
    s.godown_id,

    cp.cost_price

FROM public.stocks s
JOIN public.godowns gdn ON gdn.godown_id = s.godown_id
JOIN public.units   u   ON u.unit_id    = s.unit_id

-- Latest cost price per unit & max_price
LEFT JOIN LATERAL (
    SELECT cost_price
    FROM public.stocks s2
    WHERE s2.acc_year  = ':iacc_year'
      AND s2.item_id   = s.item_id
      AND s2.unit_id   = s.unit_id
      AND s2.max_price = s.max_price
    ORDER BY s2.stock_date DESC
    LIMIT 1
) cp ON true

WHERE
    s.acc_year = ':iacc_year'
    AND s.item_id = :iitem_id
    AND (:iunit_id    = 0 OR s.unit_id    = :iunit_id)
    AND (:igodown_id  = 0 OR s.godown_id  = :igodown_id)
    AND (:icompany_id = 0 OR s.company_id = :icompany_id)

GROUP BY
    gdn.godown_name,
    u.unit_desc,
    s.unit_id,
    s.godown_id,
    s.max_price,
    s.sales_pricea,
    s.sales_priceb,
    s.sales_pricec,
    s.min_price,
    s.remarks,
    cp.cost_price

HAVING
    (:izero_stock = TRUE OR SUM(s.stock) <> 0)

ORDER BY
    s.godown_id,
    s.unit_id,
    s.max_price;
$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	0,	$$Text$$,	$$Godown Name$$,	23.725,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	1,	$$Text$$,	$$Batch No$$,	28.160,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	2,	$$Text$$,	$$Serial No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	3,	$$Date$$,	$$Mfg Date$$,	10.37,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	4,	$$Date$$,	$$Expiry Date$$,	18.625,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	5,	$$NumberTS$$,	$$Mrp$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	6,	$$NumberTS$$,	$$Stock$$,	17.295,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	7,	$$Text$$,	$$Pack$$,	21.508,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	8,	$$NumberTS$$,	$$Rate$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	9,	$$Text$$,	$$Remarks$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	10,	$$NumberTS$$,	$$Min$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	11,	$$Number$$,	$$Unit ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	12,	$$Number$$,	$$Godown ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	836,	13,	$$Text$$,	$$Stock ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);



--add grid 837
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (837, $$ePosGo - Stock(Bacth Selection)$$, null, $$SELECT
    gdn.godown_name,
    st.batch_no,
    st.serial_no,
    st.batch_date,
    st.expiry_date,
    '' AS max_price,
    SUM(st.stock) AS stock_qty,
    un.unit_desc,
    '' AS sales_price,
    '' AS remarks,
    '' AS min_price,
    st.unit_id,
    st.godown_id,
    '' AS stock_data
FROM public.stocks st
	 JOIN public.godowns gdn ON gdn.godown_id = st.godown_id
	 JOIN public.units un ON un.unit_id = st.unit_id
WHERE st.branch_id  = :ibranch_id
  AND st.company_id = :icompany_id
  AND st.acc_year   = ':iacc_year'
  AND st.item_id    = :iitem_id
  AND st.unit_id    = :iunit_id  
  AND (:igodown_id = 0 OR st.godown_id = :igodown_id)
GROUP BY
    gdn.godown_name,
    st.batch_no,
    st.serial_no,
    st.batch_date,
    st.expiry_date,
    st.unit_id,
    st.godown_id,
    un.unit_desc
HAVING SUM(st.stock) <> 0
ORDER BY
    st.godown_id,
    st.unit_id,
    st.expiry_date;
$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);


INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	0,	$$Text$$,	$$Godown Name$$,	23.725,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	1,	$$Text$$,	$$Batch No$$,	28.160,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	2,	$$Text$$,	$$Serial No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	3,	$$Date$$,	$$Mfg Date$$,	10.37,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	4,	$$Date$$,	$$Expiry Date$$,	18.625,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	5,	$$NumberTS$$,	$$Mrp$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	6,	$$NumberTS$$,	$$Stock$$,	17.295,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	7,	$$Text$$,	$$Pack$$,	21.508,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	8,	$$NumberTS$$,	$$Rate$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	9,	$$Text$$,	$$Remarks$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	10,	$$NumberTS$$,	$$Min$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	11,	$$Number$$,	$$Unit ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	12,	$$Number$$,	$$Godown ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	837,	13,	$$Text$$,	$$Stock ID$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);





-- Table: public.sale_bill_entries

-- DROP TABLE public.sale_bill_entries;

CREATE TABLE public.sale_bill_txn_items
(
	sdet_det_id uuid NOT NULL DEFAULT uuid_generate_v4(),
	sdet_bil_id uuid NOT NULL,
	sdet_vchr_id uuid NOT NULL,
	sdet_ord_det_id uuid,
	sdet_item_id uuid NOT NULL,
	sdet_unit_id uuid NOT NULL,
	sdet_godown_id uuid,
	
	sdet_lgr_loc_sal uuid,
    sdet_lgr_igst_sal uuid,
    sdet_lgr_cgst_tax uuid,
    sdet_lgr_sgst_tax uuid,
    sdet_lgr_igst_tax uuid,
    sdet_lgr_cess_tax uuid,
	sdet_tax_code uuid,
	sdet_sch_id uuid,
	sdet_rep_id uuid,
	
	sdet_price_lvl integer NOT NULL,
	
	
	
	--sdet_ord_detid bigint,
	--sdet_bill_id bigint NOT NULL DEFAULT nextval('sale_bill_entries_sdet_bill_id_seq'::regclass),
	--sdet_vchr_no bigint NOT NULL,
	sdet_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    --sdet_sl_id bigint NOT NULL DEFAULT nextval('sale_bill_entries_sdet_sl_id_seq'::regclass),
	--sdet_item_id integer NOT NULL,
    --sdet_unit_id integer NOT NULL,
	
	--sdet_sch_id integer,
	--sdet_rep_id integer,
	--sdet_godown_id integer,
	--sdet_tax_code integer NOT NULL,
	--sdet_lgr_loc_sal bigint,
    --sdet_lgr_igst_sal bigint,
    --sdet_lgr_cgst_tax bigint,
    --sdet_lgr_sgst_tax bigint,
    --sdet_lgr_igst_tax bigint,
    --sdet_lgr_cess_tax bigint
    
    
    

        
    sdet_ord_type character varying(50) COLLATE pg_catalog."default",
    sdet_ord_qty numeric(15,4),
    
    sdet_ord_refno character varying COLLATE pg_catalog."default",
    sdet_item_slno integer NOT NULL,

    sdet_item_qty numeric(15,4) NOT NULL,
    sdet_qty_length numeric(15,4) NOT NULL,
    sdet_return_qty numeric(15,4) DEFAULT 0,
    sdet_item_weight numeric(15,4),
    sdet_item_eancode character varying(100) COLLATE pg_catalog."default",
    
    sdet_incl_tax boolean,
    sdet_promo_flag character(1) COLLATE pg_catalog."default",
    sdet_free_flag character(1) COLLATE pg_catalog."default",
    sdet_service_item character(1) COLLATE pg_catalog."default",
    
    
    sdet_batch_no character varying(100) COLLATE pg_catalog."default",
    sdet_batch_date date,
    sdet_serial_no character varying(100) COLLATE pg_catalog."default",
    sdet_imei_no1 character varying COLLATE pg_catalog."default",
    sdet_imei_no2 character varying COLLATE pg_catalog."default",
    sdet_expiry_date date,
    sdet_stock_qty numeric(15,4) NOT NULL,
    sdet_item_rate numeric(15,4),
    sdet_rate_btax numeric(15,4),
    sdet_disc_perc numeric(15,4),
    sdet_disc_qty numeric(15,4),
    sdet_disc_amt numeric(15,4),
    sdet_adis1_perc numeric(15,4),
    sdet_adis1_amt numeric(15,4),
    sdet_adis2_perc numeric(15,4),
    sdet_adis2_qty numeric(15,4),
    sdet_adis2_amt numeric(15,4),
    sdet_sch_perc numeric(15,4),
    sdet_sch_qty numeric(15,4),
    sdet_sch_amt numeric(15,4),
    sdet_bsch_perc numeric(15,4),
    sdet_bsch_qty numeric(15,4),
    sdet_bschm_amt numeric(15,4),
    sdet_cdis_perc numeric(15,4),
    sdet_cdis_amt numeric(15,4),
    sdet_gross_amt numeric(15,4),
    sdet_tax_perc numeric(15,4),
    sdet_tax_amt numeric(15,4),
    sdet_cgst_perc numeric(15,4),
    sdet_cgst_amt numeric(15,4),
    sdet_sgst_perc numeric(15,4),
    sdet_sgst_amt numeric(15,4),
    sdet_igst_perc numeric(15,4),
    sdet_igst_amt numeric(15,4),
    sdet_cess_perc numeric(15,4),
    sdet_cess_unit numeric(15,4),
    sdet_cess_amt numeric(15,4),
    sdet_acess_perc numeric(15,4),
    sdet_acess_unit numeric(15,4),
    sdet_acess_amt numeric(15,4),
    sdet_freight_qty numeric(15,4),
    sdet_freight_amt numeric(15,4),
    sdet_load_qty numeric(15,4),
    sdet_load_amt numeric(15,4),
    sdet_unload_qty numeric(15,4),
    sdet_unload_amt numeric(15,4),
    sdet_round_off numeric(15,4),
    sdet_net_amt numeric(15,4),
    sdet_cost_price numeric(15,4),
    sdet_max_price numeric(15,4),
    sdet_min_price numeric(15,4),
    sdet_act_price numeric(15,4),
    sdet_sold_price numeric(15,4),
    sdet_item_profit numeric(15,4),
    sdet_cost_wot numeric(15,4),
    sdet_sold_wot numeric(15,4),
    sdet_profit_wot numeric(15,4),    
    sdet_rep_perc numeric(15,4),
    sdet_rep_amt numeric(15,4),
    sdet_item_notes character varying COLLATE pg_catalog."default",
    sdet_item_del boolean DEFAULT false,
    sdet_ord_length numeric,
    sdet_ret_length numeric(15,2),
	
	sdet_is_active boolean NOT NULL DEFAULT true,
    sdet_is_deleted boolean NOT NULL DEFAULT false,
    sdet_src_device character varying(10) COLLATE pg_catalog."default" NOT NULL,
    sdet_src_device_id character varying COLLATE pg_catalog."default" NOT NULL,
    sdet_version_no integer NOT NULL DEFAULT 1,
    sdet_created_at timestamp with time zone NOT NULL DEFAULT now(),
    sdet_updated_at timestamp with time zone NOT NULL DEFAULT now(),
    sdet_synced_at timestamp with time zone

);
