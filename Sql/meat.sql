CREATE EXTENSION IF NOT EXISTS "uuid-ossp";


DROP TABLE dairy.mts_shop_inwards;

CREATE TABLE dairy.mts_shop_inwards
(
    msh_serial_id uuid NOT NULL DEFAULT uuid_generate_v4(),
    msh_branch_id integer NOT NULL,
    msh_tenant_id integer NOT NULL,
    msh_comp_id integer NOT NULL,
    msh_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    msh_vchr_no bigint NOT NULL,
    msh_vchr_refno character varying COLLATE pg_catalog."default",
    msh_emp_id integer NOT NULL,
    msh_ent_date timestamp with time zone NOT NULL,
    msh_inw_type character varying(10) COLLATE pg_catalog."default" NOT NULL,
    msh_item_id integer NOT NULL,
    msh_unit_id integer NOT NULL,
    msh_item_count integer NOT NULL,
    msh_item_stock numeric(10,3),
    msh_item_weight numeric(10,3),
    msh_tare_no character varying(100) COLLATE pg_catalog."default",
    msh_tare_weight numeric(10,3),
    msh_net_weight numeric(10,3) NOT NULL,
    msh_from_godown integer,
    msh_to_godown integer,
    msh_rec_status boolean NOT NULL,
    msh_rec_notes character varying COLLATE pg_catalog."default",
    msh_rec_history character varying COLLATE pg_catalog."default",
    msh_record_by character varying(100) COLLATE pg_catalog."default" NOT NULL,
    msh_record_date timestamp with time zone,
    msh_confirm_by character varying(100) COLLATE pg_catalog."default",
    msh_confirm_date timestamp with time zone,
    CONSTRAINT mts_shop_inwards_pkey PRIMARY KEY (msh_serial_id),
    CONSTRAINT fkey_mtshop_inw_br_id FOREIGN KEY (msh_branch_id)
        REFERENCES public.branch_master (branch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_mtshop_inw_comp_id FOREIGN KEY (msh_comp_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_mtshop_inw_item FOREIGN KEY (msh_item_id, msh_unit_id)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
)

TABLESPACE pg_default;

ALTER TABLE dairy.mts_shop_inwards
    OWNER to postgres;
-- Index: idx_mtshop_inw_vchdet

-- DROP INDEX dairy.idx_mtshop_inw_vchdet;

CREATE INDEX idx_mtshop_inw_vchdet
    ON dairy.mts_shop_inwards USING btree
    (msh_branch_id ASC NULLS LAST, msh_comp_id ASC NULLS LAST, msh_acc_year COLLATE pg_catalog."default" ASC NULLS LAST, msh_vchr_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
    
DROP TABLE dairy.mts_meat_inwards;

CREATE TABLE dairy.mts_meat_inwards
(
    mti_serial_id uuid NOT NULL DEFAULT uuid_generate_v4(),
    mti_branch_id integer NOT NULL,
    mti_tenant_id integer NOT NULL,
    mti_comp_id integer NOT NULL,
    mti_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    mti_vchr_no bigint NOT NULL,
    mti_vchr_refno character varying COLLATE pg_catalog."default",
    mti_emp_id integer NOT NULL,
    mti_ent_date timestamp with time zone NOT NULL,
    mti_inw_type character varying(10) COLLATE pg_catalog."default" NOT NULL,
    mti_item_id integer NOT NULL,
    mti_unit_id integer NOT NULL,
    mti_item_count integer NOT NULL,
    mti_item_stock numeric(10,3),
    mti_item_weight numeric(10,3),
    mti_tare_no character varying(100) COLLATE pg_catalog."default",
    mti_tare_weight numeric(10,3),
    mti_net_weight numeric(10,3) NOT NULL,
    mti_from_godown integer,
    mti_to_godown integer,
    mti_rec_status boolean NOT NULL,
    mti_rec_notes character varying COLLATE pg_catalog."default",
    mti_rec_history character varying COLLATE pg_catalog."default",
    mti_record_by character varying(100) COLLATE pg_catalog."default" NOT NULL,
    mti_record_date timestamp with time zone,
    mti_confirm_by character varying(100) COLLATE pg_catalog."default",
    mti_confirm_date timestamp with time zone,
    CONSTRAINT fkey_mti_br_id FOREIGN KEY (mti_branch_id)
        REFERENCES public.branch_master (branch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_mti_comp_id FOREIGN KEY (mti_comp_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_mti_item FOREIGN KEY (mti_item_id, mti_unit_id)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
)

TABLESPACE pg_default;    


DROP TABLE dairy.mts_daily_avg_loss;

CREATE TABLE dairy.mts_daily_avg_loss
(
    awl_serial_id uuid NOT NULL DEFAULT uuid_generate_v4(),
    awl_branch_id integer NOT NULL,
    awl_tenant_id integer NOT NULL,
    awl_comp_id integer NOT NULL,
    awl_ent_date timestamp without time zone NOT NULL,
    awl_item_id integer NOT NULL,
    awl_item_unit integer NOT NULL,
    awl_item_count integer NOT NULL,
    awl_live_weight numeric(10,3),
    awl_meat_weight numeric(10,3),
    awl_diff_weight numeric(10,3),
    awl_weight_loss numeric(10,3),
    awl_rec_status boolean NOT NULL,
    awl_rec_history character varying COLLATE pg_catalog."default",
    awl_record_by character varying(100) COLLATE pg_catalog."default" NOT NULL,
    awl_record_date timestamp with time zone,
    awl_confirm_by character varying(100) COLLATE pg_catalog."default",
    awl_confirm_date timestamp with time zone,
    awl_rec_notes character varying COLLATE pg_catalog."default",
    awl_emp_id integer,
    CONSTRAINT fkey_avg_loss_br_id FOREIGN KEY (awl_branch_id)
        REFERENCES public.branch_master (branch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_avg_loss_comp_id FOREIGN KEY (awl_comp_id)
        REFERENCES public.companys (comp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE RESTRICT,
    CONSTRAINT fkey_avg_loss_item_unit FOREIGN KEY (awl_item_id, awl_item_unit)
        REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
        ON UPDATE CASCADE
        ON DELETE RESTRICT
)

TABLESPACE pg_default;

ALTER TABLE dairy.mts_daily_avg_loss
    OWNER to postgres;
-- Index: idx_avg_loss_serial_id

-- DROP INDEX dairy.idx_avg_loss_serial_id;

CREATE INDEX idx_avg_loss_serial_id
    ON dairy.mts_daily_avg_loss USING btree
    (awl_branch_id ASC NULLS LAST, awl_serial_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_avg_loss_item

-- DROP INDEX dairy.idx_fkey_avg_loss_item;

CREATE INDEX idx_fkey_avg_loss_item
    ON dairy.mts_daily_avg_loss USING btree
    (awl_branch_id ASC NULLS LAST, awl_comp_id ASC NULLS LAST, awl_item_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_ukey_avg_loss

-- DROP INDEX dairy.idx_ukey_avg_loss;

CREATE INDEX idx_ukey_avg_loss
    ON dairy.mts_daily_avg_loss USING btree
    (awl_branch_id ASC NULLS LAST, awl_comp_id ASC NULLS LAST, awl_ent_date ASC NULLS LAST)
    TABLESPACE pg_default;
