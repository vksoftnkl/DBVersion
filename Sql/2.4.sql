--add table voucher_taxdtl

CREATE TABLE public.voucher_taxlog
(
    tax_tra_id bigserial NOT NULL,
    tax_tra_date timestamp without time zone,
    tax_acc_year character(9) COLLATE pg_catalog."default",
    tax_vch_code integer NOT NULL,
    tax_vch_no bigint NOT NULL,
    tax_company_id integer NOT NULL,
    tax_ldgr_code integer NOT NULL,
    tax_ldgr_name character varying COLLATE pg_catalog."default",
    tax_ldgr_gstin character varying COLLATE pg_catalog."default",
    tax_ldgr_ecomm_gstin character varying COLLATE pg_catalog."default",
    tax_gst_type character varying COLLATE pg_catalog."default",
    tax_stcd character varying COLLATE pg_catalog."default",
    tax_cerdit_type integer NOT NULL,
    tax_inv_type character varying COLLATE pg_catalog."default",
    tax_doc_type character varying COLLATE pg_catalog."default",
    tax_inv_no character varying COLLATE pg_catalog."default" NOT NULL,
    tax_inv_date timestamp without time zone NOT NULL,
    tax_vch_date timestamp without time zone NOT NULL,
    tax_vch_refno character varying COLLATE pg_catalog."default" NOT NULL,
    tax_note_no character varying COLLATE pg_catalog."default",
    tax_note_date timestamp without time zone,
    tax_note_reason character varying COLLATE pg_catalog."default",
    tax_rev_chrg character(1) COLLATE pg_catalog."default" NOT NULL,
    tax_taxable_val numeric NOT NULL,
    tax_rate numeric NOT NULL,
    tax_cgst_val numeric NOT NULL,
    tax_sgst_val numeric NOT NULL,
    tax_igst_val numeric NOT NULL,
    tax_cess_val numeric NOT NULL,
    tax_inv_val numeric NOT NULL,
    tax_other_val numeric,
    tax_adv_val numeric,
    tax_adv_adj_val numeric,
    tax_row_slno integer NOT NULL,
    tax_item_id integer,
    tax_unit_id integer,
    tax_item_qty numeric,
    tax_hsnno character varying COLLATE pg_catalog."default",
    tax_item_desc character varying COLLATE pg_catalog."default",
    tax_service_item character(1) COLLATE pg_catalog."default" NOT NULL,
    tax_exp_type integer,
    tax_exp_shipbillno character varying COLLATE pg_catalog."default",
    tax_exp_shipdate timestamp without time zone,
    tax_exp_portno character varying COLLATE pg_catalog."default",
    tax_status boolean NOT NULL,
    CONSTRAINT fkey_vtax_comp FOREIGN KEY (tax_company_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_vtax_item FOREIGN KEY (tax_item_id, tax_unit_id)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_vtax_ledger FOREIGN KEY (tax_ldgr_code)
        REFERENCES public.acc_ledgers (ledger_code) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_vtax_type FOREIGN KEY (tax_vch_code)
        REFERENCES public.acc_voucher_types (voucher_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
) PARTITION BY LIST (tax_acc_year) ;

ALTER TABLE public.voucher_taxlog
    OWNER to postgres;
-- Index: idx_fkey_vtax_comp

-- DROP INDEX public.idx_fkey_vtax_comp;

CREATE INDEX idx_fkey_vtax_comp
    ON public.voucher_taxlog USING btree
    (tax_company_id ASC NULLS LAST);
-- Index: idx_fkey_vtax_item

-- DROP INDEX public.idx_fkey_vtax_item;

CREATE INDEX idx_fkey_vtax_item
    ON public.voucher_taxlog USING btree
    (tax_item_id ASC NULLS LAST, tax_unit_id ASC NULLS LAST);
-- Index: idx_fkey_vtax_ledger

-- DROP INDEX public.idx_fkey_vtax_ledger;

CREATE INDEX idx_fkey_vtax_ledger
    ON public.voucher_taxlog USING btree
    (tax_ldgr_code ASC NULLS LAST);
-- Index: idx_fkey_vtax_type

-- DROP INDEX public.idx_fkey_vtax_type;

CREATE INDEX idx_fkey_vtax_type
    ON public.voucher_taxlog USING btree
    (tax_vch_code ASC NULLS LAST);

-- Partitions SQL

CREATE TABLE public.voucher_taxlog_2020_2021 PARTITION OF public.voucher_taxlog
    FOR VALUES IN ('2020-2021');

CREATE TABLE public.voucher_taxlog_2021_2022 PARTITION OF public.voucher_taxlog
    FOR VALUES IN ('2021-2022');
    
CREATE TABLE public.voucher_taxlog_2022_2023 PARTITION OF public.voucher_taxlog
    FOR VALUES IN ('2022-2023');


CREATE TABLE public.voucher_taxdtl
(
    vtdtl_tra_id bigserial NOT NULL,
    vtdtl_tra_date timestamp without time zone,
    vtdtl_acc_year character(9) COLLATE pg_catalog."default",
    vtdtl_vch_code integer NOT NULL,
    vtdtl_vch_no bigint NOT NULL,
    vtdtl_comp_id integer NOT NULL,
    vtdtl_row_slno integer NOT NULL,
    vtdtl_item_id integer,
    vtdtl_unit_id integer,
    vtdtl_qty numeric,
    vtdtl_rate numeric,
    vtdtl_btax_rate numeric,
    vtdtl_taxable numeric,
    vtdtl_tax_rate numeric,
    vtdtl_cgst_val numeric,
    vtdtl_sgst_val numeric,
    vtdtl_igst_val numeric,
    vtdtl_cess_perc numeric,
    vtdtl_cess_val numeric,
    vtdtl_total numeric,
    vtdtl_status boolean NOT NULL,
    CONSTRAINT fkey_vtdtl_comp FOREIGN KEY (vtdtl_comp_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_vtdtl_item FOREIGN KEY (vtdtl_item_id, vtdtl_unit_id)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_vtdtl_type FOREIGN KEY (vtdtl_vch_code)
        REFERENCES public.acc_voucher_types (voucher_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
) PARTITION BY LIST (vtdtl_acc_year) ;

ALTER TABLE public.voucher_taxdtl
    OWNER to postgres;
-- Index: idx_fkey_vtdtl_comp

-- DROP INDEX public.idx_fkey_vtdtl_comp;

CREATE INDEX idx_fkey_vtdtl_comp
    ON public.voucher_taxdtl USING btree
    (vtdtl_comp_id ASC NULLS LAST);
-- Index: idx_fkey_vtdtl_item

-- DROP INDEX public.idx_fkey_vtdtl_item;

CREATE INDEX idx_fkey_vtdtl_item
    ON public.voucher_taxdtl USING btree
    (vtdtl_item_id ASC NULLS LAST, vtdtl_unit_id ASC NULLS LAST);
-- Index: idx_fkey_vtdtl_type

-- DROP INDEX public.idx_fkey_vtdtl_type;

CREATE INDEX idx_fkey_vtdtl_type
    ON public.voucher_taxdtl USING btree
    (vtdtl_vch_code ASC NULLS LAST);

-- Partitions SQL

CREATE TABLE public.voucher_taxdtl_2020_2021 PARTITION OF public.voucher_taxdtl
    FOR VALUES IN ('2020-2021');

CREATE TABLE public.voucher_taxdtl_2021_2022 PARTITION OF public.voucher_taxdtl
    FOR VALUES IN ('2021-2022');
    
CREATE TABLE public.voucher_taxdtl_2022_2023 PARTITION OF public.voucher_taxdtl
    FOR VALUES IN ('2022-2023');
    
    --sales
INSERT INTO public.voucher_taxlog(
	tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code, tax_gst_type, 
	tax_stcd, tax_cerdit_type, tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no,
	tax_note_date, tax_rev_chrg, tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, 
	tax_cess_val, tax_inv_val, tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_service_item, tax_status)
(SELECT
	SAL.sale_date, SAL.acc_year, 5, SAL.voucher_no, SAL.company_id, SAL.sale_cust_id, SAL.gst_type, 
	SAL.state_code, -1, SAL.bill_refno, SAL.sale_date, SAL.sale_date, SAL.bill_refno, NULL, NULL, 'N', 
	SD.item_gross_amt, SD.item_tax_perc, SD.cgst_amt, SD.sgst_amt, SD.igst_amt,
	SD.cess_amt, SAL.bill_amt, SD.item_slno, SD.item_id, SD.unit_id, SUM(SD.item_qty), 'N', true
FROM
	sales SAL
	INNER JOIN sale_details SD ON SD.voucher_no = SAL.voucher_no
WHERE
	SAL.status = true
GROUP BY
	SAL.sale_date, SAL.acc_year, SAL.voucher_no, SAL.company_id, SAL.sale_cust_id, SAL.gst_type, 
	SAL.state_code, SAL.bill_refno, SAL.sale_date, SAL.sale_date, SAL.bill_refno, 
	SD.item_gross_amt, SD.item_tax_perc, SD.cgst_amt, SD.sgst_amt, SD.igst_amt,
	SD.cess_amt, SAL.bill_amt, SD.item_slno, SD.item_id, SD.unit_id
ORDER BY
	SAL.voucher_no, SD.item_slno);


--sales_return
INSERT INTO public.voucher_taxlog(
	tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code, tax_gst_type, 
	tax_stcd, tax_cerdit_type, tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, 
	tax_note_date, tax_rev_chrg, tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, 
	tax_cess_val, tax_inv_val, tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_service_item, tax_status)
(SELECT
	SR.sr_date, SR.acc_year, 6, SR.voucher_no, SR.company_id, SR.sr_cust_id, SR.gst_type, 
	SR.state_code, 1, SR.sale_refno, SR.sale_date, SR.sr_date, SR.return_refno, SR.return_refno, SR.sr_date, 'N', 
	SRD.item_gross_amt, SRD.item_tax_perc, SRD.cgst_amt, SRD.sgst_amt, SRD.igst_amt,
	SRD.cess_amt, SR.sr_amount, SRD.item_slno, SRD.item_id, SRD.unit_id, SUM(SRD.item_qty), 'N', true
FROM
	sales_return SR		
	INNER JOIN sale_return_details SRD ON SRD.voucher_no = SR.voucher_no	
WHERE
	SR.status = true
GROUP BY
	SR.sr_date, SR.acc_year, SR.voucher_no, SR.company_id, SR.sr_cust_id, SR.gst_type, 
	SR.state_code, SR.sale_refno, SR.sale_date, SR.sr_date, SR.return_refno, SR.return_refno, SR.sr_date, 
	SRD.item_gross_amt, SRD.item_tax_perc, SRD.cgst_amt, SRD.sgst_amt, SRD.igst_amt,
	SRD.cess_amt, SR.sr_amount, SRD.item_slno, SRD.item_id, SRD.unit_id
ORDER BY
	SR.voucher_no, SRD.item_slno);
	

--purchases
INSERT INTO public.voucher_taxlog(
	tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code, tax_gst_type, 
	tax_stcd, tax_cerdit_type, tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, 
	tax_note_date, tax_rev_chrg, tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, 
	tax_cess_val, tax_inv_val, tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_service_item, tax_status) 
(SELECT
	PUR.pur_date, PUR.acc_year, 3, PUR.voucher_no, PUR.company_id, PUR.pur_supplier, NULL, 
	NULL, 1, PUR.invoice_no, PUR.invoice_date, PUR.pur_date, PUR.pur_no, NULL, NULL, 'N', 
	PD.gross_amt, PD.tax_perc, PD.cgst_amt, PD.sgst_amt, PD.igst_amt,
	coalesce(PD.cess_amt,0), PUR.payable_amt, coalesce(PD.item_slno,1), PD.item_id, PD.unit_id, SUM(PD.recd_qty), 'N', true
FROM
	purchases PUR		
	INNER JOIN purchase_details PD ON PD.voucher_no = PUR.voucher_no	
WHERE
	PUR.status = true
GROUP BY
	PUR.pur_date, PUR.acc_year, PUR.voucher_no, PUR.company_id, PUR.pur_supplier, PUR.invoice_no, 
 	PUR.invoice_date, PUR.pur_date, PUR.pur_no, PD.gross_amt, PD.tax_perc, PD.cgst_amt, PD.sgst_amt, 
 	PD.igst_amt, PD.cess_amt, PUR.payable_amt, PD.item_slno, PD.item_id, PD.unit_id
ORDER BY
	PUR.voucher_no, PD.item_slno);
	
	
--purchase_return
INSERT INTO public.voucher_taxlog(
	tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code, tax_gst_type, 
	tax_stcd, tax_cerdit_type, tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, 
	tax_note_date, tax_rev_chrg, tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, 
	tax_cess_val, tax_inv_val, tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_service_item, tax_status)	
(SELECT
	PR.pr_date, PR.acc_year, 4, PR.voucher_no, PR.company_id, PR.pr_supplier, null, 
	null, -1, PR.invoice_no, PR.invoice_date, PR.pr_date, PR.pr_refno, PR.pr_refno, PR.pr_date, 'N', 
	PRD.gross_amt, PRD.tax_perc, PRD.cgst_amount, PRD.sgst_amount, PRD.igst_amount,
	PRD.cess_amount, PR.pr_payable, PRD.item_slno, PRD.item_id, PRD.unit_id, SUM(PRD.pr_qty), 'N', true
FROM
	purchase_return PR		
	INNER JOIN purchase_return_details PRD ON PRD.voucher_no = PR.voucher_no	
WHERE
	PR.status = true
GROUP BY
	PR.pr_date, PR.acc_year, PR.voucher_no, PR.company_id, PR.pr_supplier, 
	PR.invoice_no, PR.invoice_date, PR.pr_date, PR.pr_refno, PR.pr_refno, PR.pr_date, 
	PRD.gross_amt, PRD.tax_perc, PRD.cgst_amount, PRD.sgst_amount, PRD.igst_amount,
	PRD.cess_amount, PR.pr_payable, PRD.item_slno, PRD.item_id, PRD.unit_id  
ORDER BY
	PR.voucher_no, PRD.item_slno);
	

update voucher_taxlog set tax_service_item = 'Y' from item_master where tax_item_id = item_id and service_item = true;    

	



ALTER TABLE public.purchase_details
    ADD COLUMN stk_avg_cost numeric;
	
ALTER TABLE public.purchase_details
    ADD COLUMN calc_avg_cost numeric;
    
UPDATE stocks SET cost_price = 0 WHERE cost_price is null;

ALTER TABLE public.stocks ALTER COLUMN cost_price SET NOT NULL;


ALTER TABLE public.acc_ledgers
    ADD COLUMN ecommerce_gstin character varying DEFAULT NULL;
    
ALTER TABLE public.quotations
    ADD COLUMN cust_stcd character varying;
	
ALTER TABLE public.quotations
    ADD COLUMN cust_stnam character varying;
	
ALTER TABLE public.quotations
    ADD COLUMN cgst_val numeric;
	
ALTER TABLE public.quotations
    ADD COLUMN sgst_val numeric;
	
ALTER TABLE public.quotations
    ADD COLUMN igst_val numeric;       
    
UPDATE public.quotations SET cust_stcd = '33', cust_stnam = 'Tamil Nadu', cgst_val = (item_tax_amt/2)::decimal(15,2), sgst_val = (item_tax_amt/2)::decimal(15,2), igst_val = 0; 
ALTER TABLE public.quotations ALTER COLUMN cust_stcd SET DEFAULT NOT NULL;
ALTER TABLE public.quotations ALTER COLUMN cust_stnam SET DEFAULT NOT NULL;

ALTER TABLE public.quote_details
    ADD COLUMN cgst_perc numeric;
	
ALTER TABLE public.quote_details
    ADD COLUMN cgst_val numeric;
	
ALTER TABLE public.quote_details
    ADD COLUMN sgst_perc numeric;	
	
ALTER TABLE public.quote_details
    ADD COLUMN sgst_val numeric;
	
ALTER TABLE public.quote_details
    ADD COLUMN igst_perc numeric;	
	
ALTER TABLE public.quote_details
    ADD COLUMN igst_val numeric; 
   
UPDATE public.quote_details SET cgst_perc = (item_tax_perc/2)::decimal(15,2), cgst_val = (item_tax_amt/2)::decimal(15,2), sgst_perc = (item_tax_perc/2)::decimal(15,2), sgst_val = (item_tax_amt/2)::decimal(15,2), igst_perc = 0, igst_val = 0;

ALTER TABLE public.sales
    ADD COLUMN cgst_val numeric;
	
ALTER TABLE public.sales
    ADD COLUMN sgst_val numeric;
	
ALTER TABLE public.sales
    ADD COLUMN igst_val numeric;
    
UPDATE public.sales SET cgst_val = SR.cgst_amt::decimal(15,2), sgst_val = SR.sgst_amt::decimal(15,2), igst_val = SR.igst_amt::decimal(15,2)
	FROM (
		SELECT SRD.voucher_no, SUM(SRD.cgst_amt) AS cgst_amt, SUM(SRD.sgst_amt) AS sgst_amt, SUM(SRD.igst_amt) AS igst_amt
		FROM (SELECT DISTINCT(item_slno), voucher_no, cgst_amt, sgst_amt, igst_amt
				FROM public.sale_details
				ORDER BY voucher_no, item_slno) SRD
			GROUP BY SRD.voucher_no) SR
	WHERE sales.voucher_no = SR.voucher_no;
    
ALTER TABLE public.sales_return
    ADD COLUMN cgst_val numeric;
	
ALTER TABLE public.sales_return
    ADD COLUMN sgst_val numeric;
	
ALTER TABLE public.sales_return
    ADD COLUMN igst_val numeric;   
    
UPDATE public.sales_return SET cgst_val = SR.cgst_amt::decimal(15,2), sgst_val = SR.sgst_amt::decimal(15,2), igst_val = SR.igst_amt::decimal(15,2)
	FROM (
		SELECT SRD.voucher_no, SUM(SRD.cgst_amt) AS cgst_amt, SUM(SRD.sgst_amt) AS sgst_amt, SUM(SRD.igst_amt) AS igst_amt
		FROM (SELECT DISTINCT(item_slno), voucher_no, cgst_amt, sgst_amt, igst_amt
				FROM public.sale_return_details
				ORDER BY voucher_no, item_slno) SRD
			GROUP BY SRD.voucher_no) SR
	WHERE sales_return.voucher_no = SR.voucher_no;
	
INSERT INTO public.sticker_fields(
	field_id, field_description, field_name, field_columnno)
	VALUES (22, $$Sales Price Vilasam$$, $$mapSPVilasam$$, null);
    

INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (408, 537, $$lblStateName$$, null, true, $$State Name$$, null);
    

INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1064, 529, 42, $$Service$$, 10, false, false, 0, false, 0, 28);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1065, 529, 43, $$HSN$$, 10, false, false, 0, false, 0, 28);	
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1066, 527, 62, $$HSN$$, 10, false, false, 0, false, 0, 0);	
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1067, 506, 64, $$Service$$, 10, false, false, 0, false, 0, 28);	
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1068, 514, 40, $$Service$$, 10, false, false, 0, false, 0, 28);	
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1069, 514, 41, $$HSN$$, 10, false, false, 0, false, 0, 28);			
	
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (163, 5, $$GST Expenses$$, null, false, 11, null, null, false, null);
	
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (557, $$GST Expense Entry$$, true);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1070, 557, 0, $$itemid$$, 10, false, false, 0, false, 2, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1071, 557, 1, $$unitid$$, 10, false, false, 0, false, 2, -1);	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1072, 557, 2, $$PARTICULARS$$, 19.55, true, true, 0, false, 4, -1);	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1073, 557, 3, $$HSN$$, 6.52, true, false, 0, false, 4, 2);	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1074, 557, 4, $$QTY$$, 7.76, true, true, 0, false, 5, 2);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1075, 557, 5, $$RATE$$, 9.81, true, true, 0, false, 0, 4);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1076, 557, 6, $$TAXABLE$$, 9.86, false, false, 0, false, 0, 5);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1077, 557, 7, $$GST %$$, 5.93, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1078, 557, 8, $$CGST%$$, 6.81, true, false, 0, false, 0, 5);	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1079, 557, 9, $$SGST$$, 6.59, true, false, 0, false, 0, 5);	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1080, 557, 10, $$IGST$$, 6.59, false, false, 0, false, 0, 5);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1081,557, 11, $$CESS %$$, 12.52, false, false, 0, false, 0, 5);		
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1082, 557, 12, $$CESS$$, 6.08, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1083, 557, 13, $$NET AMT$$, 10.32, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1084, 506, 65, $$STK.CP$$, 10, false, false, 0, false, 0, 45);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (164, 3, $$Reorder - Bulk Change$$, null, true, 6, null, null, false, null);		
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (558, $$Reorder - Bulk Change$$, true);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1085,558, 0, $$item_id$$, 10, false, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1086,558, 1, $$unit_id$$, 10, false, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1087,558, 2, $$godown_id$$, 10, false, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1088,558, 3, $$Godown$$, 12.08, true, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1089,558, 4, $$Barcode$$, 9.96, false, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1090,558, 5, $$Item Code$$, 7.83, false, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1091,558, 6, $$Description$$, 27.82, true, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1092,558, 7, $$Packing$$, 9.37, true, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1093,558, 8, $$M.R.P$$, 9.96, true, false, 0, false, 9, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1094,558, 9, $$MIN.STK$$, 9.96, true, true, 0, false, 0, -1);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1095,558, 10, $$MAX.STK$$, 9.96, true, true, 0, false, 0, 9);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1096,558, 11, $$Reorder Days$$, 10, false, false, 0, false, 0, 9);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1097,558, 12, $$Reorder Qty$$, 10, false, false, 0, false, 0, 9);
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1098,558, 13, $$Reorder Type$$, 10, false, false, 0, false, 0, 9);
						
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (39, 'GST Exp', 'GST Expense', 'Cr', null, 'N', 0);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (705, $$Agent wise Monthly Sales$$, null, $$SELECT * FROM public.dynamic_pivot(
	'SELECT agent_id, montxt, SUM(taxable)
		FROM (
			SELECT SAL.agent_id, to_char(SAL.sale_date, ''Mon'') AS montxt, SUM(coalesce(SD.item_gross_amt,0)) AS taxable
				FROM public.sale_details SD
			 		 INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
			 		 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
			 		 INNER JOIN public.item_group_master ITMGRP ON ITMGRP.item_group_id = ITM.item_group_id
			 		 INNER JOIN public.item_categories ITMCAT ON ITMCAT.category_id = ITM.item_category
				WHERE SAL.agent_id is not null AND
					  SAL.sale_date::date BETWEEN ''ifrom_date'' AND ''ito_date'' AND SAL.status = true AND
					  CASE WHEN icompany_id > 0 THEN SAL.company_id = icompany_id ELSE SAL.status = TRUE END AND	
					  CASE WHEN ''ibrand_id'' != ''0'' THEN ITEM.item_category IN (ibrand_id) ELSE SAL.status = TRUE END AND
					  CASE WHEN ''igroup_id'' != ''0'' THEN ITEM.item_group_id IN (igroup_id) ELSE SAL.status = TRUE END AND
					  CASE WHEN ''iitem_id'' != ''0'' THEN ITEM.item_id IN (iitem_id) ELSE SAL.status = TRUE END
				GROUP BY SAL.agent_id, to_char(SAL.sale_date, ''Mon'')
		
		UNION ALL

		SELECT SAL.agent_id, to_char(SAL.sr_date, ''Mon''), SUM(-coalesce(SD.item_gross_amt,0))
			FROM public.sale_return_details SD
				 INNER JOIN public.sales_return SAL ON SAL.voucher_no = SD.voucher_no
			 	 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
			 	 INNER JOIN public.item_group_master ITMGRP ON ITMGRP.item_group_id = ITM.item_group_id
			 	 INNER JOIN public.item_categories ITMCAT ON ITMCAT.category_id = ITM.item_category
			WHERE SAL.agent_id is not null AND
				  SAL.sr_date::date BETWEEN ''ifrom_date'' AND ''ito_date'' AND SAL.status = true AND
				  CASE WHEN icompany_id > 0 THEN SAL.company_id = icompany_id ELSE SAL.status = TRUE END AND	
				  CASE WHEN ''ibrand_id'' != ''0'' THEN ITEM.item_category IN (ibrand_id) ELSE SAL.status = TRUE END AND
				  CASE WHEN ''igroup_id'' != ''0'' THEN ITEM.item_group_id IN (igroup_id) ELSE SAL.status = TRUE END AND
				  CASE WHEN ''iitem_id'' != ''0'' THEN ITEM.item_id IN (iitem_id) ELSE SAL.status = TRUE END
			GROUP BY SAL.agent_id, to_char(SAL.sr_date, ''Mon'')
		) SAL
	GROUP BY agent_id, montxt', 
	'SELECT to_char(SERIAL_DATE, ''Mon'') FROM generate_series(''ifrom_date'', ''ito_date'', interval ''1 Mon'') AS SERIAL_DATE'
);

===>

SELECT AGNT.agent_id, AGNT.agent_name, TMP.*, TOT.total
	FROM mytemp_table TMP
		 INNER JOIN public.sales_agents AGNT ON AGNT.agent_id = TMP.agent_id
		 INNER JOIN LATERAL (SELECT SUM(json_data.value::numeric) AS total FROM json_each_text(row_to_json(TMP)) AS json_data WHERE json_data.key != 'agent_id') TOT ON true
	ORDER BY AGNT.agent_name;$$, $$QtRPT$$, null, null, -1, true, $$<?xml version="1.0" encoding="UTF-8"?>
<ui version="4.0">
 <class>SalesDetail</class>
 <widget class="QFrame" name="SalesDetail">
  <property name="windowModality">
   <enum>Qt::NonModal</enum>
  </property>
  <property name="geometry">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1141</width>
    <height>389</height>
   </rect>
  </property>
  <property name="windowTitle">
   <string>Frame</string>
  </property>
  <property name="styleSheet">
   <string notr="true"/>
  </property>
  <property name="frameShape">
   <enum>QFrame::NoFrame</enum>
  </property>
  <property name="frameShadow">
   <enum>QFrame::Raised</enum>
  </property>
  <property name="MyReport" stdset="0">
   <bool>true</bool>
  </property>
  <widget class="QWidget" name="gridLayoutWidget">
   <property name="geometry">
    <rect>
     <x>30</x>
     <y>20</y>
     <width>618</width>
     <height>162</height>
    </rect>
   </property>
   <layout class="QGridLayout" name="MainLayout">
    <property name="verticalSpacing">
     <number>0</number>
    </property>
    <item row="2" column="0">
     <widget class="QTableWidget" name="tableTotal">
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>25</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>25</height>
       </size>
      </property>
      <property name="focusPolicy">
       <enum>Qt::NoFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true">background:transparent;
font-weight:bold;</string>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="frameShadow">
       <enum>QFrame::Plain</enum>
      </property>
      <property name="lineWidth">
       <number>0</number>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="editTriggers">
       <set>QAbstractItemView::NoEditTriggers</set>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::NoSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectItems</enum>
      </property>
      <property name="textElideMode">
       <enum>Qt::ElideNone</enum>
      </property>
      <property name="showGrid">
       <bool>false</bool>
      </property>
      <property name="gridStyle">
       <enum>Qt::NoPen</enum>
      </property>
      <property name="cornerButtonEnabled">
       <bool>true</bool>
      </property>
      <property name="rowCount">
       <number>1</number>
      </property>
      <attribute name="horizontalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>true</bool>
      </attribute>
      <attribute name="horizontalHeaderMinimumSectionSize">
       <number>24</number>
      </attribute>
      <attribute name="horizontalHeaderShowSortIndicator" stdset="0">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderDefaultSectionSize">
       <number>21</number>
      </attribute>
      <attribute name="verticalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderMinimumSectionSize">
       <number>20</number>
      </attribute>
      <row>
       <property name="text">
        <string/>
       </property>
      </row>
      <column>
       <property name="text">
        <string/>
       </property>
      </column>
      <item row="0" column="0">
       <property name="text">
        <string/>
       </property>
      </item>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="MyTableView" name="tableView">
      <property name="focusPolicy">
       <enum>Qt::StrongFocus</enum>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOn</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAsNeeded</enum>
      </property>
      <property name="alternatingRowColors">
       <bool>true</bool>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::SingleSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectRows</enum>
      </property>
      <property name="sortingEnabled">
       <bool>true</bool>
      </property>
      <property name="activated" stdset="0">
       <string/>
      </property>
      <property name="grid_id" stdset="0">
       <string>705</string>
      </property>
      <property name="total_table" stdset="0">
       <string>tableTotal</string>
      </property>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>false</bool>
      </attribute>
     </widget>
    </item>
    <item row="3" column="0">
     <widget class="QLabel" name="lblSpacer2">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Preferred" vsizetype="Ignored">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="text">
       <string/>
      </property>
     </widget>
    </item>
    <item row="0" column="0">
     <layout class="QGridLayout" name="gridLayout_2">
      <property name="topMargin">
       <number>0</number>
      </property>
      <property name="rightMargin">
       <number>5</number>
      </property>
      <property name="bottomMargin">
       <number>5</number>
      </property>
      <property name="verticalSpacing">
       <number>5</number>
      </property>
      <item row="0" column="2">
       <widget class="QPushButton" name="pBtnChange">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Condition (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filter.png</normaloff>:/new/main/images/filter.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
       </widget>
      </item>
      <item row="0" column="0" colspan="2">
       <widget class="QLabel" name="lblReportTitle">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Report Title : Agent wise Monthly Sales</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignVCenter</set>
        </property>
       </widget>
      </item>
      <item row="0" column="3">
       <widget class="QPushButton" name="pBtnPrint">
        <property name="enabled">
         <bool>false</bool>
        </property>
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Print (F6)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportprint.png</normaloff>:/new/main/images/reportprint.png</iconset>
        </property>
        <property name="shortcut">
         <string>F6</string>
        </property>
       </widget>
      </item>
      <item row="0" column="4">
       <widget class="QPushButton" name="pBtnExport">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Export (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportexcel.png</normaloff>:/new/main/images/reportexcel.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
      <item row="1" column="0" colspan="5">
       <widget class="QLabel" name="lblCondition">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>50</weight>
          <italic>false</italic>
          <bold>false</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Filter Conditions</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignTop</set>
        </property>
        <property name="wordWrap">
         <bool>false</bool>
        </property>
       </widget>
      </item>
     </layout>
    </item>
   </layout>
  </widget>
  <widget class="MyFrame" name="FCondition">
   <property name="geometry">
    <rect>
     <x>670</x>
     <y>40</y>
     <width>431</width>
     <height>244</height>
    </rect>
   </property>
   <property name="frameShape">
    <enum>QFrame::NoFrame</enum>
   </property>
   <property name="frameShadow">
    <enum>QFrame::Raised</enum>
   </property>
   <property name="width_perc" stdset="0">
    <number>35</number>
   </property>
   <layout class="QGridLayout" name="gridLayout">
    <property name="leftMargin">
     <number>10</number>
    </property>
    <property name="topMargin">
     <number>10</number>
    </property>
    <property name="rightMargin">
     <number>10</number>
    </property>
    <property name="bottomMargin">
     <number>5</number>
    </property>
    <property name="horizontalSpacing">
     <number>2</number>
    </property>
    <property name="verticalSpacing">
     <number>10</number>
    </property>
    <item row="0" column="0">
     <widget class="QLabel" name="lblFrom">
      <property name="text">
       <string>&amp;From Date : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>dEFrom</cstring>
      </property>
     </widget>
    </item>
    <item row="6" column="1">
     <spacer name="verticalSpacer_2">
      <property name="orientation">
       <enum>Qt::Vertical</enum>
      </property>
      <property name="sizeType">
       <enum>QSizePolicy::Fixed</enum>
      </property>
      <property name="sizeHint" stdset="0">
       <size>
        <width>20</width>
        <height>20</height>
       </size>
      </property>
     </spacer>
    </item>
    <item row="5" column="0">
     <widget class="QLabel" name="lblItem">
      <property name="text">
       <string>Item : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbItem</cstring>
      </property>
     </widget>
    </item>
    <item row="7" column="0" colspan="2">
     <layout class="QHBoxLayout" name="horizontalLayout_2">
      <property name="spacing">
       <number>10</number>
      </property>
      <item>
       <spacer name="horizontalSpacer_2">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnSearch">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::StrongFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Search (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filterreport.png</normaloff>:/new/main/images/filterreport.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
        <property name="default">
         <bool>true</bool>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnReset">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Reset (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportreset.png</normaloff>:/new/main/images/reportreset.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
     </layout>
    </item>
    <item row="5" column="1">
     <widget class="MyComboBox" name="cmbItem">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>true</bool>
      </property>
      <property name="clearText" stdset="0">
       <bool>true</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>iitem_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Item: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5028</number>
      </property>
     </widget>
    </item>
    <item row="4" column="1">
     <widget class="MyComboBox" name="cmbGroup">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>true</bool>
      </property>
      <property name="clearText" stdset="0">
       <bool>true</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>igroup_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Group: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5011</number>
      </property>
     </widget>
    </item>
    <item row="1" column="1">
     <widget class="MyComboBox" name="cmbCompany">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>false</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>icompany_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Company: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5000</number>
      </property>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="QLabel" name="lblCompany">
      <property name="text">
       <string>Company : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbCompany</cstring>
      </property>
     </widget>
    </item>
    <item row="0" column="1">
     <layout class="QHBoxLayout" name="horizontalLayout_4">
      <property name="spacing">
       <number>2</number>
      </property>
      <item>
       <widget class="MyDateTimeEdit" name="dEFrom">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ifrom_date</string>
        </property>
        <property name="init_widget" stdset="0">
         <bool>true</bool>
        </property>
        <property name="condition_name" stdset="0">
         <string>From: </string>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QLabel" name="lblTo">
        <property name="text">
         <string>  To Date : </string>
        </property>
        <property name="alignment">
         <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
        </property>
        <property name="buddy">
         <cstring>dETo</cstring>
        </property>
       </widget>
      </item>
      <item>
       <widget class="MyDateTimeEdit" name="dETo">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ito_date</string>
        </property>
        <property name="condition_name" stdset="0">
         <string>To: </string>
        </property>
       </widget>
      </item>
      <item>
       <spacer name="horizontalSpacer_3">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
     </layout>
    </item>
    <item row="3" column="1">
     <widget class="MyComboBox" name="cmbBrand">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>true</bool>
      </property>
      <property name="clearText" stdset="0">
       <bool>true</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>ibrand_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Brand: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5012</number>
      </property>
     </widget>
    </item>
    <item row="4" column="0">
     <widget class="QLabel" name="lblGroup">
      <property name="text">
       <string>Item Group : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbGroup</cstring>
      </property>
     </widget>
    </item>
    <item row="3" column="0">
     <widget class="QLabel" name="lblBrand">
      <property name="text">
       <string>Item Brand : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbBrand</cstring>
      </property>
     </widget>
    </item>
   </layout>
  </widget>
 </widget>
 <customwidgets>
  <customwidget>
   <class>MyComboBox</class>
   <extends>QComboBox</extends>
   <header location="global">mycombobox.h</header>
  </customwidget>
  <customwidget>
   <class>MyDateTimeEdit</class>
   <extends>QDateTimeEdit</extends>
   <header>mydatetimeedit.h</header>
  </customwidget>
  <customwidget>
   <class>MyTableView</class>
   <extends>QTableView</extends>
   <header>mytableview.h</header>
  </customwidget>
  <customwidget>
   <class>MyFrame</class>
   <extends>QFrame</extends>
   <header location="global">myframe.h</header>
   <container>1</container>
  </customwidget>
 </customwidgets>
 <tabstops>
  <tabstop>dEFrom</tabstop>
  <tabstop>dETo</tabstop>
  <tabstop>cmbCompany</tabstop>
  <tabstop>cmbBrand</tabstop>
  <tabstop>cmbGroup</tabstop>
  <tabstop>cmbItem</tabstop>
  <tabstop>pBtnSearch</tabstop>
  <tabstop>tableView</tabstop>
 </tabstops>
 <resources>
  <include location="Projects/Future/pos/images.qrc"/>
 </resources>
 <connections/>
</ui>
$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	0,	$$Text$$,	$$#$$,	17.97,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	1,	$$Text$$,	$$Agent$$,	12.23,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	2,	$$Text$$,	$$#$$,	9.94,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	3,	$$NumericTS$$,	$$$$,	6.42,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	4,	$$NumericTS$$,	$$$$,	7.19,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	5,	$$NumericTS$$,	$$$$,	6.73,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	6,	$$NumericTS$$,	$$$$,	6.35,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	7,	$$NumericTS$$,	$$$$,	6.35,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	8,	$$NumericTS$$,	$$$$,	6.58,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	9,	$$NumericTS$$,	$$$$,	6.80,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	10,	$$NumericTS$$,	$$$$,	6.50,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	11,	$$NumericTS$$,	$$$$,	6.12,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	12,	$$NumericTS$$,	$$$$,	7.57,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	13,	$$NumericTS$$,	$$$$,	6.50,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	14,	$$NumericTS$$,	$$$$,	7.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	705,	15,	$$NumericTS$$,	$$$$,	7.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (706, $$Service Item List$$, null, $$SELECT
	ITM.item_id, ITM.item_code, ITM.item_ename
FROM
	public.item_master ITM
WHERE
	ITM.status = true AND ITM.item_status = true AND ITM.service_item = true AND
	ITM.item_comp_id IN (0, icompany_id)
ORDER BY
	ITM.item_ename;$$, $$QtRPT$$, null, null, -1, true, null);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	706,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	706,	1,	$$Text$$,	$$Short$$,	10.00,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	706,	2,	$$Text$$,	$$Expesne Name$$,	10.00,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (707, $$GST Expense List$$, null, $$SELECT
	HDR.trans_id, HDR.voucher_date, HDR.bill_refno, HDR.bill_date, LGR.ledger_ename, HDR.bill_amount, USR.user_name
FROM
	public.acc_voucher_header HDR
	INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = HDR.ledger_code
	INNER JOIN public.users_list USR ON USR.user_id = HDR.user_id
WHERE
	HDR.acc_year = 'iacc_year' AND HDR.company_id = icompany_id AND HDR.voucher_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND HDR.voucher_code = 39 AND HDR.status = true
ORDER BY
	HDR.voucher_date DESC;$$, $$QtRPT$$, $$print_xml$$, 1, $$Descending$$, true, null);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	1,	$$DateTime$$,	$$Entry Date$$,	14.679,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	2,	$$Text$$,	$$Invoice No$$,	9.939,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	3,	$$Date$$,	$$Invoice Date$$,	9.939,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	4,	$$Text$$,	$$Party A/C Name$$,	31.957,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	5,	$$NumericTS$$,	$$Amount$$,	17.049,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	707,	6,	$$Text$$,	$$User$$,	16.590,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5059, $$Ledger List (Bill balance = false)$$, $$SELECT ledger_code, ledger_ename, ledger_short
	FROM public.acc_ledgers
	WHERE status=true AND active_status=true AND bill_balance=false
	ORDER BY ledger_ename;$$, $$1$$, $$A$$, $$1$$, null, 10, false, 1);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5059,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5059,	1,	$$Text$$,	$$Name$$,	100,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5059,	2,	$$Text$$,	$$Short$$,	0,	false,	$$Left$$,	true);
		
	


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
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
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



