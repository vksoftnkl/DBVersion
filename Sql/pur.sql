-- Table: public.purchase_details

-- DROP TABLE public.purchase_details;

CREATE TABLE public.purchase_prtcs
(
	purprtc_det_id bigint NOT NULL,
	purprtc_pur_id bigint NOT NULL,
	purprtc_acc_year character(9) NOT NULL,
    purprtc_voucher_no bigint NOT NULL,
	purprtc_inward_no bigint,
	
    
    purprtc_po_detail_id integer,
    purprtc_po_qty numeric,
    purprtc_po_rate numeric,
	
    purprtc_item_slno integer NOT NULL,
    purprtc_item_eancode character varying,
    purprtc_item_id integer NOT NULL,
    purprtc_unit_id integer NOT NULL,
	purprtc_tax_code integer,
	purprtc_service_item character(1) NOT NULL,
	purprtc_item_weight numeric,
    purprtc_curr_stock numeric,

	purprtc_inward_qty numeric,
    purprtc_bill_qty numeric,
    purprtc_recd_qty numeric,
    purprtc_free_qty numeric,
    purprtc_ret_qty numeric DEFAULT 0,
	purprtc_diff_qty numeric,
	
    purprtc_item_rate numeric,
    purprtc_disc_perc numeric,
	purprtc_disc_qty numeric,
    purprtc_disc_amt numeric,
    purprtc_sch_disc_perc numeric,
    purprtc_sch_disc_amt numeric,
    purprtc_addl_disc_amt1 numeric,
    purprtc_addl_disc_amt2 numeric,
    purprtc_cash_disc_perc numeric,
    purprtc_cash_disc_amt numeric,
	
    purprtc_gross_amt numeric,
    purprtc_tax_perc numeric,
    purprtc_tax_amt numeric,
    purprtc_cgst_perc numeric,
    purprtc_cgst_amt numeric,
    purprtc_sgst_perc numeric,
    purprtc_igst_perc numeric,
    purprtc_igst_amt numeric,
    purprtc_sgst_amt numeric,
    purprtc_cess_perc numeric,
    purprtc_cess_unit numeric,
    purprtc_cess_amt numeric,
    purprtc_acess_perc numeric,
    purprtc_acess_unit numeric,
    purprtc_acess_amt numeric,
    purprtc_net_amount numeric,
	
	purprtc_taxable_amt numeric,
	purprtc_price_wot numeric,
	purprtc_cost_price numeric,
	purprtc_stk_avg_cost numeric,
    purprtc_calc_avg_cost numeric,
	
    
	
    purprtc_diff_amt numeric,
    purprtc_freight_chrg numeric,
    purprtc_loading_chrg numeric,
    purprtc_unloading_chrg numeric,
    purprtc_other_chrg numeric,
    purprtc_ownfreight_chrg numeric,
    purprtc_agent_commision numeric,
    
    
    purprtc_roi_perc numeric,
    purprtc_max_price numeric,
    purprtc_min_price numeric,    
	
    purprtc_sales_profita numeric,
    purprtc_sales_pricea numeric,
    purprtc_sales_profitb numeric,
    purprtc_sales_priceb numeric,
    purprtc_sales_profitc numeric,
    purprtc_sales_pricec numeric,
    purprtc_old_pricea numeric,
    purprtc_old_priceb numeric,
    purprtc_old_pricec numeric,
    purprtc_bag_amt numeric,
	

	purprtc_remarks character varying,
	purprtc_status boolean,
	
    CONSTRAINT fkey_pur_detail_item_unit FOREIGN KEY (unit_id, item_id)
        REFERENCES public.item_unit_rates (unit_id, item_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) PARTITION BY LIST (acc_year) ;

ALTER TABLE public.purchase_details
    OWNER to postgres;
-- Index: idx_fkey_pur_detail_godown_id

-- DROP INDEX public.idx_fkey_pur_detail_godown_id;

CREATE INDEX idx_fkey_pur_detail_godown_id
    ON public.purchase_details USING btree
    (godown_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_pur_detail_item_id

-- DROP INDEX public.idx_fkey_pur_detail_item_id;

CREATE INDEX idx_fkey_pur_detail_item_id
    ON public.purchase_details USING btree
    (item_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_pur_detail_item_unit

-- DROP INDEX public.idx_fkey_pur_detail_item_unit;

CREATE INDEX idx_fkey_pur_detail_item_unit
    ON public.purchase_details USING btree
    (item_id ASC NULLS LAST, unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_pur_detail_unit_id

-- DROP INDEX public.idx_fkey_pur_detail_unit_id;

CREATE INDEX idx_fkey_pur_detail_unit_id
    ON public.purchase_details USING btree
    (unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_purchase_details_voucher_no

-- DROP INDEX public.idx_purchase_details_voucher_no;

CREATE INDEX idx_purchase_details_voucher_no
    ON public.purchase_details USING btree
    (voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;

-- Partitions SQL

CREATE TABLE public.purchase_details_2023_2024 PARTITION OF public.purchase_details
    FOR VALUES IN ('2023-2024');

CREATE TABLE public.purchase_details_2024_2025 PARTITION OF public.purchase_details
    FOR VALUES IN ('2024-2025');
