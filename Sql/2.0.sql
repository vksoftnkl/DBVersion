ALTER TABLE public.acc_pendings
    ADD COLUMN narration character varying DEFAULT NULL;

--item unit foreign key is must for stocks table
--item unit foreign key is must for delivery table

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (698, $$Ledger - Last Transactions$$, null, $$SELECT
	AV.voucher_no, AV.bill_date, AVT.voucher_desc, AV.bill_refno,
	LEDGER.ledger_ename,
	CASE WHEN AV.voucher_crdr = 'Dr' THEN CONCAT(AV.amount, ' Dr') ELSE CONCAT(AV.amount, ' Cr') END AS debit
FROM 
	public.acc_vouchers AV
	INNER JOIN public.acc_ledgers LEDGER ON LEDGER.ledger_code = AV.opp_ledger_code
	INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
WHERE 
	AV.acc_year = 'iacc_year' AND AV.ledger_code = iledger_code AND AV.company_id = icompany_id
ORDER BY
	AV.bill_date DESC
LIMIT 10;$$, $$QtRPT$$, null, null, -1, true, null);	

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (699, $$Payment Detail$$, null, $$SELECT voucher_no, voucher_date, pay_mode, -payable, acc_refno, remarks
FROM public.acc_pendings
WHERE acc_year = 'iacc_year' AND origin_voucher = iorigin_voucher AND cr_dr = 'Dr' AND voucher_no != -1
ORDER BY voucher_date;$$, $$QtRPT$$, null, null, -1, true, null);	


INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (700, $$Audit Keywise Log$$, null, $$SELECT
	AUDIT.log_id, AUDIT.log_keyname, AUDIT.log_date, AUDIT.log_type, USR.user_name
FROM
	public.audit_logs AUDIT
	INNER JOIN public.users_list USR ON USR.user_id = AUDIT.user_id
WHERE
	AUDIT.log_screen = ilog_screen AND AUDIT.log_keyno = ilog_keyno
ORDER BY
	AUDIT.log_date;	$$, $$QtRPT$$, null, null, -1, true, null);	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (701, $$Audit Log Key Records$$, null, $$SELECT '', INITCAP(d.key), s.value, d.value
FROM audit_logs q
INNER JOIN json_each_text(q.modified_record) d ON true
LEFT JOIN json_each_text(q.original_record) s ON s.key = d.key
WHERE q.log_id = ilog_id --AND d.value != s.value
ORDER BY d.value != s.value DESC;$$, $$QtRPT$$, null, null, -1, true, null);	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	1,	$$Date$$,	$$Date$$,	16.667,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	2,	$$Text$$,	$$Type$$,	17.059,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	3,	$$Text$$,	$$Refno$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	4,	$$Text$$,	$$By$$,	42.745,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	698,	5,	$$NumericTSText$$,	$$Amount$$,	23.922,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	1,	$$Date$$,	$$Date$$,	15.29,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	2,	$$Text$$,	$$Mode$$,	19.66,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	3,	$$NumericTS$$,	$$Amount$$,	20.34,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	4,	$$Text$$,	$$Refno$$,	20.50,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	699,	5,	$$Text$$,	$$Remarks$$,	24.54,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	700,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	700,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	700,	2,	$$DateTime$$,	$$Date$$,	48.16,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	700,	3,	$$Text$$,	$$Type$$,	21.74,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	700,	4,	$$Text$$,	$$User$$,	30.77,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	701,	0,	$$Text$$,	$$#$$,	26.83,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	701,	1,	$$Text$$,	$$Label$$,	31.45,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	701,	2,	$$Text$$,	$$Original$$,	30.82,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	701,	3,	$$Text$$,	$$Modified$$,	38.16,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

drop table user_sessions;
drop table user_login_history;
CREATE TABLE public.login_history
(
    log_usernam character varying COLLATE pg_catalog."default" NOT NULL,
    log_counter character varying COLLATE pg_catalog."default" NOT NULL,
    log_indate timestamp without time zone NOT NULL,
    log_outdate timestamp without time zone,
    log_keyno character varying COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT pkey_login_history PRIMARY KEY (log_usernam, log_counter, log_keyno)
)

TABLESPACE pg_default;

ALTER TABLE public.login_history
    OWNER to postgres;
-- Index: idx_login_history

-- DROP INDEX public.idx_login_history;

CREATE INDEX idx_login_history
    ON public.login_history USING btree
    (log_keyno COLLATE pg_catalog."default" ASC NULLS LAST)
    TABLESPACE pg_default;
