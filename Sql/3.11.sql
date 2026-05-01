--add table line_colln_list
CREATE TABLE public.line_colln_list
(
    clst_det_no bigserial NOT NULL,
    clst_branch_id integer NOT NULL,
    clst_comp_id integer NOT NULL,
    clst_acc_year character(9) COLLATE pg_catalog."default",
    clst_coll_no bigint NOT NULL,
    clst_coll_date timestamp without time zone NOT NULL,
    clst_coll_emp bigint[] NOT NULL,
    clst_cust_slno integer NOT NULL,
    clst_cust_id bigint NOT NULL,
    clst_pay_mode character varying COLLATE pg_catalog."default" NOT NULL,
    clst_pay_ledger bigint NOT NULL,
    clst_coll_amt numeric(15,2) NOT NULL,
    clst_adv_amt numeric(15,2) NOT NULL,
    clst_disc_amt numeric(15,2) DEFAULT 0.0,
    clst_coll_notes character varying COLLATE pg_catalog."default",
    clst_json_data json NOT NULL,
    clst_user_id integer NOT NULL,
    clst_user_name character varying COLLATE pg_catalog."default",
    clst_counter character varying COLLATE pg_catalog."default",
    clst_status boolean NOT NULL,
    clst_device_type character varying COLLATE pg_catalog."default",
    clst_updated_at timestamp without time zone DEFAULT now(),
    CONSTRAINT pkey_clst_det_no PRIMARY KEY (clst_det_no),
    CONSTRAINT fkey_clst_colln_no FOREIGN KEY (clst_coll_no)
        REFERENCES public.line_colln (colln_no) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.line_colln_list
    OWNER to postgres;
-- Index: idx_clst_colln_det_no

-- DROP INDEX public.idx_clst_colln_det_no;

CREATE UNIQUE INDEX idx_clst_colln_det_no
    ON public.line_colln_list USING btree
    (clst_det_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_clst_colln_no

-- DROP INDEX public.idx_clst_colln_no;

CREATE INDEX idx_clst_colln_no
    ON public.line_colln_list USING btree
    (clst_coll_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
--add report 814
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (814, $$Approval Dash (Collection Detail)$$, null, $$SELECT
	CLN.clst_det_no,
	CASE WHEN CLN.clst_status = true THEN 'Not Synced' ELSE 'Synced' END,
	CLN.clst_coll_date,
	CUS.cust_ename,
	CUS.cust_eadd2,
	CLN.clst_coll_amt,
	CLN.clst_pay_mode
FROM
	public.line_colln_list CLN
	INNER JOIN public.customers CUS ON CUS.cust_id = CLN.clst_cust_id
WHERE
	CLN.clst_coll_no IN (:icolln_no)
ORDER BY
	CLN.clst_coll_date,
	CLN.clst_status = true;$$, $$QtRPT$$, NULL, -1, $$Ascending$$, true, NULL);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	1,	$$Text$$,	$$Status$$,	10.754,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	2,	$$DateTime$$,	$$Time$$,	12.771,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	3,	$$Text$$,	$$Customer$$,	20.015,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	4,	$$Text$$,	$$Place$$,	15.385,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	5,	$$NumericTS$$,	$$Amount$$,	14.339,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	814,	6,	$$Text$$,	$$Mode$$,	24.645,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	


INSERT INTO public.acc_voucher_trxs(
	avt_branch_id, avt_tenant_id, avt_comp_id, avt_acc_year, avt_sess_id, avt_exp_type, avt_vchr_type, avt_vchr_no, avt_vchr_date, avt_bill_date, avt_vchr_refno, avt_bill_refno, avt_user_refno, avt_employee_id, avt_tender_id, avt_tender_type, avt_pay_mode, avt_adj_mode, avt_vchr_amount, avt_adv_amount, avt_tds_amount, avt_lgr_code, avt_opplgr_code, avt_pay_notes, avt_bank_refno, avt_bank_name, avt_bank_accno, avt_bank_ifsc, avt_user_id, avt_pay_status, avt_act_history, avt_created_on, avt_created_by, avt_updated_on, avt_updated_by, avt_refund_amt, avt_print_count, avt_counter, avt_device_type, avt_wapp_status, avt_sms_status)
	(SELECT 1, 0, company_id, acc_year, 0, null, voucher_code, voucher_no, voucher_date, voucher_date, voucher_refno, voucher_refno, user_refno,
	 	employee_id, 0, 0, CONCAT(payment_mode, ' - ', voucher_amount::numeric(15, 2)), adjust_mode, voucher_amount, advance_amount, tds_amount,
	 	ledger_code, opp_ledger_code, remarks, null, null, null, null, user_id, status, null, null, null, null, null, 0, 0, null, 'PC', 'N', 'N'
	FROM public.acc_voucher_detail
	WHERE voucher_code = 2);
	
INSERT INTO public.acc_sess_tenders(
	atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code, atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger, atd_tndr_amt,
	atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_card_bank, atd_card_no, atd_card_expiry, atd_card_refno, atd_user_id, atd_counter, atd_status, atd_appvd, atd_notes, created_on, created_by, modified_on, modified_by)
	(SELECT company_id, 1, 0, acc_year, 0, voucher_code, voucher_no, voucher_date, voucher_refno, ledger_code,
	 CASE WHEN payment_mode = 'Cash' THEN 1 WHEN payment_mode = 'Cheque' THEN 2 ELSE 9 END,
	 CASE WHEN payment_mode = 'Cash' THEN (SELECT tender_id FROM public.tender_master WHERE tender_type = 1 LIMIT 1)
	 	  WHEN payment_mode = 'Cheque' THEN (SELECT tender_id FROM public.tender_master WHERE tender_type = 2 LIMIT 1)
	 	  ELSE (SELECT tender_id FROM public.tender_master WHERE tender_type = 9 LIMIT 1)
	 END,
	 opp_ledger_code, voucher_amount, 0, 0, voucher_amount, 0, null, cheque_no, cheque_date, bank_refno, user_id, null, status, false, null, null, null, null, null
		FROM public.acc_voucher_detail
		WHERE voucher_code = 2);
		
		
INSERT INTO public.line_colln_list(
	clst_branch_id, clst_comp_id, clst_acc_year, clst_coll_no, clst_coll_date, clst_coll_emp, clst_cust_slno, clst_cust_id, clst_pay_mode, clst_pay_ledger, clst_coll_amt, clst_adv_amt, clst_disc_amt, clst_coll_notes, clst_json_data, clst_user_id, clst_user_name, clst_counter, clst_status, clst_device_type, clst_updated_at)
	(SELECT 1, LCD.company_id, null, LCD.colln_no, LCD.colln_date, LCD.colln_emp, LCD.cust_rowno, LCD.customer_id, CONCAT(LCD.payment_mode,' - ', LCD.receipt_amount::numeric(15, 2)),
	 LCD.opp_ledger, LCD.receipt_amount, 0, 0, LCD.remarks, '{}'::json, LC.colln_user, null, LC.colln_counter, LCD.status, 'Mobile', null
	FROM public.line_colln_detail LCD
		 INNER JOIN public.line_colln LC ON LC.colln_no = LCD.colln_no);
		
		
DELETE FROM public.user_menus WHERE menu_id = 221;
DELETE FROM public.menu_master WHERE menu_id = 221;		


--function fx_line_collection
CREATE OR REPLACE FUNCTION app_utils.fx_line_collection(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	icolln_no bigint DEFAULT NULL::bigint,
	icolln_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icolln_type character varying DEFAULT NULL::character varying,
	icolln_beat integer DEFAULT NULL::integer,
	icolln_amt numeric DEFAULT NULL::numeric,
	icolln_emp character varying DEFAULT NULL::character varying,
	icolln_exp numeric DEFAULT NULL::numeric,
	icolln_cash numeric DEFAULT NULL::numeric,
	icolln_user integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	icolln_counter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	icolln_count integer DEFAULT NULL::integer,
	ijson_data json DEFAULT NULL::json,
	idevice_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE
	icursor REFCURSOR DEFAULT 'cursor';
	rcddate TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL;
	jobj JSONB;
	jdetail JSONB;
	temprow RECORD;
	tmp_det_no BIGINT;
	

BEGIN
	IF (iflag = 1) THEN 		--auto adjust config	
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 96;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 2) THEN		--account detail
		OPEN icursor FOR
		SELECT LGR.ledger_tname, LGR.ledger_ename, LGR.ledger_eadd2, LGR.ledger_tadd2, BAL.balance
			FROM public.acc_ledgers LGR
				 LEFT JOIN LATERAL (
					 SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
						FROM public.acc_vouchers
						WHERE branch_id = ibranch_id
							AND acc_year = iacc_year
							AND ledger_code = icolln_no
							AND ((iregional = TRUE AND company_id > 0) OR (iregional = FALSE AND company_id = icolln_beat))
				 ) BAL ON TRUE
			WHERE LGR.ledger_code = icolln_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN			--save collection
		INSERT INTO public.line_colln(
			colln_date, colln_beat, colln_amt, colln_emp, colln_exp, colln_cash, colln_user, colln_counter, colln_status, colln_type,
			colln_count, colln_sync_date, colln_sync_user, colln_apvd, colln_jsdata)
			VALUES (icolln_date, icolln_beat, icolln_amt, string_to_array(icolln_emp,',')::int[], icolln_exp, icolln_cash,  icolln_user,
					icolln_counter, iregional, icolln_type, icolln_count,
					NULL, --CASE WHEN iregional = false THEN NOW() ELSE NULL END,
				    NULL, --CASE WHEN iregional = false THEN icolln_user ELSE NULL END,
				    false, --CASE WHEN iregional = false THEN true ELSE false END,
					ijson_data)
				RETURNING colln_no INTO icolln_no;
				
		jobj := ijson_data->'JsonData';
		FOR jdetail IN SELECT * FROM jsonb_array_elements(jobj::JSONB)
		LOOP
			INSERT INTO public.line_colln_list(
				clst_branch_id, clst_comp_id, clst_acc_year, clst_coll_no, clst_coll_date, clst_coll_emp, clst_cust_slno, clst_cust_id,
				clst_pay_mode, clst_pay_ledger, clst_coll_amt, clst_adv_amt, clst_disc_amt, clst_coll_notes, clst_json_data, clst_user_id,
				clst_user_name, clst_counter, clst_status, clst_device_type)
				VALUES (ibranch_id, (jdetail->>'CompId')::INT, iacc_year, icolln_no, icolln_date, string_to_array(icolln_emp,',')::int[],
						(jdetail->>'RowNo')::INT, (jdetail->>'CustId')::BIGINT, (jdetail->>'PayMode'), (jdetail->>'PayAcc')::BIGINT,
						(jdetail->>'RctAmount')::NUMERIC, (jdetail->>'AdvAmount')::NUMERIC, (jdetail->>'DiscAmount')::NUMERIC,
						(jdetail->>'Notes'), (jdetail->>'ReceiptJson')::JSON, icolln_user, iuser_name, icolln_counter, true, idevice_type)
					RETURNING clst_det_no INTO tmp_det_no;
						
			--upadte json data
			UPDATE public.line_colln_list i
SET clst_json_data = jsonb_set(
    i.clst_json_data::jsonb,
    '{InvoiceJson}',
    (
        SELECT jsonb_agg(
            CASE
                WHEN (elem ->> 'OrginVoucher')::bigint = 0 AND s.voucher_no IS NOT NULL
                THEN jsonb_set(
                        jsonb_set(
                            jsonb_set(elem, '{OrginVoucher}', to_jsonb(s.voucher_no::bigint)),
                            '{BillRefNo}', to_jsonb(s.bill_refno)
                        ),
                        '{VchRefNo}', to_jsonb(s.bill_refno)
                    )
                ELSE elem
            END
        )
        FROM jsonb_array_elements(i.clst_json_data::jsonb -> 'InvoiceJson') WITH ORDINALITY AS ord(elem, idx)
        LEFT JOIN LATERAL (
            SELECT voucher_no, bill_refno
            FROM public.sales
            WHERE company_id = i.clst_comp_id
              AND acc_year = i.clst_acc_year
              AND sale_cust_id = i.clst_cust_id
              AND bill_amt = (ord.elem ->> 'BillAmount')::numeric
            LIMIT 1
        ) s ON TRUE
    )
)
WHERE i.clst_det_no = tmp_det_no
  AND EXISTS (
    SELECT 1
    FROM jsonb_array_elements(i.clst_json_data::jsonb -> 'InvoiceJson') AS elem
    WHERE (elem ->> 'OrginVoucher')::bigint = 0
  );
			
		END LOOP;
		
		jobj := ijson_data->'DenomJson';
		FOR jdetail IN SELECT * FROM jsonb_array_elements(jobj::JSONB)
		LOOP
			INSERT INTO public.line_colln_denom(
				colln_no, denom_name, denom_count, denom_amount, denom_status)
				VALUES (icolln_no, (jdetail->>'Name'), (jdetail->>'Count')::NUMERIC, (jdetail->>'Amount')::NUMERIC, iregional);
		END LOOP;
		
		OPEN icursor FOR
		SELECT icolln_no AS colln_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) THEN			--receipt approval
		rcddate := (SELECT current_timestamp FROM public.configs WHERE conf_id = 98 AND conf_value = 'Current Date');
		
		FOR temprow IN
			SELECT * FROM public.line_colln_list WHERE clst_coll_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND clst_status = true
    	LOOP
			rcddate := coalesce(rcddate, temprow.clst_coll_date);
			
			PERFORM app_utils.fx_customer_receipt(
				iflag=>5,
				ibranch_id=>temprow.clst_branch_id,
				itenant_id=>0,
				iacc_year=>iacc_year,	--input argument
				icompany_id=>temprow.clst_comp_id,
				ivoucher_no=>0,
				ivoucher_date=>rcddate,
				ibill_date=>rcddate,
				ivoucher_refno=>'',
				iuser_refno=>'',
				iemployee_id=>array_to_string(temprow.clst_coll_emp,','),
				iledger_code=>temprow.clst_cust_id,
				iopp_ledger_code=>temprow.clst_pay_ledger,
				ivoucher_amount=>temprow.clst_coll_amt,
				iadvance_amount=>temprow.clst_adv_amt,
				itds_amount=>0.00,
				irefund_amt=>0.00,
				ipayment_mode=>temprow.clst_pay_mode,
				iremarks=>temprow.clst_coll_notes,
				ijson_data=>temprow.clst_json_data,
				iuser_id=>temprow.clst_user_id,
				icounter=>temprow.clst_counter,
				isession_id=>icompany_id,		--input argument
				ilog_remarks=>'',
				iweb_rctid=>temprow.clst_det_no,
				iuser_name=>temprow.clst_user_name);
			CLOSE icursor;
		END LOOP;
		
		UPDATE public.line_colln
			SET colln_status = false,
				colln_sync_date = NOW(),
				colln_sync_user = icolln_user,
				colln_apvd = true,
				colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = icolln_type,
				colln_remarks = iuser_name,
				colln_log = concat(colln_log, E'\n', idevice_type)
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		UPDATE public.line_colln_list
			SET clst_status = false
			WHERE clst_coll_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 6) THEN				--select collection detail nos
		OPEN icursor FOR
		SELECT array_to_string(array_agg(clst_det_no),',') AS colln_no
			FROM public.line_colln_list
			WHERE clst_coll_no = ANY(string_to_array(icolln_emp,',')::bigint[])
				  AND clst_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN				--cancel pending approvals
		UPDATE public.line_colln
			SET colln_cancelled = true,
				colln_log = CONCAT(colln_log, E'\n', idevice_type)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		--UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user, colln_remarks = 'Cancelled by user' WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_detail SET status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		--UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	/*ELSIF (iflag = 8)	--approve financial payments
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_exp WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND exp_status = true
    	LOOP
			SELECT colln_exp, colln_exp_xml INTO icolln_exp, idevice_type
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
											ivoucherxml:=idevice_type,
											iuser_id:=icolln_user,
											icounter:=icolln_counter);
			CLOSE icursor;
			
			UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = temprow.colln_no;
			UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = temprow.colln_no;
		END LOOP;
	
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;*/
		
	ELSIF (iflag = 9) THEN			--select colln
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
		
	ELSIF (iflag = 10) THEN				--only cash collected not counted	
		UPDATE public.line_colln
			SET colln_reconciled = true,
				colln_short_discr = icolln_exp,
				colln_rxd_by = icolln_counter,
				colln_remarks = idevice_type,
				colln_log = CONCAT(colln_log, E'\n', iuser_name)
			WHERE
				colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11) THEN				--approve line colln for validate & approval	
		UPDATE public.line_colln
			SET colln_apvd = case when colln_status = true then false else true end,
				colln_reconciled = true,
				colln_log = concat(colln_log, E'\n', icolln_counter),
				colln_rxd_by = icolln_counter,
				colln_remarks = idevice_type
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12) THEN				--select denom	
		OPEN icursor FOR
		SELECT denom_name, denom_count, denom_amount
			FROM public.line_colln_denom
			WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[])
			ORDER BY denom_name::numeric DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13) THEN				--select log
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
		
	ELSIF (iflag = 14) THEN				--select 
		OPEN icursor FOR
		SELECT TM.tender_name, LGR.ledger_ename, TT.type_description,
				SUM((dat.elem ->> 'Total')::numeric) AS atd_total_amt
			FROM
				public.line_colln_list i,
 	 			jsonb_array_elements(i.clst_json_data::jsonb -> 'TenderJson') AS dat(elem)
	 			INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = (dat.elem ->> 'Lgr')::BIGINT
	 			INNER JOIN public.tender_master TM ON TM.tender_id = (dat.elem ->> 'Id')::INT
	 			INNER JOIN public.tender_types TT ON TT.type_id = TM.tender_type
			WHERE
				i.clst_coll_no = ANY(string_to_array(icolln_emp,',')::bigint[])
			GROUP BY
				TM.tender_name, LGR.ledger_ename, TT.type_description;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--function fx_customer_receipt
DROP FUNCTION app_utils.fx_customer_receipt;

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
						item->>'Bank', item->>'CardNo', NULLIF(item ->> 'Date', '')::DATE, NULL, NULL, NULL, NULL, 'N',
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

