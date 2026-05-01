CREATE SCHEMA app_utils;

DROP FUNCTION public.fuser_sessions;
DROP FUNCTION public.fpos_sessions;
DROP FUNCTION public.fpos_payments;

ALTER TABLE public.acc_voucher_types
    ADD COLUMN sort_order integer;

--add printing tables
--add table printing_group_list
	CREATE TABLE public.printing_group_list
(
    pgrp_id integer NOT NULL,
    pgrp_name character varying COLLATE pg_catalog."default" NOT NULL,
    pgrp_style_id integer,
    pgrp_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_pgrp_list PRIMARY KEY (pgrp_id)
)

TABLESPACE pg_default;

ALTER TABLE public.printing_group_list
    OWNER to postgres;
-- Index: idx_pgrp_list

-- DROP INDEX public.idx_pgrp_list;

CREATE INDEX idx_pgrp_list
    ON public.printing_group_list USING btree
    (pgrp_id ASC NULLS LAST)
    TABLESPACE pg_default;
	
	--add table printing_group_style
	CREATE TABLE public.printing_group_style
(
    pstyl_id integer NOT NULL,
    pstyl_group_id integer NOT NULL,
    pstyl_name character varying COLLATE pg_catalog."default" NOT NULL,
    pstyl_size character varying COLLATE pg_catalog."default" NOT NULL,
    pstyl_method character varying COLLATE pg_catalog."default" NOT NULL,
    pstyl_media character varying COLLATE pg_catalog."default" NOT NULL,
    pstyl_xml character varying COLLATE pg_catalog."default",
    pstyl_machine character varying COLLATE pg_catalog."default",
    pstyl_sql character varying COLLATE pg_catalog."default" NOT NULL,
    pstyl_preview boolean NOT NULL,
    pstyl_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    pstyl_default boolean DEFAULT false,
    CONSTRAINT pkey_style_id PRIMARY KEY (pstyl_id),
    CONSTRAINT fkey_pgrp_id FOREIGN KEY (pstyl_group_id)
        REFERENCES public.printing_group_list (pgrp_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.printing_group_style
    OWNER to postgres;
-- Index: idx_fkey_pgrp_id

-- DROP INDEX public.idx_fkey_pgrp_id;

CREATE INDEX idx_fkey_pgrp_id
    ON public.printing_group_style USING btree
    (pstyl_group_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_pkey_style_id

-- DROP INDEX public.idx_pkey_style_id;

CREATE INDEX idx_pkey_style_id
    ON public.printing_group_style USING btree
    (pstyl_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add table printing_style_sql
	CREATE TABLE public.printing_style_sql
(
    pssql_id integer NOT NULL,
    pssql_style_id integer NOT NULL,
    pssql_slno integer NOT NULL,
    pssql_sql character varying COLLATE pg_catalog."default" NOT NULL,
    pssql_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT printing_style_sql_pkey PRIMARY KEY (pssql_id),
    CONSTRAINT fkey_psgrp_id FOREIGN KEY (pssql_style_id)
        REFERENCES public.printing_group_style (pstyl_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.printing_style_sql
    OWNER to postgres;
-- Index: idx_fkey_psgrp_id

-- DROP INDEX public.idx_fkey_psgrp_id;

CREATE INDEX idx_fkey_psgrp_id
    ON public.printing_style_sql USING btree
    (pssql_style_id ASC NULLS LAST)
    TABLESPACE pg_default;

	--insert table rows printing_group_list
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (1, $$Collection Detail$$, 0, true);
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (2, $$Session Settlement$$, 0, true);	
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (3, $$Collection Approval Receipt$$, 0, true);
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (4, $$Session Approval Receipt$$, 0, true);	
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status)
	VALUES (5, $$Salesman Collection$$, 0, true);
		
	--add function app_utils.fx_printing_master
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
	IF (iflag = 1)	--insert
	THEN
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
		SELECT pstyl_id, pstyl_name, pstyl_default
			FROM public.printing_group_style
			WHERE pstyl_group_id = ipstyl_id 
			ORDER BY pstyl_name;
		RETURN icursor;

	END IF;
END;
$BODY$;

DELETE FROM public.grid_columns WHERE grid_id IN (778, 777, 776, 775, 774, 752, 772, 771, 695);
DELETE FROM public.grid_details WHERE grid_id IN (778, 777, 776, 775, 774, 752, 772, 771, 695);

--drop and add grids 778
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (778, $$CASHIER MGMNT - INVOICE RETURNS$$, null, $$SELECT
	SR.company_id,
	SR.voucher_no,
	case when SR.sales_voucherno = 0 then 'without bill' else to_char(SR.sale_date, 'dd/MM/yy') end as sales_date,
	SR.sr_date,
	SR.return_refno,
	SR.adjustment_type,
	SR.sr_amount,
	0 AS unadjust_amt,
	CUST.cust_ename,
	SR.items_count,
	USR.user_name,
	SR.counter
FROM
	public.sales_return SR
	INNER JOIN public.customers CUST ON CUST.cust_id = SR.sr_cust_id
	INNER JOIN public.users_list USR ON USR.user_id = SR.user_id
WHERE
	SR.acc_year = 'iacc_year'
	AND SR.session_id = isess_id
	AND SR.status = true
	AND case
			when 'ipay_type' = 'CASH' then SR.adjustment_type = 'Return Cash'
			when 'ipay_type' = 'CREDIT' then SR.adjustment_type != 'Return Cash'
			when 'ipay_type' = 'WOBILL' then SR.sales_voucherno = 0
			else SR.status = true
		end
ORDER BY
	SR.sr_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 777
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (777, $$CASHIER MGMNT - CASH PAYOUTS$$, null, $$SELECT
	pay.spay_pay_id, pay.spay_pay_date, pay.spay_pay_type, pay.spay_pay_amt, pay.spay_pay_notes, pay.created_by, pay.spay_counter
FROM
	public.pos_sess_pays pay
WHERE
	pay.spay_branch_id = ibranch_id
	AND pay.spay_sess_id = isess_id
	AND ('ipay_type' = '' OR pay.spay_pay_type = 'ipay_type')
ORDER BY
	pay.spay_pay_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 776
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (776, $$POS SESS TRANSACTIONS$$, null, $$WITH aggregated_tender AS (
    SELECT
        TNDR.atd_vchr_no,
		STRING_AGG(TM.tender_name || ' : ' || TNDR.atd_total_amt::decimal(15,2), E'\n') AS tndr_result,
		STRING_AGG(TNDR.atd_tndr_type || ':' || TNDR.atd_total_amt::decimal(15,2), ', ') AS tndr_type_result,
		ARRAY_AGG(TNDR.atd_tndr_type) AS tndr_array_agg,
		ARRAY_AGG(TNDR.atd_tndr_id) AS id_array_agg
    FROM
        public.acc_sess_tenders TNDR
		INNER JOIN public.tender_master TM ON TM.tender_id = TNDR.atd_tndr_id
	WHERE
		TNDR.atd_branch_id = ibranch_id
		AND TNDR.atd_tenant_id = itenant_id
		AND TNDR.atd_acc_year = 'iacc_year'
		AND TNDR.atd_sess_id = isess_id
    GROUP BY
        TNDR.atd_vchr_no
)

SELECT
	SAL.voucher_no,
	SAL.company_id,
	SAL.bill_refno,
	SAL.bill_amt,
	TNDR.tndr_result,
	USR.user_name,
	SAL.counter,
	SAL.sale_date,
	coalesce(SAL.cust_name, CUST.cust_ename),
	SAL.print_count[1],
	TNDR.tndr_type_result
FROM 
	public.sales SAL
	INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
	INNER JOIN public.users_list USR ON USR.user_id = SAL.user_id
	INNER JOIN aggregated_tender TNDR ON TNDR.atd_vchr_no = SAL.voucher_no
WHERE
	SAL.acc_year = 'iacc_year'
	AND SAL.status = true
	AND SAL.session_id = isess_id
	AND case when itndr_id != 0 then itndr_id = any(TNDR.id_array_agg)
			 when ipay_type = -1 then array_length(TNDR.tndr_array_agg, 1) > 1
			 when ipay_type != 0 then ipay_type = any(TNDR.tndr_array_agg)
			 else SAL.status = true
		end
ORDER BY 
	SAL.sale_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 775
	INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (775, $$POS SESS PAYS$$, null, $$SELECT
	pay.spay_pay_id, to_char(pay.spay_pay_date, 'hh:mi AM'), pay.spay_pay_type, pay.spay_pay_amt, pay.spay_pay_notes, usr.user_name
FROM
	public.pos_sess_pays pay
	inner join public.users_list usr on usr.user_id = pay.spay_user_id
WHERE
	pay.spay_branch_id = ibranch_id
	AND pay.spay_tenant_id = itenant_id
	AND pay.spay_sess_id = isess_id
	AND pay.spay_status = true
ORDER BY
	pay.spay_pay_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 774
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (774, $$Sales Return Approval Pendings (New)$$, null, $$SELECT SR.company_id, SR.voucher_no, SR.sr_date, SR.return_refno, CUST.cust_ename, CUST.cust_eadd2, SR.sr_amount, SR.adjustment_type, USR.user_name
	FROM public.sales_return SR
		 INNER JOIN public.customers CUST ON CUST.cust_id = SR.sr_cust_id
		 INNER JOIN public.users_list USR ON USR.user_id = SR.user_id
	WHERE SR.status = true AND SR.return_apprvd = false
	ORDER BY SR.sr_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 752
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (752, $$Collection Detail$$, null, $$SELECT
	CD.colln_det_no,
	CASE WHEN CD.status = true THEN 'Not Synced' ELSE 'Synced' END,
	CD.colln_date,
	CUST.cust_ename,
	CUST.cust_eadd2,
	CD.receipt_amount,
	CD.payment_mode,
	LGR.ledger_ename
FROM
	public.line_colln_detail CD
	INNER JOIN public.customers CUST ON CUST.cust_id = CD.customer_id
	INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = CD.opp_ledger
WHERE
	CD.colln_no IN (icolln_no)
ORDER BY
	CD.colln_date,
	CD.status = true;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);	

--drop and add grids 772
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (772, $$Collection Abstract$$, null, $$SELECT
    string_agg(LC.colln_no::text, ',') AS colln_numbers,
	CASE
		WHEN LC.colln_apvd = true THEN 'Approved'
		WHEN LC.colln_reconciled = false AND LC.colln_apvd = false AND LC.colln_cancelled = false THEN 'Pending'
		WHEN LC.colln_apvd = false AND LC.colln_reconciled = true THEN 'Cash Received'		
		WHEN LC.colln_cancelled = true THEN 'Canceled'
	END AS status_text,
    (
        SELECT array_to_string(array_agg(EMP.emp_name), ',')
        FROM public.employee_master EMP
        WHERE EMP.emp_id = ANY(LC.colln_emp)
    ) AS salesman,
	UE.user_name AS prepared_by,
    SUM(LC.colln_amt) AS total_colln_amt,
    LC.colln_date::date,
    SUM(LC.colln_count) AS total_colln_count,
    SUM(LC.colln_cash) AS total_colln_cash,
    SUM(LC.colln_cheque) AS total_colln_cheque,
    SUM(LC.colln_bank) AS total_colln_bank,
    SUM(LC.colln_exp) AS total_colln_exp,
    SUM(-LC.colln_short_discr) AS total_discr,
    SUM(LC.colln_cash - COALESCE(LC.colln_exp, 0) - COALESCE(LC.colln_short_discr, 0)) AS net_cash
FROM
    public.line_colln LC
    INNER JOIN public.users_list UE ON UE.user_id = LC.colln_user
WHERE
	('istatus' = 'Pending' AND LC.colln_apvd = false AND LC.colln_cancelled = false AND ('icolln_type' = '' OR LC.colln_type = 'icolln_type')) OR 
	LC.colln_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND ('icolln_type' = '' OR LC.colln_type = 'icolln_type')
	AND (iuser_id = 0 OR LC.colln_user = iuser_id)
	AND ('istatus' = 'All'
		 OR CASE WHEN 'istatus' = 'Canceled' THEN LC.colln_cancelled = true
		 		 WHEN 'istatus' = 'Approved' THEN LC.colln_apvd = true
				 WHEN 'istatus' = 'Cash Received' THEN LC.colln_reconciled = true AND LC.colln_apvd = false				 
				 WHEN 'istatus' = 'Active' THEN LC.colln_status = true AND LC.colln_cancelled = false AND LC.colln_apvd = false AND LC.colln_reconciled = false
			END)
GROUP BY
    UE.user_name,
	LC.colln_emp,
	LC.colln_date::date, 
    LC.colln_counter,
	LC.colln_type,
	LC.colln_apvd,
	LC.colln_cancelled,
	LC.colln_reconciled,
	LC.colln_status
ORDER BY    		
	CASE 
		WHEN LC.colln_cancelled = true THEN 1
		WHEN LC.colln_reconciled = false AND LC.colln_apvd = false THEN 2
		WHEN LC.colln_apvd = false AND LC.colln_reconciled = true THEN 3
		WHEN LC.colln_apvd = true THEN 4
		ELSE 5
	END,
		LC.colln_date::date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

--drop and add grids 771
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (771, $$Approvals - LHS$$, null, $$SELECT
	1 AS unique_no,
	'Counter Cash',
	COUNT(SESS.*) AS sess_count,
	SUM(SESS.sess_op_cash) + SUM(TNDR.tender_amt) + SUM(coalesce(SPAY.pay_total,0)) AS cash_total
FROM
	public.pos_sess_logs SESS
	LEFT JOIN LATERAL (
		SELECT SUM(CASE WHEN TNDR.atd_tndr_type = 1 THEN TNDR.atd_total_amt ELSE 0 END) AS tender_amt
			FROM public.acc_sess_tenders TNDR
				WHERE TNDR.atd_branch_id = SESS.sess_branch_id
						AND TNDR.atd_tenant_id = SESS.sess_tenant_id
						AND TNDR.atd_sess_id = SESS.sess_id
	) TNDR ON TRUE
	LEFT JOIN LATERAL (
		SELECT SUM(PAY.spay_pay_amt) AS pay_total
			FROM public.pos_sess_pays PAY
				WHERE PAY.spay_sess_id = SESS.sess_id
						AND PAY.spay_branch_id = SESS.sess_branch_id
						AND PAY.spay_tenant_id = SESS.sess_tenant_id
	) SPAY ON TRUE
WHERE
	SESS.sess_status = true
	
UNION ALL

SELECT
	0 AS unique_no,
	CONCAT(colln_type, ' Collection') AS colln_type,
	COUNT(*) AS colln_count,
	SUM(colln_amt) AS colln_amt
FROM
	public.line_colln
WHERE
	colln_apvd = false OR colln_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND (iuser_id = 0 OR colln_user = iuser_id)
GROUP BY
	colln_type

UNION ALL

SELECT
	2 AS unique_no,
	'Sales Return',
    COUNT(*) AS session_count,
    SUM(0) AS session_total
FROM
	public.sales_return
WHERE
	status = true AND return_apprvd = false;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (695, $$Till Session Management$$, null, $$WITH TENDER_SUM AS (
	SELECT
		SESS.sess_branch_id,
		SESS.sess_tenant_id,
		SESS.sess_id,
		SUM(CASE WHEN TNDR.atd_tndr_type = 1 THEN TNDR.atd_total_amt ELSE 0 END) AS cash_total,
		SUM(CASE WHEN TNDR.atd_vchr_code = 5 THEN TNDR.atd_total_amt ELSE 0 END) AS sales_total,
		COUNT(DISTINCT TNDR.atd_vchr_no) FILTER (WHERE TNDR.atd_vchr_code = 5) AS sale_bills
	FROM
		public.pos_sess_logs SESS
		INNER JOIN public.acc_sess_tenders TNDR
			ON TNDR.atd_branch_id = SESS.sess_branch_id
			AND TNDR.atd_tenant_id = SESS.sess_tenant_id
			AND TNDR.atd_sess_id = SESS.sess_id			
	WHERE
		SESS.sess_appvd = false OR SESS.sess_start_date::date BETWEEN 'ifrom_date' AND 'ito_date'
		AND (iuser_id = 0 OR SESS.sess_user_id = iuser_id)
		AND TNDR.atd_sess_id != 0
		AND TNDR.atd_status = true
	GROUP BY
		SESS.sess_branch_id,
		SESS.sess_tenant_id,
		SESS.sess_id
),
PAY_SUM AS (
	SELECT
		SESS.sess_branch_id,
		SESS.sess_tenant_id,
		SESS.sess_id,
		SUM(SPAY.spay_pay_amt) AS pay_amt
	FROM
		public.pos_sess_logs SESS
		INNER JOIN public.pos_sess_pays SPAY
			ON SPAY.spay_sess_id = SESS.sess_id
			AND spay_branch_id = SESS.sess_branch_id
			AND spay_tenant_id = SESS.sess_tenant_id
	WHERE
		SESS.sess_appvd = false OR SESS.sess_start_date::date BETWEEN 'ifrom_date' AND 'ito_date'
		AND (iuser_id = 0 OR SESS.sess_user_id = iuser_id)
		AND SPAY.spay_status = true
	GROUP BY
		SESS.sess_branch_id,
		SESS.sess_tenant_id,
		SESS.sess_id
)

SELECT
	PS.sess_branch_id,
	PS.sess_tenant_id,
	PS.sess_id,
	CASE WHEN PS.sess_appvd THEN 'Approved'
		 WHEN PS.sess_reconciled THEN 'Cash Received'
		 WHEN PS.sess_status = false THEN 'Closed'
		 WHEN PS.sess_status = true THEN 'Active'
	 END AS status_text,
	PS.sess_sr_no,
	USR.user_name,
	PS.sess_counter,
	PS.sess_start_date,
	PS.sess_end_date,
	TNDR.sales_total,
	TNDR.sale_bills,
	PS.sess_op_cash,
	TNDR.cash_total,
	PAY.pay_amt,
	(PS.sess_op_cash + coalesce(TNDR.cash_total, 0) + coalesce(PAY.pay_amt, 0)) AS expected,
	PS.sess_cl_cash,
	PS.sess_cash_diff,
	PS.sess_other_diff,
	PS.sess_print_count
FROM
	public.pos_sess_logs PS
	INNER JOIN public.users_list USR ON USR.user_id = PS.sess_user_id
	LEFT JOIN TENDER_SUM TNDR
		ON TNDR.sess_branch_id = PS.sess_branch_id
		AND TNDR.sess_tenant_id = PS.sess_tenant_id
		AND TNDR.sess_id = PS.sess_id
	LEFT JOIN PAY_SUM PAY
		ON PAY.sess_branch_id = PS.sess_branch_id
		AND PAY.sess_tenant_id = PS.sess_tenant_id
		AND PAY.sess_id = PS.sess_id
WHERE
	('istatus' = 'Pending' AND PS.sess_appvd = false) OR 
	PS.sess_start_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	AND (iuser_id = 0 OR PS.sess_user_id = iuser_id)
	AND ('istatus' = 'All'
		 OR CASE WHEN 'istatus' = 'Approved' THEN PS.sess_appvd = true
				 WHEN 'istatus' = 'Cash Received' THEN PS.sess_reconciled = true AND PS.sess_appvd = false
				 WHEN 'istatus' = 'Closed' THEN PS.sess_status = false AND PS.sess_appvd = false AND PS.sess_reconciled = false
				 WHEN 'istatus' = 'Active' THEN PS.sess_status = true AND PS.sess_appvd = false AND PS.sess_reconciled = false
			END)
	AND (ionly_diff = false OR (PS.sess_cash_diff != 0 OR PS.sess_other_diff != 0))	
ORDER BY		
	CASE 
        WHEN PS.sess_status = true THEN 1
        WHEN PS.sess_status = false AND PS.sess_reconciled = false AND PS.sess_appvd = false THEN 2
        WHEN PS.sess_reconciled = true AND PS.sess_appvd = false THEN 3
        WHEN PS.sess_appvd = true THEN 4
		ELSE 5
    END,
	PS.sess_start_date;$$, $$QtRPT$$, $$print_xml$$, -1, $$Ascending$$, true, null);	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	0,	$$Text$$,	$$Branch#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	1,	$$Text$$,	$$Tenant#$$,	6.96,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	2,	$$Text$$,	$$Session#$$,	6.04,	$$Center$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	3,	$$Text$$,	$$Status$$,	6.77,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	4,	$$Text$$,	$$No$$,	3.96,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	5,	$$Text$$,	$$User$$,	7.15,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	6,	$$Text$$,	$$Counter$$,	8.14,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	7,	$$DateTime$$,	$$Start$$,	10.65,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	8,	$$DateTime$$,	$$End$$,	10.58,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	9,	$$NumericTS$$,	$$Total Sales$$,	7.00,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	10,	$$Number$$,	$$Bills Count$$,	6.24,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	11,	$$NumericTS$$,	$$Opn.Cash$$,	8.46,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	12,	$$NumericTS$$,	$$Recd Cash$$,	4.91,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	13,	$$NumericTS$$,	$$Payouts$$,	9.97,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	14,	$$NumericTS$$,	$$Expected$$,	9.97,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	15,	$$NumericTS$$,	$$Counted$$,	9.97,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	16,	$$NumericTS$$,	$$Diff$$,	6.16,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	17,	$$NumericTS$$,	$$Other.Diff$$,	8.37,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	695,	18,	$$Number$$,	$$Prints$$,	2.89,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	0,	$$Text$$,	$$#$$,	8.88,	$$Center$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	1,	$$Text$$,	$$Status$$,	8.88,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	2,	$$DateTime$$,	$$Time$$,	15.29,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	3,	$$Text$$,	$$Customer$$,	19.36,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	4,	$$Text$$,	$$Place$$,	15.08,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	5,	$$NumericTS$$,	$$Amount$$,	10.48,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	6,	$$Text$$,	$$Mode$$,	11.55,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	7,	$$Text$$,	$$Colln Account$$,	15.72,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	771,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	771,	1,	$$Text$$,	$$Transaction$$,	44.69,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	771,	2,	$$Text$$,	$$Count$$,	26.82,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	771,	3,	$$NumericDecimal$$,	$$Total$$,	23.46,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	0,	$$Text$$,	$$#$$,	3.32,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	1,	$$Text$$,	$$Status$$,	10.05,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	2,	$$Text$$,	$$Salesman$$,	9.63,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	3,	$$Text$$,	$$User$$,	7.81,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	4,	$$NumericTS$$,	$$Collection$$,	9.20,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	5,	$$DateTime$$,	$$Date$$,	14.54,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	6,	$$Number$$,	$$Count$$,	4.92,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	7,	$$NumericTS$$,	$$Cash$$,	8.23,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	8,	$$NumericTS$$,	$$Cheque$$,	7.38,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	9,	$$NumericTS$$,	$$Bank$$,	7.91,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	10,	$$NumericTS$$,	$$Expense$$,	6.74,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	11,	$$NumericTS$$,	$$Short$$,	6.20,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	772,	12,	$$NumericTS$$,	$$Net Cash$$,	6.52,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	2,	$$DateTime$$,	$$Date$$,	16.578,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	3,	$$Text$$,	$$#Return No$$,	10.053,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	4,	$$Text$$,	$$Customer$$,	21.818,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	5,	$$Text$$,	$$Place$$,	13.904,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	6,	$$NumericTS$$,	$$Amount$$,	13.369,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	7,	$$Text$$,	$$Type$$,	15.187,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	774,	8,	$$Text$$,	$$By$$,	7.166,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	1,	$$Text$$,	$$Time$$,	14.667,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	2,	$$Text$$,	$$Type$$,	14.667,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	3,	$$NumericTS$$,	$$Amount$$,	20.571,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	4,	$$Text$$,	$$Notes$$,	34.095,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	775,	5,	$$Text$$,	$$Login$$,	12.190,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	2,	$$Text$$,	$$Bill No$$,	11.513,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	3,	$$NumericTS$$,	$$Amount$$,	9.978,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	4,	$$Text$$,	$$Mode$$,	15.899,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	5,	$$Text$$,	$$User$$,	9.978,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	6,	$$Text$$,	$$Counter$$,	8.882,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	7,	$$DateTime$$,	$$Date$$,	15.241,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	8,	$$Text$$,	$$Customer$$,	22.917,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	9,	$$Text$$,	$$Print$$,	4.496,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	776,	10,	$$Text$$,	$$Type wise amount$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	1,	$$DateTime$$,	$$Date$$,	17.692,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	2,	$$Text$$,	$$Type$$,	10.000,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	3,	$$NumericTS$$,	$$Amount$$,	10.000,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	4,	$$Text$$,	$$Notes$$,	35.275,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	5,	$$Text$$,	$$User$$,	14.066,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	777,	6,	$$Text$$,	$$Counter$$,	10.989,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	2,	$$Text$$,	$$Sold On$$,	8.57,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	3,	$$DateTime$$,	$$Return Date$$,	15.93,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	4,	$$Text$$,	$$Return No$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	5,	$$Text$$,	$$Type$$,	11.65,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	6,	$$NumericTS$$,	$$Amount$$,	10.00,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	7,	$$NumericTS$$,	$$UnAdjusted$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	8,	$$Text$$,	$$Customer$$,	21.21,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	9,	$$Text$$,	$$Items$$,	6.59,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	10,	$$Text$$,	$$User$$,	8.13,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	778,	11,	$$Text$$,	$$Counter$$,	5.93,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	
--add pos tables
	--add table pos_sess_logs
	CREATE TABLE public.pos_sess_logs
(
    sess_id bigserial NOT NULL,
    sess_tenant_id integer NOT NULL,
    sess_branch_id integer NOT NULL,
    sess_comp_id integer NOT NULL,
    sess_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    sess_user_id integer NOT NULL,
    sess_counter character varying(15) COLLATE pg_catalog."default" NOT NULL,
    sess_date timestamp without time zone NOT NULL,
    sess_sr_no integer NOT NULL,
    sess_start_date timestamp without time zone NOT NULL,
    sess_end_date timestamp without time zone,
    sess_duration timestamp without time zone,
    sess_op_cash numeric(15,4) DEFAULT 0,
    sess_cl_cash numeric(15,4) DEFAULT 0,
    sess_cash_diff numeric(15,4) DEFAULT 0,
    sess_other_diff numeric(15,4) DEFAULT 0,
    sess_print_count integer NOT NULL DEFAULT 0,
    sess_cash_rxdby character varying COLLATE pg_catalog."default",
    sess_notes character varying COLLATE pg_catalog."default",
    sess_status boolean DEFAULT true,
    sess_appvd boolean DEFAULT false,
    sess_reconciled boolean DEFAULT false,
    sess_log_rec character varying COLLATE pg_catalog."default",
    sess_rec_flag character(1) COLLATE pg_catalog."default" DEFAULT 'Y'::bpchar,
    sess_created_on timestamp without time zone,
    sess_created_by character varying(15) COLLATE pg_catalog."default",
    sess_modified_on timestamp without time zone,
    sess_modified_by character varying(15) COLLATE pg_catalog."default",
    CONSTRAINT pkey_sess_log PRIMARY KEY (sess_branch_id, sess_tenant_id, sess_id),
    CONSTRAINT fkey_sess_user FOREIGN KEY (sess_user_id)
        REFERENCES public.users_list (user_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.pos_sess_logs
    OWNER to postgres;
-- Index: idx_brtntsess_log

-- DROP INDEX public.idx_brtntsess_log;

CREATE INDEX idx_brtntsess_log
    ON public.pos_sess_logs USING btree
    (sess_branch_id ASC NULLS LAST, sess_tenant_id ASC NULLS LAST, sess_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_sess_user

-- DROP INDEX public.idx_fkey_sess_user;

CREATE INDEX idx_fkey_sess_user
    ON public.pos_sess_logs USING btree
    (sess_user_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add table pos_sess_pays
	CREATE TABLE public.pos_sess_pays
(
    spay_pay_id bigserial NOT NULL,
    spay_branch_id integer NOT NULL,
    spay_tenant_id integer NOT NULL,
    spay_sess_id bigint NOT NULL,
    spay_pay_date timestamp without time zone NOT NULL,
    spay_pay_no integer NOT NULL,
    spay_exp_type character varying COLLATE pg_catalog."default" NOT NULL,
    spay_pay_type character varying COLLATE pg_catalog."default" NOT NULL,
    spay_pay_amt numeric(15,4) NOT NULL,
    spay_pay_notes character varying COLLATE pg_catalog."default",
    spay_user_id integer NOT NULL,
    spay_counter character varying COLLATE pg_catalog."default" NOT NULL,
    spay_status boolean NOT NULL,
    spay_appvd boolean NOT NULL,
    created_by character varying COLLATE pg_catalog."default",
    created_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    CONSTRAINT pkey_spay PRIMARY KEY (spay_pay_id, spay_branch_id, spay_tenant_id),
    CONSTRAINT fkey_spay_sess_id FOREIGN KEY (spay_sess_id, spay_tenant_id, spay_branch_id)
        REFERENCES public.pos_sess_logs (sess_id, sess_tenant_id, sess_branch_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.pos_sess_pays
    OWNER to postgres;
-- Index: idx_fkey_spay_sess_id

-- DROP INDEX public.idx_fkey_spay_sess_id;

CREATE INDEX idx_fkey_spay_sess_id
    ON public.pos_sess_pays USING btree
    (spay_branch_id ASC NULLS LAST, spay_tenant_id ASC NULLS LAST, spay_sess_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add table pos_sess_discr
	CREATE TABLE public.pos_sess_discr
(
    psd_sr_id bigserial NOT NULL,
    psd_sr_no integer,
    psd_sess_id bigint NOT NULL,
    psd_tenant_id integer NOT NULL,
    psd_branch_id integer NOT NULL,
    psd_tender_type integer NOT NULL,
    psd_tender_id integer,
    psd_open_amt numeric(15,4) DEFAULT 0,
    psd_colln_count numeric(15,4) DEFAULT 0,
    psd_colln_amt numeric(15,4) DEFAULT 0,
    psd_count_amt numeric(15,4) DEFAULT 0,
    psd_diff_amt numeric(15,4) DEFAULT 0,
    psd_diff_notes character varying COLLATE pg_catalog."default",
    psd_dicr_status boolean NOT NULL,
    psd_dicr_recon boolean,
    psd_apvd_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying(15) COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying(15) COLLATE pg_catalog."default",
    CONSTRAINT pkey_sess_discr PRIMARY KEY (psd_sr_id, psd_branch_id, psd_tenant_id),
    CONSTRAINT fkey_sdiscr_sess FOREIGN KEY (psd_sess_id, psd_branch_id, psd_tenant_id)
        REFERENCES public.pos_sess_logs (sess_id, sess_branch_id, sess_tenant_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.pos_sess_discr
    OWNER to postgres;
-- Index: idx_fkey_sdiscr_sess_id

-- DROP INDEX public.idx_fkey_sdiscr_sess_id;

CREATE INDEX idx_fkey_sdiscr_sess_id
    ON public.pos_sess_discr USING btree
    (psd_branch_id ASC NULLS LAST, psd_tenant_id ASC NULLS LAST, psd_sess_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add table pos_sess_denom
	CREATE TABLE public.pos_sess_denom
(
    sdn_denom_id bigserial NOT NULL,
    sdn_branch_id integer NOT NULL,
    sdn_tenant_id integer NOT NULL,
    sdn_sess_id bigint NOT NULL,
    sdn_sess_no bigint,
    sdn_pay_mode character varying COLLATE pg_catalog."default",
    sdn_denom character varying COLLATE pg_catalog."default",
    sdn_sr_no integer,
    sdn_count numeric(15,4),
    sdn_amount numeric(15,4),
    sdn_status boolean DEFAULT true,
    created_on timestamp without time zone,
    created_by character varying(15) COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying(15) COLLATE pg_catalog."default",
    CONSTRAINT pkey_sess_denom PRIMARY KEY (sdn_denom_id, sdn_branch_id, sdn_tenant_id),
    CONSTRAINT fkey_denom_sess_id FOREIGN KEY (sdn_branch_id, sdn_sess_id, sdn_tenant_id)
        REFERENCES public.pos_sess_logs (sess_branch_id, sess_id, sess_tenant_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.pos_sess_denom
    OWNER to postgres;
-- Index: idx_fkey_denom_sess_id

-- DROP INDEX public.idx_fkey_denom_sess_id;

CREATE INDEX idx_fkey_denom_sess_id
    ON public.pos_sess_denom USING btree
    (sdn_branch_id ASC NULLS LAST, sdn_tenant_id ASC NULLS LAST, sdn_sess_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add function app_utils.fx_pos_payments
	CREATE OR REPLACE FUNCTION app_utils.fx_pos_payments(
	iflag integer,
	ispay_pay_id bigint DEFAULT NULL::bigint,
	ispay_branch_id integer DEFAULT NULL::integer,
	ispay_tenant_id integer DEFAULT NULL::integer,
	ispay_sess_id bigint DEFAULT NULL::bigint,
	ispay_pay_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ispay_pay_no integer DEFAULT NULL::integer,
	ispay_exp_type character varying DEFAULT NULL::character varying,
	ispay_pay_type character varying DEFAULT NULL::character varying,
	ispay_pay_amt numeric DEFAULT NULL::numeric,
	ispay_pay_notes character varying DEFAULT NULL::character varying,
	ispay_user_id integer DEFAULT NULL::integer,
	ispay_counter character varying DEFAULT NULL::character varying,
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
		IF NOT EXISTS (SELECT 1 
					   		FROM public.pos_sess_pays
					   		WHERE spay_branch_id = ispay_branch_id
					   				AND spay_tenant_id = ispay_tenant_id
					   				AND spay_sess_id = ispay_sess_id
					   				AND spay_pay_id = ispay_pay_id)
		THEN
			SELECT COALESCE(max(spay_pay_no),0)+1 INTO ispay_pay_no
				FROM public.pos_sess_pays
				WHERE spay_branch_id = ispay_branch_id
						AND spay_tenant_id = ispay_tenant_id
						AND spay_sess_id = ispay_sess_id;
				
			INSERT INTO public.pos_sess_pays(
				spay_pay_id, spay_branch_id, spay_tenant_id, spay_sess_id, spay_pay_date, spay_pay_no, spay_pay_type,
				spay_exp_type, spay_pay_amt, spay_pay_notes, spay_user_id, spay_counter, spay_status, spay_appvd, created_by, created_on)
				VALUES (default, ispay_branch_id, ispay_tenant_id, ispay_sess_id, ispay_pay_date, ispay_pay_no,
						ispay_pay_type, ispay_exp_type, ispay_pay_amt, ispay_pay_notes, ispay_user_id, ispay_counter, true, false, iuser_name, NOW())
						RETURNING spay_pay_id INTO ispay_pay_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT ispay_pay_id AS payment_no;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT *
			FROM public.pos_sess_pays
			WHERE spay_branch_id = ibranch_id
					AND spay_tenant_id = ispay_tenant_id
					AND spay_sess_id = ispay_sess_id
					AND spay_pay_id = ispay_pay_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.pos_sess_pays
			SET spay_status = false
			WHERE spay_branch_id = ispay_branch_id
					AND spay_tenant_id = ispay_tenant_id
					AND spay_sess_id = ispay_sess_id
					AND spay_pay_id = ispay_pay_id;
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
				
	END IF;
END;
$BODY$;

	--add function app_utils.fx_pos_session
CREATE OR REPLACE FUNCTION app_utils.fx_pos_session(
	iflag integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icomp_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	isess_id integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	isess_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iop_cash numeric DEFAULT NULL::numeric,
	icash_diff numeric DEFAULT NULL::numeric,
	itotal_diff numeric DEFAULT NULL::numeric,
	icounter character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying,
	inotes character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying,
	itender_xml character varying DEFAULT NULL::character varying,
	isess_appvd boolean DEFAULT NULL::boolean,
	icash_rxdby character varying DEFAULT NULL::character varying,
	ilog_rec character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE isess_sr_no INT;
DECLARE tempXML   XML;

BEGIN
	IF (iflag = 1) --new session
	THEN
		isess_sr_no := (select coalesce(max(sess_sr_no),0)+1 from public.pos_sess_logs where sess_date::date = isess_date::date);
	
		INSERT INTO public.pos_sess_logs(
			sess_id, sess_tenant_id, sess_branch_id, sess_comp_id, sess_acc_year, sess_user_id, sess_counter,
			sess_date, sess_sr_no, sess_start_date, sess_op_cash, sess_status, sess_appvd, sess_reconciled, sess_log_rec,
			sess_rec_flag, sess_created_on, sess_created_by)
			VALUES (default, itenant_id, ibranch_id, icomp_id, iacc_year, iuser_id, icounter,
					isess_date, isess_sr_no, isess_date, iop_cash, true, false, false,
					concat('created on ', to_char(NOW(), 'dd/MM/yy hh:mi AM'), ' By ', iuser_name, ' @ ', icounter),
					'Y', NOW(), iuser_name) RETURNING sess_id INTO isess_id;
		
		OPEN icursor FOR 
		SELECT isess_id AS sess_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	-- select session detail
	THEN
		OPEN icursor FOR
		SELECT PS.sess_sr_no,
				USR.user_name,
				PS.sess_counter,
				PS.sess_start_date,
				PS.sess_end_date,
				PS.sess_print_count,
				PS.sess_op_cash,
				PS.sess_status, PS.sess_reconciled, PS.sess_appvd, PS.sess_cash_rxdby, PS.sess_notes,
			   CASE WHEN PS.sess_appvd THEN 'Session Approved'
			   	    WHEN PS.sess_reconciled THEN 'Cash Not Counted'
					WHEN PS.sess_status = false THEN 'Session Closed'
					WHEN PS.sess_status = true THEN 'Active Session'
				END AS status_text
			FROM public.pos_sess_logs PS
				 INNER JOIN public.users_list USR ON USR.user_id = PS.sess_user_id
			WHERE PS.sess_branch_id = ibranch_id
				  AND PS.sess_tenant_id = itenant_id
				  AND PS.sess_id = isess_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select tenders & discr
	THEN
		OPEN icursor FOR
		SELECT 
    		ATD.atd_tndr_type,
    		TT.type_description,
    		SUM(ATD.atd_total_amt) AS atd_total_amt,
    		PSD.psd_count_amt,
    		PSD.psd_diff_amt,
    		PSD.psd_diff_notes,
    		PSD.psd_dicr_recon,
    		PSD.psd_apvd_status
		FROM
    		public.acc_sess_tenders AS ATD
			INNER JOIN public.tender_types AS TT ON TT.type_id = ATD.atd_tndr_type
			LEFT JOIN public.pos_sess_discr AS PSD
				ON PSD.psd_tender_type = ATD.atd_tndr_type
    			AND PSD.psd_branch_id = ibranch_id
    			AND PSD.psd_tenant_id = itenant_id
    			AND PSD.psd_sess_id = isess_id
		WHERE
    		ATD.atd_branch_id = ibranch_id
    		AND ATD.atd_tenant_id = itenant_id
    		AND ATD.atd_sess_id = isess_id
		GROUP BY 
    		ATD.atd_tndr_type,
    		TT.type_description,
    		PSD.psd_count_amt,
    		PSD.psd_diff_amt,
    		PSD.psd_diff_notes,
    		PSD.psd_dicr_recon,
    		PSD.psd_apvd_status
		ORDER BY 
    		ATD.atd_tndr_type;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select denom
	THEN
		OPEN icursor FOR
		SELECT sdn_denom, sdn_count, sdn_amount
			FROM public.pos_sess_denom
			WHERE sdn_branch_id = ibranch_id
				  AND sdn_tenant_id = itenant_id
				  AND sdn_sess_id = isess_id
				  AND sdn_pay_mode = 'Cash'
				  AND sdn_status = true
			ORDER BY sdn_sr_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--close session
	THEN
		UPDATE public.pos_sess_logs
			SET sess_end_date = coalesce(sess_end_date, isess_date),
				sess_cl_cash = iop_cash,
				sess_cash_diff = icash_diff,
				sess_other_diff = itotal_diff,
				sess_status = false,
				sess_appvd = isess_appvd,
				sess_log_rec = concat(sess_log_rec, E'\n', ilog_rec),
				sess_cash_rxdby = icash_rxdby,
				sess_notes = inotes,
				sess_modified_on = NOW(),
				sess_modified_by = iuser_name
			WHERE sess_id = isess_id
				 AND sess_tenant_id = itenant_id
				 AND sess_branch_id = ibranch_id;
				 
		DELETE FROM public.pos_sess_denom WHERE sdn_branch_id = ibranch_id AND sdn_tenant_id = itenant_id AND sdn_sess_id = isess_id;
		DELETE FROM public.pos_sess_discr WHERE psd_branch_id = ibranch_id AND psd_tenant_id = itenant_id AND psd_sess_id = isess_id;
		
		FOREACH tempXML in array xpath('//DenomList', XMLPARSE(CONTENT idenom_xml))
		LOOP
			INSERT INTO public.pos_sess_denom(
				sdn_denom_id, sdn_branch_id, sdn_tenant_id, sdn_sess_id, sdn_sess_no, sdn_pay_mode, sdn_denom, sdn_sr_no, sdn_count, sdn_amount, sdn_status, created_on, created_by)
				VALUES (default, ibranch_id, itenant_id, isess_id, null, 'Cash',
						((xpath('//denom/text()', tempXML))[1]::text)::numeric,
						((xpath('//sr_no/text()', tempXML))[1]::text)::numeric,
						((xpath('//count/text()', tempXML))[1]::text)::numeric,
						((xpath('//amount/text()', tempXML))[1]::text)::numeric,
						true, NOW(), iuser_name);
		END LOOP;
		
		FOREACH tempXML in array xpath('//TenderList', XMLPARSE(CONTENT itender_xml))
		LOOP
			INSERT INTO public.pos_sess_discr(
				psd_sr_id, psd_sess_id, psd_tenant_id, psd_branch_id, psd_tender_type, psd_tender_id,
				psd_open_amt, psd_colln_count, psd_colln_amt, psd_count_amt, psd_diff_amt, psd_diff_notes,
				psd_dicr_status, psd_apvd_status, created_on, created_by)
				VALUES (default, isess_id, itenant_id, ibranch_id,
						((xpath('//tender_type/text()', tempXML))[1]::text)::int,
						((xpath('//tender_id/text()', tempXML))[1]::text)::int,
						((xpath('//open_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_count/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//count_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//diff_amt/text()', tempXML))[1]::text)::numeric,
						(xpath('//diff_notes/text()', tempXML))[1]::text,
						true, ((xpath('//apvd_status/text()', tempXML))[1]::text)::bool, NOW(), iuser_name);
		END LOOP; 
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--info about session
	THEN
		OPEN icursor FOR
		SELECT elem AS sess_log
			FROM (
    			SELECT unnest(string_to_array(sess_log_rec, E'\n')) AS elem, 
           			generate_series(1, array_length(string_to_array(sess_log_rec, E'\n'), 1)) AS idx
    			FROM public.pos_sess_logs
    			WHERE sess_id = isess_id
					  AND sess_branch_id = ibranch_id
					  AND sess_tenant_id = itenant_id
			) subquery;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cash receive (or) not counted
	THEN
		UPDATE public.pos_sess_logs
			SET sess_reconciled = true, 
				sess_cash_rxdby = iuser_name,
				sess_notes = idenom_xml,
				sess_log_rec = concat(sess_log_rec, E'\n', inotes)
			WHERE sess_id = isess_id
				AND sess_branch_id = ibranch_id
				AND sess_tenant_id = itenant_id;
				 
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--update print count
	THEN
		UPDATE public.pos_sess_logs
			SET sess_print_count = sess_print_count + 1
			WHERE sess_id = isess_id
				AND sess_branch_id = ibranch_id
				AND sess_tenant_id = itenant_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

--acc sess tenders table
CREATE TABLE public.acc_sess_tenders
(
    atd_det_id bigserial NOT NULL,
    atd_comp_id integer NOT NULL,
    atd_branch_id integer NOT NULL,
    atd_tenant_id integer NOT NULL,
    atd_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    atd_sess_id bigint NOT NULL,
    atd_vchr_code integer NOT NULL,
    atd_vchr_no bigint NOT NULL,
    atd_vchr_date date NOT NULL,
    atd_vchr_refno character varying COLLATE pg_catalog."default" NOT NULL,
    atd_vchr_ledger bigint NOT NULL,
    atd_tndr_type integer NOT NULL,
    atd_tndr_id integer NOT NULL,
    atd_tndr_ledger bigint NOT NULL,
    atd_tndr_amt numeric(15,4) NOT NULL,
    atd_schrg_perc numeric(15,4),
    atd_schrg_amt numeric(15,4),
    atd_total_amt numeric(15,4) NOT NULL,
    atd_refund_amt numeric(15,4),
    atd_card_bank character varying COLLATE pg_catalog."default",
    atd_card_no character varying COLLATE pg_catalog."default",
    atd_card_expiry date,
    atd_card_refno character varying COLLATE pg_catalog."default",
    atd_chq_bank character varying COLLATE pg_catalog."default",
    atd_chq_no character varying COLLATE pg_catalog."default",
    atd_chq_date date,
    atd_chq_print character varying COLLATE pg_catalog."default",
    atd_chq_apay boolean,
    atd_user_id integer NOT NULL,
    atd_counter character varying COLLATE pg_catalog."default",
    atd_status boolean NOT NULL DEFAULT true,
    atd_appvd boolean NOT NULL DEFAULT false,
    atd_notes character varying COLLATE pg_catalog."default",
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_atd_id PRIMARY KEY (atd_det_id, atd_acc_year, atd_branch_id, atd_tenant_id),
    CONSTRAINT fkey_tndr_type FOREIGN KEY (atd_tndr_id)
        REFERENCES public.tender_master (tender_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkey_tndr_vch_type FOREIGN KEY (atd_vchr_code)
        REFERENCES public.acc_voucher_types (voucher_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
) PARTITION BY LIST (atd_acc_year) ;

ALTER TABLE public.acc_sess_tenders
    OWNER to postgres;
-- Index: idx_atd_tndr_sess

-- DROP INDEX public.idx_atd_tndr_sess;

CREATE INDEX idx_atd_tndr_sess
    ON public.acc_sess_tenders USING btree
    (atd_branch_id ASC NULLS LAST, atd_tenant_id ASC NULLS LAST, atd_sess_id ASC NULLS LAST);
-- Index: idx_fkey_tndr_type

-- DROP INDEX public.idx_fkey_tndr_type;

CREATE INDEX idx_fkey_tndr_type
    ON public.acc_sess_tenders USING btree
    (atd_tndr_id ASC NULLS LAST);
-- Index: idx_fkey_tndr_vch_type

-- DROP INDEX public.idx_fkey_tndr_vch_type;

CREATE INDEX idx_fkey_tndr_vch_type
    ON public.acc_sess_tenders USING btree
    (atd_vchr_code ASC NULLS LAST);

-- Partitions SQL

CREATE TABLE public.acc_sess_tenders_2022_2023 PARTITION OF public.acc_sess_tenders
    FOR VALUES IN ('2022-2023');

CREATE TABLE public.acc_sess_tenders_2023_2024 PARTITION OF public.acc_sess_tenders
    FOR VALUES IN ('2023-2024');

CREATE TABLE public.acc_sess_tenders_2024_2025 PARTITION OF public.acc_sess_tenders
    FOR VALUES IN ('2024-2025');

--add menu own consumption
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style, sort_order)
	VALUES (47, $$Own Use$$, $$Own Consumption$$, null, null, $$N$$, null, null);
	
	--add table own_consumption
	CREATE TABLE public.own_consumption
(
    cons_branch_id integer NOT NULL,
    cons_company_id integer NOT NULL,
    cons_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    cons_voucher_no bigint NOT NULL,
    cons_ref_id bigserial NOT NULL,
    cons_ref_date timestamp without time zone NOT NULL,
    cons_ref_no character varying COLLATE pg_catalog."default" NOT NULL,
    cons_ledger_code integer NOT NULL,
    cons_items_count integer,
    cons_bags_count numeric,
    cons_gross_amt numeric(15,4),
    cons_tax_amt numeric(15,4),
    cons_cess_amt numeric(15,4),
    cons_item_amt numeric(15,4),
    cons_user_name character varying COLLATE pg_catalog."default",
    cons_counter character varying COLLATE pg_catalog."default",
    cons_session_id bigint,
    cons_status boolean NOT NULL,
    cons_remarks character varying COLLATE pg_catalog."default",
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_own_cons PRIMARY KEY (cons_branch_id, cons_company_id, cons_acc_year, cons_voucher_no)
)

TABLESPACE pg_default;

ALTER TABLE public.own_consumption
    OWNER to postgres;
-- Index: idx_pkey_own_cons

-- DROP INDEX public.idx_pkey_own_cons;

CREATE INDEX idx_pkey_own_cons
    ON public.own_consumption USING btree
    (cons_branch_id ASC NULLS LAST, cons_company_id ASC NULLS LAST, cons_acc_year COLLATE pg_catalog."default" ASC NULLS LAST, cons_voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
	
	--add table own_cons_detail
	CREATE TABLE public.own_cons_detail
(
    cdtl_branch_id integer NOT NULL,
    cdtl_comp_id integer NOT NULL,
    cdtl_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    cdtl_voucher_no bigint NOT NULL,
    cdtl_ref_id bigint NOT NULL,
    cdtl_ref_no character varying COLLATE pg_catalog."default" NOT NULL,
    cdtl_ref_date timestamp without time zone NOT NULL,
    cdtl_det_id bigserial NOT NULL,
    cdtl_emp_code bigint,
    cdtl_ledger_code bigint NOT NULL,
    cdtl_item_slno integer NOT NULL,
    cdtl_item_eancode character varying COLLATE pg_catalog."default",
    cdtl_item_id integer NOT NULL,
    cdtl_unit_id integer NOT NULL,
    cdtl_godown_id integer NOT NULL,
    cdtl_item_qty numeric(15,4) NOT NULL,
    cdtl_cost_wot numeric(15,4),
    cdtl_cost_price numeric(15,4),
    cdtl_curr_stock numeric(15,4),
    cdtl_batch_count integer,
    cdtl_batch_no character varying COLLATE pg_catalog."default",
    cdtl_serial_no character varying COLLATE pg_catalog."default",
    cdtl_batch_date date,
    cdtl_expiry_date date,
    cdtl_tax_code integer,
    cdtl_tax_perc numeric(15,4),
    cdtl_tax_amt numeric(15,4),
    cdtl_cgst_perc numeric(15,4),
    cdtl_cgst_amt numeric(15,4),
    cdtl_sgst_perc numeric(15,4),
    cdtl_sgst_amt numeric(15,4),
    cdtl_igst_perc numeric(15,4),
    cdtl_igst_amt numeric(15,4),
    cdtl_cess_perc numeric(15,4),
    cdtl_cess_unit numeric(15,4),
    cdtl_cess_amt numeric(15,4),
    cdtl_acess_perc numeric(15,4),
    cdtl_acess_unit numeric(15,4),
    cdtl_acess_amt numeric(15,4),
    cdtl_total_wot numeric(15,4),
    cdtl_net_amount numeric(15,4),
    cdtl_max_price numeric(15,4),
    cdtl_remarks character varying COLLATE pg_catalog."default",
    cdtl_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_cons_detail_item FOREIGN KEY (cdtl_unit_id, cdtl_item_id)
        REFERENCES public.item_unit_rates (unit_id, item_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.own_cons_detail
    OWNER to postgres;
-- Index: idx_cons_detail

-- DROP INDEX public.idx_cons_detail;

CREATE INDEX idx_cons_detail
    ON public.own_cons_detail USING btree
    (cdtl_branch_id ASC NULLS LAST, cdtl_comp_id ASC NULLS LAST, cdtl_acc_year COLLATE pg_catalog."default" ASC NULLS LAST, cdtl_voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_cons_detail_item

-- DROP INDEX public.idx_fkey_cons_detail_item;

CREATE INDEX idx_fkey_cons_detail_item
    ON public.own_cons_detail USING btree
    (cdtl_item_id ASC NULLS LAST, cdtl_unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
	
	--add table own_cons_bill_detail
	CREATE TABLE public.own_cons_bill_detail
(
    cbdtl_branch_id integer NOT NULL,
    cbdtl_comp_id integer NOT NULL,
    cbdtl_acc_year character(9) COLLATE pg_catalog."default" NOT NULL,
    cbdtl_voucher_no bigint NOT NULL,
    cbdtl_ref_id bigint NOT NULL,
    cbdtl_ref_no character varying COLLATE pg_catalog."default" NOT NULL,
    cbdtl_ref_date timestamp without time zone NOT NULL,
    cbdtl_det_id bigserial NOT NULL,
    cbdtl_emp_code bigint,
    cbdtl_ledger_code bigint NOT NULL,
    cbdtl_item_slno integer NOT NULL,
    cbdtl_item_eancode character varying COLLATE pg_catalog."default",
    cbdtl_item_id integer NOT NULL,
    cbdtl_unit_id integer NOT NULL,
    cbdtl_godown_id integer NOT NULL,
    cbdtl_item_qty numeric(15,4) NOT NULL,
    cbdtl_cost_wot numeric(15,4),
    cbdtl_cost_price numeric(15,4),
    cbdtl_curr_stock numeric(15,4),
    cbdtl_batch_count integer,
    cbdtl_batch_no character varying COLLATE pg_catalog."default",
    cbdtl_serial_no character varying COLLATE pg_catalog."default",
    cbdtl_batch_date date,
    cbdtl_expiry_date date,
    cbdtl_tax_code integer,
    cbdtl_tax_perc numeric(15,4),
    cbdtl_tax_amt numeric(15,4),
    cbdtl_cgst_perc numeric(15,4),
    cbdtl_cgst_amt numeric(15,4),
    cbdtl_sgst_perc numeric(15,4),
    cbdtl_sgst_amt numeric(15,4),
    cbdtl_igst_perc numeric(15,4),
    cbdtl_igst_amt numeric(15,4),
    cbdtl_cess_perc numeric(15,4),
    cbdtl_cess_unit numeric(15,4),
    cbdtl_cess_amt numeric(15,4),
    cbdtl_acess_perc numeric(15,4),
    cbdtl_acess_unit numeric(15,4),
    cbdtl_acess_amt numeric(15,4),
    cbdtl_total_wot numeric(15,4),
    cbdtl_net_amount numeric(15,4),
    cbdtl_max_price numeric(15,4),
    cbdtl_item_weight numeric(15,4),
    cbdtl_remarks character varying COLLATE pg_catalog."default",
    cbdtl_status boolean NOT NULL,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT fkey_cons_bdetail_item FOREIGN KEY (cbdtl_unit_id, cbdtl_item_id)
        REFERENCES public.item_unit_rates (unit_id, item_id) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.own_cons_bill_detail
    OWNER to postgres;
-- Index: idx_cons_bill_detail

-- DROP INDEX public.idx_cons_bill_detail;

CREATE INDEX idx_cons_bill_detail
    ON public.own_cons_bill_detail USING btree
    (cbdtl_branch_id ASC NULLS LAST, cbdtl_comp_id ASC NULLS LAST, cbdtl_acc_year COLLATE pg_catalog."default" ASC NULLS LAST, cbdtl_voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_fkey_cons_bdetail_item

-- DROP INDEX public.idx_fkey_cons_bdetail_item;

CREATE INDEX idx_fkey_cons_bdetail_item
    ON public.own_cons_bill_detail USING btree
    (cbdtl_item_id ASC NULLS LAST, cbdtl_unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
	--add function fx_own_consumption
CREATE OR REPLACE FUNCTION public.fx_own_consumption(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icons_ref_id bigint DEFAULT NULL::bigint,
	icons_ref_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icons_ref_no character varying DEFAULT NULL::character varying,
	icons_ledger_code integer DEFAULT NULL::integer,
	icons_items_count integer DEFAULT NULL::integer,
	icons_bags_count numeric DEFAULT NULL::numeric,
	icons_gross_amt numeric DEFAULT NULL::numeric,
	icons_tax_amt numeric DEFAULT NULL::numeric,
	icons_cess_amt numeric DEFAULT NULL::numeric,
	icons_item_amt numeric DEFAULT NULL::numeric,
	iuser_name character varying DEFAULT NULL::character varying,
	icounter character varying DEFAULT NULL::character varying,
	isession_id bigint DEFAULT NULL::bigint,
	iuser_id integer DEFAULT NULL::integer,
	iremarks character varying DEFAULT NULL::character varying,
	iitem_xml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE v_vchno	 	BIGINT;
DECLARE ixml        XML;

DECLARE temprow     RECORD;
DECLARE v_stkarray  BIGINT[];
DECLARE v_qty 		NUMERIC DEFAULT 0;
DECLARE v_balqty  	NUMERIC DEFAULT 0;
DECLARE v_tot_wot  	NUMERIC DEFAULT 0;
DECLARE v_tot_price	NUMERIC DEFAULT 0;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.batch_config, UNIT.unit_weight, ITEM.item_tname, ITEM.item_ename,
			RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.max_price, UNIT.unit_desc, ITEM.allow_negative_stock,
			STK.stock, RATE.godown_id, STK.godown_name
		FROM
			public.item_master ITEM
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			LEFT JOIN LATERAL (
				SELECT
				 	SUM(STK.stock) AS stock, GDN.godown_id, GDN.godown_name
				FROM
				 	public.stocks STK
					INNER JOIN public.godowns GDN ON GDN.godown_id = STK.godown_id
				WHERE
					STK.branch_id = ibranch_id
					AND STK.company_id = icompany_id
					AND STK.acc_year = iacc_year
					AND STK.item_id = RATE.item_id
					AND STK.unit_id = RATE.unit_id
					AND STK.godown_id = RATE.godown_id
				GROUP BY
					GDN.godown_id, GDN.godown_name
			) STK ON true
		WHERE
			ITEM.item_id = ivoucher_no
			AND ITEM.service_item = false
			AND CASE
					WHEN icons_ref_id > 0 THEN RATE.unit_id = icons_ref_id
					ELSE RATE.unit_slno = 0
				END;
	RETURN NEXT icursor;

	ELSIF (iflag = 2) --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header
					  	WHERE branch_id = ibranch_id
					  		  AND acc_year = iacc_year
					  		  AND trans_id = ivoucher_no)
		THEN
			v_vchno = (SELECT COALESCE(max(voucher_slno), 0)+1
				   		FROM public.acc_voucher_header
				   		WHERE branch_id = ibranch_id
				   			  AND company_id = icompany_id
				   			  AND acc_year = iacc_year
				   			  AND voucher_code = 47
				  );
					   
			icons_ref_no = CONCAT((SELECT CONCAT(prefix_code, '/')
							  	FROM public.companys
							  	WHERE comp_id = icompany_id
								   		AND prefix_code != ''),
							 (SELECT voucher_short
							  	FROM public.acc_voucher_types
							  	WHERE voucher_id = 47),
							 '-', v_vchno
							);
							
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno,
				bill_date, bill_amount, bill_refno, ledger_code, voucher_status, sms, status, user_id, counter,
				session_id, branch_id)
				VALUES(icons_ref_date, iacc_year, icompany_id, 47, v_vchno, icons_ref_date, icons_ref_no, icons_ref_date,
					   icons_item_amt, icons_ref_no, 100140, true, false, true, iuser_id, icounter,
					   isession_id, ibranch_id)
						RETURNING trans_id INTO ivoucher_no;
						
			INSERT INTO public.own_consumption(
				cons_branch_id, cons_company_id, cons_acc_year, cons_voucher_no, cons_ref_id, cons_ref_date,
				cons_ref_no, cons_ledger_code, cons_items_count, cons_bags_count, cons_gross_amt, cons_tax_amt, cons_cess_amt,
				cons_item_amt, cons_user_name, cons_counter, cons_session_id, cons_status, cons_remarks,
				created_on, created_by)
				VALUES (ibranch_id, icompany_id, iacc_year, ivoucher_no, default, icons_ref_date,
						icons_ref_no, icons_ledger_code, icons_items_count, icons_bags_count, icons_gross_amt, icons_tax_amt, icons_cess_amt,
						icons_item_amt, iuser_name, icounter, isession_id, true, iremarks,
						NOW(), iuser_name) RETURNING cons_ref_id INTO icons_ref_id;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (select stock_id, sum(item_qty) AS qty
					  	from public.delivery
					  	where branch_id = ibranch_id
					  			AND company_id = icompany_id
					  			AND acc_year = iacc_year
					  			AND voucher_no = ivoucher_no
					  	group by stock_id) post
				WHERE
					stocks.branch_id = ibranch_id
					AND stocks.company_id = icompany_id
					AND stocks.acc_year = iacc_year
					AND stocks.stock_id = post.stock_id;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = icons_ref_date, bill_date = icons_ref_date, bill_amount = icons_item_amt,
					user_id = iuser_id, counter = icounter, status = true
				WHERE branch_id = ibranch_id
					  AND company_id = icompany_id
					  AND acc_year = iacc_year
					  AND trans_id = ivoucher_no;
					  
			UPDATE public.own_consumption
				SET cons_ref_date = icons_ref_date, cons_items_count = icons_items_count,
					cons_bags_count = icons_bags_count, cons_gross_amt = icons_gross_amt, cons_tax_amt = icons_tax_amt,
					cons_cess_amt = icons_cess_amt, cons_item_amt = icons_item_amt,
					cons_status = true, cons_remarks = iremarks, modified_on = NOW(), modified_by = iuser_name
				WHERE
					cons_branch_id = ibranch_id
					AND cons_company_id = icompany_id
					AND cons_acc_year = iacc_year
					AND cons_voucher_no = ivoucher_no;
								
			DELETE FROM public.delivery WHERE branch_id = ibranch_id AND company_id = icompany_id AND acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE branch_id = ibranch_id AND company_id = icompany_id AND acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.own_cons_detail WHERE cdtl_branch_id = ibranch_id AND cdtl_comp_id = icompany_id AND cdtl_acc_year = iacc_year AND cdtl_voucher_no = ivoucher_no;
			DELETE FROM public.own_cons_bill_detail WHERE cbdtl_branch_id = ibranch_id AND cbdtl_comp_id = icompany_id AND cbdtl_acc_year = iacc_year AND cbdtl_voucher_no = ivoucher_no;
		END IF;
				
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			v_qty = ((xpath('//item_qty/text()', ixml))[1]::text)::numeric;
			v_balqty = 0;
			v_tot_price = 0;
			v_tot_wot = 0;
			
			-- Fetch stock IDs, ordered by stock_date, for the given item
			SELECT CASE
						WHEN STOCK.stock_id = '' THEN ARRAY[max_stockid]
						ELSE string_to_array(STOCK.stock_id, ',')::int[]
					END
				INTO v_stkarray
				FROM (
					SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
							max(stock_id order by stock_date) AS max_stockid
						FROM public.stocks
						WHERE branch_id = ibranch_id
					  			AND company_id = icompany_id
					  			AND acc_year = iacc_year
					  			AND godown_id = ((xpath('//godown_id/text()', ixml))[1]::text)::integer
								AND item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer
							  	AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer
							   	AND CASE
										WHEN ((xpath('//bconfig/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric
										WHEN ((xpath('//bconfig/text()', ixml))[1]::text)::integer = 2 THEN batch_no = (xpath('//batch_no/text()', ixml))[1]::text
										ELSE unit_id > 0
									END
				) STOCK;
					
			IF v_stkarray IS NULL THEN
				INSERT INTO public.stocks
					(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code, godown_id, item_id,
					 unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd, branch_id)
					VALUES (ivoucher_no, iacc_year, icons_ref_date, icompany_id, icons_ref_no,
							(xpath('//item_eancode/text()', ixml))[1],
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							((xpath('//max_price/text()', ixml))[1]::text)::numeric, 
						    ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric, 0, ibranch_id)
							RETURNING ARRAY[stock_id] INTO v_stkarray;
			END IF;
				
			FOR temprow IN
        		SELECT *
					FROM public.stocks
					WHERE branch_id = ibranch_id
							AND company_id = icompany_id
							AND acc_year = iacc_year
							AND stock_id = ANY(v_stkarray)
					ORDER BY stock_date
    		LOOP
				IF (v_qty <= temprow.stock OR v_stkarray[array_length(v_stkarray, 1)] = temprow.stock_id)
				THEN
					v_balqty := v_qty;
					v_qty := 0;
				ELSE
					v_balqty := temprow.stock;
					v_qty := v_qty - temprow.stock;
				END IF;
				
				v_tot_price = v_tot_price + (v_balqty * temprow.cost_price);
				v_tot_wot = v_tot_wot + (v_balqty * temprow.pur_price_wot);
				
				INSERT INTO public.own_cons_detail(
					cdtl_branch_id, cdtl_comp_id, cdtl_acc_year, cdtl_voucher_no, cdtl_ref_id,
					cdtl_ref_no, cdtl_ref_date, cdtl_det_id, cdtl_emp_code, cdtl_ledger_code,
					cdtl_item_slno, cdtl_item_eancode, cdtl_item_id, cdtl_unit_id, cdtl_godown_id,
					cdtl_item_qty, cdtl_cost_wot, cdtl_cost_price, cdtl_curr_stock, cdtl_batch_count,
					cdtl_batch_no, cdtl_serial_no, cdtl_batch_date, cdtl_expiry_date, cdtl_total_wot,
					cdtl_net_amount, cdtl_max_price, cdtl_remarks, cdtl_status, created_on, created_by)
					VALUES (ibranch_id, icompany_id, iacc_year, ivoucher_no, icons_ref_id,
							icons_ref_no, icons_ref_date, default,
							((xpath('//emp_code/text()', ixml))[1]::text)::integer,
							((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
							((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							(xpath('//item_eancode/text()', ixml))[1]::text,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							v_balqty, --temprow.pur_price_wot, temprow.cost_price,
							((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//batch_count/text()', ixml))[1]::text)::integer,
							(xpath('//batch_no/text()', ixml))[1]::text,
							(xpath('//serial_no/text()', ixml))[1]::text,
							((xpath('//batch_date/text()', ixml))[1]::text)::date,
							((xpath('//expiry_date/text()', ixml))[1]::text)::date,
							((xpath('//tot_wot/text()', ixml))[1]::text)::numeric,
							((xpath('//tot_price/text()', ixml))[1]::text)::numeric,
							--(v_balqty * temprow.pur_price_wot)::decimal(15,2),
							--(v_balqty * temprow.cost_price)::decimal(15,2),
							((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							(xpath('//remarks/text()', ixml))[1]::text, true, NOW(), iuser_name);
								
				INSERT INTO public.delivery(
					voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno,
					bill_refno, stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price,
					pur_price_wot, batch_no, branch_id)
					VALUES (ivoucher_no, iacc_year, icons_ref_date, icons_ref_date, icompany_id, 47, icons_ref_no,
							icons_ref_no, temprow.stock_id, temprow.godown_id, temprow.item_id, temprow.unit_id,
							-v_balqty, temprow.cost_price, temprow.sales_pricea, temprow.pur_price_wot,
							temprow.batch_no, ibranch_id);
							
				UPDATE public.stocks
					SET stock = (stock - v_balqty)
					WHERE branch_id = ibranch_id
						AND company_id = icompany_id
						AND acc_year = iacc_year
						AND stock_id = temprow.stock_id;
						
			
			IF (v_qty = 0)
			THEN
				INSERT INTO public.own_cons_bill_detail(
					cbdtl_branch_id, cbdtl_comp_id, cbdtl_acc_year, cbdtl_voucher_no, cbdtl_ref_id, cbdtl_ref_no,
					cbdtl_ref_date, cbdtl_det_id, cbdtl_emp_code, cbdtl_ledger_code, cbdtl_item_slno,
					cbdtl_item_eancode, cbdtl_item_id, cbdtl_unit_id, cbdtl_godown_id, cbdtl_item_qty,
					cbdtl_cost_wot, cbdtl_cost_price, cbdtl_curr_stock, cbdtl_batch_count, cbdtl_batch_no,
					cbdtl_serial_no, cbdtl_batch_date, cbdtl_expiry_date, cbdtl_total_wot, cbdtl_net_amount,
					cbdtl_max_price, cbdtl_remarks, cbdtl_status, created_on, created_by)
					VALUES (ibranch_id, icompany_id, iacc_year, ivoucher_no, icons_ref_id,
							icons_ref_no, icons_ref_date, default,
							((xpath('//emp_code/text()', ixml))[1]::text)::integer,
							((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
							((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							(xpath('//item_eancode/text()', ixml))[1]::text,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_qty/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							--(v_tot_wot / ((xpath('//item_qty/text()', ixml))[1]::text)::numeric)::decimal(15, 2),
							--(v_tot_price / ((xpath('//item_qty/text()', ixml))[1]::text)::numeric)::decimal(15, 2),
							((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//batch_count/text()', ixml))[1]::text)::integer,
							(xpath('//batch_no/text()', ixml))[1]::text,
							(xpath('//serial_no/text()', ixml))[1]::text,
							((xpath('//batch_date/text()', ixml))[1]::text)::date,
							((xpath('//expiry_date/text()', ixml))[1]::text)::date,
							((xpath('//tot_wot/text()', ixml))[1]::text)::numeric,
							((xpath('//tot_price/text()', ixml))[1]::text)::numeric,
							--v_tot_wot,
							--v_tot_price,
							((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							(xpath('//remarks/text()', ixml))[1]::text, true, NOW(), iuser_name);
							
				v_tot_price := ((xpath('//tot_price/text()', ixml))[1]::text)::numeric;
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id, branch_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 47, icons_ref_date, icons_ref_no, icons_ref_date,
						    icons_ref_no, null, 'Dr', ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   		100019, v_tot_price, 'Y', 'Stock Consumed for own purpose', true, isession_id, ibranch_id);
							
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id, branch_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 47, icons_ref_date, icons_ref_no, icons_ref_date,
						    icons_ref_no, null, 'Cr', 100019, ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
							v_tot_price, 'Y', 'Stock Consumed for own purpose', true, isession_id, ibranch_id);
			END IF;
			EXIT WHEN v_qty = 0;
			
			END LOOP;				
		END LOOP;			
							
		--STOCK DATA VERIFICATION
		SELECT SUM(-item_qty) INTO icons_bags_count
			FROM public.delivery
			WHERE branch_id = ibranch_id
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND voucher_no = ivoucher_no;
				
		SELECT SUM(DTL.cbdtl_item_qty) INTO icons_gross_amt
			FROM public.own_cons_bill_detail DTL
			WHERE cbdtl_branch_id = ibranch_id
					AND cbdtl_comp_id = icompany_id
					AND cbdtl_acc_year = iacc_year
					AND cbdtl_voucher_no = ivoucher_no;
		
		IF (icons_bags_count != icons_gross_amt)
		THEN
			RAISE EXCEPTION  'Consumption Qty: %, Delivery Qty: %', icons_bags_count, icons_gross_amt;
			RETURN;
		END IF;
				
	OPEN icursor FOR
	SELECT icons_ref_no AS cons_ref_no, ivoucher_no AS voucher_no;
	RETURN NEXT icursor;

	ELSIF (iflag = 3)	--consumption detail
	THEN
		OPEN icursor FOR
		SELECT CON.*
			FROM public.own_consumption CON
			WHERE CON.cons_branch_id = ibranch_id
					AND CON.cons_company_id = icompany_id
					AND CON.cons_acc_year = iacc_year
					AND CON.cons_voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--consumption item detail
	THEN
		OPEN icursor FOR
		SELECT
			DET.*, ITEM.item_tname, ITEM.item_ename, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, GDN.godown_name, LGR.ledger_ename, EMP.emp_name
		FROM
			public.own_cons_bill_detail DET
			INNER JOIN public.item_master ITEM ON ITEM.item_id = DET.cbdtl_item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = DET.cbdtl_unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = DET.cbdtl_godown_id
			INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = DET.cbdtl_ledger_code
			LEFT JOIN public.employee_master EMP ON EMP.emp_id = DET.cbdtl_emp_code
		WHERE
			DET.cbdtl_branch_id = ibranch_id
			AND DET.cbdtl_comp_id = icompany_id
			AND DET.cbdtl_acc_year = iacc_year
			AND DET.cbdtl_voucher_no = ivoucher_no
		ORDER BY
			DET.cbdtl_item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (select stock_id, sum(item_qty) AS qty
					  	from public.delivery
					  	where branch_id = ibranch_id
					  			AND company_id = icompany_id
					  			AND acc_year = iacc_year
					  			AND voucher_no = ivoucher_no
					  	group by stock_id) post
			WHERE
				stocks.branch_id = ibranch_id
				AND stocks.company_id = icompany_id
				AND stocks.acc_year = iacc_year
				AND stocks.stock_id = post.stock_id;

		DELETE FROM public.delivery WHERE branch_id = ibranch_id AND company_id = icompany_id AND acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE branch_id = ibranch_id AND company_id = icompany_id AND acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.own_consumption SET cons_status = false WHERE cons_branch_id = ibranch_id AND cons_company_id = icompany_id AND cons_acc_year = iacc_year AND cons_voucher_no = ivoucher_no;
		UPDATE public.own_cons_detail SET cdtl_status = false WHERE cdtl_branch_id = ibranch_id AND cdtl_comp_id = icompany_id AND cdtl_acc_year = iacc_year AND cdtl_voucher_no = ivoucher_no;
		UPDATE public.own_cons_bill_detail SET cbdtl_status = false WHERE cbdtl_branch_id = ibranch_id AND cbdtl_comp_id = icompany_id AND cbdtl_acc_year = iacc_year AND cbdtl_voucher_no = ivoucher_no;
		UPDATE public.acc_voucher_header SET status = false WHERE branch_id = ibranch_id AND company_id = icompany_id AND acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)		--ledger detail
	THEN
		OPEN icursor FOR
		SELECT ledger_tname, ledger_ename
			FROM public.acc_ledgers
			WHERE ledger_code = icompany_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--alter function public.fline_receipt
ALTER TABLE public.line_colln
    ADD COLUMN colln_apvd boolean DEFAULT false;
ALTER TABLE public.line_colln
    ADD COLUMN colln_reconciled boolean DEFAULT false;
ALTER TABLE public.line_colln
    ADD COLUMN colln_cancelled boolean DEFAULT false;
ALTER TABLE public.line_colln
    ADD COLUMN colln_log character varying COLLATE pg_catalog."default";
ALTER TABLE public.line_colln
    ADD COLUMN colln_short_discr numeric(15,4) DEFAULT 0.00;
ALTER TABLE public.line_colln
    ADD COLUMN colln_rxd_by character varying COLLATE pg_catalog."default";     
    

--insert table 581, 582
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (581, $$OWN CONSUMPTION$$, true);
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (582, $$CASHIER MGMNT - PAYMENTS$$, true);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2049,	581,	0,	$$barcode$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	1,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2050,	581,	1,	$$Product$$,	23.08,	$$t$$,	$$t$$,	0,	$$t$$,	4,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2051,	581,	2,	$$Godown$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	4,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2052,	581,	3,	$$Stock$$,	5.01,	$$t$$,	$$f$$,	0,	$$f$$,	4,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2053,	581,	4,	$$Qty$$,	8.04,	$$t$$,	$$t$$,	0,	$$f$$,	6,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2054,	581,	5,	$$Pack$$,	5.53,	$$t$$,	$$f$$,	0,	$$f$$,	6,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2055,	581,	6,	$$Expense$$,	21.53,	$$t$$,	$$t$$,	0,	$$f$$,	7,	4);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2056,	581,	7,	$$Employee$$,	15.78,	$$t$$,	$$t$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2057,	581,	8,	$$M.R.P$$,	7.01,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2058,	581,	9,	$$Batch No$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2059,	581,	10,	$$Batch Date$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2060,	581,	11,	$$Serial No$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2061,	581,	12,	$$Expiry Date$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2062,	581,	13,	$$Remarks$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2063,	581,	14,	$$item_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2064,	581,	15,	$$unit_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2065,	581,	16,	$$godown_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2066,	581,	17,	$$exp_code$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2067,	581,	18,	$$bconfig$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2068,	581,	19,	$$weight$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2069,	581,	20,	$$negstk$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2070,	581,	21,	$$bcount$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2071,	581,	22,	$$emp_code$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2072,	581,	23,	$$cost_wot$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2073,	581,	24,	$$Pur.Price$$,	9.96,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2074,	581,	25,	$$tot_wot$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	7);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2075,	581,	26,	$$Total$$,	10.18,	$$t$$,	$$f$$,	0,	$$f$$,	0,	7);


INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2076,	582,	0,	$$#tender$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2077,	582,	1,	$$Mode$$,	16.70,	$$t$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2078,	582,	2,	$$Count$$,	4.67,	$$t$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2079,	582,	3,	$$Start$$,	7.95,	$$t$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2080,	582,	4,	$$Received$$,	10.14,	$$t$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2081,	582,	5,	$$Expected$$,	10.74,	$$t$$,	$$f$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2082,	582,	6,	$$Counted$$,	14.12,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2083,	582,	7,	$$Diff$$,	9.05,	$$t$$,	$$f$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2084,	582,	8,	$$Notes$$,	17.00,	$$t$$,	$$f$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2085,	582,	9,	$$Reconciled$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2086,	582,	10,	$$Approved$$,	9.24,	$$t$$,	$$f$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2087,	582,	11,	$$#type$$,	9.94,	$$f$$,	$$f$$,	0,	$$f$$,	0,	6);
	


--copy messages.xlsx

--drop menu 98, 155
delete from public.user_menus where menu_id in (98, 155);
delete from public.menu_master where menu_id in (98, 155);

--add menu 197, 198, 199, 200, 201
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (197, 4, $$Own Consumption$$, null, false, 2.1, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (198, 1, $$Session Control$$, null, false, 22, null, null, null, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (199, 198, $$Session Management$$, null, false, 1, null, null, null, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (200, 198, $$Session Tender Details$$, null, false, 2, null, null, null, null);
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (201, 198, $$Session Close $$, null, false, 3, null, null, null, null);
	
	
--add configs
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (101, $$Allow to Tender Excess Amount other than Cash$$, $$Yes$$);

--add credit sale tender type
INSERT INTO public.tender_types(
	type_id, type_description, status)
	VALUES (8, $$Credit$$, true);
	
--add credit sale tender master

--drop pos tables

--DROP FUNCTION public.fbillwise_receipt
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
				 INNER JOIN public.acc_groups ACCGROUP ON LGR.acc_group = any(string_to_array(ACCGROUP.sub_group_codes, ',')::int[])
			WHERE LGR.status = true AND LGR.active_status = true AND ACCGROUP.group_id = 12 AND LGR.company_id IN (0, icompany_id)
			ORDER BY LGR.ledger_ename;
		RETURN NEXT icursor;		
		
	END IF;
		
END;
$BODY$;

--DROP FUNCTION public.fline_receipt
DROP FUNCTION public.fline_receipt;
CREATE OR REPLACE FUNCTION public.fline_receipt(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	icolln_no bigint DEFAULT NULL::bigint,
	icolln_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icolln_beat integer DEFAULT NULL::integer,
	icolln_amt numeric DEFAULT NULL::numeric,
	icolln_emp character varying DEFAULT NULL::character varying,
	icolln_exp numeric DEFAULT NULL::numeric,
	icolln_cash numeric DEFAULT NULL::numeric,
	icolln_cheque numeric DEFAULT NULL::numeric,
	icolln_bank numeric DEFAULT NULL::numeric,
	icolln_user integer DEFAULT NULL::integer,
	icolln_counter character varying DEFAULT NULL::character varying,
	ifinpay_xml character varying DEFAULT NULL::character varying,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying,
	iexpense_xml character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	icolln_count integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor    REFCURSOR DEFAULT 'cursor';
DECLARE ixml       XML;
DECLARE temprow    RECORD;
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL;

BEGIN
	IF (iflag = 1) --auto adjust config
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 96;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--account detail
	THEN
		OPEN icursor FOR
		SELECT ALS.ledger_tname, ALS.ledger_ename, ALS.ledger_eadd2, ALS.ledger_tadd2, BAL.balance
			FROM public.acc_ledgers ALS
				 LEFT JOIN LATERAL (SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
								   		FROM public.acc_vouchers
								  		WHERE acc_year = iacc_year AND ledger_code = icolln_no AND CASE WHEN iregional = true THEN company_id > 0 ELSE company_id = icolln_beat END AND bill_date <= icolln_date) BAL ON TRUE
			WHERE ALS.ledger_code = icolln_no;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 4)	--insert
	THEN
		INSERT INTO public.line_colln(
			colln_date, colln_beat, colln_amt, colln_emp, colln_exp, colln_cash, colln_cheque, colln_bank, colln_user,
			colln_counter, colln_status, colln_type, colln_count, colln_exp_xml, colln_sync_date, colln_sync_user, colln_apvd)
			VALUES (icolln_date, icolln_beat, icolln_amt, string_to_array(icolln_emp,',')::int[], icolln_exp,
					icolln_cash, icolln_cheque, icolln_bank, icolln_user, icolln_counter, iregional, 'Manual',
					icolln_count, ifinpay_xml, CASE WHEN iregional = false THEN NOW() ELSE NULL END,
				    CASE WHEN iregional = false THEN icolln_user ELSE NULL END,
				   CASE WHEN iregional = false THEN true ELSE false END) RETURNING colln_no INTO icolln_no;
					
		FOREACH ixml in array xpath('//ledgerList', XMLPARSE(CONTENT ivoucher_xml)) 
		LOOP
			IF (iregional = false)
			THEN
				PERFORM fbillwise_receipt(iflag:=3, iregional:=true,
									  iacc_year:=iacc_year,
								  	  icompany_id:=((xpath('//company_id/text()', ixml))[1]::text)::integer,
								  	  ivoucher_date:=icolln_date,
								  	  ibill_date:=icolln_date,
								  	  iemployee_id:=icolln_emp,
								  	  iledger_code:=((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
								  	  ivoucher_amount:=((xpath('//receipt_amt/text()', ixml))[1]::text)::numeric,
								  	  iadvance_amount:=0,
								  	  ipayment_mode:=(xpath('//payment_mode/text()', ixml))[1]::text,
								  	  iopp_ledger_code:=((xpath('//opp_lgrcode/text()', ixml))[1]::text)::integer,
								  	  icheque_no:=(xpath('//cheque_no/text()', ixml))[1]::text,
								  	  icheque_date:=((xpath('//cheque_date/text()', ixml))[1]::text)::date,
								  	  iremarks:=(xpath('//remarks/text()', ixml))[1]::text,
								  	  invoice_xml:=CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', ixml)),' ')::text ||'</PaymentXML>'),
								 	  ivoucher_xml:=CONCAT('<VoucherXML>'|| array_to_string((xpath('//VoucherList', ixml)),' ')::text ||'</VoucherXML>'),
								  	  iuser_id:=icolln_user,
								  	  icounter:=icolln_counter,
								  	  itds_amount:=0.00);			
			END IF;
			
			INSERT INTO public.line_colln_detail(
				colln_no, colln_date, colln_emp, company_id, cust_rowno, customer_id, opp_ledger, receipt_amount, disc_amount, payment_mode, cheque_no, cheque_date, remarks, bill_detail, vch_detail, status)
				VALUES (icolln_no, icolln_date, string_to_array(icolln_emp,',')::int[], icompany_id,
						((xpath('//row_no/text()', ixml))[1]::text)::integer,
						((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//receipt_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//discount_amt/text()', ixml))[1]::text)::numeric,
						(xpath('//payment_mode/text()', ixml))[1]::text,
						(xpath('//cheque_no/text()', ixml))[1]::text,
						((xpath('//cheque_date/text()', ixml))[1]::text)::date,
						(xpath('//remarks/text()', ixml))[1]::text,
						CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', ixml)),' ')::text ||'</PaymentXML>'),
						CONCAT('<VoucherXML>'|| array_to_string((xpath('//VoucherList', ixml)),' ')::text ||'</VoucherXML>'), iregional);
		END LOOP;
		
		IF (icolln_exp > 0 AND iregional = false) THEN
			PERFORM public.ffinancial_entry(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, 
										ivoucher_code:=35, ivoucher_date:=icolln_date, 
										ivoucher_amount:=icolln_exp, iledger_code:=100164, 
										iopp_ledger_code:=100013, ivoucherxml:=ifinpay_xml,
										iuser_id:=icolln_user, icounter:=icolln_counter);
			CLOSE icursor;
		END IF;		
		
		FOREACH ixml in array xpath('//denomList', XMLPARSE(CONTENT idenom_xml)) 
		LOOP
			INSERT INTO public.line_colln_denom(
				colln_no, denom_name, denom_count, denom_amount, denom_status)
				VALUES (icolln_no, (xpath('//denom_name/text()', ixml))[1]::text,
						((xpath('//denom_count/text()', ixml))[1]::text)::numeric,
						((xpath('//denom_amt/text()', ixml))[1]::text)::numeric, iregional);
		END LOOP;
		
		FOREACH ixml in array xpath('//ExpenseList', XMLPARSE(CONTENT iexpense_xml))
		LOOP
			INSERT INTO public.line_colln_exp(
				colln_no, exp_lgrcod, exp_amount, exp_detail, exp_status)
				VALUES (icolln_no, ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//amount/text()', ixml))[1]::text)::numeric,
						(xpath('//remarks/text()', ixml))[1]::text, iregional);
		END LOOP;
		
		OPEN icursor FOR
		SELECT icolln_no AS colln_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--receipt approval
	THEN
		--rcddate = current_timestamp;
		rcddate := (SELECT current_timestamp FROM public.configs WHERE conf_id = 98 AND conf_value = 'Current Date');
		FOR temprow IN
			SELECT * FROM public.line_colln_detail WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND status = true
    	LOOP
			rcddate := coalesce(rcddate, temprow.colln_date);
			PERFORM public.fbillwise_receipt(iflag=>3,
								  iacc_year=>iacc_year,
								  icompany_id=>temprow.company_id,
								  ivoucher_date=>rcddate,
								  ibill_date=>rcddate,
								  iemployee_id=>array_to_string(temprow.colln_emp,','),
								  iledger_code=>temprow.customer_id,
								  ivoucher_amount=>temprow.receipt_amount,
								  ipayment_mode=>temprow.payment_mode,
								  iopp_ledger_code=>temprow.opp_ledger,
								  icheque_no=>temprow.cheque_no::text,
								  icheque_date=>temprow.cheque_date::date,
								  iremarks=>temprow.remarks::text,
								  invoice_xml=>temprow.bill_detail,
								  ivoucher_xml=>temprow.vch_detail,
								  iuser_id=>icolln_user,
								  icounter=>icolln_counter);
			CLOSE icursor;
		END LOOP;
		
		UPDATE public.line_colln
			SET colln_status = false,
				colln_sync_date = NOW(),
				colln_sync_user = icolln_user,
				colln_apvd = true,
				colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = ifinpay_xml,
				colln_log = concat(colln_log, E'\n', ivoucher_xml)
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		UPDATE public.line_colln_detail
			SET status = false
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		PERFORM public.fline_receipt(iflag:=8,
									 icolln_no:=icolln_no,
									 iacc_year:=iacc_year,
									 icompany_id:=icompany_id,
									 icolln_user:=icolln_user,
									 icolln_counter:=icolln_counter,
									 icolln_emp:=icolln_emp);
		CLOSE icursor;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 6)	--select collection detail nos
	THEN
		OPEN icursor FOR
		SELECT array_to_string(array_agg(colln_det_no),',') AS colln_no
			FROM public.line_colln_detail
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[])
				  AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cancel pending approvals
	THEN
		UPDATE public.line_colln
			SET colln_cancelled = true,
				colln_log = CONCAT(colln_log, E'\n', ifinpay_xml)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		--UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user, colln_remarks = 'Cancelled by user' WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_detail SET status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 8)	--approve financial payments
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_exp WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND exp_status = true
    	LOOP
			SELECT colln_exp, colln_exp_xml INTO icolln_exp, ifinpay_xml
				FROM public.line_colln
				WHERE colln_no = temprow.colln_no;
				
			PERFORM public.ffinancial_entry(iflag:=1,
											iacc_year:=iacc_year,
											icompany_id:=icompany_id, 
											ivoucher_code:=35,
											ivoucher_date:=rcddate, 
											ivoucher_amount:=icolln_exp,
											iledger_code:=100164, 
											iopp_ledger_code:=100013,
											ivoucherxml:=ifinpay_xml,
											iuser_id:=icolln_user,
											icounter:=icolln_counter);
			CLOSE icursor;
			
			UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = temprow.colln_no;
			UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = temprow.colln_no;
		END LOOP;
	
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select colln
	THEN
		OPEN icursor FOR
		SELECT
			COLUSR.user_name,
			SMAN.salesman_name,
			SUM(LC.colln_cash) AS colln_cash,
			SUM(LC.colln_cheque) AS colln_cheque,
			SUM(LC.colln_bank) AS colln_bank,
			SUM(LC.colln_amt) AS colln_amt,
			SUM(LC.colln_exp) AS colln_exp,
			SUM(LC.colln_count) AS colln_count,
			LC.colln_apvd,
			LC.colln_cancelled,
			LC.colln_reconciled,
			LC.colln_short_discr,
			LC.colln_rxd_by,
			CASE
				WHEN LC.colln_apvd THEN 'Approved'
				WHEN LC.colln_cancelled THEN 'Canceled'
				WHEN LC.colln_reconciled THEN 'Cash Received (Not Counted)'
				ELSE 'Waiting for Approval'
			END AS status_text
		FROM
			public.line_colln LC
			INNER JOIN public.users_list COLUSR ON COLUSR.user_id = LC.colln_user
			LEFT JOIN LATERAL (
				SELECT array_to_string(array_agg(EMP.emp_name), ',') AS salesman_name
        			FROM public.employee_master EMP
        			WHERE EMP.emp_id = ANY(LC.colln_emp)
    		) AS SMAN ON TRUE
		WHERE
			LC.colln_no = ANY(string_to_array(icolln_counter,',')::bigint[])
		GROUP BY
			COLUSR.user_name,
			SMAN.salesman_name,
			LC.colln_apvd,
			LC.colln_cancelled,
			LC.colln_reconciled,
			LC.colln_short_discr,
			LC.colln_rxd_by;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--only cash collected not counted
	THEN
		UPDATE public.line_colln
			SET colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = icolln_counter,
				colln_log = CONCAT(colln_log, E'\n', ifinpay_xml)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--approve line colln for validate & approval
	THEN
		UPDATE public.line_colln
			SET colln_apvd = case when colln_status = true then false else true end,
				colln_reconciled = true,
				colln_log = concat(colln_log, E'\n', ivoucher_xml)
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--select denom
	THEN
		OPEN icursor FOR
		SELECT denom_name, denom_count, denom_amount
			FROM public.line_colln_denom
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[])
			ORDER BY denom_name::numeric DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--select log
	THEN
		OPEN icursor FOR
		SELECT elem AS colln_log
			FROM (
    			SELECT unnest(string_to_array(colln_log, E'\n')) AS elem, 
           			generate_series(1, array_length(string_to_array(colln_log, E'\n'), 1)) AS idx
    			FROM public.line_colln
    			WHERE colln_no = icolln_no
			) subquery
			WHERE idx > 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--DROP FUNCTION public.fsales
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
		
	END IF;
END;
$BODY$;



--sales return function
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
				(SELECT icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 6,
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
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading, SAL.enable_unloading,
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

--user setting function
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
		SELECT USR.*, ULH.log_counter, PS.sess_id, PS.sess_start_date
			FROM public.users_list USR
				 LEFT JOIN LATERAL (
					 SELECT log_counter
					 	FROM public.login_history WHERE log_usernam = USR.user_name AND log_outdate is null LIMIT 1
					) ULH ON true
				 LEFT JOIN public.pos_sess_logs PS ON PS.sess_user_id = USR.user_id AND PS.sess_status = true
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
		SELECT COUNT(*) FROM public.price_levels WHERE level_status = true AND level_id < 5;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--price levels
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name, level_uname,
			   case when level_status = true then 'Y' else 'N' end AS level_status,
			   case when level_admin = true then 'Y' else 'N' end AS level_admin
		   FROM public.price_levels
		   ORDER BY level_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 20)	--update price levels
	THEN
		FOREACH ixml in array xpath('//LEVELDATA', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE public.price_levels
				SET level_name = (xpath('//level_name/text()', ixml))[1]::text,
					level_uname = (xpath('//level_uname/text()', ixml))[1]::text,
					level_status = CASE WHEN (xpath('//level_status/text()', ixml))[1]::text = 'Y' THEN true ELSE false END,
					level_admin = CASE WHEN (xpath('//level_admin/text()', ixml))[1]::text = 'Y' THEN true ELSE false END
				WHERE level_id = ((xpath('//level_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--conf value
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = iuser_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--update config value
	THEN
		UPDATE public.configs SET conf_value = iuser_name WHERE conf_id = iuser_id;
		OPEN icursor FOR
		SELECt 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

    
ALTER TABLE public.sales
    ADD COLUMN addl_disc1 numeric;
    
ALTER TABLE public.sales
    ADD COLUMN addl_disc2 numeric;
    
ALTER TABLE public.sale_details
    ADD COLUMN item_adis1_perc numeric;
    
ALTER TABLE public.sale_details
    ADD COLUMN item_adis1_amt numeric;
    
ALTER TABLE public.sale_details
    ADD COLUMN item_adis2_perc numeric;
    
ALTER TABLE public.sale_details
    ADD COLUMN item_adis2_amt numeric;                        
       
       
--add drop down 5071
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5071, $$ADMIN USERS LIST$$, $$SELECT
	user_id, user_name
FROM
	public.users_list
WHERE
	active_status = true AND user_type != 'User';$$, $$1$$, $$A$$, $$1$$, $$1$$, 6, false, 1);
	
	
UPDATE 	public.dropdown_list SET dropdown_sql = $$SELECT ledger_code, ledger_ename, ledger_short
	FROM public.acc_ledgers
	WHERE status=true AND active_status=true AND
		  CASE WHEN 'ipayment_to'='Expenses' THEN acc_group in (33)
		  	   WHEN 'ipayment_to'='Supplier Payment' THEN acc_group in (49)
			   WHEN 'Customer Receipt'='Customer Receipt' THEN acc_group = ANY(ARRAY(SELECT sub_group_codes FROM public.acc_groups WHERE group_id = 53)) END
	ORDER BY ledger_ename;$$ WHERE dropdown_id = 5055;
	
	
--fpos session
--pos payments
--line receipt function 
--queries
--drop & create DROP FUNCTION app_utils.fx_pos_payments


ALTER TABLE public.pos_sess_pays
    ADD COLUMN spay_exp_acc bigint;
    
    
    
DROP FUNCTION app_utils.fx_pos_payments;

CREATE OR REPLACE FUNCTION app_utils.fx_pos_payments(
	iflag integer,
	ispay_pay_id bigint DEFAULT NULL::bigint,
	ispay_branch_id integer DEFAULT NULL::integer,
	ispay_tenant_id integer DEFAULT NULL::integer,
	ispay_sess_id bigint DEFAULT NULL::bigint,
	ispay_pay_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ispay_pay_no integer DEFAULT NULL::integer,
	ispay_exp_type character varying DEFAULT NULL::character varying,
	ispay_pay_type character varying DEFAULT NULL::character varying,
	ispay_exp_acc bigint DEFAULT NULL::bigint,
	ispay_pay_amt numeric DEFAULT NULL::numeric,
	ispay_pay_notes character varying DEFAULT NULL::character varying,
	ispay_user_id integer DEFAULT NULL::integer,
	ispay_counter character varying DEFAULT NULL::character varying,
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
		IF NOT EXISTS (SELECT 1 
					   		FROM public.pos_sess_pays
					   		WHERE spay_branch_id = ispay_branch_id
					   				AND spay_tenant_id = ispay_tenant_id
					   				AND spay_sess_id = ispay_sess_id
					   				AND spay_pay_id = ispay_pay_id)
		THEN
			SELECT COALESCE(max(spay_pay_no),0)+1 INTO ispay_pay_no
				FROM public.pos_sess_pays
				WHERE spay_branch_id = ispay_branch_id
						AND spay_tenant_id = ispay_tenant_id
						AND spay_sess_id = ispay_sess_id;
				
			INSERT INTO public.pos_sess_pays(
				spay_pay_id, spay_branch_id, spay_tenant_id, spay_sess_id, spay_pay_date, spay_pay_no, spay_pay_type,
				spay_exp_type, spay_pay_amt, spay_pay_notes, spay_user_id, spay_counter, spay_status, spay_appvd, created_by, created_on, spay_exp_acc)
				VALUES (default, ispay_branch_id, ispay_tenant_id, ispay_sess_id, ispay_pay_date, ispay_pay_no,
						ispay_pay_type, ispay_exp_type, ispay_pay_amt, ispay_pay_notes, ispay_user_id, ispay_counter, true, false, iuser_name, NOW(), ispay_exp_acc)
						RETURNING spay_pay_id INTO ispay_pay_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT ispay_pay_id AS payment_no;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT SPAY.*
			FROM public.pos_sess_pays SPAY
			WHERE SPAY.spay_branch_id = ibranch_id
					AND SPAY.spay_tenant_id = ispay_tenant_id
					AND SPAY.spay_sess_id = ispay_sess_id
					AND SPAY.spay_pay_id = ispay_pay_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.pos_sess_pays
			SET spay_status = false
			WHERE spay_branch_id = ispay_branch_id
					AND spay_tenant_id = ispay_tenant_id
					AND spay_sess_id = ispay_sess_id
					AND spay_pay_id = ispay_pay_id;
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
				
	END IF;
END;
$BODY$;


DROP FUNCTION app_utils.fx_pos_session;

CREATE OR REPLACE FUNCTION app_utils.fx_pos_session(
	iflag integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icomp_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	isess_id integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	isess_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iop_cash numeric DEFAULT NULL::numeric,
	icash_diff numeric DEFAULT NULL::numeric,
	itotal_diff numeric DEFAULT NULL::numeric,
	icounter character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying,
	inotes character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying,
	itender_xml character varying DEFAULT NULL::character varying,
	isess_appvd boolean DEFAULT NULL::boolean,
	icash_rxdby character varying DEFAULT NULL::character varying,
	ilog_rec character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE isess_sr_no INT;
DECLARE tempXML   XML;

BEGIN
	IF (iflag = 1) --new session
	THEN
		isess_sr_no := (select coalesce(max(sess_sr_no),0)+1 from public.pos_sess_logs where sess_date::date = isess_date::date);
	
		INSERT INTO public.pos_sess_logs(
			sess_id, sess_tenant_id, sess_branch_id, sess_comp_id, sess_acc_year, sess_user_id, sess_counter,
			sess_date, sess_sr_no, sess_start_date, sess_op_cash, sess_status, sess_appvd, sess_reconciled, sess_log_rec,
			sess_rec_flag, sess_created_on, sess_created_by)
			VALUES (default, itenant_id, ibranch_id, icomp_id, iacc_year, iuser_id, icounter,
					isess_date, isess_sr_no, isess_date, iop_cash, true, false, false,
					concat('created on ', to_char(NOW(), 'dd/MM/yy hh:mi AM'), ' By ', iuser_name, ' @ ', icounter),
					'Y', NOW(), iuser_name) RETURNING sess_id INTO isess_id;
		
		OPEN icursor FOR
		SELECT isess_id AS sess_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	-- select session detail
	THEN
		OPEN icursor FOR
		SELECT PS.sess_sr_no,
				USR.user_name,
				PS.sess_counter,
				PS.sess_start_date,
				PS.sess_end_date,
				PS.sess_print_count,
				PS.sess_op_cash,
				PS.sess_status, PS.sess_reconciled, PS.sess_appvd, PS.sess_cash_rxdby, PS.sess_notes,
			   CASE WHEN PS.sess_appvd THEN 'Session Approved'
			   	    WHEN PS.sess_reconciled THEN 'Cash Received'
					WHEN PS.sess_status = false THEN 'Session Closed'
					WHEN PS.sess_status = true THEN 'Active Session'
				END AS status_text
			FROM public.pos_sess_logs PS
				 INNER JOIN public.users_list USR ON USR.user_id = PS.sess_user_id
			WHERE PS.sess_branch_id = ibranch_id
				  AND PS.sess_tenant_id = itenant_id
				  AND PS.sess_id = isess_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select tenders & discr
	THEN
		OPEN icursor FOR
		SELECT
    		TM.tender_id,
    		TM.tender_type,
    		TM.tender_name,
    		COALESCE(ATD.atd_total_amt, 0) AS atd_total_amt,
    		COALESCE(ATD.tndr_count, 0) AS tndr_count,
    		PSD.psd_count_amt,
    		PSD.psd_diff_amt,
    		PSD.psd_diff_notes,
    		PSD.psd_dicr_recon,
    		PSD.psd_apvd_status
		FROM
    		public.tender_master TM
			LEFT JOIN LATERAL (
    			SELECT atd_tndr_id,
        			   SUM(atd_total_amt) AS atd_total_amt,
        			   COUNT(*) AS tndr_count
    			FROM
        			public.acc_sess_tenders
    			WHERE atd_branch_id = ibranch_id
        			  AND atd_tenant_id = itenant_id
        			  AND atd_sess_id = isess_id
        			  AND atd_status = true
    			GROUP BY
        			atd_tndr_id
			) ATD ON ATD.atd_tndr_id = TM.tender_id
			LEFT JOIN public.pos_sess_discr PSD
    				ON PSD.psd_tender_id = TM.tender_id
    				AND PSD.psd_branch_id = ibranch_id
    				AND PSD.psd_tenant_id = itenant_id
    				AND PSD.psd_sess_id = isess_id
		WHERE
			ATD.atd_total_amt > 0 OR TM.tender_type = 1
		ORDER BY 
    		TM.tender_type, TM.tender_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select denom
	THEN
		OPEN icursor FOR
		SELECT sdn_denom, sdn_count, sdn_amount
			FROM public.pos_sess_denom
			WHERE sdn_branch_id = ibranch_id
				  AND sdn_tenant_id = itenant_id
				  AND sdn_sess_id = isess_id
				  AND sdn_pay_mode = 'Cash'
				  AND sdn_status = true
			ORDER BY sdn_sr_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--close session
	THEN
		UPDATE public.pos_sess_logs
			SET sess_end_date = coalesce(sess_end_date, isess_date),
				sess_cl_cash = iop_cash,
				sess_cash_diff = icash_diff,
				sess_other_diff = itotal_diff,
				sess_status = false,
				sess_appvd = isess_appvd,
				sess_log_rec = concat(sess_log_rec, E'\n', ilog_rec),
				sess_cash_rxdby = icash_rxdby,
				sess_notes = inotes,
				sess_modified_on = NOW(),
				sess_modified_by = iuser_name
			WHERE sess_id = isess_id
				 AND sess_tenant_id = itenant_id
				 AND sess_branch_id = ibranch_id;
				 
		DELETE FROM public.pos_sess_denom WHERE sdn_branch_id = ibranch_id AND sdn_tenant_id = itenant_id AND sdn_sess_id = isess_id;
		DELETE FROM public.pos_sess_discr WHERE psd_branch_id = ibranch_id AND psd_tenant_id = itenant_id AND psd_sess_id = isess_id;
		
		FOREACH tempXML in array xpath('//DenomList', XMLPARSE(CONTENT idenom_xml))
		LOOP
			INSERT INTO public.pos_sess_denom(
				sdn_denom_id, sdn_branch_id, sdn_tenant_id, sdn_sess_id, sdn_sess_no, sdn_pay_mode, sdn_denom, sdn_sr_no, sdn_count, sdn_amount, sdn_status, created_on, created_by)
				VALUES (default, ibranch_id, itenant_id, isess_id, null, 'Cash',
						((xpath('//denom/text()', tempXML))[1]::text)::numeric,
						((xpath('//sr_no/text()', tempXML))[1]::text)::numeric,
						((xpath('//count/text()', tempXML))[1]::text)::numeric,
						((xpath('//amount/text()', tempXML))[1]::text)::numeric,
						true, NOW(), iuser_name);
		END LOOP;
		
		FOREACH tempXML in array xpath('//TenderList', XMLPARSE(CONTENT itender_xml))
		LOOP
			INSERT INTO public.pos_sess_discr(
				psd_sr_id, psd_sess_id, psd_tenant_id, psd_branch_id, psd_tender_type, psd_tender_id,
				psd_open_amt, psd_colln_count, psd_colln_amt, psd_count_amt, psd_diff_amt, psd_diff_notes,
				psd_dicr_status, psd_apvd_status, created_on, created_by)
				VALUES (default, isess_id, itenant_id, ibranch_id,
						((xpath('//tender_type/text()', tempXML))[1]::text)::int,
						((xpath('//tender_id/text()', tempXML))[1]::text)::int,
						((xpath('//open_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_count/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//count_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//diff_amt/text()', tempXML))[1]::text)::numeric,
						(xpath('//diff_notes/text()', tempXML))[1]::text,
						true, ((xpath('//apvd_status/text()', tempXML))[1]::text)::bool, NOW(), iuser_name);
		END LOOP; 
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--info about session
	THEN
		OPEN icursor FOR
		SELECT elem AS sess_log
			FROM (
    			SELECT unnest(string_to_array(sess_log_rec, E'\n')) AS elem, 
           			generate_series(1, array_length(string_to_array(sess_log_rec, E'\n'), 1)) AS idx
    			FROM public.pos_sess_logs
    			WHERE sess_id = isess_id
					  AND sess_branch_id = ibranch_id
					  AND sess_tenant_id = itenant_id
			) subquery;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cash receive (or) not counted
	THEN
		UPDATE public.pos_sess_logs
			SET sess_reconciled = true, 
				sess_cash_rxdby = iuser_name,
				sess_notes = idenom_xml,
				sess_log_rec = concat(sess_log_rec, E'\n', inotes)
			WHERE sess_id = isess_id
				AND sess_branch_id = ibranch_id
				AND sess_tenant_id = itenant_id;
				 
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--update print count
	THEN
		UPDATE public.pos_sess_logs
			SET sess_print_count = sess_print_count + 1
			WHERE sess_id = isess_id
				AND sess_branch_id = ibranch_id
				AND sess_tenant_id = itenant_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;



DROP FUNCTION public.fline_receipt;

CREATE OR REPLACE FUNCTION public.fline_receipt(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	icolln_no bigint DEFAULT NULL::bigint,
	icolln_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icolln_beat integer DEFAULT NULL::integer,
	icolln_amt numeric DEFAULT NULL::numeric,
	icolln_emp character varying DEFAULT NULL::character varying,
	icolln_exp numeric DEFAULT NULL::numeric,
	icolln_cash numeric DEFAULT NULL::numeric,
	icolln_cheque numeric DEFAULT NULL::numeric,
	icolln_bank numeric DEFAULT NULL::numeric,
	icolln_user integer DEFAULT NULL::integer,
	icolln_counter character varying DEFAULT NULL::character varying,
	ifinpay_xml character varying DEFAULT NULL::character varying,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	idenom_xml character varying DEFAULT NULL::character varying,
	iexpense_xml character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	icolln_count integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor    REFCURSOR DEFAULT 'cursor';
DECLARE ixml       XML;
DECLARE temprow    RECORD;
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL;

BEGIN
	IF (iflag = 1) --auto adjust config
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 96;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--account detail
	THEN
		OPEN icursor FOR
		SELECT ALS.ledger_tname, ALS.ledger_ename, ALS.ledger_eadd2, ALS.ledger_tadd2, BAL.balance
			FROM public.acc_ledgers ALS
				 LEFT JOIN LATERAL (SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
								   		FROM public.acc_vouchers
								  		WHERE acc_year = iacc_year AND ledger_code = icolln_no AND CASE WHEN iregional = true THEN company_id > 0 ELSE company_id = icolln_beat END AND bill_date <= icolln_date) BAL ON TRUE
			WHERE ALS.ledger_code = icolln_no;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 4)	--insert
	THEN
		INSERT INTO public.line_colln(
			colln_date, colln_beat, colln_amt, colln_emp, colln_exp, colln_cash, colln_cheque, colln_bank, colln_user,
			colln_counter, colln_status, colln_type, colln_count, colln_exp_xml, colln_sync_date, colln_sync_user, colln_apvd)
			VALUES (icolln_date, icolln_beat, icolln_amt, string_to_array(icolln_emp,',')::int[], icolln_exp,
					icolln_cash, icolln_cheque, icolln_bank, icolln_user, icolln_counter, iregional, 'Manual',
					icolln_count, ifinpay_xml, CASE WHEN iregional = false THEN NOW() ELSE NULL END,
				    CASE WHEN iregional = false THEN icolln_user ELSE NULL END,
				   CASE WHEN iregional = false THEN true ELSE false END) RETURNING colln_no INTO icolln_no;
					
		FOREACH ixml in array xpath('//ledgerList', XMLPARSE(CONTENT ivoucher_xml)) 
		LOOP
			IF (iregional = false)
			THEN
				PERFORM fbillwise_receipt(iflag:=3, iregional:=true,
									  iacc_year:=iacc_year,
								  	  icompany_id:=((xpath('//company_id/text()', ixml))[1]::text)::integer,
								  	  ivoucher_date:=icolln_date,
								  	  ibill_date:=icolln_date,
								  	  iemployee_id:=icolln_emp,
								  	  iledger_code:=((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
								  	  ivoucher_amount:=((xpath('//receipt_amt/text()', ixml))[1]::text)::numeric,
								  	  iadvance_amount:=0,
								  	  ipayment_mode:=(xpath('//payment_mode/text()', ixml))[1]::text,
								  	  iopp_ledger_code:=((xpath('//opp_lgrcode/text()', ixml))[1]::text)::integer,
								  	  icheque_no:=(xpath('//cheque_no/text()', ixml))[1]::text,
								  	  icheque_date:=((xpath('//cheque_date/text()', ixml))[1]::text)::date,
								  	  iremarks:=(xpath('//remarks/text()', ixml))[1]::text,
								  	  invoice_xml:=CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', ixml)),' ')::text ||'</PaymentXML>'),
								 	  ivoucher_xml:=CONCAT('<VoucherXML>'|| array_to_string((xpath('//VoucherList', ixml)),' ')::text ||'</VoucherXML>'),
								  	  iuser_id:=icolln_user,
								  	  icounter:=icolln_counter,
								  	  itds_amount:=0.00);			
			END IF;
			
			INSERT INTO public.line_colln_detail(
				colln_no, colln_date, colln_emp, company_id, cust_rowno, customer_id, opp_ledger, receipt_amount, disc_amount, payment_mode, cheque_no, cheque_date, remarks, bill_detail, vch_detail, status)
				VALUES (icolln_no, icolln_date, string_to_array(icolln_emp,',')::int[], icompany_id,
						((xpath('//row_no/text()', ixml))[1]::text)::integer,
						((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//receipt_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//discount_amt/text()', ixml))[1]::text)::numeric,
						(xpath('//payment_mode/text()', ixml))[1]::text,
						(xpath('//cheque_no/text()', ixml))[1]::text,
						((xpath('//cheque_date/text()', ixml))[1]::text)::date,
						(xpath('//remarks/text()', ixml))[1]::text,
						CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', ixml)),' ')::text ||'</PaymentXML>'),
						CONCAT('<VoucherXML>'|| array_to_string((xpath('//VoucherList', ixml)),' ')::text ||'</VoucherXML>'), iregional);
		END LOOP;
		
		IF (icolln_exp > 0 AND iregional = false) THEN
			PERFORM public.ffinancial_entry(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, 
										ivoucher_code:=35, ivoucher_date:=icolln_date, 
										ivoucher_amount:=icolln_exp, iledger_code:=100164, 
										iopp_ledger_code:=100013, ivoucherxml:=ifinpay_xml,
										iuser_id:=icolln_user, icounter:=icolln_counter);
			CLOSE icursor;
		END IF;		
		
		FOREACH ixml in array xpath('//denomList', XMLPARSE(CONTENT idenom_xml)) 
		LOOP
			INSERT INTO public.line_colln_denom(
				colln_no, denom_name, denom_count, denom_amount, denom_status)
				VALUES (icolln_no, (xpath('//denom_name/text()', ixml))[1]::text,
						((xpath('//denom_count/text()', ixml))[1]::text)::numeric,
						((xpath('//denom_amt/text()', ixml))[1]::text)::numeric, iregional);
		END LOOP;
		
		FOREACH ixml in array xpath('//ExpenseList', XMLPARSE(CONTENT iexpense_xml))
		LOOP
			INSERT INTO public.line_colln_exp(
				colln_no, exp_lgrcod, exp_amount, exp_detail, exp_status)
				VALUES (icolln_no, ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
						((xpath('//amount/text()', ixml))[1]::text)::numeric,
						(xpath('//remarks/text()', ixml))[1]::text, iregional);
		END LOOP;
		
		OPEN icursor FOR
		SELECT icolln_no AS colln_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--receipt approval
	THEN
		--rcddate = current_timestamp;
		rcddate := (SELECT current_timestamp FROM public.configs WHERE conf_id = 98 AND conf_value = 'Current Date');
		FOR temprow IN
			SELECT * FROM public.line_colln_detail WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND status = true
    	LOOP
			rcddate := coalesce(rcddate, temprow.colln_date);
			PERFORM public.fbillwise_receipt(iflag=>3,
								  iacc_year=>iacc_year,
								  icompany_id=>temprow.company_id,
								  ivoucher_date=>rcddate,
								  ibill_date=>rcddate,
								  iemployee_id=>array_to_string(temprow.colln_emp,','),
								  iledger_code=>temprow.customer_id,
								  ivoucher_amount=>temprow.receipt_amount,
								  ipayment_mode=>temprow.payment_mode,
								  iopp_ledger_code=>temprow.opp_ledger,
								  icheque_no=>temprow.cheque_no::text,
								  icheque_date=>temprow.cheque_date::date,
								  iremarks=>temprow.remarks::text,
								  invoice_xml=>temprow.bill_detail,
								  ivoucher_xml=>temprow.vch_detail,
								  iuser_id=>icolln_user,
								  icounter=>icolln_counter);
			CLOSE icursor;
		END LOOP;
		
		UPDATE public.line_colln
			SET colln_status = false,
				colln_sync_date = NOW(),
				colln_sync_user = icolln_user,
				colln_apvd = true,
				colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = ifinpay_xml,
				colln_remarks = idenom_xml,
				colln_log = concat(colln_log, E'\n', ivoucher_xml)
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		UPDATE public.line_colln_detail
			SET status = false
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		PERFORM public.fline_receipt(iflag:=8,
									 icolln_no:=icolln_no,
									 iacc_year:=iacc_year,
									 icompany_id:=icompany_id,
									 icolln_user:=icolln_user,
									 icolln_counter:=icolln_counter,
									 icolln_emp:=icolln_emp);
		CLOSE icursor;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 6)	--select collection detail nos
	THEN
		OPEN icursor FOR
		SELECT array_to_string(array_agg(colln_det_no),',') AS colln_no
			FROM public.line_colln_detail
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[])
				  AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cancel pending approvals
	THEN
		UPDATE public.line_colln
			SET colln_cancelled = true,
				colln_log = CONCAT(colln_log, E'\n', ifinpay_xml)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		--UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user, colln_remarks = 'Cancelled by user' WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_detail SET status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 8)	--approve financial payments
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_exp WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND exp_status = true
    	LOOP
			SELECT colln_exp, colln_exp_xml INTO icolln_exp, ifinpay_xml
				FROM public.line_colln
				WHERE colln_no = temprow.colln_no;
				
			PERFORM public.ffinancial_entry(iflag:=1,
											iacc_year:=iacc_year,
											icompany_id:=icompany_id, 
											ivoucher_code:=35,
											ivoucher_date:=rcddate, 
											ivoucher_amount:=icolln_exp,
											iledger_code:=100164, 
											iopp_ledger_code:=100013,
											ivoucherxml:=ifinpay_xml,
											iuser_id:=icolln_user,
											icounter:=icolln_counter);
			CLOSE icursor;
			
			UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = temprow.colln_no;
			UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = temprow.colln_no;
		END LOOP;
	
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select colln
	THEN
		OPEN icursor FOR
		SELECT
			COLUSR.user_name,
			SMAN.salesman_name,
			SUM(LC.colln_cash) AS colln_cash,
			SUM(LC.colln_cheque) AS colln_cheque,
			SUM(LC.colln_bank) AS colln_bank,
			SUM(LC.colln_amt) AS colln_amt,
			SUM(LC.colln_exp) AS colln_exp,
			SUM(LC.colln_count) AS colln_count,
			LC.colln_apvd,
			LC.colln_cancelled,
			LC.colln_reconciled,
			LC.colln_short_discr,
			LC.colln_rxd_by,
			LC.colln_remarks,
			CASE
				WHEN LC.colln_apvd THEN 'Approved'
				WHEN LC.colln_cancelled THEN 'Canceled'
				WHEN LC.colln_reconciled THEN 'Cash Received (Not Counted)'
				ELSE 'Waiting for Approval'
			END AS status_text
		FROM
			public.line_colln LC
			INNER JOIN public.users_list COLUSR ON COLUSR.user_id = LC.colln_user
			LEFT JOIN LATERAL (
				SELECT array_to_string(array_agg(EMP.emp_name), ',') AS salesman_name
        			FROM public.employee_master EMP
        			WHERE EMP.emp_id = ANY(LC.colln_emp)
    		) AS SMAN ON TRUE
		WHERE
			LC.colln_no = ANY(string_to_array(icolln_counter,',')::bigint[])
		GROUP BY
			COLUSR.user_name,
			SMAN.salesman_name,
			LC.colln_apvd,
			LC.colln_cancelled,
			LC.colln_reconciled,
			LC.colln_short_discr,
			LC.colln_rxd_by,
			LC.colln_remarks;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--only cash collected not counted
	THEN
		UPDATE public.line_colln
			SET colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = icolln_counter,
				colln_remarks = idenom_xml,
				colln_log = CONCAT(colln_log, E'\n', ifinpay_xml)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--approve line colln for validate & approval
	THEN
		UPDATE public.line_colln
			SET colln_apvd = case when colln_status = true then false else true end,
				colln_reconciled = true,
				colln_log = concat(colln_log, E'\n', ivoucher_xml),
				colln_rxd_by = icolln_counter,
				colln_remarks = idenom_xml
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--select denom
	THEN
		OPEN icursor FOR
		SELECT denom_name, denom_count, denom_amount
			FROM public.line_colln_denom
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[])
			ORDER BY denom_name::numeric DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--select log
	THEN
		OPEN icursor FOR
		SELECT elem AS colln_log
			FROM (
    			SELECT unnest(string_to_array(colln_log, E'\n')) AS elem, 
           			generate_series(1, array_length(string_to_array(colln_log, E'\n'), 1)) AS idx
    			FROM public.line_colln
    			WHERE colln_no = icolln_no
			) subquery
			WHERE idx > 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;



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
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading, SAL.enable_unloading,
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
		SELECT USR.*, ULH.log_counter, PS.sess_id, PS.sess_start_date
			FROM public.users_list USR
				 LEFT JOIN LATERAL (
					 SELECT log_counter
					 	FROM public.login_history WHERE log_usernam = USR.user_name AND log_outdate is null LIMIT 1
					) ULH ON true
				 LEFT JOIN public.pos_sess_logs PS ON PS.sess_user_id = USR.user_id AND PS.sess_status = true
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
		SELECT COUNT(*) FROM public.price_levels WHERE level_status = true AND level_id < 5;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--price levels
	THEN
		OPEN icursor FOR
		SELECT level_id, level_name, level_uname,
			   case when level_status = true then 'Y' else 'N' end AS level_status,
			   case when level_admin = true then 'Y' else 'N' end AS level_admin
		   FROM public.price_levels
		   ORDER BY level_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 20)	--update price levels
	THEN
		FOREACH ixml in array xpath('//LEVELDATA', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE public.price_levels
				SET level_name = (xpath('//level_name/text()', ixml))[1]::text,
					level_uname = (xpath('//level_uname/text()', ixml))[1]::text,
					level_status = CASE WHEN (xpath('//level_status/text()', ixml))[1]::text = 'Y' THEN true ELSE false END,
					level_admin = CASE WHEN (xpath('//level_admin/text()', ixml))[1]::text = 'Y' THEN true ELSE false END
				WHERE level_id = ((xpath('//level_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--conf value
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = iuser_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--update config value
	THEN
		UPDATE public.configs SET conf_value = iuser_name WHERE conf_id = iuser_id;
		OPEN icursor FOR
		SELECt 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;    
    
--printing_group_style
INSERT INTO public.printing_group_style(
	pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, 
	pstyl_sql, pstyl_preview, pstyl_status, pstyl_default)
	VALUES(1, 2, $$4 Inch Thermal Settlement$$, $$120 mm$$, $$Graphics$$, $$Roll Paper$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" borderStyle="solid" marginsTop="0" watermark="0" marginsBottom="0" pageNo="1" pageFormat="A4" marginsLeft="0" borderWidth="1" borderColor="" watermarkPixmap="" pageHeight="20000" marginsRight="0" orientation="0" watermarkOpacity="0.5" pageWidth="426">
    <ReportBand height="655" name="PageHeaderBand1" type="PageHeader" bandNo="1" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[user_name]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field2" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cashier" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field1" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="================ Session Settlement ================" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="14" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field25" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="123" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[comp_taddress2]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="266" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="18" fontFamily="Noto Sans Tamil Cond" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field18" fontSize="9" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="" borderColor="rgba(0,0,0,255)" top="58" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[comp_taddress1]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="266" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="18" fontFamily="Noto Sans Tamil Cond" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field3" fontSize="9" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Ph : [comp_phone]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="266" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="18" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field4" fontSize="9" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="N" borderColor="rgba(0,0,0,255)" top="76" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[comp_tname]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="266" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="21" fontFamily="Noto Sans Tamil Cond" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field131" fontSize="12" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="" borderColor="rgba(0,0,0,255)" top="19" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[print_count]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="18" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field135" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="" borderColor="rgba(0,0,0,255)" top="1" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Overview" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field5" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="1" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="141" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Counter" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field6" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_counter]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field7" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_sr_no]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field8" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="" borderColor="rgba(0,0,0,255)" top="207" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Session No" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field9" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="207" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Start Date" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field10" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="229" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_start_date]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field11" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="" borderColor="rgba(0,0,0,255)" top="229" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_end_date]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field12" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="" borderColor="rgba(0,0,0,255)" top="251" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="End Date" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field13" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="251" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Print Count" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field14" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="273" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_print_count]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field15" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N# ###.##0" borderColor="rgba(0,0,0,255)" top="273" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Sales" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field16" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="1" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="311" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sales_bills]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field17" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N" borderColor="rgba(0,0,0,255)" top="333" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Total Bills" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field19" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="333" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Credit Bills" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field20" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="355" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[credit_bills]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field21" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N" borderColor="rgba(0,0,0,255)" top="355" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[total_sales]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field22" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="377" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Sales Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field24" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="377" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Credit Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field27" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="399" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[credit_sales]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field28" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="399" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[discount]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field29" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="421" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Discount Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field30" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="421" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Bill Nos" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field31" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="443" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[start_billno] to [end_billno]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field32" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N" borderColor="rgba(0,0,0,255)" top="443" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Pay Out's" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field51" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="545" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[cash_out]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field52" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="545" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[cash_in]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field53" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="567" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Pay In's" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field54" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="567" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Total" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field55" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="589" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[expected]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field56" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="589" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_cl_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field57" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="611" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Actual" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field58" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="611" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Short/Excess" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field59" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="633" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_cash_diff]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field61" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="633" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Cash Summary" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field43" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="1" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="479" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cash Sales" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field47" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="523" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sales_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field48" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="523" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_op_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field49" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="153" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="501" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Opening Cash" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field50" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="3" format="" borderColor="rgba(0,0,0,255)" top="501" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" value="SESSION/1/1/[sess_id]" borderRight="rgba(0,0,0,255)" borderWidth="1px" barcodeHeight="50" width="113" borderBottom="rgba(0,0,0,255)" barcodeFrameType="0" autoHeight="0" height="72" fontFamily="Arial" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="barcode1" fontSize="12" groupName="" aligmentH="hLeft" barcodeType="58" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="barcode" left="260" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="SESSION/1/1/[sess_id]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="176" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field36" fontSize="11" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="226" format="" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand showInGroup="0" height="35" name="MasterHeaderBand1" type="MasterHeader" bandNo="1" width="426">
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Denomination" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vBottom" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field23" fontSize="11" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="10" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand groupingField="" startNewPage="0" height="25" name="MasterDataBand1" startNewNumeration="0" type="MasterData" bandNo="1" width="426" dataSourceName="">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sdn_denom] X " borderRight="rgba(255,255,255,255)" borderWidth="2px" width="82" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field60" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="55" format="N" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sdn_count] = " borderRight="rgba(255,255,255,255)" borderWidth="2px" width="82" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field75" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="136" format="N" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sdn_amount]" borderRight="rgba(0,0,0,255)" borderWidth="2px" width="129" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field77" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="217" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand showInGroup="0" height="85" name="MasterHeaderBand2" type="MasterHeader" bandNo="2" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="TOTAL = " borderRight="rgba(255,255,255,255)" borderWidth="2px" width="164" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field78" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="55" format="N" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="&lt;Sum([sdn_amount])>" borderRight="rgba(0,0,0,255)" borderWidth="2px" width="129" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field79" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="217" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Tender Summary" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field82" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="1" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="2" format="" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Total" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="121" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field85" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="278" format="" borderColor="rgba(0,0,0,255)" top="65" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Count" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="81" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field84" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="198" format="" borderColor="rgba(0,0,0,255)" top="65" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Pay Mode" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="199" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field83" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="65" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand groupingField="" startNewPage="0" height="25" name="MasterDataBand2" startNewNumeration="0" type="MasterData" bandNo="2" width="426" dataSourceName="">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[tender_name]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="199" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field86" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="N" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[tndr_count]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="81" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field87" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="198" format="N# ###.##0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[tndr_amt]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="121" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field88" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="278" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand showInGroup="0" height="46" name="MasterHeaderBand3" type="MasterHeader" bandNo="3" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Pay.No" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="66" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field65" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="26" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Type" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="86" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field64" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="65" format="" borderColor="rgba(0,0,0,255)" top="26" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Amount  " borderRight="rgba(0,0,0,255)" borderWidth="1px" width="101" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field63" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="150" format="" borderColor="rgba(0,0,0,255)" top="26" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="Cash In/Out" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field104" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="1" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="4" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="Notes" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field34" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="250" format="" borderColor="rgba(0,0,0,255)" top="26" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand groupingField="" startNewPage="0" height="30" name="MasterDataBand3" startNewNumeration="0" type="MasterData" bandNo="3" width="426" dataSourceName="">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[spay_pay_amt]  " borderRight="rgba(0,0,0,255)" borderWidth="1px" width="101" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field68" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="150" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[spay_exp_type]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="86" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field67" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="65" format="" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[spay_pay_no]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="66" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field66" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="[spay_pay_notes]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field33" fontSize="9" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="250" format="" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
    <ReportBand showInGroup="0" height="82" name="MasterHeaderBand4" type="MasterHeader" bandNo="4" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="1" value="&lt;Sum([spay_pay_amt])>" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="101" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field115" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="150" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Total     " borderRight="rgba(255,255,255,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field117" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="25" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field26" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="250" format="" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="==================== Session Closed ====================" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Arial" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field35" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="0" format="" borderColor="rgba(0,0,0,255)" top="32" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
  </Report>
</Reports>
$$, $$WITH TENDER_SUM AS ( SELECT SUM(CASE WHEN TNDR.atd_vchr_code = 6 THEN -TNDR.atd_total_amt ELSE 0 END) AS return_total, SUM(CASE WHEN TNDR.atd_tndr_type = 1 AND TNDR.atd_vchr_code = 5 THEN TNDR.atd_total_amt ELSE 0 END) AS sales_cash, SUM(CASE WHEN TNDR.atd_tndr_type = 1 AND TNDR.atd_vchr_code = 6 THEN -TNDR.atd_total_amt ELSE 0 END) AS return_cash, COUNT(DISTINCT TNDR.atd_vchr_no) FILTER (WHERE TNDR.atd_vchr_code = 6) AS return_bills FROM public.acc_sess_tenders TNDR WHERE TNDR.atd_acc_year = 'iacc_year' AND TNDR.atd_branch_id = ibranch_id AND TNDR.atd_tenant_id = itenant_id AND TNDR.atd_sess_id = isession_id AND TNDR.atd_status = true ), PAY_SUM AS ( SELECT COALESCE(SUM(CASE WHEN spay_pay_type = 'Cash Out' THEN -spay_pay_amt ELSE 0 END),0) AS cash_out, COALESCE(SUM(CASE WHEN spay_pay_type = 'Cash In' THEN spay_pay_amt ELSE 0 END),0) AS cash_in FROM public.pos_sess_pays WHERE spay_branch_id = ibranch_id AND spay_tenant_id = itenant_id AND spay_sess_id = isession_id AND spay_status = true ), SAL_SUM AS ( SELECT SUM(bill_amt) AS total_sales, SUM(credit_amount) AS credit_sales, SUM(cash_disc_amt) AS discount, COUNT(DISTINCT(sale_cust_id)) AS guest_count, COUNT(*) AS sales_bills, COUNT(*) FILTER (WHERE credit_amount > 0) AS credit_bills, MIN(sale_no) AS start_billno, MAX(sale_no) AS end_billno FROM public.sales WHERE acc_year = 'iacc_year' AND session_id = isession_id AND status = true ) SELECT PS.sess_sr_no, USR.user_name, PS.sess_counter, to_char(PS.sess_start_date, 'dd-MM-yyyy hh:mi AM') AS sess_start_date, to_char(PS.sess_end_date, 'dd-MM-yyyy hh:mi AM') AS sess_end_date, PS.sess_print_count, SAL.sales_bills, SAL.guest_count, SAL.credit_bills, SAL.total_sales, SAL.credit_sales, SAL.discount, SAL.start_billno, SAL.end_billno, TNDR.return_bills, TNDR.return_total, TNDR.return_cash, PS.sess_op_cash, TNDR.sales_cash, SPAY.cash_out, SPAY.cash_in, (PS.sess_op_cash + TNDR.sales_cash - SPAY.cash_out + SPAY.cash_in) AS expected, PS.sess_cl_cash, PS.sess_cash_diff, PS.sess_other_diff, CASE WHEN PS.sess_print_count = 0 THEN 'Original' ELSE 'Duplicate' END AS print_count, PS.sess_id, 
COMP.comp_tname, COMP.comp_taddress1, COMP.comp_taddress2, COMP.comp_taddress3, COMP.comp_phone
FROM public.pos_sess_logs PS 
INNER JOIN public.companys COMP ON COMP.comp_id = 1
INNER JOIN public.users_list USR ON USR.user_id = PS.sess_user_id 
LEFT JOIN TENDER_SUM TNDR ON TRUE LEFT JOIN PAY_SUM SPAY ON TRUE 
LEFT JOIN SAL_SUM SAL ON TRUE 
WHERE PS.sess_branch_id = ibranch_id AND PS.sess_tenant_id = itenant_id AND PS.sess_id = isession_id;$$, true, true, true);
INSERT INTO public.printing_group_style(
	pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, 
	pstyl_sql, pstyl_preview, pstyl_status, pstyl_default)
	VALUES(2, 5, $$4Inch Thermal Collection$$, $$120 mm$$, $$Graphics$$, $$Roll Paper$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" programmer="Aleksey Osipov" email="aliks-os@ukr.net">
  <Script><![CDATA[]]></Script>
  <Report borderColor="" watermark="0" marginsLeft="10" watermarkPixmap="" watermarkOpacity="0.5" pageWidth="426" marginsTop="20" pageNo="1" borderWidth="1" border="0" pageFormat="A4" pageHeight="1188" orientation="0" marginsRight="10" borderStyle="solid" marginsBottom="20">
    <ReportBand type="MasterData" startNewPage="0" bandNo="1" name="MasterDataBand" dataSourceName="" height="30" groupingField="" startNewNumeration="0" width="406">
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="31" name="field3" fontFamily="Noto Sans Tamil ExtCond ExtBd" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="[Date]== 'Total';fontColor=?rgba(255,255,255,255);backgroundColor=?rgba(0,0,0,255);" autoHeight="0" fontItalic="0" value="[cust_tname]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="131" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="30"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field5" fontFamily="Arial [TMC ]" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="[Date]== 'Total';fontColor=?rgba(255,255,255,255);backgroundColor=?rgba(0,0,0,255);" autoHeight="0" fontItalic="0" value="&lt;LineNo>" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="31" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="161" name="field2" fontFamily="Noto Sans Tamil ExtCond ExtBd" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="[Date]== 'Total';fontColor=?rgba(255,255,255,255);backgroundColor=?rgba(0,0,0,255);" autoHeight="0" fontItalic="0" value="[cust_tadd2]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="111" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="30"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="321" name="field6" fontFamily="Arial Black" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="[Date]== 'Total';fontColor=?rgba(255,255,255,255);backgroundColor=?rgba(0,0,0,255);" autoHeight="0" fontItalic="0" value="[receipt_amount]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="271" name="field9" fontFamily="Arial Black [MONO]" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="[Date]== 'Total';fontColor=?rgba(255,255,255,255);backgroundColor=?rgba(0,0,0,255);" autoHeight="0" fontItalic="0" value="[payment_mode]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="51" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="30"/>
    </ReportBand>
    <ReportBand type="MasterHeader" bandNo="1" name="MasterHeaderBand" height="31" showInGroup="1" width="406">
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="321" name="field18" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Amount" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="271" name="field21" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Pay&#xa;Type" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="51" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="161" name="field22" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Place" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="111" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field23" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="S.No" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="31" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="30"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="31" name="field1" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Customer" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="131" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="30"/>
    </ReportBand>
    <ReportBand type="PageHeader" bandNo="1" name="PageHeaderBand1" height="218" width="406">
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="0" name="field8" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Collection Report" groupName="" fontColor="rgba(0,0,0,255)" top="3" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="14" input_format="" rotate="0" width="399" fontUnderline="1" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field13" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Date" groupName="" fontColor="rgba(0,0,0,255)" top="43" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field12" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": [colln_date]" groupName="" fontColor="rgba(0,0,0,255)" top="43" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="9" input_format="" rotate="0" width="339" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field4" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Beat" groupName="" fontColor="rgba(0,0,0,255)" top="65" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field57" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Type" groupName="" fontColor="rgba(0,0,0,255)" top="109" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field58" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Count" groupName="" fontColor="rgba(0,0,0,255)" top="131" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field59" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Amount" groupName="" fontColor="rgba(0,0,0,255)" top="153" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field10" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": [colln_beat]" groupName="" fontColor="rgba(0,0,0,255)" top="65" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="9" input_format="" rotate="0" width="178" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field61" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": [colln_type]" groupName="" fontColor="rgba(0,0,0,255)" top="109" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="178" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="68" name="field62" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_amt]" groupName="" fontColor="rgba(0,0,0,255)" top="153" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##0" fontSize="9" input_format="" rotate="0" width="101" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field63" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": [colln_count]" groupName="" fontColor="rgba(0,0,0,255)" top="131" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="178" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field64" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Bank" groupName="" fontColor="rgba(0,0,0,255)" top="175" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field65" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Cheque " groupName="" fontColor="rgba(0,0,0,255)" top="197" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="221" name="field66" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Cash : " groupName="" fontColor="rgba(0,0,0,255)" top="153" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="221" name="field60" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Net Cash : " groupName="" fontColor="rgba(0,0,0,255)" top="197" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field67" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Salesman" groupName="" fontColor="rgba(0,0,0,255)" top="87" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="61" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field68" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": [salesman]" groupName="" fontColor="rgba(0,0,0,255)" top="87" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="178" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field69" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=":" groupName="" fontColor="rgba(0,0,0,255)" top="175" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="9" input_format="" rotate="0" width="8" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field70" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=": " groupName="" fontColor="rgba(0,0,0,255)" top="197" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="9" input_format="" rotate="0" width="8" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="304" name="field71" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_cash]" groupName="" fontColor="rgba(0,0,0,255)" top="153" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="96" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="304" name="field72" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[net_cash]" groupName="" fontColor="rgba(0,0,0,255)" top="197" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="96" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="221" name="field73" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Expense : " groupName="" fontColor="rgba(0,0,0,255)" top="175" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="304" name="field74" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_exp]" groupName="" fontColor="rgba(0,0,0,255)" top="175" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="96" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField barcodeFrameType="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" barcodeHeight="50" borderWidth="1px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="265" name="barcode1" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="barcode" autoHeight="0" fontItalic="0" value="COLLN[colln_no]" groupName="" fontColor="rgba(0,0,0,255)" aligmentV="vCenter" top="37" borderRight="rgba(0,0,0,255)" barcodeType="58" fontSize="12" width="121" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="90"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="1px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="248" name="field14" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="COLLN/[colln_no]" groupName="" fontColor="rgba(0,0,0,255)" top="126" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="10" input_format="" rotate="0" width="151" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="20"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="68" name="field15" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_cheque]" groupName="" fontColor="rgba(0,0,0,255)" top="197" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="101" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="68" name="field16" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_bank]" groupName="" fontColor="rgba(0,0,0,255)" top="175" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##0" fontSize="9" input_format="" rotate="0" width="101" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="61" name="field17" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=":" groupName="" fontColor="rgba(0,0,0,255)" top="153" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="9" input_format="" rotate="0" width="8" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="22"/>
    </ReportBand>
    <ReportBand type="ReportSummary" bandNo="1" name="ReportSummaryBand1" height="76" width="406">
      <TContainerField textWrap="0" printing="[denom_amount] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field43" fontFamily="Arial [TMC ]" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Total " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="11" input_format="" rotate="0" width="151" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="0" printing="[denom_amount] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="151" name="field44" fontFamily="Arial [TMC ]" borderTop="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[net_cash] " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="N#,###.##2" fontSize="11" input_format="" rotate="0" width="121" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="101" name="field55" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="" groupName="" fontColor="rgba(0,0,0,255)" top="53" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="91" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="26"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="101" name="field56" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="" groupName="" fontColor="rgba(0,0,0,255)" top="27" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="91" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="26"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field11" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_remarks]" groupName="" fontColor="rgba(0,0,0,255)" top="37" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="12" input_format="" rotate="0" width="399" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="26"/>
    </ReportBand>
    <ReportBand type="MasterHeader" bandNo="2" name="MasterHeaderBand2" height="71" showInGroup="0" width="406">
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="31" name="field77" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Expense" groupName="" fontColor="rgba(0,0,0,255)" top="46" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="156" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field78" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="S.No" groupName="" fontColor="rgba(0,0,0,255)" top="46" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="31" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="186" name="field79" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Remarks" groupName="" fontColor="rgba(0,0,0,255)" top="46" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="136" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="321" name="field80" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Amount" groupName="" fontColor="rgba(0,0,0,255)" top="46" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="301" name="field76" fontFamily="Arial Black" borderTop="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_amt]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="104" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="1" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field75" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Total Collection : " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="301" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field85" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Expense Details" groupName="" fontColor="rgba(0,0,0,255)" top="26" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="404" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="20"/>
    </ReportBand>
    <ReportBand type="MasterData" startNewPage="0" bandNo="2" name="MasterDataBand2" dataSourceName="" height="26" groupingField="" startNewNumeration="0" width="406">
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="321" name="field81" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[exp_amount]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="84" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="186" name="field82" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[exp_detail]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="136" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field83" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="&lt;LineNo>" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="31" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="31" name="field84" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[ledger_tname]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="" fontSize="9" input_format="" rotate="0" width="156" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
    </ReportBand>
    <ReportBand type="MasterHeader" bandNo="3" name="MasterHeaderBand3" height="44" showInGroup="0" width="406">
      <TContainerField textWrap="1" printing="[denom_amount] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field7" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Denomination Details :" groupName="" fontColor="rgba(0,0,0,255)" top="25" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="271" fontUnderline="0" borderBottom="rgba(0,0,0,255)" height="20"/>
      <TContainerField textWrap="1" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="1" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field45" fontFamily="Arial" borderTop="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="Total Expenses : " groupName="" fontColor="rgba(0,0,0,255)" top="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="9" input_format="" rotate="0" width="301" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="[colln_exp] > 0?1:0" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="301" name="field46" fontFamily="Arial Black" borderTop="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[colln_exp]" groupName="" fontColor="rgba(0,0,0,255)" top="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N#,###.##2" fontSize="9" input_format="" rotate="0" width="104" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
    </ReportBand>
    <ReportBand type="MasterData" startNewPage="0" bandNo="3" name="MasterDataBand3" dataSourceName="" height="25" groupingField="" startNewNumeration="0" width="406">
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hCenter" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="151" name="field47" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value=" = " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="" fontSize="10" input_format="" rotate="0" width="26" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hLeft" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="101" name="field48" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[denom_count]" groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N# ###.##2" fontSize="10" input_format="" rotate="0" width="51" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="1" name="field49" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[denom_name]     X     " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" format="N" fontSize="10" input_format="" rotate="0" width="101" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
      <TContainerField textWrap="0" printing="1" borderStyle="solid" borderColor="rgba(0,0,0,255)" aligmentH="hRight" fontBold="0" borderWidth="2px" ZValue="11" renderingMode="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" left="176" name="field50" fontFamily="Arial" borderTop="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" type="label" highlighting="" autoHeight="0" fontItalic="0" value="[denom_amount] " groupName="" fontColor="rgba(0,0,0,255)" top="1" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" format="N#,###.##2" fontSize="10" input_format="" rotate="0" width="96" fontUnderline="0" borderBottom="rgba(255,255,255,255)" height="25"/>
    </ReportBand>
  </Report>
</Reports>
$$, $$SELECT to_char(LC.colln_date::date, 'dd-MM-yy') AS colln_date, LC.colln_type, SUM(LC.colln_count) AS colln_count, SUM(LC.colln_amt) AS colln_amt, SUM(LC.colln_exp) AS colln_exp, SUM(LC.colln_cash) AS colln_cash, SUM(LC.colln_cheque) AS colln_cheque, SUM(LC.colln_bank) AS colln_bank, SUM(LC.colln_cash-LC.colln_exp) AS net_cash, USR.user_name, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(LC.colln_emp)) AS salesman, string_agg(LC.colln_no::text, ',') AS colln_no FROM public.line_colln LC INNER JOIN public.users_list USR ON USR.user_id = LC.colln_user WHERE LC.colln_no IN (icolln_no) GROUP BY USR.user_name, LC.colln_emp, LC.colln_date::date, LC.colln_counter, LC.colln_type, USR.user_name;$$, true, true, true);
INSERT INTO public.printing_group_style(
	pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, 
	pstyl_sql, pstyl_preview, pstyl_status, pstyl_default)
	VALUES(3, 4, $$4 Inch Thermal Session Approvel$$, $$120 mm$$, $$Graphics$$, $$Roll Paper$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" borderStyle="solid" marginsTop="0" watermark="0" marginsBottom="0" pageNo="1" pageFormat="A4" marginsLeft="0" borderWidth="1" borderColor="" watermarkPixmap="" pageHeight="1188" marginsRight="0" orientation="0" watermarkOpacity="0.5" pageWidth="426">
    <ReportBand height="414" name="PageHeaderBand1" type="PageHeader" bandNo="1" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_sr_no]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="116" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field2" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="80" format="N" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Session No" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="76" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field1" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="================ Session Approvel Receipt ================" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="14" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field25" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="27" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[comp_tname]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="21" fontFamily="Noto Sans Tamil Cond" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field131" fontSize="12" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="1" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cashier" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="76" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field6" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [user_name]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="116" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field7" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="80" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_counter]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="116" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field8" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="80" format="" borderColor="rgba(0,0,0,255)" top="89" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Counter" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="76" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field9" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="89" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Start" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="46" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field10" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="200" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_start_date]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="156" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field11" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="245" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_end_date]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="156" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field12" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="245" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="End" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="46" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field13" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="200" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Pay Out's" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field51" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[cash_out]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field52" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[cash_in]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field53" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Pay In's" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field54" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Total" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field55" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="207" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[expected]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field56" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="207" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_cl_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field57" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="229" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Received Cash" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field58" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="229" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Short/Excess" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field59" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="251" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_cash_diff]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field61" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="251" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sales_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field49" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="141" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cash Sales" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field50" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="141" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_cash_rxdby]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="314" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field3" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="86" format="" borderColor="rgba(0,0,0,255)" top="322" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Notes" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="86" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field4" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="344" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Collected By" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="86" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field5" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="322" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [sess_notes]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="314" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field14" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="86" format="" borderColor="rgba(0,0,0,255)" top="344" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Printed On : [print_time]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field15" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="369" printing="1" fontItalic="1" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[status_text]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="201" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field16" fontSize="12" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(255,255,255,255)" type="label" input_format="" left="90" format="" borderColor="rgba(0,0,0,255)" top="282" printing="1" fontItalic="0" backgroundColor="rgba(46,52,54,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Opening Cash" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field17" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="119" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[sess_op_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field18" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="119" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
  </Report>
</Reports>
$$, $$WITH TENDER_SUM AS ( SELECT SUM(CASE WHEN TNDR.atd_tndr_type = 1 AND TNDR.atd_vchr_code = 5 THEN TNDR.atd_total_amt ELSE 0 END) AS sales_cash, SUM(CASE WHEN TNDR.atd_tndr_type = 1 AND TNDR.atd_vchr_code = 6 THEN -TNDR.atd_total_amt ELSE 0 END) AS return_cash FROM public.acc_sess_tenders TNDR WHERE TNDR.atd_acc_year = 'iacc_year' AND TNDR.atd_branch_id = ibranch_id AND TNDR.atd_tenant_id = itenant_id AND TNDR.atd_sess_id = isession_id AND TNDR.atd_status = true ), PAY_SUM AS ( SELECT COALESCE(SUM(CASE WHEN spay_pay_type = 'Cash Out' THEN -spay_pay_amt ELSE 0 END), 0) AS cash_out, COALESCE(SUM(CASE WHEN spay_pay_type = 'Cash In' THEN spay_pay_amt ELSE 0 END),0) AS cash_in FROM public.pos_sess_pays WHERE spay_branch_id = ibranch_id AND spay_tenant_id = itenant_id AND spay_sess_id = isession_id AND spay_status = true ) SELECT PS.sess_sr_no, USR.user_name, PS.sess_counter, to_char(PS.sess_start_date, 'dd-MM-yyyy hh:mi AM') AS sess_start_date, to_char(PS.sess_end_date, 'dd-MM-yyyy hh:mi AM') AS sess_end_date, TNDR.sales_cash, TNDR.return_cash, PS.sess_op_cash, SPAY.cash_out, SPAY.cash_in, (PS.sess_op_cash + TNDR.sales_cash - SPAY.cash_out + SPAY.cash_in) AS expected, PS.sess_cl_cash, PS.sess_cash_diff, PS.sess_other_diff, PS.sess_notes, PS.sess_cash_rxdby, CASE WHEN PS.sess_appvd THEN 'Approved' WHEN PS.sess_reconciled THEN 'Not Counted' WHEN PS.sess_status = false THEN 'Closed' WHEN PS.sess_status = true THEN 'Active' END AS status_text,to_char(now(), 'dd-MM-yyyy hh:mi AM') AS print_time, COMP.comp_tname FROM public.pos_sess_logs PS INNER JOIN public.companys COMP ON COMP.comp_id = 1 INNER JOIN public.users_list USR ON USR.user_id = PS.sess_user_id LEFT JOIN TENDER_SUM TNDR ON TRUE LEFT JOIN PAY_SUM SPAY ON TRUE WHERE PS.sess_branch_id = ibranch_id AND PS.sess_tenant_id = itenant_id AND PS.sess_id = isession_id;$$, true, true, true);
INSERT INTO public.printing_group_style(
	pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, 
	pstyl_sql, pstyl_preview, pstyl_status, pstyl_default)
	VALUES(4, 3, $$4 Inch Thermal Collection Approvel$$, $$120 mm$$, $$Graphics$$, $$Roll Paper$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" borderStyle="solid" marginsTop="0" watermark="0" marginsBottom="0" pageNo="1" pageFormat="A4" marginsLeft="0" borderWidth="1" borderColor="" watermarkPixmap="" pageHeight="1188" marginsRight="0" orientation="0" watermarkOpacity="0.5" pageWidth="426">
    <ReportBand height="400" name="PageHeaderBand1" type="PageHeader" bandNo="1" width="426">
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [colln_type]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="136" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field2" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="66" format="N" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Type" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="66" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field1" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="================ Collection Approvel Receipt ================" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="14" fontFamily="Tahoma [MS  ]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field25" fontSize="10" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="27" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[comp_tname]" borderRight="rgba(255,255,255,255)" borderWidth="2px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="21" fontFamily="Noto Sans Tamil Cond" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field131" fontSize="12" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="1" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Beat" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="66" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field6" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [colln_beat]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="171" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field7" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="66" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [salesman]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="171" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field8" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="66" format="" borderColor="rgba(0,0,0,255)" top="89" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Salesman" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="66" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field9" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="89" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Date" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="51" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field10" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="236" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [colln_date]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="112" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field11" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="286" format="" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Bank Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field51" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="146" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[colln_bank]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field52" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="146" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[net_cash]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field53" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="173" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cash Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field54" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="173" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="[colln_cheque]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="249" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field49" fontSize="11" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="151" format="N#,###.##2" borderColor="rgba(0,0,0,255)" top="119" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cheque Amount" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="151" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="27" fontFamily="Tahoma [MS]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field50" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="119" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [colln_rxd_by]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="319" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field3" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="81" format="" borderColor="rgba(0,0,0,255)" top="260" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Notes" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="81" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field4" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="282" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Collected By" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="81" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field5" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="260" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [colln_remarks]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="319" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field14" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="81" format="" borderColor="rgba(0,0,0,255)" top="282" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Printed On : [print_time]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field15" fontSize="10" groupName="" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="325" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="1" ZValue="11" textWrap="0" value="[status_text]" borderRight="rgba(0,0,0,255)" borderWidth="1px" width="251" borderBottom="rgba(0,0,0,255)" rotate="0" autoHeight="0" highlighting="" height="30" fontFamily="Tahoma [MS  ]" borderTop="rgba(0,0,0,255)" aligmentV="vCenter" borderLeft="rgba(0,0,0,255)" fontStrikeout="0" name="field16" fontSize="12" groupName="" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(255,255,255,255)" type="label" input_format="" left="75" format="" borderColor="rgba(0,0,0,255)" top="208" printing="1" fontItalic="0" backgroundColor="rgba(46,52,54,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="Cashier" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="51" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field12" fontSize="10" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="236" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value=": [user_name]" borderRight="rgba(255,255,255,255)" borderWidth="1px" width="112" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="22" fontFamily="Tahoma [MS]" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field13" fontSize="11" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="286" format="" borderColor="rgba(0,0,0,255)" top="67" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
      <TContainerField borderStyle="solid" fontBold="0" ZValue="11" textWrap="0" value="." borderRight="rgba(255,255,255,255)" borderWidth="1px" width="399" borderBottom="rgba(255,255,255,255)" rotate="0" autoHeight="0" highlighting="" height="20" fontFamily="Arial" borderTop="rgba(255,255,255,255)" aligmentV="vCenter" borderLeft="rgba(255,255,255,255)" fontStrikeout="0" name="field17" fontSize="12" groupName="" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" input_format="" left="1" format="" borderColor="rgba(0,0,0,255)" top="380" printing="1" fontItalic="0" backgroundColor="rgba(255,255,255,255)" renderingMode="0"/>
    </ReportBand>
  </Report>
</Reports>
$$, $$SELECT to_char(LC.colln_date::date, 'dd-MM-yyyy') AS colln_date, LC.colln_type, SUM(LC.colln_count) AS colln_count, SUM(LC.colln_amt) AS colln_amt, SUM(LC.colln_cash) AS colln_cash, SUM(LC.colln_cheque) AS colln_cheque, SUM(LC.colln_bank) AS colln_bank, SUM(LC.colln_exp) AS colln_exp, SUM(LC.colln_cash-LC.colln_exp) AS net_cash, USR.user_name, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(LC.colln_emp)) AS salesman, LC.colln_rxd_by, LC.colln_remarks, AREA.area_name AS colln_beat, to_char(now(), 'dd-MM-yyyy hh:mi AM') AS print_time, CASE WHEN LC.colln_apvd THEN 'Approved' WHEN LC.colln_cancelled THEN 'Canceled' WHEN LC.colln_reconciled THEN 'Not Counted' ELSE 'Pending' END AS status_text, COMP.comp_tname FROM public.line_colln LC 
INNER JOIN public.companys COMP ON COMP.comp_id = 1
INNER JOIN public.users_list USR ON USR.user_id = LC.colln_user LEFT JOIN public.area_master AREA ON AREA.area_id = LC.colln_beat WHERE LC.colln_no IN (icolln_no) GROUP BY USR.user_name, LC.colln_emp, LC.colln_date::date, LC.colln_counter, LC.colln_type, LC.colln_rxd_by, LC.colln_apvd, LC.colln_cancelled, LC.colln_reconciled, LC.colln_remarks, AREA.area_name, COMP.comp_tname;
$$, true, true, true);	  
		 
--printing_style_sql
INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (1, 1, 1, $$SELECT 
		sdn_sr_no, sdn_denom, sdn_count, sdn_amount			
FROM 
	public.pos_sess_denom 
WHERE 
	sdn_status = true AND sdn_branch_id = ibranch_id AND sdn_tenant_id = itenant_id AND sdn_sess_id = isession_id
ORDER BY
	sdn_sr_no;$$, true);
	
INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (2, 1, 2, $$SELECT 
	TM.tender_name, COUNT(AST.*)AS tndr_count, SUM(AST.atd_total_amt) AS tndr_amt
FROM 
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE 
	AST.atd_status = true AND AST.atd_branch_id = ibranch_id AND AST.atd_tenant_id = itenant_id
	AND AST.atd_sess_id = isession_id AND AST.atd_tndr_type != 1
GROUP BY
	AST.atd_tndr_id, TM.tender_name
ORDER BY
	AST.atd_tndr_id;$$, true);
	
INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (3, 1, 3, $$SELECT 
	spay_pay_no, spay_exp_type, spay_pay_amt, spay_pay_notes
FROM
	public.pos_sess_pays
WHERE
	spay_status = true AND spay_branch_id = ibranch_id AND spay_tenant_id = itenant_id AND spay_sess_id = isession_id	
ORDER BY
	spay_pay_no;$$, true);

INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (4, 2, 1, $$SELECT 	
	LCD.cust_rowno, CUST.cust_tname, CUST.cust_tadd2, LCD.receipt_amount, LCD.disc_amount, UPPER(SUBSTR(LCD.payment_mode,1,4)) AS payment_mode, LCD.cheque_no, LCD.cheque_date, LCD.remarks
FROM 
	public.line_colln_detail LCD	
	INNER JOIN public.customers CUST ON CUST.cust_id = LCD.customer_id
WHERE 
	LCD.colln_no IN(icolln_no)
ORDER BY
	LCD.payment_mode, LCD.cust_rowno;$$, true);
	
INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (5, 2, 2, $$SELECT 	
	LGR.ledger_tname, LCE.exp_amount, LCE.exp_detail
FROM 
	public.line_colln_exp LCE 	
	INNER JOIN acc_ledgers LGR ON LGR.ledger_code = LCE.exp_lgrcod
WHERE 
	LCE.colln_no IN(icolln_no);$$, true);
	
INSERT INTO public.printing_style_sql(pssql_id, pssql_style_id, pssql_slno, pssql_sql, pssql_status) 
VALUES (6, 2, 3, $$SELECT 	
	denom_name, denom_count, denom_amount
FROM 
	public.line_colln_denom	
WHERE 
	colln_no IN(icolln_no);$$, true);
	
	
    
