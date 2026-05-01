CREATE TABLE IF NOT EXISTS public.gate_inward_postings
(
    post_refid bigserial NOT NULL,
    post_date timestamp without time zone,
    post_acc_year character(9) COLLATE pg_catalog."default",
    post_company_id integer,
    post_pur_voucher_no bigint NOT NULL,
    post_pur_det_id bigint NOT NULL,
    post_pur_godown_id integer NOT NULL,
    post_inw_voucher_no bigint NOT NULL,
    post_inw_det_id bigint NOT NULL,
    post_inw_qty numeric NOT NULL
) PARTITION BY LIST (post_acc_year);

ALTER TABLE IF EXISTS public.gate_inward_postings
    OWNER to postgres;


CREATE TABLE public.gate_inward_postings_2023_2024 PARTITION OF public.gate_inward_postings
    FOR VALUES IN ('2023-2024')
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.gate_inward_postings_2023_2024
    OWNER to postgres;
CREATE TABLE IF NOT EXISTS public.sale_dtl_pack
(
    acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    voucher_no bigint NOT NULL,
    bill_refno character varying COLLATE pg_catalog."default",
    unit_id integer NOT NULL,
    unit_count integer NOT NULL,
    pack_time timestamp without time zone,
    loading_chrg numeric,
    freight_chrg numeric
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.sale_dtl_pack
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS idx_sdtlpack_voucher_no
    ON public.sale_dtl_pack USING btree
    (voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;
CREATE TABLE IF NOT EXISTS public.master_qtywise_rates
(
    item_id integer NOT NULL,
    unit_id integer NOT NULL,
    price_level integer NOT NULL,
    start_qty numeric NOT NULL,
    end_qty numeric,
    profit_rate numeric,
    sales_price numeric NOT NULL,
    status boolean,
    CONSTRAINT fkey_mqr_item_unit FOREIGN KEY (unit_id, item_id)
        REFERENCES public.item_unit_rates (unit_id, item_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.master_qtywise_rates
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS idx_mqr_itemunit
    ON public.master_qtywise_rates USING btree
    (item_id ASC NULLS LAST, unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
CREATE TABLE IF NOT EXISTS public.gate_inward
(
    gatinv_id bigserial NOT NULL,
    gatinv_refno bigint NOT NULL,
    gatinv_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    gatinv_voucher_no bigint NOT NULL,
    gatinv_vchtype integer NOT NULL,
    gatinv_type character varying COLLATE pg_catalog."default" NOT NULL,
    gatinv_company_id integer NOT NULL,
    gatinv_date timestamp without time zone NOT NULL,
    gatinv_vehicle integer,
    gatinv_driver integer,
    gatinv_supervisor integer,
    gatinv_transporter integer NOT NULL,
    gatinv_area_id integer NOT NULL,
    gatinv_vehtype character varying COLLATE pg_catalog."default",
    gatinv_loading boolean,
    gatinv_freight numeric,
    gatinv_weight numeric,
    gatinv_party_code integer,
    gatinv_remarks character varying COLLATE pg_catalog."default",
    gatinv_systime timestamp without time zone,
    gatinv_user_id integer,
    gatinv_counter character varying COLLATE pg_catalog."default",
    gatinv_status boolean NOT NULL,
    gatinv_completed boolean NOT NULL,
    gatinv_cancelled boolean NOT NULL,
    CONSTRAINT pkey_ginv_id PRIMARY KEY (gatinv_id, gatinv_acc_year)
) PARTITION BY LIST (gatinv_acc_year);

ALTER TABLE IF EXISTS public.gate_inward
    OWNER to postgres;


CREATE TABLE public.gate_inward_2023_2024 PARTITION OF public.gate_inward
    FOR VALUES IN ('2023-2024')
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.gate_inward_2023_2024
    OWNER to postgres;
CREATE TABLE IF NOT EXISTS public.expiry_return
(
    expret_id bigserial NOT NULL,
    expret_refno character varying COLLATE pg_catalog."default",
    expret_date timestamp without time zone NOT NULL,
    customer_id integer NOT NULL,
    company_id integer,
    salesman_id integer[],
    items_count integer,
    bags_count numeric,
    taxable_amt numeric,
    item_disc_amt numeric,
    sch_disc_amt numeric,
    item_tax_amt numeric,
    item_cess_amt numeric,
    round_off numeric,
    expret_amount numeric,
    status boolean,
    remarks character varying COLLATE pg_catalog."default",
    print_count integer DEFAULT 0,
    ts_date timestamp without time zone,
    CONSTRAINT pkey_expret_id PRIMARY KEY (expret_id)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.expiry_return
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS idx_pkey_expret
    ON public.expiry_return USING btree
    (expret_id ASC NULLS LAST)
    TABLESPACE pg_default;
CREATE TABLE IF NOT EXISTS public.loading_charges
(
    load_id integer NOT NULL,
    from_weight numeric NOT NULL,
    to_weight numeric NOT NULL,
    load_chrg numeric NOT NULL,
    unload_chrg numeric NOT NULL,
    status boolean DEFAULT true,
    CONSTRAINT pkey_loading_charges_load_id PRIMARY KEY (load_id)
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.loading_charges
    OWNER to postgres;
CREATE TABLE IF NOT EXISTS public.sales_dispatch_bills
(
    dispatch_serial bigserial NOT NULL,
    dispatch_id bigint NOT NULL,
    dispatch_no character varying COLLATE pg_catalog."default",
    acc_year character(9) COLLATE pg_catalog."default",
    bill_vchno bigint NOT NULL,
    bill_slno integer,
    bill_refno character varying COLLATE pg_catalog."default" NOT NULL,
    bill_amt numeric,
    weight_kg numeric,
    small_bags integer,
    big_bags integer,
    freight_amt numeric,
    cooly_amt numeric,
    status boolean
) PARTITION BY LIST (acc_year);

ALTER TABLE IF EXISTS public.sales_dispatch_bills
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS idx_dispatch_id
    ON public.sales_dispatch_bills USING btree
    (dispatch_id ASC NULLS LAST)
;


CREATE TABLE public.sales_dispatch_bills_2023_2024 PARTITION OF public.sales_dispatch_bills
    FOR VALUES IN ('2023-2024')
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.sales_dispatch_bills_2023_2024
    OWNER to postgres;
CREATE TABLE IF NOT EXISTS public.gate_inward_dtl
(
    inwdtl_det_id bigserial NOT NULL,
    inwdtl_inw_id bigint NOT NULL,
    inwdtl_acc_year character(9) COLLATE pg_catalog."default",
    inwdtl_voucher_no bigint NOT NULL,
    inwdtl_refno bigint NOT NULL,
    inwdtl_item_slno integer NOT NULL,
    inwdtl_item_id integer NOT NULL,
    inwdtl_unit_id integer NOT NULL,
    inwdtl_godown_id integer NOT NULL,
    inwdtl_curr_stock numeric,
    inwdtl_qty numeric NOT NULL,
    inwdtl_adj_qty numeric NOT NULL DEFAULT 0,
    inwdtl_return_qty numeric,
    inwdtl_status boolean NOT NULL,
    inwdtl_completed boolean DEFAULT false,
    inwdtl_canceled boolean DEFAULT false,
    inwdtl_weight numeric,
    inwdtl_loading numeric,
    inwdtl_freight numeric,
    inwdtl_remarks character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_inwdtl_godown FOREIGN KEY (inwdtl_godown_id)
        REFERENCES public.godowns (godown_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_inwdtl_item_unit FOREIGN KEY (inwdtl_unit_id, inwdtl_item_id)
        REFERENCES public.item_unit_rates (unit_id, item_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) PARTITION BY LIST (inwdtl_acc_year);

ALTER TABLE IF EXISTS public.gate_inward_dtl
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS fki_fkey_inwdtl_godown
    ON public.gate_inward_dtl USING btree
    (inwdtl_godown_id ASC NULLS LAST)
;


CREATE TABLE public.gate_inward_dtl_2023_2024 PARTITION OF public.gate_inward_dtl
    FOR VALUES IN ('2023-2024')
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.gate_inward_dtl_2023_2024
    OWNER to postgres;
CREATE TABLE IF NOT EXISTS public.expiry_return_detail
(
    ret_detid bigserial NOT NULL,
    ret_id bigint,
    ret_refno character varying COLLATE pg_catalog."default",
    ret_type character varying COLLATE pg_catalog."default",
    ret_item_id integer,
    ret_unit_id integer,
    ret_batch_no character varying COLLATE pg_catalog."default",
    ret_batch_date character varying COLLATE pg_catalog."default",
    ret_expiry_date character varying COLLATE pg_catalog."default",
    ret_qty numeric,
    ret_price numeric,
    ret_mrp numeric,
    ret_base_price numeric,
    ret_disc_perc numeric,
    ret_disc_amt numeric,
    ret_amount numeric,
    ret_reamarks character varying COLLATE pg_catalog."default",
    ret_status character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_expret_id FOREIGN KEY (ret_id)
        REFERENCES public.expiry_return (expret_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_expret_item FOREIGN KEY (ret_item_id, ret_unit_id)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.expiry_return_detail
    OWNER to postgres;
CREATE INDEX IF NOT EXISTS idx_fkey_expret_id
    ON public.expiry_return_detail USING btree
    (ret_id ASC NULLS LAST)
    TABLESPACE pg_default;
CREATE INDEX IF NOT EXISTS idx_fkey_expret_item
    ON public.expiry_return_detail USING btree
    (ret_item_id ASC NULLS LAST, ret_unit_id ASC NULLS LAST)
    TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.units
    ADD COLUMN is_packunit boolean;

ALTER TABLE IF EXISTS public.units
    ADD COLUMN unit_attchrg numeric;
ALTER TABLE IF EXISTS public.price_levels
    ADD COLUMN level_status boolean;

ALTER TABLE IF EXISTS public.price_levels
    ADD COLUMN level_uname character varying COLLATE pg_catalog."default";
ALTER TABLE IF EXISTS public.sales_order_details
    ADD COLUMN supply_qty numeric DEFAULT 0;


ALTER TABLE IF EXISTS public.purchase_return
    ADD COLUMN return_type character varying COLLATE pg_catalog."default";

ALTER TABLE IF EXISTS public.purchases
    ADD COLUMN purchase_type character varying COLLATE pg_catalog."default";

ALTER TABLE IF EXISTS public.purchase_details
    ADD COLUMN inward_no bigint;

ALTER TABLE IF EXISTS public.purchase_details
    ADD COLUMN inward_qty numeric;

ALTER TABLE IF EXISTS public.vehicle_list
    ADD COLUMN driver_id integer;
ALTER TABLE IF EXISTS public.sales_return
    ADD COLUMN return_type character varying COLLATE pg_catalog."default";

ALTER TABLE IF EXISTS public.sales_dispatch
    ALTER COLUMN transporter_id SET NOT NULL;

ALTER TABLE IF EXISTS public.sales_dispatch
    ADD COLUMN acc_year character(9) COLLATE pg_catalog."default";

ALTER TABLE IF EXISTS public.sales_dispatch
    ADD COLUMN total_freight numeric;

ALTER TABLE IF EXISTS public.sales_dispatch
    ADD COLUMN total_cooly numeric;
ALTER TABLE IF EXISTS public.godowns
    ADD COLUMN godown_group integer;
CREATE INDEX IF NOT EXISTS idx_salcategory
    ON public.sales_categories USING btree
    (category_id ASC NULLS LAST)
    TABLESPACE pg_default;
ALTER TABLE IF EXISTS public.item_master
    ADD COLUMN stk_comp_id integer;
ALTER TABLE IF EXISTS public.sales_orders
    ADD COLUMN quick_del boolean DEFAULT false;

ALTER TABLE IF EXISTS public.purchase_return_details
    ADD COLUMN outward_no bigint;
ALTER TABLE IF EXISTS public.purchase_return_details
    ADD COLUMN outward_qty numeric;
ALTER TABLE IF EXISTS public.item_unit_rates
    ADD COLUMN sales_priced numeric;
ALTER TABLE IF EXISTS public.item_unit_rates
    ADD COLUMN sales_profitd numeric;
ALTER TABLE IF EXISTS public.item_unit_rates
    ADD COLUMN unit_rmks character varying COLLATE pg_catalog."default";
ALTER TABLE IF EXISTS public.style_sheets
    ADD COLUMN tratbl_select_bgcolor character varying COLLATE pg_catalog."default";
ALTER TABLE IF EXISTS public.remarks
    ALTER COLUMN remark_id SET NOT NULL;
ALTER TABLE IF EXISTS public.remarks
    ADD COLUMN remark_type character varying COLLATE pg_catalog."default";
ALTER TABLE IF EXISTS public.remarks
    ADD CONSTRAINT remarks_pkey PRIMARY KEY (remark_id);


   
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (40, $$Purchase$$, $$Purchase Inward$$, NULL, NULL, $$N$$, 0);
	
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (41, $$Sales Return$$, $$Sales Return Inward$$, NULL, NULL, $$N$$, 0);	
	
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (42, $$Sales$$, $$Sales Outward$$, NULL, NULL, $$N$$, 0);
	
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (43, $$Purchase Return$$, $$Purchase Return Outward$$, NULL, NULL, $$N$$, 0);
	
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2014, $$Inward Freight$$, $$Inward Freight Printing$$, NULL, NULL, $$N$$, 0);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (559, $$Master Qty-wise Selling (UOM)$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (560, $$Master Qty-wise Selling (Price)$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (561, $$Gate Inward$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (562, $$SO Management$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (563, $$Item Order Vs Customers$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (564, $$Trip Sheet - Bill Selection$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (565, $$Gate Pass - Godown Enry$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (566, $$Bulk Change - Multiple Price Level$$, true);	
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (567, $$Sale Order Modification$$, true);
		    
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1300,	559,	0,	$$SERIAL_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1301,	559,	1,	$$UNIT_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1302,	559,	2,	$$CONVERSION$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1303,	559,	3,	$$PACK$$,	9.02,	$$t$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1304,	559,	4,	$$PR.TYPE$$,	7.91,	$$t$$,	$$t$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1305,	559,	5,	$$R.TYPE$$,	7.79,	$$t$$,	$$t$$,	0,	$$f$$,	6,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1306,	559,	6,	$$COST$$,	7.05,	$$t$$,	$$t$$,	0,	$$f$$,	9,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1307,	559,	7,	$$LAND.COST$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	9,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1308,	559,	8,	$$PR$$,	5.56,	$$t$$,	$$f$$,	0,	$$f$$,	9,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1309,	559,	9,	$$PRICE$$,	9.77,	$$t$$,	$$t$$,	0,	$$f$$,	11,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1310,	559,	10,	$$PR$$,	7.66,	$$t$$,	$$f$$,	0,	$$f$$,	11,	9);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1311,	559,	11,	$$PRICE$$,	9.89,	$$t$$,	$$t$$,	0,	$$f$$,	13,	9);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1312,	559,	12,	$$PR$$,	6.80,	$$t$$,	$$f$$,	0,	$$f$$,	13,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1313,	559,	13,	$$PRICE$$,	9.89,	$$t$$,	$$t$$,	0,	$$f$$,	15,	11);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1314,	559,	14,	$$PR$$,	6.80,	$$t$$,	$$f$$,	0,	$$f$$,	15,	13);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1315,	559,	15,	$$PRICE$$,	9.39,	$$t$$,	$$t$$,	0,	$$f$$,	0,	13);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1316,	559,	16,	$$MRP$$,	21.41,	$$f$$,	$$f$$,	0,	$$f$$,	0,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1317,	560,	0,	$$SERIAL_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1318,	560,	1,	$$UNIT_ID$$,	9.87,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1319,	560,	2,	$$PACK$$,	14.80,	$$t$$,	$$t$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1320,	560,	3,	$$QTY$$,	23.77,	$$t$$,	$$t$$,	0,	$$f$$,	4,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1321,	560,	4,	$$PR$$,	20.63,	$$t$$,	$$t$$,	0,	$$f$$,	5,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1322,	560,	5,	$$PRICE$$,	27.58,	$$t$$,	$$t$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1323,	560,	6,	$$PR_TYPE$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1324,	560,	7,	$$OLD_PRICE$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1325,	561,	0,	$$ITEM_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1326,	561,	1,	$$UNIT_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1327,	561,	2,	$$Code$$,	5.64,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1328,	561,	3,	$$Barcode$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1329,	561,	4,	$$Description$$,	26.21,	$$t$$,	$$t$$,	0,	$$f$$,	7,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1330,	561,	5,	$$Pack$$,	8.57,	$$t$$,	$$f$$,	0,	$$f$$,	7,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1331,	561,	6,	$$Stock$$,	7.91,	$$t$$,	$$f$$,	0,	$$f$$,	7,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1332,	561,	7,	$$Qty$$,	9.59,	$$t$$,	$$t$$,	0,	$$t$$,	9,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1333,	506,	67,	$$Inward No$$,	9.59,	$$t$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1334,	506,	68,	$$Inward Qty$$,	9.59,	$$t$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1335,	562,	0,	$$DET_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1336,	562,	1,	$$#$$,	3.95,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1337,	562,	2,	$$Date$$,	12.22,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1338,	562,	3,	$$Customer$$,	16.64,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1339,	562,	4,	$$Place/ Item$$,	14.57,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1340,	562,	5,	$$Mobile/ Order$$,	8.93,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1341,	562,	6,	$$Items/ Supply$$,	5.64,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1342,	562,	7,	$$Weight/ Rate$$,	6.77,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1343,	562,	8,	$$Value$$,	8.65,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1344,	562,	9,	$$Quick$$,	5.83,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1345,	562,	10,	$$Salesman$$,	8.46,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1346,	562,	11,	$$User$$,	8.36,	$$t$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1347,	562,	12,	$$Status$$,	6.95,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1348,	562,	13,	$$Update$$,	7.58,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1349,	562,	14,	$$$$,	7.14,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1350,	562,	15,	$$$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1351,	562,	16,	$$$$,	9.63,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1352,	562,	17,	$$$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1353,	562,	18,	$$$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1395,	562,	19,	$$$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1354,	563,	0,	$$DET#$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1355,	563,	1,	$$Customer$$,	25.52,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1356,	563,	2,	$$Place$$,	28.78,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1357,	563,	3,	$$Mobile No$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1358,	563,	4,	$$Order$$,	12.02,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1359,	563,	5,	$$Supply$$,	12.02,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1360,	563,	6,	$$Rate$$,	15.13,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1361,	563,	7,	$$Update$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1362,	563,	8,	$$Quick$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1363,	564,	0,	$$voucher_no$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	1,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1364,	564,	1,	$$Bill No$$,	10.77,	$$t$$,	$$t$$,	0,	$$t$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1365,	564,	2,	$$Date$$,	9.90,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1366,	564,	3,	$$Customer$$,	22.63,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1367,	564,	4,	$$Place$$,	9.90,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1368,	564,	5,	$$Items$$,	5.66,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1369,	564,	6,	$$Weight$$,	8.16,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1370,	564,	7,	$$Bill Amount$$,	9.90,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1371,	564,	8,	$$Cooly$$,	6.53,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1372,	564,	9,	$$Freight$$,	10.01,	$$t$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1373,	561,	8,	$$Return$$,	8.35,	$$t$$,	$$f$$,	0,	$$f$$,	9,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1374,	561,	9,	$$Remarks$$,	29.36,	$$t$$,	$$t$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1375,	565,	0,	$$GDN#$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	1,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1376,	565,	1,	$$Godown$$,	33.47,	$$t$$,	$$t$$,	0,	$$t$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1377,	565,	2,	$$Stock Qty$$,	26.36,	$$t$$,	$$f$$,	0,	$$f$$,	3,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1378,	565,	3,	$$Dispatch Qty$$,	40.17,	$$t$$,	$$t$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1379,	514,	42,	$$Outward No$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1380,	514,	43,	$$Outward Qty$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1381,	566,	0,	$$ITEM_ID$$,	6.31,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1382,	566,	1,	$$UNIT_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1383,	566,	2,	$$DESCRIPTION$$,	28.05,	$$t$$,	$$t$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1384,	566,	3,	$$UOM$$,	5.73,	$$t$$,	$$f$$,	0,	$$f$$,	5,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1385,	566,	4,	$$MRP$$,	7.93,	$$t$$,	$$f$$,	0,	$$f$$,	5,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1386,	566,	5,	$$QTY$$,	7.71,	$$t$$,	$$t$$,	0,	$$f$$,	6,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1387,	566,	6,	$$AMOUNT$$,	9.99,	$$t$$,	$$t$$,	0,	$$f$$,	7,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1388,	566,	7,	$$NEW.COST$$,	8.52,	$$t$$,	$$t$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1389,	566,	8,	$$CURR.COST$$,	10.65,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1390,	566,	9,	$$PROFIT TYPE$$,	8.96,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1391,	566,	10,	$$STOCK$$,	8.08,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1392,	553,	17,	$$Freight$$,	7.39,	$$t$$,	$$f$$,	0,	$$f$$,	0,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1393,	553,	18,	$$Cooly$$,	8.86,	$$t$$,	$$f$$,	0,	$$f$$,	0,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1394,	502,	21,	$$Info$$,	8.86,	$$f$$,	$$f$$,	0,	$$f$$,	0,	2);

DELETE FROM public.table_columns WHERE table_id = 562;
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1335,	562,	0,	$$VOUCHER_NO$$,	9.96,	$$f$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1351,	562,	16,	$$BILL_VOUCHER$$,	9.63,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1336,	562,	1,	$$$$,	3.48,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1337,	562,	2,	$$#$$,	5.83,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1338,	562,	3,	$$Status$$,	5.83,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1343,	562,	8,	$$Items$$,	4.32,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1344,	562,	9,	$$Weight$$,	5.08,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1346,	562,	11,	$$Log$$,	17.11,	$$t$$,	$$f$$,	15,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1350,	562,	15,	$$Prints$$,	4.70,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1339,	562,	4,	$$Date$$,	11.94,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1340,	562,	5,	$$Customer$$,	21.90,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1341,	562,	6,	$$Place$$,	13.53,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1342,	562,	7,	$$Mobile$$,	6.77,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1345,	562,	10,	$$Value$$,	7.71,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1347,	562,	12,	$$Days$$,	4.42,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1348,	562,	13,	$$Packing$$,	7.52,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1349,	562,	14,	$$Detail$$,	9.40,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1352,	562,	17,	$$BILL_NO$$,	15.41,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1353,	562,	18,	$$ORDER_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1395,	562,	19,	$$CUST_ID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	5);

INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1396,	567,	0,	$$#$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1397,	567,	1,	$$Description$$,	40.32,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1398,	567,	2,	$$Pack$$,	9.90,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1399,	567,	3,	$$stock$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1400,	567,	4,	$$Order$$,	13.34,	$$t$$,	$$f$$,	0,	$$f$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1401,	567,	5,	$$Supply$$,	11.05,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1402,	567,	6,	$$Rate$$,	13.20,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1403,	567,	7,	$$M.R.P$$,	11.91,	$$t$$,	$$f$$,	0,	$$f$$,	0,	5);


INSERT INTO public.acc_ledgers(
	ledger_code, company_id, acc_group, ledger_short, ledger_ename, state_code, gst_type, ledger_tname, bill_balance, status, active_status, ledger_entry, state_name)
	VALUES (100163, 0, 45, 'Stock Inward', 'Stock Inward', '33', 'UnRegistered', 'Stock Inward', false, true, true, false, 'Tamil Nadu');
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (715, $$Gate Inward Entry - (Godown wise inwards)$$, null, $$SELECT '', GDN.godown_name, SUM(DTL.inwdtl_qty)
	FROM public.gate_inward_dtl DTL
		 INNER JOIN public.godowns GDN ON GDN.godown_id = DTL.inwdtl_godown_id
	WHERE DTL.inwdtl_acc_year = 'iacc_year' AND DTL.inwdtl_voucher_no = ivoucher_no AND DTL.inwdtl_item_id = iitem_id AND DTL.inwdtl_unit_id = iunit_id
	GROUP BY GDN.godown_id, GDN.godown_name
	ORDER BY GDN.godown_id;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (716, $$Gate Inward Pending List$$, null, $$SELECT DTL.inwdtl_item_id, DTL.inwdtl_unit_id, INV.gatinv_voucher_no, SUM(DTL.inwdtl_qty+DTL.inwdtl_adj_qty), INV.gatinv_date, INV.gatinv_refno, ITM.item_ename, SUM(DTL.inwdtl_qty+DTL.inwdtl_adj_qty), UNIT.unit_desc
	FROM public.gate_inward_dtl DTL
		 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no
		 INNER JOIN public.item_master ITM ON ITM.item_id = DTL.inwdtl_item_id
		 INNER JOIN public.units UNIT ON UNIT.unit_id = DTL.inwdtl_unit_id
	WHERE DTL.inwdtl_acc_year = 'iacc_year' AND INV.gatinv_acc_year = 'iacc_year' AND INV.gatinv_vchtype = ivoucher_type AND INV.gatinv_company_id = icompany_id AND DTL.inwdtl_completed = false AND DTL.inwdtl_status = true
	GROUP BY DTL.inwdtl_item_id, DTL.inwdtl_unit_id, INV.gatinv_voucher_no, INV.gatinv_date, INV.gatinv_refno, ITM.item_ename, UNIT.unit_desc
	ORDER BY INV.gatinv_refno, ITM.item_ename;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (717, $$Gate Inward (Pending List)$$, null, $$SELECT DTL.inwdtl_item_id, DTL.inwdtl_unit_id, INV.gatinv_voucher_no, SUM(DTL.inwdtl_qty+DTL.inwdtl_adj_qty), INV.gatinv_vchtype, 'Open' AS status, AVT.voucher_short, INV.gatinv_date, INV.gatinv_refno, ITM.item_ename, SUM(DTL.inwdtl_qty+DTL.inwdtl_adj_qty), UNIT.unit_desc, ''
	FROM public.gate_inward_dtl DTL
		 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no
		 INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = INV.gatinv_vchtype
		 INNER JOIN public.item_master ITM ON ITM.item_id = DTL.inwdtl_item_id
		 INNER JOIN public.units UNIT ON UNIT.unit_id = DTL.inwdtl_unit_id
	WHERE DTL.inwdtl_acc_year = 'iacc_year' AND INV.gatinv_acc_year = 'iacc_year' AND DTL.inwdtl_completed = false AND DTL.inwdtl_status = true AND
		  CASE WHEN ivoucher_type != 0 THEN INV.gatinv_vchtype = ivoucher_type ELSE DTL.inwdtl_status = true END AND
		  CASE WHEN 'ientry_type' != 'All' THEN INV.gatinv_type = 'ientry_type' ELSE DTL.inwdtl_status = true END AND
		  CASE WHEN iinward_voucher != 0 THEN DTL.inwdtl_voucher_no = iinward_voucher
		  	   ELSE INV.gatinv_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
			        CASE WHEN 'istatus' = 'Inv Pending' THEN DTL.inwdtl_adj_qty != 0 ELSE DTL.inwdtl_status = true END
			   END
	GROUP BY DTL.inwdtl_item_id, DTL.inwdtl_unit_id, INV.gatinv_type, INV.gatinv_voucher_no, INV.gatinv_date, INV.gatinv_refno, ITM.item_ename, UNIT.unit_desc, AVT.voucher_short, INV.gatinv_vchtype
	ORDER BY INV.gatinv_date, INV.gatinv_refno, ITM.item_ename;$$, $$QtRPT$$, null, 5, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (718, $$Gate Inward List (Mainview & Popup)$$, null, $$SELECT
	INW.gatinv_voucher_no, INW.gatinv_refno, INW.gatinv_date, VEH.vehicle_no, AREA.area_name, TRN.ledger_ename, COUNT(DTL.*)
	FROM
		public.gate_inward_dtl DTL
		INNER JOIN public.gate_inward INW ON INW.gatinv_voucher_no = DTL.inwdtl_voucher_no
		INNER JOIN public.area_master AREA ON AREA.area_id = INW.gatinv_area_id
		INNER JOIN public.vehicle_list VEH ON VEH.vehicle_id = INW.gatinv_vehicle
		LEFT JOIN public.acc_ledgers TRN ON TRN.ledger_code = INW.gatinv_transporter
	WHERE DTL.inwdtl_acc_year = 'iacc_year' AND INW.gatinv_acc_year = 'iacc_year' AND CASE WHEN igodown_id > 0 THEN DTL.inwdtl_godown_id = igodown_id ELSE DTL.inwdtl_godown_id > 0 END AND
		  INW.gatinv_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND INW.gatinv_status = true AND INW.gatinv_type = 'itype'
	GROUP BY INW.gatinv_voucher_no, INW.gatinv_refno, INW.gatinv_date, VEH.vehicle_no, AREA.area_name, TRN.ledger_ename
	ORDER BY INW.gatinv_date DESC$$, $$QtRPT$$, null, 2, $$Descending$$, true, null);		
	
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (719, $$Gate Inward Pendings (Left)$$, null, $$SELECT
	INW.gatinv_voucher_no, CONCAT('<html>
<p style=" margin-top:0px; margin-bottom:0px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;"><span style=" font-style:italic;">',INW.gatinv_type, 'No#: </span><span style=" font-weight:600; font-style:italic;">',INW.gatinv_refno,'</span></p>
<p style=" margin-top:0px; margin-bottom:0px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;"><span style=" font-style:italic;">Date: </span><span style=" font-weight:600; font-style:italic;">',to_char(INW.gatinv_date,'dd/MM/yy hh:mi AM'),'</span></p>
<p style=" margin-top:0px; margin-bottom:0px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;"><span style=" font-style:italic;">Transporter:  </span><span style=" font-weight:600; font-style:italic;">',VEH.vehicle_no,'</span></p>
<p style=" margin-top:0px; margin-bottom:0px; margin-left:0px; margin-right:0px; -qt-block-indent:0; text-indent:0px;"><span style=" font-style:italic;">Location:  </span><span style=" font-weight:600; font-style:italic;">',AREA.area_name,'</span></p></body></html>')
	FROM
		public.gate_inward INW
		INNER JOIN public.area_master AREA ON AREA.area_id = INW.gatinv_area_id
		INNER JOIN public.vehicle_list VEH ON VEH.vehicle_id = INW.gatinv_vehicle
		LEFT JOIN public.acc_ledgers TRN ON TRN.ledger_code = INW.gatinv_transporter
	WHERE INW.gatinv_acc_year = 'iacc_year' AND INW.gatinv_status = true AND INW.gatinv_completed = false AND
	            CASE WHEN ivoucher_type != 0 THEN INW.gatinv_vchtype = ivoucher_type ELSE INW.gatinv_status = true END AND
				CASE WHEN 'ientry_type' != 'All' THEN INW.gatinv_type = 'ientry_type' ELSE INW.gatinv_status = true END
	ORDER BY INW.gatinv_date, INW.gatinv_refno;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (720, $$ItemOrders Vs Customers$$, null, $$SELECT SOD.item_id, SOD.unit_id, ITM.item_ename, UNIT.unit_desc, SUM(SOD.item_qty-SOD.item_del_qty) AS order_qty, STK.stock, (STK.stock - SUM(SOD.item_qty-SOD.item_del_qty)) AS balance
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
	GROUP BY SOD.item_id, SOD.unit_id, ITM.item_ename, UNIT.unit_desc, STK.stock
	HAVING CASE WHEN 'istock' = 'Short' THEN SUM(SOD.item_qty-SOD.item_del_qty) > STK.stock ELSE SOD.item_id > 0 END$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
	
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (721, $$ItemOrder Vs Customer (Godown Stock)$$, null, $$SELECT '', GDN.godown_name, SUM(STK.stock)
	FROM public.stocks STK
		 INNER JOIN public.godowns GDN ON GDN.godown_id = STK.godown_id
	WHERE STK.acc_year = '2023-2024' AND STK.item_id = iitem_id AND STK.unit_id = iunit_id
	GROUP BY GDN.godown_id, GDN.godown_name
	ORDER BY GDN.godown_id;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (722, $$Remark List$$, null, $$SELECT remark_id, remark_english, remark_regional
FROM public.remarks
WHERE remark_type = 'iremark_type'
ORDER BY remark_id;
$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (723, $$Item Purchase History (Quick)$$, null, $$SELECT
	PUR.voucher_no, PUR.invoice_date, SUP.sup_name, SUP.sup_phone, SUM(PD.recd_qty), PD.item_rate, PD.disc_perc, PD.cost_price 
FROM
	public.purchase_details PD
	INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
	INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
WHERE
	PUR.status = true AND PD.item_id = iitem_id
GROUP BY
	PUR.voucher_no, PUR.invoice_date, SUP.sup_name, SUP.sup_phone, PD.item_rate, PD.disc_perc, PD.cost_price 
ORDER BY 
	PUR.invoice_date DESC
LIMIT 10;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (724, $$Unit List$$, null, $$SELECT unit_id, concat(unit_desc, case when unit_weight > 0 then concat('-',unit_weight) end) FROM units WHERE status = true ORDER BY unit_desc;$$, $$QtRPT$$, null, 1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (725, $$Inward Cancelled List$$, null, $$SELECT DTL.inwdtl_item_id, DTL.inwdtl_unit_id, DTL.inwdtl_voucher_no, ITM.item_ename, SUM(DTL.inwdtl_qty), UNIT.unit_desc
FROM public.gate_inward_dtl DTL
	 INNER JOIN public.item_master ITM ON ITM.item_id = DTL.inwdtl_item_id
	 INNER JOIN public.units UNIT ON UNIT.unit_id = DTL.inwdtl_unit_id
WHERE DTL.inwdtl_acc_year = 'iacc_year' AND DTL.inwdtl_canceled = true
GROUP BY DTL.inwdtl_item_id, DTL.inwdtl_unit_id, DTL.inwdtl_voucher_no, ITM.item_ename, UNIT.unit_desc
ORDER BY DTL.inwdtl_voucher_no;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (726, $$Cost Price - Bulk Change$$, null, $$SELECT 
	RATE.item_id, RATE.unit_id, ITEM.item_code, ITEM.item_ename, UNIT.unit_desc, RATE.max_price
FROM 
	public.item_master ITEM
	INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
	INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
WHERE
	ITEM.status = true AND ITEM.item_status = true AND RATE.unit_slno = 0
ORDER BY
	ITEM.item_code;$$, $$QtRPT$$, null, 2, $$Ascending$$, true, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (727, $$unordered customer list$$, null, $$SELECT cust_id, cust_ename, cust_eadd1, cust_eadd2, cust_phone1, cust_phone2
	FROM public.customers
	WHERE active_status = true AND status = true AND cust_id NOT IN (SELECT so_cust_id FROM public.sales_orders WHERE acc_year = 'iacc_year' AND so_completed = false AND status = true) AND
	CASE WHEN 'iarea_list' != '' THEN area_id = ANY(string_to_array('iarea_list',',')::integer[]) ELSE status = true END AND
	CASE WHEN icust_type != 0 THEN cust_type = icust_type ELSE status = true END
	ORDER BY cust_id;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
			

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	715,	0,	$$Text$$,	$$$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	715,	1,	$$Text$$,	$$Godown$$,	54.61,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	715,	2,	$$Number$$,	$$Stock$$,	44.92,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	0,	$$Text$$,	$$Item#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	1,	$$Text$$,	$$Unit#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	2,	$$Text$$,	$$Voucher#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	3,	$$Text$$,	$$Qty#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	4,	$$Date$$,	$$Date$$,	14.76,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	5,	$$Text$$,	$$Inward#$$,	11.15,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	6,	$$Text$$,	$$Item Name$$,	46.63,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	7,	$$Number$$,	$$Qty$$,	14.44,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	716,	8,	$$Text$$,	$$Pack$$,	13.34,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	0,	$$Text$$,	$$Item#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	1,	$$Text$$,	$$Unit#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	2,	$$Text$$,	$$Voucher#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	3,	$$Text$$,	$$Qty#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	4,	$$Text$$,	$$Code#$$,	4.03,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	5,	$$Text$$,	$$Status$$,	6.93,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	6,	$$Text$$,	$$Type$$,	9.85,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	7,	$$DateTime$$,	$$Date$$,	13.51,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	8,	$$Text$$,	$$Inward#$$,	6.29,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	9,	$$Text$$,	$$Particulars$$,	30.58,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	10,	$$Number$$,	$$Qty$$,	9.66,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	11,	$$Text$$,	$$Pack$$,	10.41,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	717,	12,	$$Text$$,	$$Remarks$$,	15.48,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	0,	$$Text$$,	$$Voucher#$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	1,	$$Text$$,	$$Inward#$$,	8.35,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	2,	$$DateTime$$,	$$Date$$,	19.04,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	3,	$$Text$$,	$$Vehicle No$$,	15.58,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	4,	$$Text$$,	$$Location$$,	19.35,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	5,	$$Text$$,	$$Transporter$$,	26.48,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	718,	6,	$$Text$$,	$$Items$$,	11.40,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	719,	0,	$$Text$$,	$$Voucher#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	719,	1,	$$Text$$,	$$List$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	0,	$$Text$$,	$$Item#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	1,	$$Text$$,	$$Unit#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	2,	$$Text$$,	$$Item Name$$,	45.22,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	3,	$$Text$$,	$$Packing$$,	15.87,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	4,	$$Number$$,	$$Order$$,	14.56,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	5,	$$Number$$,	$$Stock$$,	12.17,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	720,	6,	$$Number$$,	$$Balance$$,	11.30,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	721,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	721,	1,	$$Text$$,	$$Godown$$,	49.904,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	721,	2,	$$NumericTS$$,	$$Stock$$,	49.331,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	722,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	722,	1,	$$Text$$,	$$Remarks$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	722,	2,	$$Text$$,	$$Regional$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	1,	$$Text$$,	$$Date$$,	8.405,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	2,	$$Text$$,	$$Supplier$$,	25.216,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	3,	$$Text$$,	$$Phone$$,	20.643,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	4,	$$Number$$,	$$Qty$$,	9.889,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	5,	$$NumericTS$$,	$$Rate$$,	9.889,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	6,	$$Number$$,	$$Disc %$$,	9.889,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	723,	7,	$$NumericTS$$,	$$Cost$$,	15.575,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	724,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	724,	1,	$$Text$$,	$$Unit of Measure$$,	10.00,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	2,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	3,	$$Text$$,	$$Item Name$$,	38.750,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	4,	$$Text$$,	$$Cancelled Qty$$,	28.906,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	725,	5,	$$Text$$,	$$Unit of Measure$$,	32.031,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	2,	$$Text$$,	$$Code$$,	9.890,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	3,	$$Text$$,	$$Item Name$$,	48.823,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	4,	$$Text$$,	$$Pack$$,	18.210,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	726,	5,	$$Text$$,	$$M.R.P$$,	22.763,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	1,	$$Text$$,	$$Customer$$,	25.76,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	2,	$$Text$$,	$$Address$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	3,	$$Text$$,	$$Place$$,	27.86,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	4,	$$Text$$,	$$Mobile No1$$,	27.99,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	727,	5,	$$Text$$,	$$Mobile No2$$,	18.40,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (170, 4, $$Gate Inward Entry$$, null, true, 10, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (171, 4, $$Gate Inward Pending$$, null, true, 11, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (172, 1, $$Sales Order Management$$, null, true, 7, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (173, 4, $$Gate Outward Entry$$, null, true, 10, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (174, 60, $$Price Level Configuration$$, null, true, 4, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (175, 7, $$Export to Tally$$, null, true, 11, null, null, false, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (176, 3, $$Cost Price - Bulk Change$$, null, true, 7, null, null, false, null);	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (177, 17, $$Loading Charges$$, null, true, 8, null, null, false, null);

	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (282, 538, $$chkQuick$$, null, false, $$Quick Delivery$$, null);	
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (78, 539, $$lblRC$$, null, false, $$RC#$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (320, 540, $$chkQuick$$, null, false, $$Quick Delivery$$, null);	
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (349, 541, $$tableSlab$$, null, false, $$table Slab Rates$$, null);
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (349, 542, $$lblRateDiff$$, null, false, $$Total Rate Diff$$, null);	
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (82, $$Allow to generate SO from Sales Bill$$, $$No$$);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (83, $$Allow to take stock from all godowns$$, $$No$$);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (84, $$Change Sale Qty based on available Stock for Order -> Sales Conversion$$, $$No$$);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (85, $$Bill Adjustments Mode$$, $$Auto$$);	
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (86, $$Default Transaction Entry By$$, $$Direct Entry$$);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (87, $$ITEM SEARCH CODE IS MANDATORY$$, $$No$$);
	
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (88, $$ROUND OFF CALCULATION METHOD$$, $$ROUND OFF$$);
	
UPDATE price_levels SET level_status = true;
		
DELETE FROM public.style_sheets;
INSERT INTO public.style_sheets(
	style_id, style_name, style_css, style_color, menu_color, title_bgcolor, title_fgcolor, table_header_bgcolor, table_bgcolor, table_alt_rowcolor, table_select_rowcolor, report_bgcolor, table_rowcolor, focus_bgcolor, tratbl_select_bgcolor)
	VALUES (1, $$Default$$, $$/*WIDGET CSS*/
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
	font: 50pt;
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
	padding:8px;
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
}$$, $$#2E647A$$, $$#2E647A$$, $$#EAF4F6$$, $$#2E647A$$, $$#9AC9D2$$, $$#C0C0C0$$, $$#EAF4F6$$, $$#2E647A$$, $$#F6FAFA$$, $$#f6fafa$$, $$#F75D59$$, $$#b9d8df$$);
	
INSERT INTO public.style_sheets(
	style_id, style_name, style_css, style_color, menu_color, title_bgcolor, title_fgcolor, table_header_bgcolor, table_bgcolor, table_alt_rowcolor, table_select_rowcolor, report_bgcolor, table_rowcolor, focus_bgcolor, tratbl_select_bgcolor)
	VALUES (2, $$Maroon$$, $$/*WIDGET CSS*/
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
	font: 50pt;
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
	padding:8px;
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
}$$, $$#701c1c$$, $$#701c1c$$, $$#C0C0C0$$, $$#800000$$, $$#F0E68C$$, $$#C0C0C0$$, $$#fff8f7$$, $$#701c1c$$, $$#ffefee$$, $$White$$, $$#2980b9$$, $$#f5d6d6$$);	


--after 01.08.2023
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1404,	567,	8,	$$itemId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	0);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1405,	567,	9,	$$unitId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	0);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1406,	567,	10,	$$weight$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	0);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1407,	567,	11,	$$diff$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	0);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1408,	563,	8,	$$custId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	0);

UPDATE public.sales_categories SET invoice_print_style = 0, print_style = ARRAY_APPEND(print_style, print_style[3]);
UPDATE public.sales_return SET return_type = $$Return$$;

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (178, 3, $$Allow to Change Master Price$$, null, true, 8, null, null, false, null);

INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (378, 543, $$lblAgentName$$, null, false, $$Agent Name$$, null);	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (378, 544, $$lblReturnType$$, null, false, $$Label Return Type$$, null);
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (378, 545, $$FReturnType$$, null, false, $$Frame Return Type$$, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (728, $$return claim pendings$$, null, $$SELECT RET.expret_id, RET.expret_date, CUST.cust_ename, CUST.cust_eadd2, RET.expret_amount, RET.remarks
	FROM public.expiry_return RET
		 INNER JOIN public.customers CUST ON CUST.cust_id = RET.customer_id
	WHERE RET.status = true
	ORDER BY RET.expret_date DESC;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
			
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (729, $$return claim item dtl$$, null, $$SELECT '', ITM.item_ename, UNIT.unit_desc, RET.ret_mrp, RET.ret_qty, RET.ret_type
	FROM public.expiry_return_detail RET
		 INNER JOIN public.item_master ITM ON ITM.item_id = RET.ret_item_id
		 INNER JOIN public.units UNIT ON UNIT.unit_id = RET.ret_unit_id
	WHERE RET.ret_id = ivoucher_no
	ORDER BY RET.ret_detid;$$, $$QtRPT$$, null, -1, $$Don't Sort$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	1,	$$Date$$,	$$Date$$,	15.044,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	2,	$$Text$$,	$$Customer$$,	28.850,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	3,	$$Text$$,	$$Place$$,	23.186,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	4,	$$NumericTS$$,	$$Total$$,	19.823,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	728,	5,	$$Text$$,	$$Remarks$$,	13.097,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	1,	$$Text$$,	$$Item$$,	33.16,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	2,	$$Text$$,	$$Pack$$,	13.30,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	3,	$$NumericDecimal$$,	$$M.R.P$$,	14.01,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	4,	$$Text$$,	$$Qty$$,	15.78,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	729,	5,	$$Text$$,	$$Type$$,	23.76,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
	
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5060, $$SO MGMNT - ITEMS$$, $$SELECT ITM.item_id, ITM.item_ename, ITM.item_code
	FROM public.sales_order_details SD
		 inner join public.item_master ITM ON ITM.item_id = SD.item_id
	WHERE SD.acc_year = 'iacc_year' AND SD.status = true AND SD.so_completed = false AND
		  CASE WHEN ivoucher_no = 0 THEN SD.status = true ELSE SD.voucher_no = ivoucher_no END
	ORDER BY ITM.item_ename;$$, $$1$$, $$A$$, $$1$$, $$1,2$$, 10, false, 1);
		
		
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5061, $$SO MGMNT - CUSTOMERS$$, $$SELECT CUST.cust_id, CUST.cust_ename, CUST.cust_short, CUST.cust_eadd1, CUST.cust_eadd2
	FROM public.sales_orders SO
		 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
	WHERE SO.acc_year = 'iacc_year' AND SO.status = true AND SO.so_completed = false
	ORDER BY CUST.cust_ename;$$, $$1$$, $$A$$, $$1$$, $$1,2$$, 10, false, 30);
	
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5060,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5060,	1,	$$Text$$,	$$Name$$,	0,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5060,	2,	$$Text$$,	$$Code$$,	0,	false,	$$Left$$,	true);

INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (5061,  0, $$Text$$, $$#$$, 0, false, $$Left$$, false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (5061, 1, $$Text$$, $$Customer$$, 60, true, $$Left$$, true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (5061, 2, $$Text$$, $$Code$$, 0, false, $$Left$$, true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (5061, 3, $$Text$$, $$Address$$, 0, false, $$Left$$, false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (5061, 4, $$Text$$, $$Place$$, 40, true, $$Left$$, false);



CREATE OR REPLACE FUNCTION public.fgodown_master(
	iflag integer,
	igodown_id integer DEFAULT NULL::integer,
	igodown_name character varying DEFAULT NULL::character varying,
	igodown_short character varying DEFAULT NULL::character varying,
	igodown_sort integer DEFAULT NULL::integer,
	igodown_volume integer DEFAULT NULL::integer,
	idel_sheet boolean DEFAULT NULL::boolean,
	isplit_stock boolean DEFAULT NULL::boolean,
	igodown_active character varying DEFAULT NULL::character varying,
	inegative_stock boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	igodown_group integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM godowns WHERE godown_id = igodown_id) 
		THEN	
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_tname, active_status,
				status, ledger_entry, is_godown, state_code, gst_type, state_name)
				VALUES (0, 4, concat(igodown_name, '(Godown)'), igodown_short, igodown_name, true, true, false, true, '33', 'UnRegistered', 'Tamil Nadu')
						RETURNING ledger_code INTO igodown_id;

			INSERT INTO public.godowns
				(godown_id, godown_name, godown_short, del_sheet, split_stock, godown_volume, godown_sort,
				 godown_active, status, negative_stock, godown_group)
				VALUES (igodown_id, igodown_name, igodown_short, idel_sheet, isplit_stock, igodown_volume,
						igodown_sort, igodown_active, true, inegative_stock, CASE WHEN igodown_group > 0 THEN igodown_group ELSE null END);
						
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>8, ilog_keyno=>igodown_id) INTO source_json;
			
			UPDATE public.acc_ledgers
				SET ledger_ename = igodown_name, ledger_short = igodown_short, ledger_tname = igodown_name,
					active_status = (CASE WHEN igodown_active = 'Y' THEN true ELSE false END)
				WHERE ledger_code = igodown_id;
					
			UPDATE public.godowns
				SET godown_name = igodown_name, godown_short = igodown_short, del_sheet = idel_sheet,
					split_stock = isplit_stock, godown_volume = igodown_volume, godown_sort = igodown_sort,
					godown_active = igodown_active, negative_stock = inegative_stock, godown_group = CASE WHEN igodown_group > 0 THEN igodown_group ELSE null END
				WHERE godown_id = igodown_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;

		OPEN icursor FOR 
		SELECT igodown_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT GDN.*, UDR.godown_name AS group_name
			FROM public.godowns GDN
				 LEFT JOIN public.godowns UDR ON UDR.godown_id = GDN.godown_group
				 WHERE GDN.godown_id = igodown_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers SET status = false WHERE ledger_code = igodown_id;
		UPDATE public.godowns SET status = false WHERE godown_id = igodown_id RETURNING godown_name INTO igodown_name;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, iuser_id=>iuser_id);
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM public.godowns WHERE lower(godown_name) = lower(igodown_name) AND godown_id != igodown_id AND status = true;
		RETURN icursor;		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fgodown_master(integer, integer, character varying, character varying, integer, integer, boolean, boolean, character varying, boolean, integer, integer)
    OWNER TO postgres;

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
    VOLATILE PARALLEL UNSAFE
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
		SELECT unit_id, unit_desc, unit_remarks, unit_weight, (unit_loading*2) AS loading_charge FROM public.units WHERE is_packunit = true ORDER BY unit_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--update sales
	THEN
		UPDATE public.sales
			SET bill_del = ibill_del, del_taken = ibill_del, del_date = NOW(),
				packed_by = string_to_array(ipacked_by,',')::int[], supervisor_id = string_to_array(isupervisor_id,',')::int[]
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		DELETE FROM public.sale_dtl_pack WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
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

ALTER FUNCTION public.fsales_packdtl(integer, character varying, bigint, character varying, boolean, character varying, character varying, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.floading_charges(
	iflag integer,
	iload_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;
DECLARE iload_id integer;

BEGIN
	IF (iflag = 1) --select weight
	THEN
		OPEN icursor FOR
		SELECT * FROM public.loading_charges ORDER BY from_weight;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--save
	THEN
		DELETE FROM public.loading_charges;
		FOREACH ixml in array xpath('//LoadList', XMLPARSE(CONTENT iload_xml))
		LOOP
			INSERT INTO public.loading_charges
				(load_id, from_weight, to_weight, load_chrg, unload_chrg, status)
				VALUES (((xpath('//load_id/text()', ixml))[1]::text)::integer,
						((xpath('//from_weight/text()', ixml))[1]::text)::numeric,
						((xpath('//to_weight/text()', ixml))[1]::text)::numeric,
			 			((xpath('//load_chrg/text()', ixml))[1]::text)::numeric,
						((xpath('//load_chrg/text()', ixml))[1]::text)::numeric, true);
			END LOOP;		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	

	END IF;
END;
$BODY$;

ALTER FUNCTION public.floading_charges(integer, character varying, integer)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.funit_master(
	iflag integer,
	iunit_id integer DEFAULT NULL::integer,
	iunit_desc character varying DEFAULT NULL::character varying,
	iunit_weight numeric DEFAULT NULL::numeric,
	iunit_loading numeric DEFAULT NULL::numeric,
	iunit_unloading numeric DEFAULT NULL::numeric,
	iunit_remarks character varying DEFAULT NULL::character varying,
	idecimal_count integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	iunit_code character varying DEFAULT NULL::character varying,
	iunit_attchrg numeric DEFAULT NULL::numeric,
	iis_packunit boolean DEFAULT NULL::boolean)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert (OR) update
	THEN
		IF NOT EXISTS (SELECT 1 FROM units WHERE unit_id = iunit_id)
		THEN		
			INSERT INTO public.units
				(unit_desc, unit_weight, unit_loading, unit_unloading, unit_remarks, decimal_count, status,
				 unit_code, unit_attchrg, is_packunit)
				VALUES (iunit_desc, iunit_weight, iunit_loading, iunit_unloading, iunit_remarks,
						idecimal_count, true, iunit_code, iunit_attchrg, iis_packunit) RETURNING unit_id INTO iunit_id;
						
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>7, ilog_keyno=>iunit_id, ilog_keyname=>iunit_desc, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>7, ilog_keyno=>iunit_id) INTO source_json;
			
			UPDATE public.units
				SET unit_desc = iunit_desc, unit_weight = iunit_weight, unit_loading = iunit_loading,
					unit_unloading = iunit_unloading, unit_remarks = iunit_remarks,
					decimal_count = idecimal_count, modified_on = NOW(), unit_code = iunit_code,
					unit_attchrg = iunit_attchrg, is_packunit = iis_packunit
				WHERE unit_id = iunit_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>7, ilog_keyno=>iunit_id, ilog_keyname=>iunit_desc, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;
		
		OPEN icursor FOR 
		SELECT iunit_id AS unit_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.units	WHERE unit_id = iunit_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN		
		UPDATE public.units SET status = false WHERE unit_id = iunit_id RETURNING unit_desc INTO iunit_desc;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>7, ilog_keyno=>iunit_id, ilog_keyname=>iunit_desc, iuser_id=>iuser_id);
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM public.units WHERE lower(unit_desc) = lower(iunit_desc) AND unit_weight = iunit_weight AND unit_id != iunit_id AND status = true;
		RETURN icursor;
	END IF;
END;
$BODY$;

ALTER FUNCTION public.funit_master(integer, integer, character varying, numeric, numeric, numeric, character varying, integer, integer, character varying, numeric, boolean)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fmaster_qtywise_rates(
	iflag integer,
	iitem_id integer DEFAULT NULL::integer,
	iuom_xml character varying DEFAULT NULL::character varying,
	iprice_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iitem_ename character varying DEFAULT NULL::character varying,
	iitem_tname character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE tempxml	XML;

BEGIN
	IF (iflag = 1) --select item detail
	THEN
		OPEN icursor FOR
		SELECT ITM.item_ename, ITM.item_tname, IGM.item_group_name, ICM.category_name
			FROM public.item_master ITM
				 INNER JOIN public.item_group_master IGM ON IGM.item_group_id = ITM.item_group_id
				 INNER JOIN public.item_categories ICM ON ICM.category_id = ITM.item_category
			WHERE ITM.item_id = iitem_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select uoms
	THEN 
		OPEN icursor FOR
		SELECT IUR.*, concat(UNIT.unit_desc, case when UNIT.unit_weight > 0 then concat('-',UNIT.unit_weight) end) AS unit_desc
			FROM public.item_unit_rates IUR
				 INNER JOIN public.units UNIT ON UNIT.unit_id  = IUR.unit_id
			WHERE IUR.item_id = iitem_id
			ORDER BY IUR.unit_slno;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--save
	THEN
		UPDATE public.item_master SET item_ename = iitem_ename, item_tname = iitem_tname WHERE item_id = iitem_id;
		
		FOREACH tempXML in array xpath('//UnitList', XMLPARSE(CONTENT iuom_xml))
		LOOP
			UPDATE public.item_unit_rates
				SET cost_price = ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
					sales_profita = ((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric,
					sales_pricea = ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
					sales_profitb = ((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric,
					sales_priceb = ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
					sales_profitc = ((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric,
					sales_pricec = ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
					sales_profitd = ((xpath('//sales_profitd/text()', tempxml))[1]::text)::numeric,
					sales_priced = ((xpath('//sales_priced/text()', tempxml))[1]::text)::numeric,					
					max_price = ((xpath('//max_price/text()', tempxml))[1]::text)::numeric,
					profit_type = (xpath('//profit_type/text()', tempxml))[1]::text,
					roundoff = ((xpath('//roundoff/text()', tempxml))[1]::text)::numeric
					WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
						
			--PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);			
		END LOOP;
		
		DELETE FROM public.master_qtywise_rates WHERE item_id = iitem_id;
		
		FOREACH tempXML in array xpath('//levelList', XMLPARSE(CONTENT iprice_xml))
		LOOP
			INSERT INTO public.master_qtywise_rates(
				item_id, unit_id, price_level, start_qty, end_qty, profit_rate, sales_price, status)
				VALUES (iitem_id, ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
						((xpath('//price_level/text()', tempxml))[1]::text)::integer,
					   	((xpath('//start_qty/text()', tempxml))[1]::text)::numeric,
					    ((xpath('//end_qty/text()', tempxml))[1]::text)::numeric,
					    ((xpath('//profit_rate/text()', tempxml))[1]::text)::numeric,
					   	((xpath('//sales_price/text()', tempxml))[1]::text)::numeric, true);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--select qty list level
	THEN
		OPEN icursor FOR
		SELECT QRT.unit_id, QRT.price_level, QRT.start_qty, QRT.profit_rate, QRT.sales_price, UNIT.unit_desc, IUR.profit_type
			FROM public.master_qtywise_rates QRT
				 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = QRT.item_id AND IUR.unit_id = QRT.unit_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = QRT.unit_id
			WHERE QRT.item_id = iitem_id
			ORDER BY QRT.price_level, IUR.unit_slno, QRT.start_qty; 
		RETURN icursor;
		
	ELSIF (iflag = 5)	--select price levels
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name, level_uname, level_status FROM public.price_levels ORDER BY level_id;
		RETURN icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fmaster_qtywise_rates(integer, integer, character varying, character varying, integer, character varying, character varying, character varying)
    OWNER TO postgres;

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
	istk_comp_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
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
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make,
				 auto_break, stk_comp_id)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[], iauto_make, iauto_break, istk_comp_id) RETURNING item_id INTO iitem_id;
						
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
					auto_make = iauto_make, auto_break = iauto_break, stk_comp_id = istk_comp_id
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
					min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit, unit_rmks)					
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
						    ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean, (xpath('//unit_rmks/text()', tempxml))[1]::text) RETURNING serial_id INTO iitem_group_id;
							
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
						big_unit        = ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean,
						unit_rmks       = (xpath('//unit_rmks/text()', tempxml))[1]::text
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
			FROM public.item_unit_rates IUR
				 INNER JOIN public.units UNIT ON UNIT.unit_id  = IUR.unit_id			
				 INNER JOIN public.godowns GDN ON GDN.godown_id = IUR.godown_id
			WHERE IUR.item_id = iitem_id
			ORDER BY IUR.unit_slno;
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
		iitem_status := (SELECT CASE WHEN item_status = false THEN true ELSE false END FROM public.item_master WHERE item_id = iitem_id);
	
		UPDATE item_master SET item_status = iitem_status WHERE item_id = iitem_id RETURNING item_ename INTO iitem_ename;
		UPDATE item_reorders SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE ean_codes SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE item_qty_rates SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE item_unit_rates SET status = iitem_status WHERE item_id = iitem_id;
		PERFORM faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
		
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
		SELECT 1 FROM item_master WHERE lower(item_ename) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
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
		SELECT 1 FROM public.item_master WHERE lower(item_code) = lower(iitem_code) AND item_id != iitem_id AND status = true;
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
		
	ELSIF (iflag = 24)	--select unit detail
	THEN
		OPEN icursor FOR
		SELECT unit_id, concat(unit_desc, case when unit_weight > 0 then concat('-',unit_weight) end) AS unit_desc FROM public.units WHERE unit_id = iitem_id;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;

ALTER FUNCTION public.fitem(integer, integer, integer, character varying, character varying, character varying, integer, integer, integer, integer, boolean, integer, boolean, boolean, boolean, character varying, character varying, boolean, boolean, boolean, boolean, boolean, boolean, boolean, boolean, integer, boolean, character varying, character varying, character varying, character varying, boolean, boolean, boolean, numeric, numeric, boolean, boolean, integer, numeric, character varying, boolean, integer, boolean, character varying, character varying, integer, boolean, boolean, integer)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fpurchase_return(
	iflag integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ipr_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipr_refno character varying DEFAULT NULL::character varying,
	ipr_supplier integer DEFAULT NULL::integer,
	icash_type character varying DEFAULT NULL::character varying,
	ipur_voucherno bigint DEFAULT NULL::bigint,
	iinvoice_no character varying DEFAULT NULL::character varying,
	iinvoice_date date DEFAULT NULL::date,
	ishipped_by character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	isupervisor_id integer DEFAULT NULL::integer,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	itax_amount numeric DEFAULT NULL::numeric,
	icess_amount numeric DEFAULT NULL::numeric,
	iless_perc numeric DEFAULT NULL::numeric,
	iless_amount numeric DEFAULT NULL::numeric,
	icdaffect_tax boolean DEFAULT NULL::boolean,
	ifreight_amount numeric DEFAULT NULL::numeric,
	iloading_amount numeric DEFAULT NULL::numeric,
	ipr_others numeric DEFAULT NULL::numeric,
	ipr_roundoff numeric DEFAULT NULL::numeric,
	ipr_payable numeric DEFAULT NULL::numeric,
	iremarks text DEFAULT NULL::text,
	icounter character varying DEFAULT NULL::character varying,
	idetailxml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ireturn_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE source_json   JSON;
DECLARE otherstate    BOOLEAN;
DECLARE icursor       refcursor DEFAULT 'cursor';
DECLARE returnid      INTEGER;
DECLARE voucherslno   INTEGER DEFAULT 0;
DECLARE ixml          XML;
DECLARE batchxml      XML;

DECLARE temprow       RECORD;
DECLARE tempstkrec    RECORD;
DECLARE adjamount     NUMERIC DEFAULT 0;
DECLARE amount        NUMERIC;

DECLARE stkarray       BIGINT[];
DECLARE returnqty      NUMERIC DEFAULT 0;
DECLARE balanceqty     NUMERIC DEFAULT 0;
DECLARE godownid       INTEGER;
DECLARE var_purarray   BIGINT[];

BEGIN
	IF (iflag = 1) --select Supplier Details
	THEN
		OPEN icursor FOR
		SELECT SUP.sup_id,
			   CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS sup_name,
			   CASE WHEN iregional = true THEN SUP.regional_address1 ELSE SUP.sup_address1 END AS sup_address,
			   CASE WHEN iregional = true THEN SUP.regional_address2 ELSE SUP.sup_address2 END AS sup_place,
			   CASE WHEN iregional = true THEN SUP.regional_address3 ELSE SUP.sup_address3 END AS sup_city,
			   PB.balance AS current_balance, SUP.gst_type, SUP.state_code
			FROM public.suppliers SUP
				 LEFT JOIN LATERAL (
					SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND company_id = icompany_id AND ledger_code = ipr_supplier
				) PB ON true
		WHERE SUP.sup_id = ipr_supplier;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item detail
	THEN		
		IF EXISTS (SELECT 1 FROM public.purchase_details WHERE voucher_no = ipur_voucherno AND item_slno = iitems_count)
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				   PD.item_id, PD.unit_id, ITEM.batch_config, PD.item_eancode, ITEM.allow_negative_stock,
				   UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit,
				   SUM(PD.recd_qty)-SUM(PD.return_qty) AS recd_qty, STOCK.stock,
				   PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
				   array_to_string(ARRAY_AGG(PD.pur_det_id ORDER BY PD.pur_det_id), '#') AS purchase_data,
				   CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					 public.purchase_details PD
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
					 INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
					 LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = PD.item_id AND unit_id = PD.unit_id AND godown_id = RATE.godown_id
					 ) STOCK ON true
				WHERE PD.voucher_no = ipur_voucherno AND PD.item_slno = iitems_count
				GROUP BY PD.item_id, PD.unit_id, ITEM.batch_config, ITEM.item_ename, ITEM.item_tname, ITEM.allow_negative_stock,
						 UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit, STOCK.stock,
						 PD.item_eancode, PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
						 ITEM.service_item, ITEM.item_com_code;
		ELSE
			OPEN icursor FOR
			SELECT ITEM.item_id, ITEM.batch_config, CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				   UNIT.unit_desc, UNIT.unit_weight, RATE.unit_id, TAX.gst_rate AS tax_perc, TAX.cess_perc, TAX.cess_unit,
				   '' AS recd_qty, EAN.ean_code AS item_eancode, RATE.max_price, ITEM.allow_negative_stock,
				   CAST((RATE.cost_price - TAX.cess_unit) / (1+((TAX.gst_rate+TAX.cess_perc)/100)) AS DECIMAL(15, 2)) AS item_rate,
				   STOCK.stock, '' AS disc_perc, '' AS sch_disc_perc, '' AS cost_price, '' AS purchase_data,
				   CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					public.item_master ITEM
					INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN ibags_count != 0 THEN RATE.unit_id = ibags_count ELSE RATE.unit_slno = 0 END)
					INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
					INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = RATE.item_id AND unit_id = RATE.unit_id --AND godown_id = RATE.godown_id
					) STOCK ON true
					LEFT JOIN LATERAL (
						SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
					) EAN ON true
				WHERE ITEM.item_id = iitems_count;
		END IF;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--select barcode
	THEN
		IF (ipur_voucherno = 0)
		THEN
			OPEN icursor FOR
			SELECT EAN.item_id, EAN.item_unit, ITEM.status, ITEM.item_status
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
				WHERE EAN.status = true AND lower(EAN.ean_code) = lower(icash_type) AND ITEM.item_comp_id IN (0, icompany_id);
		ELSE
			OPEN icursor FOR
			SELECT PD.item_slno AS item_id, '' AS item_unit
				FROM sale_details PD
					 INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE PD.voucher_no = ipur_voucherno AND PD.status = true AND lower(PD.item_eancode) = lower(icash_type);
		END IF;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --insert
	THEN
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipr_supplier);		
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ireturn_type = 'Outward') THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 4);
			ipr_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 4), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 4, ivoucher_no, voucherslno, ipr_date::date,						
						ipr_refno, iinvoice_date, iinvoice_no, ipr_payable, ipr_supplier, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.purchase_details
				SET return_qty = (purchase_details.return_qty - PRD.return_qty)
				FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
				WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
			UPDATE public.stocks
				SET stock = (stock - DLVRY.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;
				
			UPDATE public.gate_inward_dtl
				SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
				FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
				WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
			UPDATE public.gate_inward
				SET gatinv_completed = false
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT outward_no FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);
					
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ipr_date, bill_date = iinvoice_date, bill_refno = ipr_refno,
					bill_amount = ipr_payable, ledger_code = ipr_supplier, user_id = iuser_id,
					counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 4, ipr_date, ipr_refno, ipr_date,
					   ipr_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, null);
		END LOOP;
		
		IF (icash_type != 'Return Cash')
		THEN
			amount = ipr_payable;
		END IF;

		IF (icash_type = 'Adjust Balance' AND amount > 0)
		THEN
			FOR temprow IN
				SELECT
					origin_voucher, sum(case when trans_type = 'R' then -payable else (payable + volume_disc) end) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = ipr_supplier AND company_id = icompany_id
					GROUP BY origin_voucher
					HAVING sum(case when trans_type = 'R' then -payable else (payable + volume_disc) end) > 0
					ORDER BY (origin_voucher = ipur_voucherno) DESC
			LOOP
				IF (amount <= temprow.balance)
				THEN
					adjamount = amount;
					amount = 0;
				ELSE
					adjamount = temprow.balance;
					amount = (amount - temprow.balance);
				END IF;
				
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 4, ipr_date, voucher_refno, user_refno, 'P', 0, 'P', 'Dr',
					 	'Purchase Return', origin_voucher, ledger_code, 100055, bill_date, bill_refno, due_date,
					 	bill_amount, -adjamount, 0, true, iremarks, true, iuser_id, ipr_refno
					 	FROM public.acc_pendings
					 	WHERE acc_year = iacc_year AND origin_voucher = temprow.origin_voucher AND cr_dr = 'Cr');
				EXIT WHEN amount = 0;
			END LOOP;
		END IF;
		
		IF (amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 4, ipr_date, ipr_refno, '',
						'R', 1, 'P', 'Cr', 'Purchase Return', ivoucher_no, ipr_supplier, 100055,
						ipr_date, ipr_refno, ipr_date, amount, amount, 0, true,
						iremarks, true, iuser_id, ipr_refno);
		END IF;
		
		INSERT INTO public.purchase_return(
			voucher_no, acc_year, company_id, pr_date, pr_refno, pr_supplier, cash_type, pur_voucherno,
			invoice_no, invoice_date, shipped_by, vehicle_no, employee_id, supervisor_id, items_count,
			bags_count, item_disc_amt, gross_amt, tax_amount, cess_amount, freight_amount, loading_amount,
			less_perc, less_amount, cdaffect_tax, pr_others, pr_roundoff, pr_payable, remarks, status, user_id,
			counter, session_id, return_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipr_date, ipr_refno, ipr_supplier, icash_type,
					ipur_voucherno, iinvoice_no, iinvoice_date, ishipped_by, ivehicle_no, string_to_array(iemployee_id, ',')::int[],
					isupervisor_id, iitems_count, ibags_count, iitem_disc_amt, igross_amt, itax_amount,
					icess_amount, ifreight_amount, iloading_amount, iless_perc, iless_amount, icdaffect_tax,
					ipr_others, ipr_roundoff, ipr_payable, iremarks, true, iuser_id, icounter, null, ireturn_type)
					RETURNING pr_id INTO returnid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ipr_refno, ioriginal_record=>source_json, iuser_id=>iuser_id);					
		END IF;
					
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				returnqty = ((xpath('//item_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				SELECT case when STOCK.stock_id = '' then array[max_stockid] else string_to_array(STOCK.stock_id, ',')::int[] END
					INTO stkarray
					FROM (
						SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id, max(stock_id order by stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  godown_id = (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END) AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END) STOCK;
				
				IF (ireturn_type = 'Outward') THEN
					SELECT array[max(stock_id)] INTO stkarray FROM public.stocks WHERE acc_year = iacc_year;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot)
						VALUES (ivoucher_no, iacc_year, ipr_date, icompany_id, 'Purchase return',
								(xpath('//item_eancode/text()', ixml))[1],
								(CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END),
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//return_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//return_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric, 0)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT CASE WHEN ireturn_type = 'Outward' THEN 999999.99 ELSE stock END AS stock,
						   CASE WHEN ireturn_type = 'Outward' THEN 0 ELSE stock_id END AS stock_id,
						   CASE WHEN ireturn_type = 'Outward' THEN '' ELSE batch_no END AS batch_no,
						   CASE WHEN ireturn_type = 'Outward' THEN '' ELSE serial_no END AS serial_no,
						   CASE WHEN ireturn_type = 'Outward' THEN '2000/01/01' ELSE batch_date END AS batch_date,
						   CASE WHEN ireturn_type = 'Outward' THEN '2000/01/01' ELSE expiry_date END AS expiry_date
						FROM public.stocks
						WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (returnqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = returnqty;
						returnqty = 0;
					ELSE
						balanceqty = temprow.stock;
						returnqty = returnqty - temprow.stock;
					END IF;
							
					INSERT INTO public.purchase_return_details(
						voucher_no, acc_year, pr_id, pur_det_id, item_slno, item_eancode, item_id, unit_id,
						item_weight, godown_id, stock_id, stock_qty, batch_no, serial_no, batch_date, expiry_date,
						pur_qty, pr_qty, pr_rate, disc_perc, disc_amt, gross_amt, tax_perc, tax_amt, cgst_perc,
						cgst_amount, sgst_perc, sgst_amount, igst_perc, igst_amount, cess_perc, cess_unit,
						cess_amount, net_amount, less_perc, less_amount, return_price, pur_price, max_price,
						remarks, status, sch_perc, sch_amt, free_qty, outward_no, outward_qty)
						VALUES (ivoucher_no, iacc_year, returnid, ((xpath('//pur_det_id/text()', ixml))[1]::text)::integer,
							   ((xpath('//item_slno/text()', ixml))[1]::text)::integer, (xpath('//item_eancode/text()', ixml))[1],
							   ((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							   ((xpath('//item_weight/text()', ixml))[1]::text)::numeric, (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END),
							   temprow.stock_id, ((xpath('//stock_qty/text()', ixml))[1]::text)::numeric,
							   temprow.batch_no, temprow.serial_no, temprow.batch_date, temprow.expiry_date,
							   ((xpath('//pur_qty/text()', ixml))[1]::text)::numeric,
							   balanceqty, ((xpath('//pr_rate/text()', ixml))[1]::text)::numeric,
							   ((xpath('//disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//disc_amt/text()', ixml))[1]::text)::numeric,
						       ((xpath('//gross_amt/text()', ixml))[1]::text)::numeric,
							   ((xpath('//tax_perc/text()', ixml))[1]::text)::numeric, ((xpath('//tax_amt/text()', ixml))[1]::text)::numeric,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//tax_perc/text()', ixml))[1]::text)::numeric END,
							   CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//tax_amt/text()', ixml))[1]::text)::numeric END,
							   ((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
							   ((xpath('//cess_amount/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
							   ((xpath('//less_perc/text()', ixml))[1]::text)::numeric,((xpath('//less_amount/text()', ixml))[1]::text)::numeric,
							   ((xpath('//return_price/text()', ixml))[1]::text)::numeric, ((xpath('//pur_price/text()', ixml))[1]::text)::numeric,
							   ((xpath('//max_price/text()', ixml))[1]::text)::numeric, (xpath('//remarks/text()', ixml))[1], true,
							   ((xpath('//sch_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_amt/text()', ixml))[1]::text)::numeric,
							   ((xpath('//free_qty/text()', ixml))[1]::text)::numeric, ((xpath('//outward_no/text()', ixml))[1]::text)::bigint,
							   ((xpath('//outward_qty/text()', ixml))[1]::text)::numeric);
					EXIT WHEN returnqty = 0;
				END LOOP;
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, tax_note_date, tax_note_reason, tax_rev_chrg,
				tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val,
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 4, ivoucher_no, icompany_id, ipr_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipr_date, ipr_refno, ipr_refno, ipr_date, null, 'N',
						((xpath('//gross_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//tax_perc/text()', ixml))[1]::text)::numeric,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cess_amount/text()', ixml))[1]::text)::numeric, ipr_payable,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true);
		END LOOP;				
			
		UPDATE public.purchase_details
			SET return_qty = (purchase_details.return_qty + PRD.return_qty)
			FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
			WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
		UPDATE public.stocks
			SET stock = (stock - PRD.return_qty)
			FROM (SELECT PR.stock_id, SUM(PR.pr_qty) AS return_qty
				  	FROM public.purchase_return_details PR
				  		 INNER JOIN public.item_master ITM ON ITM.item_id = PR.item_id
				  	WHERE PR.acc_year = iacc_year AND PR.voucher_no = ivoucher_no AND ITM.service_item = false
				  	GROUP BY PR.stock_id) PRD
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = PRD.stock_id;
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, ipr_date, ipr_date, icompany_id, 4, ipr_refno, iinvoice_no,
			 	PRD.stock_id, PRD.godown_id, PRD.item_id, PRD.unit_id, -PRD.pr_qty, STK.cost_price,
			 	STK.cost_price, STK.pur_price_wot, PRD.batch_no
				FROM
			 		public.purchase_return_details PRD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PRD.item_id
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PRD.stock_id
				WHERE
					PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no AND ITEM.service_item = false);
					
		FOR temprow IN
			SELECT PD.pr_det_id, PD.outward_no, PD.item_id, PD.unit_id, PD.pr_qty, ITEM.item_ename
				FROM public.purchase_return_details PD
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND PD.outward_no > 0
		LOOP
			returnqty = temprow.pr_qty;
			balanceqty = 0;
			
			FOR tempstkrec IN
        		SELECT inwdtl_det_id, inwdtl_godown_id, SUM(inwdtl_qty+inwdtl_adj_qty) AS stock FROM public.gate_inward_dtl WHERE inwdtl_acc_year = iacc_year AND inwdtl_voucher_no = temprow.outward_no AND inwdtl_item_id = temprow.item_id AND inwdtl_unit_id = temprow.unit_id GROUP BY inwdtl_det_id, inwdtl_godown_id HAVING SUM(inwdtl_qty+inwdtl_adj_qty) > 0
			LOOP
				IF (returnqty <= tempstkrec.stock)
				THEN
					balanceqty = returnqty;
					returnqty = 0;
				ELSE
					balanceqty = tempstkrec.stock;
					returnqty = returnqty - tempstkrec.stock;
				END IF;
					
				UPDATE public.gate_inward_dtl
					SET inwdtl_adj_qty = (inwdtl_adj_qty - balanceqty),
						inwdtl_completed = CASE WHEN (inwdtl_qty + inwdtl_adj_qty - balanceqty) = 0 THEN true ELSE false END
					WHERE inwdtl_acc_year = iacc_year AND inwdtl_det_id = tempstkrec.inwdtl_det_id;
						
				INSERT INTO public.gate_inward_postings(
					post_date, post_acc_year, post_company_id, post_pur_voucher_no, post_pur_det_id, post_pur_godown_id, post_inw_voucher_no, post_inw_det_id, post_inw_qty)
					VALUES (NOW(), iacc_year, icompany_id, ivoucher_no, temprow.pr_det_id, tempstkrec.inwdtl_godown_id,
							temprow.outward_no, tempstkrec.inwdtl_det_id, -balanceqty);
				EXIT WHEN returnqty = 0;
			END LOOP;
				
			IF (returnqty > 0)
			THEN
				RAISE EXCEPTION  '% ==> outward qty is not sufficient to make purchase return', returnqty;
				RETURN;
			END IF;		
		END LOOP;
		
		UPDATE public.gate_inward
			SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
			FROM (SELECT INW.inwdtl_voucher_no, count(*) filter (where INW.inwdtl_completed = false) AS status
				  	FROM public.purchase_return_details PD
				  		 INNER JOIN public.gate_inward_dtl INW ON INW.inwdtl_voucher_no = PD.outward_no
				  	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND INW.inwdtl_acc_year = iacc_year
				 	GROUP BY INW.inwdtl_voucher_no) AA
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no = AA.inwdtl_voucher_no;					
					
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, ipr_refno AS pr_refno;
	RETURN NEXT icursor;

	ELSIF (iflag = 5)	--select purchase return
	THEN
		OPEN icursor FOR
		SELECT
			PR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS sup_name,
			(SELECT ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') FROM employee_master WHERE emp_id = ANY(PR.employee_id)) AS employee_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = PR.supervisor_id) AS supervisor_name
			FROM public.purchase_return PR
				 INNER JOIN public.suppliers SUP ON SUP.sup_id = PR.pr_supplier
			WHERE PR.acc_year = iacc_year AND PR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 6)	--Select Return Details
	THEN
		OPEN icursor FOR
		SELECT
			PRD.item_eancode, PRD.item_id, PRD.unit_id, PRD.item_weight,
			PRD.stock_qty, PRD.pur_qty, SUM(PRD.pr_qty) AS pr_qty, SUM(PRD.free_qty) AS free_qty,
			PRD.pr_rate, PRD.disc_perc, PRD.disc_amt, PRD.sch_perc, PRD.sch_amt,
			PRD.gross_amt, PRD.tax_perc, PRD.tax_amt, PRD.cess_perc, PRD.cess_unit, PRD.cess_amount,
			PRD.net_amount, PRD.return_price, PRD.pur_det_id, PRD.pur_price, PRD.remarks, PRD.max_price,
			PRD.less_perc, PRD.less_amount, UNIT.unit_desc, ITEM.batch_config, ITEM.allow_negative_stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			PRD.outward_no, PRD.outward_qty
			FROM
				purchase_return_details PRD
				INNER JOIN item_master ITEM ON ITEM.item_id = PRD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRD.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id = PRD.godown_id
			WHERE
				PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no
			GROUP BY
				PRD.item_eancode, PRD.item_id, PRD.unit_id, PRD.item_weight, PRD.sch_perc, PRD.sch_amt,
				PRD.stock_qty, PRD.pur_qty, PRD.pr_rate, PRD.disc_perc, PRD.disc_amt, PRD.item_slno,
				PRD.gross_amt, PRD.tax_perc, PRD.tax_amt, PRD.cess_perc, PRD.cess_unit, PRD.cess_amount,
				PRD.net_amount, PRD.return_price, PRD.pur_det_id, PRD.pur_price, PRD.remarks, PRD.max_price,
				ITEM.batch_config, ITEM.item_tname,ITEM.item_ename, UNIT.unit_desc, ITEM.allow_negative_stock,
				PRD.less_perc, PRD.less_amount, ITEM.service_item, ITEM.item_com_code, PRD.outward_no, PRD.outward_qty
			ORDER BY
				PRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, PRD.batch_no, PRD.serial_no, PRD.batch_date, PRD.expiry_date,
			PRD.godown_id, PRD.unit_id, UNIT.unit_desc, SUM(PRD.pr_qty) AS pr_qty, SUM(PRD.free_qty) AS free_qty,
			PRD.item_slno, SUM(STK.stock+PRD.pr_qty) AS stock
			FROM
				purchase_return_details PRD
				INNER JOIN godowns GDN ON GDN.godown_id = PRD.godown_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRD.unit_id
				INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PRD.stock_id
			WHERE
				PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no
			GROUP BY
				GDN.godown_name, PRD.batch_no, PRD.serial_no, PRD.batch_date, PRD.expiry_date,
				PRD.godown_id, PRD.unit_id, UNIT.unit_desc, PRD.item_slno
			ORDER BY
				PRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--delete return
	THEN
		UPDATE public.stocks
			SET stock = (stock - DLVRY.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;
			
		UPDATE public.purchase_details
			SET return_qty = (purchase_details.return_qty - PRD.return_qty)
			FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
			WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
		UPDATE public.gate_inward_dtl
			SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
			FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
			WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
		UPDATE public.gate_inward
			SET gatinv_completed = false
			WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT outward_no FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);			
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 4, pr_date, pr_refno, pr_payable, pr_supplier, current_date, iremarks, user_id, iuser_id
				FROM purchase_return
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE purchase_return_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE purchase_return SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING pr_refno INTO ipr_refno;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ipr_refno, iuser_id=>iuser_id);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)	--select invoice detail
	THEN
		OPEN icursor FOR
		SELECT
			PUR.pur_supplier, PUR.company_id, PUR.invoice_no, PUR.invoice_date, PUR.payable_amt, PUR.cash_disc_perc
			FROM purchases PUR
			WHERE PUR.voucher_no = ipur_voucherno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--select purchased items
	THEN
		OPEN icursor FOR		
		SELECT
			ITEM.item_id, ITEM.batch_config, CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UOM.unit_desc, UOM.unit_weight, PD.unit_id, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PD.pur_price_wot, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty,
			PD.item_rate, PD.disc_perc, PD.sch_disc_perc, ITEM.allow_negative_stock,
			PD.item_eancode, PD.max_price, PD.cost_price, PD.item_slno, SUM(STK.stock) AS stock,
			array_to_string(ARRAY_AGG(PD.pur_det_id ORDER BY PD.pur_det_id), '#') AS purchase_data
			FROM
				purchase_details PD
				INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN units UOM ON UOM.unit_id = PD.unit_id
				INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN stocks STK ON STK.pur_data = PD.pur_det_id
			WHERE
				PD.voucher_no = ipur_voucherno AND PD.status = true AND
				CASE WHEN ipr_refno != '' THEN PD.item_id = ANY(string_to_array(ipr_refno, ',')::int[]) ELSE PD.status = true END
			GROUP BY
				ITEM.item_id, ITEM.batch_config, ITEM.item_ename, ITEM.item_tname, UOM.unit_desc,
				UOM.unit_weight, PD.unit_id, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, PD.pur_price_wot, PD.cost_price,
				PD.item_eancode, PD.max_price, PD.item_slno, PD.item_rate, PD.disc_perc, PD.sch_disc_perc,
				PD.freight_chrg, PD.loading_chrg, ITEM.allow_negative_stock
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;
				
	ELSIF (iflag = 11)	--select purchased batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date, PD.expiry_date,
			PD.godown_id, PD.unit_id, UNIT.unit_desc, PD.recd_qty, PD.free_qty, PD.item_slno,
			STK.stock_id, STK.stock
			FROM
				purchase_details PD
				INNER JOIN godowns GDN ON GDN.godown_id = PD.godown_id
				INNER JOIN units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN stocks STK ON STK.pur_data = PD.pur_det_id
			WHERE
				PD.voucher_no = ipur_voucherno AND PD.status = true AND CASE WHEN ipr_refno != '' THEN PD.item_id = ANY(string_to_array(ipr_refno, ',')::int[])  ELSE PD.status = true END
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fpurchase_return(integer, bigint, character varying, integer, timestamp without time zone, character varying, integer, character varying, bigint, character varying, date, character varying, character varying, character varying, integer, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, boolean, numeric, numeric, numeric, numeric, numeric, text, character varying, character varying, character varying, integer, boolean, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fsales_return(
	iflag integer DEFAULT NULL::integer,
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
    VOLATILE PARALLEL UNSAFE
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
							var_stockid, var_temprow.batch_date, var_temprow.batch_no, var_temprow.serial_no,
							var_temprow.expiry_date, ((xpath('//curr_stock/text()', var_xml))[1]::text)::numeric,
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
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight,  TAX.cess_perc, TAX.cess_unit,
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
		UPDATE public.expiry_return_detail SET ret_status = 'Cancelled' WHERE ret_id = ivoucher_no;
		UPDATE public.expiry_return SET status = false WHERE expret_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fsales_return(integer, bigint, character varying, integer, timestamp without time zone, integer, character varying, integer, character varying, character varying, character varying, integer, integer, integer, boolean, boolean, boolean, bigint, date, character varying, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, integer, character varying, character varying, integer, boolean, character varying, character varying, bigint, character varying, character varying, character varying, bigint, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fvehicle_list(
	iflag integer,
	ivehicle_id integer DEFAULT NULL::integer,
	ivehicle_no character varying DEFAULT NULL::character varying,
	ivehicle_make character varying DEFAULT NULL::character varying,
	ivehicle_year character varying DEFAULT NULL::character varying,
	iodometer integer DEFAULT NULL::integer,
	ikmpl numeric DEFAULT NULL::numeric,
	idriver_bata numeric DEFAULT NULL::numeric,
	idriver_kmbata numeric DEFAULT NULL::numeric,
	itech_bata numeric DEFAULT NULL::numeric,
	itech_kmbata numeric DEFAULT NULL::numeric,
	iloadman_bata numeric DEFAULT NULL::numeric,
	ifood_bata numeric DEFAULT NULL::numeric,
	ifuel_types character varying DEFAULT NULL::character varying,
	ityres_count integer DEFAULT NULL::integer,
	ityre_size character varying DEFAULT NULL::character varying,
	ipurchase_date date DEFAULT NULL::date,
	ipurchase_value numeric DEFAULT NULL::numeric,
	ivendor_name character varying DEFAULT NULL::character varying,
	ivendor_address character varying DEFAULT NULL::character varying,
	ivendor_contact character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iloading_weight numeric DEFAULT NULL::numeric,
	idriver_id integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
BEGIN
	IF (iflag = 1) --insert (OR) Update
	THEN
		IF NOT EXISTS (SELECT 1 FROM vehicle_list WHERE vehicle_id = ivehicle_id)
		THEN
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_tname, bill_balance, status, active_status, ledger_entry, state_code, gst_type, state_name)
				VALUES (0, 54, ivehicle_no, ivehicle_no, ivehicle_no, false, true, true, false, '33', 'UnRegistered', 'Tamil Nadu')
				RETURNING ledger_code INTO ivehicle_id;
			
			INSERT INTO public.vehicle_list(
				vehicle_id, company_id, vehicle_no, vehicle_make, vehicle_year, fuel_types, kmpl, tyre_size,
				tyres_count, driver_bata, driver_kmbata, tech_bata, tech_kmbata, loadman_bata, food_bata,
				purchase_date, purchase_value, odometer, remarks, active_status, status,
				vendor_name, vendor_address, vendor_contact, loading_weight, driver_id)
				VALUES (ivehicle_id, 0, ivehicle_no, ivehicle_make, ivehicle_year, string_to_array(ifuel_types, ',')::int[],
						ikmpl, ityre_size, ityres_count, idriver_bata, idriver_kmbata, itech_bata,
						itech_kmbata, iloadman_bata, ifood_bata, ipurchase_date, ipurchase_value, iodometer,
						iremarks, true, true, ivendor_name, ivendor_address, ivendor_contact, iloading_weight, idriver_id);
		ELSE
			UPDATE public.acc_ledgers
				SET ledger_ename = ivehicle_no, ledger_short = ivehicle_no, ledger_tname = ivehicle_no
				WHERE ledger_code = ivehicle_id;
				
			UPDATE public.vehicle_list
				SET vehicle_no = ivehicle_no, vehicle_make = ivehicle_make, vehicle_year = ivehicle_year,
					fuel_types = string_to_array(ifuel_types, ',')::int[], kmpl = ikmpl, tyre_size = ityre_size,
					tyres_count = ityres_count, driver_bata = idriver_bata, driver_kmbata = idriver_kmbata,
					tech_bata = itech_bata, tech_kmbata = itech_kmbata, loadman_bata = iloadman_bata,
					food_bata = ifood_bata, purchase_date = ipurchase_date, purchase_value = ipurchase_value,
					odometer = iodometer, remarks = iremarks, vendor_name = ivendor_name,
					vendor_address = ivendor_address, vendor_contact = ivendor_contact,
					loading_weight = iloading_weight, driver_id = idriver_id
				WHERE vehicle_id = ivehicle_id;
		END IF;
		
		OPEN icursor FOR
		SELECT ivehicle_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT 
			VEH.*, EMP.emp_name,
			(SELECT ARRAY_TO_STRING(ARRAY_AGG(type_name), ',') FROM transport.vehicle_header_types WHERE type_id = ANY(VEH.fuel_types)) AS fuel_type_desc
			FROM public.vehicle_list VEH
				 LEFT JOIN public.employee_master EMP ON EMP.emp_id = VEH.driver_id
		 	WHERE VEH.vehicle_id = ivehicle_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers
			SET active_status = false, status = false
			WHERE ledger_code = ivehicle_id;
			
		UPDATE public.vehicle_list
			SET active_status = false, status = false
			WHERE vehicle_id = ivehicle_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.vehicle_list WHERE lower(vehicle_no) = lower(ivehicle_no) AND status = true AND vehicle_id != ivehicle_id;
		RETURN icursor;		

	END IF;
END;
$BODY$;

ALTER FUNCTION public.fvehicle_list(integer, integer, character varying, character varying, character varying, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, character varying, integer, character varying, date, numeric, character varying, character varying, character varying, character varying, integer, numeric, integer)
    OWNER TO postgres;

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
    VOLATILE PARALLEL UNSAFE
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
				SELECT SO.voucher_no, SO.so_id, SO.so_date, SO.so_no, SO.so_cust_id, SO.remarks, SO.print_count, SO.quick_del,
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
				  		  CASE WHEN iso_refno = 'BP' THEN SO.billed_date IS NOT NULL WHEN iso_refno = 'TBP' THEN SO.billed_date = current_date ELSE SO.status = true END AND
				  		  CASE WHEN icust_name != '' THEN CUST.area_id = ANY(string_to_array(icust_name,',')::integer[]) ELSE SO.status = true END
					ORDER BY SO.so_date DESC) SAL
			LEFT JOIN LATERAL (
				SELECT origin_voucher, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = SAL.so_cust_id
					GROUP BY origin_voucher, bill_date
			) RB ON true
			GROUP BY SAL.voucher_no, SAL.so_id, SAL.so_date, SAL.so_no, SAL.so_cust_id, SAL.quick_del,
					 SAL.cust_ename, SAL.cust_eadd2, SAL.cust_tname, SAL.cust_tadd2, SAL.cust_phone1, SAL.debit_limit, SAL.bills_limit,
			   		 SAL.order_status, SAL.items_count, SAL.item_weight, SAL.item_value, SAL.packing, SAL.remarks, SAL.print_count, SAL.rate_count
			ORDER BY SAL.so_no DESC;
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
		SELECT SOD.so_det_id, CUST.cust_tname, CUST.cust_ename, CUST.cust_tadd2, CUST.cust_eadd2, CUST.cust_phone1,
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
		WHERE SO.acc_year = iacc_year AND SO.status = true AND SO.so_completed = false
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
		UPDATE public.sales_orders SET delivery_status = (CASE WHEN delivery_status = true THEN false ELSE true END)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
	
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fsalesorder(integer, bigint, character, integer, timestamp without time zone, timestamp without time zone, bigint, character varying, integer, text, text, character varying, bigint, date, integer, character varying, character varying, boolean, boolean, boolean, boolean, boolean, boolean, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, integer, character varying, boolean, character varying, boolean, integer, character varying, numeric, character varying, boolean, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fsales_categories(
	iflag integer DEFAULT NULL::integer,
	icategory_id integer DEFAULT NULL::integer,
	icategory_short character varying DEFAULT NULL::character varying,
	icategory_name character varying DEFAULT NULL::character varying,
	icategory_status character varying DEFAULT NULL::character varying,
	icategory_group integer DEFAULT NULL::integer,
	icategory_config character varying DEFAULT NULL::character varying,
	iinvoice_print_style integer DEFAULT NULL::integer,
	iinvoice_print_copies integer DEFAULT NULL::integer,
	iinvoice_crprint_copies integer DEFAULT NULL::integer,
	iinvoice_no_type character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	istarting_billno integer DEFAULT NULL::integer,
	iprint_style character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --insert OR update
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sales_categories WHERE category_id = icategory_id)
		THEN	
			INSERT INTO public.sales_categories(
				category_short, category_name, category_status, category_group, category_config, invoice_print_style,
				invoice_print_copies, invoice_crprint_copies, invoice_no_type, print_style)
				VALUES(icategory_short, icategory_name, icategory_status, icategory_group, icategory_config, iinvoice_print_style,
					   iinvoice_print_copies, iinvoice_crprint_copies, iinvoice_no_type,
					   string_to_array(iprint_style,',')::int[]) RETURNING category_id INTO icategory_id;
		ELSE
			UPDATE public.sales_categories
				SET category_short = icategory_short, category_name = icategory_name, category_group = icategory_group,
					category_status = icategory_status, category_config = icategory_config, invoice_print_style = iinvoice_print_style,
					invoice_print_copies = iinvoice_print_copies, 
					invoice_crprint_copies = iinvoice_crprint_copies, invoice_no_type = iinvoice_no_type,
					print_style = string_to_array(iprint_style,',')::int[]
				WHERE category_id = icategory_id;
		END IF;
		
		IF (istarting_billno > 0)
		THEN
			INSERT INTO public.sales(
				acc_year, voucher_no, company_id, sale_category, sale_no, sale_cust_id, price_level,
				user_id, bill_refno, status)
				VALUES (iacc_year, 0, icategory_group, icategory_id, istarting_billno-1,
						(SELECT max(cust_id) FROM public.customers), 1, iuser_id, 'Opn', false);
		END IF;		
		
		IF (istarting_billno != -1)
		THEN
			OPEN icursor FOR 
			SELECT 1;
			RETURN icursor;
		ELSE
			RETURN icursor;
		END IF;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.sales_categories WHERE category_id = icategory_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN		
		UPDATE public.sales_categories SET category_status = 'N' WHERE category_id = icategory_id;
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fsales_categories(integer, integer, character varying, character varying, character varying, integer, character varying, integer, integer, integer, character varying, character varying, integer, integer, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.ftally_export(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ifiscal_year character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --fiscal year
	THEN
		OPEN icursor FOR 
		SELECT * FROM public.units WHERE unit_id < 7 ORDER BY unit_id;
		RETURN icursor;			
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.ftally_export(integer, integer, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fsales_dispatch(
	iflag integer,
	idispatch_id bigint DEFAULT NULL::bigint,
	idispatch_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idispatch_bills character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	itransporter_id integer DEFAULT NULL::integer,
	itrans_doc_no character varying DEFAULT NULL::character varying,
	itrans_doc_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	itrans_vehicle_no character varying DEFAULT NULL::character varying,
	itrans_mode character varying DEFAULT NULL::character varying,
	idriver_name character varying DEFAULT NULL::character varying,
	iloadman_name character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	itotal_weight numeric DEFAULT NULL::numeric,
	itotal_bags integer DEFAULT NULL::integer,
	itotal_freight numeric DEFAULT NULL::numeric,
	itotal_cooly numeric DEFAULT NULL::numeric,
	ieway_applicable boolean DEFAULT NULL::boolean,
	ibill_xml text DEFAULT NULL::text,
	iuser_id integer DEFAULT NULL::integer,
	isupervisor_id character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;
DECLARE temprow RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sales_dispatch WHERE dispatch_id = idispatch_id)
		THEN
			INSERT INTO public.sales_dispatch(
				dispatch_date, acc_year, company_id, transporter_id, trans_doc_no, trans_doc_date, trans_vehicle_no,
				trans_mode, driver_name, loadman_name, remarks, eway_applicable, total_weight, total_bags,
				user_id, status, supervisor_id, total_freight, total_cooly)
				VALUES (idispatch_date, iacc_year, icompany_id, itransporter_id, itrans_doc_no, itrans_doc_date,
						itrans_vehicle_no, itrans_mode, idriver_name, iloadman_name, iremarks,
						ieway_applicable, itotal_weight, itotal_bags, iuser_id, true, string_to_array(isupervisor_id,',')::int[],
					    itotal_freight, itotal_cooly) RETURNING dispatch_id INTO idispatch_id;
		ELSE
			UPDATE public.sales_dispatch
				SET transporter_id = itransporter_id, trans_doc_no = itrans_doc_no,
					trans_doc_date = itrans_doc_date, trans_vehicle_no = itrans_vehicle_no,
					trans_mode = itrans_mode, driver_name = idriver_name, loadman_name = iloadman_name,
					remarks = iremarks, total_weight = itotal_weight, total_bags = itotal_bags, user_id = iuser_id,
					supervisor_id = string_to_array(isupervisor_id,',')::int[], total_freight = itotal_freight,
					total_cooly = itotal_cooly
				WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
				
			UPDATE public.sales
				SET dispatch_id = null, del_taken = false, bill_del = false, del_chit_no = null, supervisor_id = null, vehicle_no = null
				WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
				
			DELETE FROM public.sales_dispatch WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		END IF;
		
		FOREACH ixml in array xpath('//BillList', XMLPARSE(CONTENT ibill_xml))
		LOOP
			INSERT INTO public.sales_dispatch_bills(
				dispatch_id, acc_year, bill_vchno, bill_slno, bill_refno, bill_amt, weight_kg, small_bags, big_bags,
				freight_amt, cooly_amt, status)
				VALUES (idispatch_id, iacc_year, ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint,
						((xpath('//bill_slno/text()', ixml))[1]::text)::integer,
						(xpath('//bill_refno/text()', ixml))[1]::text,
						((xpath('//bill_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//weight_kg/text()', ixml))[1]::text)::numeric,
						((xpath('//small_bags/text()', ixml))[1]::text)::integer,
						((xpath('//big_bags/text()', ixml))[1]::text)::integer,
						((xpath('//freight_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//cooly_amt/text()', ixml))[1]::text)::numeric, true);
	
			UPDATE public.sales
				SET del_taken = true, bill_del = true, del_chit_no = -1, dispatch_id = idispatch_id,
					supervisor_id = string_to_array(isupervisor_id,',')::int[],
					vehicle_no = itrans_vehicle_no--,
					--eway_no = (xpath('//eway_no/text()', ixml))[1]::text,
					--eway_date = ((xpath('//eway_date/text()', ixml))[1]::text)::date,
					--eway_valid = ((xpath('//eway_valid/text()', ixml))[1]::text)::date
				WHERE acc_year = iacc_year AND voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::integer;
		END LOOP;		
		
		OPEN icursor FOR
		SELECT idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select dispatch
	THEN
		OPEN icursor FOR
		SELECT SD.* , TRAN.ledger_ename AS trans_name, (SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SD.supervisor_id) ) AS supervisor_name
			FROM public.sales_dispatch SD
				 INNER JOIN public.acc_ledgers TRAN ON TRAN.ledger_code = SD.transporter_id
			WHERE SD.acc_year = iacc_year AND SD.dispatch_id = idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--edit dispatch bills
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight, 
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SALDISPATCH.small_bags, SALDISPATCH.big_bags, SALDISPATCH.freight_amt, SALDISPATCH.cooly_amt
		FROM public.sales_dispatch_bills SALDISPATCH
			 INNER JOIN public.sales SAL ON SAL.voucher_no = SALDISPATCH.bill_vchno
			 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE SALDISPATCH.acc_year = iacc_year AND SAL.acc_year = iacc_year AND
			  SAL.status = true AND SALDISPATCH.dispatch_id = idispatch_id
		ORDER BY SALDISPATCH.bill_slno;
		RETURN icursor;

	ELSIF (iflag = 4)	--select bills
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid,
			SAL.total_weight, SAL.bags_count,
			CUST.cust_ename, CUST.cust_eadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km
		FROM
			sales SAL
			INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE
			SAL.acc_year = iremarks AND SAL.status = true AND
			SAL.sale_date::date BETWEEN idispatch_date::date AND itrans_doc_date AND
			CASE WHEN icompany_id != 0 THEN SAL.company_id = icompany_id ELSE SAL.status = true END AND
			CASE WHEN itransporter_id != 0 THEN SAL.sale_cust_id = itransporter_id ELSE SAL.status = true END AND
			CASE WHEN itrans_doc_no != '' THEN SAL.bill_refno = itrans_doc_no ELSE SAL.status = true END
		ORDER BY
			SAL.sale_date;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--eway bill generation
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
					'transactionType', SAL.ewb_tratype,
					'fromGstin', COMP.comp_gst_no,
					'fromTrdName', COMP.comp_name,
					'fromAddr1', COMP.comp_address1,
					'fromAddr2', COMP.comp_address2,
					'fromPlace', COMP.comp_address3,
					'fromPincode', CASE WHEN COMP.comp_pin = '' THEN null ELSE COMP.comp_pin::int END,
					'fromStateCode', COMP.state_code::int,
					'actFromStateCode', CASE WHEN SAL.dispatch_stcd is null THEN COMP.state_code::int ELSE SAL.dispatch_stcd::int END,
				
					'toGstin', SAL.cust_gstin,
					'toTrdName', SAL.cust_name,
					'toAddr1', SAL.cust_addr1,
					'toAddr2', SAL.cust_addr2,
					'toPlace', SAL.cust_loc,
					'toPincode', SAL.cust_pin,
					'toStateCode', SAL.cust_stcd::int,
					'actToStateCode', CASE WHEN SAL.ship_stcd is null THEN SAL.cust_stcd::int ELSE SAL.ship_stcd::int END,
				
					'totalValue', ROUND(SAL.gross_value,2),
					'cgstValue', ROUND(SAL.cgst_value,2),
					'sgstValue', ROUND(SAL.sgst_value,2),
					'igstValue', ROUND(SAL.igst_value,2),
					'cessValue', ROUND(SAL.cess_value,2),
					'TotNonAdvolVal', 0,
					'OthValue', 0,
					'totInvValue', SAL.bill_value,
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
										'itemNo', SD.item_slno,
                    			    	'productName', ITEM.item_ename,
                        				'productDesc', ITEM.item_ename,
                        				'hsnCode', ITEM.item_com_code,						
					 					'quantity', ROUND(SUM(SD.item_qty),3),
										'qtyUnit', split_part(UNIT.unit_code,'-',1),
					 					'taxableAmount', ROUND(SD.item_gross_amt,2),
					 					'sgstRate', ROUND(SD.sgst_perc,2),
					 					'cgstRate', ROUND(SD.cgst_perc,2),
					 					'igstRate', ROUND(SD.igst_perc,2),
										'cessRate', ROUND(SD.cess_perc,2),
										'cessNonAdvol', 0) AS param
									FROM
										public.sale_details SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE
										SD.acc_year = iremarks AND SD.voucher_no = SAL.voucher_no AND SD.status = true
									GROUP BY
										SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_code, SD.item_gross_amt,
										SD.item_gross_amt, SD.sgst_perc, SD.cgst_perc, SD.igst_perc, SD.cess_perc
									ORDER BY
										SD.item_slno) item
						) ) ) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true;
	RETURN icursor;
	
	ELSIF (iflag = 6)	--select transporters
	THEN
		OPEN icursor FOR
		SELECT ledger_code, ledger_ename FROM public.acc_ledgers WHERE acc_group = 63 AND active_status = true AND status = true ORDER BY ledger_code;
		RETURN icursor;
		
	ELSIF (iflag = 7)	--select bill using bill_no
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, false AS del_taken, SAL.dispatch_id, SAL.status,
			   SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight,
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SMALL.small_bags, SD.big_bags,
			   (coalesce(SD.freight_charge,0) + coalesce(SMALL.small_freight,0)) AS freight_charge,
			   (coalesce(SD.big_cooly,0) + coalesce(SMALL.small_cooly,0)) AS cooly_charge
			FROM public.sales SAL
				 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id				 
				 INNER JOIN LATERAL (
					 SELECT SUM(SD.item_freight_amt) AS freight_charge, SUM(SD.item_cooly_amt*2) AS big_cooly,
					 	    SUM(CASE WHEN IUR.big_unit = true THEN 1 ELSE 0 END) AS big_bags
					 	FROM public.sale_details SD
					 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					 	WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no
				 ) SD ON TRUE
				 LEFT JOIN LATERAL (
					 SELECT SUM(SDP.unit_count) AS small_bags, SUM(SDP.unit_count*2*UNIT.unit_loading) AS small_cooly, SUM(FRT.freight_chrg*SDP.unit_count) AS small_freight
					 	FROM public.sale_dtl_pack SDP
					 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SDP.unit_id
					 		 LEFT JOIN public.freight_charges FRT ON UNIT.unit_weight BETWEEN FRT.from_weight AND FRT.to_weight AND AREA.distance_km BETWEEN FRT.from_km AND FRT.to_km
					 	WHERE SDP.acc_year = iacc_year AND SDP.voucher_no = SAL.voucher_no
				 ) SMALL ON TRUE
			WHERE SAL.acc_year = iacc_year AND SAL.bill_refno = itrans_doc_no;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--select vehicle loading weight
	THEN
		OPEN icursor FOR
		SELECT loading_weight FROM vehicle_list WHERE vehicle_id = idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--select bill using voucher Nos
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, false AS del_taken, SAL.dispatch_id, SAL.status,
			   SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight,
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SMALL.small_bags, SD.big_bags,
			   (coalesce(SD.freight_charge,0) + coalesce(SMALL.small_freight,0)) AS freight_charge,
			   (coalesce(SD.big_cooly,0) + coalesce(SMALL.small_cooly,0)) AS cooly_charge
			FROM public.sales SAL
				 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 INNER JOIN LATERAL (
					 SELECT SUM(item_freight_amt) AS freight_charge, SUM(item_cooly_amt*2) AS big_cooly,
					 	    SUM(CASE WHEN IUR.big_unit = true THEN 1 ELSE 0 END) AS big_bags
					 	FROM public.sale_details SD
					 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					 	WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no
				 ) SD ON TRUE
				 LEFT JOIN LATERAL (
					 SELECT SUM(SDP.unit_count) AS small_bags, SUM(SDP.unit_count*2*UNIT.unit_loading) AS small_cooly, SUM(SDP.unit_count*FRT.freight_chrg) AS small_freight
					 	FROM public.sale_dtl_pack SDP
					 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SDP.unit_id
					 		 LEFT JOIN public.freight_charges FRT ON UNIT.unit_weight BETWEEN FRT.from_weight AND FRT.to_weight AND AREA.distance_km BETWEEN FRT.from_km AND FRT.to_km
					 	WHERE SDP.acc_year = iacc_year AND SDP.voucher_no = SAL.voucher_no
				 ) SMALL ON TRUE
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ANY(string_to_array(itrans_doc_no, ',')::int[]);			
		RETURN icursor;

	ELSIF (iflag = 10) --delete bill from dispatch
	THEN
		UPDATE public.sales
			SET dispatch_id = null, del_taken = false, bill_del = false, del_chit_no = null, supervisor_id = null, vehicle_no = null
			WHERE voucher_no = icompany_id AND dispatch_id = idispatch_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)	--e-Invoice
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
							       		'Typ', 'INV',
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
      									'Discount', ROUND(SAL.discount,2),
      									'OthChrg', ROUND(SAL.tcs_value + SAL.other_charge, 2),
      									'RndOffAmt', ROUND(SAL.round_off,2),
      									'TotInvVal', SAL.bill_value),
						   'RefDtls', json_build_object (
      									'InvRm', 'VKSOFTWARES'),
							
							'ItemList', (SELECT json_agg(item.param)
									FROM (SELECT json_build_object(
										'SlNo', SD.item_slno::text,
                        				'PrdDesc', ITEM.item_ename,
                        				'IsServc', SD.service_item,
                        				'HsnCd', ITEM.item_com_code,						
					 					'Qty', ROUND(SUM(SD.item_qty),3),
										'FreeQty', 0,
					 					'Unit', split_part(UNIT.unit_code,'-',1),
					 					'UnitPrice', ROUND(SD.rate_btax,3),
					 					'TotAmt', ROUND(SUM(SD.item_qty) * SD.rate_btax,2),
					 					'Discount', ROUND(SD.item_discount+SD.sch_disc_amt+SD.bill_schm_amt+SD.cash_disc_amt, 2),
										'PreTaxVal', 0,
										'AssAmt', ROUND(SD.item_gross_amt-SD.cash_disc_amt, 2),
										'GstRt', ROUND(SD.item_tax_perc, 3),
										'IgstAmt', ROUND(SD.igst_amt,2),
										'CgstAmt', ROUND(SD.cgst_amt,2),
										'SgstAmt', ROUND(SD.sgst_amt,2),
										'CesRt', ROUND(SD.cess_perc, 2),
										'CesAmt', ROUND(SD.cess_amt, 2),
										'CesNonAdvlAmt', 0,
										'StateCesRt', 0,
										'StateCesAmt', 0,
										'StateCesNonAdvlAmt', 0,
										'OthChrg', 0,
										'TotItemVal', SD.net_amount) AS param
									FROM
										public.sale_details SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE
										SD.acc_year = iremarks AND SD.voucher_no = SAL.voucher_no AND SD.status = true
									GROUP BY
										SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_desc, SD.item_gross_amt, SD.item_tax_perc,
										SD.item_gross_amt, SD.sgst_perc, SD.cgst_perc, SD.igst_perc, SD.cess_perc, SD.rate_btax,
								 		SD.item_discount, SD.sch_disc_amt, SD.bill_schm_amt, SD.cash_disc_amt, SD.net_amount,
								 		SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, UNIT.unit_code, SD.service_item
									ORDER BY SD.item_slno) item),
							'EwbDtls', CASE WHEN SAL.ewb_vehno is not null THEN json_build_object (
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
			SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true
		GROUP BY
			SAL.company_id, COMP.comp_gst_no;
		RETURN icursor;
		
	ELSIF (iflag = 12)	--delete dispatch
	THEN
		UPDATE public.sales
			SET del_taken = false, bill_del = false, del_chit_no = 0, dispatch_id = null, supervisor_id = null, vehicle_no = null
			WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		DELETE FROM public.sales_dispatch_bills WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		DELETE FROM public.sales_dispatch WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 13)	--update direct delivery
	THEN
		UPDATE public.sales SET del_taken = true, bill_del = true, del_chit_no = -2 WHERE voucher_no = ANY(string_to_array(iremarks,',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 14)	--update irn detail
	THEN
		UPDATE public.sales_tranlog
			SET einv_qrcode=ibill_xml, einv_irn=itrans_mode, einv_ackno=idriver_name,
				einv_ackdate=idispatch_date, ewb_no=itrans_doc_no, ewb_date=itrans_doc_date, ewb_valid=isupervisor_id::timestamp without time zone
			WHERE acc_year=iremarks AND voucher_no=idispatch_id::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 15)	--trans distance
	THEN
		OPEN icursor FOR
		SELECT ewb_distance FROM public.sales_tranlog WHERE cust_id = idispatch_id AND company_id = icompany_id ORDER BY tranlog_id DESC LIMIT 1;
		RETURN icursor;
		
	ELSIF (iflag = 16)	--einvoice enabled companys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND einvoice_applicable = true ORDER BY comp_id;
		RETURN icursor;
		
	ELSIF (iflag = 17)	--einv preparation
	THEN
		OPEN icursor FOR
		SELECT SAL.*, COMP.comp_gst_no, COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_pin
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true;
		RETURN icursor;
		
	ELSIF (iflag = 18)	--einv preparation	item
	THEN
		OPEN icursor FOR
		SELECT ITM.item_ename, ITM.item_com_code, split_part(UNIT.unit_code,'-',1) AS unit_code
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
			WHERE SD.acc_year = iremarks AND SD.voucher_no = idispatch_bills::bigint AND SD.status = true;
		RETURN icursor;	
		
	ELSIF (iflag = 19)	--cancel IRN
	THEN
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(				
						'Irn', SAL.einv_irn,
						'CnlRsn', '1',
						'CnlRem', 'Wrong entry')) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint;
		RETURN icursor;
		
	ELSIF (iflag = 20)	--save canceled IRN
	THEN
		UPDATE public.sales_tranlog SET einv_canceled=1 WHERE acc_year = iremarks AND voucher_no = idispatch_bills::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 21)	--update e-Way bill detail
	THEN
		UPDATE public.sales_tranlog SET ewb_no=itrans_doc_no, ewb_date=itrans_doc_date, ewb_valid=idispatch_date
			WHERE acc_year=iremarks AND voucher_no=idispatch_id::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;			
	
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fsales_dispatch(integer, bigint, timestamp without time zone, character varying, character varying, integer, integer, character varying, timestamp without time zone, character varying, character varying, character varying, character varying, character varying, numeric, integer, numeric, numeric, boolean, text, integer, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no integer DEFAULT NULL::integer,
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
    VOLATILE PARALLEL UNSAFE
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
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ipurchase_type = 'Inward') THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);		

		IF NOT EXISTS(SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
			ipur_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);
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
			SELECT faudit_log(iflag=>2, ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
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
					calc_avg_cost, disc_qty, inward_no, inward_qty)
					VALUES(ivoucher_no, purid, iacc_year, ((xpath('//poid/text()', ixml))[1]::text)::integer,						   
					 	  	((xpath('//poqty/text()', ixml))[1]::text)::numeric, ((xpath('//porate/text()', ixml))[1]::text)::numeric,
					 	  	((xpath('//slno/text()', ixml))[1]::text)::integer, (xpath('//barcode/text()', ixml))[1],
					 	  	((xpath('//itemid/text()', ixml))[1]::text)::integer, ((xpath('//unitid/text()', ixml))[1]::text)::integer,
					 		((xpath('//weight/text()', ixml))[1]::text)::numeric, (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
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
						  	((xpath('//inward_no/text()', ixml))[1]::text)::bigint, ((xpath('//inward_qty/text()', ixml))[1]::text)::numeric);
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 3, ivoucher_no, icompany_id, ipur_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipur_date, ipur_no, 'N', ((xpath('//gross/text()', ixml))[1]::text)::numeric,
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
						(xpath('//service_item/text()', ixml))[1]::text, true);
		END LOOP;
		
		IF (ipurchase_type = 'Direct')
		THEN
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 		PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 		PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 		PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks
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
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   		STK.voucher_no = PD.voucher_no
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
			UPDATE item_master
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
				FROM purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND
				      item_master.item_id = PD.item_id;
		END IF;
		
		UPDATE public.purchase_order_details
			SET del_qty = del_qty + (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty + (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM purchase_details PD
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
		iremarks := (SELECT price_fixing FROM companys WHERE comp_id = icompany_id);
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
		ELSIF (iremarks = 'Open Change Selling when Purchase' OR iremarks = 'Update Only Cost Price When Purchase')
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
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 27 AND conf_value = 'Yes')
		THEN
			SELECT ITEM.barcode_sticker INTO ireal_purchase
				FROM purchase_details PUR
					 INNER JOIN item_master ITEM ON ITEM.item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND ITEM.barcode_sticker = true LIMIT 1;
		END IF;
		
		--change bom price from purchase entry
		ireverse_charge = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 15 AND conf_value = 'Yes')
		THEN
			SELECT true INTO ireverse_charge
				FROM purchase_details PUR
					 INNER JOIN item_product_boms RAW ON RAW.bom_item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no LIMIT 1;
		END IF;
		
		OPEN icursor FOR
		SELECT
			ivoucher_no AS voucher_no, ipur_no AS pur_no, ireal_purchase AS print_sticker,
			ireverse_charge AS bom_price, (CASE WHEN iremarks = 'Open Change Selling when Purchase' THEN true ELSE false END) AS update_price;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) -- select purchase
	THEN
		OPEN icursor FOR
		SELECT
			PUR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS supplier_name,
			LMAN.loadman_name, AGENT.agent_name			
			FROM 
				public.purchases PUR
				INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				LEFT JOIN purchase_agents AGENT ON AGENT.agent_id = PUR.pur_agent
				LEFT JOIN LATERAL (
					SELECT array_to_string(array_agg(emp_name), ',') AS loadman_name
						FROM public.employee_master WHERE emp_id = ANY(PUR.loadman_id)
				) LMAN ON true
			WHERE
				PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) -- purchase detail
	THEN
		OPEN icursor FOR
		SELECT
			PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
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
			CASE WHEN ITEM.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item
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
				ITEM.item_code, PD.stk_avg_cost, PD.calc_avg_cost, PD.max_price, PD.min_price, PD.remarks,
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config, PD.disc_qty,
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
			purchase_order_details DETAIL			
			INNER JOIN item_master ITEM ON ITEM.item_id = DETAIL.item_id
			INNER JOIN units UNIT ON UNIT.unit_id = DETAIL.unit_id
		WHERE
			DETAIL.po_detail_id = icompany_id;
		RETURN NEXT icursor;
				 
	ELSIF (iflag = 6)	--Select Supplier
	THEN
		OPEN icursor FOR
		SELECT 
			SUP.credit_days, SUP.cash_disc_perc,
			(SELECT COUNT(*) FROM purchase_orders WHERE acc_year = iacc_year AND supplier_id = SUP.sup_id AND po_completed = false AND status = true) AS pocount,
			(SELECT COUNT(*) FROM acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount
			FROM
				suppliers SUP
			WHERE
				SUP.sup_id = ipur_supplier;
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
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code,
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
		SELECT
			PD.item_slno, PD.godown_id, GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date,
			PD.expiry_date, PD.recd_qty, PD.free_qty
			FROM
				purchase_details PD
				INNER JOIN godowns GDN ON GDN.godown_id = PD.godown_id
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			ORDER BY PD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--copy invoice
	THEN
		IF EXISTS (SELECT 1 FROM purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND copy_status = true)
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
		SELECT true FROM purchase_return WHERE pur_voucherno = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fpurchase(integer, integer, integer, character varying, character varying, timestamp without time zone, integer, character varying, date, numeric, integer, character varying, date, integer, numeric, numeric, character varying, date, character varying, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, character varying, character varying, character varying, character varying, character varying, numeric, numeric, integer, numeric, character varying, numeric, numeric, character varying, numeric, integer, character varying, character varying, integer, boolean, character varying, character varying, numeric, boolean, boolean, boolean, character varying, boolean, numeric, numeric, integer, integer, integer, character varying, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fremarks(
	iflag integer,
	iremark_id integer DEFAULT NULL::integer,
	iremark_type character varying DEFAULT NULL::character varying,
	iremark_english character varying DEFAULT NULL::character varying,
	iremark_regional character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
BEGIN
	IF (iflag = 1) --insert
	THEN 
		IF NOT EXISTS (SELECT 1 FROM remarks WHERE remark_id = iremark_id)
		THEN
			SELECT COALESCE(max(remark_id),0)+1 INTO iremark_id FROM remarks;
			INSERT INTO public.remarks(
				remark_id, remark_type, remark_english, remark_regional)
				VALUES (iremark_id, iremark_type, iremark_english, iremark_regional);
		ELSE		
			UPDATE public.remarks
				SET remark_english = iremark_english, remark_regional = iremark_regional
				WHERE remark_id = iremark_id;
		END IF;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 2)  --select
	THEN				
		OPEN icursor FOR
		SELECT * FROM remarks WHERE remark_id = iremark_id;
		RETURN NEXT icursor;			

	ELSIF (iflag = 3) --delete
	THEN 
		DELETE FROM remarks WHERE remark_id = iremark_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	END IF;
END;
$BODY$;

ALTER FUNCTION public.fremarks(integer, integer, character varying, character varying, character varying)
    OWNER TO postgres;

CREATE OR REPLACE FUNCTION public.fgate_inward(
	iflag integer,
	igatinv_id bigint DEFAULT NULL::bigint,
	igatinv_refno bigint DEFAULT NULL::bigint,
	igatinv_acc_year character DEFAULT NULL::bpchar,
	igatinv_voucher_no bigint DEFAULT NULL::bigint,
	igatinv_company_id integer DEFAULT NULL::integer,
	igatinv_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	igatinv_vchtype integer DEFAULT NULL::integer,
	igatinv_type character varying DEFAULT NULL::character varying,
	igatinv_vehicle integer DEFAULT NULL::integer,
	igatinv_driver integer DEFAULT NULL::integer,
	igatinv_area_id integer DEFAULT NULL::integer,
	igatinv_vehtype character varying DEFAULT NULL::character varying,
	igatinv_user_id integer DEFAULT NULL::integer,
	igatinv_counter character varying DEFAULT NULL::character varying,
	igatinv_transporter integer DEFAULT NULL::integer,
	igatinv_party_code integer DEFAULT NULL::integer,
	igatinv_godown_id bigint DEFAULT NULL::bigint,
	igatinv_remarks character varying DEFAULT NULL::character varying,
	igatinv_supervisor integer DEFAULT NULL::integer,
	ixml_data character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE ixml   	    XML;
DECLARE batchxml    XML;

DECLARE voucherslno BIGINT;
DECLARE stkarray    BIGINT[];
DECLARE avail_stock NUMERIC DEFAULT 0;
DECLARE saleqty     NUMERIC DEFAULT 0;
DECLARE balanceqty  NUMERIC DEFAULT 0;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1)	--insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND voucher_code = igatinv_vchtype);
			igatinv_refno = (SELECT COALESCE(max(gatinv_refno), 0)+1 FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (igatinv_acc_year, igatinv_company_id, igatinv_vchtype, igatinv_voucher_no, voucherslno, igatinv_date,
						igatinv_refno, igatinv_date, igatinv_refno, 0, 100163, true, true, igatinv_user_id,
						igatinv_counter) RETURNING trans_id INTO igatinv_voucher_no;
						
			INSERT INTO public.gate_inward(
				gatinv_refno, gatinv_acc_year, gatinv_voucher_no, gatinv_company_id, gatinv_date, gatinv_type, gatinv_vchtype,
				gatinv_vehicle, gatinv_driver, gatinv_area_id, gatinv_vehtype, gatinv_systime, gatinv_user_id,
				gatinv_counter, gatinv_status, gatinv_completed, gatinv_cancelled, gatinv_transporter, gatinv_party_code,
				gatinv_remarks, gatinv_supervisor)
				VALUES (igatinv_refno, igatinv_acc_year, igatinv_voucher_no, igatinv_company_id, igatinv_date, igatinv_type, igatinv_vchtype,
						igatinv_vehicle, igatinv_driver, igatinv_area_id, igatinv_vehtype, NOW(), igatinv_user_id,
						igatinv_counter, true, false, false, igatinv_transporter, igatinv_party_code, igatinv_remarks, igatinv_supervisor) RETURNING gatinv_id INTO igatinv_id;
		ELSE
			UPDATE public.gate_inward
				SET gatinv_vehicle = igatinv_vehicle, gatinv_transporter = igatinv_transporter, gatinv_party_code = igatinv_party_code,
					gatinv_area_id = igatinv_area_id, gatinv_driver = igatinv_driver, gatinv_remarks = igatinv_remarks, gatinv_supervisor = igatinv_supervisor
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				
			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL --AND godown_id = igatinv_godown_id
				WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; -- AND godown_id = igatinv_godown_id;
			DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; -- AND inwdtl_godown_id = igatinv_godown_id;
		END IF;
		
		FOREACH ixml in array xpath('//itemList', XMLPARSE(CONTENT ixml_data))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.gate_inward_dtl(
				inwdtl_inw_id, inwdtl_acc_year, inwdtl_voucher_no, inwdtl_refno, inwdtl_item_slno, inwdtl_item_id, inwdtl_unit_id,
				inwdtl_godown_id, inwdtl_qty, inwdtl_adj_qty, inwdtl_status, inwdtl_completed, inwdtl_canceled,
				inwdtl_return_qty, inwdtl_remarks, inwdtl_curr_stock)
				VALUES (igatinv_id, igatinv_acc_year, igatinv_voucher_no, igatinv_refno, 
					   ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,						
					   ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric, 0, true, false, false,
					   ((xpath('//return_qty/text()', ixml))[1]::text)::numeric,
					   (xpath('//remarks/text()', ixml))[1],
					   ((xpath('//stock_qty/text()', batchxml))[1]::text)::numeric);
			END LOOP;
		END LOOP;
		
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT
				igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_company_id, PD.inwdtl_det_id, igatinv_refno, null,
			 	PD.inwdtl_godown_id, PD.inwdtl_item_id, PD.inwdtl_unit_id, (PD.inwdtl_qty*coalesce(RAT.child_conversion,1))::decimal(15,2),
			 	(IUR.cost_price/coalesce(RAT.child_conversion,1))::decimal(15,2), IUR.sales_pricea,
			 	IUR.sales_priceb, IUR.sales_pricec, IUR.max_price, IUR.min_price, 0, null, null, null, null, null
				FROM public.gate_inward_dtl PD
			 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = PD.inwdtl_item_id AND IUR.unit_id = PD.inwdtl_unit_id
			 		 LEFT JOIN LATERAL (
						SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion
							FROM public.item_unit_rates IUR
							     INNER JOIN public.godowns GDN ON GDN.godown_id = PD.inwdtl_godown_id
							WHERE item_id = PD.inwdtl_item_id
							ORDER BY IUR.unit_slno DESC LIMIT 1
					) RAT ON TRUE
				WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no AND PD.inwdtl_status = true AND CASE WHEN igatinv_godown_id > 0 THEN PD.inwdtl_godown_id = igatinv_godown_id ELSE PD.inwdtl_godown_id > 0 END); --AND PD.inwdtl_godown_id = igatinv_godown_id
					
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_date, igatinv_company_id, 40, igatinv_refno,
			 	igatinv_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM public.gate_inward_dtl PD
			 		 INNER JOIN public.stocks STK ON STK.acc_year = igatinv_acc_year AND STK.voucher_no = igatinv_voucher_no AND STK.pur_data = PD.inwdtl_det_id
			 	WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no AND PD.inwdtl_status = true AND CASE WHEN igatinv_godown_id > 0 THEN PD.inwdtl_godown_id = igatinv_godown_id ELSE PD.inwdtl_godown_id > 0 END); --AND PD.inwdtl_godown_id = igatinv_godown_id

		OPEN icursor FOR
		SELECT igatinv_refno AS gatinv_refno, igatinv_voucher_no AS voucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select item detail
	THEN
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, ITM.item_code, UNT.unit_desc, STK.stock, ITM.item_tname, ITM.item_ename
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITM.item_id
				 INNER JOIN public.units UNT ON UNT.unit_id = IUR.unit_id
				 LEFT JOIN LATERAL (
					 SELECT SUM(stock) AS stock FROM public.stocks WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND item_id = IUR.item_id AND unit_id = IUR.unit_id AND CASE WHEN igatinv_user_id > 0 THEN godown_id = igatinv_user_id ELSE godown_id > 0 END
				 ) STK ON true
			WHERE ITM.item_id = igatinv_id AND (CASE WHEN igatinv_refno > 0 THEN IUR.unit_id = igatinv_refno ELSE IUR.unit_slno = 0 END);
		RETURN NEXT icursor;
	
		
	ELSIF (iflag = 3)	--select
	THEN
		OPEN icursor FOR
		SELECT GATINV.*, AREA.area_name, TRN.ledger_ename AS tranport_name, EMP.emp_name AS svs_name, DRV.emp_name AS driver_name, VEH.vehicle_no
			FROM public.gate_inward GATINV
				 INNER JOIN public.area_master AREA ON AREA.area_id = GATINV.gatinv_area_id				 
				 INNER JOIN public.vehicle_list VEH ON VEH.vehicle_id = GATINV.gatinv_vehicle
				 LEFT JOIN public.acc_ledgers TRN ON TRN.ledger_code = GATINV.gatinv_transporter
				 LEFT JOIN public.employee_master EMP ON EMP.emp_id = GATINV.gatinv_supervisor
				 LEFT JOIN public.employee_master DRV ON DRV.emp_id = GATINV.gatinv_driver
			WHERE GATINV.gatinv_acc_year = igatinv_acc_year AND GATINV.gatinv_voucher_no = igatinv_voucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select detail
	THEN
		OPEN icursor FOR
		SELECT GATDET.inwdtl_item_id, GATDET.inwdtl_unit_id, SUM(GATDET.inwdtl_qty) AS inwdtl_qty, ITM.item_code,
			   ITM.item_tname, ITM.item_ename, UNIT.unit_desc,
			   GATDET.inwdtl_return_qty, GATDET.inwdtl_remarks, SUM(GATDET.inwdtl_curr_stock) AS inwdtl_curr_stock			   
			FROM public.gate_inward_dtl GATDET
				 INNER JOIN public.item_master ITM ON ITM.item_id = GATDET.inwdtl_item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = GATDET.inwdtl_unit_id
			WHERE GATDET.inwdtl_acc_year = igatinv_acc_year AND GATDET.inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN GATDET.inwdtl_godown_id = igatinv_godown_id ELSE GATDET.inwdtl_godown_id > 0 END
			GROUP BY GATDET.inwdtl_item_slno, GATDET.inwdtl_item_id, GATDET.inwdtl_unit_id, ITM.item_code, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, GATDET.inwdtl_return_qty, GATDET.inwdtl_remarks --, GATDET.inwdtl_curr_stock
			ORDER BY GATDET.inwdtl_item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL -- AND godown_id = igatinv_godown_id
			WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; --AND godown_id = igatinv_godown_id;
		DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; --AND inwdtl_godown_id = igatinv_godown_id;		
		--DELETE FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no; -- AND inwdtl_godown_id = igatinv_godown_id;
		DELETE FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select voucher no using gate inward number
	THEN
		OPEN icursor FOR
		SELECT gatinv_voucher_no FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type AND gatinv_refno = igatinv_refno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--check delivery status
	THEN
		OPEN icursor FOR
		SELECT COUNT(*) AS items
			FROM public.gate_inward_dtl
			WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND inwdtl_adj_qty < 0 AND inwdtl_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--previous bill
	THEN
		OPEN icursor FOR
		SELECT MAX(DTL.inwdtl_voucher_no) AS voucher_no
			FROM public.gate_inward_dtl DTL
				 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no
			WHERE DTL.inwdtl_acc_year = igatinv_acc_year AND INV.gatinv_type = igatinv_type AND DTL.inwdtl_status = true AND
				  CASE WHEN igatinv_voucher_no > 0 THEN DTL.inwdtl_voucher_no < igatinv_voucher_no ELSE DTL.inwdtl_status = true END AND
				  CASE WHEN igatinv_refno > 0 THEN DTL.inwdtl_godown_id = igatinv_refno ELSE DTL.inwdtl_status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--next bill
	THEN
		OPEN icursor FOR
		SELECT MAX(DTL.inwdtl_voucher_no) AS voucher_no
			FROM public.gate_inward_dtl DTL
				 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no 
			WHERE DTL.inwdtl_acc_year = igatinv_acc_year AND DTL.inwdtl_status = true AND
				  INV.gatinv_type = igatinv_type AND DTL.inwdtl_voucher_no > igatinv_voucher_no AND
				  CASE WHEN igatinv_refno > 0 THEN DTL.inwdtl_godown_id = igatinv_refno ELSE DTL.inwdtl_status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--min date
	THEN
		OPEN icursor FOR
		SELECT min(gatinv_date) AS gatinv_date FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_status = true AND gatinv_completed = false;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--complete inward
	THEN
		UPDATE public.gate_inward_dtl
			SET inwdtl_canceled = true, inwdtl_completed = true
			WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND
			      inwdtl_item_id = igatinv_company_id AND inwdtl_unit_id = igatinv_godown_id;
				  
		UPDATE public.gate_inward
			SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
			FROM (SELECT count(*) AS status FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND inwdtl_completed = false LIMIT 1) AA
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				  
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--godown name
	THEN
		OPEN icursor FOR
		SELECT GDN.godown_id, GDN.godown_name, SUM(STK.stock) AS stock
			FROM public.godowns GDN
				 LEFT JOIN public.stocks STK ON STK.godown_id = GDN.godown_id AND STK.acc_year = igatinv_acc_year AND STK.item_id = igatinv_id AND STK.unit_id = igatinv_refno
			--WHERE GDN.godown_id = igatinv_voucher_no
			GROUP BY GDN.godown_id, GDN.godown_name;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--select batch
	THEN
		OPEN icursor FOR
		SELECT PD.inwdtl_item_slno, PD.inwdtl_godown_id, GDN.godown_name, PD.inwdtl_qty, PD.inwdtl_curr_stock
			FROM public.gate_inward_dtl PD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = PD.inwdtl_godown_id
			WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no
			ORDER BY PD.inwdtl_item_slno, PD.inwdtl_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--godown list
	THEN
		OPEN icursor FOR
		SELECT STK.godown_id, GDN.godown_name, SUM(STK.stock) AS stock
			FROM public.stocks STK
				 INNER JOIN public.godowns GDN ON GDN.godown_id =  STK.godown_id
			WHERE STK.acc_year = igatinv_acc_year AND STK.item_id = igatinv_voucher_no AND STK.unit_id = igatinv_company_id
			GROUP BY STK.godown_id, GDN.godown_name
			ORDER BY STK.godown_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--outward entry
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND voucher_code = igatinv_vchtype);
			igatinv_refno = (SELECT COALESCE(max(gatinv_refno), 0)+1 FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (igatinv_acc_year, igatinv_company_id, igatinv_vchtype, igatinv_voucher_no, voucherslno,
						igatinv_date, igatinv_refno, igatinv_date, igatinv_refno, 0, 100163, true, true,
						igatinv_user_id, igatinv_counter) RETURNING trans_id INTO igatinv_voucher_no;
						
			INSERT INTO public.gate_inward(
				gatinv_refno, gatinv_acc_year, gatinv_voucher_no, gatinv_company_id, gatinv_date, gatinv_type, gatinv_vchtype,
				gatinv_vehicle_no, gatinv_driver, gatinv_area_id, gatinv_vehtype, gatinv_systime, gatinv_user_id,
				gatinv_counter, gatinv_status, gatinv_completed, gatinv_cancelled, gatinv_transporter, gatinv_party_code,
				gatinv_remarks, gatinv_supervisor)
				VALUES (igatinv_refno, igatinv_acc_year, igatinv_voucher_no, igatinv_company_id, igatinv_date, igatinv_type, igatinv_vchtype,
						igatinv_vehicle_no, igatinv_driver, igatinv_area_id, igatinv_vehtype, NOW(), igatinv_user_id,
						igatinv_counter, true, false, false, igatinv_transporter, igatinv_party_code, igatinv_remarks, igatinv_supervisor);
		ELSE
			UPDATE public.gate_inward
				SET gatinv_vehicle_no = igatinv_vehicle_no, gatinv_transporter = igatinv_transporter, gatinv_party_code = igatinv_party_code,
					gatinv_area_id = igatinv_area_id, gatinv_driver = igatinv_driver, gatinv_remarks = igatinv_remarks, gatinv_supervisor = igatinv_supervisor
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				
			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL --AND godown_id = igatinv_godown_id
				WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; -- AND godown_id = igatinv_godown_id;
			DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; -- AND inwdtl_godown_id = igatinv_godown_id;
		END IF;
		
		FOREACH ixml in array xpath('//itemList', XMLPARSE(CONTENT ixml_data))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.gate_inward_dtl(
				inwdtl_inw_id, inwdtl_acc_year, inwdtl_voucher_no, inwdtl_refno, inwdtl_item_slno, inwdtl_item_id, inwdtl_unit_id,
				inwdtl_godown_id, inwdtl_qty, inwdtl_adj_qty, inwdtl_status, inwdtl_completed, inwdtl_canceled,
				inwdtl_return_qty, inwdtl_remarks, inwdtl_curr_stock)
				VALUES (igatinv_id, igatinv_acc_year, igatinv_voucher_no, igatinv_refno, 
					   ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,						
					   ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric, 0, true, false, false,
					   ((xpath('//return_qty/text()', ixml))[1]::text)::numeric,
					   (xpath('//remarks/text()', ixml))[1],
					   ((xpath('//stock_qty/text()', batchxml))[1]::text)::numeric);
					   
				saleqty = ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND
						  		  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer) STOCK;
								  
				IF (saleqty > avail_stock)
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE acc_year = igatinv_acc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = saleqty;
						saleqty = 0;
					ELSE
						balanceqty = temprow.stock;
						saleqty = saleqty - temprow.stock;
					END IF;
					
					UPDATE public.stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = igatinv_acc_year AND stock_id = temprow.stock_id;
						
					INSERT INTO public.delivery
						(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
						VALUES (igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_date, igatinv_company_id, igatinv_vchtype,
							   igatinv_refno, igatinv_refno, temprow.stock_id, temprow.godown_id, temprow.item_id, temprow.unit_id,
								-balanceqty, temprow.cost_price, temprow.cost_price, temprow.pur_price_wot, temprow.batch_no);
					
					EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;

		OPEN icursor FOR
		SELECT igatinv_refno AS gatinv_refno, igatinv_voucher_no AS voucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 16)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = igatinv_godown_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--undo complete inward
	THEN
		UPDATE public.gate_inward_dtl
			SET inwdtl_canceled = false, inwdtl_completed = false
			WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND
			      inwdtl_item_id = igatinv_company_id AND inwdtl_unit_id = igatinv_godown_id;
				  
		UPDATE public.gate_inward
			SET gatinv_completed = false
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				  
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 18)	--select default driver
	THEN
		OPEN icursor FOR
		SELECT EMP.emp_id, EMP.emp_name
			FROM public.vehicle_list VEH
				 INNER JOIN public.employee_master EMP ON EMP.emp_id = VEH.driver_id
			WHERE VEH.vehicle_id = igatinv_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = igatinv_godown_id;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fgate_inward(integer, bigint, bigint, character, bigint, integer, timestamp without time zone, integer, character varying, integer, integer, integer, character varying, integer, character varying, integer, integer, bigint, character varying, integer, character varying, boolean)
    OWNER TO postgres;


DROP FUNCTION IF EXISTS public.fremarks(iflag integer, iremark_id integer, iremark_english character varying, iremark_regional character varying);


DROP FUNCTION IF EXISTS public.fpurchase_return(iflag integer, ivoucher_no bigint, iacc_year character varying, icompany_id integer, ipr_date timestamp without time zone, ipr_refno character varying, ipr_supplier integer, icash_type character varying, ipur_voucherno bigint, iinvoice_no character varying, iinvoice_date date, ishipped_by character varying, ivehicle_no character varying, iemployee_id character varying, isupervisor_id integer, iitems_count integer, ibags_count numeric, igross_amt numeric, iitem_disc_amt numeric, itax_amount numeric, icess_amount numeric, iless_perc numeric, iless_amount numeric, icdaffect_tax boolean, ifreight_amount numeric, iloading_amount numeric, ipr_others numeric, ipr_roundoff numeric, ipr_payable numeric, iremarks text, icounter character varying, idetailxml character varying, ivoucherxml character varying, iuser_id integer, iregional boolean);


DROP FUNCTION IF EXISTS public.fsales_categories(iflag integer, icategory_id integer, icategory_short character varying, icategory_name character varying, icategory_status character varying, icategory_group integer, icategory_config character varying, iinvoice_print_copies integer, iinvoice_crprint_copies integer, iinvoice_no_type character varying, iacc_year character varying, iuser_id integer, istarting_billno integer, iprint_style character varying);


DROP FUNCTION IF EXISTS public.fitem(iflag integer, iitem_id integer, iitem_comp_id integer, iitem_ename character varying, iitem_tname character varying, iitem_code character varying, isupplier_id integer, iitem_group_id integer, iitem_category integer, iitem_section integer, ibatch_based boolean, ibatch_config integer, iservice_item boolean, iadd_cooly boolean, iadd_freight boolean, iitem_com_code character varying, iproduct_image character varying, iallow_purchase boolean, iallow_sales boolean, iallow_sales_return boolean, iprice_list boolean, iitem_retail_item boolean, iallow_negative_stock boolean, iallow_negative_so boolean, idamagable_product boolean, iexpiry_days integer, ihasoffer boolean, iunitxml character varying, ipricexml character varying, ireorderxml character varying, ibarcodexml character varying, iitem_status boolean, iallow_promo boolean, iallow_loyalty boolean, ishortage_qty numeric, imin_saleqty numeric, iweigh_scale boolean, iproduct boolean, iuser_id integer, iloyalty_pv numeric, ifieldxml character varying, iinclusive_tax boolean, itax_id integer, ibarcode_sticker boolean, ipacking_item character varying, icust_types character varying, isort_order integer, iauto_make boolean, iauto_break boolean);


DROP FUNCTION IF EXISTS public.fsales_return(iflag integer, ivoucher_no bigint, iacc_year character varying, icompany_id integer, isr_date timestamp without time zone, isr_cust_id integer, ireturn_refno character varying, iprice_level integer, iadjustment_type character varying, isalesman_id character varying, iloadman_id character varying, idriver_id integer, isupervisor_id integer, ivehicle_id integer, ienable_loading boolean, ienable_unloading boolean, ienable_freight boolean, isales_voucherno bigint, isale_date date, isale_refno character varying, iitems_count integer, ibags_count numeric, igross_amt numeric, iitem_disc_amt numeric, iitem_sch_disc numeric, iitem_tax_amt numeric, icess_amt numeric, iitem_cooly numeric, iitem_freight numeric, iother_charge numeric, iround_off numeric, isr_amount numeric, iuser_id integer, icounter character varying, iremarks character varying, iprint_count integer, iregional boolean, ivoucher_xml character varying, iitem_xml character varying, isession_id bigint, igst_type character varying, istate_code character varying, ilog_remarks character varying, iagent_id bigint);


DROP FUNCTION IF EXISTS public.fsales_dispatch(iflag integer, idispatch_id bigint, idispatch_date timestamp without time zone, idispatch_bills character varying, icompany_id integer, itransporter_id integer, itrans_doc_no character varying, itrans_doc_date timestamp without time zone, itrans_vehicle_no character varying, itrans_mode character varying, idriver_name character varying, iloadman_name character varying, iremarks character varying, itotal_weight numeric, itotal_bags integer, ieway_applicable boolean, ibill_xml text, iuser_id integer, isupervisor_id character varying);


DROP FUNCTION IF EXISTS public.fvehicle_list(iflag integer, ivehicle_id integer, ivehicle_no character varying, ivehicle_make character varying, ivehicle_year character varying, iodometer integer, ikmpl numeric, idriver_bata numeric, idriver_kmbata numeric, itech_bata numeric, itech_kmbata numeric, iloadman_bata numeric, ifood_bata numeric, ifuel_types character varying, ityres_count integer, ityre_size character varying, ipurchase_date date, ipurchase_value numeric, ivendor_name character varying, ivendor_address character varying, ivendor_contact character varying, iremarks character varying, iuser_id integer, iloading_weight numeric);


DROP FUNCTION IF EXISTS public.fgodown_master(iflag integer, igodown_id integer, igodown_name character varying, igodown_short character varying, igodown_sort integer, igodown_volume integer, idel_sheet boolean, isplit_stock boolean, igodown_active character varying, inegative_stock boolean, iuser_id integer);


DROP FUNCTION IF EXISTS public.fsalesorder(iflag integer, ivoucher_no bigint, iacc_year character, icompany_id integer, iso_date timestamp without time zone, idelivery_date timestamp without time zone, iso_no bigint, iso_refno character varying, iso_cust_id integer, icust_name text, icust_place text, icust_phone character varying, iorder_id bigint, iorder_date date, iprice_level integer, isalesman_id character varying, ipacked_by character varying, ienable_loading boolean, ienable_unloading boolean, ienable_freight boolean, ienable_loyalty boolean, ienable_promotion boolean, ienable_commision boolean, iitems_count integer, ibags_count numeric, igross_amt numeric, iitem_disc_amt numeric, iitem_sch_disc numeric, ibill_sch_disc numeric, iitem_tax_amt numeric, icess_amt numeric, iitem_cooly numeric, iitem_freight numeric, icash_disc_perc numeric, icash_disc_amt numeric, ifree_disc_amt numeric, iother_charge numeric, iround_off numeric, ipayable_amt numeric, iuser_id integer, icounter character varying, iregional boolean, iitemsxml character varying, iinclusive_tax boolean, iprint_count integer, iremarks character varying, itotal_weight numeric, ilog_remarks character varying);


DROP FUNCTION IF EXISTS public.funit_master(iflag integer, iunit_id integer, iunit_desc character varying, iunit_weight numeric, iunit_loading numeric, iunit_unloading numeric, iunit_remarks character varying, idecimal_count integer, iuser_id integer, iunit_code character varying);


DROP FUNCTION IF EXISTS public.fpurchase(iflag integer, icompany_id integer, ivoucher_no integer, iacc_year character varying, ipur_no character varying, ipur_date timestamp without time zone, ipur_supplier integer, iinvoice_no character varying, iinvoice_date date, iinvoice_amt numeric, ipo_voucher integer, ipo_no character varying, ipo_date date, iitems_count integer, ibags_count numeric, itotal_weight numeric, ipaid_flag character varying, ipay_due_date date, ibill_type character varying, igross_amt numeric, itax_amt numeric, icess_amt numeric, iitem_disc_amt numeric, isch_disc_amt numeric, iaddl_disc_amt1 numeric, iaddl_disc_amt2 numeric, icash_disc_perc numeric, icash_disc_amt numeric, iround_off numeric, ipayable_amt numeric, ifreight_charge numeric, iloading_charge numeric, iother_charge numeric, ipur_value numeric, ipur_diff_amt numeric, itransport_name character varying, ivehicle_no character varying, idriver_name character varying, iloadman_id character varying, iloadman_bata_type character varying, iloadman_bata numeric, iloadman_bata_amt numeric, ipur_agent integer, iagent_comm numeric, iagent_comm_type character varying, iagent_comm_amt numeric, imiller_comm numeric, imiller_comm_type character varying, imiller_comm_amt numeric, iuser_id integer, icounter character varying, iremarks character varying, iopp_ledger integer, iregional boolean, idetailxml character varying, ivoucherxml character varying, iownfreight_charge numeric, ireal_purchase boolean, ifreight_affect_cd boolean, ireverse_charge boolean, iprepared character varying, icdaffect_tax boolean, itcs_perc numeric, itcs_amt numeric, ipurchase_rcid integer, isession_id integer, itransporter_id integer, ilog_remarks character varying);
DROP FUNCTION public.fcommondetail;
CREATE OR REPLACE FUNCTION public.fcommondetail(IN iflag integer DEFAULT NULL::integer,IN icompany integer DEFAULT  NULL::integer,IN iuniquecode bigint DEFAULT  NULL::bigint,IN idatetime timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN iregional boolean DEFAULT  NULL::boolean,IN iaccyear character varying DEFAULT  NULL::character varying,IN ivouchercode integer DEFAULT  NULL::integer,IN iuserid integer DEFAULT  NULL::integer)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
		SELECT level_id, level_name FROM public.price_levels WHERE level_status = true ORDER BY level_id;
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
			WHERE acc_year = iaccyear AND voucher_code = ivouchercode AND company_id = icompany AND
				  user_id = iuserid AND status = true AND CASE WHEN iuniquecode > 0 THEN trans_id < iuniquecode ELSE status = true END;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 38)	--next voucherno	//used
	THEN
		OPEN icursor FOR
		SELECT MIN(trans_id) AS voucher_no
			FROM acc_voucher_header
			WHERE acc_year = iaccyear AND voucher_code = ivouchercode AND company_id = icompany AND
				  user_id = iuserid AND status = true AND trans_id > iuniquecode;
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
DROP FUNCTION public.fsalesman_commision;
CREATE OR REPLACE FUNCTION public.fsalesman_commision(IN iflag integer,IN iacc_year character DEFAULT NULL::bpchar,IN ivoucher_type character varying DEFAULT  NULL::character varying,IN ivoucher_no bigint DEFAULT  NULL::bigint)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
AS $BODY$

DECLARE icursor    refcursor DEFAULT 'cursor';
DECLARE schemerec  RECORD;
DECLARE schitemrec RECORD;
DECLARE salerec    RECORD;

BEGIN
	IF (iflag = 1)	--sales order
	THEN
		SELECT salesman_id, so_date::date AS so_date, so_cust_id, so_refno INTO salerec
			FROM public.sales_orders
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true;
		
		FOR schemerec IN
	    	SELECT * FROM public.salesman_schemes
				WHERE (salesman_id = null OR salesman_id && salerec.salesman_id) AND
					  (salerec.so_date BETWEEN start_date AND end_date) AND active_status = true
		LOOP
			FOR schitemrec IN
				SELECT SCHITEM.group_no AS scheme_group, SOD.item_id, SOD.unit_id,
					SUM(CASE WHEN SOD.so_completed = false THEN SOD.item_qty ELSE SOD.item_del_qty END) AS sale_qty
					FROM public.sales_order_details SOD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
						 INNER JOIN public.salesman_scheme_items SCHITEM ON SCHITEM.scheme_id = schemerec.scheme_id
					WHERE
						SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no AND SOD.status = true AND
						CASE WHEN (schemerec.scheme_type = 'Brand') THEN ITEM.item_category = SCHITEM.item_id
							 WHEN (schemerec.scheme_type = 'Group') THEN ITEM.item_group_id = SCHITEM.item_id
						 	 WHEN (schemerec.scheme_type = 'Section') THEN ITEM.item_section = SCHITEM.item_id
						 	 WHEN (schemerec.scheme_type = 'Item') THEN SOD.item_id = SCHITEM.item_id AND SOD.unit_id = SCHITEM.unit_id
						 	 WHEN (schemerec.scheme_type = 'Manual Group') THEN SOD.item_id = SCHITEM.item_id AND SOD.unit_id = SCHITEM.unit_id
						END
					GROUP BY SCHITEM.group_no, SOD.item_id, SOD.unit_id
			LOOP					
				IF (schitemrec.sale_qty > 0)
				THEN
					INSERT INTO public.salesman_commision(
						acc_year, voucher_no, voucher_type, customer_id, sale_refno, sale_date, scheme_id,
						salesman_id, item_id, unit_id, sale_qty, commision, status, group_no)
						(SELECT iacc_year, ivoucher_no, ivoucher_type, salerec.so_cust_id, salerec.so_refno,
					 		salerec.so_date, schemerec.scheme_id, EMP.emp_id, schitemrec.item_id, schitemrec.unit_id,
							(schitemrec.sale_qty / CASE WHEN salerec.salesman_id[CASE WHEN array_position(salerec.salesman_id, EMP.emp_id) = 1 THEN 2 ELSE 1 END] = ANY(schemerec.salesman_id) THEN array_length(salerec.salesman_id, 1) ELSE 1 END)::DECIMAL(15, 2),
					 		null, true, schitemrec.scheme_group
					 		FROM public.employee_master EMP
							WHERE EMP.emp_id = ANY(schemerec.salesman_id) AND EMP.emp_id = ANY(salerec.salesman_id));
				END IF;
			END LOOP;
		END LOOP;
		
	ELSIF (iflag = 2)	--sales
	THEN
		SELECT salesman_id, sale_date::date AS sale_date, sale_cust_id, bill_refno INTO salerec
			FROM public.sales
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true;
		
		FOR schemerec IN
	    	SELECT * FROM public.salesman_schemes
				WHERE (salesman_id = null OR salesman_id && salerec.salesman_id) AND
					  (salerec.sale_date BETWEEN start_date AND end_date) AND active_status = true
		LOOP
			FOR schitemrec IN
				SELECT SCHITEM.group_no AS scheme_group, SD.item_id, SD.unit_id,
				SUM(SD.item_qty) AS sale_qty
					FROM public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						INNER JOIN public.salesman_scheme_items SCHITEM ON SCHITEM.scheme_id = schemerec.scheme_id
					WHERE
						SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.order_det_id = 0 AND SD.status = true AND
						CASE WHEN (schemerec.scheme_type = 'Brand') THEN ITEM.item_category = SCHITEM.item_id
							 WHEN (schemerec.scheme_type = 'Group') THEN ITEM.item_group_id = SCHITEM.item_id
						 	 WHEN (schemerec.scheme_type = 'Section') THEN ITEM.item_section = SCHITEM.item_id
						 	 WHEN (schemerec.scheme_type = 'Item') THEN SD.item_id = SCHITEM.item_id AND SD.unit_id = SCHITEM.unit_id
						 	 WHEN (schemerec.scheme_type = 'Manual Group') THEN SD.item_id = SCHITEM.item_id AND SD.unit_id = SCHITEM.unit_id
						END
					GROUP BY SCHITEM.group_no, SD.item_id, SD.unit_id
			LOOP
				IF (schitemrec.sale_qty > 0)
				THEN
					INSERT INTO public.salesman_commision(
						acc_year, voucher_no, voucher_type, customer_id, sale_refno, sale_date, scheme_id,
						salesman_id, item_id, unit_id, sale_qty, commision, status, group_no)
						(SELECT iacc_year, ivoucher_no, ivoucher_type, salerec.sale_cust_id, salerec.bill_refno,
					 		salerec.sale_date, schemerec.scheme_id, EMP.emp_id, schitemrec.item_id, schitemrec.unit_id,
							(schitemrec.sale_qty / CASE WHEN salerec.salesman_id[CASE WHEN array_position(salerec.salesman_id, EMP.emp_id) = 1 THEN 2 ELSE 1 END] = ANY(schemerec.salesman_id) THEN array_length(salerec.salesman_id, 1) ELSE 1 END)::DECIMAL(15, 2),
					 		null, true, schitemrec.scheme_group
					 		FROM public.employee_master EMP
							WHERE EMP.emp_id = ANY(schemerec.salesman_id) AND EMP.emp_id = ANY(salerec.salesman_id));
				END IF;
			END LOOP;
		END LOOP;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fchange_selling;
CREATE OR REPLACE FUNCTION public.fchange_selling(IN iflag integer,IN iitem_id integer DEFAULT NULL::integer,IN iunit_id integer DEFAULT  NULL::integer,IN iregional boolean DEFAULT  NULL::boolean,IN ieancode character varying DEFAULT  NULL::character varying,IN ipricexml character varying DEFAULT  NULL::character varying,IN iuser_id integer DEFAULT  NULL::integer,IN iacc_year character varying DEFAULT  NULL::character varying)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
			PD.sales_pricec, PD.min_price, PD.max_price, RATE.profit_type, RATE.roundoff,			
			CASE WHEN iregional = true THEN ITEM.item_ename ELSE ITEM.item_tname END AS item_name,
			RATE.unit_slno, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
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
			RATE.max_price, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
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
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PRODUCT.item_id, PRODUCT.unit_id, UNIT.unit_desc, ITEM.batch_config, RATE.profit_type,
			RATE.roundoff, RATE.sales_pricea, RATE.min_price, PUR.sales_profita,
			((PUR.max_price * BOM.bom_qty) / PRODUCT.output_qty)::DECIMAL(15,2) AS max_price,
			((SUM(RAWUNIT.cost_price * RAW.bom_qty) / PRODUCT.output_qty) + PRODUCT.packing_cost + PRODUCT.other_charge)::DECIMAL(15,2) AS cost_price
		FROM
			public.purchase_details PUR
			INNER JOIN public.item_product_boms BOM ON BOM.bom_item_id = PUR.item_id AND BOM.bom_unit_id = PUR.unit_id
			INNER JOIN public.item_products PRODUCT ON PRODUCT.product_id = BOM.product_id
			INNER JOIN public.item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			 
			INNER JOIN item_product_boms RAW ON RAW.product_id = BOM.product_id
			INNER JOIN item_unit_rates RAWUNIT ON RAWUNIT.item_id = RAW.bom_item_id AND RAWUNIT.unit_id = RAW.bom_unit_id AND RAW.product_id = BOM.product_id
		WHERE
			PRODUCT.is_active = true AND PUR.acc_year = iacc_year AND PUR.voucher_no = iitem_id AND PUR.status = true
		GROUP BY
			PRODUCT.item_id, PRODUCT.unit_id, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PRODUCT.output_qty,
			BOM.bom_item_id, BOM.bom_qty, PRODUCT.packing_cost, PRODUCT.other_charge,
			RATE.sales_pricea, RATE.min_price, RATE.max_price, RATE.profit_type, RATE.roundoff, 
			PRODUCT.product_id, PUR.max_price, PUR.sales_profita, ITEM.batch_config,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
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
				SET sales_pricea = CASE WHEN profit_type = 'By %' THEN (floor(((cost_price + ((cost_price * sales_profita)/100)) + roundoff / 2) / roundoff) * roundoff)::DECIMAL(15,2)
									    WHEN profit_type = 'By Rs' THEN (cost_price + sales_profita)
										ELSE sales_pricea END,
					sales_priceb = CASE WHEN profit_type = 'By %' THEN (floor(((cost_price + ((cost_price * sales_profitb)/100)) + roundoff / 2) / roundoff) * roundoff)::DECIMAL(15,2)
									    WHEN profit_type = 'By Rs' THEN (cost_price + sales_profitb)
										ELSE sales_priceb END,
					sales_pricec = CASE WHEN profit_type = 'By %' THEN (floor(((cost_price + ((cost_price * sales_profitc)/100)) + roundoff / 2) / roundoff) * roundoff)::DECIMAL(15,2)
									    WHEN profit_type = 'By Rs' THEN (cost_price + sales_profitc)
										ELSE sales_pricec END,
					sales_priced = CASE WHEN profit_type = 'By %' THEN (floor(((cost_price + ((cost_price * sales_profitd)/100)) + roundoff / 2) / roundoff) * roundoff)::DECIMAL(15,2)
									    WHEN profit_type = 'By Rs' THEN (cost_price + sales_profitd)
										ELSE sales_priced END
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
				
			UPDATE public.master_qtywise_rates
				SET sales_price = CASE WHEN IUR.profit_type = 'By %' THEN (floor(((IUR.cost_price + ((IUR.cost_price * profit_rate)/100)) + roundoff / 2) / roundoff) * roundoff)::DECIMAL(15,2)
									    WHEN IUR.profit_type = 'By Rs' THEN (IUR.cost_price + profit_rate)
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
CREATE OR REPLACE FUNCTION public.fbillwise_receipt(IN iflag integer,IN iacc_year character DEFAULT NULL::bpchar,IN icompany_id integer DEFAULT  NULL::integer,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN ivoucher_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN ibill_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN ivoucher_refno character varying DEFAULT  NULL::character varying,IN iuser_refno character varying DEFAULT  NULL::character varying,IN iemployee_id character varying DEFAULT  NULL::character varying,IN iledger_code bigint DEFAULT  NULL::bigint,IN ivoucher_amount numeric DEFAULT  NULL::numeric,IN iadvance_amount numeric DEFAULT  NULL::numeric,IN ipayment_mode character varying DEFAULT  NULL::character varying,IN iopp_ledger_code bigint DEFAULT  NULL::bigint,IN ibank_commision numeric DEFAULT  NULL::numeric,IN icheque_no character varying DEFAULT  NULL::character varying,IN icheque_date date DEFAULT  NULL::date,IN iremarks character varying DEFAULT  NULL::character varying,IN invoice_xml character varying DEFAULT  NULL::character varying,IN ivoucher_xml character varying DEFAULT  NULL::character varying,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN iregional boolean DEFAULT  NULL::boolean,IN isession_id bigint DEFAULT  NULL::bigint,IN ilog_remarks character varying DEFAULT  NULL::character varying,IN itds_amount numeric DEFAULT  NULL::numeric,IN iweb_rctid bigint DEFAULT  NULL::bigint,IN iadjust_mode character varying DEFAULT  NULL::character varying)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
		/*SELECT
			INV.company_id, COMP.comp_short, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			(current_date - INV.bill_date) AS days, INV.receipt, INV.discount, SAL.sale_profit,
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
				LEFT JOIN public.sales SAL ON SAL.acc_year = iacc_year AND SAL.voucher_no = INV.origin_voucher
			WHERE
				INV.balance != 0 OR INV.cheque_amount != 0
			ORDER BY
				INV.balance < 0 DESC, INV.bill_date, INV.origin_voucher;*/
				
		SELECT
			INV.company_id, COMP.comp_short, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			(current_date - INV.bill_date) AS days, INV.receipt, INV.discount, SAL.sale_profit,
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
				LEFT JOIN public.sales SAL ON SAL.acc_year = iacc_year AND SAL.voucher_no = INV.origin_voucher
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
		
		--complete web receipts
		UPDATE public.web_receipts SET status = false, user_id = iuser_id, user_date = ivoucher_date  WHERE receipt_id = iweb_rctid;
		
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
			user_id, status, employee_id, voucher_code, tds_amount, adjust_mode)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iuser_refno, ipayment_mode,
					ivoucher_amount, iadvance_amount, iledger_code, iopp_ledger_code, ibank_commision,
					icheque_no, icheque_date, iremarks, iuser_id, true, string_to_array(iemployee_id, ',')::int[],
					2, itds_amount, iadjust_mode);
					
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
						icheque_no, (ivoucher_amount-coalesce(itds_amount,0)), icheque_date, 'Received',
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
		
		SELECT SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND ledger_code = iledger_code;
		SELECT SUM(CASE WHEN voucher_crdr = 'Cr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code;
		IF (ivoucher_amount != iadvance_amount AND iregional is null) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;
								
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
		
	ELSIF (iflag = 15)	--web rct data
	THEN
		OPEN icursor FOR
		SELECT RCT.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(RCT.salesman_id)) AS salesman_name	
			FROM public.web_receipts RCT
			WHERE RCT.receipt_id = ivoucher_no AND RCT.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	--chk duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_code = 2 AND ledger_code = iledger_code AND voucher_date::date = ivoucher_date::date AND voucher_amount = ivoucher_amount AND voucher_no != ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;		
		
	END IF;
		
END;
$BODY$;
CREATE OR REPLACE FUNCTION public.fsales(IN iflag integer DEFAULT NULL::integer,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN iacc_year character DEFAULT  NULL::bpchar,IN icompany_id integer DEFAULT  NULL::integer,IN isale_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN isale_no integer DEFAULT  NULL::integer,IN isale_cust_id integer DEFAULT  NULL::integer,IN icust_name text DEFAULT  NULL::text,IN icust_address text DEFAULT  NULL::text,IN icust_place text DEFAULT  NULL::text,IN icust_phone character varying DEFAULT  NULL::character varying,IN icust_gstno character varying DEFAULT  NULL::character varying,IN iso_id bigint DEFAULT  NULL::bigint,IN iso_no bigint DEFAULT  NULL::bigint,IN iso_date date DEFAULT  NULL::date,IN isale_category integer DEFAULT  NULL::integer,IN iprice_level integer DEFAULT  NULL::integer,IN iuser_refno character varying DEFAULT  NULL::character varying,IN iuser_date date DEFAULT  NULL::date,IN ibill_refno character varying DEFAULT  NULL::character varying,IN iorder_type character varying DEFAULT  NULL::character varying,IN isale_type character varying DEFAULT  NULL::character varying,IN idue_days integer DEFAULT  NULL::integer,IN isalesman_id character varying DEFAULT  NULL::character varying,IN iloadman_id character varying DEFAULT  NULL::character varying,IN idriver_id character varying DEFAULT  NULL::character varying,IN isupervisor_id character varying DEFAULT  NULL::character varying,IN ibroker_id character varying DEFAULT  NULL::character varying,IN ivehicle_id character varying DEFAULT  NULL::character varying,IN ivehicle_no character varying DEFAULT  NULL::character varying,IN ivehicle_tripno integer DEFAULT  NULL::integer,IN ienable_loading boolean DEFAULT  NULL::boolean,IN ienable_unloading boolean DEFAULT  NULL::boolean,IN ienable_freight boolean DEFAULT  NULL::boolean,IN ienable_loyalty boolean DEFAULT  NULL::boolean,IN ienable_promotion boolean DEFAULT  NULL::boolean,IN ienable_commision boolean DEFAULT  NULL::boolean,IN iitems_count integer DEFAULT  NULL::integer,IN ibags_count numeric DEFAULT  NULL::numeric,IN igross_amt numeric DEFAULT  NULL::numeric,IN iitem_disc_amt numeric DEFAULT  NULL::numeric,IN iitem_sch_disc numeric DEFAULT  NULL::numeric,IN ibill_sch_disc numeric DEFAULT  NULL::numeric,IN iitem_tax_amt numeric DEFAULT  NULL::numeric,IN icess_amt numeric DEFAULT  NULL::numeric,IN iitem_cooly numeric DEFAULT  NULL::numeric,IN iitem_freight numeric DEFAULT  NULL::numeric,IN icash_disc_perc numeric DEFAULT  NULL::numeric,IN icash_disc_amt numeric DEFAULT  NULL::numeric,IN ifree_disc_amt numeric DEFAULT  NULL::numeric,IN ifreight_charge numeric DEFAULT  NULL::numeric,IN iloading_charge numeric DEFAULT  NULL::numeric,IN iother_charge numeric DEFAULT  NULL::numeric,IN iround_off numeric DEFAULT  NULL::numeric,IN ibill_amt numeric DEFAULT  NULL::numeric,IN icredit_amount numeric DEFAULT  NULL::numeric,IN isale_profit numeric DEFAULT  NULL::numeric,IN idisc_brands character varying DEFAULT  NULL::character varying,IN icash_amount numeric DEFAULT  NULL::numeric,IN ibank_amount numeric DEFAULT  NULL::numeric,IN ibank_account integer DEFAULT  NULL::integer,IN ibill_del boolean DEFAULT  NULL::boolean,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN iregional boolean DEFAULT  NULL::boolean,IN ivoucherxml character varying DEFAULT  NULL::character varying,IN isalesxml character varying DEFAULT  NULL::character varying,IN itenderxml character varying DEFAULT  NULL::character varying,IN irrnxml character varying DEFAULT  NULL::character varying,IN iinclusive_tax boolean DEFAULT  NULL::boolean,IN iremarks character varying DEFAULT  NULL::character varying,IN isurcharge_amt numeric DEFAULT  NULL::numeric,IN isession_id bigint DEFAULT  NULL::bigint,IN itender_amt numeric DEFAULT  NULL::numeric,IN irefund_amt numeric DEFAULT  NULL::numeric,IN itcs_perc numeric DEFAULT  NULL::numeric,IN itcs_amt numeric DEFAULT  NULL::numeric,IN itotal_weight numeric DEFAULT  NULL::numeric,IN igst_type character varying DEFAULT  NULL::character varying,IN istate_code character varying DEFAULT  NULL::character varying,IN ipacked_by character varying DEFAULT  NULL::character varying,IN iedit_remarks character varying DEFAULT  NULL::character varying,IN iewb_detail character varying DEFAULT  NULL::character varying,IN idoc_type character varying DEFAULT  NULL::character varying,IN itmpcredit_detail character varying DEFAULT  NULL::character varying,IN iagent_id integer DEFAULT  NULL::integer,IN iagent_comm_amt numeric DEFAULT  NULL::numeric)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM public.users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'dd-MM-yy'), '/') END),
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
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric;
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
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year AND company_id = icompany_id AND
							    	  CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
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
					 	salesman_id, remarks, status, price_level, service_item, selling_wot)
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
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric);
								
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
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 5, ivoucher_no, icompany_id, isale_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						ibill_refno, isale_date, isale_date, ibill_refno, 'N',
						((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric,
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
						(xpath('//service_item/text()', ixml))[1]::text, true);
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
			GDN.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, SD.price_level, ITEM.item_code,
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
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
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
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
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
			IUR.cost_price, SOD.*, 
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

DROP FUNCTION public.fbillwise_payment;
CREATE OR REPLACE FUNCTION public.fbillwise_payment(IN iflag integer,IN iacc_year character DEFAULT NULL::bpchar,IN icompany_id integer DEFAULT  NULL::integer,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN ivoucher_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN ivoucher_refno character varying DEFAULT  NULL::character varying,IN iuser_refno character varying DEFAULT  NULL::character varying,IN iemployee_id character varying DEFAULT  NULL::character varying,IN iledger_code bigint DEFAULT  NULL::bigint,IN ivoucher_amount numeric DEFAULT  NULL::numeric,IN iadvance_amount numeric DEFAULT  NULL::numeric,IN ipayment_mode character varying DEFAULT  NULL::character varying,IN iopp_ledger_code bigint DEFAULT  NULL::bigint,IN ibank_commision numeric DEFAULT  NULL::numeric,IN icheque_no character varying DEFAULT  NULL::character varying,IN icheque_date date DEFAULT  NULL::date,IN icheque_printname character varying DEFAULT  NULL::character varying,IN icheque_accpayable boolean DEFAULT  NULL::boolean,IN iremarks character varying DEFAULT  NULL::character varying,IN invoicexml character varying DEFAULT  NULL::character varying,IN ivoucherxml character varying DEFAULT  NULL::character varying,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN iregional boolean DEFAULT  NULL::boolean,IN isession_id bigint DEFAULT  NULL::bigint,IN ilog_remarks character varying DEFAULT  NULL::character varying,IN itds_amount numeric DEFAULT  NULL::numeric,IN iadjust_mode character varying DEFAULT  NULL::character varying)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
					SUM(CASE WHEN ACC.trans_type = 'R' THEN (-ACC.payable-ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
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
			remarks, user_id, status, employee_id, cheque_printname, cheque_accpayable, voucher_code, tds_amount, adjust_mode)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iuser_refno, ipayment_mode,
					ivoucher_amount, iadvance_amount, iledger_code, iopp_ledger_code, ibank_commision,
					icheque_no, icheque_date, iremarks, iuser_id, true, string_to_array(iemployee_id, ',')::int[],
				    icheque_printname, icheque_accpayable, 1, itds_amount, iadjust_mode);
					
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
		
		SELECT SUM(CASE WHEN trans_type = 'R' THEN (-payable-volume_disc) ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id;
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id;
		IF (ivoucher_amount != iadvance_amount) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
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
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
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

DROP FUNCTION public.fstock_transfer;
CREATE OR REPLACE FUNCTION public.fstock_transfer(IN iflag integer,IN iacc_year character varying DEFAULT NULL::character varying,IN icompany_id integer DEFAULT  NULL::integer,IN ivoucher_code integer DEFAULT  NULL::integer,IN itransfer_no character varying DEFAULT  NULL::character varying,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN itransfer_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN iitems_count integer DEFAULT  NULL::integer,IN ibags_count numeric DEFAULT  NULL::numeric,IN itotal_weight numeric DEFAULT  NULL::numeric,IN itotal_value numeric DEFAULT  NULL::numeric,IN ienable_loading boolean DEFAULT  NULL::boolean,IN iload_loadmanid character varying DEFAULT  NULL::character varying,IN iload_driverid character varying DEFAULT  NULL::character varying,IN iload_vehicleid character varying DEFAULT  NULL::character varying,IN iload_supervisorid character varying DEFAULT  NULL::character varying,IN iloading_charge numeric DEFAULT  NULL::numeric,IN iunload_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN ienable_unloading boolean DEFAULT  NULL::boolean,IN iunload_loadmanid character varying DEFAULT  NULL::character varying,IN iunload_supervisorid character varying DEFAULT  NULL::character varying,IN iunloading_charge numeric DEFAULT  NULL::numeric,IN iregional boolean DEFAULT  NULL::boolean,IN iremarks text DEFAULT  NULL::text,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN idetailxml character varying DEFAULT  NULL::character varying,IN iledger_code integer DEFAULT  NULL::integer)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT coalesce(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code);
			itransfer_no = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = ivoucher_code), '/', voucherslno);
			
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
							FROM stocks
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
		INSERT INTO public.stocks(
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
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);		
				
		/*INSERT INTO public.stocks(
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
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);*/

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
				stock_transfer ST
			WHERE
				ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 5)	--transfer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ST.item_eancode, ST.item_id, ST.unit_id, ST.item_weight, ST.from_godown, ST.to_godown,
			SUM(ST.item_qty) AS item_qty, ST.curr_stock, ST.max_price, ST.cooly, ST.cooly_amt,
			ITEM.batch_config,  UNIT.unit_desc, ITEM.allow_negative_stock, FGDN.ledger_ename AS fgodown_name,
			TGDN.ledger_ename AS tgodown_name, ST.cost_price, ST.sales_price
			FROM
				stock_transfer_details ST
				INNER JOIN item_master ITEM ON ITEM.item_id = ST.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = ST.unit_id
				INNER JOIN acc_ledgers FGDN ON FGDN.ledger_code = ST.from_godown
				INNER JOIN acc_ledgers TGDN ON TGDN.ledger_code = ST.to_godown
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
				stock_transfer_details STD
				INNER JOIN godowns GDN ON GDN.godown_id = STD.from_godown
				INNER JOIN units UNIT ON UNIT.unit_id = STD.unit_id
				INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = STD.stock_id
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
		UPDATE stocks
			SET stock = (stock - DLVRY.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;

		UPDATE stock_transfer_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE stock_transfer SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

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
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)		--select ledger detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ledger_tname ELSE ledger_ename END AS ledger_name,
			CASE WHEN iregional = true THEN ledger_tadd1 ELSE ledger_eadd1 END AS ledger_address,
			CASE WHEN iregional = true THEN ledger_tadd2 ELSE ledger_eadd2 END AS ledger_place
			FROM acc_ledgers
			WHERE ledger_code = icompany_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fusersettings;
CREATE OR REPLACE FUNCTION public.fusersettings(IN iflag integer,IN iuser_id integer DEFAULT NULL::integer,IN iuser_name character varying DEFAULT  NULL::character varying,IN iuser_password character varying DEFAULT  NULL::character varying,IN iinvoice_prefix character varying DEFAULT  NULL::character varying,IN iuser_type character varying DEFAULT  NULL::character varying,IN iedit_date boolean DEFAULT  NULL::boolean,IN iedit_entry boolean DEFAULT  NULL::boolean,IN iedit_rate boolean DEFAULT  NULL::boolean,IN iuser_status boolean DEFAULT  NULL::boolean,IN imodulexml character varying DEFAULT  NULL::character varying,IN ineed_session boolean DEFAULT  NULL::boolean,IN isession_user integer DEFAULT  NULL::integer)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
		SELECT level_id, level_name, level_uname, case when level_status = true then 'Y' else 'N' end AS level_status FROM public.price_levels ORDER BY level_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 20)	--update price levels
	THEN
		FOREACH ixml in array xpath('//LEVELDATA', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE public.price_levels
				SET level_name = (xpath('//level_name/text()', ixml))[1]::text,
					level_uname = (xpath('//level_uname/text()', ixml))[1]::text,
					level_status = CASE WHEN (xpath('//level_status/text()', ixml))[1]::text = 'Y' THEN true ELSE false END
				WHERE level_id = ((xpath('//level_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

DROP FUNCTION public.fprint;
CREATE OR REPLACE FUNCTION public.fprint(IN iflag integer DEFAULT NULL::integer,IN istyleid integer DEFAULT  NULL::integer,IN ivouchercode integer DEFAULT  NULL::integer,IN ivoucherno integer DEFAULT  NULL::integer,IN icopies integer DEFAULT  NULL::integer,IN iuser_id integer DEFAULT  NULL::integer,IN iaccyear character varying DEFAULT  NULL::character varying)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE chitno  INTEGER;
DECLARE saledate DATE;

BEGIN
	IF (iflag = 1) --update print count
	THEN
		IF (ivouchercode = 5) --Sales Bill
		THEN
			UPDATE public.sales SET print_count[1] = print_count[1] + icopies WHERE acc_year = iaccyear AND voucher_no = ivoucherno;
		ELSIF (ivouchercode = 2000) --Sales Delivery Chit
		THEN
			UPDATE public.sales SET print_count[2] = print_count[2] + icopies WHERE acc_year = iaccyear AND voucher_no = ivoucherno;
		ELSIF (ivouchercode = 12) --Sales Order
		THEN
			UPDATE public.sales_orders SET print_count = print_count + icopies WHERE acc_year = iaccyear AND voucher_no = ivoucherno;
		ELSIF (ivouchercode = 2001) --Godown Delivery Chit
		THEN			
			UPDATE public.sales SET del_chit_no = istyleid, del_taken = true, print_count[3] = print_count[3] + icopies WHERE acc_year = iaccyear AND voucher_no = ivoucherno;
		ELSIF (ivouchercode = 12) --Sales Order
		THEN
			UPDATE public.sales_orders SET print_count = print_count + icopies WHERE acc_year = iaccyear AND voucher_no = ivoucherno;
		END IF;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		

	ELSIF (iflag = 3) --select print style
	THEN				
		IF (ivouchercode = 5) --sales
		THEN
			OPEN icursor FOR
			SELECT PSTYLE.*, 'Y' AS print_flag, 'Bill' AS title, COMP.bill_greeting, '' AS chitno,
					CASE WHEN (SAL.sale_type = 'Credit' AND SAL.so_id = 0 AND print_count[1] = 0) THEN INV.invoice_crprint_copies ELSE INV.invoice_print_copies END AS copies
				FROM public.sales SAL
					 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
					 INNER JOIN public.sales_categories INV ON INV.category_id = SAL.sale_category
					 INNER JOIN public.print_styles PSTYLE ON PSTYLE.style_id = (CASE WHEN istyleid != 0 THEN istyleid WHEN (SAL.sale_type = 'Cash' AND INV.invoice_print_style != 0) THEN INV.invoice_print_style ELSE INV.print_style[SAL.price_level] END)
				WHERE SAL.acc_year = iaccyear AND SAL.voucher_no = ivoucherno;
				
		ELSIF (ivouchercode = 2001) --godown delivery chit
		THEN
			SELECT count(*) INTO icopies
				FROM public.sale_details SD
					 INNER JOIN public.sales SAL ON SAL.sale_id = SD.sale_id
				 	 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
				WHERE SAL.acc_year = iaccyear AND SAL.voucher_no = ivoucherno AND GDN.del_sheet = true
				GROUP BY SAL.del_chit_no;
				
			/*SELECT count(*) INTO icopies
				FROM sale_details SD
					 INNER JOIN sales SAL ON SAL.sale_id = SD.sale_id
				 	 INNER JOIN godowns GDN ON GDN.godown_id = SD.godown_id
					 INNER JOIN item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
				WHERE SAL.acc_year = iaccyear AND SAL.voucher_no = ivoucherno AND GDN.del_sheet = true AND IUR.big_unit = true
				GROUP BY SAL.del_chit_no;*/

			IF (icopies > 0)
			THEN
				SELECT sale_date::date, del_chit_no INTO saledate, chitno
					FROM public.sales
					WHERE acc_year = iaccyear AND voucher_no = ivoucherno AND status = true;
				IF (chitno = 0) THEN
					chitno := (SELECT COALESCE(max(del_chit_no),0)+1 FROM sales WHERE acc_year = iaccyear AND sale_date::date = saledate AND status = true);
				END IF;
			END IF;
			
			OPEN icursor FOR
			SELECT CASE WHEN icopies > 0 THEN 'Y' ELSE 'N' END AS print_flag,
				   VTYPE.voucher_desc AS title, PSTYLE.*, 1 AS copies, chitno, '' AS bill_greeting
				FROM public.acc_voucher_types VTYPE
					 INNER JOIN public.print_styles PSTYLE ON PSTYLE.style_id = (CASE WHEN istyleid != 0 THEN istyleid ELSE VTYPE.print_style END)
				WHERE VTYPE.voucher_id = ivouchercode AND VTYPE.print_flag = 'Y';
		ELSE
			OPEN icursor FOR
			SELECT AVT.print_flag, PSTYLE.*, AVT.voucher_desc AS title, 1 AS copies, '' AS chitno, '' AS bill_greeting
				FROM public.acc_voucher_types AVT
					 INNER JOIN public.print_styles PSTYLE ON PSTYLE.style_id = (CASE WHEN istyleid != 0 THEN istyleid ELSE AVT.print_style END)
				WHERE AVT.voucher_id = ivouchercode AND AVT.print_flag = 'Y';
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select Report Details
	THEN
		OPEN icursor FOR
		SELECT print_xml, print_method FROM grid_details WHERE grid_id = istyleid;
		RETURN NEXT icursor;

	ELSIF (iflag = 5)	--export
	THEN
		OPEN icursor FOR
		SELECT GRID.*, (SELECT count(*) FROM grid_columns WHERE grid_id = GRID.grid_id AND column_visibility = true) AS visible_count
			FROM grid_details GRID
			WHERE grid_id = istyleid;
		RETURN NEXT icursor;

	ELSIF (iflag = 6)	--export column detail
	THEN
		OPEN icursor FOR
		SELECT * FROM grid_columns WHERE grid_id = istyleid ORDER BY column_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--styles list
	THEN
		OPEN icursor FOR
		SELECT style_id, style_name FROM print_styles WHERE voucher_code = ivouchercode AND status = true ORDER BY style_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;
DROP FUNCTION public.fgstr_report;
CREATE OR REPLACE FUNCTION public.fgstr_report(IN iflag integer DEFAULT NULL::integer,IN iacc_year character varying DEFAULT  NULL::character varying,IN icompany_id integer DEFAULT  NULL::integer,IN ifrom_date date DEFAULT  NULL::date,IN ito_date date DEFAULT  NULL::date,IN iuser_id integer DEFAULT  NULL::integer,IN igstn_no character varying DEFAULT  NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100
    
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
												SELECT SALITEM.item_tax_perc, json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'camt', SUM(SALITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SALITEM.sgst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2)) AS item_det
													FROM (SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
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
						SELECT json_build_object('sply_ty', CASE WHEN COMP.state_code = SAL.state_code THEN 'INTRA' ELSE 'INTER' END, 'rt', SD.item_tax_perc, 'typ', 'OE', 'pos', SAL.state_code, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)) AS json_obj
							FROM sales SAL
						 		 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id	
						 		 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
						 		 INNER JOIN LATERAL (
									SELECT DISTINCT item_slno, voucher_no, item_gross_amt, item_tax_perc, cgst_amt, sgst_amt, igst_amt, cess_amt
										FROM sale_details
										WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND status = true AND item_tax_perc != 0
						 		 ) SD ON SD.voucher_no = SAL.voucher_no
							WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.gst_type != 'Regular' AND ((COMP.state_code != SAL.state_code AND SAL.bill_amt <= 250000) OR (COMP.state_code = SAL.state_code))
							GROUP BY SD.item_tax_perc, SAL.state_code, COMP.state_code)SAL),
			'b2cl', (
				SELECT json_agg(json_build_object('pos', SAL.state_code, 'inv', SAL.sub_task))
					FROM (
						SELECT SAL.state_code, json_agg(json_build_object('inum', SAL.bill_refno, 'idt', to_char(SAL.sale_date, 'dd-MM-yyyy'), 'val', SAL.bill_amt, 'itms', SD.inv_items)) AS sub_task
							FROM sales SAL
				 				 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('num', (SALDET.item_tax_perc*100)+1, 'itm_det', SALDET.item_det)) AS inv_items
					 					FROM (
											SELECT SALITEM.item_tax_perc, json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'iamt', SUM(SALITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2)) AS item_det
												FROM (
													SELECT item_slno, item_tax_perc, item_gross_amt, igst_amt, cess_amt
									  					FROM sale_details
					 									WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND item_tax_perc != 0) SALITEM
												GROUP BY SALITEM.item_tax_perc) SALDET
				 				  ) SD ON true
					WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND COMP.state_code != SAL.state_code AND SAL.bill_amt > 250000 AND SAL.gst_type != 'Regular' AND SAL.status = true		
					GROUP BY SAL.state_code
					ORDER BY SAL.state_code) SAL),
			'cdnr', (
				SELECT json_agg(json_build_object('ctin', SR.gst_no, 'nt', SR.sub_task))
					FROM (
						SELECT CUST.gst_no, json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'pos', SR.state_code, 'rchrg', 'N', 'itms', SRD.inv_items, 'inv_type', 'R')) AS sub_task
							FROM sales_return SR
				 				 INNER JOIN customers CUST ON CUST.cust_id = SR.sr_cust_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 					FROM (
											SELECT SRITEM.item_tax_perc, json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'camt', SUM(SRITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SRITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2)) AS item_det
												FROM (
													SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
									  					FROM sale_return_details
					 									WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 					GROUP BY SRITEM.item_tax_perc) SRDET
				 				  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type = 'Regular' AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true					
					GROUP BY CUST.gst_no
					ORDER BY CUST.gst_no) SR),
			'cdnur', (
				SELECT json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'typ', 'B2CL', 'itms', SRD.inv_items, 'pos', SR.state_code)) AS sub_task
					FROM sales_return SR
				 		 INNER JOIN companys COMP ON COMP.comp_id = SR.company_id
				 		 INNER JOIN LATERAL (
					 		SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 			FROM (
									SELECT SRITEM.item_tax_perc, json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2)) AS item_det
										FROM (
											SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
									  			FROM sale_return_details
					 							WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 				GROUP BY SRITEM.item_tax_perc) SRDET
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
									FROM sale_details SD
							 			INNER JOIN sales SAL ON SAL.voucher_no = SD.voucher_no
										INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
							 			INNER JOIN units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SD.item_tax_perc > 0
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

