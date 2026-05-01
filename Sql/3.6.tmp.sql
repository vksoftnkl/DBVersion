-- add menu
	--Procurement
		--Center List
		--Farmer List
--		_____________________
		--Daily Collection
		
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (208, 2, $$Procurement$$, null, false, 4.9, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (209, 208, $$Proc Center Master$$, null, false, 1, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (210, 208, $$Proc Member Master$$, null, false, 2, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (213, 208, $$Milk Rate Chart$$, null, false, 2.1, null, null, true, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (211, 208, $$Proc Entry$$, null, false, 3, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (214, 208, $$Proc Payment$$, null, false, 4, null, null, true, null);
	
CREATE SCHEMA dairy
    AUTHORIZATION postgres;	
    
CREATE TABLE dairy.dairy_centers
(
    center_id integer NOT NULL,
    center_name character varying(100) COLLATE pg_catalog."default" NOT NULL,
    center_location character varying(100) COLLATE pg_catalog."default" NOT NULL,
    center_mobileno character varying(15) COLLATE pg_catalog."default",
    center_manager character varying(100) COLLATE pg_catalog."default",
    center_opening_date date,
    center_active boolean NOT NULL,
    center_position numeric,
    CONSTRAINT pkey_dairy_centers PRIMARY KEY (center_id)
)

TABLESPACE pg_default;

ALTER TABLE dairy.dairy_centers
    OWNER to postgres;
    
    
    
CREATE TABLE dairy.dairy_farmers
(
    farmer_id bigint NOT NULL,
    farmer_center_id integer NOT NULL,
    farmer_center_uid character varying COLLATE pg_catalog."default" NOT NULL,
    farmer_name character varying(100) COLLATE pg_catalog."default" NOT NULL,
    farmer_addr1 character varying(100) COLLATE pg_catalog."default",
    farmer_addr2 character varying(100) COLLATE pg_catalog."default",
    farmer_addr3 character varying(100) COLLATE pg_catalog."default",
    farmer_pincode character varying(6) COLLATE pg_catalog."default",
    farmer_stname character varying(100) COLLATE pg_catalog."default",
    farmer_mobile character varying(15) COLLATE pg_catalog."default",
    farmer_wapp_no character varying(15) COLLATE pg_catalog."default",
    farmer_uidai_no character varying(20) COLLATE pg_catalog."default",
    farmer_pan_no character varying(20) COLLATE pg_catalog."default",
    farmer_email_id character varying(100) COLLATE pg_catalog."default",
    farmer_join_date date,
    farmer_tname character varying(100) COLLATE pg_catalog."default",
    farmer_taddr1 character varying(100) COLLATE pg_catalog."default",
    farmer_taddr2 character varying(100) COLLATE pg_catalog."default",
    farmer_taddr3 character varying(100) COLLATE pg_catalog."default",
    farmer_active boolean NOT NULL,
    farmer_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying(100) COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying(100) COLLATE pg_catalog."default"
)

TABLESPACE pg_default;

ALTER TABLE dairy.dairy_farmers
    OWNER to postgres;        
	
CREATE TABLE dairy.milk_procmt
(
    procmt_id bigserial NOT NULL,
    procmt_cntr_id integer NOT NULL,
    procmt_emp_id integer,
    procmt_date date NOT NULL,
    procmt_shift character varying(10) COLLATE pg_catalog."default" NOT NULL,
    procmt_type character varying(10) COLLATE pg_catalog."default" NOT NULL,
    procmt_count integer NOT NULL,
    procmt_liters numeric(10,2) NOT NULL,
    procmt_fat_perc numeric(5,2) NOT NULL,
    procmt_snf_perc numeric(5,2) NOT NULL,
    procmt_clr_perc numeric(5,2),
    procmt_wtr_perc numeric(5,2),
    procmt_ltr_price numeric(10,2) NOT NULL,
    procmt_amount numeric(10,2) NOT NULL,
    procmt_status boolean NOT NULL DEFAULT true,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    CONSTRAINT ukey_milk_procmt UNIQUE (procmt_cntr_id, procmt_date, procmt_shift, procmt_type)
)

TABLESPACE pg_default;

ALTER TABLE dairy.milk_procmt
    OWNER to postgres;
    
CREATE TABLE dairy.milk_procmt_detail
(
    proc_det_id bigint NOT NULL DEFAULT nextval('dairy.milk_procmt_detail_proc_det_id_seq'::regclass),
    proc_date timestamp without time zone NOT NULL,
    proc_center_id integer NOT NULL,
    proc_shift character varying(10) COLLATE pg_catalog."default" NOT NULL,
    proc_emp_id integer,
    proc_sl_no integer NOT NULL,
    proc_farmer_id integer NOT NULL,
    proc_milk_type character varying(10) COLLATE pg_catalog."default" NOT NULL,
    proc_fat_perc numeric(5,2) NOT NULL,
    proc_snf_perc numeric(5,2) NOT NULL,
    proc_clr_perc numeric(5,2),
    proc_wtr_perc numeric(5,2),
    proc_liters numeric(10,2) NOT NULL,
    proc_price numeric(10,2) NOT NULL,
    proc_amount numeric(10,2),
    proc_remarks character varying COLLATE pg_catalog."default",
    proc_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default"
)

TABLESPACE pg_default;

ALTER TABLE dairy.milk_procmt_detail
    OWNER to postgres;
    
CREATE TABLE dairy.milk_rate_chart
(
    milk_type character(1) COLLATE pg_catalog."default" NOT NULL,
    milk_fat numeric(15,2) NOT NULL,
    milk_snf numeric(15,2) NOT NULL,
    milk_rate numeric(15,2) NOT NULL,
    milk_colln_date date NOT NULL,
    milk_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    CONSTRAINT ukey_rate_chart UNIQUE (milk_type, milk_fat, milk_snf)
)

TABLESPACE pg_default;

ALTER TABLE dairy.milk_rate_chart
    OWNER to postgres;
-- Index: idx_ukey_rate_chart

-- DROP INDEX dairy.idx_ukey_rate_chart;

CREATE INDEX idx_ukey_rate_chart
    ON dairy.milk_rate_chart USING btree
    (milk_type COLLATE pg_catalog."default" ASC NULLS LAST, milk_fat ASC NULLS LAST, milk_snf ASC NULLS LAST)
    TABLESPACE pg_default;
    
CREATE OR REPLACE FUNCTION app_utils.fm_dairy_centers(
	iflag integer,
	icenter_id integer DEFAULT NULL::integer,
	icenter_name character varying DEFAULT NULL::character varying,
	icenter_location character varying DEFAULT NULL::character varying,
	icenter_mobileno character varying DEFAULT NULL::character varying,
	icenter_manager character varying DEFAULT NULL::character varying,
	icenter_opening_date date DEFAULT NULL::date,
	icenter_position numeric DEFAULT NULL::numeric,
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
		IF NOT EXISTS (SELECT 1 FROM dairy.dairy_centers WHERE center_id = icenter_id)
		THEN
			SELECT COALESCE(max(center_id),0)+1 INTO icenter_id
				FROM dairy.dairy_centers;
				
			INSERT INTO dairy.dairy_centers(
				center_id, center_name, center_location, center_mobileno, center_manager, center_opening_date, center_active, center_position)
				VALUES (icenter_id, icenter_name, icenter_location, icenter_mobileno, icenter_manager, icenter_opening_date, true, icenter_position);
		ELSE
			UPDATE dairy.dairy_centers
				SET center_name = icenter_name,
					center_location = icenter_location,
					center_mobileno = icenter_mobileno,
					center_manager = icenter_manager,
					center_opening_date = icenter_opening_date,
					center_active = true,
					center_position = icenter_position
				WHERE center_id = icenter_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT icenter_id AS center_id;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT * FROM dairy.dairy_centers WHERE center_id = icenter_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE dairy.dairy_centers
			SET center_active = false
			WHERE center_id = icenter_id;
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM dairy.dairy_centers WHERE lower(center_name) = lower(icenter_name) AND center_id != icenter_id;
		RETURN NEXT icursor;		
				
	END IF;
END;
$BODY$;

CREATE OR REPLACE FUNCTION app_utils.fm_dairy_farmers(
	iflag integer,
	ifarmer_id bigint DEFAULT NULL::bigint,
	ifarmer_center_id integer DEFAULT NULL::integer,
	ifarmer_center_uid character varying DEFAULT NULL::character varying,
	ifarmer_name character varying DEFAULT NULL::character varying,
	ifarmer_addr1 character varying DEFAULT NULL::character varying,
	ifarmer_addr2 character varying DEFAULT NULL::character varying,
	ifarmer_addr3 character varying DEFAULT NULL::character varying,
	ifarmer_pincode character varying DEFAULT NULL::character varying,
	ifarmer_stname character varying DEFAULT NULL::character varying,
	ifarmer_mobile character varying DEFAULT NULL::character varying,
	ifarmer_wapp_no character varying DEFAULT NULL::character varying,
	ifarmer_uidai_no character varying DEFAULT NULL::character varying,
	ifarmer_pan_no character varying DEFAULT NULL::character varying,
	ifarmer_email_id character varying DEFAULT NULL::character varying,
	ifarmer_join_date date DEFAULT NULL::date,
	ifarmer_active boolean DEFAULT NULL::boolean,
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
		IF NOT EXISTS (SELECT 1 FROM public.acc_ledgers WHERE ledger_code = ifarmer_id)
		THEN
			INSERT INTO public.acc_ledgers
				(company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				 ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email,
				 ledger_tel, ledger_phone, bill_balance, gst_no, pan_no, gst_type, state_code, active_status,
				 status, ledger_entry, is_godown, state_name)
				VALUES (0, 50, concat(ifarmer_name, '(proc)'), null, ifarmer_addr1, ifarmer_addr2,
						ifarmer_addr3, ifarmer_pincode, concat(ifarmer_name, '(proc)'), ifarmer_addr1, ifarmer_addr2,
						ifarmer_addr3, null, null, ifarmer_mobile, false, '', '', 'UnRegistered', '33',
						true, true, false, false, ifarmer_stname)
						RETURNING ledger_code INTO ifarmer_id;
						
			INSERT INTO dairy.dairy_farmers(
				farmer_id, farmer_center_id, farmer_center_uid, farmer_name, farmer_addr1, farmer_addr2,
				farmer_addr3, farmer_pincode, farmer_stname, farmer_mobile, farmer_wapp_no, farmer_uidai_no,
				farmer_pan_no, farmer_email_id, farmer_join_date, farmer_active, farmer_status, created_on, created_by)
				VALUES (ifarmer_id, ifarmer_center_id, ifarmer_center_uid, ifarmer_name, ifarmer_addr1, ifarmer_addr2,
						ifarmer_addr3, ifarmer_pincode, ifarmer_stname, ifarmer_mobile, ifarmer_wapp_no, ifarmer_uidai_no,
						ifarmer_pan_no, ifarmer_email_id, ifarmer_join_date, ifarmer_active, true, NOW(), iuser_name);
		ELSE
			UPDATE public.acc_ledgers
				SET ledger_ename = CONCAT(ifarmer_name, '(proc)'),
					ledger_eadd1 = ifarmer_addr1,
					ledger_eadd2 = ifarmer_addr2,
					ledger_eadd3 = ifarmer_addr3,
					ledger_tname = CONCAT(ifarmer_name, '(proc)'),
					ledger_tadd1 = ifarmer_addr1,
					ledger_tadd2 = ifarmer_addr2,
					ledger_tadd3 = ifarmer_addr3,
					ledger_phone = ifarmer_mobile,
					bill_balance = false
				WHERE ledger_code = ifarmer_id;
				
		UPDATE dairy.dairy_farmers
			SET farmer_center_id = ifarmer_center_id,
				farmer_center_uid = ifarmer_center_uid,
				farmer_name = ifarmer_name,
				farmer_addr1 = ifarmer_addr1,
				farmer_addr2 = ifarmer_addr2,
				farmer_addr3 = ifarmer_addr3,
				farmer_pincode = ifarmer_pincode,
				farmer_stname = ifarmer_stname,
				farmer_mobile = ifarmer_mobile,
				farmer_wapp_no = ifarmer_wapp_no,
				farmer_uidai_no = ifarmer_uidai_no,
				farmer_pan_no = ifarmer_pan_no,
				farmer_email_id = ifarmer_email_id,
				farmer_join_date = ifarmer_join_date,
				farmer_active = ifarmer_active,
				farmer_status = true,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE farmer_id = ifarmer_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT ifarmer_center_uid AS farmer_center_uid, ifarmer_id AS farmer_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT FAR.*, CNT.center_name
			FROM dairy.dairy_farmers FAR
				 INNER JOIN dairy.dairy_centers CNT ON CNT.center_id = FAR.farmer_center_id
			WHERE FAR.farmer_id = ifarmer_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_ledgers
			SET active_status = false
			WHERE ledger_code = ifarmer_id;
		
		UPDATE dairy.dairy_farmers
			SET farmer_active = false,
				farmer_status = false,
				modified_on = NOW(),
				modified_by = iuser_name
			WHERE farmer_id = ifarmer_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	ELSIF (iflag = 4)	--duplicate farmer name
	THEN
		OPEN icursor FOR
		SELECT 1
			FROM public.acc_ledgers
			WHERE lower(ledger_ename) = lower(concat(ifarmer_name, '(proc)'))
				  AND ledger_code != ifarmer_id;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--duplicate farmer center uid
	THEN
		OPEN icursor FOR
		SELECT farmer_name
			FROM dairy.dairy_farmers
			WHERE lower(farmer_center_uid) = lower(ifarmer_center_uid)
				  AND farmer_center_id = ifarmer_center_id
				  AND farmer_id != ifarmer_id;
		RETURN icursor;		
	END IF;
END;
$BODY$;

CREATE OR REPLACE FUNCTION app_utils.fm_printing_grids(
	iflag integer DEFAULT NULL::integer,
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
	iuser_name character varying DEFAULT NULL::character varying)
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
	IF (iflag = 1)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.printing_report_style WHERE rpt_styl_id = istyl_id)
		THEN
			istyl_id := (select coalesce(max(rpt_styl_id),0)+1 from public.printing_report_style);
			INSERT INTO public.printing_report_style(
				rpt_styl_id, rpt_styl_rpt_id, rpt_styl_name, rpt_styl_size, rpt_styl_method, rpt_styl_media, rpt_styl_xml, rpt_styl_machine, rpt_styl_sql, rpt_styl_role, rpt_styl_preview, rpt_styl_status, rpt_styl_default, created_on, created_by)
				VALUES (istyl_id, istyl_rpt_id, istyl_name, istyl_size, istyl_method, istyl_media, istyl_xml, istyl_machine, istyl_sql, istyl_role, istyl_preview, istyl_status, istyl_default, NOW(), iuser_name);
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
					modified_by = iuser_name
				WHERE rpt_styl_id = istyl_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) --select grid columns
	THEN 
		OPEN icursor FOR
		SELECT column_name, data_type, column_alignment FROM public.grid_columns WHERE grid_id = istyl_id ORDER BY column_no;
		RETURN icursor;
		
	ELSIF (iflag = 4) --select list
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.printing_report_style WHERE rpt_styl_rpt_id = istyl_rpt_id ORDER BY rpt_styl_id;
		RETURN icursor;
		
	ELSIF (iflag = 5)	-- select print util
	THEN
		OPEN icursor FOR
		SELECT rpt_styl_method, rpt_styl_media, rpt_styl_xml, rpt_styl_machine
			FROM public.printing_report_style
			WHERE rpt_styl_id = istyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 6) --select active style of group
	THEN 
		OPEN icursor FOR
		SELECT rpt_styl_id, rpt_styl_name, rpt_styl_default
			FROM public.printing_report_style
			WHERE rpt_styl_rpt_id = istyl_rpt_id 
			ORDER BY rpt_styl_name;
		RETURN icursor;

	END IF;
END;
$BODY$;

CREATE OR REPLACE FUNCTION app_utils.fx_dairy_procurement(
	iflag integer,
	icenter_id integer DEFAULT NULL::integer,
	iemp_id bigint DEFAULT NULL::bigint,
	ishift character varying DEFAULT NULL::character varying,
	irate_json json DEFAULT NULL::json,
	ieffecitve_from date DEFAULT NULL::date,
	iuser_name character varying DEFAULT NULL::character varying,
	ifat_perc numeric DEFAULT NULL::numeric,
	isnf_perc numeric DEFAULT NULL::numeric)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE item JSONB;  -- Variable to hold each JSON object
DECLARE jdetail JSONB;

BEGIN
	IF (iflag = 1)	--insert
	THEN
		DELETE FROM dairy.milk_rate_chart;
		
		jdetail := irate_json->'DetailJSON'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO dairy.milk_rate_chart(
				milk_type, milk_fat, milk_snf, milk_rate, milk_colln_date, milk_status, created_on, created_by)
				VALUES (item->>'type', (item->>'fat')::NUMERIC, (item->>'snf')::NUMERIC, (item->>'rate')::NUMERIC, ieffecitve_from, true, NOW(), iuser_name);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2)	--select centers list
	THEN
		OPEN icursor FOR
		SELECT center_id, center_name FROM dairy.dairy_centers WHERE center_active = true ORDER BY center_name;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--select existing record
	THEN
		OPEN icursor FOR
		SELECT
			DET.proc_farmer_id,
			DET.proc_milk_type,
			DET.proc_liters,
			DET.proc_fat_perc,
			DET.proc_snf_perc,
			DET.proc_price,
			DET.proc_amount,
			FMR.farmer_center_uid,
			FMR.farmer_name,
			FMR.farmer_mobile
		FROM
			dairy.milk_procmt_detail DET
			INNER JOIN dairy.dairy_farmers FMR ON FMR.farmer_id = DET.proc_farmer_id
		WHERE
			 proc_center_id = icenter_id
			 AND proc_date::date = ieffecitve_from
			 AND proc_shift = iuser_name;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--select procurment summary on date
	THEN
		OPEN icursor FOR
		SELECT 
			procmt_type,
			procmt_count,
			procmt_liters,
			procmt_fat_perc,
			procmt_snf_perc,
			procmt_ltr_price,
			procmt_amount
		FROM
			dairy.milk_procmt
		WHERE
			procmt_cntr_id = icenter_id
			AND procmt_date::date = ieffecitve_from
			AND procmt_shift = iuser_name
			AND procmt_status = true;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--save
	THEN
		DELETE FROM dairy.milk_procmt_detail
			WHERE proc_date::date = ieffecitve_from
				  AND proc_center_id = icenter_id
				  AND proc_shift = ishift;
				  
		DELETE FROM dairy.milk_procmt
			WHERE procmt_date::date = ieffecitve_from
				  AND procmt_cntr_id = icenter_id
				  AND procmt_shift = ishift;				  
		
		jdetail := irate_json->'TotalJSON'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO dairy.milk_procmt(
				procmt_id, procmt_cntr_id, procmt_emp_id, procmt_date, procmt_shift, procmt_type, procmt_count, procmt_liters, procmt_fat_perc, procmt_snf_perc, procmt_ltr_price, procmt_amount, procmt_status, created_on, created_by)
				VALUES (default, icenter_id, iemp_id, ieffecitve_from, ishift,
						item->>'Type', (item->>'Count')::INTEGER, (item->>'Ltrs')::NUMERIC, (item->>'Fat')::NUMERIC, (item->>'Snf')::NUMERIC, (item->>'Rate')::NUMERIC, (item->>'Amount')::NUMERIC, true, NOW(), iuser_name);
		END LOOP;
		
		jdetail := irate_json->'DetailJSON'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO dairy.milk_procmt_detail(
				proc_det_id, proc_date, proc_center_id, proc_shift, proc_emp_id, proc_sl_no, proc_farmer_id, proc_milk_type, proc_fat_perc, proc_snf_perc, proc_liters, proc_price, proc_amount, proc_status, created_on, created_by)
				VALUES (default, ieffecitve_from, icenter_id, ishift, iemp_id,
						(item->>'SNo')::INTEGER, (item->>'LgrCode')::BIGINT, item->>'Type', (item->>'Fat')::NUMERIC, (item->>'Snf')::NUMERIC, (item->>'Ltrs')::NUMERIC, (item->>'Rate')::NUMERIC, (item->>'Amount')::NUMERIC, true, NOW(), iuser_name);
		END LOOP;		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 6)	--select farmer detail
	THEN
		OPEN icursor FOR
		SELECT farmer_id, farmer_name, farmer_active FROM dairy.dairy_farmers WHERE farmer_center_id = icenter_id AND farmer_center_uid = iuser_name;
		RETURN icursor;
		
	ELSIF (iflag = 7)	--select rate
	THEN
		OPEN icursor FOR
		SELECT milk_rate FROM dairy.milk_rate_chart
			WHERE milk_type = ishift
				 AND milk_fat = ifat_perc
				 AND milk_snf = isnf_perc;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--summary
	THEN
		OPEN icursor FOR
		SELECT
			CNTR.center_id,
			CNTR.center_name,
			PRC.procmt_shift,
			PRC.procmt_type,
			PRC.procmt_count,
			PRC.procmt_fat_perc,
			PRC.procmt_snf_perc,
			PRC.procmt_liters,
			PRC.procmt_ltr_price,
			PRC.procmt_amount
		FROM
			dairy.dairy_centers CNTR
			LEFT JOIN dairy.milk_procmt PRC ON CNTR.center_id = PRC.procmt_cntr_id
										    AND PRC.procmt_status = true
											AND PRC.procmt_date = ieffecitve_from
		WHERE
			CNTR.center_active = true
		ORDER BY
			CNTR.center_position,
			CASE
				WHEN PRC.procmt_shift = 'Morning' AND PRC.procmt_type = 'Cow' THEN 1
				WHEN PRC.procmt_shift = 'Morning' AND PRC.procmt_type = 'Buffalo' THEN 2
				WHEN PRC.procmt_shift = 'Evening' AND PRC.procmt_type = 'Cow' THEN 3
				WHEN PRC.procmt_shift = 'Evening' AND PRC.procmt_type = 'Buffalo' THEN 4
			ELSE 5 END;
		RETURN icursor;
	END IF;
END;
$BODY$;

CREATE TABLE public.printing_report_style
(
    rpt_styl_id integer NOT NULL,
    rpt_styl_rpt_id integer NOT NULL,
    rpt_styl_name character varying COLLATE pg_catalog."default" NOT NULL,
    rpt_styl_size character varying COLLATE pg_catalog."default" NOT NULL,
    rpt_styl_method character varying COLLATE pg_catalog."default" NOT NULL,
    rpt_styl_media character varying COLLATE pg_catalog."default" NOT NULL,
    rpt_styl_xml character varying COLLATE pg_catalog."default",
    rpt_styl_machine character varying COLLATE pg_catalog."default",
    rpt_styl_sql character varying COLLATE pg_catalog."default",
    rpt_styl_role character varying COLLATE pg_catalog."default" NOT NULL,
    rpt_styl_preview boolean NOT NULL,
    rpt_styl_status boolean NOT NULL,
    rpt_styl_default boolean DEFAULT false,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_rpt_styl_id PRIMARY KEY (rpt_styl_id),
    CONSTRAINT fkey_rpt_styl_rpt_id FOREIGN KEY (rpt_styl_rpt_id)
        REFERENCES public.grid_details (grid_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.printing_report_style
    OWNER to postgres;
-- Index: idx_fkey_rpt_styl_rpt_id

-- DROP INDEX public.idx_fkey_rpt_styl_rpt_id;

CREATE INDEX idx_fkey_rpt_styl_rpt_id
    ON public.printing_report_style USING btree
    (rpt_styl_rpt_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_pkey_rpt_styl_id

-- DROP INDEX public.idx_pkey_rpt_styl_id;

CREATE INDEX idx_pkey_rpt_styl_id
    ON public.printing_report_style USING btree
    (rpt_styl_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (7, $$Dairy - Payment$$, null, true);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (791, $$DAIRY - PROCUREMENT PAYMENT$$, null, $$SELECT
	PRCD.proc_farmer_id,
	FRMR.farmer_center_uid,
	FRMR.farmer_name,
	FRMR.farmer_mobile,
	SUM(CASE WHEN PRCD.proc_milk_type = 'B' THEN PRCD.proc_liters ELSE 0 END) AS buff_ltrs,
	SUM(CASE WHEN PRCD.proc_milk_type = 'C' THEN PRCD.proc_liters ELSE 0 END) AS cow_ltrs,
	SUM(PRCD.proc_amount) AS total_amt,
	''
FROM
	dairy.milk_procmt_detail PRCD
	INNER JOIN dairy.dairy_farmers FRMR ON FRMR.farmer_id = PRCD.proc_farmer_id
WHERE
	PRCD.proc_status = true
	AND PRCD.proc_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND FRMR.farmer_center_id = icenter_id
GROUP BY
	PRCD.proc_farmer_id,
	FRMR.farmer_center_uid,
	FRMR.farmer_name,
	FRMR.farmer_mobile
ORDER BY
	FRMR.farmer_name;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (781, $$DAIRY - CENTER LIST$$, null, $$WITH MILK_CENTER AS (
	SELECT
		DC.center_id,
		DC.center_name,
		COUNT(DF.*) AS farmers_count
	FROM
		dairy.dairy_centers DC
		INNER JOIN dairy.dairy_farmers DF ON DF.farmer_center_id = DC.center_id
	WHERE
		DF.farmer_active = true
	GROUP BY
		DC.center_id,
		DC.center_name
	ORDER BY
		DC.center_position
	)
	
SELECT
	0 AS center_id,
	'All' AS center_name,
	SUM(farmers_count) AS farmers_count
FROM
	MILK_CENTER
	
UNION ALL

SELECT
	center_id,
	center_name,
	farmers_count
FROM
	MILK_CENTER$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (782, $$DAIRY - FARMERS LIST$$, null, $$SELECT
	DF.farmer_id,
	DF.farmer_center_uid,
	DF.farmer_name,
	DF.farmer_mobile,
	DC.center_name,
	DF.farmer_join_date
FROM
	dairy.dairy_farmers DF
	INNER JOIN dairy.dairy_centers DC ON DC.center_id = DF.farmer_center_id
WHERE
	DF.farmer_active = istatus
	AND (icenter_id = 0 OR DF.farmer_center_id = icenter_id)
ORDER BY
	DF.farmer_name;$$, $$QtRPT$$, null, 2, $$Ascending$$, true, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (793, $$MILK CENTERS LIST$$, null, $$SELECT
	center_id,
	center_name,
	center_location,
	center_mobileno,
	center_opening_date,
	center_position,
	CASE WHEN center_active THEN 'Yes' ELSE 'No' END
FROM
	dairy.dairy_centers
ORDER BY
	center_position;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (790, $$PROCUREMRNT - FARMER LIST$$, null, $$SELECT
	farmer_id,
	farmer_center_uid,
	farmer_name,
	farmer_mobile
FROM
	dairy.dairy_farmers
WHERE
	farmer_active = true
ORDER BY
	farmer_name;$$, $$QtRPT$$, null, 2, $$Ascending$$, true, null);
	
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (792, $$MILK PAYMENT - LHS$$, null, $$SELECT
	CNTR.center_id,
	CNTR.center_name,
	SUM(CASE WHEN PRCD.proc_milk_type = 'B' THEN PRCD.proc_liters ELSE 0 END) AS buff_ltrs,
	SUM(CASE WHEN PRCD.proc_milk_type = 'C' THEN PRCD.proc_liters ELSE 0 END) AS cow_ltrs,
	SUM(PRCD.proc_amount) AS total_amt
FROM
	dairy.milk_procmt_detail PRCD
	INNER JOIN dairy.dairy_farmers FRMR ON FRMR.farmer_id = PRCD.proc_farmer_id
	INNER JOIN dairy.dairy_centers CNTR ON CNTR.center_id = FRMR.farmer_center_id
WHERE
	PRCD.proc_status = true
	AND PRCD.proc_date::date BETWEEN 'ifrom_date' AND 'ito_date'
GROUP BY
	CNTR.center_id,
	CNTR.center_name
ORDER BY
	CNTR.center_name;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	781,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	781,	1,	$$Text$$,	$$Center$$,	71.19,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	781,	2,	$$Text$$,	$$Farmers$$,	19.32,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	0,	$$Text$$,	$$#$$,	9.947,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	1,	$$Text$$,	$$Code$$,	10.160,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	2,	$$Text$$,	$$Farmer Name$$,	25.027,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	3,	$$Text$$,	$$Mobile No$$,	13.904,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	4,	$$Text$$,	$$Center Name$$,	20.214,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	782,	5,	$$Text$$,	$$Join Date$$,	16.043,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	790,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	790,	1,	$$Text$$,	$$Id$$,	10.00,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	790,	2,	$$Text$$,	$$Farmer$$,	10.00,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	790,	3,	$$Text$$,	$$Mobile$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	1,	$$Text$$,	$$Member Id$$,	9.82,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	2,	$$Text$$,	$$Member Name$$,	23.36,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	3,	$$Text$$,	$$Mobile No$$,	12.56,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	4,	$$NumericTS$$,	$$Buf.Ltrs$$,	8.68,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	5,	$$NumericTS$$,	$$Cow.Ltrs$$,	8.52,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	6,	$$NumericTS$$,	$$Amount$$,	12.40,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	791,	7,	$$Text$$,	$$ $$,	21.31,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	792,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	792,	1,	$$Text$$,	$$Center$$,	38.50,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	792,	2,	$$NumericTS$$,	$$Buf$$,	20.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	792,	3,	$$NumericTS$$,	$$Cow$$,	20.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	792,	4,	$$NumericTS$$,	$$Amount$$,	16.00,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	1,	$$Text$$,	$$Center Name$$,	21.526,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	2,	$$Text$$,	$$Location$$,	16.088,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	3,	$$Text$$,	$$Mobile No$$,	15.106,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	4,	$$Date$$,	$$Started On$$,	12.689,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	5,	$$Text$$,	$$Position$$,	9.970,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	793,	6,	$$Text$$,	$$Active$$,	22.508,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);

INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (583, $$Milk Collection$$, false);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2088,	583,	0,	$$#$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	1,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2089,	583,	1,	$$Farmer ID$$,	6.53,	$$t$$,	$$t$$,	0,	$$t$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2090,	583,	2,	$$FARMER NAME$$,	12.91,	$$t$$,	$$f$$,	0,	$$f$$,	4,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2091,	583,	3,	$$Mobile No$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2092,	583,	4,	$$MILK$$,	5.42,	$$t$$,	$$t$$,	0,	$$t$$,	5,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2093,	583,	5,	$$FAT$$,	6.38,	$$t$$,	$$t$$,	0,	$$t$$,	6,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2094,	583,	6,	$$SNF$$,	6.53,	$$t$$,	$$t$$,	0,	$$t$$,	7,	5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2095,	583,	7,	$$LTRS$$,	7.94,	$$t$$,	$$t$$,	0,	$$t$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2096,	583,	8,	$$RATE$$,	8.38,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2097,	583,	9,	$$AMOUNT$$,	9.05,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2098,	583,	10,	$$$$,	33.01,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
	
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5072, $$DAIRY - CENTER LIST$$, $$SELECT center_id,
	   center_name
FROM dairy.dairy_centers
WHERE center_active
ORDER BY center_name;$$, $$1$$, $$A$$, $$1$$, null, 8, false, 1);

INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5072,	0,	$$Text$$,	$$Id$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5072,	1,	$$Text$$,	$$Name$$,	0,	true,	$$Left$$,	true);

		                
    	
--add dropdown 5072
--add grid 781	
--add grid 782
--add grid 790
--add grid 791
--add grid 792

--insert table column 583

--grids 784, 783