DROP FUNCTION public.fsales_return;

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
	iagent_id bigint DEFAULT NULL::bigint)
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
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.sale_details
				SET return_qty = (return_qty - SRD.item_qty)
				FROM sale_return_details SRD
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
			agent_id, cgst_val, sgst_val, igst_val)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END) RETURNING sr_id INTO var_returnid;
					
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
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fpurchase;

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
	ilog_remarks character varying DEFAULT NULL::character varying)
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
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN conf_value = 'No' THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);		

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
			
			UPDATE stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
			
			UPDATE purchase_order_details
				SET del_qty = del_qty - (PUR.recd_qty + PUR.free_qty),
					po_completed = CASE WHEN (del_qty - (PUR.recd_qty + PUR.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
				FROM purchase_details PUR
				WHERE purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PUR.po_detail_id AND
					  PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true;

			UPDATE purchase_orders
				SET po_completed = (CASE WHEN POD.del_items_count >= purchase_orders.items_count THEN true ELSE false END),
					del_items_count = POD.del_items_count
				FROM
					purchases PUR
					INNER JOIN LATERAL(
						SELECT coalesce(COUNT(*), 0) AS del_items_count
							FROM purchase_order_details
							WHERE acc_year = iacc_year AND voucher_no = PUR.po_voucher AND po_completed = true
					) POD ON true
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true AND
					  purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
			UPDATE acc_voucher_header
				SET	voucher_date = ipur_date, bill_date	= iinvoice_date, bill_refno = iinvoice_no,
					bill_amount = ipayable_amt, ledger_code = ipur_supplier, user_id = iuser_id,
					counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
				
			SELECT * INTO purrec FROM purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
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
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id)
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
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id) RETURNING pur_id INTO purid;
					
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
					min_price, remarks, status, old_pricea, old_priceb, old_pricec, bag_amt, stk_avg_cost, calc_avg_cost)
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
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric,
						  	((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric);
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
		
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)			
			(SELECT
				ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 	PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 	PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 	PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks
				FROM
					public.purchase_details PD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM
			 		purchase_details PD
			 		INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND
			 				   STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND
			 		  ITEM.service_item = false);
			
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
			PD.stk_avg_cost, PD.calc_avg_cost,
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
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config,
				UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count, ITEM.service_item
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
				 
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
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
					SELECT SUM(stock) AS total_stock, SUM(stock*cost_price)/SUM(stock) AS toal_cost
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
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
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