DROP FUNCTION public.ffinancial_entry;
CREATE OR REPLACE FUNCTION public.ffinancial_entry(IN iflag integer,IN iacc_year character varying DEFAULT NULL::character varying,IN icompany_id integer DEFAULT  NULL::integer,IN ivoucher_code integer DEFAULT  NULL::integer,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN ivoucher_date timestamp without time zone DEFAULT  NULL::date,IN ivoucher_refno character varying DEFAULT  NULL::character varying,IN iuser_refno character varying DEFAULT  NULL::character varying,IN ivoucher_amount numeric DEFAULT  NULL::numeric,IN iledger_code bigint DEFAULT  NULL::bigint,IN iopp_ledger_code bigint DEFAULT  NULL::bigint,IN ipayment_mode character varying DEFAULT  NULL::character varying,IN ibank_refno character varying DEFAULT  NULL::character varying,IN icheque_no character varying DEFAULT  NULL::character varying,IN icheque_date date DEFAULT  NULL::date,IN iparty_bank character varying DEFAULT  NULL::character varying,IN iparty_accno character varying DEFAULT  NULL::character varying,IN iparty_bankifsc character varying DEFAULT  NULL::character varying,IN iremarks character varying DEFAULT  NULL::character varying,IN invoicexml character varying DEFAULT  NULL::character varying,IN ivoucherxml character varying DEFAULT  NULL::character varying,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN iregional boolean DEFAULT  NULL::boolean,IN isession_id bigint DEFAULT  NULL::bigint)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE voucherslno BIGINT;
DECLARE ixml        XML;
DECLARE vouchercrdr CHARACTER VARYING;
DECLARE slno_method CHARACTER VARYING;
DECLARE itraflag    CHARACTER(1);
DECLARE ibillpen    NUMERIC;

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
					  
			ivoucher_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '-', voucherslno);
	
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
			SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ibillpen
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
		SELECT CASE WHEN iregional = true THEN ALS.ledger_tname ELSE ALS.ledger_ename END AS ledger_name,
			   ALS.bill_balance, AG.group_type,
			   SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE -AV.amount END) AS balance
			FROM
				public.acc_ledgers ALS
				INNER JOIN public.acc_groups AG ON AG.group_id = ALS.acc_group
				LEFT JOIN public.acc_vouchers AV ON AV.acc_year = iacc_year AND AV.ledger_code = ALS.ledger_code AND AV.company_id = icompany_id AND AV.bill_date <= ivoucher_date
			WHERE ALS.ledger_code = iledger_code
			GROUP BY ALS.ledger_tname, ALS.ledger_ename, ALS.bill_balance, AG.group_type;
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
					SUM(CASE WHEN ACC.trans_type = ivoucher_refno THEN -(ACC.payable+ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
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

DROP FUNCTION public.fsplit_stock;
CREATE OR REPLACE FUNCTION public.fsplit_stock(IN iflag integer DEFAULT NULL::integer,IN ivoucher_no bigint DEFAULT  NULL::bigint,IN iacc_year character varying DEFAULT  NULL::character varying,IN icompany_id integer DEFAULT  NULL::integer,IN isplit_refno character varying DEFAULT  NULL::character varying,IN isplit_date timestamp without time zone DEFAULT  NULL::timestamp without time zone,IN igodown_id integer DEFAULT  NULL::integer,IN iitem_id integer DEFAULT  NULL::integer,IN ifrom_unit integer DEFAULT  NULL::integer,IN ito_unit integer DEFAULT  NULL::integer,IN isplit_qty numeric DEFAULT  NULL::numeric,IN ioutput_qty numeric DEFAULT  NULL::numeric,IN iconversion_factor numeric DEFAULT  NULL::numeric,IN iuser_id integer DEFAULT  NULL::integer,IN icounter character varying DEFAULT  NULL::character varying,IN iregional boolean DEFAULT  NULL::boolean)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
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
				FROM (SELECT stock_id, SUM(split_qty) AS item_qty FROM public.split_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
				 	ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, isplit_refno,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -SD.split_qty, STK.cost_price, STK.cost_price,
			 		STK.pur_price_wot, STK.batch_no
			 		FROM public.split_stock SD
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SD.stock_id
			 		WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no);
					
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
				(SELECT 
			 		ivoucher_no, iacc_year, isplit_date, icompany_id, SPLT.split_id, isplit_refno,
			 		null, SPLT.godown_id, SPLT.item_id, SPLT.to_unit, (SPLT.split_qty*SPLT.conversion_factor), (SPLT.cost_price/SPLT.conversion_factor)::DECIMAL(15,2),
			 		0, 0, 0, SPLT.max_price, 0, 0, STK.batch_date, STK.batch_no, STK.serial_no, STK.expiry_date, null
			 		FROM public.split_stock SPLT
				 		 LEFT JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SPLT.stock_id
					WHERE SPLT.acc_year = iacc_year AND SPLT.voucher_no = ivoucher_no);

			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, 
			 		isplit_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM public.split_stock STD
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = STD.split_id AND STK.voucher_no = STD.voucher_no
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

DROP FUNCTION public.fweb_orders;
CREATE OR REPLACE FUNCTION public.fweb_orders(IN iflag integer,IN iacc_year character varying DEFAULT NULL::character varying,IN iorder_id bigint DEFAULT  NULL::bigint,IN iorder_xml text DEFAULT  NULL::text,IN idevice_id text DEFAULT  NULL::text,IN iregional boolean DEFAULT  NULL::boolean)
    RETURNS SETOF refcursor
    LANGUAGE 'plpgsql'
    VOLATILE
    PARALLEL UNSAFE
    COST 100    ROWS 1000 
    
AS $BODY$

DECLARE icursor    REFCURSOR DEFAULT 'cursor';
DECLARE orderXML   XML;
DECLARE detailXML  XML;

DECLARE voucherxml TEXT;
DECLARE chqstatus  TEXT;
DECLARE oppledger  INTEGER;
DECLARE receipt    NUMERIC;
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE;
DECLARE temprow    RECORD;

BEGIN
	IF (iflag = 1)
	THEN
		FOREACH orderXML in array xpath('//OrderList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.web_orders(
				order_date, received_date, customer_id, salesman_id, order_type, bill_type, items_count,
				del_items_count, bags_count, gross_amount, disc_perc, disc_amount, net_amount, remarks,
				status, completed, canceled, company_id)
				VALUES (((xpath('//order_date/text()', orderXML))[1]::text)::timestamp without time zone, NOW(),
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						string_to_array(((xpath('//salesman_id/text()', orderXML))[1]::text)::text,',')::int[],
						(xpath('//order_type/text()', orderXML))[1]::text, null, ((xpath('//items_count/text()', orderXML))[1]::text)::integer, 0,
						((xpath('//bags_count/text()', orderXML))[1]::text)::numeric,
						((xpath('//gross_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//disc_perc/text()', orderXML))[1]::text)::numeric,
						((xpath('//disc_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//total_amount/text()', orderXML))[1]::text)::numeric,
						(xpath('//remarks/text()', orderXML))[1], true, false, false,
					    ((xpath('//company_id/text()', orderXML))[1]::text)::integer) RETURNING order_id INTO iorder_id;
						
			FOREACH detailXML in array xpath('//OrderDetailList', orderXML) 
			LOOP
				INSERT INTO public.web_order_detail(
					order_id, item_id, unit_id, promo_flag, order_qty, order_price, max_price,
					disc_perc, disc_amount, net_amount, status, disc_qty)
					VALUES (iorder_id, ((xpath('//item_id/text()', detailXML))[1]::text)::integer,
							((xpath('//unit_id/text()', detailXML))[1]::text)::integer,
							(xpath('//promo_flag/text()', detailXML))[1],
							((xpath('//item_qty/text()', detailXML))[1]::text)::numeric,
							((xpath('//item_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//max_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//disc_perc/text()', detailXML))[1]::text)::numeric,
							((xpath('//disc_amount/text()', detailXML))[1]::text)::numeric,
							((xpath('//net_amount/text()', detailXML))[1]::text)::numeric, true,
						    ((xpath('//disc_qty/text()', detailXML))[1]::text)::numeric);
			END LOOP;
		END LOOP;
		
	OPEN icursor FOR
	SELECT 1;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2)	--cancel order
	THEN
		UPDATE web_order_detail SET canceled = true WHERE order_id = iorder_id;
		UPDATE web_orders SET canceled = true WHERE order_id = iorder_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--pending orders
	THEN
		OPEN icursor FOR
		SELECT
			WO.order_id, WO.order_date, WO.remarks,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			(SELECT CASE WHEN WO.salesman_id is null THEN '' ELSE array_to_string(array_agg(emp_name), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM
				web_orders WO
			     INNER JOIN customers CUST ON CUST.cust_id = WO.customer_id
			WHERE
				WO.status = true AND WO.completed = false AND WO.canceled = false AND WO.order_type != 'Checkin'
			ORDER BY
				WO.order_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)		--bind orders
	THEN
		OPEN icursor FOR
		SELECT ORD.order_id, CASE WHEN WO.item_comp_id is null THEN 1 ELSE WO.item_comp_id END AS item_comp_id
		FROM 
			web_orders ORD
			LEFT JOIN LATERAL (
				SELECT
					ITEM.item_comp_id, WO.order_id
				FROM
					web_orders WO
					INNER JOIN web_order_detail WOD ON WOD.order_id = WO.order_id				
					INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id				 
				WHERE
					WO.order_id = ANY(string_to_array(idevice_id, ',')::int[]) AND ITEM.item_comp_id > 0
				GROUP BY
					ITEM.item_comp_id, WO.order_id
				ORDER BY
					WO.order_id, ITEM.item_comp_id
			) WO ON WO.order_id = ORD.order_id
			WHERE
				ORD.order_id = ANY(string_to_array(idevice_id, ',')::int[]);
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5)	--save receipt
	THEN
		FOREACH orderXML in array xpath('//ReceiptList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			chqstatus := (CASE WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cheque') THEN 'false' ELSE 'true' END);
			oppledger := (CASE WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cheque') THEN 100002 
						       WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cash') THEN 100013
						  	   ELSE ((xpath('//bank_id/text()', orderXML))[1]::text)::integer END);
			receipt := ((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric;
			
			voucherxml := ('<VoucherXML>' ||
						  	'<VoucherList>' ||
								'<ledger_code>'		|| (xpath('//customer_id/text()', orderXML))[1] ||'</ledger_code>'||
								'<voucher_crdr>'	|| 'Cr' ||'</voucher_crdr>'||
								'<amount>'			|| receipt ||'</amount>'||
								'<opp_ledger_code>'	|| oppledger ||'</opp_ledger_code>'||
								'<status>'			|| chqstatus || '</status>'||
							'</VoucherList>'||
							'<VoucherList>' ||
								'<ledger_code>'		|| oppledger ||'</ledger_code>'||
								'<voucher_crdr>'	|| 'Dr' ||'</voucher_crdr>'||
								'<amount>'			|| receipt ||'</amount>'||
								'<opp_ledger_code>'	|| (xpath('//customer_id/text()', orderXML))[1] ||'</opp_ledger_code>'||
								'<status>'			|| chqstatus ||'</status>'||
							'</VoucherList>'||
						   '</VoucherXML>');
			
		PERFORM fbillwise_receipt(iflag:=3, iregional:=true,
								  iacc_year:=(SELECT year_name FROM fiscal_years ORDER BY year_id DESC LIMIT 1),
								  icompany_id:=((xpath('//company_id/text()', orderXML))[1]::text)::integer,
								  ivoucher_date:=((xpath('//bill_date/text()', orderXML))[1]::text)::timestamp without time zone,
								  ibill_date:=((xpath('//bill_date/text()', orderXML))[1]::text)::timestamp without time zone,
								  iemployee_id:=(xpath('//salesman_id/text()', orderXML))[1]::text,
								  iledger_code:=((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
								  ivoucher_amount:=((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric,
								  iadvance_amount:=((xpath('//advance_amount/text()', orderXML))[1]::text)::numeric,
								  ipayment_mode:=(xpath('//payment_mode/text()', orderXML))[1]::text,
								  iopp_ledger_code:=oppledger,
								  icheque_no:=(xpath('//cheque_no/text()', orderXML))[1]::text,
								  icheque_date:=((xpath('//cheque_date/text()', orderXML))[1]::text)::date,
								  iremarks:=(xpath('//remarks/text()', orderXML))[1]::text,
								  invoice_xml:=CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', orderXML)),' ')::text ||'</PaymentXML>'),
								  ivoucher_xml:=voucherxml,
								  iuser_id:=((xpath('//user_id/text()', orderXML))[1]::text)::integer,
								  icounter:=(xpath('//device_id/text()', orderXML))[1]::text,
								  itds_amount:=0.00);
		END LOOP;
		
	ELSIF (iflag = 6)	--insert web receipts
	THEN
		rcddate = current_timestamp;
		FOREACH orderXML in array xpath('//ReceiptList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.web_receipts(
				receipt_date, received_date, company_id, customer_id, bank_ledger, receipt_amount,
				advance_amount, payment_mode, cheque_no, cheque_date, remarks, salesman_id, status, bill_detail)
				VALUES (((xpath('//receipt_date/text()', orderXML))[1]::text)::timestamp without time zone,
						rcddate, ((xpath('//company_id/text()', orderXML))[1]::text)::integer,
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						((xpath('//bank_id/text()', orderXML))[1]::text)::integer,						
						((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//advance_amount/text()', orderXML))[1]::text)::numeric,
						(xpath('//payment_mode/text()', orderXML))[1]::text,
						(xpath('//cheque_no/text()', orderXML))[1]::text,
						((xpath('//cheque_date/text()', orderXML))[1]::text)::date,
						(xpath('//remarks/text()', orderXML))[1]::text,
						string_to_array((xpath('//salesman_id/text()', orderXML))[1]::text,',')::integer[], true,
						CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', orderXML)),' ')::text ||'</PaymentXML>'));
						--xpath('//InvoiceList', XMLPARSE(CONTENT orderXML))
		END LOOP;
		
	ELSIF (iflag = 7)	--amount detail
	THEN
		OPEN icursor FOR
		SELECT	
			sum(case when payment_mode = 'Cash' then receipt_amount else 0 end) as cash_amt, 
			sum(case when payment_mode = 'Cheque' then receipt_amount else 0 end) as cheque_amt, 
			sum(case when payment_mode = 'Cheque' then 1 else 0 end) as cheque_count,
			sum(case when payment_mode = 'Bank Transfer' then receipt_amount else 0 end) as bank_amt,
			sum(receipt_amount) as total_amt
		FROM public.web_receipts
		WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--receipt approval
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
        	SELECT * FROM web_receipts WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]) AND status = true
    	LOOP
			chqstatus := (CASE WHEN temprow.payment_mode = 'Cheque' THEN 'false' ELSE 'true' END);
			oppledger := (CASE WHEN temprow.payment_mode = 'Cheque' THEN 100002 
						       WHEN temprow.payment_mode = 'Cash' THEN 100013
						  ELSE temprow.bank_ledger END);			
			
			voucherxml := ('<VoucherXML>'||
						  	'<VoucherList>'||
								'<ledger_code>'||temprow.customer_id||'</ledger_code>'||
								'<voucher_crdr>'||'Cr'||'</voucher_crdr>'||
								'<amount>'||temprow.receipt_amount||'</amount>'||
								'<opp_ledger_code>'||oppledger||'</opp_ledger_code>'||
								'<status>'||chqstatus ||'</status>'||
							'</VoucherList>'||
							'<VoucherList>'||
								'<ledger_code>'||oppledger||'</ledger_code>'||
								'<voucher_crdr>'||'Dr'||'</voucher_crdr>'||
								'<amount>'||temprow.receipt_amount||'</amount>'||
								'<opp_ledger_code>'||temprow.customer_id||'</opp_ledger_code>'||
								'<status>'||chqstatus||'</status>'||
							'</VoucherList>'||
						   '</VoucherXML>');
			
		PERFORM public.fbillwise_receipt(iflag=>3, iregional=>true,
								  iacc_year=>iacc_year,
								  icompany_id=>temprow.company_id,
								  ivoucher_date=>rcddate,
								  ibill_date=>rcddate,
								  iemployee_id=>array_to_string(temprow.salesman_id,','),
								  iledger_code=>temprow.customer_id,
								  ivoucher_amount=>temprow.receipt_amount,
								  iadvance_amount=>temprow.advance_amount,
								  ipayment_mode=>temprow.payment_mode,
								  iopp_ledger_code=>oppledger,
								  icheque_no=>temprow.cheque_no::text,
								  icheque_date=>temprow.cheque_date::date,
								  iremarks=>temprow.remarks::text,
								  invoice_xml=>temprow.bill_detail,
								  ivoucher_xml=>voucherxml,
								  iuser_id=>iorder_id::integer,
								  icounter=>iorder_xml);
		END LOOP;
								  
		UPDATE web_receipts SET status = false, user_id = iorder_id::integer, user_date = rcddate  WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--cancel pending approvals
	THEN
		UPDATE public.web_receipts SET status = false, user_id = iorder_id::integer, remarks = 'Cancelled'  WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]) AND status = true;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--insert expiry returns
	THEN
		FOREACH orderXML in array xpath('//ReturnList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.expiry_return(
				expret_date, customer_id, company_id, salesman_id, items_count, bags_count, expret_amount,
				status, remarks, print_count, ts_date)
				VALUES (((xpath('//ret_date/text()', orderXML))[1]::text)::timestamp without time zone,
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						((xpath('//company_id/text()', orderXML))[1]::text)::integer,
						string_to_array(((xpath('//salesman_id/text()', orderXML))[1]::text)::text,',')::int[],
						((xpath('//items_count/text()', orderXML))[1]::text)::integer,
						((xpath('//bags_count/text()', orderXML))[1]::text)::numeric,
						((xpath('//total_amount/text()', orderXML))[1]::text)::numeric, true,
						(xpath('//remarks/text()', orderXML))[1]::text, 0, NOW()) RETURNING expret_id INTO iorder_id;
						
			FOREACH detailXML in array xpath('//ReturnDetailList', orderXML) 
			LOOP
				INSERT INTO public.expiry_return_detail(
					ret_id, ret_type, ret_item_id, ret_unit_id, ret_batch_no, ret_batch_date, ret_expiry_date,
					ret_qty, ret_price, ret_mrp, ret_amount, ret_reamarks, ret_status)
					VALUES (iorder_id, (xpath('//ret_type/text()', detailXML))[1]::text,
							((xpath('//item_id/text()', detailXML))[1]::text)::integer,
							((xpath('//unit_id/text()', detailXML))[1]::text)::integer,
							(xpath('//batch_no/text()', detailXML))[1]::text,
							(xpath('//batch_date/text()', detailXML))[1]::text,
							(xpath('//expiry_date/text()', detailXML))[1]::text,
							((xpath('//return_qty/text()', detailXML))[1]::text)::numeric,
							((xpath('//sale_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//max_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//net_amount/text()', detailXML))[1]::text)::numeric,
							(xpath('//remarks/text()', detailXML))[1]::text, 'Open');
			END LOOP;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