UPDATE public.pos_sessions SET cashier_code = 'VKPOS';
ALTER TABLE public.pos_sessions ALTER COLUMN cashier_code SET NOT NULL;


DROP FUNCTION public.fusersettings;

CREATE OR REPLACE FUNCTION public.fusersettings(
	iflag integer,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	iuser_password character varying DEFAULT NULL::character varying,
	iinvoice_prefix character varying DEFAULT NULL::character varying,
	iuser_type character varying DEFAULT NULL::character varying,
	iedit_date boolean DEFAULT NULL::boolean,
	iedit_entry boolean DEFAULT NULL::boolean,
	iedit_rate boolean DEFAULT NULL::boolean,
	iuser_status boolean DEFAULT NULL::boolean,
	imodulexml character varying DEFAULT NULL::character varying,
	ineed_session boolean DEFAULT NULL::boolean,
	isession_user integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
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
		SELECT lpad((count(*)+1)::text, 7, '0') INTO iuser_type FROM public.login_history WHERE log_usernam = iuser_name AND log_counter = iuser_password;
	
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
	END IF;
END;
$BODY$;


DROP FUNCTION public.fsalesorder;

CREATE OR REPLACE FUNCTION public.fsalesorder(
	iflag integer DEFAULT NULL::integer,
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
	ilog_remarks character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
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
					SELECT contract_id FROM contracts WHERE customer_id = iso_cust_id AND active_status = true AND status = true LIMIT 1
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
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.allow_negative_so, UNIT.decimal_count,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
			COALESCE(STOCK.stock, 0) - COALESCE(PENDING.order_qty, 0) AS stock,
			(REORDER.min_level - STOCK.stock) AS reorder_qty
			FROM
				item_master ITEM
				INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id = (CASE WHEN iorder_id > 0 THEN iorder_id ELSE RATE.godown_id END)
				INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT SUM(item_qty-item_del_qty) AS order_qty
						FROM sales_order_details
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND so_completed = false AND so_canceled = false
				) PENDING ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM stocks
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT min_level FROM item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
				) REORDER ON TRUE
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
		SELECT 
			WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			WOD.disc_amount, WOD.detail_id, WOD.promo_flag, WOD.order_id
			FROM
				web_order_detail WOD				
				INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE
				WOD.order_id = iorder_id AND WOD.status = true
			ORDER BY
				ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
																					   
	ELSIF (iflag = 9)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT
				COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 12 AND status = true;
				
			SELECT 
				COALESCE(max(so_no),0)+1 INTO iso_no
				FROM sales_orders
				WHERE acc_year = iacc_year;
				
			iso_refno = concat('SO/', iso_no);
			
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
			payable_amt, print_count, so_completed, so_canceled, status, user_id, counter, remarks, total_weight, packed_by)
			VALUES (ivoucher_no, iacc_year, icompany_id, iso_no, iso_refno, iso_date, idelivery_date,
					iso_cust_id, icust_name, icust_place, icust_phone, iorder_id, iorder_date, iprice_level,
					string_to_array(isalesman_id,',')::int[], ienable_loading, ienable_freight, ienable_loyalty,
					ienable_promotion, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
					ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
					icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ipayable_amt, iprint_count,
					false, false, true, iuser_id, icounter, iremarks, itotal_weight, string_to_array(ipacked_by,',')::int[])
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
				status, so_canceled, so_completed, remarks)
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
						true, false, false, (xpath('//remarks/text()', ixml))[1]);	
		END LOOP;
		
		UPDATE web_orders SET completed = true WHERE order_id = iorder_id;
		UPDATE web_order_detail SET completed = true WHERE order_id = iorder_id;
		
		--salesman commission
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 40 AND conf_value = 'Yes')
		THEN
			PERFORM fsalesman_commision(1, iacc_year, 'SO', ivoucher_no);
		END IF;
				
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iso_no AS order_no, iorder_id AS order_id, CASE WHEN (active_status AND auto_sms) THEN true ELSE false END AS auto_sms FROM sms_settings WHERE sms_id = 1;
		RETURN NEXT icursor;
																				 
	ELSIF (iflag = 10)	--select so
	THEN
		OPEN icursor FOR
		SELECT
			SO.*,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name
			FROM sales_orders SO
			WHERE SO.acc_year = iacc_year AND SO.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 11)	--so detail
	THEN
		OPEN icursor FOR
		SELECT 
			SOD.*, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name
			FROM
				sales_order_details SOD
				INNER JOIN item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id = SOD.godown_id
			WHERE
				SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no
			ORDER BY
				SOD.so_det_id;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 12)	--cancel so
	THEN
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 12, so_date, so_refno, payable_amt, so_cust_id, current_date, iremarks, user_id, iuser_id
				FROM sales_orders
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);	
				
		UPDATE sales_order_details SET so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE sales_orders SET so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING so_refno INTO iso_refno;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>23, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iso_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 13)	--cancel so item
	THEN
		UPDATE sales_order_details SET so_canceled = true WHERE acc_year = iacc_year AND so_det_id = ivoucher_no RETURNING so_id INTO iorder_id;
		UPDATE sales_orders
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = SOD.items_count
			FROM (
				SELECT COUNT(*) AS items_count
					FROM sales_order_details
					WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iorder_id
				) SOD
			WHERE
				sales_orders.acc_year = iacc_year AND sales_orders.so_id = iorder_id;
		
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
		SELECT
			case when iregional then ITEM.item_tname else ITEM.item_ename end as item_name, sum(STK.stock) as stock
			FROM
				item_master ITEM
				LEFT JOIN stocks STK ON STK.acc_year = iacc_year AND STK.item_id = ITEM.item_id
			WHERE
				ITEM.item_id = ivoucher_no
			GROUP BY
				ITEM.item_tname, ITEM.item_ename;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--so check sheet
	THEN
		SELECT so_no, delivery_status, so_completed, so_canceled INTO temprow
			FROM sales_orders
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		UPDATE sales_orders
			SET delivery_status = true
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		OPEN icursor FOR
		SELECT temprow.so_no, temprow.delivery_status, temprow.so_completed, temprow.so_canceled;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--so uncheck sheet
	THEN
		UPDATE sales_orders
			SET delivery_status = false
			WHERE acc_year = iacc_year;
			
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
		SELECT
			PICK.*, VEH.vehicle_no,
			(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(PICK.loadman_id) ) AS loadman_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = PICK.driver_id) AS driver_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = PICK.supervisor_id) AS supervisor_name	
		FROM
			sales_order_picklist PICK
			LEFT JOIN vehicle_list VEH ON VEH.vehicle_id = PICK.vehicle_id
		WHERE
			PICK.picklist_id = iorder_id;
			
		DELETE FROM sales_order_picklist WHERE picklist_id = iorder_id;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM contact_items WHERE contract_id = iso_cust_id ORDER BY item_slno;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fpos_sessions;