DROP FUNCTION public.fpurchase_return;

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
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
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
		SELECT
			SUP.sup_id,
			CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS sup_name,
			CASE WHEN iregional = true THEN SUP.regional_address1 ELSE SUP.sup_address1 END AS sup_address,
			CASE WHEN iregional = true THEN SUP.regional_address2 ELSE SUP.sup_address2 END AS sup_place,
			CASE WHEN iregional = true THEN SUP.regional_address3 ELSE SUP.sup_address3 END AS sup_city,
			PB.balance AS current_balance, SUP.gst_type, SUP.state_code
		FROM
			public.suppliers SUP
			LEFT JOIN LATERAL (
				SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM acc_pendings
					WHERE acc_year = iacc_year AND company_id = icompany_id AND ledger_code = ipr_supplier
			) PB ON true
		WHERE
			SUP.sup_id = ipr_supplier;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item detail
	THEN		
		IF EXISTS (SELECT 1 FROM purchase_details WHERE voucher_no = ipur_voucherno AND item_slno = iitems_count)
		THEN
			OPEN icursor FOR
			SELECT
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				PD.item_id, PD.unit_id, ITEM.batch_config, PD.item_eancode, ITEM.allow_negative_stock,
				UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit,
				SUM(PD.recd_qty)-SUM(PD.return_qty) AS recd_qty, STOCK.stock,
				PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
				array_to_string(ARRAY_AGG(PD.pur_det_id ORDER BY PD.pur_det_id), '#') AS purchase_data,
				CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					purchase_details PD
					INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
					INNER JOIN item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
					INNER JOIN units UNIT ON UNIT.unit_id = PD.unit_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = PD.item_id AND unit_id = PD.unit_id AND godown_id = RATE.godown_id
					) STOCK ON true
				WHERE
					PD.voucher_no = ipur_voucherno AND PD.item_slno = iitems_count
				GROUP BY
					PD.item_id, PD.unit_id, ITEM.batch_config, ITEM.item_ename, ITEM.item_tname, ITEM.allow_negative_stock,
					UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit, STOCK.stock,
					PD.item_eancode, PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
					ITEM.service_item, ITEM.item_com_code;
		ELSE
			OPEN icursor FOR
			SELECT
				ITEM.item_id, ITEM.batch_config, CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				UNIT.unit_desc, UNIT.unit_weight, RATE.unit_id, TAX.gst_rate AS tax_perc, TAX.cess_perc, TAX.cess_unit,
				'' AS recd_qty, EAN.ean_code AS item_eancode, RATE.max_price, ITEM.allow_negative_stock,
				CAST((RATE.cost_price - TAX.cess_unit) / (1+((TAX.gst_rate+TAX.cess_perc)/100)) AS DECIMAL(15, 2)) AS item_rate,
				STOCK.stock, '' AS disc_perc, '' AS sch_disc_perc, '' AS cost_price, '' AS purchase_data,
				CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					item_master ITEM
					INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN ibags_count != 0 THEN RATE.unit_id = ibags_count ELSE RATE.unit_slno = 0 END)
					INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
					INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = RATE.godown_id
					) STOCK ON true
					LEFT JOIN LATERAL (
						SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
					) EAN ON true
				WHERE
					ITEM.item_id = iitems_count;			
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
		godownid = (SELECT CASE WHEN conf_value = 'No' THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);
		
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
					remarks, status, user_id)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 4, ipr_date, voucher_refno, user_refno, 'P', 0, 'P', 'Dr',
					 	'Purchase Return', origin_voucher, ledger_code, 100055, bill_date, bill_refno, due_date,
					 	bill_amount, -adjamount, 0, true, iremarks, true, iuser_id
					 	FROM acc_pendings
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
				remarks, status, user_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 4, ipr_date, ipr_refno, '',
						'R', 1, 'P', 'Cr', 'Purchase Return', ivoucher_no, ipr_supplier, 100055,
						ipr_date, ipr_refno, ipr_date, amount, amount, 0, true,
						iremarks, true, iuser_id);
		END IF;
		
		INSERT INTO public.purchase_return(
			voucher_no, acc_year, company_id, pr_date, pr_refno, pr_supplier, cash_type, pur_voucherno,
			invoice_no, invoice_date, shipped_by, vehicle_no, employee_id, supervisor_id, items_count,
			bags_count, item_disc_amt, gross_amt, tax_amount, cess_amount, freight_amount, loading_amount,
			less_perc, less_amount, cdaffect_tax, pr_others, pr_roundoff, pr_payable, remarks, status, user_id,
			counter, session_id)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipr_date, ipr_refno, ipr_supplier, icash_type,
					ipur_voucherno, iinvoice_no, iinvoice_date, ishipped_by, ivehicle_no, string_to_array(iemployee_id, ',')::int[],
					isupervisor_id, iitems_count, ibags_count, iitem_disc_amt, igross_amt, itax_amount,
					icess_amount, ifreight_amount, iloading_amount, iless_perc, iless_amount, icdaffect_tax,
					ipr_others, ipr_roundoff, ipr_payable, iremarks, true, iuser_id, icounter, null)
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
				SELECT
					case when STOCK.stock_id = '' then array[max_stockid] else string_to_array(STOCK.stock_id, ',')::int[] END
					INTO stkarray
					FROM(
						SELECT
							array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id order by stock_date) AS max_stockid
							FROM stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
									godown_id = (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END) AND
									item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
									unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
									CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END
						)STOCK;
				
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
        			SELECT * FROM stocks WHERE acc_year=iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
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
						remarks, status, sch_perc, sch_amt, free_qty)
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
							   ((xpath('//free_qty/text()', ixml))[1]::text)::numeric);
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
			FROM
				purchase_return PR
				INNER JOIN suppliers SUP ON SUP.sup_id = PR.pr_supplier
			WHERE
				PR.acc_year = iacc_year AND PR.voucher_no = ivoucher_no;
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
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
				PRD.less_perc, PRD.less_amount, ITEM.service_item, ITEM.item_com_code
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
	END IF;
