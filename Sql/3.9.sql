INSERT INTO public.tender_types(
	type_id, type_description, status)
	VALUES (9, $$Bank Transfer$$, true);
	
UPDATE public.tender_types
	SET type_description = $$UPI$$
	WHERE type_id = 4;	

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (229, 1, $$Sale Entry (Bulk)$$, NULL, FALSE, 3.1, NULL, NULL, FALSE, NULL);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (228, 17, $$Customer Discount Master$$, NULL, FALSE, 6.1, NULL, NULL, TRUE, NULL);	
		
		
--table acc_voucher_trx
CREATE TABLE public.acc_voucher_trxs
(
    avt_detail_id bigserial NOT NULL,
    avt_branch_id integer NOT NULL,
    avt_tenant_id integer NOT NULL,
    avt_comp_id integer NOT NULL,
    avt_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    avt_sess_id bigint,
    avt_exp_type character varying(30) COLLATE pg_catalog."default",
    avt_vchr_type integer NOT NULL,
    avt_vchr_no bigint NOT NULL,
    avt_vchr_date timestamp without time zone NOT NULL,
    avt_bill_date timestamp without time zone,
    avt_vchr_refno character varying(50) COLLATE pg_catalog."default" NOT NULL,
    avt_bill_refno character varying(50) COLLATE pg_catalog."default",
    avt_user_refno character varying(50) COLLATE pg_catalog."default",
    avt_employee_id bigint[],
    avt_tender_id integer,
    avt_tender_type integer,
    avt_pay_mode character varying COLLATE pg_catalog."default" NOT NULL,
    avt_adj_mode character varying(50) COLLATE pg_catalog."default",
    avt_vchr_amount numeric(15,2),
    avt_adv_amount numeric(15,2),
    avt_tds_amount numeric(15,2),
    avt_lgr_code bigint NOT NULL,
    avt_opplgr_code bigint NOT NULL,
    avt_pay_notes character varying(500) COLLATE pg_catalog."default",
    avt_bank_refno character varying(200) COLLATE pg_catalog."default",
    avt_bank_name character varying(200) COLLATE pg_catalog."default",
    avt_bank_accno character varying(200) COLLATE pg_catalog."default",
    avt_bank_ifsc character varying(200) COLLATE pg_catalog."default",
    avt_user_id integer NOT NULL,
    avt_pay_status boolean NOT NULL,
    avt_act_history text COLLATE pg_catalog."default",
    avt_created_on timestamp without time zone,
    avt_created_by character varying(100) COLLATE pg_catalog."default",
    avt_updated_on timestamp without time zone,
    avt_updated_by character varying(100) COLLATE pg_catalog."default",
    avt_refund_amt numeric(15,2),
    avt_print_count integer DEFAULT 0,
    avt_counter character varying COLLATE pg_catalog."default",
    avt_device_type character varying COLLATE pg_catalog."default",
    avt_wapp_status character(1) COLLATE pg_catalog."default" DEFAULT 'N'::bpchar,
    avt_sms_status character(1) COLLATE pg_catalog."default" DEFAULT 'N'::bpchar,
    CONSTRAINT fkey_avt_comp_id FOREIGN KEY (avt_comp_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_avt_lgr_code FOREIGN KEY (avt_lgr_code)
        REFERENCES public.acc_ledgers (ledger_code) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_avt_user_id FOREIGN KEY (avt_user_id)
        REFERENCES public.users_list (user_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_avt_vchr_type FOREIGN KEY (avt_vchr_type)
        REFERENCES public.acc_voucher_types (voucher_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
) PARTITION BY LIST (avt_acc_year) ;

ALTER TABLE public.acc_voucher_trxs
    OWNER to postgres;
-- Index: idx_pkey_vchr_trx

-- DROP INDEX public.idx_pkey_vchr_trx;

CREATE INDEX idx_pkey_vchr_trx
    ON public.acc_voucher_trxs USING btree
    (avt_branch_id ASC NULLS LAST, avt_comp_id ASC NULLS LAST, avt_acc_year COLLATE pg_catalog."default" ASC NULLS LAST, avt_vchr_no ASC NULLS LAST);

-- Partitions SQL

CREATE TABLE public.acc_voucher_trxs_2023_2024 PARTITION OF public.acc_voucher_trxs
    FOR VALUES IN ('2023-2024');

CREATE TABLE public.acc_voucher_trxs_2024_2025 PARTITION OF public.acc_voucher_trxs
    FOR VALUES IN ('2024-2025');		

CREATE TABLE public.acc_voucher_trxs_2025_2026 PARTITION OF public.acc_voucher_trxs
    FOR VALUES IN ('2025-2026');	

--add table 590	
--add table 591
--add table 592
--add table 593
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (590, $$Tender Table$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (591, $$Item Customer wise Discounts$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (592, $$Bulk Sale Entry$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (593, $$Bill wise Receipt (Bulk Entry)$$, true);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2265,	590,	0,	$$TndrId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2266,	590,	1,	$$Type$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2267,	590,	2,	$$LgrCode$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2268,	590,	3,	$$Pay Type$$,	25.54,	$$t$$,	$$t$$,	0,	$$f$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2269,	590,	4,	$$Amount$$,	30.00,	$$t$$,	$$t$$,	0,	$$t$$,	0,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2270,	590,	5,	$$SPerc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2271,	590,	6,	$$SAmt$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2272,	590,	7,	$$Refund$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2273,	590,	8,	$$Total$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2274,	590,	9,	$$Account$$,	43.75,	$$t$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2275,	590,	10,	$$CardBank$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2276,	590,	11,	$$CardNo$$,	15.02,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2277,	590,	12,	$$CardDate$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2278,	590,	13,	$$CardRef$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2279,	590,	14,	$$Edit$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2280,	590,	15,	$$Comp$$,	15.02,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2381,	590,	16,	$$TypName$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	4);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2281,	591,	0,	$$CustId$$,	2.76,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2282,	591,	1,	$$ItemId$$,	2.97,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2283,	591,	2,	$$UnitId$$,	2.71,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2284,	591,	3,	$$Customer$$,	16.72,	$$t$$,	$$t$$,	0,	$$t$$,	5,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2285,	591,	4,	$$Place$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	5,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2286,	591,	5,	$$Item$$,	16.46,	$$t$$,	$$t$$,	0,	$$t$$,	8,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2287,	591,	6,	$$Pack$$,	4.22,	$$t$$,	$$f$$,	0,	$$f$$,	8,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2288,	591,	7,	$$Actual Rate$$,	7.50,	$$t$$,	$$f$$,	0,	$$f$$,	8,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2289,	591,	8,	$$Disc %$$,	6.46,	$$t$$,	$$t$$,	0,	$$f$$,	9,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2290,	591,	9,	$$Disc Rs$$,	6.30,	$$t$$,	$$t$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2291,	591,	10,	$$Rate after Discount$$,	10.78,	$$t$$,	$$f$$,	0,	$$f$$,	0,	9);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2292,	591,	11,	$$M.R.P$$,	28.02,	$$t$$,	$$f$$,	0,	$$f$$,	0,	9);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2293,	592,	0,	$$#custId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2294,	592,	1,	$$#itemId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2295,	592,	2,	$$#unitId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2296,	592,	3,	$$CusName$$,	12.14,	$$t$$,	$$t$$,	0,	$$t$$,	12,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2297,	592,	4,	$$CusAddr1$$,	3.96,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2298,	592,	5,	$$CusAddr2$$,	3.75,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2299,	592,	6,	$$CusAddr3$$,	3.70,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2300,	592,	7,	$$CusLoc$$,	2.76,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2301,	592,	8,	$$CusPin$$,	2.60,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2302,	592,	9,	$$CusGstin$$,	3.33,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2303,	592,	10,	$$CusStcd$$,	3.28,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2304,	592,	11,	$$CusStNam$$,	4.06,	$$f$$,	$$f$$,	0,	$$f$$,	12,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2305,	592,	12,	$$ItemName$$,	11.29,	$$t$$,	$$t$$,	0,	$$t$$,	15,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2306,	592,	13,	$$Uom$$,	2.08,	$$f$$,	$$f$$,	0,	$$f$$,	15,	12);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2307,	592,	14,	$$Mrp$$,	1.88,	$$f$$,	$$f$$,	0,	$$f$$,	15,	12);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2308,	592,	15,	$$Qty$$,	4.69,	$$t$$,	$$t$$,	0,	$$t$$,	47,	12);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2309,	592,	16,	$$Rate$$,	5.53,	$$t$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2310,	592,	17,	$$BRate$$,	2.60,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2311,	592,	18,	$$DisPerc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2312,	592,	19,	$$DisQty$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2313,	592,	20,	$$DisAmt$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2314,	592,	21,	$$Gross$$,	4.17,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2315,	592,	22,	$$TaxPerc$$,	3.96,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2316,	592,	23,	$$TaxAmt$$,	4.01,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2317,	592,	24,	$$CgstPerc$$,	6.93,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2318,	592,	25,	$$CgstAmt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2319,	592,	26,	$$SgstPerc$$,	12.34,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2320,	592,	27,	$$SgstAmt$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2321,	592,	28,	$$IgstPerc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2322,	592,	29,	$$IgstAmt$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2323,	592,	30,	$$CessPerc$$,	3.59,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2324,	592,	31,	$$CessUnit$$,	3.54,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2325,	592,	32,	$$CessAmt$$,	3.54,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2326,	592,	33,	$$Total$$,	7.14,	$$t$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2327,	592,	34,	$$ROff$$,	2.14,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2328,	592,	35,	$$NetRate$$,	3.33,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2329,	592,	36,	$$CostRate$$,	3.65,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2330,	592,	37,	$$CostWot$$,	3.49,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2331,	592,	38,	$$Profit$$,	2.50,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2332,	592,	39,	$$ProfitWot$$,	3.91,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2333,	592,	40,	$$Notes$$,	9.58,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2334,	592,	41,	$$CusGstTyp$$,	4.17,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2335,	592,	42,	$$ActRate$$,	3.23,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2336,	592,	43,	$$PriceLvl$$,	3.23,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2337,	592,	44,	$$CrDays$$,	2.97,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2338,	592,	45,	$$BillNo$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2339,	592,	46,	$$Balance$$,	7.30,	$$t$$,	$$f$$,	0,	$$f$$,	47,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2340,	592,	47,	$$mReceipt$$,	7.91,	$$t$$,	$$t$$,	0,	$$f$$,	48,	15);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2341,	592,	48,	$$mMode$$,	6.61,	$$t$$,	$$t$$,	0,	$$f$$,	54,	47);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2342,	592,	49,	$$mEmp$$,	6.99,	$$t$$,	$$f$$,	0,	$$f$$,	54,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2343,	592,	50,	$$mEmpId$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	54,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2344,	592,	51,	$$mTndrId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	54,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2345,	592,	52,	$$mTndrType$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	54,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2346,	592,	53,	$$mTndrAcc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	54,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2347,	592,	54,	$$eReceipt$$,	7.22,	$$t$$,	$$t$$,	0,	$$f$$,	55,	48);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2348,	592,	55,	$$eMode$$,	7.07,	$$t$$,	$$t$$,	0,	$$f$$,	0,	54);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2349,	592,	56,	$$eEmp$$,	5.15,	$$t$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2350,	592,	57,	$$eEmpId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2351,	592,	58,	$$eTndrId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2352,	592,	59,	$$eTndrType$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2353,	592,	60,	$$eTndrAcc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2354,	592,	61,	$$NetBal$$,	6.99,	$$t$$,	$$f$$,	0,	$$f$$,	0,	55);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2355,	593,	0,	$$VcrNo$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2356,	593,	1,	$$CustId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2357,	593,	2,	$$Customer$$,	27.77,	$$t$$,	$$t$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2358,	593,	3,	$$Address$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	6,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2359,	593,	4,	$$Place$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	6,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2360,	593,	5,	$$Balance$$,	13.94,	$$t$$,	$$f$$,	0,	$$f$$,	6,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2361,	593,	6,	$$Receipt$$,	14.47,	$$t$$,	$$t$$,	0,	$$f$$,	8,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2362,	593,	7,	$$Disc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	8,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2363,	593,	8,	$$Pay Mode$$,	16.79,	$$t$$,	$$t$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2364,	593,	9,	$$Net Bal$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2365,	593,	10,	$$Notes$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2366,	593,	11,	$$TndrId$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2367,	593,	12,	$$Type$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2368,	593,	13,	$$LgrCode$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2369,	593,	14,	$$SPerc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2370,	593,	15,	$$SAmt$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2371,	593,	16,	$$Refund$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2372,	593,	17,	$$Total$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2373,	593,	18,	$$Account$$,	21.54,	$$t$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2374,	593,	19,	$$CardBank$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2375,	593,	20,	$$CardNo$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2376,	593,	21,	$$CardDate$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2377,	593,	22,	$$CardRef$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2378,	593,	23,	$$Edit$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2379,	593,	24,	$$Comp$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2380,	593,	25,	$$TypeName$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
	
	
--drop and add grid 636
DELETE FROM public.grid_columns WHERE grid_id = 636;
DELETE FROM public.grid_details WHERE grid_id = 636;
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (636, $$GSTR 1 - HSN Summary (B2B)$$, null, $$SELECT
	SD.item_com_code,
	'' AS item_desc,
	SD.unit_code,
	SUM(SD.item_qty)::DECIMAL(15,2),
	SUM(SD.net_amount)::DECIMAL(15,2),
	SUM(SD.item_gross_amt)::DECIMAL(15,2),
	SD.item_tax_perc,
	SUM(SD.igst_amt)::DECIMAL(15,2),
	SUM(SD.cgst_amt)::DECIMAL(15,2),
	SUM(SD.sgst_amt)::DECIMAL(15,2),
	SUM(SD.cess_amt)::DECIMAL(15,2) AS cess_amt
FROM (
	SELECT
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, SUM(CASE WHEN ITEM.service_item = true THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty, SD.item_tax_perc,
		SD.net_amount, SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, CASE WHEN ITEM.service_item = true THEN 'NA' ELSE UNIT.unit_code END AS unit_code
	FROM
		public.sale_details SD
		INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
		INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
		INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
	WHERE
		SAL.acc_year = 'iacc_year'
		AND SAL.gst_type = 'Regular'
		AND SD.acc_year = 'iacc_year'
		AND SAL.company_id = icompany_id
		AND SAL.status = true
		AND SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	GROUP BY
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount, SD.item_gross_amt, SD.igst_amt,
		SD.cgst_amt, SD.sgst_amt, SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item) SD
GROUP BY
	SD.item_com_code,  SD.item_tax_perc, SD.unit_code
ORDER BY SD.item_com_code

/*HSN Summary With Cumulative Last Unit SUM*/
/*SELECT
	INV.item_com_code, INV.item_ename, INV.unit_desc,
	SUM(INV.item_qty)::DECIMAL(15,2),
	SUM(INV.net_amount)::DECIMAL(15,2), SUM(INV.item_gross_amt)::DECIMAL(15,2), SUM(INV.igst_amt)::DECIMAL(15,2), 
	SUM(INV.cgst_amt)::DECIMAL(15,2), SUM(INV.sgst_amt)::DECIMAL(15,2), SUM(INV.cess_amt)::DECIMAL(15,2)
FROM (
	SELECT
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, ITEM.item_ename, UOM.unit_desc,
		SUM(SD.item_qty * CASE WHEN CUMULATIVE.cumlative_conversion is null THEN 1 ELSE CUMULATIVE.cumlative_conversion END)::DECIMAL(15,2) AS item_qty,
		SD.net_amount, SD.item_gross_amt, SD.igst_amt, 
		SD.cgst_amt, SD.sgst_amt, SD.cess_amt
	FROM
		sale_details SD
		INNER JOIN sales SAL ON SAL.voucher_no = SD.voucher_no
		INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
		INNER JOIN item_unit_rates RATE ON RATE.item_id = SD.item_id AND RATE.unit_id = SD.unit_id
		INNER JOIN LATERAL (
			SELECT unit_desc
				FROM units
				WHERE unit_id = (SELECT unit_id FROM item_unit_rates WHERE item_id = SD.item_id ORDER BY unit_slno DESC LIMIT 1)
		) UOM on true
		LEFT JOIN LATERAL (
			SELECT cumulative_mul(child_conversion::integer) AS cumlative_conversion	
				FROM item_unit_rates
				WHERE item_id = SD.item_id AND unit_slno > RATE.unit_slno
		) CUMULATIVE ON true
	WHERE
		SAL.acc_year = 'iacc_year' AND SD.acc_year = 'iacc_year' AND SAL.company_id = icompany_id AND SAL.status = true AND
		SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	GROUP BY
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, ITEM.item_ename, UOM.unit_desc,		
		SD.net_amount, SD.item_gross_amt, SD.igst_amt, 
		SD.cgst_amt, SD.sgst_amt, SD.cess_amt) INV
GROUP BY
	INV.item_com_code, INV.item_ename, INV.unit_desc
ORDER BY
	INV.item_com_code*/$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	0,	$$Text$$,	$$HSN$$,	7.96,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	1,	$$Text$$,	$$Description$$,	23.28,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	2,	$$Text$$,	$$UQC$$,	7.96,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	3,	$$Number$$,	$$Total Quantity$$,	9.19,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	4,	$$NumericTS$$,	$$Total Value$$,	9.95,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	5,	$$NumericTS$$,	$$Taxable Value$$,	9.95,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	6,	$$Number$$,	$$Rate$$,	10.00,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	7,	$$NumericTS$$,	$$Integrated Tax Amount$$,	14.16,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	8,	$$NumericTS$$,	$$Central Tax Amount$$,	11.56,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	9,	$$NumericTS$$,	$$State/UT Tax Amount$$,	12.40,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	636,	10,	$$NumericTS$$,	$$Cess Amount$$,	9.95,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);


--drop and add 709
DELETE FROM public.grid_columns WHERE grid_id = 709;
DELETE FROM public.grid_details WHERE grid_id = 709;

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (709, $$GSTR1 - Docs$$, null, $$WITH 
ranked_sales AS (
    SELECT
        sale_category,
        bill_refno,
        status,
        ROW_NUMBER() OVER (PARTITION BY sale_category ORDER BY sale_no ASC) AS rn_min,
        ROW_NUMBER() OVER (PARTITION BY sale_category ORDER BY sale_no DESC) AS rn_max
    FROM public.sales
    WHERE
        acc_year = 'iacc_year'
        AND sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
        AND company_id = icompany_id
        AND sales_held = false
),
sales_summary AS (
    SELECT
        sale_category,
        (SELECT bill_refno FROM ranked_sales rs1 WHERE rs1.sale_category = rs.sale_category AND rs1.rn_min = 1) AS min_bill_no,
        (SELECT bill_refno FROM ranked_sales rs2 WHERE rs2.sale_category = rs.sale_category AND rs2.rn_max = 1) AS max_bill_no,
        COUNT(*) AS bill_count,
        COUNT(*) FILTER (WHERE rs.status = false) AS bill_cancelled
    FROM ranked_sales rs
    GROUP BY sale_category
),
filtered_returns AS (
    SELECT sr_id, return_refno, status
    FROM public.sales_return
    WHERE
        acc_year = 'iacc_year'
        AND sr_date::date BETWEEN 'ifrom_date' AND 'ito_date'
        AND company_id = icompany_id
),
min_return AS (
    SELECT return_refno AS min_bill_no
    FROM filtered_returns
    ORDER BY sr_id ASC
    LIMIT 1
),
max_return AS (
    SELECT return_refno AS max_bill_no
    FROM filtered_returns
    ORDER BY sr_id DESC
    LIMIT 1
)

-- Final SELECTs combined
SELECT
    'Invoices for outward supply' AS document_type,
    min_bill_no,
    max_bill_no,
    bill_count,
    bill_cancelled
FROM sales_summary

UNION ALL

SELECT
    'Credit Note' AS document_type,
    min_return.min_bill_no,
    max_return.max_bill_no,
    (SELECT COUNT(*) FROM filtered_returns) AS bill_count,
    (SELECT COUNT(*) FROM filtered_returns WHERE status = false) AS bill_cancelled
FROM min_return, max_return;
$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	709,	0,	$$Text$$,	$$Nature of Document$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	709,	1,	$$Text$$,	$$Sr. No. From$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	709,	2,	$$Text$$,	$$Sr. No. To$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	709,	3,	$$Text$$,	$$Total Number$$,	10.00,	$$Left$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	709,	4,	$$Text$$,	$$Cancelled$$,	10.00,	$$Left$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);


		
	
--add grid 810	
--add grid 811
--add grid 812
--add grid 813
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (810, $$Whats App Settings List$$, null, $$SELECT wap_vchr_code, wap_print_grp, wap_vchr_name, wap_vchr_enbl, wap_to_cust, wap_to_intrn, wap_on_create, wap_on_update, wap_attach_pdf
	FROM public.wapp_settings
	ORDER BY wap_vchr_name;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (811, $$Customer Selection$$, $$ (Bulk Sale Entry)$$, $$SELECT
	cust_id, cust_short, cust_ename, cust_eadd2, cust_phone1
FROM
	public.customers
WHERE
	status = true
	AND active_status = true
	AND (:iarea_id = 0 OR area_id = :iarea_id)
ORDER BY
	cust_ename;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (812, $$GSTR1 - B2C HSN SUMMARY$$, null, $$SELECT
	SD.item_com_code,
	'' AS item_desc,
	SD.unit_code,
	SUM(SD.item_qty)::DECIMAL(15,2),
	SUM(SD.net_amount)::DECIMAL(15,2),
	SUM(SD.item_gross_amt)::DECIMAL(15,2),
	SD.item_tax_perc,
	SUM(SD.igst_amt)::DECIMAL(15,2),
	SUM(SD.cgst_amt)::DECIMAL(15,2),
	SUM(SD.sgst_amt)::DECIMAL(15,2),
	SUM(SD.cess_amt)::DECIMAL(15,2) AS cess_amt
FROM (
	SELECT
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, SUM(CASE WHEN ITEM.service_item = true THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty, SD.item_tax_perc,
		SD.net_amount, SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, CASE WHEN ITEM.service_item = true THEN 'NA' ELSE UNIT.unit_code END AS unit_code
	FROM
		public.sale_details SD
		INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
		INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
		INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
	WHERE
		SAL.acc_year = 'iacc_year'
		AND SAL.gst_type != 'Regular'
		AND SD.acc_year = 'iacc_year'
		AND SAL.company_id = icompany_id
		AND SAL.status = true
		AND SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	GROUP BY
		SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount, SD.item_gross_amt, SD.igst_amt,
		SD.cgst_amt, SD.sgst_amt, SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item) SD
GROUP BY
	SD.item_com_code,  SD.item_tax_perc, SD.unit_code
ORDER BY SD.item_com_code$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (813, $$CUST RECEIPT - PAY HISTORY$$, null, $$SELECT
	TX.avt_comp_id,
	TX.avt_vchr_no,
	TX.avt_vchr_date,
	TX.avt_pay_mode
FROM
	public.acc_voucher_trxs TX
WHERE
	TX.avt_branch_id = :ibranch_id
	AND (:icompany_id = 0 OR TX.avt_comp_id = :icompany_id)
	AND TX.avt_acc_year = ':iacc_year'
	AND TX.avt_vchr_type = 2
	AND TX.avt_pay_status = true
	AND TX.avt_lgr_code = :iledger_code
	AND TX.avt_vchr_no != :ivoucher_no
ORDER BY
	TX.avt_vchr_date DESC
LIMIT 10;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);


INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	2,	$$Text$$,	$$Name$$,	27.48,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	3,	$$Text$$,	$$Active$$,	8.84,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	4,	$$Text$$,	$$To Cust$$,	13.69,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	5,	$$Text$$,	$$To Copy$$,	11.45,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	6,	$$Text$$,	$$On Save$$,	11.82,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	7,	$$Text$$,	$$On Upadte$$,	12.14,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	810,	8,	$$Text$$,	$$Pdf$$,	13.10,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	811,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	811,	1,	$$Text$$,	$$Code$$,	10.00,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	811,	2,	$$Text$$,	$$Customer$$,	33.934,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	811,	3,	$$Text$$,	$$Place$$,	36.704,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	811,	4,	$$Text$$,	$$Mobile No$$,	25.485,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	0,	$$Text$$,	$$HSN$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	1,	$$Text$$,	$$Description$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	2,	$$Text$$,	$$UQC$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	3,	$$Number$$,	$$Total Quantity$$,	10.00,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	4,	$$NumericTS$$,	$$Total Value$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	5,	$$NumericTS$$,	$$Taxable Value$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	6,	$$Number$$,	$$Rate$$,	10.00,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	7,	$$NumericTS$$,	$$Integrated Tax Amount$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	8,	$$NumericTS$$,	$$Central Tax Amount$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	9,	$$NumericTS$$,	$$State/UT Tax Amount$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	812,	10,	$$NumericTS$$,	$$Cess Amount$$,	10.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	813,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	813,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	813,	2,	$$Date$$,	$$Date$$,	49.577,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	813,	3,	$$Text$$,	$$Amount$$,	45.685,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);



--add dropdown 5074
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5074, $$ITEM LIST (WITH UNIT RATE SERIAL ID)$$, $$SELECT
	IUR.serial_id,	
	IM.item_ename,
	IM.item_code,
	UN.unit_desc
FROM
	public.item_unit_rates IUR
	INNER JOIN public.item_master IM ON IM.item_id = IUR.item_id
	INNER JOIN public.units UN ON UN.unit_id = IUR.unit_id
WHERE
	IM.status = true
ORDER BY
	IM.item_ename,
	UN.unit_desc;$$, $$1$$, $$A$$, $$1$$, $$1$$, 8, false, 0);
	
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5074,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5074,	1,	$$Text$$,	$$Name$$,	80,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5074,	2,	$$Text$$,	$$Code$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5074,	3,	$$$$,	$$Pack$$,	20,	true,	$$$$,	false);
	
	
--drop report query 749 and add
DELETE FROM public.grid_columns WHERE grid_id = 749;	
DELETE FROM public.grid_details WHERE grid_id = 749;

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (749, $$Line receipt Customer Balance$$, null, $$SELECT
	CUST.cust_id,
	CASE WHEN :iregional THEN CUST.cust_tname ELSE CUST.cust_ename END, 
	CASE WHEN :iregional THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END,
	CUST.cust_phone1,
	CUST.cust_phone2,
	SUM(INV.balance) filter (where current_date > INV.due_date) AS due_balance,
	COUNT(INV.*) filter (where current_date > INV.due_date AND INV.balance > 0) AS due_bills,
	SUM(INV.balance) AS total_balance, COUNT(INV.*) filter (where INV.balance != 0) AS total_bills,
	max(current_date - INV.bill_date) filter (where INV.balance > 0) AS days
FROM (
	SELECT
		ACC.origin_voucher,
		ACC.ledger_code,
		ACC.bill_date,
		ACC.due_date,
		SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance
	FROM
		public.acc_pendings ACC
		INNER JOIN public.customers CUST ON CUST.cust_id = ACC.ledger_code
	WHERE
		ACC.branch_id = :ibranch_id
		AND ACC.acc_year = ':iacc_year'
		AND CUST.area_id = :iarea_id
		AND ( (:icompany_id = 0 AND ACC.company_id > 0) OR (ACC.company_id = :icompany_id) )
		AND ACC.ledger_code NOT IN (:iskip_ledgers)
	GROUP BY
		ACC.origin_voucher,
		ACC.ledger_code,
		ACC.bill_date,
		ACC.due_date
	) INV
	INNER JOIN public.customers CUST ON CUST.cust_id = INV.ledger_code
GROUP BY
	CUST.cust_id, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.cust_phone2
ORDER BY
	CUST.cust_ename$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	1,	$$Text$$,	$$Customer$$,	26.87,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	2,	$$Text$$,	$$Place$$,	22.69,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	3,	$$Text$$,	$$Mobile#1$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	4,	$$Text$$,	$$Mobile#2$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	5,	$$NumericTS$$,	$$Due Bal$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	6,	$$NumberTS$$,	$$Due Bills$$,	10.00,	$$Center$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	7,	$$NumericTS$$,	$$Balance$$,	20.45,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	8,	$$NumberTS$$,	$$Bills$$,	15.37,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	749,	9,	$$NumberTS$$,	$$Days$$,	12.54,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	


	
	
--wapp_gateways table
CREATE TABLE public.wapp_gateways
(
    wgate_id integer NOT NULL,
    wgate_name character varying(100) COLLATE pg_catalog."default" NOT NULL,
    wgate_send_url character varying COLLATE pg_catalog."default",
    wgate_del_url character varying COLLATE pg_catalog."default",
    wgate_bal_url character varying COLLATE pg_catalog."default",
    wgate_active boolean DEFAULT true,
    wgate_api_key character varying COLLATE pg_catalog."default",
    CONSTRAINT wapp_gateways_pkey PRIMARY KEY (wgate_id)
);

INSERT INTO public.wapp_gateways(
	wgate_id, wgate_name, wgate_send_url, wgate_del_url, wgate_bal_url, wgate_active, wgate_api_key)
	VALUES (1, $$VK Softwares URL$$, $$http://wappapi.ittoall.com/whatsapp/api/send?apikey=<apikey>&mobile=<mobileno>&msg=<message>&pdf=<media_url>$$, null, null, false, null);

--wapp_settings table	
CREATE TABLE public.wapp_settings
(
    wap_vchr_code integer NOT NULL,
    wap_vchr_name character varying(50) COLLATE pg_catalog."default" NOT NULL,
    wap_vchr_enbl boolean DEFAULT false,
    wap_to_cust boolean DEFAULT true,
    wap_to_intrn boolean DEFAULT false,
    wap_on_create boolean DEFAULT true,
    wap_on_update boolean DEFAULT false,
    wap_attach_pdf boolean DEFAULT false,
    wap_pdf_template integer DEFAULT 0,
    wap_template_text text COLLATE pg_catalog."default",
    wap_template_sql text COLLATE pg_catalog."default",
    wap_response_sql text COLLATE pg_catalog."default",
    wap_copyto_nos character varying COLLATE pg_catalog."default",
    wap_created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    wap_updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    wap_print_grp integer NOT NULL,
    CONSTRAINT wapp_settings_pkey PRIMARY KEY (wap_vchr_code)
)

TABLESPACE pg_default;

ALTER TABLE public.wapp_settings
    OWNER to postgres;
-- Index: idx_pkey_wapp_settings

-- DROP INDEX public.idx_pkey_wapp_settings;

CREATE INDEX idx_pkey_wapp_settings
    ON public.wapp_settings USING btree
    (wap_vchr_code ASC NULLS LAST)
    TABLESPACE pg_default;
    
INSERT INTO public.wapp_settings(
	wap_vchr_code, wap_vchr_name, wap_vchr_enbl, wap_to_cust, wap_to_intrn, wap_on_create, wap_on_update, wap_attach_pdf, wap_pdf_template, wap_template_text, wap_template_sql, wap_response_sql, wap_copyto_nos, wap_created_at, wap_updated_at, wap_print_grp)
	VALUES (2, $$Customer Receipt$$, false, true, false, false, false, false, 0, $$📢 Payment Confirmation

Dear [ledger_ename],
We have received your payment of ₹[avt_vchr_amount] on [vchr_date].

🧾 Receipt No.: 1501
💳 Payment Mode: [avt_pay_mode]

Thank you for your prompt payment!
If you have any questions or need further assistance, feel free to reach out.

Warm regards,
[comp_name]
📞 [comp_phone] | 🌐 www.vksoftsolution.com$$, $$SELECT
	LGR.ledger_ename,
	COALESCE(LGR.whatsapp_no, LGR.ledger_phone) AS whatsapp_no,
	to_char(AVT.avt_vchr_date, 'dd/MM/yyyy') AS vchr_date,
	AVT.avt_vchr_amount,
	AVT.avt_pay_mode,
	COM.comp_name,
	COM.comp_phone
FROM
	public.acc_voucher_trxs AVT
	INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AVT.avt_lgr_code
	INNER JOIN public.companys COM ON COM.comp_id = AVT.avt_comp_id
WHERE
	AVT.avt_branch_id = :ibranch_id
	AND AVT.avt_comp_id = :icomp_id
	AND AVT.avt_acc_year = ':iacc_year'
	AND AVT.avt_vchr_no = :ivoucher_no;$$, $$UPDATE
	public.acc_voucher_trxs
SET
	avt_wapp_status = 'Y'
WHERE
	avt_branch_id = :ibranch_id
	AND avt_comp_id = :icomp_id
	AND avt_acc_year = ':iacc_year'
	AND avt_vchr_no = :ivoucher_no;$$, null, NOW(), NOW(), 8);    
    

--add table hsn master
CREATE TABLE public.item_hsn_master
(
    hsn_sac_code character varying COLLATE pg_catalog."default" NOT NULL,
    hsn_sac_desc text COLLATE pg_catalog."default" NOT NULL,
    hsn_sac_rot numeric,
    hsn_updated_at timestamp without time zone DEFAULT now(),
    CONSTRAINT pkey_hsn_sac_master PRIMARY KEY (hsn_sac_code)
)

TABLESPACE pg_default;

ALTER TABLE public.item_hsn_master
    OWNER to postgres;
-- Index: idx_hsn_sac_code

-- DROP INDEX public.idx_hsn_sac_code;

CREATE INDEX idx_hsn_sac_code
    ON public.item_hsn_master USING btree
    (hsn_sac_code COLLATE pg_catalog."default" ASC NULLS LAST)
    TABLESPACE pg_default;   
    
    

--app_utils.fx_printing_master
DROP FUNCTION app_utils.fx_printing_master;

CREATE OR REPLACE FUNCTION app_utils.fx_printing_master(
	iflag integer DEFAULT NULL::integer,
	ipstyl_id integer DEFAULT NULL::integer,
	ipstyl_group_id integer DEFAULT NULL::integer,
	ipstyl_name character varying DEFAULT NULL::character varying,
	ipstyl_size character varying DEFAULT NULL::character varying,
	ipstyl_method character varying DEFAULT NULL::character varying,
	ipstyl_media character varying DEFAULT NULL::character varying,
	ipstyl_xml character varying DEFAULT NULL::character varying,
	ipstyl_machine character varying DEFAULT NULL::character varying,
	ipstyl_sql character varying DEFAULT NULL::character varying,
	ipstyl_preview boolean DEFAULT NULL::boolean,
	ipstyl_status boolean DEFAULT NULL::boolean,
	ipstyl_default boolean DEFAULT NULL::boolean,
	iuser_name character varying DEFAULT NULL::character varying,
	iquery_json json DEFAULT NULL::json)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE prt_id  INTEGER;
DECLARE def_id  INTEGER;

DECLARE item JSONB;  -- Variable to hold each JSON object
DECLARE jdetail JSONB;

BEGIN
	IF (iflag = 1) THEN			--insert	
		IF NOT EXISTS (SELECT 1 FROM public.printing_group_style WHERE pstyl_id = ipstyl_id)
		THEN
			ipstyl_id := (select coalesce(max(pstyl_id),0)+1 from public.printing_group_style);
			
			INSERT INTO public.printing_group_style(
				pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, created_on, created_by, pstyl_default)
				VALUES (ipstyl_id, ipstyl_group_id, ipstyl_name, ipstyl_size, ipstyl_method, ipstyl_media, ipstyl_xml, ipstyl_machine, ipstyl_sql, ipstyl_preview, ipstyl_status, NOW(), iuser_name, ipstyl_default);
		ELSE
			UPDATE public.printing_group_style
				SET pstyl_name = ipstyl_name,
					pstyl_size = ipstyl_size,
					pstyl_method = ipstyl_method,
					pstyl_media = ipstyl_media,
					pstyl_xml = ipstyl_xml,
					pstyl_machine = ipstyl_machine,
					pstyl_sql = ipstyl_sql,
					pstyl_preview = ipstyl_preview,
					pstyl_status = ipstyl_status,
					pstyl_default = ipstyl_default,
					modified_on = NOW(),
					modified_by = iuser_name
				WHERE pstyl_id = ipstyl_id;
				
			DELETE FROM public.printing_style_sql WHERE pssql_style_id = ipstyl_id;
		END IF;
		
		-- insert style sql's
		jdetail := iquery_json->'DetailJSON'; -- Extract the JSON array
		 
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			ipstyl_group_id := (select coalesce(max(pssql_id),0)+1 from public.printing_style_sql);
			
			INSERT INTO public.printing_style_sql(
				pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status, created_on, created_by)
				VALUES (ipstyl_group_id, ipstyl_id, (item->>'slno')::INT, item->>'sql', true, NOW(), iuser_name);
    	END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.printing_group_style WHERE pstyl_id = ipstyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) --select
	THEN 
		OPEN icursor FOR
		SELECT pssql_sql FROM public.printing_style_sql WHERE pssql_style_id = ipstyl_id ORDER BY pssql_slno;
		RETURN icursor;
		
	ELSIF (iflag = 4) --select print detail
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.printing_group_style WHERE pstyl_group_id = ipstyl_id ORDER BY pstyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--select group list
	THEN
		OPEN icursor FOR
		SELECT pgrp_id, pgrp_name FROM public.printing_group_list WHERE pgrp_status = true ORDER BY pgrp_name;
		RETURN icursor;
		
	ELSIF (iflag = 6)	-- select print util
	THEN
		OPEN icursor FOR
		SELECT pstyl_method, pstyl_media, pstyl_xml, pstyl_machine, pstyl_sql
			FROM public.printing_group_style
			WHERE pstyl_id = ipstyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 7) --select active style of group
	THEN 
		OPEN icursor FOR
		SELECT pstyl_id, pstyl_name, pstyl_default, pstyl_preview
			FROM public.printing_group_style
			WHERE pstyl_group_id = ipstyl_id AND (ipstyl_group_id IS NULL OR pstyl_default = true)
			ORDER BY pstyl_name;
		RETURN icursor;

	END IF;
END;
$BODY$;


--fopening stock function
DROP FUNCTION public.fopening_stock;

CREATE OR REPLACE FUNCTION public.fopening_stock(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icompany_id integer DEFAULT NULL::integer,
	istock_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	istock_refno character varying DEFAULT NULL::character varying,
	istock_amt numeric DEFAULT NULL::numeric,
	idetail xml DEFAULT NULL::xml,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	icounter_code character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor     refcursor DEFAULT 'cursor';
	voucherslno INTEGER DEFAULT 0;
	ixml        XML;
	tmp_purqty  NUMERIC;
	tmp_stkqty  NUMERIC;
	tmp_delqty  NUMERIC;

BEGIN
	IF (iflag = 1) THEN				--item detail
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, ITEM.item_barcode, RATE.profit_type, RATE.roundoff, ITEM.item_id, RATE.unit_id, ITEM.batch_config,
			UNIT.unit_desc, RATE.cost_price, RATE.cost_wot, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.sales_profita,
			RATE.sales_profitb, RATE.sales_profitc, RATE.max_price, GDN.godown_id, GDN.godown_name, STOCK.stock
		FROM
			public.item_master ITEM
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iuser_id = 0 THEN RATE.unit_slno = 0 ELSE RATE.unit_id = iuser_id END)
			INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN istock_amt = 0 THEN RATE.godown_id ELSE istock_amt END)
		 	LEFT JOIN LATERAL (
				SELECT SUM(stock) AS stock
					FROM public.stocks
					WHERE acc_year = iacc_year
						AND item_id = ITEM.item_id
						AND unit_id = RATE.unit_id
						AND godown_id = GDN.godown_id
						AND company_id = icompany_id
			 ) STOCK ON true
		WHERE ITEM.item_id = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 20);
			istock_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
								  (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 20), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 20, voucherslno, istock_date, istock_refno,
						istock_date, istock_refno, istock_amt, 100136, true, true, iuser_id,
						icounter_code) RETURNING trans_id INTO ivoucher_no;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = istock_date, bill_date = istock_date, bill_amount = istock_amt,
					user_id = iuser_id, counter = icounter_code
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
					
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.opening_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetail))
		LOOP
			INSERT INTO public.opening_stock(
				acc_year, voucher_no, company_id, stock_date, stock_refno, stock_eancode, item_slno,
				item_id, unit_id, godown_id, batch_no, serial_no, batch_date, expiry_date, curr_stock,
				stock_qty, cost_price, cost_wot, sales_profita, sales_pricea, sales_profitb, sales_priceb,
				sales_profitc, sales_pricec, max_price, remarks, status, user_id, counter_code,
				created_on, created_by, modified_on, modified_by)
				VALUES (iacc_year, ivoucher_no, icompany_id, istock_date, istock_refno,
						(xpath('//stock_eancode/text()', ixml))[1],
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//godown_id/text()', ixml))[1]::text)::integer,
						(xpath('//batch_no/text()', ixml))[1],
						(xpath('//serial_no/text()', ixml))[1],
						((xpath('//batch_date/text()', ixml))[1]::text)::date,
						((xpath('//expiry_date/text()', ixml))[1]::text)::date,
						((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
						((xpath('//stock_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfita/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfitb/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfitc/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric,
						(xpath('//remarks/text()', ixml))[1], true, iuser_id, icounter_code,
						NOW(), iuser_name, NOW(), iuser_name);
		END LOOP;						
		
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)			
			(SELECT
				ivoucher_no, iacc_year, istock_date, icompany_id, PD.opstock_seq, PD.stock_refno, PD.stock_eancode,
			 	PD.godown_id, PD.item_id, PD.unit_id, PD.stock_qty, PD.cost_price, PD.sales_pricea,
			 	PD.sales_priceb, PD.sales_pricec, PD.max_price, 0,
			 	round((PD.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PD.batch_date, PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks, PD.stock_qty
				FROM
					public.opening_stock PD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, istock_date, istock_date, icompany_id, 20, istock_refno, istock_refno,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PD.stock_qty, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM
			 		public.opening_stock PD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.opstock_seq AND STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND ITEM.service_item = false);
				
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.stock_qty) INTo tmp_purqty
			FROM public.opening_stock DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
		SELECT SUM(DEL.item_qty) INTO tmp_delqty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		--IF (tmp_purqty != tmp_stkqty OR tmp_stkqty != tmp_delqty OR tmp_purqty != tmp_delqty)
		IF (tmp_purqty != tmp_delqty)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Stock: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO icounter_code
				FROM (SELECT ITEM.item_ename, SUM(DTL.stock_qty) AS return_qty, DEL.del_qty
						FROM public.opening_stock DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.stock_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', icounter_code;
			RETURN;
		END IF;				
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, istock_refno AS stock_refno;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) --select
	THEN
		OPEN icursor FOR
		SELECT
			PSU.*, ITEM.item_tname, ITEM.item_ename,
			ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, RATE.profit_type, RATE.roundoff
			FROM
				public.opening_stock PSU
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PSU.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = PSU.godown_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PSU.item_id AND RATE.unit_id = PSU.unit_id
			WHERE
				PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no
			ORDER BY
				PSU.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.physical_stock SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;		
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND ITEM.service_item = false AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--find any existing mrp
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.stocks WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ivoucher_no AND unit_id = istock_amt AND godown_id = iuser_id AND max_price = istock_refno::numeric;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN			--bulk select	
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id
			FROM public.item_master ITM
		 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITM.item_id
			WHERE ITM.status = true
				AND ITM.item_status = true
				AND (ivoucher_no = 0 OR ITM.item_group_id = ivoucher_no)
				AND (icompany_id = 0 OR ITM.item_category = icompany_id)
				AND (iuser_id = 0 OR ITM.item_section = iuser_id)
				AND (istock_refno::int = 0 OR ITM.supplier_id = istock_refno::int)
			ORDER BY ITM.item_ename;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;


--function fcompany master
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
	inegstk_apl boolean DEFAULT NULL::boolean,
	iprefix_code character varying DEFAULT NULL::character varying,
	isms_apl boolean DEFAULT NULL::boolean)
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
				einvoice_incl_eway, eway_intra_apl, eway_intra_limit, negstk_apl, prefix_code, nrm_user_apl, sms_applicable)
				VALUES (icomp_name, icomp_address1, icomp_address2, icomp_address3, icomp_tname,
						icomp_taddress1, icomp_taddress2, icomp_taddress3, icomp_short, icomp_tel,
						icomp_phone, icomp_mail, istate_name, true, iwebsite_name, icomp_gst_no, icomp_pin,
						istate_code, istylesheet_id, ibank_id, igst_applicable, itcs_applicable,
						ibill_greeting, icomp_default, ifssai_no, ipan_no, iprice_fixing, ieinvoice_applicable, ' ',
					    ieinvoice_date, ieway_applicable, ieway_date, ieway_inter_limit, ieinvoice_incl_eway,
					   	ieway_intra_apl, ieway_intra_limit, inegstk_apl, iprefix_code, true, isms_apl) RETURNING comp_id INTO icomp_id;
						
			SELECT style_id INTO ibank_id FROM print_styles WHERE voucher_code = 5 LIMIT 1;
			PERFORM public.fsales_categories(iflag:=1, icategory_name:='Default Sale Category', icategory_short:='',
											 icategory_status:='Y', icategory_group:=icomp_id, icategory_config:='N',
											 iinvoice_print_copies:=1, iinvoice_crprint_copies:=1,
											 iinvoice_no_type:='Continuous', istarting_billno:=-1,
											 iinvoice_print_style:=ibank_id,
											 iprint_style:=concat(ibank_id,',',ibank_id,',',ibank_id, ',',ibank_id));
											 
			SELECT coalesce(max(year_id),0)+1 INTO ibank_id FROM public.fiscal_years;
			--SELECT date_part('year', current_date) INTO istylesheet_id;
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id, voucher_no, cheques)
				(SELECT ibank_id, year_name, begin_date, end_date, icomp_id, null, null
					FROM public.fiscal_years WHERE year_id = ibank_id-1);
				/*VALUES (ibank_id, concat(istylesheet_id,'-', istylesheet_id+1),
						make_date(istylesheet_id,04,01), make_date(istylesheet_id+1,03,31), icomp_id, null, null);
						
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id, voucher_no, cheques)
				VALUES (ibank_id, concat(istylesheet_id,'-', istylesheet_id+1),
						make_date(istylesheet_id,04,01), make_date(istylesheet_id+1,03,31), icomp_id, null, null);*/
											 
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
					eway_intra_limit = ieway_intra_limit, negstk_apl = inegstk_apl, prefix_code = iprefix_code, sms_applicable = isms_apl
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

--DROP FUNCTION app_utils.fm_cust_item_discounts;
DROP FUNCTION app_utils.fm_cust_item_discounts;

CREATE OR REPLACE FUNCTION app_utils.fm_cust_item_discounts(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	iitem_id bigint DEFAULT NULL::bigint,
	iunit_id integer DEFAULT NULL::integer,
	ijson_data json DEFAULT NULL::json,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE
	jobj JSONB;
	jdetail JSONB;
	icursor refcursor DEFAULT 'cursor';

BEGIN
    IF (iflag = 1) THEN  			-- select item
        OPEN icursor FOR
		SELECT ITM.item_tname, ITM.item_code, ITM.item_ename, ITM.item_id, IUR.unit_id, UNIT.unit_desc, IUR.sales_pricea, IUR.max_price
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates IUR  ON IUR.item_id = ITM.item_id 
    						AND (CASE  WHEN iunit_id = 0 THEN IUR.unit_slno = 0  ELSE IUR.unit_id = iunit_id  END)
				 INNER JOIN public.units UNIT ON UNIT.unit_id = IUR.unit_id
			WHERE ITM.item_id = iitem_id;
        RETURN icursor;

    ELSIF (iflag = 2) THEN  		-- select bulk
        OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id
			FROM public.item_master ITEM
		 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITEM.item_id
			WHERE ITEM.status = true
				AND ITEM.item_status = true
				AND (iitem_id = 0 OR ITEM.item_group_id = iitem_id)
				AND (iunit_id = 0 OR ITEM.item_category = iunit_id)
				AND (ibranch_id = 0 OR ITEM.item_section = ibranch_id)
			ORDER BY ITEM.item_ename;
        RETURN icursor;
		
	ELSIF (iflag = 3) THEN		--select customer item rates
		OPEN icursor FOR
		SELECT IR.item_id, IR.unit_id, ITM.item_code, ITM.item_ename, ITM.item_tname, UN.unit_desc, CR.csr_disc_perc, CR.csr_disc_qty,
			   IR.sales_pricea, IR.max_price
			FROM public.cust_item_rates CR
				 INNER JOIN public.item_master ITM ON ITM.item_id = CR.csr_item_id
				 INNER JOIN public.item_unit_rates IR ON IR.item_id = CR.csr_item_id AND IR.unit_id = CR.csr_unit_id
			     INNER JOIN public.units UN ON UN.unit_id = IR.unit_id
			WHERE CR.csr_cust_id = iitem_id AND ITM.item_status = true
			ORDER BY ITM.item_ename;		
		RETURN icursor;
		
	ELSIF (iflag = 4) THEN		--update customer item rates
		jdetail := ijson_data->'rateJSON';
		
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
		LOOP
			IF EXISTS (SELECT 1 FROM public.cust_item_rates
								WHERE csr_cust_id = (jobj->>'CustId')::INT
					   				AND csr_item_id = (jobj->>'ItemId')::INT
					   				AND csr_unit_id = (jobj->>'UnitId')::INT)
			THEN
				UPDATE public.cust_item_rates
					SET csr_disc_perc = (jobj->>'DisPerc')::NUMERIC,
						csr_disc_qty = (jobj->>'DisQty')::NUMERIC,
						csr_item_rate = (jobj->>'Rate')::NUMERIC,
						csr_uploaded_at = NOW(),
						csr_uploaded_by = iuser_name,
						csr_active_status = true
					WHERE csr_cust_id = (jobj->>'CustId')::INT
						AND csr_item_id = (jobj->>'ItemId')::INT
						AND csr_unit_id = (jobj->>'UnitId')::INT;
						
			ELSE			
				INSERT INTO public.cust_item_rates(
					csr_branch_id, csr_comp_id, csr_cust_id, csr_item_id, csr_unit_id, csr_disc_perc, csr_disc_qty, csr_item_rate, csr_valid_from,
					csr_active_status, csr_uploaded_at, csr_uploaded_by)
					VALUES (ibranch_id, icomp_id, (jobj->>'CustId')::INT, (jobj->>'ItemId')::INT, (jobj->>'UnitId')::INT, (jobj->>'DisPerc')::NUMERIC,
							(jobj->>'DisQty')::NUMERIC, (jobj->>'Rate')::NUMERIC, NOW(), TRUE, NOW(), iuser_name);
			END IF;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 5) THEN			--select customer
		OPEN icursor FOR
		SELECT cust_id, cust_ename, cust_eadd2 FROM public.customers WHERE cust_id = ibranch_id;
		RETURN icursor;
		
	ELSIF (iflag = 6) THEN			--select item
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, IUR.max_price, IUR.sales_pricea, ITM.item_ename, UN.unit_desc
			FROM public.item_unit_rates IUR
				 INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
				 INNER JOIN public.units UN ON UN.unit_id = IUR.unit_id
			WHERE IUR.serial_id = ibranch_id;
		RETURN icursor;
		
	ELSIF (iflag = 7) THEN			--select cust item disc
		OPEN icursor FOR
		SELECT csr_item_rate, csr_disc_perc, csr_disc_qty
			FROM public.cust_item_rates
			WHERE csr_cust_id = ibranch_id
				AND csr_item_id = iitem_id
				AND csr_unit_id = iunit_id;
		RETURN icursor;
		
	ELSIF (iflag = 8) THEN			--delete entry
		DELETE FROM public.cust_item_rates
			WHERE csr_cust_id = ibranch_id
				AND csr_item_id = iitem_id
				AND csr_unit_id = iunit_id;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
    ELSIF (iflag = 9) THEN  		-- select bulk (customer discount master)
        OPEN icursor FOR
		SELECT CUS.cust_id, CUS.cust_ename, CUS.cust_eadd2, IR.item_id, IR.unit_id, IM.item_code, IM.item_ename, UN.unit_desc,
			   CIR.csr_disc_perc, CIR.csr_disc_qty, IR.sales_pricea, IR.max_price
			FROM public.customers CUS
		 		INNER JOIN public.item_unit_rates IR ON (iuser_name::int = 0 OR IR.serial_id = ANY(string_to_array(iuser_name, ',')::int[]))
				INNER JOIN public.units UN ON UN.unit_id = IR.unit_id
		 		INNER JOIN public.item_master IM ON IM.item_id = IR.item_id
		 		LEFT JOIN public.cust_item_rates CIR ON CIR.csr_cust_id = CUS.cust_id
														AND CIR.csr_item_id = IR.item_id
														AND CIR.csr_unit_id = IR.unit_id
			WHERE (iitem_id = 0 OR CUS.area_id = iitem_id)
				AND (iunit_id = 0 OR CUS.cust_id = iunit_id)
				AND (icomp_id = 1 OR CIR.csr_serial_id > 0)
				AND IM.item_status = true
			ORDER BY CUS.cust_ename, IM.item_ename;
        RETURN icursor;		
		
    END IF;

END;
$BODY$;



--add function app_utils.fx_sale_entry_bulk
CREATE OR REPLACE FUNCTION app_utils.fx_sale_entry_bulk(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	iitem_id bigint DEFAULT NULL::bigint,
	iunit_id integer DEFAULT NULL::integer,
	ijson_data json DEFAULT NULL::json,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE
	jobj JSONB;
	jdetail JSONB;
	jrctobj JSONB;
	jrctdetail JSONB;	
	icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) THEN			--select company
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) THEN		--select company bill series
		OPEN icursor FOR
		SELECT category_id, category_name
			FROM public.sales_categories
			WHERE category_group = ibranch_id AND category_status = 'Y'
			ORDER BY category_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN			--select godown
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE status = true ORDER BY godown_id;
		RETURN NEXT icursor;		
		

	ELSIF (iflag = 4) THEN			--select customer
		OPEN icursor FOR
		SELECT CUS.cust_id, CUS.cust_ename, CUS.cust_eadd1, CUS.cust_eadd2, CUS.cust_eadd3, CUS.cust_pin, CUS.gst_no, CUS.state_code,
			   CUS.state_name, CUS.gst_type, CUS.debit_days, CUS.price_level, ACC.balance
			FROM public.customers CUS
				 LEFT JOIN LATERAL (
					 SELECT SUM(CASE WHEN trans_type = 'P' THEN -payable  ELSE (payable + volume_disc) END ) AS balance
						FROM public.acc_pendings
						WHERE --branch_id = ibranch_id AND
							company_id = icomp_id 
							AND acc_year = iuser_name
							AND ledger_code = CUS.cust_id) ACC ON TRUE
			WHERE CUS.cust_id = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN		--select item
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, IUR.max_price, IUR.sales_pricea, IUR.cost_price, IUR.cost_wot,
			   ITM.item_ename, UN.unit_desc, CR.csr_disc_perc, CR.csr_disc_qty,
			   TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
			FROM
				public.item_unit_rates IUR
				INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
				INNER JOIN public.units UN ON UN.unit_id = IUR.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITM.tax_id
				LEFT JOIN public.cust_item_rates CR ON CR.csr_cust_id = ibranch_id
				 									AND CR.csr_item_id = IUR.item_id
													AND CR.csr_unit_id = IUR.unit_id
			WHERE IUR.serial_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) THEN		--Cash Tender Id
		OPEN icursor FOR
		SELECT tender_id, tender_name
			FROM public.tender_master
			WHERE active_status = true
			  	AND tender_type NOT IN (5, 6, 7, 8)	--Return(5), Loyalty(6), Temp Cr(7), Credit(8)
			ORDER BY display_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN		--tender detail
		OPEN icursor FOR
		SELECT * FROM public.tender_master WHERE tender_id = ibranch_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) THEN		--save 
		jobj := ijson_data->'CustJSON';
		FOR jdetail IN SELECT * FROM jsonb_array_elements(jobj::JSONB)
		LOOP
			IF ((jdetail->>'ItemsCount')::int > 0) THEN
				--generate sales
				PERFORM public.fsales(
					iflag=>1,
					icompany_id=>(jdetail->>'CompId')::int,
					ibranch_id=>ibranch_id,
			  		itenant_id=>0,
					iacc_year=>iacc_year,
					ivoucher_no=>0,
					isale_date=>(jdetail->>'Date')::timestamp without time zone,
					isale_no=>0,
					isale_cust_id=>(jdetail->>'CustId')::int,
					icust_name=>(jdetail->>'CustName'),
					icust_address=>(jdetail->>'CustAdd1'),
					icust_place=>(jdetail->>'CustAdd2'),
					icust_phone=>''::varchar,
					icust_gstno=>(jdetail->>'CustGSTIN'),
					iso_id=>0,
					iso_no=>0,
					iso_date=>('2000/01/01'::date),
					isale_category=>(jdetail->>'SalCat')::int,
					iprice_level=>(jdetail->>'PriceLvl')::int,
					iuser_refno=>''::varchar,
					iuser_date=>('2000/01/01'::date),
					ibill_refno=>''::varchar,
					iorder_type=>'Direct',
					isale_type=>'Credit',
					idue_days=>(jdetail->>'CrDays')::int,
					isalesman_id=>''::varchar,
					iloadman_id=>''::varchar,
					idriver_id=>''::varchar,
					isupervisor_id=>''::varchar,
					ivehicle_id=>''::varchar,
					ivehicle_no=>''::varchar,
					ivehicle_tripno=>0,
					ienable_loading=>FALSE,
					ienable_unloading=>FALSE,
					ienable_freight=>FALSE,
					ienable_loyalty=>FALSE,
					ienable_promotion=>FALSE,
					ienable_commision=>FALSE,
					iitems_count=>(jdetail->>'ItemsCount')::int,
					ibags_count=>(jdetail->>'BagsCount')::numeric,
					igross_amt=>(jdetail->>'Gross')::numeric,
					iitem_disc_amt=>(jdetail->>'ItemDisc')::numeric,
					iitem_sch_disc=>0.00,
					ibill_sch_disc=>0.00,
					iitem_tax_amt=>(jdetail->>'TaxAmt')::numeric,
					icess_amt=>(jdetail->>'CessAmt')::numeric,
					iitem_cooly=>0.00,
					iitem_freight=>0.00,
					icash_disc_perc=>0.00,
					icash_disc_amt=>0.00,
					ifree_disc_amt=>0.00,
					ifreight_charge=>0.00,
					iloading_charge=>0.00,
					iother_charge=>0.00,
					iround_off=>(jdetail->>'RoundOff')::numeric,
					ibill_amt=>(jdetail->>'BillAmt')::numeric,
					icredit_amount=>(jdetail->>'BillAmt')::numeric,
					isale_profit=>(jdetail->>'ProfitAmt')::numeric,
					idisc_brands=>''::varchar,
					icash_amount=>0.00,
					ibank_amount=>0.00,				
					ibank_account=>0,
					--ibill_del=
					iuser_id=>(jdetail->>'UserId')::int,
					iuser_name=>iuser_name,
					icounter=>(jdetail->>'Counter'),
					iregional=>TRUE,
					iremarks=>(jdetail->>'Notes'),
					isurcharge_amt=>0.00,
					isession_id=>(jdetail->>'SessId')::bigint,
					itender_amt=>0.00,
					irefund_amt=>0.00,
					itcs_perc=>0.00,
					itcs_amt=>0.00,
					itotal_weight=>0.00,
					igst_type=>(jdetail->>'GstType'),
					istate_code=>(jdetail->>'StCode'),
					ipacked_by=>''::varchar,
					iedit_remarks=>''::varchar,
					idoc_type=>(jdetail->>'DocType'),
					itmpcredit_detail=>''::varchar,
					iagent_id=>0,
					iagent_comm_amt=>0.00,
					ijson_data=>(jdetail->>'SaleDataJson')::json,
					iclose_cur=>TRUE);		
			END IF;
			
			jrctobj := jdetail->'ReceiptJson';
			FOR jrctdetail IN SELECT * FROM jsonb_array_elements(jrctobj::JSONB)
			LOOP
				--insert receipt
				PERFORM app_utils.fx_customer_receipt(
					iflag=>5,
					ibranch_id=>ibranch_id,
					itenant_id=>0,
					iacc_year=>iacc_year,
					icompany_id=>(jrctdetail->>'CompId')::int,
					ivoucher_no=>0,
					ivoucher_date=>(jrctdetail->>'Date')::timestamp without time zone,
					ibill_date=>(jrctdetail->>'Date')::timestamp without time zone,
					--ireceipt_type=>'',
					ivoucher_refno=>'',
					iuser_refno=>'',
					iemployee_id=>(jrctdetail->>'EmpId'),
					itender_id=>(jrctdetail->>'TndrId')::int,
					itender_type=>(jrctdetail->>'TndrType')::int,
					iledger_code=>(jrctdetail->>'CustId')::bigint,
					iopp_ledger_code=>(jrctdetail->>'PayAcc')::bigint,
					iadjust_mode=>'Auto',
					ivoucher_amount=>(jrctdetail->>'ReceiptAmt')::numeric,
					iadvance_amount=>0.00,
					itds_amount=>0.00,
					irefund_amt=>0.00,
					ipayment_mode=>(jrctdetail->>'Mode'),
					iremarks=>'',
					ijson_data=>(jrctdetail->>'JsonData')::JSON,
					iuser_id=>(jrctdetail->>'UserId')::int,
					icounter=>(jrctdetail->>'Counter'),
					iregional=>TRUE,
					isession_id=>(jrctdetail->>'SessId')::bigint,
					ilog_remarks=>'',
					iweb_rctid=>0,
					iuser_name=>(jrctdetail->>'UserName'),
					iauto_adjust=>TRUE);
					
				CLOSE icursor;
			END LOOP;
			
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9) THEN			--select salesman list
		OPEN icursor FOR
		SELECT emp_id, emp_name FROM public.employee_master WHERE status = true ORDER BY emp_name;
		RETURN NEXT icursor;
		
    END IF;