CREATE OR REPLACE FUNCTION public.fpos_sessions(
	iflag integer,
	isession_id bigint DEFAULT NULL::integer,
	isession_no bigint DEFAULT NULL::integer,
	isession_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilocation_code character varying DEFAULT NULL::character varying,
	icounter_code character varying DEFAULT NULL::character varying,
	icashier_code character varying DEFAULT NULL::character varying,
	ifloat_amount numeric DEFAULT NULL::numeric,
	icreated_by character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml    XML;

BEGIN
	IF (iflag = 1) --new session
	THEN
		isession_no := (SELECT coalesce(max(session_no), 0)+1 FROM public.pos_sessions WHERE session_date::date = isession_date::date);
		
		INSERT INTO public.pos_sessions(
			location_code, counter_code, cashier_code, session_no, session_date, start_date, float_amount, status,
			created_by, created_on)
			VALUES (ilocation_code, icounter_code, icashier_code, isession_no, isession_date, isession_date,
				   ifloat_amount, true, icreated_by, NOW()) RETURNING session_id INTO isession_id;
				   
		OPEN icursor FOR 
		SELECT isession_id AS session_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select session detail
	THEN
		OPEN icursor FOR
		SELECT PS.counter_code, PS.session_id, PS.session_no, PS.session_date, PS.end_date, PS.cashier_code, PS.status,
			   PS.float_amount, PS.print_count, PS.closing_amount, SR.sr_amount, SR.return_cash, PAY.pay_amount, PAY.rec_amount,
			   SAL.total_sales, SAL.refund_amt, SAL.min_billno, SAL.max_billno, SAL.total_bills, SAL.cash_discount,
			   (coalesce(TENDER.totalcash_tender,0) - coalesce(SAL.refund_amt,0)) AS cash_sales,
			   (coalesce(PS.float_amount,0) + (coalesce(TENDER.totalcash_tender,0) - coalesce(SAL.refund_amt,0)) -  coalesce(SR.return_cash,0) - coalesce(PAY.pay_amount,0) + coalesce(PAY.rec_amount,0)) AS cash_total
			FROM public.pos_sessions PS
				 LEFT JOIN LATERAL (
					 SELECT SUM(bill_amt) AS total_sales, SUM(refund_amt) AS refund_amt, MIN(sale_no) AS min_billno,
					 		MAX(sale_no) AS max_billno, COUNT(*) AS total_bills, SUM(cash_disc_amt) AS cash_discount
			 			FROM public.sales
						WHERE acc_year = iacc_year AND status = true AND session_id = isession_id
				 ) SAL ON true
				 LEFT JOIN LATERAL (
					SELECT SUM(sr_amount) AS sr_amount, SUM(CASE WHEN adjustment_type = 'Return Cash' THEN sr_amount ELSE 0 END) AS return_cash
					 FROM public.sales_return
						WHERE acc_year = iacc_year AND status = true AND session_id = isession_id
				) SR ON true
				LEFT JOIN LATERAL (
					SELECT sum(case when tran_type = 'Payments' then amount else 0 end) AS pay_amount,
					 	   sum(case when tran_type = 'Receipts' then amount else 0 end) AS rec_amount
					 FROM public.pos_payment_detail
						WHERE status = true AND session_id = isession_id
				)PAY ON true
				LEFT JOIN LATERAL (
					SELECT SUM(tender_amount) AS totalcash_tender
						FROM public.acc_tender_detail
						WHERE acc_year = iacc_year AND session_id = isession_id AND voucher_code = 5 AND tender_type = 1 AND status = true
				)TENDER ON true				
			WHERE PS.session_id = isession_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	-- tender detail
	THEN
		OPEN icursor FOR
		SELECT ATD.tender_id, TM.tender_type, TM.tender_name, COUNT(ATD.*) AS tcount, SUM(ATD.tender_amount) AS total_tender
			FROM public.acc_tender_detail ATD
				 INNER JOIN public.tender_master TM ON TM.tender_id = ATD.tender_id
			WHERE ATD.acc_year = iacc_year AND ATD.status = true AND ATD.session_id = isession_id AND ATD.voucher_code = 5
			GROUP BY ATD.tender_id, TM.tender_type, TM.tender_name;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--close session
	THEN
		UPDATE public.pos_sessions
			SET end_date = isession_date, closing_amount = ifloat_amount, print_count = print_count+1,
				modified_on = NOW(), modified_by = icreated_by, status = false
			WHERE session_id = isession_id;
		DELETE FROM public.pos_session_denomination WHERE session_id = isession_id;
		
		FOREACH ixml in array xpath('//DenomList', XMLPARSE(CONTENT idenom_xml))
		LOOP
			INSERT INTO public.pos_session_denomination(
				session_id, session_no, location_code, counter_code, pay_mode, denom_name, denom_count, denom_amount, status)
				VALUES (isession_id, isession_no, ilocation_code, icounter_code,
						'Cash', (xpath('//denom_name/text()', ixml))[1],
						((xpath('//denom_count/text()', ixml))[1]::text)::numeric,
						((xpath('//denom_amount/text()', ixml))[1]::text)::numeric, true);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select denomination list
	THEN
		OPEN icursor FOR
		SELECT denom_name, denom_count, denom_amount FROM public.pos_session_denomination WHERE session_id = isession_id AND status = true ORDER BY denom_name::numeric DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select payment list
	THEN
		OPEN icursor FOR
		SELECT PPD.payment_no, PL.ledger_ename, PPD.amount, PPD.narration
			FROM public.pos_payment_detail PPD
				 INNER JOIN public.acc_ledgers PL ON PL.ledger_code = PPD.payment_ledger
			WHERE PPD.session_id = isession_id AND PPD.status = true AND tran_type = 'Payments'
			ORDER BY PPD.payment_no ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--print sales refund bills
	THEN
		OPEN icursor FOR
		SELECT sale_refno, items_count, sr_amount, other_charge
			FROM public.sales_return
			WHERE acc_year = iacc_year AND session_id = isession_id AND status = true
			ORDER BY sr_date ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--print sales refund bill detail
	THEN
		OPEN icursor FOR
		SELECT SR.sale_refno, ITM.item_ename, SUM(SRD.item_qty) AS return_qty, SRD.net_amount
			FROM public.sale_return_details SRD
				 inner join public.sales_return SR ON SR.voucher_no = SRD.voucher_no
				 inner join public.item_master ITM ON ITM.item_id = SRD.item_id
			WHERE SR.acc_year = iacc_year AND SR.session_id = isession_id AND SR.status = true
			GROUP BY SRD.item_slno, SR.sale_refno, SRD.net_amount, ITM.item_ename, SR.sr_date
			ORDER BY SR.sr_date ASC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--print card detail
	THEN
		OPEN icursor FOR
		SELECT voucher_refno, card_no, (tender_amount-surcharge_amount) AS tender_amount, surcharge_amount
			FROM public.acc_tender_detail
			WHERE acc_year = iacc_year AND status = true AND session_id = isession_id AND tender_type = 3 AND voucher_code = 5
			ORDER BY voucher_no ASC;
		RETURN NEXT icursor;
	
	END IF;
END;
$BODY$;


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
	itmpcredit_detail character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml              XML;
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

DECLARE auditjson JSON;

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 32);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'Mon-dd'), '/') END),
					invoice_no_type INTO prefix, billnotype
				FROM sales_categories
				WHERE category_id = isale_category;
			
			SELECT COALESCE(max(sale_no),0)+1 INTO isale_no
				FROM sales
				WHERE acc_year = iacc_year AND company_id = icompany_id AND sale_category = isale_category AND
					  CASE WHEN billnotype = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN billnotype = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN billnotype = 'User Wise' THEN user_id = iuser_id ELSE sale_no > 0 END;

			ibill_refno = CONCAT(prefix, isale_no::text);
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM acc_voucher_header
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, dispatch_id
				INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, idispatch_id
				FROM sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			IF (tempstring = 'Mobile Order')
			THEN
				UPDATE web_order_detail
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

			UPDATE stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;						
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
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
		
		ixml = XMLPARSE(CONTENT iewb_detail);
		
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
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type, cust_address)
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
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address) RETURNING sale_id INTO saleid;
					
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
					iremarks, isale_cust_id, (xpath('//cust_name/text()', ixml))[1]::text,
					(xpath('//cust_addr1/text()', ixml))[1]::text, (xpath('//cust_addr2/text()', ixml))[1]::text,
					(xpath('//cust_addr3/text()', ixml))[1]::text, (xpath('//cust_loc/text()', ixml))[1]::text,
					((xpath('//cust_pin/text()', ixml))[1]::text)::integer, (xpath('//cust_stdcd/text()', ixml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', ixml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', ixml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', ixml))[1]::text, ((xpath('//subsupply_type/text()', ixml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', ixml))[1]::text,
					((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer, (xpath('//ewb_transid/text()', ixml))[1]::text,
					(xpath('//ewb_transnam/text()', ixml))[1]::text, ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', ixml))[1]::text, ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', ixml))[1]::text, ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', ixml))[1]::text, (xpath('//ship_addr1/text()', ixml))[1]::text,
					(xpath('//ship_addr2/text()', ixml))[1]::text, (xpath('//ship_addr3/text()', ixml))[1]::text,
					(xpath('//ship_loc/text()', ixml))[1]::text, ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', ixml))[1]::text, (xpath('//ship_gstin/text()', ixml))[1]::text,
					(xpath('//dispatch_trdnm/text()', ixml))[1]::text, (xpath('//dispatch_addr1/text()', ixml))[1]::text,
					(xpath('//dispatch_addr2/text()', ixml))[1]::text, (xpath('//dispatch_addr3/text()', ixml))[1]::text,
					(xpath('//dispatch_loc/text()', ixml))[1]::text, ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', ixml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', ixml))[1]::text, (xpath('//dispatch_stnam/text()', ixml))[1]::text,
				    (xpath('//cust_stnam/text()', ixml))[1]::text);
					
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
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name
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
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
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
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname,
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
		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING sale_date INTO isale_date;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		ibill_refno := (SELECT coalesce(max(sale_no)+1, 0) FROM sales WHERE sales_held = true);
		
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			VALUES (iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
					ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, false, iuser_id,
					icounter) RETURNING trans_id INTO ivoucher_no;
					
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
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
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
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
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by,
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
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
		DELETE FROM sale_details WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM sales WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM acc_voucher_header WHERE acc_year=iacc_year AND trans_id=ivoucher_no;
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
				tender_amt = itender_amt, refund_amt = irefund_amt, sales_valid = true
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