END;
$BODY$;

CREATE OR REPLACE FUNCTION public.fgst_expense(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_refno character varying DEFAULT NULL::character varying,
	ibill_amount numeric DEFAULT NULL::numeric,
	iledger_code integer DEFAULT NULL::integer,
	iopp_ledger_code integer DEFAULT NULL::integer,
	iremarks character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	idetail_xml character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor       refcursor DEFAULT 'cursor';
DECLARE ivoucher_slno INTEGER;
DECLARE ixml		  XML;

BEGIN
	IF (iflag = 1) --select ledger detail
	THEN
		OPEN icursor FOR
		SELECT LGR.ledger_code, LGR.ledger_ename, CASE WHEN CMP.state_code = LGR.state_code THEN false ELSE true END AS other_state
			FROM public.acc_ledgers LGR
				 INNER JOIN public.companys CMP ON CMP.comp_id = icompany_id
			WHERE LGR.ledger_code = iledger_code;
		RETURN icursor;
		
	ELSIF (iflag = 2)	--hsn detail
	THEN
		OPEN icursor FOR
		SELECT ITM.item_id, IUR.unit_id, ITM.item_ename, ITM.item_com_code, TAX.gst_rate, TAX.cess_perc
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITM.item_id AND IUR.unit_slno = 0
				 INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITM.tax_id
			WHERE ITM.item_id = iledger_code;
		RETURN icursor;
			
	ELSIF (iflag = 3)	--insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			ivoucher_slno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 39);
			ivoucher_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 39), '-', ivoucher_slno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, bill_amount, ledger_code, opp_ledger_code, remarks, voucher_status, status,
				user_id, counter, user_refno)
				VALUES (iacc_year, icompany_id, 39, ivoucher_slno, ivoucher_date, ivoucher_refno, ibill_date, ibill_refno,
						ibill_amount, iledger_code, iopp_ledger_code, iremarks, true, true, iuser_id, icounter, iuser_refno)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.voucher_taxdtl WHERE vtdtl_acc_year = iacc_year AND vtdtl_vch_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = ivoucher_date, bill_date	= ibill_date, bill_refno = ibill_refno, user_refno = iuser_refno,
					bill_amount = ibill_amount, ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code,
					user_id = iuser_id, counter = icounter, status = true, remarks = iremarks
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucher_xml)) 
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 39, ivoucher_date, ivoucher_refno, ibill_date,
					   ibill_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetail_xml)) 
		LOOP
			INSERT INTO public.voucher_taxdtl(
				vtdtl_tra_date, vtdtl_acc_year, vtdtl_vch_code, vtdtl_vch_no, vtdtl_comp_id, vtdtl_row_slno,
				vtdtl_item_id, vtdtl_unit_id, vtdtl_qty, vtdtl_rate, vtdtl_taxable, vtdtl_tax_rate,
				vtdtl_cgst_val, vtdtl_sgst_val, vtdtl_igst_val, vtdtl_cess_perc, vtdtl_cess_val,
				vtdtl_total, vtdtl_status)
				VALUES (NOW(), iacc_year, 39, ivoucher_no, icompany_id,
						((xpath('//row_slno/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_taxable/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_tax_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_cgst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_sgst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_igst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_cess_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_cess_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_total/text()', ixml))[1]::text)::numeric, true);
						
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 39, ivoucher_no, icompany_id, iledger_code,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						ibill_refno, ibill_date, ivoucher_date, ivoucher_refno, 'Y',
						((xpath('//vtdtl_taxable/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_tax_rate/text()', ixml))[1]::text)::numeric, 
						((xpath('//vtdtl_cgst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_sgst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_igst_val/text()', ixml))[1]::text)::numeric,
						((xpath('//vtdtl_cess_val/text()', ixml))[1]::text)::numeric, ibill_amount,
						((xpath('//row_slno/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//vtdtl_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//vtdtl_hsnno/text()', ixml))[1]::text, 'Y', true);						
		END LOOP;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--select voucher
	THEN
		OPEN icursor FOR
		SELECT HDR.*, LGR1.ledger_ename AS party_name, LGR2.ledger_ename AS exp_name,
			   CASE WHEN CMP.state_code = LGR1.state_code THEN false ELSE true END AS other_state
			FROM public.acc_voucher_header HDR
				 INNER JOIN public.acc_ledgers LGR1 ON LGR1.ledger_code = HDR.ledger_code
				 INNER JOIN public.acc_ledgers LGR2 ON LGR2.ledger_code = HDR.opp_ledger_code
				 INNER JOIN public.companys CMP ON CMP.comp_id = HDR.company_id
			WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--voucher dtl
	THEN
		OPEN icursor FOR
		SELECT VTDTL.*, ITM.item_ename, ITM.item_com_code
			FROM public.voucher_taxdtl VTDTL
				 INNER JOIN public.item_master ITM ON ITM.item_id = VTDTL.vtdtl_item_id
			WHERE VTDTL.vtdtl_acc_year = iacc_year AND VTDTL.vtdtl_vch_no = ivoucher_no
			ORDER BY VTDTL.vtdtl_row_slno;
		RETURN icursor;
		
	ELSIF (iflag = 6)	--delete
	THEN
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.voucher_taxdtl WHERE vtdtl_acc_year = iacc_year AND vtdtl_vch_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
			
	END IF;
