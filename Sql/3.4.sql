--CREATE TABLE public.sale_agent_groups
-- Table: public.sale_agent_groups

-- DROP TABLE public.sale_agent_groups;

CREATE TABLE public.sale_agent_groups
(
    agent_group_id integer NOT NULL,
    agent_group_name character varying COLLATE pg_catalog."default" NOT NULL,
    agent_group_code character varying COLLATE pg_catalog."default" NOT NULL,
    agent_group_pos integer,
    agent_group_desc character varying COLLATE pg_catalog."default",
    agent_group_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT sales_agent_groups_pkey PRIMARY KEY (agent_group_id)
)

TABLESPACE pg_default;

ALTER TABLE public.sale_agent_groups
    OWNER to postgres;
    
    
--CREATE TABLE public.sale_agents
-- Table: public.sale_agents

-- DROP TABLE public.sale_agents;

CREATE TABLE public.sale_agents
(
    agent_id bigint NOT NULL,
    agent_group bigint NOT NULL,
    agent_branch_id integer NOT NULL,
    agent_div_id integer NOT NULL,
    agent_name character varying COLLATE pg_catalog."default" NOT NULL,
    agent_code character varying COLLATE pg_catalog."default" NOT NULL,
    agent_addr1 character varying COLLATE pg_catalog."default",
    agent_addr2 character varying COLLATE pg_catalog."default",
    agent_addr3 character varying COLLATE pg_catalog."default",
    agent_pincode character varying(6) COLLATE pg_catalog."default",
    agent_mobile character varying(15) COLLATE pg_catalog."default",
    agent_phone character varying(15) COLLATE pg_catalog."default",
    agent_wapp_no character varying(15) COLLATE pg_catalog."default",
    agent_stcode character(2) COLLATE pg_catalog."default" NOT NULL,
    agent_stname character varying COLLATE pg_catalog."default" NOT NULL,
    agent_pan_no character varying COLLATE pg_catalog."default",
    agent_uidai_no character varying COLLATE pg_catalog."default",
    agent_join_date date,
    agent_photo bytea,
    agent_notes character varying COLLATE pg_catalog."default",
    agent_active boolean NOT NULL,
    agent_status boolean NOT NULL DEFAULT true,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_sale_agent_id PRIMARY KEY (agent_id),
    CONSTRAINT fkey_sale_agent_group FOREIGN KEY (agent_group)
        REFERENCES public.sale_agent_groups (agent_group_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.sale_agents
    OWNER to postgres;
-- Index: idx_fkey_sale_agent_group

-- DROP INDEX public.idx_fkey_sale_agent_group;

CREATE INDEX idx_fkey_sale_agent_group
    ON public.sale_agents USING btree
    (agent_group ASC NULLS LAST)
    TABLESPACE pg_default;    


-- add menu
	--Agents
		--Agent Master
		--Agent Groups Master
--		_____________________
		--Loyalty Program
		--Loyalty Status
		--Loyalty Transaction
		--Loyalty Redemption		
		
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (202, 1, $$Agents$$, null, false, 21.1, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (203, 202, $$Agent Master$$, null, false, 1, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (204, 202, $$Agent Group Master$$, null, false, 2, null, null, true, null);		
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (205, 202, $$Loyalty Programs$$, null, false, 3, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (206, 202, $$Loyalty Status$$, null, false, 4, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (212, 202, $$Loyalty Transaction$$, null, false, 5, null, null, null, null);	
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (207, 202, $$Loyalty Redemption$$, null, false, 6, null, null, null, null);			
		
--CREATE TABLE public.agent_loyalty_prgm
CREATE TABLE public.agent_loyalty_prgm
(
    lsch_id integer NOT NULL,
    lsch_branch_id integer NOT NULL,
    lsch_div_id integer,
    lsch_comp_id integer NOT NULL,
    lsch_name character varying COLLATE pg_catalog."default" NOT NULL,
    lsch_code character varying COLLATE pg_catalog."default",
    lsch_type character varying COLLATE pg_catalog."default" NOT NULL,
    lsch_bill_type character varying COLLATE pg_catalog."default" NOT NULL,
    lsch_agent_type character varying COLLATE pg_catalog."default" NOT NULL,
    lsch_item_type character varying COLLATE pg_catalog."default" NOT NULL,
    lsch_start_date timestamp without time zone NOT NULL,
    lsch_end_date timestamp without time zone NOT NULL,
    lsch_inr_conv boolean NOT NULL,
    lsch_inr_val numeric(15,2) DEFAULT 0.00,
    lsch_qty_weight boolean NOT NULL,
    lsch_recur_apl boolean NOT NULL,
    lsch_bal_apl boolean NOT NULL,
    lsch_round_apl boolean NOT NULL,
    lsch_active boolean NOT NULL,
    lsch_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    lsch_agen_codes bigint[],
    exclude_tax boolean,
    CONSTRAINT agent_loyalty_scheme_pkey PRIMARY KEY (lsch_id)
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_prgm
    OWNER to postgres;
-- Index: idx_agnt_lsch_id

-- DROP INDEX public.idx_agnt_lsch_id;

CREATE INDEX idx_agnt_lsch_id
    ON public.agent_loyalty_prgm USING btree
    (lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
    
--CREATE TABLE public.agent_loyalty_gifts
-- Table: public.agent_loyalty_gifts

-- DROP TABLE public.agent_loyalty_gifts;

CREATE TABLE public.agent_loyalty_gifts
(
    algft_branch_id integer NOT NULL,
    algft_div_id integer NOT NULL,
    algft_lsch_id integer NOT NULL,
    algft_slno integer NOT NULL,
    algft_item_id integer NOT NULL,
    algft_unit_id integer NOT NULL,
    algft_points numeric NOT NULL,
    algft_repeat boolean NOT NULL,
    algft_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_agnt_loyalty_gift_sch_id FOREIGN KEY (algft_lsch_id)
        REFERENCES public.agent_loyalty_prgm (lsch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_gifts
    OWNER to postgres;
-- Index: fki_fkey_agnt_loyalty_gift_sch_id

-- DROP INDEX public.fki_fkey_agnt_loyalty_gift_sch_id;

CREATE INDEX fki_fkey_agnt_loyalty_gift_sch_id
    ON public.agent_loyalty_gifts USING btree
    (algft_lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
--CREATE TABLE public.agent_loyalty_points
-- Table: public.agent_loyalty_points

-- DROP TABLE public.agent_loyalty_points;

CREATE TABLE public.agent_loyalty_points
(
    schpt_branch_id integer NOT NULL,
    schpt_div_id integer NOT NULL,
    schpt_lsch_id integer NOT NULL,
    schpt_slno integer NOT NULL,
    schpt_item_id integer,
    schpt_unit_id integer,
    schpt_exceeds numeric(15,4) NOT NULL,
    schpt_each numeric(15,4) NOT NULL,
    schpt_factor numeric(15,4) NOT NULL,
    schpt_points numeric(15,4) NOT NULL,
    schpt_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_agnt_loyalty_points_sch_id FOREIGN KEY (schpt_lsch_id)
        REFERENCES public.agent_loyalty_prgm (lsch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_points
    OWNER to postgres;
-- Index: idx_fkey_agnt_loyalty_points_sch_id

-- DROP INDEX public.idx_fkey_agnt_loyalty_points_sch_id;

CREATE INDEX idx_fkey_agnt_loyalty_points_sch_id
    ON public.agent_loyalty_points USING btree
    (schpt_lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
--CREATE TABLE public.agent_loyalty_tran_dtl
-- Table: public.agent_loyalty_tran_dtl

-- DROP TABLE public.agent_loyalty_tran_dtl;

CREATE TABLE public.agent_loyalty_tran_dtl
(
    sdtl_branch_id integer NOT NULL,
    sdtl_comp_id integer NOT NULL,
    sdtl_div_id integer NOT NULL,
    sdtl_lsch_id integer NOT NULL,
    sdtl_agent_id integer NOT NULL,
    sdtl_tran_type integer NOT NULL,
    sdtl_tran_date timestamp without time zone NOT NULL,
    sdtl_tran_no bigint NOT NULL,
    sdtl_tran_refno character varying COLLATE pg_catalog."default" NOT NULL,
    sdtl_item_id integer NOT NULL,
    sdtl_unit_id integer NOT NULL,
    sdtl_amt numeric(15,4) NOT NULL,
    sdtl_points numeric(15,4) NOT NULL,
    sdtl_balamt numeric(15,4) NOT NULL,
    sdtl_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_agent_loytran_agent_id FOREIGN KEY (sdtl_agent_id)
        REFERENCES public.sale_agents (agent_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_agent_loytran_sch_id FOREIGN KEY (sdtl_lsch_id)
        REFERENCES public.agent_loyalty_prgm (lsch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_tran_dtl
    OWNER to postgres;
-- Index: idx_agent_loytran_vch_no

-- DROP INDEX public.idx_agent_loytran_vch_no;

CREATE INDEX idx_agent_loytran_vch_no
    ON public.agent_loyalty_tran_dtl USING btree
    (sdtl_tran_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_loytran_agent_id

-- DROP INDEX public.idx_fkey_agent_loytran_agent_id;

CREATE INDEX idx_fkey_agent_loytran_agent_id
    ON public.agent_loyalty_tran_dtl USING btree
    (sdtl_agent_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_loytran_sch_id

-- DROP INDEX public.idx_fkey_agent_loytran_sch_id;

CREATE INDEX idx_fkey_agent_loytran_sch_id
    ON public.agent_loyalty_tran_dtl USING btree
    (sdtl_lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
--CREATE TABLE public.agent_loyalty_tran_hdr
-- Table: public.agent_loyalty_tran_hdr

-- DROP TABLE public.agent_loyalty_tran_hdr;

CREATE TABLE public.agent_loyalty_tran_hdr
(
    shdr_branch_id integer NOT NULL,
    shdr_div_id integer NOT NULL,
    shdr_lsch_id integer NOT NULL,
    shdr_agent_id integer NOT NULL,
    shdr_amount numeric(15,4) NOT NULL,
    shdr_points numeric(15,4) NOT NULL,
    shdr_start_date timestamp without time zone NOT NULL,
    shdr_end_date timestamp without time zone,
    shdr_redeem_date timestamp without time zone,
    shdr_redeem_no integer,
    shdr_redeem_points numeric NOT NULL,
    shdr_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_agent_loyhdr_agent_id FOREIGN KEY (shdr_agent_id)
        REFERENCES public.sale_agents (agent_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_agent_loyhdr_sch_id FOREIGN KEY (shdr_lsch_id)
        REFERENCES public.agent_loyalty_prgm (lsch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_tran_hdr
    OWNER to postgres;
-- Index: idx_agent_loyhdr_id

-- DROP INDEX public.idx_agent_loyhdr_id;

CREATE INDEX idx_agent_loyhdr_id
    ON public.agent_loyalty_tran_hdr USING btree
    (shdr_lsch_id ASC NULLS LAST, shdr_agent_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_loyhdr_agent_id

-- DROP INDEX public.idx_fkey_agent_loyhdr_agent_id;

CREATE INDEX idx_fkey_agent_loyhdr_agent_id
    ON public.agent_loyalty_tran_hdr USING btree
    (shdr_agent_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_loyhdr_sch_id

-- DROP INDEX public.idx_fkey_agent_loyhdr_sch_id;

CREATE INDEX idx_fkey_agent_loyhdr_sch_id
    ON public.agent_loyalty_tran_hdr USING btree
    (shdr_lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
--CREATE TABLE public.agent_loyalty_redeem
-- Table: public.agent_loyalty_redeem

-- DROP TABLE public.agent_loyalty_redeem;

CREATE TABLE public.agent_loyalty_redeem
(
    alrdm_no bigint NOT NULL,
    alrdm_branch_id integer NOT NULL,
    alrdm_div_id integer NOT NULL,
    alrdm_refno integer NOT NULL,
    alrdm_vch_no bigint NOT NULL,
    alrdm_vch_refno character varying(20) COLLATE pg_catalog."default" NOT NULL,
    alrdm_vch_date timestamp without time zone NOT NULL,
    alrdm_lsch_id integer NOT NULL,
    alrdm_agent_id integer NOT NULL,
    alrdm_rdm_amt numeric NOT NULL,
    alrdm_rdm_pv numeric NOT NULL,
    alrdm_bal_amt numeric,
    alrdm_bal_pv numeric NOT NULL,
    alrdm_gift_id integer,
    alrdm_gift_qty numeric,
    alrdm_remarks character varying COLLATE pg_catalog."default",
    alrdm_user_id integer NOT NULL,
    alrdm_counter character varying COLLATE pg_catalog."default" NOT NULL,
    alrdm_prints integer DEFAULT 0,
    alrdm_status boolean DEFAULT true,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_agent_loyalty_redeem PRIMARY KEY (alrdm_lsch_id, alrdm_agent_id, alrdm_no),
    CONSTRAINT fkey_agent_redeem_agent_id FOREIGN KEY (alrdm_agent_id)
        REFERENCES public.sale_agents (agent_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_agent_redeem_sch_id FOREIGN KEY (alrdm_lsch_id)
        REFERENCES public.agent_loyalty_prgm (lsch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.agent_loyalty_redeem
    OWNER to postgres;
-- Index: idx_agent_redeem_vch_no

-- DROP INDEX public.idx_agent_redeem_vch_no;

CREATE INDEX idx_agent_redeem_vch_no
    ON public.agent_loyalty_redeem USING btree
    (alrdm_vch_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_redeem_agent_id

-- DROP INDEX public.idx_fkey_agent_redeem_agent_id;

CREATE INDEX idx_fkey_agent_redeem_agent_id
    ON public.agent_loyalty_redeem USING btree
    (alrdm_agent_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_agent_redeem_sch_id

-- DROP INDEX public.idx_fkey_agent_redeem_sch_id;

CREATE INDEX idx_fkey_agent_redeem_sch_id
    ON public.agent_loyalty_redeem USING btree
    (alrdm_lsch_id ASC NULLS LAST)
    TABLESPACE pg_default;
    

    

    

--insert data from old table sales_agents ===> sale_agents
--DROP TABLE sales_agents;
DROP FUNCTION public.fsales_agents;

--change sales table agent_id column type to bigint
ALTER TABLE sales ALTER COLUMN agent_id TYPE bigint;

--change sales return table agent_id column type to bigint
ALTER TABLE sales_return ALTER COLUMN agent_id TYPE bigint;
		
--function suppliers
DROP FUNCTION public.fsupplier_master;

CREATE OR REPLACE FUNCTION public.fsupplier_master(
	iflag integer,
	isup_company integer DEFAULT NULL::integer,
	isup_group integer DEFAULT NULL::integer,
	isup_id integer DEFAULT NULL::integer,
	isup_name text DEFAULT NULL::text,
	isup_address1 text DEFAULT NULL::text,
	isup_address2 text DEFAULT NULL::text,
	isup_address3 text DEFAULT NULL::text,
	istate_code character varying DEFAULT NULL::character varying,
	ipincode text DEFAULT NULL::text,
	isup_short text DEFAULT NULL::text,
	isup_tel text DEFAULT NULL::text,
	isup_phone text DEFAULT NULL::text,
	imail_id text DEFAULT NULL::text,
	iwebsite_address character varying DEFAULT NULL::character varying,
	icheque_pre_name text DEFAULT NULL::text,
	icredit_days integer DEFAULT NULL::integer,
	ipurchase_type integer DEFAULT NULL::integer,
	isup_status boolean DEFAULT NULL::boolean,
	igst_type character varying DEFAULT NULL::character varying,
	igst_no character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	iis_customer boolean DEFAULT NULL::boolean,
	icollection_days character varying DEFAULT NULL::character varying,
	iregional_name character varying DEFAULT NULL::character varying,
	iregional_address1 character varying DEFAULT NULL::character varying,
	iregional_address2 character varying DEFAULT NULL::character varying,
	iregional_address3 character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iis_godown boolean DEFAULT NULL::boolean,
	istate_name character varying DEFAULT NULL::character varying,
	iwhatsapp_no character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_ledgers WHERE ledger_code = isup_id)
		THEN
			INSERT INTO public.acc_ledgers
				(company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				 ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email,
				 ledger_tel, ledger_phone, bill_balance, gst_no, pan_no, gst_type, state_code, active_status,
				 status, ledger_entry, is_godown, state_name, whatsapp_no)
				VALUES (isup_company, 49, isup_name, isup_short, isup_address1, isup_address2, isup_address3,
						ipincode, iregional_name, iregional_address1, iregional_address2, iregional_address3,
						imail_id, isup_tel, isup_phone, true, igst_no, ipan_no, igst_type, istate_code,
						isup_status, true, false, iis_godown, istate_name, iwhatsapp_no) RETURNING ledger_code INTO isup_id;

			INSERT INTO public.suppliers
				(sup_id, sup_name, sup_address1, sup_address2, sup_address3, pincode, state_code, sup_short,
				 sup_tel, sup_phone, mail_id, credit_days, purchase_type, active_status, sup_group, sup_company,
				 website_address, cash_disc_perc, is_customer, collection_days, gst_no, pan_no, gst_type,
				 regional_name, regional_address1, regional_address2, regional_address3, status,
				 is_godown, state_name, whatsapp_no)
				VALUES (isup_id, isup_name, isup_address1, isup_address2, isup_address3, ipincode, istate_code,
				 		isup_short, isup_tel, isup_phone, imail_id, icredit_days, ipurchase_type, isup_status,
				 		isup_group, isup_company, iwebsite_address, icash_disc_perc, iis_customer, icollection_days,
				 		igst_no, ipan_no, igst_type, iregional_name, iregional_address1, iregional_address2,
				 		iregional_address3, true, iis_godown, istate_name, iwhatsapp_no);
						
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);						
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>10, ilog_keyno=>isup_id) INTO source_json;
			
			UPDATE public.acc_ledgers
				SET company_id = isup_company, ledger_ename = isup_name, ledger_short = isup_short,
					ledger_eadd1 = isup_address1, ledger_eadd2 = isup_address2, ledger_eadd3 = isup_address3,
					ledger_pincode = ipincode, state_code = istate_code, ledger_tname = iregional_name,
					ledger_tadd1 = iregional_address1, ledger_tadd2 = iregional_address2,
					ledger_tadd3 = iregional_address3, ledger_email = imail_id, ledger_tel = isup_tel,
					ledger_phone = isup_phone, gst_no = igst_no,  pan_no = ipan_no,  gst_type = igst_type,
					is_godown = iis_godown, active_status = isup_status, state_name = istate_name, whatsapp_no = iwhatsapp_no
				WHERE ledger_code  = isup_id;

			UPDATE public.suppliers
				SET sup_name = isup_name, sup_address1 = isup_address1,  sup_address2 = isup_address2, 
					sup_address3 = isup_address3, pincode = ipincode, state_code = istate_code,
					sup_short = isup_short, sup_tel = isup_tel, sup_phone = isup_phone, mail_id = imail_id,
					credit_days = icredit_days, purchase_type = ipurchase_type, active_status = isup_status, 
					sup_group = isup_group, sup_company = isup_company, website_address = iwebsite_address, 
					cash_disc_perc = icash_disc_perc, is_customer = iis_customer, collection_days = icollection_days,
					gst_no = igst_no, pan_no = ipan_no, gst_type = igst_type, regional_name = iregional_name, 
					regional_address1 = iregional_address1, regional_address2 = iregional_address2, 
					regional_address3 = iregional_address3, is_godown = iis_godown, state_name = istate_name, whatsapp_no = iwhatsapp_no
				WHERE sup_id = isup_id;
				
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		OPEN icursor FOR 
		SELECT isup_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.suppliers WHERE sup_id = isup_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers SET active_status = false WHERE ledger_code = isup_id;
		UPDATE public.suppliers SET active_status = false WHERE sup_id = isup_id RETURNING sup_name INTO isup_name;		
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	ELSIF (iflag = 4)	--duplicate supplier name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_ledgers WHERE lower(ledger_ename) = lower(isup_name) AND ledger_code != isup_id AND status = true;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--supplier bulk upload
	THEN
		SELECT group_id INTO isup_group FROM public.supplier_groups LIMIT 1;
		SELECT state_name INTO istate_name FROM public.state_codes WHERE state_code = istate_code LIMIT 1;

		PERFORM public.fsupplier_master(iflag:=1, isup_company:=isup_company, isup_group:=isup_group, isup_id:=isup_id,
						  isup_name:=isup_name, isup_address1:=isup_address1, isup_address2:=isup_address2,
						  isup_address3:=isup_address3, ipincode:=ipincode, istate_code:=istate_code,
						  isup_short:=isup_short, isup_tel:=isup_tel, isup_phone:=isup_phone, imail_id:=imail_id,
						  iwebsite_address:=iwebsite_address, icredit_days:=icredit_days, ipurchase_type:=ipurchase_type,
						  isup_status:=isup_status, igst_type:=igst_type, igst_no:=igst_no,
						  ipan_no:=ipan_no, icash_disc_perc:=icash_disc_perc, iregional_name:=iregional_name,
						  iregional_address1:=iregional_address1, iregional_address2:=iregional_address2,
						  iregional_address3:=iregional_address3, iuser_id:=iuser_id,
						  iis_godown:=iis_godown, istate_name:=istate_name);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;		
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
	iuserid integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer)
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
			
	ELSIF (iflag = 49)	--select active balance 	//used
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance FROM public.acc_vouchers WHERE acc_year = iaccyear AND ledger_code = iuniquecode;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 50)	--active price levels
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name, level_uname FROM public.price_levels WHERE level_status = true AND level_id < 5 ORDER BY level_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 51)	--select all tax list
	THEN
		OPEN icursor FOR
		SELECT * FROM public.tax_master ORDER BY tax_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 52)	--select active branch list
	THEN
		OPEN icursor FOR
		SELECT branch_id, branch_name FROM public.branch_master WHERE active_status = true;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--create app_utils.fm_agent_groups
CREATE OR REPLACE FUNCTION app_utils.fm_agent_groups(
	iflag integer,
	iagent_group_id bigint DEFAULT NULL::bigint,
	iagent_group_name character varying DEFAULT NULL::character varying,
	iagent_group_code character varying DEFAULT NULL::character varying,
	iagent_group_pos integer DEFAULT NULL::integer,
	iagent_group_desc character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sale_agent_groups WHERE agent_group_id = iagent_group_id)
		THEN
			SELECT COALESCE(max(agent_group_id),0)+1 INTO iagent_group_id
				FROM public.sale_agent_groups;
				
			iagent_group_code := CONCAT('AGGRP-', iagent_group_id);
				
			INSERT INTO public.sale_agent_groups(
				agent_group_id, agent_group_name, agent_group_code, agent_group_pos, agent_group_desc, agent_group_status, created_on, created_by)
				VALUES (iagent_group_id, iagent_group_name, iagent_group_code, iagent_group_pos, iagent_group_desc, true, NOW(), iuser_name);
		ELSE
			UPDATE public.sale_agent_groups
				SET agent_group_name = iagent_group_name,
					agent_group_pos = iagent_group_pos,
					agent_group_desc = iagent_group_desc
				WHERE agent_group_id = iagent_group_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT iagent_group_code AS group_code;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sale_agent_groups WHERE agent_group_id = iagent_group_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.sale_agent_groups
			SET agent_group_status = false,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE agent_group_id = iagent_group_id;
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.sale_agent_groups WHERE lower(agent_group_name) = lower(iagent_group_name) AND agent_group_status = true AND agent_group_id != iagent_group_id;
		RETURN NEXT icursor;		
				
	END IF;
END;
$BODY$;

--create app_utils.fm_sale_agents
-- FUNCTION: app_utils.fm_sale_agents(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, date, bytea, character varying, boolean, integer, character varying)

-- DROP FUNCTION app_utils.fm_sale_agents(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, date, bytea, character varying, boolean, integer, character varying);

CREATE OR REPLACE FUNCTION app_utils.fm_sale_agents(
	iflag integer,
	iagent_id integer DEFAULT NULL::integer,
	iagent_group integer DEFAULT NULL::integer,
	iagent_branch_id integer DEFAULT NULL::integer,
	iagent_div_id integer DEFAULT NULL::integer,
	iagent_name character varying DEFAULT NULL::character varying,
	iagent_code character varying DEFAULT NULL::character varying,
	iagent_addr1 character varying DEFAULT NULL::character varying,
	iagent_addr2 character varying DEFAULT NULL::character varying,
	iagent_addr3 character varying DEFAULT NULL::character varying,
	iagent_pincode character varying DEFAULT NULL::character varying,
	iagent_mobile character varying DEFAULT NULL::character varying,
	iagent_phone character varying DEFAULT NULL::character varying,
	iagent_wapp_no character varying DEFAULT NULL::character varying,
	iagent_stcode character varying DEFAULT NULL::character varying,
	iagent_stname character varying DEFAULT NULL::character varying,
	iagent_pan_no character varying DEFAULT NULL::character varying,
	iagent_uidai_no character varying DEFAULT NULL::character varying,
	iagent_join_date date DEFAULT NULL::date,
	iagent_photo bytea DEFAULT NULL::bytea,
	iagent_notes character varying DEFAULT NULL::character varying,
	iagent_active boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_ledgers WHERE ledger_code = iagent_id)
		THEN
			INSERT INTO public.acc_ledgers
				(company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				 ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email,
				 ledger_tel, ledger_phone, bill_balance, gst_no, pan_no, gst_type, state_code, active_status,
				 status, ledger_entry, is_godown, state_name)
				VALUES (0, 24, concat(iagent_name, '(Sales Agent)'), iagent_code, iagent_addr1, iagent_addr2,
						iagent_addr3, iagent_pincode, concat(iagent_name, '(Sales Agent)'), iagent_addr1, iagent_addr2, iagent_addr3,
						null, iagent_mobile, iagent_phone, false, '', '', 'UnRegistered', '33',
						true, true, false, false, iagent_stname) RETURNING ledger_code INTO iagent_id;
						
			INSERT INTO public.sale_agents(
				agent_id, agent_group, agent_branch_id, agent_div_id, agent_name, agent_code, agent_addr1, agent_addr2, agent_addr3, agent_pincode, agent_mobile, agent_phone, agent_wapp_no, agent_stcode, agent_stname, agent_pan_no, agent_uidai_no, agent_join_date, agent_photo, agent_notes, agent_status, agent_active, created_on, created_by)
				VALUES (iagent_id, iagent_group, iagent_branch_id, iagent_div_id, iagent_name, iagent_code,
						iagent_addr1, iagent_addr2, iagent_addr3, iagent_pincode, iagent_mobile, iagent_phone,
						iagent_wapp_no, iagent_stcode, iagent_stname, iagent_pan_no, iagent_uidai_no, iagent_join_date,
						iagent_photo, iagent_notes, true, iagent_active, NOW(), iuser_name);
		ELSE
			
			UPDATE public.acc_ledgers
				SET ledger_ename = CONCAT(iagent_name, '(Sales Agent)'), ledger_short = iagent_code,
					ledger_eadd1 = iagent_addr1, ledger_eadd2 = iagent_addr2, ledger_eadd3 = iagent_addr3,
					ledger_tname = CONCAT(iagent_name, '(Sales Agent)'), ledger_tadd1 = iagent_addr1, ledger_tadd2 = iagent_addr2,
					ledger_tadd3 = iagent_addr3, ledger_tel = iagent_phone, ledger_phone = iagent_mobile,
					bill_balance = false
				WHERE ledger_code = iagent_id;
				
			UPDATE public.sale_agents
				SET agent_group = iagent_group, agent_branch_id = iagent_branch_id, agent_div_id = iagent_div_id,
					agent_name = iagent_name, agent_code = iagent_code, agent_addr1 = iagent_addr1,
					agent_addr2 = iagent_addr2, agent_addr3 = iagent_addr3, agent_pincode = iagent_pincode,
					agent_mobile = iagent_mobile, agent_phone = iagent_phone, agent_wapp_no = iagent_wapp_no,
					agent_stcode = iagent_stcode, agent_stname = iagent_stname, agent_pan_no = iagent_pan_no,
					agent_uidai_no = iagent_uidai_no, agent_join_date = iagent_join_date, agent_photo = iagent_photo,
					agent_notes = iagent_notes, agent_status = true, agent_active = iagent_active, modified_on = NOW(), modified_by = iuser_name
				WHERE agent_id = iagent_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT iagent_code AS agent_code;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT SA.*, AG.agent_group_name
			FROM public.sale_agents SA
				 INNER JOIN public.sale_agent_groups AG ON AG.agent_group_id = SA.agent_group
			WHERE SA.agent_id = iagent_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers
			SET active_status = false
			WHERE ledger_code = iagent_id;
		
		UPDATE public.sale_agents
			SET agent_active = false,
				agent_status = false,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE agent_id = iagent_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	ELSIF (iflag = 4)	--duplicate agent name
	THEN
		OPEN icursor FOR
		SELECT 1
			FROM public.acc_ledgers
			WHERE lower(ledger_ename) = lower(concat(iagent_name, '(Sales Agent)'))
				  AND ledger_code != iagent_id;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--duplicate agent mobile no
	THEN
		OPEN icursor FOR
		SELECT agent_name
			FROM public.sale_agents
			WHERE lower(agent_mobile) = lower(iagent_mobile)
				  AND agent_id != iagent_id;
		RETURN icursor;		
	END IF;
END;
$BODY$;

ALTER FUNCTION app_utils.fm_sale_agents(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, character varying, date, bytea, character varying, boolean, integer, character varying)
    OWNER TO postgres;




--create app_utils.fm_agent_loyalty
-- FUNCTION: app_utils.fm_agent_loyalty(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, timestamp without time zone, timestamp without time zone, boolean, numeric, boolean, boolean, boolean, boolean, boolean, boolean, character varying, character varying, integer, character varying, character varying)

-- DROP FUNCTION app_utils.fm_agent_loyalty(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, timestamp without time zone, timestamp without time zone, boolean, numeric, boolean, boolean, boolean, boolean, boolean, boolean, character varying, character varying, integer, character varying, character varying);

CREATE OR REPLACE FUNCTION app_utils.fm_agent_loyalty(
	iflag integer,
	ilsch_id integer DEFAULT NULL::integer,
	ilsch_branch_id integer DEFAULT NULL::integer,
	ilsch_div_id integer DEFAULT NULL::integer,
	ilsch_comp_id integer DEFAULT NULL::integer,
	ilsch_name character varying DEFAULT NULL::character varying,
	ilsch_code character varying DEFAULT NULL::character varying,
	ilsch_type character varying DEFAULT NULL::character varying,
	ilsch_bill_type character varying DEFAULT NULL::character varying,
	ilsch_agent_type character varying DEFAULT NULL::character varying,
	ilsch_item_type character varying DEFAULT NULL::character varying,
	ilsch_start_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilsch_end_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilsch_inr_conv boolean DEFAULT NULL::boolean,
	ilsch_inr_val numeric DEFAULT NULL::numeric,
	ilsch_qty_weight boolean DEFAULT NULL::boolean,
	ilsch_recur_apl boolean DEFAULT NULL::boolean,
	ilsch_bal_apl boolean DEFAULT NULL::boolean,
	ilsch_round_apl boolean DEFAULT NULL::boolean,
	ilsch_active boolean DEFAULT NULL::boolean,
	ilsch_status boolean DEFAULT NULL::boolean,
	ipoints_xml character varying DEFAULT NULL::character varying,
	igift_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	ilsch_agent_codes character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor	refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.agent_loyalty_prgm WHERE lsch_id = ilsch_id)
		THEN
			ilsch_id := (SELECT COALESCE(max(lsch_id),0)+1 FROM public.agent_loyalty_prgm);
			ilsch_code := CONCAT('Loy-', ilsch_id);
			
			INSERT INTO public.agent_loyalty_prgm(
				lsch_id, lsch_branch_id, lsch_div_id, lsch_comp_id, lsch_name, lsch_code, lsch_type, lsch_bill_type, lsch_agent_type, lsch_item_type, lsch_start_date, lsch_end_date, lsch_inr_conv, lsch_inr_val, lsch_qty_weight, lsch_recur_apl, lsch_bal_apl, lsch_round_apl, lsch_active, lsch_status, lsch_agen_codes, created_on, created_by)
				VALUES (ilsch_id, ilsch_branch_id, ilsch_div_id, ilsch_comp_id, ilsch_name, ilsch_code, ilsch_type,
						ilsch_bill_type, ilsch_agent_type, ilsch_item_type, ilsch_start_date, ilsch_end_date,
						ilsch_inr_conv, ilsch_inr_val, ilsch_qty_weight, ilsch_recur_apl, ilsch_bal_apl,
						ilsch_round_apl, ilsch_active, ilsch_status, string_to_array(ilsch_agent_codes, ',')::bigint[], NOW(), iuser_name);
		ELSE
			DELETE FROM public.agent_loyalty_points WHERE schpt_lsch_id = ilsch_id;
			DELETE FROM public.agent_loyalty_gifts WHERE algft_lsch_id = ilsch_id;
			
			UPDATE public.agent_loyalty_prgm
				SET lsch_branch_id = ilsch_branch_id, lsch_div_id = ilsch_div_id, lsch_comp_id = ilsch_comp_id,
					lsch_name = ilsch_name, lsch_type = ilsch_type, lsch_bill_type = ilsch_bill_type,
					lsch_agent_type = ilsch_agent_type, lsch_item_type = ilsch_item_type, lsch_start_date = ilsch_start_date,
					lsch_end_date = ilsch_end_date, lsch_inr_conv = ilsch_inr_conv, lsch_inr_val = ilsch_inr_val,
					lsch_qty_weight = ilsch_qty_weight, lsch_recur_apl = ilsch_recur_apl, lsch_bal_apl = ilsch_bal_apl,
					lsch_round_apl = ilsch_round_apl, lsch_active = ilsch_active, modified_on = NOW(), modified_by = iuser_name,
					lsch_agen_codes = string_to_array(ilsch_agent_codes, ',')::bigint[]
				WHERE lsch_id = ilsch_id;
		END IF;	
		
		FOREACH ixml in array xpath('//PVList', XMLPARSE(CONTENT ipoints_xml))
		LOOP
			INSERT INTO public.agent_loyalty_points(
				schpt_branch_id, schpt_div_id, schpt_lsch_id, schpt_slno, schpt_item_id, schpt_unit_id, schpt_exceeds, schpt_each, schpt_factor, schpt_points, schpt_status, created_on, created_by)
				VALUES (ilsch_branch_id, ilsch_div_id, ilsch_id,
						((xpath('//lspt_slno/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_exceeds/text()', ixml))[1]::text)::numeric,
						((xpath('//lspt_each/text()', ixml))[1]::text)::numeric,
						(((xpath('//lspt_points/text()', ixml))[1]::text)::numeric / ((xpath('//lspt_each/text()', ixml))[1]::text)::numeric)::DECIMAL(15,4),
						((xpath('//lspt_points/text()', ixml))[1]::text)::numeric,
						true, NOW(), iuser_name);
		END LOOP;
		
		FOREACH ixml in array xpath('//PrizeList', XMLPARSE(CONTENT igift_xml))
		LOOP
			INSERT INTO public.agent_loyalty_gifts(
				algft_branch_id, algft_div_id, algft_lsch_id, algft_slno, algft_item_id, algft_unit_id, algft_points, algft_repeat, algft_status, created_on, created_by)
				VALUES (ilsch_branch_id, ilsch_div_id, ilsch_id,
						((xpath('//gift_slno/text()', ixml))[1]::text)::integer,
						((xpath('//gift_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//gift_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//gift_points/text()', ixml))[1]::text)::numeric,
						((xpath('//gift_repeat/text()', ixml))[1]::text)::boolean,
						true, NOW(), iuser_name);
		END LOOP;
		
		OPEN icursor FOR 
		SELECT ilsch_code AS lsch_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select scheme
	THEN
		OPEN icursor FOR
		SELECT * FROM public.agent_loyalty_prgm WHERE lsch_id = ilsch_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --select agents
	THEN
		OPEN icursor FOR
		SELECT TMP.*
			FROM public.agent_loyalty_prgm AS SCH
				 LEFT JOIN LATERAL (
    				SELECT agent_group_id AS agent_id, agent_group_name AS agent_name
    				FROM public.sale_agent_groups
    				WHERE agent_group_id = ANY(SCH.lsch_agen_codes)
      						AND SCH.lsch_agent_type = 'Only Selected Groups'

    				UNION ALL
					 
    				SELECT 
        				agent_id, agent_name
    				FROM public.sale_agents
    				WHERE agent_id = ANY(SCH.lsch_agen_codes)
      					AND SCH.lsch_agent_type = 'Only Selected Agents'
			) AS TMP ON TRUE
		WHERE SCH.lsch_id = ilsch_id
		ORDER BY TMP.agent_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) --select pv detail
	THEN
		OPEN icursor FOR
		SELECT
			TMP.*, PV.schpt_item_id, PV.schpt_unit_id, PV.schpt_exceeds, PV.schpt_each, PV.schpt_points
			FROM
				public.agent_loyalty_points PV
				INNER JOIN public.agent_loyalty_prgm SCH ON SCH.lsch_id = PV.schpt_lsch_id
				LEFT JOIN LATERAL (
					SELECT category_name AS item_ename, '' AS unit_desc
						FROM public.item_categories
						WHERE category_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Brands'
					
					UNION ALL
					
					SELECT item_group_name AS item_ename, '' AS unit_desc
						FROM public.item_group_master
						WHERE item_group_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Groups'
					
					UNION ALL
					
					SELECT section_name AS item_ename, '' AS unit_desc
						FROM public.item_sections
						WHERE section_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Sections'
					
					UNION ALL
					
					SELECT ITEM.item_ename, UNIT.unit_desc
						FROM public.item_master ITEM
							 INNER JOIN public.units UNIT ON UNIT.unit_id = PV.schpt_unit_id
						WHERE ITEM.item_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Items'
				)TMP ON true
			WHERE PV.schpt_lsch_id = ilsch_id
			ORDER BY PV.schpt_slno;
			
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) --select prize
	THEN
		OPEN icursor FOR
		SELECT
			GIFT.algft_points, GIFT.algft_item_id, GIFT.algft_unit_id, UNIT.unit_desc,
			ITEM.item_ename, GIFT.algft_repeat
			FROM
				public.agent_loyalty_gifts GIFT
				INNER JOIN public.item_master ITEM ON ITEM.item_id = GIFT.algft_item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = GIFT.algft_unit_id
			WHERE
				GIFT.algft_lsch_id = ilsch_id
			ORDER BY
				GIFT.algft_slno;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 7)	--select item group
	THEN
		IF (ilsch_item_type = 'Only Selected Items')
		THEN
			OPEN icursor FOR
			SELECT ITEM.item_tname, ITEM.item_ename, RATE.unit_id, UOM.unit_desc
				FROM public.item_master ITEM
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
					 INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
				WHERE ITEM.item_id = ilsch_id;
			RETURN NEXT icursor;
				
		ELSIF (ilsch_item_type = 'Only Selected Groups')
		THEN
			OPEN icursor FOR
			SELECT item_group_name AS item_tname, item_group_name AS item_ename, '' AS unit_id, '' AS unit_desc
				FROM public.item_group_master
					WHERE item_group_id = ilsch_id;
			RETURN NEXT icursor;
					
		ELSIF (ilsch_item_type = 'Only Selected Brands')
		THEN
			OPEN icursor FOR
			SELECT category_name AS item_tname, category_name AS item_ename, '' AS unit_id, '' AS unit_desc
				FROM public.item_categories
				WHERE category_id = ilsch_id;
			RETURN NEXT icursor;				
				
		ELSIF (ilsch_item_type = 'Only Selected Sections')
		THEN
			OPEN icursor FOR
			SELECT section_name AS item_tname, section_name AS item_ename, '' AS unit_id, '' AS unit_desc
				FROM public.item_sections
				WHERE section_id = ilsch_id;
			RETURN NEXT icursor;
		END IF;		
		
	ELSIF (iflag = 8)	--select agent group
	THEN
		IF (ilsch_agent_type = 'Only Selected Agents')
		THEN
			OPEN icursor FOR
			SELECT agent_name FROM public.sale_agents WHERE agent_id = ilsch_id;
			RETURN NEXT icursor;
		ELSIF (ilsch_agent_type = 'Only Selected Groups')
		THEN
			OPEN icursor FOR
			SELECT agent_group_name AS agent_name FROM public.sale_agent_groups WHERE agent_group_id = ilsch_id;
			RETURN NEXT icursor;
		END IF;
		
	ELSIF (iflag = 9)	--gift product
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, RATE.unit_id, UOM.unit_desc
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
				 INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
			WHERE ITEM.item_id = ilsch_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--delete
	THEN
		UPDATE public.agent_loyalty_prgm
			SET lsch_status = false,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE lsch_id = ilsch_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11) --loyalty programs active list
	THEN 		
		OPEN icursor FOR
		SELECT lsch_id, lsch_name
			FROM public.agent_loyalty_prgm
			WHERE lsch_active = true
				 AND lsch_status = true
			ORDER BY lsch_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 12)	--find duplicate program name
	THEN
		OPEN icursor FOR
		SELECT 1
			FROM public.agent_loyalty_prgm
			WHERE lower(lsch_name) = lower(ilsch_name)
				AND lsch_status = true
				AND lsch_id != ilsch_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION app_utils.fm_agent_loyalty(integer, integer, integer, integer, integer, character varying, character varying, character varying, character varying, character varying, character varying, timestamp without time zone, timestamp without time zone, boolean, numeric, boolean, boolean, boolean, boolean, boolean, boolean, character varying, character varying, integer, character varying, character varying)
    OWNER TO postgres;


--create app_utils.fx_agent_loyalty_points
-- FUNCTION: app_utils.fx_agent_loyalty_points(integer, integer, integer, integer, character varying, bigint)

-- DROP FUNCTION app_utils.fx_agent_loyalty_points(integer, integer, integer, integer, character varying, bigint);

CREATE OR REPLACE FUNCTION app_utils.fx_agent_loyalty_points(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	idiv_id integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint)
    RETURNS void
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$
DECLARE 
    rec_sales RECORD;
    rec_sch RECORD;
    rec_item RECORD;
    var_points NUMERIC DEFAULT 0;
    var_amount NUMERIC DEFAULT 0;
    var_loyarray NUMERIC[];
    tmparray NUMERIC[];
BEGIN
    -- Process insert points (sales)
    IF iflag = 1 THEN
        -- Fetch sales record
        SELECT voucher_no, company_id, sale_date, agent_id, sale_type, bill_refno, gross_amt, bill_amt
        INTO rec_sales
        FROM public.sales
        WHERE acc_year = iacc_year
          AND voucher_no = ivoucher_no;

        -- Fetch applicable loyalty schemes
        FOR rec_sch IN
            SELECT
                lsch_id, lsch_type, lsch_item_type
            FROM 
                public.agent_loyalty_prgm AS SCH
                INNER JOIN public.sale_agents AS AGNT ON AGNT.agent_id = rec_sales.agent_id
            WHERE 
                (
                    (SCH.lsch_agent_type = 'Only Selected Groups' AND SCH.lsch_agen_codes @> ARRAY[AGNT.agent_group]) OR
                    (SCH.lsch_agent_type = 'Only Selected Agents' AND SCH.lsch_agen_codes @> ARRAY[rec_sales.agent_id]) OR
                    (SCH.lsch_agent_type = 'All Agents')
                )
                AND rec_sales.sale_date::date BETWEEN SCH.lsch_start_date::date AND SCH.lsch_end_date::date
                --AND SCH.lsch_bill_type IN ('All Bills', rec_sales.sale_type)
                AND SCH.lsch_comp_id IN (0, rec_sales.company_id)
                AND SCH.lsch_active = TRUE
                AND SCH.lsch_status = TRUE
        LOOP
            var_points := 0;
            var_amount := 0;
            var_loyarray := array[array[0, 0, 0, 0], array[0, 0, 0, 0]];

            -- Process Based on Item Master Points
            IF rec_sch.lsch_type = 'Based on Item Master Points' THEN
                SELECT
                    SUM(ITEM.loyalty_pv * SD.item_qty)::decimal(15,2), 
                    SUM(SD.net_amount)::decimal(15,2)
                INTO
                    var_points, var_amount
                FROM
                    public.sale_details AS SD
                    INNER JOIN public.item_master AS ITEM ON ITEM.item_id = SD.item_id
                WHERE
                    SD.acc_year = iacc_year 
                    AND SD.voucher_no = ivoucher_no;

                var_loyarray := array[0, 0, var_amount, var_points];

            -- Process Based on Bill Amount
            ELSIF rec_sch.lsch_type = 'Based on Bill Amount' THEN
                var_amount := rec_sales.bill_amt;

                SELECT 
                    (schpt_factor * var_amount)::decimal(15,2) 
                INTO var_points
                FROM 
                    public.agent_loyalty_points
                WHERE 
                    schpt_exceeds <= var_amount
                    AND schpt_lsch_id = rec_sch.lsch_id
                ORDER BY 
                    schpt_slno DESC 
                LIMIT 1;

                var_loyarray := array[0, 0, var_amount, var_points];
				
            -- Process Based on Item Qty OR Item Amount
            ELSIF rec_sch.lsch_type = 'Based on Item Qty' OR rec_sch.lsch_type = 'Based on Item Weight' THEN
				FOR rec_item IN
					SELECT schpt_item_id, schpt_unit_id
						FROM public.agent_loyalty_points
						WHERE schpt_lsch_id = rec_sch.lsch_id
				LOOP
					SELECT 
    					CASE
        					WHEN rec_sch.lsch_type = 'Based on Item Qty' THEN SUM(SD.item_qty)::decimal(15,2)
							WHEN rec_sch.lsch_type = 'Based on Item Weight' THEN SUM(SD.item_qty * IUR.unit_rmks::NUMERIC)::decimal(15,2)
						END
						INTO var_amount
					FROM
    					public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					WHERE 
    					SD.acc_year = iacc_year 
    					AND SD.voucher_no = ivoucher_no
    					AND (
        					(rec_sch.lsch_item_type = 'Only Selected Brands' AND ITEM.item_category = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Groups' AND ITEM.item_group_id = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Sections' AND ITEM.item_section = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Items' AND SD.item_id = rec_item.schpt_item_id AND SD.unit_id = rec_item.schpt_unit_id)
    						);

                	SELECT 
                    	(schpt_factor * var_amount)::decimal(15,2)
                		INTO var_points
                	FROM 
                    	public.agent_loyalty_points
                	WHERE 
                    	schpt_exceeds <= var_amount
                    	AND schpt_lsch_id = rec_sch.lsch_id
                	ORDER BY 
                    	schpt_slno DESC 
                	LIMIT 1;
					
					var_loyarray := var_loyarray || array[rec_item.schpt_item_id, rec_item.schpt_unit_id, var_amount, var_points];
				END LOOP;
            END IF;

            -- Process Loyalty Points
            var_amount := 0;
            var_points := 0;
            FOREACH tmparray SLICE 1 IN ARRAY var_loyarray LOOP
                IF tmparray[4] > 0 THEN
                    INSERT INTO public.agent_loyalty_tran_dtl(
                        sdtl_branch_id, sdtl_div_id, sdtl_comp_id, sdtl_lsch_id, sdtl_agent_id, sdtl_tran_type,
                        sdtl_tran_date, sdtl_tran_no, sdtl_tran_refno, sdtl_item_id, sdtl_unit_id, sdtl_amt,
                        sdtl_points, sdtl_balamt, sdtl_status, created_on, created_by)
                    VALUES (
                        ibranch_id, idiv_id, icomp_id, rec_sch.lsch_id, rec_sales.agent_id, 5,
                        rec_sales.sale_date, ivoucher_no, rec_sales.bill_refno, tmparray[1], tmparray[2], tmparray[3],
                        tmparray[4], 0, TRUE, NOW(), NULL);

                    var_amount := var_amount + tmparray[3];
                    var_points := var_points + tmparray[4];
                END IF;
            END LOOP;
			
			-- Process to insrt in transaction header
			IF var_points > 0 THEN
    			IF NOT EXISTS (
        			SELECT 1 
        			FROM public.agent_loyalty_tran_hdr 
        			WHERE shdr_lsch_id = rec_sch.lsch_id AND shdr_agent_id = rec_sales.agent_id
    			) THEN
        			-- Insert a new record if it doesn't exist
					INSERT INTO public.agent_loyalty_tran_hdr(
						shdr_branch_id, shdr_div_id, shdr_lsch_id, shdr_agent_id, shdr_amount, shdr_points, shdr_start_date, shdr_redeem_points, shdr_status)
						VALUES (ibranch_id, idiv_id, rec_sch.lsch_id, rec_sales.agent_id, var_amount, var_points, NOW(), 0, true);        			
    			ELSE
        			-- Update the existing record if it exists
        			UPDATE public.agent_loyalty_tran_hdr
        			SET 
            			shdr_amount = shdr_amount + var_amount::DECIMAL(15,2),
            			shdr_points = shdr_points + var_points::DECIMAL(15,2)
        			WHERE 
            			shdr_lsch_id = rec_sch.lsch_id AND shdr_agent_id = rec_sales.agent_id;
    			END IF;
			END IF;
        END LOOP;
		
	--revert sales points
	ELSIF (iflag = 2) THEN
		UPDATE public.agent_loyalty_tran_hdr AS hdr
		SET
    		shdr_amount = hdr.shdr_amount - subquery.ls_amt,
    		shdr_points = hdr.shdr_points - subquery.ls_points
		FROM (
    		SELECT 
        		sdtl_lsch_id, 
        		sdtl_agent_id, 
        		SUM(sdtl_amt) AS ls_amt, 
        		SUM(sdtl_points) AS ls_points
    		FROM public.agent_loyalty_tran_dtl
    		WHERE sdtl_tran_no = ivoucher_no
    		GROUP BY sdtl_lsch_id, sdtl_agent_id
		) AS subquery
		WHERE 
    		hdr.shdr_lsch_id = subquery.sdtl_lsch_id 
    		AND hdr.shdr_agent_id = subquery.sdtl_agent_id;
			
		DELETE FROM public.agent_loyalty_tran_dtl
			WHERE sdtl_tran_no = ivoucher_no;
		
	--adjust sales return points
	ELSIF (iflag = 3) THEN
        -- Fetch sales return record
        SELECT
			voucher_no,
			company_id,
			sr_date AS sale_date,
			agent_id,
			'' AS sale_type,
			return_refno AS bill_refno,
			gross_amt,
			sr_amount AS bill_amt
        INTO rec_sales
        FROM public.sales_return
        WHERE acc_year = iacc_year
          AND voucher_no = ivoucher_no;

        -- Fetch applicable loyalty schemes
        FOR rec_sch IN
            SELECT
                lsch_id, lsch_type, lsch_item_type
            FROM 
                public.agent_loyalty_prgm AS SCH
                INNER JOIN public.sale_agents AS AGNT ON AGNT.agent_id = rec_sales.agent_id
            WHERE 
                (
                    (SCH.lsch_agent_type = 'Only Selected Groups' AND SCH.lsch_agen_codes @> ARRAY[AGNT.agent_group]) OR
                    (SCH.lsch_agent_type = 'Only Selected Agents' AND SCH.lsch_agen_codes @> ARRAY[rec_sales.agent_id]) OR
                    (SCH.lsch_agent_type = 'All Agents')
                )
                AND rec_sales.sale_date::date BETWEEN SCH.lsch_start_date::date AND SCH.lsch_end_date::date
                --AND SCH.lsch_bill_type IN ('All Bills', rec_sales.sale_type)
                AND SCH.lsch_comp_id IN (0, rec_sales.company_id)
                AND SCH.lsch_active = TRUE
                AND SCH.lsch_status = TRUE
        LOOP
            var_points := 0;
            var_amount := 0;
            var_loyarray := array[array[0, 0, 0, 0], array[0, 0, 0, 0]];

            -- Process Based on Item Master Points
            IF rec_sch.lsch_type = 'Based on Item Master Points' THEN
                SELECT
                    SUM(ITEM.loyalty_pv * SD.item_qty)::decimal(15,2), 
                    SUM(SD.net_amount)::decimal(15,2)
                INTO
                    var_points, var_amount
                FROM
                    public.sale_return_details AS SD
                    INNER JOIN public.item_master AS ITEM ON ITEM.item_id = SD.item_id
                WHERE
                    SD.acc_year = iacc_year 
                    AND SD.voucher_no = ivoucher_no;

                var_loyarray := array[0, 0, var_amount, var_points];

            -- Process Based on Bill Amount
            ELSIF rec_sch.lsch_type = 'Based on Bill Amount' THEN
                var_amount := rec_sales.bill_amt;

                SELECT 
                    (schpt_factor * var_amount)::decimal(15,2) 
                INTO var_points
                FROM 
                    public.agent_loyalty_points
                WHERE 
                    schpt_exceeds <= var_amount
                    AND schpt_lsch_id = rec_sch.lsch_id
                ORDER BY 
                    schpt_slno DESC 
                LIMIT 1;

                var_loyarray := array[0, 0, var_amount, var_points];
				
            -- Process Based on Item Qty OR Item Amount
            ELSIF rec_sch.lsch_type = 'Based on Item Qty' OR rec_sch.lsch_type = 'Based on Item Weight' THEN
				FOR rec_item IN
					SELECT schpt_item_id, schpt_unit_id
						FROM public.agent_loyalty_points
						WHERE schpt_lsch_id = rec_sch.lsch_id
				LOOP
					SELECT 
    					CASE
        					WHEN rec_sch.lsch_type = 'Based on Item Qty' THEN SUM(SD.item_qty)::decimal(15,2)
							WHEN rec_sch.lsch_type = 'Based on Item Weight' THEN SUM(SD.item_qty * IUR.unit_rmks::NUMERIC)::decimal(15,2)
						END
						INTO var_amount
					FROM
    					public.sale_return_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					WHERE 
    					SD.acc_year = iacc_year 
    					AND SD.voucher_no = ivoucher_no
    					AND (
        					(rec_sch.lsch_item_type = 'Only Selected Brands' AND ITEM.item_category = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Groups' AND ITEM.item_group_id = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Sections' AND ITEM.item_section = rec_item.schpt_item_id) OR
        					(rec_sch.lsch_item_type = 'Only Selected Items' AND SD.item_id = rec_item.schpt_item_id AND SD.unit_id = rec_item.schpt_unit_id)
    						);

                	SELECT 
                    	(schpt_factor * var_amount)::decimal(15,2)
                		INTO var_points
                	FROM 
                    	public.agent_loyalty_points
                	WHERE 
                    	schpt_exceeds <= var_amount
                    	AND schpt_lsch_id = rec_sch.lsch_id
                	ORDER BY 
                    	schpt_slno DESC 
                	LIMIT 1;
					
					var_loyarray := var_loyarray || array[rec_item.schpt_item_id, rec_item.schpt_unit_id, var_amount, var_points];
				END LOOP;
            END IF;

            -- Process Loyalty Points
            var_amount := 0;
            var_points := 0;
            FOREACH tmparray SLICE 1 IN ARRAY var_loyarray LOOP
                IF tmparray[4] > 0 THEN
                    INSERT INTO public.agent_loyalty_tran_dtl(
                        sdtl_branch_id, sdtl_div_id, sdtl_comp_id, sdtl_lsch_id, sdtl_agent_id, sdtl_tran_type,
                        sdtl_tran_date, sdtl_tran_no, sdtl_tran_refno, sdtl_item_id, sdtl_unit_id, sdtl_amt,
                        sdtl_points, sdtl_balamt, sdtl_status, created_on, created_by)
                    VALUES (
                        ibranch_id, idiv_id, icomp_id, rec_sch.lsch_id, rec_sales.agent_id, 6,
                        rec_sales.sale_date, ivoucher_no, rec_sales.bill_refno, tmparray[1], tmparray[2], -tmparray[3],
                        -tmparray[4], 0, TRUE, NOW(), NULL);

                    var_amount := var_amount + tmparray[3];
                    var_points := var_points + tmparray[4];
                END IF;
            END LOOP;
			
			-- Process to insrt in transaction header
			IF var_points > 0 THEN
    			IF NOT EXISTS (
        			SELECT 1 
        			FROM public.agent_loyalty_tran_hdr 
        			WHERE shdr_lsch_id = rec_sch.lsch_id AND shdr_agent_id = rec_sales.agent_id
    			) THEN
        			-- Insert a new record if it doesn't exist
					INSERT INTO public.agent_loyalty_tran_hdr(
						shdr_branch_id, shdr_div_id, shdr_lsch_id, shdr_agent_id, shdr_amount, shdr_points, shdr_start_date, shdr_redeem_points, shdr_status)
						VALUES (ibranch_id, idiv_id, rec_sch.lsch_id, rec_sales.agent_id, -var_amount, -var_points, NOW(), 0, true);        			
    			ELSE
        			-- Update the existing record if it exists
        			UPDATE public.agent_loyalty_tran_hdr
        			SET 
            			shdr_amount = shdr_amount - var_amount::DECIMAL(15,2),
            			shdr_points = shdr_points - var_points::DECIMAL(15,2)
        			WHERE 
            			shdr_lsch_id = rec_sch.lsch_id AND shdr_agent_id = rec_sales.agent_id;
    			END IF;
			END IF;
        END LOOP;
		
	-- delete sales return points
	ELSIF (iflag = 4) THEN
		UPDATE public.agent_loyalty_tran_hdr AS hdr
		SET 
    		shdr_amount = hdr.shdr_amount - subquery.ls_amt,
    		shdr_points = hdr.shdr_points - subquery.ls_points
		FROM (
    		SELECT 
        		sdtl_lsch_id, 
        		sdtl_agent_id, 
        		SUM(sdtl_amt) AS ls_amt, 
        		SUM(sdtl_points) AS ls_points
    		FROM public.agent_loyalty_tran_dtl
    		WHERE sdtl_tran_no = ivoucher_no
    		GROUP BY sdtl_lsch_id, sdtl_agent_id
		) AS subquery
		WHERE 
    		hdr.shdr_lsch_id = subquery.sdtl_lsch_id 
    		AND hdr.shdr_agent_id = subquery.sdtl_agent_id;
			
		DELETE FROM public.agent_loyalty_tran_dtl
			WHERE sdtl_tran_no = ivoucher_no;
    END IF;
END;
$BODY$;

ALTER FUNCTION app_utils.fx_agent_loyalty_points(integer, integer, integer, integer, character varying, bigint)
    OWNER TO postgres;

--function loyalty redemption
-- FUNCTION: app_utils.fx_agent_loyalty_redeem(integer, integer, integer, character varying, integer, bigint, timestamp without time zone, integer, numeric, numeric, numeric, numeric, character varying, integer, character varying, character varying)

-- DROP FUNCTION app_utils.fx_agent_loyalty_redeem(integer, integer, integer, character varying, integer, bigint, timestamp without time zone, integer, numeric, numeric, numeric, numeric, character varying, integer, character varying, character varying);

CREATE OR REPLACE FUNCTION app_utils.fx_agent_loyalty_redeem(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	idiv_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ilsch_id bigint DEFAULT NULL::bigint,
	ialrdm_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iagent_id integer DEFAULT NULL::integer,
	irdm_amt numeric DEFAULT NULL::numeric,
	irdm_pv numeric DEFAULT NULL::numeric,
	ibal_amt numeric DEFAULT NULL::numeric,
	ibal_pv numeric DEFAULT NULL::numeric,
	iremarks character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	icounter character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE
	icursor refcursor DEFAULT 'cursor';
	ivch_slno BIGINT;
	ivoucher_no BIGINT;
	ivch_refno VARCHAR;

BEGIN
	IF (iflag = 1) --insert
	THEN
		OPEN icursor FOR 
		SELECT lsch_id, lsch_name
			FROM public.agent_loyalty_prgm
			WHERE lsch_status = true ORDER BY lsch_name;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT lsch_id, lsch_name, lsch_start_date, lsch_end_date, lsch_inr_val,
				(select algft_points from public.agent_loyalty_gifts where algft_lsch_id = ilsch_id and algft_slno =  1) AS min_point
			FROM public.agent_loyalty_prgm
			WHERE lsch_id = ilsch_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 3)	--select closing pv
	THEN
		OPEN icursor FOR
		SELECT shdr_points FROM public.agent_loyalty_tran_hdr WHERE shdr_lsch_id = ilsch_id AND shdr_agent_id = iagent_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select agent detail
	THEN
		OPEN icursor FOR
		SELECT agent_mobile FROM public.sale_agents WHERE agent_id = iagent_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--redemption
	THEN
		ivch_slno = (SELECT COALESCE(MAX(voucher_slno), 0)+1
					   	FROM public.acc_voucher_header
					   	WHERE acc_year = iacc_year
					   		  AND company_id = icompany_id
					   		  AND voucher_code = 48);
							  
		ivch_refno = (SELECT CONCAT(voucher_short, '/', ivch_slno) FROM public.acc_voucher_types WHERE voucher_id = 48);

		-- insert into header
		INSERT INTO public.acc_voucher_header(
			trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			VALUES (ialrdm_date, iacc_year, icompany_id, 48, 0, ivch_slno, ialrdm_date::date,						
					ivch_refno, ialrdm_date, ivch_refno, irdm_amt, iagent_id, true, true, iuser_id,
					icounter) RETURNING trans_id INTO ivoucher_no;
					
		--insert into redemption table	
		INSERT INTO public.agent_loyalty_redeem(
			alrdm_no, alrdm_branch_id, alrdm_div_id, alrdm_refno, alrdm_vch_no, alrdm_vch_refno, alrdm_vch_date,
			alrdm_lsch_id, alrdm_agent_id, alrdm_rdm_amt, alrdm_rdm_pv, alrdm_bal_amt, alrdm_bal_pv, 
			alrdm_gift_id, alrdm_gift_qty, alrdm_remarks, alrdm_user_id, alrdm_counter, created_on, created_by, alrdm_status)
			VALUES (ivoucher_no, ibranch_id, idiv_id, ivch_slno, ivoucher_no, ivch_refno, ialrdm_date,
					ilsch_id, iagent_id, irdm_amt, irdm_pv, ibal_amt, ibal_pv,
					null, null, iremarks, iuser_id, icounter, NOW(), iuser_name, true);
					
		--insert into loyalty transaction
		INSERT INTO public.agent_loyalty_tran_dtl(
        	sdtl_branch_id, sdtl_div_id, sdtl_lsch_id, sdtl_agent_id, sdtl_tran_type,
            sdtl_tran_date, sdtl_tran_no, sdtl_tran_refno, sdtl_item_id, sdtl_unit_id, sdtl_amt,
            sdtl_points, sdtl_balamt, sdtl_status, created_on, created_by)
            VALUES (ibranch_id, idiv_id, ilsch_id, iagent_id, 48,
                    ialrdm_date, ivoucher_no, ivch_refno, 0, 0, -irdm_amt,
                    -irdm_pv, 0, TRUE, NOW(), iuser_name);
					
		
		UPDATE public.agent_loyalty_tran_hdr
			SET 
            	shdr_amount = shdr_amount - irdm_amt,
            	shdr_points = shdr_points - irdm_pv
        	WHERE 
            	shdr_lsch_id = ilsch_id AND shdr_agent_id = iagent_id;
				
		--insert voucher
		INSERT INTO public.acc_vouchers(
			voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
			bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
			remarks, status)
			VALUES (ivoucher_no, iacc_year, icompany_id, 48, ialrdm_date, ivch_refno, ialrdm_date,
					ivch_refno, ivch_slno, 'Dr', 100059, iagent_id, irdm_amt, 'Y', null, true);
					
		INSERT INTO public.acc_vouchers(
			voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
			bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
			remarks, status)
			VALUES (ivoucher_no, iacc_year, icompany_id, 48, ialrdm_date, ivch_refno, ialrdm_date,
					ivch_refno, ivch_slno, 'Cr', iagent_id, 100059, irdm_amt, 'Y', null, true);					
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivch_refno AS vch_refno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--update print count
	THEN
		UPDATE public.agent_loyalty_redeem
			SET alrdm_prints = alrdm_prints + 1
			WHERE alrdm_vch_no = ilsch_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	END IF;
END;
$BODY$;

ALTER FUNCTION app_utils.fx_agent_loyalty_redeem(integer, integer, integer, character varying, integer, bigint, timestamp without time zone, integer, numeric, numeric, numeric, numeric, character varying, integer, character varying, character varying)
    OWNER TO postgres;
    
--drop function public.fquotation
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
	ienable_unloading boolean DEFAULT NULL::boolean,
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
				
			iquote_refno = concat('Quot/', iquote_no);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 22, voucherslno, iquote_date, iquote_refno, iquote_date,
						iquote_refno, ibill_amount, 100165, true, true, iuser_id, icounter) RETURNING trans_id INTO ivoucher_no;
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
					bill_amount = ibill_amount, user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.quotations(
			voucher_no, acc_year, company_id, quote_date, quote_no, quote_refno, order_type, order_id, order_no,
			order_date, quote_cust_id, cust_area_id, cust_name, cust_place, cust_phone, expiry_date,
			enable_freight, enable_loading, enable_loyalty, enable_promotion, price_level, items_count,
			bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt, item_cess_amt,
			item_cooly, item_freight, cd_perc, cd_amt, other_charge, round_off, bill_amount, status, user_id,
			counter, remarks, quote_completed, print_count, free_disc_amt, salesman_id, cust_gst_no,
			cust_stcd, cust_stnam, cgst_val, sgst_val, igst_val, enable_unloading)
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
					CASE WHEN otherstate = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END, ienable_unloading) RETURNING quote_id INTO quoteid;
					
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
		SELECT * FROM public.freight_charges WHERE area_id = icompany_id ORDER BY freight_id;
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
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea
				 WHEN iprice_level = 2 THEN RATE.sales_priceb
				 WHEN iprice_level = 3 THEN RATE.sales_pricec
				 WHEN iprice_level = 4 THEN RATE.sales_priced
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount
				 WHEN iprice_level = 2 THEN IGROUP.priceb_discount
				 ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, ITEM.item_barcode AS ean_code
		FROM
			public.item_master ITEM
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			LEFT JOIN LATERAL (
				SELECT SUM(stock) AS stock
					FROM public.stocks
					WHERE acc_year = iacc_year AND item_id = ITEM.item_id AND unit_id = RATE.unit_id AND company_id = icompany_id
			) STOCK ON true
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
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.enable_unloading,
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
    
    
--drop function public.fpos_payments;
--drop function public.fpos_session;

--add acc_voucher_type 48
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style, sort_order)
	VALUES (48, $$Loy$$, $$Agent Redemption$$, null, null, $$Y$$, null, null);
	
--add sms_setting id 26
INSERT INTO public.sms_settings(
	sms_id, sms_name, sms_content, sms_sql, copy_to, active_status, response_sql, auto_sms)
	VALUES (26, $$Agent Loyalty Redemption$$, $$Hello, #param1# is SECRET OTP For User patel Login On AquaSMS OTP valid for 5 mins. Pls do not share this OTP KLGAYL$$, $$SELECT agent_mobile AS mobile_no FROM public.sale_agents WHERE agent_id = ivoucher_no;$$, null, false, null, false);	
	
--add printing group list 6
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (6, $$Agent Loyalty Redemption$$, null, true, null, null, null, null);	
	
--update sql of report id 532
UPDATE grid_details SET grid_sql = $$SELECT
	GDN.godown_name,
	'' AS batch_no,
	'' AS serial_no,
	'' AS batch_date,
	'' AS expiry_date,
	STOCK.max_price,
	SUM(STOCK.stock),
	UNIT.unit_desc,
	CASE WHEN ipricelevel = 1 THEN STOCK.sales_pricea
		 WHEN ipricelevel = 2 THEN STOCK.sales_priceb
		 WHEN ipricelevel = 3 THEN STOCK.sales_pricec
		 WHEN ipricelevel = 5 THEN STOCK.max_price
		 WHEN ipricelevel = 6 THEN STOCK.min_price
		 WHEN ipricelevel = 7 THEN MAX(STOCK.cost_price) END,
	STOCK.remarks,
	STOCK.min_price,
	STOCK.unit_id,
	STOCK.godown_id,
	(SELECT cost_price
	 	FROM public.stocks
	 	WHERE acc_year = 'iaccyear' AND item_id = STOCK.item_id AND unit_id = STOCK.unit_id AND max_price = STOCK.max_price
		ORDER BY stock_date DESC
		LIMIT 1) AS cost_price
FROM
	public.stocks STOCK
	INNER JOIN public.godowns GDN ON GDN.godown_id = STOCK.godown_id
	INNER JOIN public.units UNIT ON UNIT.unit_id = STOCK.unit_id
WHERE
	STOCK.acc_year = 'iaccyear'
	AND STOCK.item_id = iitemid
	AND CASE WHEN iunitid != 0 THEN STOCK.unit_id = iunitid ELSE STOCK.unit_id > 0 END
	AND CASE WHEN igodownid != 0 THEN STOCK.godown_id  = igodownid ELSE STOCK.godown_id  > 0 END
	AND CASE WHEN icompid != 0 THEN STOCK.company_id = icompid ELSE STOCK.company_id > 0 END
GROUP BY
	STOCK.item_id,
	STOCK.godown_id,
	STOCK.company_id,
	GDN.godown_name,
	STOCK.unit_id,
	UNIT.unit_desc,
	STOCK.max_price,
	STOCK.sales_pricea,
	STOCK.sales_priceb,
	STOCK.sales_pricec,
	STOCK.min_price,
	STOCK.remarks
HAVING
	CASE WHEN izerostock = false THEN SUM(STOCK.stock) != 0 ELSE STOCK.item_id > 0 END
ORDER BY
	STOCK.godown_id,
	STOCK.unit_id,
	STOCK.max_price;$$	
WHERE grid_id = 532;

--change dropdown sql 5058
update public.dropdown_list SET dropdown_sql = $$SELECT
	agent_id,
	agent_name
FROM
	public.sale_agents
WHERE
	agent_active = true
	AND agent_status = true
ORDER BY
	agent_name;$$
	WHERE dropdown_id = 5058;
	
--add dropdown 5070
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5070, $$SALE AGENTS - GROUP LIST$$, $$SELECT agent_group_id, agent_group_name
	FROM public.sale_agent_groups
	WHERE agent_group_status = true
	ORDER BY agent_group_name;$$, $$1$$, $$A$$, $$1$$, $$1$$, 8, false, 1);	

INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5070,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5070,	1,	$$Text$$,	$$Agent Group$$,	0,	true,	$$Left$$,	true);



--function fsales
DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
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
	iuser_name character varying DEFAULT NULL::character varying,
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
	iagent_comm_amt numeric DEFAULT NULL::numeric,
	iaddl_disc1 numeric DEFAULT NULL::numeric)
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
DECLARE audit_userid      INTEGER;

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
		audit_userid := iuser_id;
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
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM public.users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'ddMonyy'), '/') END),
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
			UPDATE public.customers SET billed_date = isale_date::date WHERE cust_id = isale_cust_id;
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO auditjson;
			
			SELECT session_id, del_chit_no, del_taken, array_to_string(print_count, ','),
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id, user_id, so_id
					INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id, inputSlno
				FROM public.sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			IF (tempstring = 'Mobile Order')
			THEN
				UPDATE public.web_order_detail
					SET completed = false
					FROM public.sale_details
					WHERE sale_details.acc_year = iacc_year AND web_order_detail.detail_id = sale_details.order_det_id AND
					      sale_details.status = true AND sale_details.voucher_no = ivoucher_no;
						  
				UPDATE public.web_orders
					SET completed = (SELECT CASE WHEN count(*) > 0 THEN false ELSE true END FROM public.web_order_detail WHERE completed = false AND order_id = web_orders.order_id)
					WHERE order_id = inputSlno;
					
				inputSlno := 0;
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
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			DELETE FROM public.acc_sess_tenders WHERE atd_acc_year = iacc_year AND atd_vchr_no = ivoucher_no;
			
			-- revert agent loyalty points
			PERFORM app_utils.fx_agent_loyalty_points(
				iflag => 2,
				ibranch_id => ibranch_id,
				idiv_id => 0,
				icomp_id => icompany_id,
				iacc_year => iacc_year,
				ivoucher_no => ivoucher_no);
					  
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
			RAISE EXCEPTION  'Sale Category No is Zero';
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
			
			INSERT INTO public.acc_sess_tenders(
				atd_det_id, atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_card_bank, atd_card_no,
				atd_card_expiry, atd_card_refno, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				VALUES (default, icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 5,
						ivoucher_no, isale_date, ibill_refno, isale_cust_id,
						((xpath('//tender_type/text()', ixml))[1]::text)::integer,
						((xpath('//tender_id/text()', ixml))[1]::text)::integer,
						((xpath('//tender_ledger/text()', ixml))[1]::text)::bigint,
						((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//total_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//refund_amount/text()', ixml))[1]::text)::numeric,
						(xpath('//card_bank/text()', ixml))[1]::text,
						(xpath('//card_no/text()', ixml))[1]::text,
						((xpath('//card_expiry/text()', ixml))[1]::text)::date,
						(xpath('//card_payrefno/text()', ixml))[1]::text,
						iuser_id, icounter, true, false, NOW(), iuser_name);
			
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
			vehicle_tripno, enable_loading, enable_unloading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			user_id, counter, remarks, surcharge_amt, session_id, tender_amt, refund_amt, tcs_perc, tcs_amt,
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type, cust_address,
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1)
			VALUES (ivoucher_no, iacc_year, icompany_id, isale_date, isale_no, isale_cust_id, icust_name,
					icust_place, icust_phone, iso_id, iso_no, iso_date, isale_category, iprice_level, iuser_refno,
					ibill_refno, iorder_type, isale_type, idue_days, string_to_array(isalesman_id,',')::int[],
			 		string_to_array(iloadman_id,',')::int[], string_to_array(idriver_id,',')::int[],
			 		string_to_array(isupervisor_id,',')::int[], string_to_array(ivehicle_id,',')::int[], ivehicle_no,
			 		ivehicle_tripno, ienable_loading, ienable_unloading, ienable_freight, ienable_loyalty, ienable_promotion,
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
					CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END, iaddl_disc1) RETURNING sale_id INTO saleid;
					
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
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, ioriginal_record=>auditjson, iuser_id=>audit_userid, ilog_remarks=>iedit_remarks);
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
				saleqty = ((xpath('//itemqty/text()', batchxml))[1]::text)::numeric * coalesce(NULLIF(((xpath('//qty_length/text()', ixml))[1]::text)::numeric,0),1); --* ((xpath('//qty_length/text()', ixml))[1]::text)::numeric;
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
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id,
											    iitem_name:=(xpath('//item_name/text()', ixml))[1]::text, inegatvie_stock:=((xpath('//negative_stock/text()', ixml))[1]::text)::boolean);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  	  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
							    	  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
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
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								(xpath('//item_eancode/text()', ixml))[1],
								((xpath('//godown_id/text()', batchxml))[1]::text)::integer,
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric,
								((xpath('//cost_wot/text()', ixml))[1]::text)::numeric, 0)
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
					 	salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot, item_adis1_perc, item_adis1_amt)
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
							   	(xpath('//service_item/text()', ixml))[1], ((xpath('//selling_wot/text()', ixml))[1]::text)::numeric,
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric END,
							   	((xpath('//item_adis1_perc/text()', ixml))[1]::text)::numeric, ((xpath('//item_adis1_amt/text()', ixml))[1]::text)::numeric);
								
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
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 5, ivoucher_no, icompany_id, isale_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						ibill_refno, isale_date, isale_date, ibill_refno, 'N',
						(((xpath('//item_gross_amt/text()', ixml))[1]::text)::numeric - ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric),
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
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//item_tax_perc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cess_perc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate_btax/text()', ixml))[1]::text)::numeric,
						((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
					   	(((xpath('//item_discount/text()', ixml))[1]::text)::numeric + ((xpath('//sch_disc_amt/text()', ixml))[1]::text)::numeric + ((xpath('//bill_schm_amt/text()', ixml))[1]::text)::numeric + ((xpath('//cash_disc_amt/text()', ixml))[1]::text)::numeric));
						
			INSERT INTO public.sale_bill_items(
				bill_seq_id, bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id,
				bill_unit_id, bill_item_qty, bill_item_rate, bill_item_disc_perc, bill_item_disc_amt,
				bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
				VALUES (DEFAULT, NOW(), ivoucher_no, ibill_refno, isale_date, isale_cust_id,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//item_disc_perc/text()', ixml))[1]::text)::numeric,
					 	((xpath('//item_discount/text()', ixml))[1]::text)::numeric,
						((xpath('//sold_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric,
					   	((xpath('//cost_price/text()', ixml))[1]::text)::numeric, icompany_id);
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
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN false ELSE true END FROM public.web_order_detail WHERE completed = false AND order_id = web_orders.order_id) END
				WHERE order_id = iso_id;
		ELSIF (iorder_type = 'Quotation')
		THEN
			UPDATE public.quotations SET quote_completed = true WHERE acc_year = iacc_year AND voucher_no = iso_id;
		END IF;
		
		--process agent loyalty points
		PERFORM app_utils.fx_agent_loyalty_points(
			iflag => 1,
			ibranch_id => ibranch_id,
			idiv_id => 0,
			icomp_id => icompany_id,
			iacc_year => iacc_year,
			ivoucher_no => ivoucher_no);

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
		
	--CREDIT AND DEBIT VERIFICATION
	/*IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
	THEN
		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
			FROM public.acc_vouchers AV
	 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
			WHERE AV.voucher_no = ivoucher_no;
	
		RAISE EXCEPTION  '%', iremarks;
		RETURN;
	END IF;*/
		
	--STOCK DATA VERIFICATION
	SELECT SUM(DTL.item_qty) INTO ibags_count
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (ibags_count != -coalesce(igross_amt,0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', ibags_count, igross_amt;
		RETURN;
	END IF;		
	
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
			(SELECT agent_name FROM sale_agents WHERE agent_id = SAL.agent_id) AS agent_name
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
			GDN.godown_id, GDN.godown_name, SD.item_weight, SD.order_qty, SUM(SD.item_qty)/coalesce(NULLIF(SD.qty_length,0),1) AS item_qty,
			SD.qty_length, SD.free_tag, SD.item_rate, SD.rate_btax, SD.item_disc_perc, SD.item_disc_qty,
			SD.item_discount, SD.sch_disc_perc, SD.sch_disc_qty, SD.sch_disc_amt, SD.bill_sch_perc,
			SD.bill_schm_amt, SD.cash_disc_perc, SD.cash_disc_amt, SD.item_gross_amt, SD.inclusive_tax,
			SD.item_tax_perc, SD.item_tax_amt, SD.cess_perc, SD.cess_unit, SD.cess_amt, SD.item_freight,
			SD.item_freight_amt, SD.item_cooly, SD.item_cooly_amt, SD.net_amount, SD.max_price, SD.min_price,
			SD.selling_price, SD.sold_price,  SD.item_profit, SD.ps_id, SD.ps_remarks, SD.is_free,
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, AVG(SD.cost_wot) AS cost_price_wot, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount,
			CASE WHEN SD.service_item = 'Y' THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock, SD.item_adis1_perc, SD.item_adis1_amt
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
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level, SD.item_adis1_perc, SD.item_adis1_amt
			ORDER BY
				SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select batch detail
	THEN
		OPEN icursor FOR
		SELECT SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date, GDN.godown_name, SD.godown_id,
			   SD.unit_id, UNIT.unit_desc, SUM(SD.item_qty) AS item_qty, SD.item_slno,
			   '' AS stock_id, SUM(SD.curr_stock+SD.item_qty) AS stock
			FROM public.sale_details SD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
			WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no
			GROUP BY GDN.godown_name, SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date,
				     SD.godown_id, SD.unit_id, UNIT.unit_desc, SD.item_slno
			ORDER BY SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type, so_id INTO tempstring, iso_id FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		IF (tempstring = 'Sales Order')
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
		ELSIF (tempstring = 'Mobile Order')
		THEN
			UPDATE public.web_order_detail
				SET completed = false
				FROM public.sale_details
				WHERE sale_details.acc_year = iacc_year AND sale_details.voucher_no = ivoucher_no AND web_order_detail.detail_id = sale_details.order_det_id;
				
			UPDATE public.web_orders
				SET completed = (SELECT CASE WHEN count(*) > 0 THEN false ELSE true END FROM public.web_order_detail WHERE completed = false AND order_id = web_orders.order_id)
				WHERE order_id = iso_id;
			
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
		DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
		DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
		DELETE FROM public.acc_sess_tenders WHERE atd_acc_year = iacc_year AND atd_vchr_no = ivoucher_no;
		
		-- revert agent loyalty points
		PERFORM app_utils.fx_agent_loyalty_points(
			iflag => 2,
			ibranch_id => ibranch_id,
			idiv_id => 0,
			icomp_id => icompany_id,
			iacc_year => iacc_year,
			ivoucher_no => ivoucher_no);		
		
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
		
		UPDATE public.sale_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales_tranlog SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING bill_refno INTO ibill_refno;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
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
			 	salesman_id, remarks, status, price_level, service_item, cost_wot)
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
					   	(xpath('//service_item/text()', ixml))[1], ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric);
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
			CUST.debit_allowed, AREA.distance_km, CUST.cust_phone1, CUST.cooly, CUST.allow_promotion, CUST.unloading_charge,
			CUST.allow_loyalty, CUST.price_level, CUST.allow_discount, CUST.overdue_billing, CUST.cust_disc_perc,
			CUST.default_salesman[1] AS salesman_id, EMP.salesman_name, CUST.debit_limit,
			COMP.tcs_applicable AS tcs_company, CUST.gst_type, CUST.state_code,
			CON.contract_id, SAL.total_sales, LOYCRD.cust_points, CUST.state_name, concat((CURRENT_DATE - CUST.billed_date),' days : ', to_char(CUST.billed_date, 'dd/MM/yy')) AS billed_date,
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan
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
		-- important notize
		-- if you change any values in the flag, you have to keep the change also in flag 55, 56
		-- bcoz the price level changes query is there only
				
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.weigh_scale,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS cess_perc,			
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS cess_unit,
			UNIT.decimal_count, ITEM.batch_config,
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea
				 WHEN iprice_level = 2 THEN RATE.sales_priceb
				 WHEN iprice_level = 3 THEN RATE.sales_pricec
				 WHEN iprice_level = 4 THEN RATE.sales_priced
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount
				 WHEN iprice_level = 2 THEN IGROUP.priceb_discount
				 WHEN iprice_level = 3 THEN IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, ITEM.item_barcode AS barcode,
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
				SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
			LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price, 'disc_perc', 0, 'disc_qty', 0) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true
						UNION ALL
							SELECT json_build_object('price_level', 1, 'start_qty', start_qty, 'sales_price', sales_pricea, 'disc_perc', disc_perc, 'disc_qty', disc_qty) AS jsdata
								FROM public.item_qty_rates
								WHERE item_id = RATE.item_id AND ienable_freight = true
						UNION ALL
							SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb, 'disc_perc', 0, 'disc_qty', 0),
										   								json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec, 'disc_perc', 0, 'disc_qty', 0),
										   								json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 5, 'start_qty', 0, 'sales_price', max_price, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 6, 'start_qty', 0, 'sales_price', min_price, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 7, 'start_qty', 0, 'sales_price', cost_price, 'disc_perc', 0, 'disc_qty', 0)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, ITEM.item_status, ITEM.weigh_scale
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND lower(EAN.ean_code) = lower(icust_name) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--promotion schemes
	THEN
		OPEN icursor FOR
		SELECT 
			PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings, PS.ps_apl_taxable,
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
		SELECT WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			   WOD.disc_amount, WOD.detail_id, WOD.promo_flag
			FROM public.web_order_detail WOD				
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE WOD.order_id = ivoucher_no AND ITEM.item_comp_id IN (0, icompany_id) AND WOD.status = true AND WOD.completed = false
			ORDER BY ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--sale orders
	THEN
		OPEN icursor FOR
		SELECT
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.enable_unloading, SO.delivery_status, SO.delivery_notes,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by, SO.remarks,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			(SELECT comp_name FROM public.companys WHERE comp_id = icompany_id) AS company_name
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
		ienable_loading = (SELECT negstk_apl FROM public.companys WHERE comp_id = icompany_id);
	
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, IUR.cost_wot AS cost_without_tax,
			coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) AS item_supply_qty,
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) >= coalesce(STOCK.stock,0)) THEN GREATEST(STOCK.stock, 0) ELSE coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) END AS order_qty,
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) > coalesce(STOCK.stock,0)) THEN coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) - GREATEST(STOCK.stock, 0) ELSE 0 END AS shortage_qty,
			/*CASE WHEN SOD.supply_qty > 0 THEN SOD.supply_qty
				 WHEN (closeorder = true AND (SOD.item_qty - SOD.item_del_qty) >= STOCK.stock) THEN STOCK.stock
				 ELSE (SOD.item_qty - SOD.item_del_qty) END AS order_qty,*/
			ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				 ELSE true END AS allow_negative_stock,
			ITEM.item_com_code, (REORDER.min_level - STOCK.stock) AS reorder_qty
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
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
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false --AND
				--CASE WHEN closeorder = true THEN STOCK.stock > 0 ELSE SOD.status = true END
			ORDER BY
				SOD.so_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--cancel so
	THEN
		UPDATE public.sales_order_details
			SET so_completed = true, so_canceled  = true
			WHERE acc_year = iacc_year AND so_det_id = icompany_id;
			
		UPDATE public.sales_orders		
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = (sales_orders.items_count - SOD.items_count)
			FROM ( SELECT COUNT(*) AS items_count
						FROM public.sales_order_details
						WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = ivoucher_no
				 ) SOD
			WHERE
				sales_orders.acc_year = iacc_year AND sales_orders.so_id = ivoucher_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 18)	--cancel mobile order
	THEN
		UPDATE public.web_order_detail
			SET canceled = true, completed = true
			WHERE detail_id = icompany_id;
					  
		UPDATE public.web_orders
			SET completed = (SELECT CASE WHEN count(*) > 0 THEN false ELSE true END FROM public.web_order_detail WHERE completed = false AND order_id = web_orders.order_id)
			WHERE order_id = iso_id;
			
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
		SELECT * FROM public.quotations WHERE voucher_no = ivoucher_no;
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
			FROM public.tender_master TENDER
			     INNER JOIN public.acc_ledgers LEDGER ON LEDGER.ledger_code = TENDER.tender_ledger
			WHERE TENDER.active_status = true AND (ibill_del = true OR TENDER.tender_type != 8)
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
			FROM public.sales_orders ORD
			LEFT JOIN LATERAL (
				SELECT CASE WHEN ITEM.item_comp_id = 0 THEN 1 ELSE ITEM.item_comp_id END AS item_comp_id, SO.so_no
					FROM public.sales_orders SO
				 		 INNER JOIN public.sales_order_details SOD ON SOD.acc_year = iacc_year AND SOD.so_id = SO.so_id
				 		 INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
					WHERE SO.acc_year = iacc_year AND SO.so_no = ANY(string_to_array(iremarks, ',')::int[]) AND SOD.so_completed = false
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
			FROM public.item_qty_rates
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
					WHERE acc_year = iacc_year AND ledger_code = isale_cust_id AND status = true AND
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
		-- take temp row from sales row
		SELECT * INTO temprow
			FROM public.sales
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true;
		
		-- session by bill verification
		isession_id := (SELECT CASE WHEN conf_value = 'Yes' THEN isession_id ELSE temprow.session_id END FROM public.configs WHERE conf_id = 79);
	
		-- delete rows related to accounts
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (SELECT atd_tndr_ledger FROM public.acc_sess_tenders WHERE atd_acc_year = iacc_year AND atd_branch_id = 1 AND atd_tenant_id = 1 AND atd_vchr_no = ivoucher_no);
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_sess_tenders
			WHERE atd_acc_year = iacc_year
					AND atd_branch_id = 1
					AND atd_tenant_id = 1
					AND atd_vchr_no = ivoucher_no;
		
		UPDATE public.loyaltysch_tran_hdr
			SET ls_amount = (loyaltysch_tran_hdr.ls_amount - SCH.ls_amt),
				ls_points = (loyaltysch_tran_hdr.ls_points - SCH.ls_points)
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no GROUP BY ls_id, ls_cust_id) SCH
			WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no;
		
		UPDATE public.sales
			SET credit_amount = icredit_amount,
				surcharge_amt = isurcharge_amt,
				tender_amt = itender_amt,
				refund_amt = irefund_amt,
				sales_valid = true ,
				session_id = isession_id
			WHERE acc_year = iacc_year
					AND voucher_no = ivoucher_no;
			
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
						
			INSERT INTO public.acc_sess_tenders(
				atd_det_id, atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_card_bank, atd_card_no,
				atd_card_expiry, atd_card_refno, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				VALUES (default, temprow.company_id, 1, 1, iacc_year, isession_id, 5,
						temprow.voucher_no, temprow.sale_date, temprow.bill_refno, temprow.sale_cust_id,
						((xpath('//tender_type/text()', ixml))[1]::text)::integer,
						((xpath('//tender_id/text()', ixml))[1]::text)::integer,
						((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
						((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//total_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//refund_amount/text()', ixml))[1]::text)::numeric,
						(xpath('//card_bank/text()', ixml))[1]::text,
						(xpath('//card_no/text()', ixml))[1]::text,
						((xpath('//card_expiry/text()', ixml))[1]::text)::date,
						(xpath('//card_payrefno/text()', ixml))[1]::text,
						iuser_id, icounter, true, false, NOW(), iuser_name);						
		END LOOP;
		
		-- check dr and cr diff to save data
		IF EXISTS (SELECT 1 FROM public.acc_vouchers
				   		WHERE acc_year = iacc_year
				   				AND voucher_no = ivoucher_no
				   				AND status = true
				   		HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0
				  )
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iewb_detail
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iewb_detail;
			RETURN;
		END IF;
		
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
		
	ELSIF (iflag = 54)	--select employee
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.employee_master WHERE emp_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 55)	--select rate (happen when price level changed for non batch items)
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea
				 WHEN iprice_level = 2 THEN RATE.sales_priceb
				 WHEN iprice_level = 3 THEN RATE.sales_pricec
				 WHEN iprice_level = 4 THEN RATE.sales_priced
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount
				 WHEN iprice_level = 2 THEN IGROUP.priceb_discount
				 WHEN iprice_level = 3 THEN IGROUP.pricec_discount END AS sch_discount,
			QWS.json_qws
		FROM
			public.item_unit_rates RATE
			INNER JOIN public.item_master ITEM ON ITEM.item_id = RATE.item_id
			INNER JOIN public.item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price, 'disc_perc', 0, 'disc_qty', 0) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true
						UNION ALL
							SELECT json_build_object('price_level', 1, 'start_qty', start_qty, 'sales_price', sales_pricea, 'disc_perc', disc_perc, 'disc_qty', disc_qty) AS jsdata
								FROM public.item_qty_rates
								WHERE item_id = RATE.item_id AND ienable_freight = true
						UNION ALL
							SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb, 'disc_perc', 0, 'disc_qty', 0),
										   								json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec, 'disc_perc', 0, 'disc_qty', 0),
										   								json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 5, 'start_qty', 0, 'sales_price', max_price, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 6, 'start_qty', 0, 'sales_price', min_price, 'disc_perc', 0, 'disc_qty', 0),
																		json_build_object('price_level', 7, 'start_qty', 0, 'sales_price', cost_price, 'disc_perc', 0, 'disc_qty', 0)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
		WHERE
			RATE.item_id = iso_id AND RATE.unit_id = iso_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 56)	--select rate (happen when price level changed for batch items)
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iprice_level = 1 THEN STK.sales_pricea
		 		 WHEN iprice_level = 2 THEN STK.sales_priceb
		 		 WHEN iprice_level = 3 THEN STK.sales_pricec
		 		 WHEN iprice_level = 5 THEN STK.max_price
		 		 WHEN iprice_level = 6 THEN STK.min_price
		 		 WHEN iprice_level = 7 THEN STK.cost_price END AS sales_price,
			0 AS sch_discount,
			'' AS json_qws
		FROM
			public.stocks STK
		WHERE
			STK.acc_year = iacc_year
			AND STK.item_id = iso_id
			AND STK.unit_id = iso_no
			AND STK.company_id = icompany_id
			AND STK.max_price = ibill_amt
		ORDER BY
			STK.stock_date DESC
		LIMIT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--function public.fsales_return
DROP FUNCTION public.fsales_return;

CREATE OR REPLACE FUNCTION public.fsales_return(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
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
	iuser_name character varying DEFAULT NULL::character varying,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iprint_count integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	iitem_xml text DEFAULT NULL::text,
	isession_id bigint DEFAULT NULL::bigint,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iagent_id bigint DEFAULT NULL::bigint,
	ireturn_type character varying DEFAULT NULL::character varying,
	iewb_detail character varying DEFAULT NULL::character varying,
	ireturn_apprvd boolean DEFAULT NULL::boolean)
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
DECLARE iewbxml          XML;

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
		ireturn_apprvd = (SELECT CASE WHEN ireturn_apprvd = true THEN true WHEN conf_value = 'No' THEN true ELSE false END FROM public.configs WHERE conf_id = 99);
		var_cgst = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT coalesce(max(voucher_slno), 0)+1 INTO var_serialno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 6;
				
			SELECT CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''), 
						  voucher_short, '/', var_serialno) INTO ireturn_refno
				FROM public.acc_voucher_types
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
			SELECT public.faudit_log(iflag=>2, ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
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
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.acc_sess_tenders WHERE atd_acc_year = iacc_year AND atd_vchr_no = ivoucher_no;
			
			-- revert agent loyalty points
			PERFORM app_utils.fx_agent_loyalty_points(
				iflag => 4,
				ibranch_id => ibranch_id,
				idiv_id => 0,
				icomp_id => icompany_id,
				iacc_year => iacc_year,
				ivoucher_no => ivoucher_no);
			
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
					   (xpath('//remarks/text()', var_xml))[1], ireturn_apprvd, isession_id);
		END LOOP;
		
		INSERT INTO public.sales_return(
			voucher_no, acc_year, company_id, sr_date, sr_cust_id, return_refno, price_level,
			adjustment_type, salesman_id, loadman_id, driver_id, vehicle_id, supervisor_id, enable_freight,
			enable_loading, sales_voucherno, sale_date, sale_refno, items_count, bags_count, gross_amt,
			item_disc_amt, item_tax_amt, cess_amt, item_cooly, item_freight, other_charge, round_off,
			sr_amount, print_count, status, user_id, counter, remarks, session_id, gst_type, state_code,
			agent_id, cgst_val, sgst_val, igst_val, return_type, enable_unloading, return_apprvd)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END,
				    ireturn_type, ienable_unloading, ireturn_apprvd) RETURNING sr_id INTO var_returnid;
					
		iewbxml = XMLPARSE(CONTENT iewb_detail);
		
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
			VALUES (ivoucher_no, iacc_year, icompany_id, var_returnid, isr_date, ireturn_refno, igross_amt,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					CASE WHEN var_cgst = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END, icess_amt, 0,
					(iother_charge+iitem_cooly+iitem_freight), 0, iround_off, isr_amount,
					iremarks, isr_cust_id, (xpath('//cust_name/text()', iewbxml))[1]::text,
					(xpath('//cust_addr1/text()', iewbxml))[1]::text, (xpath('//cust_addr2/text()', iewbxml))[1]::text,
					(xpath('//cust_addr3/text()', iewbxml))[1]::text, (xpath('//cust_loc/text()', iewbxml))[1]::text,
					((xpath('//cust_pin/text()', iewbxml))[1]::text)::integer, (xpath('//cust_stdcd/text()', iewbxml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', iewbxml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', iewbxml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', iewbxml))[1]::text, ((xpath('//subsupply_type/text()', iewbxml))[1]::text)::integer,
					'CHL', (xpath('//ewb_vehno/text()', iewbxml))[1]::text,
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
					(xpath('//dispatch_stcd/text()', iewbxml))[1]::text, true, iuser_id, 6,
				    (xpath('//ship_stnam/text()', iewbxml))[1]::text, (xpath('//dispatch_stnam/text()', iewbxml))[1]::text,
				    (xpath('//cust_stnam/text()', iewbxml))[1]::text);					
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;
					
		IF (iadjustment_type = 'Return Cash')
		THEN
			INSERT INTO public.acc_sess_tenders(
				atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				(SELECT icompany_id, ibranch_id, 1, iacc_year, isession_id, 6,
					    ivoucher_no, isr_date, ireturn_refno, isr_cust_id, tender_type, tender_id, tender_ledger,
						isr_amount, 0.0, 0.0, -isr_amount, isr_amount,  iuser_id, icounter, true, false, NOW(), iuser_name
				 	FROM public.tender_master
				 	WHERE tender_type = 1 LIMIT 1);
					
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id)
				(SELECT iacc_year, 6, icompany_id, ivoucher_no, isr_date, ireturn_refno, isr_cust_id,
					    tender_type, tender_id, tender_ledger, isr_amount, 0, 0, iuser_id, true, isession_id
					FROM public.tender_master
					WHERE tender_type = 1
				 	LIMIT 1);
		ELSE
			var_amount = isr_amount;
			
			/*INSERT INTO public.acc_sess_tenders(
				atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				(SELECT icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 6,
					    ivoucher_no, isr_date, ireturn_refno, isr_cust_id, tender_type, tender_id, tender_ledger,
						isr_amount, 0.0, 0.0, -isr_amount, 0.0,  iuser_id, icounter, true, false, NOW(), iuser_name
				 	FROM public.tender_master
				 	WHERE tender_type = 8 LIMIT 1);*/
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
					 	bill_amount, -var_adjamount, 0, true, iremarks, ireturn_apprvd, iuser_id, ireturn_refno
					 	FROM public.acc_pendings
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
						iremarks, ireturn_apprvd, iuser_id, ireturn_refno);
		END IF;
		
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			var_salesarray = string_to_array((xpath('//sales_data/text()', var_xml))[1]::text, '#')::bigint[];
			var_returnqty = ((xpath('//item_qty/text()', var_xml))[1]::text)::numeric;
			var_adjustqty = 0;			
			
			IF ((xpath('//sales_data/text()', var_xml))[1]::text is null)
			THEN
				INSERT INTO public.stocks(
					voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code, godown_id, item_id,
					unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
					VALUES (ivoucher_no, iacc_year, isr_date, icompany_id, ireturn_refno,
							(xpath('//item_eancode/text()', var_xml))[1],
							((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', var_xml))[1]::text)::numeric,
							((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							(SELECT cost_wot FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', var_xml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', var_xml))[1]::text)::integer LIMIT 1), 0)
							RETURNING stock_id INTO var_stockid;
							
				SELECT 0::bigint AS sale_det_id, var_stockid AS stock_id, 0 AS godown_id, 0 AS sale_qty,
					   '2000/01/01'::date AS batch_date, ''::varchar AS batch_no, ''::varchar AS serial_no,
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
					SELECT acc_year, sale_det_id, godown_id, stock_id, (item_qty-return_qty) AS sale_qty,
						   batch_date, batch_no, serial_no, expiry_date, cost_price
						FROM public.sale_details INTO var_temprow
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
					IF (var_temprow.acc_year != iacc_year OR var_temprow.godown_id != ((xpath('//godown_id/text()', var_xml))[1]::text)::integer)
					THEN
						INSERT INTO public.stocks(
							voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
							godown_id, item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb,
							sales_pricec, max_price, min_price, pur_price_wot, batch_date, batch_no, serial_no,
							expiry_date, remarks, stock_recd)
							(SELECT
								ivoucher_no, iacc_year, stock_date, company_id, pur_data, voucher_refno, ean_code,
						 		((xpath('//godown_id/text()', var_xml))[1]::text)::integer, item_id, unit_id,
						 		0, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
						 		min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, 0
								FROM public.stocks
								WHERE stock_id = var_temprow.stock_id) RETURNING stock_id INTO var_stockid;
					END IF;
				ELSE
					var_salesarray = null;
				END IF;
				
				--raise exception 'bug found';
				
				
				INSERT INTO public.sale_return_details(
					voucher_no, acc_year, sr_id, item_slno, stock_id, batch_date, batch_no, serial_no,
					expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, sale_qty,
					item_qty, item_rate, rate_btax, item_disc_perc, item_disc_qty, item_disc_amt, item_gross_amt,
					item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt,
					cess_perc, cess_unit, cess_amt, item_freight, item_freight_amt, item_cooly, item_cooly_amt,
					net_amount, sold_rate, return_rate, max_price, cost_price, status, remarks,
					sale_det_id, sales_data)
					VALUES (ivoucher_no, iacc_year, var_returnid,
							((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
							var_stockid, var_temprow.batch_date, var_temprow.batch_no, var_temprow.serial_no, var_temprow.expiry_date,
							((xpath('//curr_stock/text()', var_xml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', var_xml))[1]::text,
							((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer,
							((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_weight/text()', var_xml))[1]::text)::numeric,
							((xpath('//sale_qty/text()', var_xml))[1]::text)::numeric,				
							var_adjustqty, ((xpath('//item_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_disc_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_disc_qty/text()', var_xml))[1]::text)::numeric, 
							((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric, 
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
							((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//cess_unit/text()', var_xml))[1]::text)::numeric,
							((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_freight/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_freight_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_cooly/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_cooly_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
							((xpath('//sold_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							var_temprow.cost_price, true,
							(xpath('//remarks/text()', var_xml))[1]::text, 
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
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status,
				tax_cgst_rate, tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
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
						(xpath('//service_item/text()', var_xml))[1]::text, true,
					   	CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
					    CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
						((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric,
						((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
					   	((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric);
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
				SET stock = (stock + SRD.item_qty), unit_id = SRD.split_unit_id
				FROM (SELECT SD.stock_id, sum(SD.item_qty*IUR.child_conversion) AS item_qty, IUR.split_unit_id 
					  	FROM public.sale_return_details SD
				  			 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
					  		 INNER JOIN LATERAL (
							 	SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion,
								 	   CASE WHEN GDN.split_stock = true THEN IUR.unit_id ELSE SD.unit_id END AS split_unit_id
									FROM public.item_unit_rates IUR
							     		 INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
								WHERE item_id = SD.item_id
								ORDER BY IUR.unit_slno DESC LIMIT 1
							 ) IUR ON TRUE
				    	WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.service_item = false
				    	GROUP BY SD.stock_id, IUR.split_unit_id) SRD
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SRD.stock_id;*/			
			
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
		
		--Process agent loyalty points
		PERFORM app_utils.fx_agent_loyalty_points(
			iflag => 3,
			ibranch_id => ibranch_id,
			idiv_id => 0,
			icomp_id => icompany_id,
			iacc_year => iacc_year,
			ivoucher_no => ivoucher_no);	

		--loyalty
		var_loyalty := (SELECT enable_loyalty FROM public.sales WHERE voucher_no = isales_voucherno);
		var_loyalty := (SELECT allow_loyalty FROM public.customers WHERE cust_id = isr_cust_id);
		
		IF (var_loyalty = true OR var_loyalty is null)
		THEN
			FOR var_temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM public.loyaltysch_list SCHEME
						 INNER JOIN public.customers CUST ON CUST.cust_id = isr_cust_id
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
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.item_qty) INTO igross_amt
			FROM public.sale_return_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND status = true;
			
		SELECT SUM(DEL.item_qty) INTO iitem_disc_amt
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		--IF (tmp_purqty != tmp_stkqty OR tmp_stkqty != tmp_delqty OR tmp_purqty != tmp_delqty)
		IF (coalesce(igross_amt,0) != coalesce(iitem_disc_amt,0))
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Return: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO iremarks
				FROM (SELECT ITEM.item_ename, SUM(DTL.item_qty) AS return_qty, DEL.del_qty
						FROM public.sale_return_details DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.item_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  'Stock Diff Error: %', iremarks;
			RETURN;
		END IF;
		
		SELECT CASE WHEN (igst_type = 'Regular' AND iitem_tax_amt > 0 AND
						  COMP.einvoice_applicable = true AND isr_date::date >= COMP.einvoice_date AND
						  (select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END AS einvoice_applicable,
				
				CASE WHEN (COMP.eway_applicable = true AND isr_date::date >= COMP.eway_date AND
						   ((COMP.state_code != istate_code AND isr_amount > COMP.eway_inter_limit)
							OR (COMP.state_code = istate_code AND COMP.eway_intra_apl = true AND isr_amount > COMP.eway_intra_limit)) AND
					  		(select case when conf_value='Yes' then true else false end from public.configs where conf_id=73))
					THEN true ELSE false END
			INTO ienable_loading, ienable_freight
		FROM public.companys COMP WHERE COMP.comp_id = icompany_id;		
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ienable_loading AS einv_apl, ienable_freight AS eway_apl;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select return
	THEN
		OPEN icursor FOR
		SELECT SR.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SR.loadman_id) ) AS loadman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.driver_id) AS driver_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = SR.supervisor_id) AS supervisor_name,
			(SELECT vehicle_no FROM public.vehicle_list WHERE vehicle_id = SR.vehicle_id) AS vehicle_no,
			(SELECT agent_name FROM public.sale_agents WHERE agent_id = SR.agent_id) AS agent_name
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
				
		-- revert agent loyalty points
		PERFORM app_utils.fx_agent_loyalty_points(
			iflag => 4,
			ibranch_id => ibranch_id,
			idiv_id => 0,
			icomp_id => icompany_id,
			iacc_year => iacc_year,
			ivoucher_no => ivoucher_no);
				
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
		DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_sess_tenders WHERE atd_acc_year = iacc_year AND atd_vchr_no = ivoucher_no;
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
			CUST.cust_id, CUST.area_id, CUST.freight_charge, CUST.cooly, CUST.unloading_charge, CUST.price_level, CUST.default_salesman,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			RB.balance AS current_balance, AREA.distance_km, CUST.gst_type, CUST.gst_no, CUST.state_code, CUST.state_name,
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin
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
		IF NOT EXISTS (SELECT 1 FROM public.sale_details WHERE voucher_no = isales_voucherno AND item_slno = isr_cust_id)
		THEN
			OPEN icursor FOR
			SELECT
				ITEM.item_id, ITEM.add_freight, RATE.max_price, RATE.unit_id, RATE.godown_id, GDN.godown_name,
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight, TAX.cess_perc, TAX.cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb WHEN iprice_level = 3 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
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
			SELECT EAN.item_id, EAN.item_unit, ITEM.allow_sales_return, ITEM.item_ename, ITEM.item_status
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id			
				WHERE EAN.status = true AND lower(EAN.ean_code) = lower(ireturn_refno);
		ELSE
			OPEN icursor FOR
			SELECT SD.item_slno AS item_id, '' AS item_unit, ITEM.allow_sales_return, ITEM.item_ename, ITEM.item_status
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
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading, SAL.enable_unloading,
			SAL.enable_freight, SAL.bill_amt, SAL.salesman_id, SAL.supervisor_id, SAL.agent_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name,
			(SELECT agent_name FROM public.sale_agents WHERE agent_id = SAL.agent_id) AS agent_name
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
		SELECT CASE WHEN (einv_irn is not null and einv_canceled = 0) THEN true ELSE false END AS einvoice,
			   CASE WHEN (ewb_no is not null and ewb_canceled = 0) THEN true ELSE false END AS eway_bill,
			   CASE WHEN einv_irn is not null THEN true ELSE false END AS edit_einv,
			   CASE WHEN ewb_no is not null THEN true ELSE false END AS edit_ewb
			   INTO ienable_loading, ienable_unloading, ienable_freight, iregional
			FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
					
		SELECT acc_refno, -payable AS payable, voucher_date INTO ireturn_refno, ibags_count, isr_date
			FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
			
		OPEN icursor FOR
		SELECT ienable_loading AS einvoice, ienable_unloading AS eway_bill, ienable_freight AS edit_einv, iregional AS edit_ewb,
			   ireturn_refno AS acc_refno, ibags_count AS payable, isr_date AS voucher_date;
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
		
	ELSIF (iflag = 18)	--return all items from sales entry
	THEN
		OPEN icursor FOR
		SELECT SD.item_slno, SUM(SD.item_qty - SD.return_qty) AS item_qty
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
			WHERE SD.voucher_no = ivoucher_no AND SD.status = true AND ITEM.item_status = true AND ITEM.allow_sales_return = true
			GROUP BY SD.item_slno, SD.item_id, SD.unit_id
			ORDER BY SD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--sales trans log detail
	THEN
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--approve return
	THEN
		UPDATE public.sales_return SET return_apprvd = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.acc_pendings SET status = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.acc_vouchers SET status = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--select count of pendings
	THEN
		OPEN icursor FOR
		SELECT count(*) AS retcount FROM public.sales_return WHERE acc_year = iacc_year AND return_apprvd = false AND status = true;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--billwise receipt 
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
	iweb_rctid bigint DEFAULT NULL::bigint,
	iadjust_mode character varying DEFAULT NULL::character varying)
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
DECLARE temprow     RECORD;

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
				SELECT ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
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
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 2), '-', voucherslno);
	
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
		--UPDATE public.web_receipts SET status = false, user_id = iuser_id, user_date = ivoucher_date  WHERE receipt_id = iweb_rctid;
		UPDATE public.line_colln_detail SET status = false  WHERE colln_det_no = iweb_rctid RETURNING colln_no INTO iweb_rctid;
		UPDATE public.line_colln
				SET colln_sync_date = NOW(),
					colln_sync_user = iuser_id,
					colln_status = CASE WHEN SOD.items_count > 0 THEN true ELSE false END
				FROM (SELECT COUNT(*) AS items_count
							FROM public.line_colln_detail
							WHERE colln_no = iweb_rctid AND status = true
					) SOD
				WHERE line_colln.colln_no = iweb_rctid;
		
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
			IF (((xpath('//onacc/text()', ixml))[1]::text)::integer = 1)	--here advance entry for line receipt only
			THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno)
					VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, 
							CASE WHEN iuser_refno is null THEN '' ELSE iuser_refno END,
							'P', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
							ivoucher_date, ivoucher_refno, ivoucher_date, ((xpath('//payable/text()', ixml))[1]::text)::numeric, ((xpath('//payable/text()', ixml))[1]::text)::numeric, 0,
							true, iremarks, CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
			ELSE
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
			END IF;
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
		IF (ivoucher_amount != iadvance_amount) THEN -- AND iregional is null
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;
		
		FOR temprow IN
			select bill_refno, origin_voucher, bill_amount, sum(payable) as payable
				from public.acc_pendings
				where acc_year = iacc_year and origin_voucher in (select origin_voucher from acc_pendings where acc_year = iacc_year and voucher_no = ivoucher_no)
				group by bill_refno, origin_voucher, bill_amount
		LOOP
			IF (temprow.payable < 0 AND iregional = false) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', temprow.bill_refno, temprow.payable;
				RETURN;
			END IF;
		END LOOP;
								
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
				 INNER JOIN public.acc_groups ACCGROUP ON LEDGER.acc_group = any(ACCGROUP.sub_group_codes)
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
		SELECT RCT.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(RCT.colln_emp)) AS salesman_name,
				(SELECT CASE WHEN conf_value = 'Collected Date' THEN RCT.colln_date ELSE current_timestamp END FROM public.configs WHERE conf_id = 98) AS mbcolln_date
			FROM public.line_colln_detail RCT
			WHERE RCT.colln_det_no = ivoucher_no AND RCT.status = true;
			
		/*SELECT RCT.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(RCT.salesman_id)) AS salesman_name	
			FROM public.web_receipts RCT
			WHERE RCT.receipt_id = ivoucher_no AND RCT.status = true;*/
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
		
	ELSIF (iflag = 18)	--select deposit bank
	THEN
		OPEN icursor FOR
		SELECT LGR.ledger_code, LGR.ledger_ename
			FROM public.acc_ledgers LGR
				 INNER JOIN public.acc_groups ACCGROUP ON LGR.acc_group = any(ACCGROUP.sub_group_codes)
			WHERE LGR.status = true AND LGR.active_status = true AND ACCGROUP.group_id = 12 AND LGR.company_id IN (0, icompany_id)
			ORDER BY LGR.ledger_ename;
		RETURN NEXT icursor;		
		
	END IF;		
END;
$BODY$;



--drop old pos tables but confirm before data transfer
--drop menu agents




--drop and add grid 704

--add grids 704, 779, 780, 783,784, 785, 786, 787, 788
delete from public.grid_columns where grid_id in (704, 779, 780, 783,784, 785, 786, 787, 788);
delete from public.grid_details where grid_id in (704, 779, 780, 783,784, 785, 786, 787, 788);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (704, $$Sales Agent List$$, null, $$SELECT
	SA.agent_id,
	SA.agent_code,
	SA.agent_name,
	AG.agent_group_name,
	SA.agent_mobile,
	SA.agent_wapp_no,
	SA.agent_stname,
	case when SA.agent_active then 'Yes' else 'No' end AS active
FROM
	public.sale_agents SA
	inner join public.sale_agent_groups AG ON AG.agent_group_id = SA.agent_group
WHERE
	SA.agent_status = true
ORDER BY
	SA.agent_name;$$, $$QtRPT$$, null, 2, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (779, $$AGENT - LOYALTY PROGRAMS$$, null, $$SELECT
	lsch_id,
	lsch_branch_id,
	lsch_comp_id,
	lsch_code,
	lsch_name,
	lsch_start_date,
	lsch_end_date,
	lsch_type,
	lsch_agent_type,
	lsch_item_type 
FROM
	public.agent_loyalty_prgm
WHERE
	lsch_status = true AND
	 CASE WHEN 'istatus' = 'Running' THEN lsch_end_date >= current_date AND lsch_active = true
		  WHEN 'istatus' = 'Expired' THEN lsch_end_date < current_date AND lsch_active = true
		  WHEN 'istatus' = 'Old' THEN lsch_active = false END
ORDER BY
	lsch_id;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (780, $$AGENT GROUP LIST$$, null, $$SELECT agent_group_id, agent_group_code, agent_group_name, agent_group_pos, agent_group_desc
	FROM public.sale_agent_groups
	WHERE agent_group_status
	ORDER BY agent_group_name;$$, $$QtRPT$$, null, 2, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (783, $$AGENT LOYALYTY STATUS - AGENT LIST$$, null, $$SELECT
	AGNT.agent_id,
	AGNT.agent_name,
	AGNT.agent_mobile,
	SUM(TRN.sdtl_amt) AS sal_qty,
	HDR.shdr_points,
	(HDR.shdr_points * PGM.lsch_inr_val) AS inr_val
FROM
	public.agent_loyalty_tran_hdr HDR
	INNER JOIN public.agent_loyalty_tran_dtl TRN ON TRN.sdtl_lsch_id = HDR.shdr_lsch_id
	INNER JOIN public.agent_loyalty_prgm PGM ON PGM.lsch_id = HDR.shdr_lsch_id
	INNER JOIN public.sale_agents AGNT ON AGNT.agent_id = HDR.shdr_agent_id
WHERE
	HDR.shdr_lsch_id = isch_id
	AND TRN.sdtl_tran_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND TRN.sdtl_status = true
GROUP BY
	AGNT.agent_id,
	AGNT.agent_name,
	AGNT.agent_mobile,
	HDR.shdr_points,
	PGM.lsch_inr_val
ORDER BY
	AGNT.agent_name;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (784, $$AGENT LOYALTY STATUS - GROUPS$$, null, $$SELECT
	GRP.agent_group_id, GRP.agent_group_name, SUM(TRN.sdtl_amt) AS sal_qty
FROM
	public.agent_loyalty_tran_dtl TRN
	INNER JOIN public.sale_agents AGNT ON AGNT.agent_id = TRN.sdtl_agent_id
	INNER JOIN public.sale_agent_groups GRP ON GRP.agent_group_id = AGNT.agent_group
WHERE
	TRN.sdtl_lsch_id = isch_id
	AND TRN.sdtl_tran_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND TRN.sdtl_status = true
	AND TRN.tran_type != 48
GROUP BY
	GRP.agent_group_id,
	GRP.agent_group_name
ORDER BY
	GRP.agent_group_name;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (785, $$AGENT LOYALTY STATUS - ITEM LIST$$, null, $$WITH LOY_POINTS AS (
SELECT
	PV.schpt_item_id,
	PV.schpt_unit_id,
	TMP.item_ename
FROM
	public.agent_loyalty_points PV
	INNER JOIN public.agent_loyalty_prgm SCH ON SCH.lsch_id = PV.schpt_lsch_id
	LEFT JOIN LATERAL (
		SELECT category_name AS item_ename
			FROM public.item_categories
			WHERE category_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Brands'
					
		UNION ALL
					
		SELECT item_group_name AS item_ename
			FROM public.item_group_master
			WHERE item_group_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Groups'
					
		UNION ALL
					
		SELECT section_name AS item_ename
			FROM public.item_sections
			WHERE section_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Sections'
					
		UNION ALL
					
		SELECT ITEM.item_ename
			FROM public.item_master ITEM
			WHERE ITEM.item_id = PV.schpt_item_id AND SCH.lsch_item_type = 'Only Selected Items'
	)TMP ON true
WHERE
	PV.schpt_lsch_id = isch_id
ORDER BY
	PV.schpt_slno
)

SELECT
	PV.schpt_item_id,
	PV.schpt_unit_id,
	PV.item_ename,
	SUM(TRN.sdtl_amt) AS sal_qty
FROM
	LOY_POINTS PV
	LEFT JOIN public.agent_loyalty_tran_dtl TRN ON TRN.sdtl_item_id = PV.schpt_item_id
WHERE
	TRN.sdtl_lsch_id = isch_id
	AND TRN.sdtl_tran_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND TRN.sdtl_status = true
GROUP BY
	PV.schpt_item_id,
	PV.schpt_unit_id,
	PV.item_ename;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (786, $$AGENT LOYALTY - LAST REDEMPTIONS$$, null, $$SELECT
	alrdm_vch_date,
	alrdm_rdm_amt,
	alrdm_rdm_pv
FROM
	public.agent_loyalty_redeem
WHERE
	alrdm_lsch_id = ilsch_id
	AND alrdm_agent_id = iagent_id
ORDER BY
	alrdm_vch_date DESC;
	$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (787, $$AGENT LOYALTY TRANSACTIONS$$, null, $$WITH myconstants (iopening) AS (
	SELECT COALESCE(SUM(sdtl_points), 0)
		FROM public.agent_loyalty_tran_dtl
		WHERE sdtl_lsch_id = isch_id
			  AND sdtl_agent_id = iagent_id
			  AND sdtl_status = true
			  AND sdtl_tran_date::date < 'ifrom_date')

SELECT
	0 AS sdtl_branch_id,
	0 AS sdtl_comp_id,
	0 AS sdtl_tran_no,
	'ifrom_date' AS sdtl_tran_date,
	'' AS sdtl_tran_refno,
	'Opening Balance' AS voucher_desc,
	0 AS sdtl_amt,
	0 AS points_in,
	0 AS points_out,
	iopening AS points_bal
FROM
	myconstants

UNION ALL

SELECT
	DTL.sdtl_branch_id,
	DTL.sdtl_comp_id,
	DTL.sdtl_tran_no,
	DTL.sdtl_tran_date,
	DTL.sdtl_tran_refno,
	TYP.voucher_desc,
 	DTL.sdtl_amt,
	CASE WHEN DTL.sdtl_points > 0 THEN DTL.sdtl_points ELSE 0 END AS points_in,
	CASE WHEN DTL.sdtl_points < 0 THEN DTL.sdtl_points ELSE 0 END AS points_out,
	(OB.iopening + SUM(DTL.sdtl_points) OVER (ORDER BY DTL.sdtl_tran_date, DTL.sdtl_tran_no)) AS points_bal
FROM
	public.agent_loyalty_tran_dtl DTL
	INNER JOIN public.acc_voucher_types TYP on TYP.voucher_id = DTL.sdtl_tran_type
	LEFT JOIN myconstants OB ON true
WHERE
	DTL.sdtl_tran_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND DTL.sdtl_agent_id = iagent_id
	AND DTL.sdtl_lsch_id = isch_id
	AND DTL.sdtl_status = true
ORDER BY
	3, 2;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (788, $$AGENT LOYALTY REDEMPTION LIST$$, null, $$SELECT
	RDM.alrdm_vch_no,
	RDM.alrdm_branch_id,
	RDM.alrdm_div_id,
	RDM.alrdm_vch_date,
	RDM.alrdm_vch_refno,
	AGNT.agent_name,
	PGM.lsch_name,
	RDM.alrdm_rdm_amt,
	RDM.alrdm_rdm_pv,
	RDM.alrdm_bal_pv, 
	RDM.created_by,
	RDM.alrdm_prints
FROM
	public.agent_loyalty_redeem RDM
	INNER JOIN public.agent_loyalty_prgm PGM ON PGM.lsch_id = RDM.alrdm_lsch_id
	INNER JOIN public.sale_agents AGNT ON AGNT.agent_id = RDM.alrdm_agent_id

ORDER BY
	RDM.alrdm_vch_date;$$, $$QtRPT$$, null, 3, $$Ascending$$, true, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (789, $$AGENT LOYALTY STATUS - GIFT DETAIL$$, null, $$WITH RankedAgents AS (
    SELECT 
        HDR.shdr_agent_id,
        GFT.algft_lsch_id,
        GFT.algft_slno,
        GFT.algft_points,
        ROW_NUMBER() OVER (PARTITION BY HDR.shdr_agent_id, GFT.algft_lsch_id 
                           ORDER BY gft.algft_points DESC) AS rank
    FROM 
        public.agent_loyalty_tran_hdr HDR
    	INNER JOIN public.agent_loyalty_gifts GFT ON 
        					HDR.shdr_lsch_id = GFT.algft_lsch_id
        					AND HDR.shdr_points >= GFT.algft_points
							AND GFT.algft_status = true
	WHERE
		HDR.shdr_lsch_id = isch_id
)

SELECT 
    GFT.algft_item_id,
	GFT.algft_unit_id,
    ITM.item_ename,
	GFT.algft_points,
    COUNT(RA.shdr_agent_id) AS reached_agent_count
FROM 
    public.agent_loyalty_gifts GFT
	INNER JOIN public.item_master ITM ON ITM.item_id = GFT.algft_item_id
	LEFT JOIN RankedAgents RA ON
    				GFT.algft_slno = RA.algft_slno
    				AND RA.rank = 1
WHERE
	GFT.algft_lsch_id = isch_id
	AND GFT.algft_status = true
GROUP BY 
	GFT.algft_item_id,
	GFT.algft_unit_id,
    ITM.item_ename,
	GFT.algft_slno,
	GFT.algft_points
ORDER BY 
	gft.algft_slno;
$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	1,	$$Text$$,	$$Code$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	2,	$$Text$$,	$$Agent Name$$,	18.278,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	3,	$$Text$$,	$$Group$$,	18.958,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	4,	$$Text$$,	$$Mobile No$$,	13.293,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	5,	$$Text$$,	$$Whats App No$$,	12.915,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	6,	$$Text$$,	$$State Name$$,	16.994,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	704,	7,	$$Text$$,	$$Active$$,	17.447,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	2,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	3,	$$Text$$,	$$Code$$,	6.27,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	4,	$$Text$$,	$$Program Name$$,	21.38,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	5,	$$Date$$,	$$Start Date$$,	8.16,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	6,	$$Date$$,	$$End Date$$,	8.01,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	7,	$$Text$$,	$$Type$$,	13.90,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	8,	$$Text$$,	$$Agent Type$$,	19.64,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	779,	9,	$$Text$$,	$$Item Type$$,	20.54,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	780,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	780,	1,	$$Text$$,	$$Code$$,	9.970,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	780,	2,	$$Text$$,	$$Agent Group$$,	29.985,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	780,	3,	$$Text$$,	$$Position$$,	13.369,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	780,	4,	$$Text$$,	$$Notes$$,	44.562,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	1,	$$Text$$,	$$Agent Name$$,	29.10,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	2,	$$Text$$,	$$Mobile No$$,	17.18,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	3,	$$NumericTS$$,	$$Sale Qty$$,	15.21,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	4,	$$NumericTS$$,	$$Balance Points$$,	20.90,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	783,	5,	$$NumericTS$$,	$$INR$$,	14.55,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	784,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	784,	1,	$$Text$$,	$$Group Name$$,	47.74,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	784,	2,	$$Text$$,	$$Qty$$,	44.35,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	785,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	785,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	785,	2,	$$Text$$,	$$Group Name$$,	50.28,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	785,	3,	$$Text$$,	$$Qty$$,	41.81,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	786,	0,	$$Text$$,	$$Date$$,	47.710,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	786,	1,	$$Text$$,	$$Amount$$,	29.771,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	786,	2,	$$Text$$,	$$Points$$,	14.122,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	2,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	3,	$$Date$$,	$$Date$$,	9.91,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	4,	$$Text$$,	$$Ref.No$$,	11.51,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	5,	$$Text$$,	$$Description$$,	20.58,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	6,	$$NumericTS$$,	$$Qty$$,	9.91,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	7,	$$NumericTS$$,	$$Points In$$,	15.46,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	8,	$$NumericTS$$,	$$Points Out$$,	13.43,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	787,	9,	$$NumericDecimal$$,	$$Balance$$,	16.20,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	2,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	3,	$$DateTime$$,	$$Date$$,	11.78,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	4,	$$Text$$,	$$Ref.No$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	5,	$$Text$$,	$$Agent$$,	17.07,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	6,	$$Text$$,	$$Scheme$$,	16.69,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	7,	$$NumericTS$$,	$$Redemption Amount (Rs)$$,	15.41,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	8,	$$NumericTS$$,	$$Redeem Points$$,	9.97,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	9,	$$NumericTS$$,	$$Balance Points$$,	9.97,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	10,	$$Text$$,	$$Prepared By$$,	9.97,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	788,	11,	$$Text$$,	$$Prints$$,	7.02,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	789,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	789,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	789,	2,	$$Text$$,	$$Gift Name$$,	48.74,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	789,	3,	$$Number$$,	$$Points$$,	31.57,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	789,	4,	$$Text$$,	$$Count$$,	14.14,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);