END;
$BODY$;


--fx_customer_receipt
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
			CASE WHEN iregional THEN LGR.ledger_tadd2 ELSE LGR.ledger_eadd2 END AS ledger_place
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
				AND (ibranch_id = 0 OR tender_type = ibranch_id)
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
		/*UPDATE public.web_receipts
			SET status = false,
				user_id = iuser_id,
				user_date = ivoucher_date
			WHERE receipt_id = iweb_rctid;*/
			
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
						item->>'Bank', item->>'CardNo', (item->>'Date')::DATE, NULL, NULL, NULL, NULL, 'N',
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
			
		IF (ivoucher_amount != iadvance_amount) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;
		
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
		
	END IF;
		
END;
$BODY$;



--function fgstr1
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
				SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND 
				(SAL.state_code = COMP.state_code OR (SAL.state_code != COMP.state_code));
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
		SELECT json_strip_nulls(json_build_object('gstin', igstn_no, 'fp', to_char(ifrom_date,'MMyyyy'), 'version', 'GST3.2.2', 'hash', 'hash',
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
								WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.gst_type = 'Regular' AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true AND SAL.item_tax_amt != 0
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
						SELECT CUST.gst_no, json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'pos', SR.state_code, 'rchrg', 'N', 'inv_typ', 'R', 'itms', SRD.inv_items)) AS sub_task
							FROM public.sales_return SR
				 				 INNER JOIN public.customers CUST ON CUST.cust_id = SR.sr_cust_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('num', (SRDET.item_tax_perc*100)+1, 'itm_det', SRDET.item_det)) AS inv_items
					 					FROM (
											SELECT SRITEM.item_tax_perc, json_strip_nulls(json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'camt', SUM(SRITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SRITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2))) AS item_det
												FROM (
													SELECT DISTINCT item_slno, item_tax_perc, item_gross_amt, NULLIF(cgst_amt,0) AS cgst_amt, NULLIF(sgst_amt,0) AS sgst_amt, NULLIF(igst_amt,0) AS igst_amt, cess_amt
									  					FROM public.sale_return_details
					 									WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 					GROUP BY SRITEM.item_tax_perc
										ORDER BY SRITEM.item_tax_perc) SRDET
				 				  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type = 'Regular' AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true AND (SR.item_tax_amt > 0 OR SR.cess_amt > 0)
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
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type != 'Regular' AND COMP.state_code != SR.state_code AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true AND (SR.item_tax_amt > 0 OR SR.cess_amt > 0)),
			'nil', (
				WITH NILRATE AS (
					SELECT
						json_build_object('sply_ty', 'INTRB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code != SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2B, 
						json_build_object('sply_ty', 'INTRAB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code = SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2B,
						json_build_object('sply_ty', 'INTRB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code != SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2C,
    					json_build_object('sply_ty', 'INTRAB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code = SD.comp_state_code AND SD.item_tax_perc = 0 THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2C
						FROM (
							SELECT DISTINCT SAL.voucher_no, SD.item_slno, SD.net_amount, SAL.gst_type, SAL.state_code, COMP.state_code AS comp_state_code, SD.item_tax_perc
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
				SELECT json_build_object(
    				'hsn_b2b', (
        				SELECT json_agg(b2b_data)
        					FROM (
            					SELECT json_build_object(
                					'num', row_number() OVER (),
                					'hsn_sc', SD.item_com_code,
									'desc', SD.hsn_sac_desc,
                					'uqc', split_part(SD.unit_code,'-',1),
                					'qty', SUM(SD.item_qty)::DECIMAL(15,2),
                					'rt', SD.item_tax_perc,
                					'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2),
                					'iamt', SUM(SD.igst_amt)::DECIMAL(15,2),
                					'samt', SUM(SD.sgst_amt)::DECIMAL(15,2),
                					'camt', SUM(SD.cgst_amt)::DECIMAL(15,2),
                					'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)
            					) AS b2b_data
            					FROM (
                					SELECT SD.voucher_no, SD.item_slno, ITEM.item_com_code,
                       					SUM(CASE WHEN ITEM.service_item THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty,
										SD.item_tax_perc, SD.net_amount, SD.item_gross_amt,
                       					SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt,
                       					CASE WHEN ITEM.service_item THEN 'NA-NA' ELSE UNIT.unit_code END AS unit_code, HSN.hsn_sac_desc
                					FROM public.sale_details SD
                						INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
                						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
										LEFT JOIN public.item_hsn_master HSN ON HSN.hsn_sac_code = ITEM.item_com_code
									WHERE SAL.acc_year = iacc_year
                  						AND SD.acc_year = iacc_year
                  						AND SAL.gst_type = 'Regular'
                  						AND SAL.company_id = icompany_id
										AND SAL.status = true
                  						AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date
                					GROUP BY SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount,
                         				SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt,
										SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item, HSN.hsn_sac_desc
            					) SD
            				GROUP BY SD.item_com_code, SD.item_tax_perc, SD.unit_code, SD.hsn_sac_desc
						) b2b
					),
    
    			'hsn_b2c', (
        			SELECT json_agg(b2c_data)
        				FROM (
            				SELECT json_build_object(
                					'num', row_number() OVER (),
									'hsn_sc', SD.item_com_code,
									'desc', SD.hsn_sac_desc,
                					'uqc', split_part(SD.unit_code,'-',1),
                					'qty', SUM(SD.item_qty)::DECIMAL(15,2),
                					'rt', SD.item_tax_perc,
                					'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2),
                					'iamt', SUM(SD.igst_amt)::DECIMAL(15,2),
									'samt', SUM(SD.sgst_amt)::DECIMAL(15,2),
                					'camt', SUM(SD.cgst_amt)::DECIMAL(15,2),
                					'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)
            					) AS b2c_data
            					FROM (
                					SELECT SD.voucher_no, SD.item_slno, ITEM.item_com_code,
                       					SUM(CASE WHEN ITEM.service_item THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty,
                       					SD.item_tax_perc, SD.net_amount, SD.item_gross_amt,
                       					SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt,
                       					CASE WHEN ITEM.service_item THEN 'NA-NA' ELSE UNIT.unit_code END AS unit_code, HSN.hsn_sac_desc
                					FROM public.sale_details SD
										INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
                						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
										LEFT JOIN public.item_hsn_master HSN ON HSN.hsn_sac_code = ITEM.item_com_code
                					WHERE SAL.acc_year = iacc_year
                  						AND SD.acc_year = iacc_year
                  						AND SAL.gst_type != 'Regular'
										AND SAL.company_id = icompany_id
                  						AND SAL.status = true
                  						AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date
                					GROUP BY SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount,
										SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt,
                         				SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item, HSN.hsn_sac_desc
            					) SD
							GROUP BY SD.item_com_code, SD.item_tax_perc, SD.unit_code, SD.hsn_sac_desc
        				) b2c
    				)
				) 
			)
		));
		RETURN icursor;
		
	ELSIF (iflag = 9)	--select gstno
	THEN
		OPEN icursor FOR
		SELECT comp_name, comp_gst_no FROM companys WHERE comp_id = icompany_id;
		RETURN icursor;
		
	END IF;
END;
$BODY$;


ALTER TABLE public.line_colln
    ADD COLUMN colln_jsdata json;
ALTER TABLE public.line_colln
    ADD COLUMN colln_branch_id integer;
    
ALTER TABLE public.line_colln_detail
    ADD COLUMN bill_jsdata json;
    
    
--update grid query 748
UPDATE public.grid_details SET grid_sql = $$SELECT
	cust_id, cust_ename, cust_eadd2, cust_short
FROM
	public.customers
WHERE
	status = true
	AND active_status = true
	AND (:ibeat_id = 0 OR area_id = :ibeat_id)
ORDER BY
	cust_ename;$$
WHERE grid_id = 748;



--update grid query 749
UPDATE public.grid_details SET grid_sql = $$SELECT
	CUST.cust_id,
	CASE WHEN :iregional THEN CUST.cust_tname ELSE CUST.cust_ename END, 
	CASE WHEN :iregional THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END,
	CUST.cust_phone1,
	CUST.cust_phone2,
	SUM(INV.balance) filter (where current_date > INV.due_date) AS due_balance,
	COUNT(INV.*) filter (where current_date > INV.due_date AND INV.balance > 0) AS due_bills,
	SUM(INV.balance) AS total_balance, COUNT(INV.*) filter (where INV.balance != 0) AS total_bills,
	max(current_date - INV.bill_date) filter (where INV.balance > 0) AS days
FROM (
	SELECT
		ACC.origin_voucher,
		ACC.ledger_code,
		ACC.bill_date,
		ACC.due_date,
		SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance
	FROM
		public.acc_pendings ACC
		INNER JOIN public.customers CUST ON CUST.cust_id = ACC.ledger_code
	WHERE
		ACC.branch_id = :ibranch_id
		AND ACC.acc_year = ':iacc_year'
		AND CUST.area_id = :ibeat_id
		AND ( (:icompany_id = 0 AND ACC.company_id > 0) OR (ACC.company_id = :icompany_id) )
		AND ACC.ledger_code NOT IN (:iskip_ledgers)
	GROUP BY
		ACC.origin_voucher,
		ACC.ledger_code,
		ACC.bill_date,
		ACC.due_date
	) INV
	INNER JOIN public.customers CUST ON CUST.cust_id = INV.ledger_code
GROUP BY
	CUST.cust_id, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.cust_phone2
ORDER BY
	CUST.cust_ename$$
WHERE grid_id = 749;
       

	
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (227, 60, $$What's App Configuration$$, NULL, FALSE, 0.5, NULL, NULL, TRUE, NULL);		
	


--add grid 799
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (799, $$CUSTOMER RECEIPTS LIST$$, null, $$SELECT
	TRX.avt_vchr_no,
	TRX.avt_comp_id,
	TRX.avt_vchr_date,
	TRX.avt_vchr_refno,
	LGR.ledger_ename,
	TRX.avt_pay_mode,
	TRX.avt_vchr_amount,
	TRX.avt_created_by,
	TRX.avt_wapp_status,
	TRX.avt_sms_status,
	TRX.avt_print_count
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TRX.avt_lgr_code
	--INNER JOIN public.tender_master TNDR ON TNDR.tender_id = TRX.avt_tender_id
WHERE
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icompany_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_type = 2
	AND TRX.avt_vchr_date::date BETWEEN ':ifrom_date' AND ':ito_date'
ORDER BY 
	TRX.avt_vchr_date DESC;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	0,	$$Text$$,	$$#$$,	6.76,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	2,	$$Text$$,	$$Date$$,	13.51,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	3,	$$Text$$,	$$Refno$$,	9.91,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	4,	$$Text$$,	$$Customer$$,	24.14,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	5,	$$Text$$,	$$Mode$$,	14.41,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	6,	$$NumericTS$$,	$$Amount$$,	11.17,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	7,	$$Text$$,	$$User$$,	8.65,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	8,	$$Text$$,	$$W.App$$,	10.54,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	9,	$$Text$$,	$$SMS$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	799,	10,	$$Text$$,	$$Prints$$,	10.00,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	