END;
$BODY$;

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
			cust_stcd, cust_stnam, cgst_val, sgst_val, igst_val)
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
					CASE WHEN otherstate = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END) RETURNING quote_id INTO quoteid;
					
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
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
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
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading,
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

DROP FUNCTION public.fvehicle_list;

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
	iloading_weight numeric DEFAULT NULL::numeric)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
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
				vendor_name, vendor_address, vendor_contact, loading_weight)
				VALUES (ivehicle_id, 0, ivehicle_no, ivehicle_make, ivehicle_year, string_to_array(ifuel_types, ',')::int[],
						ikmpl, ityre_size, ityres_count, idriver_bata, idriver_kmbata, itech_bata,
						itech_kmbata, iloadman_bata, ifood_bata, ipurchase_date, ipurchase_value, iodometer,
						iremarks, true, true, ivendor_name, ivendor_address, ivendor_contact, iloading_weight);
		ELSE
			UPDATE acc_ledgers
				SET ledger_ename = ivehicle_no, ledger_short = ivehicle_no, ledger_tname = ivehicle_no
				WHERE ledger_code = ivehicle_id;
				
			UPDATE vehicle_list
				SET vehicle_no = ivehicle_no, vehicle_make = ivehicle_make, vehicle_year = ivehicle_year,
					fuel_types = string_to_array(ifuel_types, ',')::int[], kmpl = ikmpl, tyre_size = ityre_size,
					tyres_count = ityres_count, driver_bata = idriver_bata, driver_kmbata = idriver_kmbata,
					tech_bata = itech_bata, tech_kmbata = itech_kmbata, loadman_bata = iloadman_bata,
					food_bata = ifood_bata, purchase_date = ipurchase_date, purchase_value = ipurchase_value,
					odometer = iodometer, remarks = iremarks, vendor_name = ivendor_name,
					vendor_address = ivendor_address, vendor_contact = ivendor_contact, loading_weight = iloading_weight
				WHERE vehicle_id = ivehicle_id;
		END IF;
		
		OPEN icursor FOR
		SELECT ivehicle_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT 
			VEH.*,
			(SELECT ARRAY_TO_STRING(ARRAY_AGG(type_name), ',') FROM transport.vehicle_header_types WHERE type_id = ANY(VEH.fuel_types)) AS fuel_type_desc
			FROM vehicle_list VEH
		 	WHERE VEH.vehicle_id = ivehicle_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers
			SET active_status = false, status = false
			WHERE ledger_code = ivehicle_id;
			
		UPDATE vehicle_list
			SET active_status = false, status = false
			WHERE vehicle_id = ivehicle_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM vehicle_list WHERE lower(vehicle_no) = lower(ivehicle_no) AND status = true AND vehicle_id != ivehicle_id;
		RETURN icursor;		

	END IF;
END;
$BODY$;

DROP FUNCTION public.fweb_orders;

CREATE OR REPLACE FUNCTION public.fweb_orders(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	iorder_id bigint DEFAULT NULL::bigint,
	iorder_xml text DEFAULT NULL::text,
	idevice_id text DEFAULT NULL::text,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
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
								  icounter:=(xpath('//device_id/text()', orderXML))[1]::text);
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
	itds_amount numeric DEFAULT NULL::numeric,
	iweb_rctid bigint DEFAULT NULL::bigint)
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
		SELECT 1 FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_code = 2 AND ledger_code = iledger_code AND voucher_date::date = ivoucher_date::date AND  voucher_no != ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

