

INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (109, $$Default Tender Id in Bill wise Receipt$$, (SELECT tender_id FROM public.tender_master WHERE tender_type = 1 LIMIT 1));
	
	
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (141, 567, $$lblBarcode$$, 3, false, $$Barcode$$, NULL);	
	
	
ALTER TABLE public.inv_hold_list
    ADD COLUMN hld_session bigint;	
	
	


INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style, sort_order)
	VALUES (51, $$F-Sal$$, $$Financial Sales$$, null, null, $$N$$, null, null);
	
--create app_utils.fm_common_calls	
CREATE OR REPLACE FUNCTION app_utils.fm_common_calls(
	iflag integer,
	istr_param1 character varying DEFAULT NULL::character varying,
	istr_param2 character varying DEFAULT NULL::character varying,
	istr_param3 character varying DEFAULT NULL::character varying,
	istr_param4 character varying DEFAULT NULL::character varying,
	istr_param5 character varying DEFAULT NULL::character varying,
	iint_param1 integer DEFAULT NULL::integer,
	iint_param2 integer DEFAULT NULL::integer,
	iint_param3 integer DEFAULT NULL::integer,
	iint_param4 integer DEFAULT NULL::integer,
	iint_param5 integer DEFAULT NULL::integer,
	idbl_param1 numeric DEFAULT NULL::numeric,
	idbl_param2 numeric DEFAULT NULL::numeric,
	idbl_param3 numeric DEFAULT NULL::numeric,
	idbl_param4 numeric DEFAULT NULL::numeric,
	idbl_param5 numeric DEFAULT NULL::numeric,
	ibol_param1 boolean DEFAULT NULL::boolean,
	ibol_param2 boolean DEFAULT NULL::boolean,
	ibol_param3 boolean DEFAULT NULL::boolean,
	ibol_param4 boolean DEFAULT NULL::boolean,
	idat_param1 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param2 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param3 timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idat_param4 timestamp without time zone DEFAULT NULL::timestamp without time zone)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN	
	IF (iflag = 1) THEN		--previous transaction
		OPEN icursor FOR
		SELECT MAX(trans_id) AS voucher_no
			FROM public.acc_voucher_header
			WHERE branch_id = iint_param1
  				  AND company_id = iint_param2
  				  AND acc_year = istr_param1
  				  AND voucher_code = iint_param3
  				  AND status = true
  				  AND (iint_param4 <= 0 OR trans_id < iint_param4);
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 2)	--next transaction
	THEN
		OPEN icursor FOR
		SELECT MAX(trans_id) AS voucher_no
			FROM public.acc_voucher_header
			WHERE branch_id = iint_param1
  				  AND company_id = iint_param2
  				  AND acc_year = istr_param1
  				  AND voucher_code = iint_param3
				  AND trans_id > iint_param4
  				  AND status = true;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;



--add print group list if not exists
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (1, $$Collection Detail$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (2, $$Session Settlement$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (3, $$Collection Approval Receipt$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (4, $$Session Approval Receipt$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (5, $$Salesman Collection$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (6, $$Loyalty Redemption$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (7, $$Dairy - Payment$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (8, $$Bill wise Receipt$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (9, $$Sales Bill$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (10, $$Delivery Slip$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (11, $$Godown Delivery Slip$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (12, $$Fin Expenses$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (13, $$Visiting Card$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (14, $$Sales Order$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (15, $$Till Cash In / Out$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	
INSERT INTO public.printing_group_list(
	pgrp_id, pgrp_name, pgrp_style_id, pgrp_status, created_on, created_by, modified_on, modified_by)
	VALUES (16, $$Sales Delivery Challan$$, null, true, null, null, null, null) ON CONFLICT (pgrp_id) DO NOTHING;
	


--change report query of 616
update public.grid_details set grid_sql = $$SELECT
	ITEM.item_id, ITEM.item_tname, WOD.order_qty, UNIT.unit_desc, WOD.order_price, WOD.max_price
FROM
	web_order_detail WOD	
	INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
	INNER JOIN units UNIT ON UNIT.unit_id = WOD.unit_id
WHERE
	WOD.order_id IN (iorder_id) AND WOD.completed = false AND WOD.canceled = false
ORDER BY
	WOD.detail_id;$$ WHERE grid_id = 616;
	
--function fline_collection
DROP FUNCTION app_utils.fx_line_collection;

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
			  AND sale_date::date = (ord.elem ->> 'BillDate')::date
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


--function public.fcash_book
DROP FUNCTION public.fcash_book;

CREATE OR REPLACE FUNCTION public.fcash_book(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	iledger_code integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --select ledger list
	THEN
		OPEN icursor FOR
		SELECT ledger_code, ledger_ename
			FROM acc_ledgers
			WHERE active_status = true AND status = true AND acc_group = iledger_code --IN (12, 13)
			ORDER BY acc_group DESC, ledger_code;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--get ledger balance
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN AV.voucher_crdr = AG.group_type THEN amount ELSE -amount END) AS balance_amount
			FROM
				acc_vouchers AV
				INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = AV.ledger_code
				INNER JOIN acc_groups AG ON AG.group_id = LEDGER.acc_group
			WHERE
				AV.acc_year = iacc_year AND AV.status = true AND AV.bill_date::date < ifrom_date AND
				CASE WHEN icompany_id = 0 THEN AV.company_id > 0 ELSE AV.company_id = icompany_id END AND
				AV.ledger_code = iledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--get ledger transaction by voucher types
	THEN
		OPEN icursor FOR
		SELECT 0 AS voucher_id, 'Opening Balance' AS voucher_desc, SUM(CASE WHEN AV.voucher_crdr = AG.group_type THEN amount ELSE -amount END) AS balance_amount
			FROM
				acc_vouchers AV
				INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = AV.ledger_code
				INNER JOIN acc_groups AG ON AG.group_id = LEDGER.acc_group
			WHERE
				AV.acc_year = iacc_year AND --AV.status = true AND
				AV.bill_date::date < ifrom_date AND
				CASE WHEN icompany_id = 0 THEN AV.company_id > 0 ELSE AV.company_id = icompany_id END AND
				AV.ledger_code = iledger_code
				
		UNION ALL
		
		SELECT AVT.voucher_id, AVT.voucher_desc, SUM(CASE WHEN AV.voucher_crdr = AG.group_type THEN AV.amount ELSE -AV.amount END) AS balance_amount
			FROM
				acc_vouchers AV
				INNER JOIN acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				INNER JOIN acc_ledgers LEDGER ON LEDGER.ledger_code = AV.ledger_code
				INNER JOIN acc_groups AG ON AG.group_id = LEDGER.acc_group
			WHERE
				AV.acc_year = iacc_year AND --AV.status = true AND
				AV.bill_date::date BETWEEN ifrom_date AND ito_date AND
				CASE WHEN icompany_id = 0 THEN AV.company_id > 0 ELSE AV.company_id = icompany_id END AND
				AV.ledger_code = iledger_code
			GROUP BY
				AVT.voucher_id, AVT.voucher_desc
			ORDER BY
				1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) THEN			--day book detail
		OPEN icursor FOR
		SELECT
    		AV.voucher_no,
			AV.company_id,
    		AV.voucher_date,
    		AV.voucher_refno,
    		AV.bill_refno,
    		AVT.voucher_desc,
    		LGR.ledger_ename,
    		CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE 0 END AS debit_amount,
    		CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE 0 END AS credit_amount
		FROM public.acc_vouchers AV
			INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
			INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
		WHERE
    		AV.acc_year = iacc_year
    		AND AV.voucher_date::date BETWEEN ifrom_date AND ito_date
    		AND (icompany_id = 0 OR AV.company_id = icompany_id)
    		AND (
        		iledger_code = 0
        		OR AV.voucher_no IN (
            		SELECT voucher_no
            			FROM public.acc_vouchers
            			WHERE acc_year = iacc_year
                			 AND voucher_date::date BETWEEN ifrom_date AND ito_date
							 AND (icompany_id = 0 OR company_id = icompany_id)
            			GROUP BY voucher_no
            			HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0
				)
			)
		ORDER BY AV.voucher_date, AV.voucher_no, AV.voucher_crdr = 'Dr';
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--function public.fgstr1 function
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
			'doc_issue', (
				WITH 
				ranked_sales AS (
    				SELECT
        				sale_category,
        				bill_refno,
        				status,
        				ROW_NUMBER() OVER (PARTITION BY sale_category ORDER BY sale_no ASC) AS rn_min,
        				ROW_NUMBER() OVER (PARTITION BY sale_category ORDER BY sale_no DESC) AS rn_max
    				FROM public.sales
    				WHERE
        				acc_year = iacc_year
        				AND sale_date::date BETWEEN ifrom_date AND ito_date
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
        					acc_year = iacc_year
        					AND sr_date::date BETWEEN ifrom_date AND ito_date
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
					),
					invoice_docs AS (
    					SELECT jsonb_build_object(
							'num', ROW_NUMBER() OVER (),
        					'from', min_bill_no,
        					'to', max_bill_no,
							'totnum', bill_count,
        					'cancel', bill_cancelled,
        					'net_issue', (bill_count - bill_cancelled)
    						) AS doc_json
    					FROM sales_summary
					),
					credit_note_doc AS (
    					SELECT jsonb_build_object(
        					'num', 1,
        					'from', min_return.min_bill_no,
        					'to', max_return.max_bill_no,
        					'totnum', (SELECT COUNT(*) FROM filtered_returns),
        					'cancel', (SELECT COUNT(*) FROM filtered_returns WHERE status = false),
							'net_issue', (SELECT COUNT(*) FROM filtered_returns WHERE status = true)
    				) AS doc_json
    			FROM min_return, max_return
			)

			SELECT jsonb_build_object(    
        		'doc_det', jsonb_agg(doc_blocks)    
			)
			FROM (
    			SELECT
        			1 AS doc_num,
        			'Invoices for outward supply' AS doc_typ,
        			jsonb_agg(doc_json) AS docs
				FROM invoice_docs
				HAVING COUNT(*) > 0

    			UNION ALL

    			SELECT
        			5 AS doc_num,
        			'Credit Note' AS doc_typ,
        			jsonb_agg(doc_json) AS docs
    			FROM credit_note_doc
				HAVING COUNT(*) > 0
			) AS doc_blocks),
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


--app_utils.fx_customer_receipt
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
				AND (ibranch_id = 0 OR tender_id = (SELECT conf_value::int FROM public.configs WHERE conf_id = 109))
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
			
		/*IF (ivoucher_amount != iadvance_amount) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;*/
		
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
		
	ELSIF (iflag = 18) THEN			--update default tender id
		UPDATE public.configs
			SET conf_value = ivoucher_refno WHERE conf_id = 109;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;


--public.fitem
DROP FUNCTION public.fitem;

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
	iproduct_image bytea DEFAULT NULL::bytea,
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
	istk_comp_id integer DEFAULT NULL::integer,
	iitem_barcode character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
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
		IF NOT EXISTS (SELECT 1 FROM public.item_master WHERE item_id = iitem_id)
		THEN
			--bulk import flag also used to insert item master datas
			INSERT INTO public.item_master
				(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make,
				 auto_break, stk_comp_id, item_barcode, created_on)
				VALUES (iitem_comp_id, iitem_code, iitem_ename, iitem_tname, iitem_group_id, iitem_com_code,
						iitem_category, ibatch_based, iadd_cooly, iallow_sales, iallow_purchase,
						iallow_sales_return, iallow_negative_stock, iitem_retail_item, iadd_freight,
						iprice_list, ibatch_config, isupplier_id, iexpiry_days, iproduct_image,
						iitem_section, iservice_item, idamagable_product, iallow_negative_so, ihasoffer,
						iitem_status, iallow_promo, iallow_loyalty, ishortage_qty, imin_saleqty, iweigh_scale,
						iproduct, iloyalty_pv, iinclusive_tax, itax_id, ibarcode_sticker, true, string_to_array(ipacking_item,',')::int[],
					    isort_order, string_to_array(icust_types,',')::int[], iauto_make, iauto_break, istk_comp_id,
						iitem_barcode, NOW()) RETURNING item_id INTO iitem_id;
						
			PERFORM public.faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);						
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>2, ilog_keyno=>iitem_id) INTO originalrec;		
			DELETE FROM public.item_reorders WHERE item_id = iitem_id;
			DELETE FROM public.ean_codes WHERE item_id = iitem_id;
			DELETE FROM public.item_qty_rates WHERE item_id = iitem_id;
			
			--bulk import flag also used to insert item master datas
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
					auto_make = iauto_make, auto_break = iauto_break, stk_comp_id = istk_comp_id, item_barcode = iitem_barcode
				WHERE item_id = iitem_id;
				
			PERFORM public.faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
		END IF;			
		
		FOREACH tempXML in array xpath('//UnitList', XMLPARSE(CONTENT iunitxml))
		LOOP
			IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer)
			THEN
				INSERT INTO public.item_unit_rates(					
					unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
					sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
					min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit,
					unit_rmks, cost_wot, sales_profitd, sales_priced, created_on)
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
						    ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean,
							(xpath('//unit_rmks/text()', tempxml))[1]::text, ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric,
						    ((xpath('//sales_profitd/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_priced/text()', tempxml))[1]::text)::numeric, NOW()) RETURNING serial_id INTO iitem_group_id;
							
				PERFORM public.faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>3, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
			ELSE
				SELECT public.faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer) INTO originalrec;
				
				--update unit id through out db
				IF NOT EXISTS (SELECT 1 FROM item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer)
				THEN
					SELECT unit_id INTO iitem_group_id FROM public.item_unit_rates WHERE serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
					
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
					SET unit_slno = ((xpath('//unit_slno/text()', tempxml))[1]::text)::integer,					
						unit_id = ((xpath('//unit_id/text()', tempxml))[1]::text)::integer,
						godown_id = ((xpath('//godown_id/text()', tempxml))[1]::text)::integer,
						cost_price = ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						cost_wot = ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric,
						child_conversion= ((xpath('//child_conversion/text()', tempxml))[1]::text)::numeric,
						sales_profita = ((xpath('//sales_profita/text()', tempxml))[1]::text)::numeric,
						sales_pricea = ((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
						sales_profitb = ((xpath('//sales_profitb/text()', tempxml))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
						sales_profitc = ((xpath('//sales_profitc/text()', tempxml))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
						sales_profitd = ((xpath('//sales_profitd/text()', tempxml))[1]::text)::numeric,
						sales_priced = ((xpath('//sales_priced/text()', tempxml))[1]::text)::numeric,
						max_price = ((xpath('//max_price/text()', tempxml))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempxml))[1]::text)::numeric,
						disc_perc = ((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
						disc_qty = ((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric,
						addl_cess = ((xpath('//addl_cess/text()', tempxml))[1]::text)::numeric,
						profit_type = (xpath('//profit_type/text()', tempxml))[1]::text,
						roundoff = ((xpath('//roundoff/text()', tempxml))[1]::text)::numeric,
						big_unit = ((xpath('//big_unit/text()', tempxml))[1]::text)::boolean,
						unit_rmks = (xpath('//unit_rmks/text()', tempxml))[1]::text,
						modified_on = NOW()
					WHERE
						serial_id = ((xpath('//serial_id/text()', tempxml))[1]::text)::integer;
						
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE item_id = iitem_id AND ibatch_config = 0 AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;						
						
				PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>((xpath('//serial_id/text()', tempxml))[1]::text)::integer, ilog_keyname=>iitem_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END IF;
		END LOOP;
		
		IF (ibarcodexml is not null)
		THEN
			tempxml := null;
			FOREACH tempxml in array xpath('//BarcodeList', XMLPARSE(CONTENT ibarcodexml))
			LOOP
				INSERT INTO public.ean_codes 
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
				INSERT INTO	public.item_reorders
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
				INSERT INTO public.item_qty_rates
					(item_id, start_qty, end_qty, sales_pricea, sales_priceb, sales_pricec, disc_perc, disc_qty, status)
					VALUES (iitem_id, ((xpath('//start_qty/text()', tempxml))[1]::text)::numeric,
							((xpath('//end_qty/text()', tempxml))[1]::text)::numeric, 
							((xpath('//sales_pricea/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_priceb/text()', tempxml))[1]::text)::numeric,
							((xpath('//sales_pricec/text()', tempxml))[1]::text)::numeric,
							((xpath('//disc_perc/text()', tempxml))[1]::text)::numeric,
							((xpath('//disc_qty/text()', tempxml))[1]::text)::numeric, true);
			END LOOP;
		END IF;
		
	OPEN icursor FOR
	SELECT iitem_id;
	RETURN NEXT icursor;

	ELSIF (iflag = 2)  --select Item
	THEN
		OPEN icursor FOR		
		SELECT
			ITEM.*, TAX.gst_rate AS taxp_gst_rate, TAX.cess_perc AS taxp_cess_rate, TAX.cess_unit AS taxp_cess_qty,
			(SELECT sup_name FROM public.suppliers WHERE sup_id = ITEM.supplier_id) AS sup_name,
			(SELECT item_group_name FROM public.item_group_master WHERE item_group_id = ITEM.item_group_id) AS group_name,
			(SELECT category_name FROM public.item_categories WHERE category_id = ITEM.item_category) AS brand_name,
			(SELECT section_name FROM public.item_sections WHERE section_id = ITEM.item_section) AS section_name,
			(SELECT CASE WHEN ITEM.packing_item IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(item_ename), ','), ',') END FROM public.item_master WHERE item_id = ANY(ITEM.packing_item)) AS packing_name,
			(SELECT CASE WHEN ITEM.cust_types IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(type_name), ','), ',') END FROM public.cust_types WHERE type_id = ANY(ITEM.cust_types)) AS type_name
			FROM
				public.item_master ITEM
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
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
		SELECT * FROM public.item_qty_rates WHERE item_id = iitem_id ORDER BY serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 5)  --reorder level
	THEN
		OPEN icursor FOR		
		SELECT REORDER.*, UNIT.unit_desc, GDN.godown_name
			FROM public.item_reorders REORDER
				 INNER JOIN public.units UNIT ON UNIT.unit_id = REORDER.unit_id
				 INNER JOIN public.godowns GDN ON GDN.godown_id = REORDER.godown_id
			WHERE REORDER.item_id = iitem_id
			ORDER BY REORDER.serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 6)  --select barcodes
	THEN
		OPEN icursor FOR
		SELECT EAN.*, UNIT.unit_desc
			FROM public.ean_codes EAN
				 INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE EAN.item_id = iitem_id
			ORDER BY EAN.ean_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --delete
	THEN
		iitem_status := (SELECT CASE WHEN item_status = false THEN true ELSE false END FROM public.item_master WHERE item_id = iitem_id);
	
		UPDATE public.item_master SET item_status = iitem_status, modified_on = NOW() WHERE item_id = iitem_id RETURNING item_ename INTO iitem_ename;
		UPDATE public.item_reorders SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.ean_codes SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.item_qty_rates SET status = iitem_status WHERE item_id = iitem_id;
		UPDATE public.item_unit_rates SET status = iitem_status, modified_on = NOW() WHERE item_id = iitem_id;
		PERFORM faudit_log(iflag=>1, ilog_type=> 'Edit', ilog_screen=>2, ilog_keyno=>iitem_id, ilog_keyname=>iitem_ename, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 8)  --update price list status
	THEN		
		UPDATE public.item_master
			SET price_list = CASE WHEN price_list = false THEN true ELSE false END, modified_on = NOW()
			WHERE item_id = iitem_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)  --update template
	THEN
		/*UPDATE public.item_master
			SET item_group_id = iitem_group_id, item_category = iitem_category, item_section = iitem_section,
				supplier_id = isupplier_id, sort_order = itax_id, batch_based = ibatch_based, 
				add_cooly = iadd_cooly, allow_sales = iallow_sales, allow_purchase = iallow_purchase, 
				allow_sales_return = iallow_sales_return, allow_negative_stock = iallow_negative_stock,
				item_retail_item = iitem_retail_item, add_freight = iadd_freight, price_list = iprice_list,
				batch_config = ibatch_config, allow_negative_so = iallow_negative_so, item_status = false,
				allow_promo = iallow_promo, allow_loyalty = iallow_loyalty, inclusive_tax = iinclusive_tax,
				barcode_sticker = ibarcode_sticker, profit_type = iitem_ename, profit_roundoff = ishortage_qty
			WHERE item_id = iitem_id;
		DELETE FROM item_unit_rates WHERE item_id = iitem_id;*/
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			 
	ELSIF (iflag = 10) --duplicate item name
	THEN
		OPEN icursor FOR
		--SELECT 1 FROM item_master WHERE regexp_replace(lower(item_ename), '[^a-zA-Z0-9]', '', 'g') = regexp_replace(lower(iitem_ename), '[^a-zA-Z0-9]', '', 'g') AND item_id != iitem_id AND item_comp_id IN(0, iitem_comp_id) AND status = true;
		SELECT 1 FROM public.item_master WHERE lower(item_ename) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 13)	--delete unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN
			DELETE FROM public.item_unit_rates WHERE item_id = iitem_id AND unit_id = iitem_comp_id;
			UPDATE public.item_unit_rates SET unit_slno = unit_slno - 1, modified_on = NOW() WHERE item_id = iitem_id AND unit_slno > isupplier_id;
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
		SELECT 1 FROM public.ean_codes WHERE lower(ean_code) = lower(iitem_ename) AND item_id != iitem_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--bulk import
	THEN
		godownid:= (SELECT max(godown_id) FROM public.godowns WHERE status = true);
	
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ifieldxml))
		LOOP
			IF ((xpath('//comp_name/text()', tempxml))[1]::text != '') THEN
				IF NOT EXISTS (SELECT 1 FROM public.companys WHERE lower(comp_name) = lower((xpath('//comp_name/text()', tempxml))[1]::text)) THEN
					RAISE EXCEPTION  'Row No: % ==> Company Name not Found', (xpath('//row_no/text()', tempxml))[1]::text;
					RETURN;
				END IF;
			END IF;
			
			SELECT comp_id INTO istk_comp_id FROM public.companys WHERE lower(comp_name) = lower((xpath('//comp_name/text()', tempxml))[1]::text);
			istk_comp_id := coalesce(istk_comp_id, 0);
			
			IF EXISTS (SELECT 1 FROM public.item_master ITM
						   	inner join public.item_unit_rates RAT ON RAT.item_id = ITM.item_id
						   	inner join public.units UNT ON UNT.unit_id = RAT.unit_id
						   WHERE lower(ITM.item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND lower(UNT.unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text) AND ITM.item_comp_id IN (0, istk_comp_id))
			THEN
				RAISE EXCEPTION  'Row No: % ==> Item & Uom Already Exists', (xpath('//row_no/text()', tempxml))[1];
				RETURN;
			END IF;

			
			IF NOT EXISTS (SELECT 1 FROM public.units WHERE lower(unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text)) THEN
				PERFORM public.funit_master(iflag:=1, iunit_desc:=(xpath('//uom/text()', tempxml))[1]::text, iunit_weight:=0, idecimal_count:=2, iuser_id:=iuser_id, iunit_code:='PAC-PACKS');
				CLOSE icursor;
			END IF;
			SELECT unit_id INTO isupplier_id FROM public.units WHERE lower(unit_desc) = lower((xpath('//uom/text()', tempxml))[1]::text);
					
			IF EXISTS (SELECT 1 FROM public.item_master WHERE lower(item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND item_comp_id IN (0, istk_comp_id))
			THEN
				iitem_id:= (SELECT item_id FROM public.item_master WHERE lower(item_ename) = lower((xpath('//item_ename/text()', tempxml))[1]::text) AND item_comp_id IN (0, istk_comp_id));
				isort_order:= (SELECT max(unit_slno)+1 FROM public.item_unit_rates WHERE item_id = iitem_id);
				iloyalty_pv:=((xpath('//conversion/text()', tempxml))[1]::text)::numeric;
				
				IF (((xpath('//conversion/text()', tempxml))[1]::text)::numeric = 0) THEN
					RAISE EXCEPTION  'Row No: % ==> Need Unit Conversion', (xpath('//row_no/text()', tempxml))[1];
					RETURN;
				END IF;
				
			ELSE
				isort_order:=0;
				iloyalty_pv:=1;
				
				IF NOT EXISTS (SELECT 1 FROM public.item_group_master WHERE lower(item_group_name) = lower((xpath('//group_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_group_master(iflag:=1, iitem_group_name:=(xpath('//group_name/text()', tempxml))[1]::text, iitem_group_short:=(xpath('//group_name/text()', tempxml))[1]::text, iuser_id:=iuser_id, iitem_tax_claim:=false);
					CLOSE icursor;
				END IF;
		
				IF NOT EXISTS (SELECT 1 FROM public.item_categories WHERE lower(category_name) = lower((xpath('//brand_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_categories(iflag:=1, icategory_name:=(xpath('//brand_name/text()', tempxml))[1]::text, icategory_short:=(xpath('//brand_name/text()', tempxml))[1]::text, icategory_position:=0, iuser_id:=iuser_id);
					CLOSE icursor;
				END IF;
			
				IF NOT EXISTS (SELECT 1 FROM public.item_sections WHERE lower(section_name) = lower((xpath('//section_name/text()', tempxml))[1]::text)) THEN
					PERFORM public.fitem_section(iflag:=1, isection_name:=(xpath('//section_name/text()', tempxml))[1]::text, isection_short:=(xpath('//section_name/text()', tempxml))[1]::text, isection_position:=0, iuser_id:=iuser_id);
					CLOSE icursor;
				END IF;		
			
				IF NOT EXISTS (SELECT 1 FROM public.item_tax_master WHERE gst_rate = ((xpath('//gst_perc/text()', tempxml))[1]::text)::numeric AND cess_perc = ((xpath('//cess_perc/text()', tempxml))[1]::text)::numeric) THEN
					RAISE EXCEPTION  'Row No: % ==> Tax Values not found in Tax Master', (xpath('//row_no/text()', tempxml))[1];
					RETURN;
				END IF;				
				
				SELECT item_group_id INTO iitem_group_id FROM public.item_group_master WHERE lower(item_group_name) = lower((xpath('//group_name/text()', tempxml))[1]::text);
				SELECT category_id INTO iitem_category FROM public.item_categories WHERE lower(category_name) = lower((xpath('//brand_name/text()', tempxml))[1]::text);
				SELECT section_id INTO iitem_section FROM public.item_sections WHERE lower(section_name) = lower((xpath('//section_name/text()', tempxml))[1]::text);
				SELECT tax_id INTO itax_id FROM public.item_tax_master WHERE gst_rate = ((xpath('//gst_perc/text()', tempxml))[1]::text)::numeric AND cess_perc = ((xpath('//cess_perc/text()', tempxml))[1]::text)::numeric;
			
				INSERT INTO public.item_master
					(item_comp_id, item_code, item_ename, item_tname, item_group_id, item_com_code, item_category, 
				 	batch_based, add_cooly, allow_sales, allow_purchase, allow_sales_return, allow_negative_stock,
				 	item_retail_item, add_freight, price_list, batch_config, supplier_id, expiry_days, product_image,
				 	item_section, service_item, damagable_product, allow_negative_so, hasoffer, item_status,
				 	allow_promo, allow_loyalty, shortage_qty, min_saleqty, weigh_scale, product, loyalty_pv,
				 	inclusive_tax, tax_id, barcode_sticker, status, packing_item, sort_order, cust_types, auto_make,
				 	auto_break, stk_comp_id, created_on)
					VALUES (istk_comp_id, (xpath('//search_code/text()', tempxml))[1]::text, (xpath('//item_ename/text()', tempxml))[1]::text,
							(xpath('//item_tname/text()', tempxml))[1]::text, iitem_group_id, (xpath('//hsn_code/text()', tempxml))[1]::text,
							iitem_category, false, true, true, true, true, coalesce(((xpath('//neg_stock/text()', tempxml))[1]::text)::bool, true),
							false, true, false, ((xpath('//batch_conf/text()', tempxml))[1]::text)::integer,
							0, 0, null, iitem_section, false, false, true, false, true, coalesce(((xpath('//promotion/text()', tempxml))[1]::text)::bool, true),
							coalesce(((xpath('//loyalty/text()', tempxml))[1]::text)::bool, true), 0, 0, false, false, 0, true, itax_id, false, true, null,
					    	0, null, false, false, iitem_comp_id, NOW()) RETURNING item_id INTO iitem_id;
			END IF;
			
			--unit table insertion
			INSERT INTO public.item_unit_rates(					
				unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita,
				sales_pricea, sales_profitb, sales_priceb, sales_profitc, sales_pricec, max_price,
				min_price, disc_perc, disc_qty, addl_cess, profit_type, roundoff, status, big_unit,
				unit_rmks, cost_wot, created_on)
				VALUES (isort_order, iitem_id, isupplier_id, godownid, ((xpath('//cost_price/text()', tempxml))[1]::text)::numeric,
						iloyalty_pv, ((xpath('//profit_a/text()', tempxml))[1]::text)::numeric, ((xpath('//price_a/text()', tempxml))[1]::text)::numeric,
						((xpath('//profit_b/text()', tempxml))[1]::text)::numeric, ((xpath('//price_b/text()', tempxml))[1]::text)::numeric,
						((xpath('//profit_c/text()', tempxml))[1]::text)::numeric, ((xpath('//price_c/text()', tempxml))[1]::text)::numeric,
						((xpath('//mrp/text()', tempxml))[1]::text)::numeric, ((xpath('//min/text()', tempxml))[1]::text)::numeric,
						0, 0, 0, coalesce((xpath('//profit_type/text()', tempxml))[1]::text, 'By User'),
						coalesce(nullif(((xpath('//round_off/text()', tempxml))[1]::text)::numeric, 0), 0.01), true, false,
						null, ((xpath('//cost_wot/text()', tempxml))[1]::text)::numeric, NOW());
			
			--barcode insertion
			IF ((xpath('//barcode/text()', tempxml))[1]::text != '')
			THEN
				IF EXISTS (SELECT 1 FROM public.ean_codes WHERE ean_code = (xpath('//barcode/text()', tempxml))[1]::text)
				THEN
					RAISE EXCEPTION  'Row No: % ==> barcode already exists', (xpath('//row_no/text()', tempxml))[1]::text;
					RETURN;
				ELSE
					INSERT INTO public.ean_codes
						(item_id, ean_code, item_unit, status)
						VALUES (iitem_id, (xpath('//barcode/text()', tempxml))[1]::text, isupplier_id, true);
				END IF;
			END IF;
							
		END LOOP;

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
		SELECT item_ename, (SELECT conf_value FROM public.configs WHERE conf_id = 103) AS allow_dup
			FROM public.item_master
			WHERE lower(item_code) = lower(iitem_code)
				   AND item_id != iitem_id
			   	   AND status = true
			       AND item_status = true;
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
		SELECT tax_id, tax_name FROM public.item_tax_master WHERE status = true ORDER BY tax_id;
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
		
	ELSIF (iflag = 25) --tax detail
	THEN
		OPEN icursor FOR
		SELECT gst_rate, cess_perc, cess_unit FROM public.item_tax_master WHERE tax_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITM.item_id, ITM.item_ename, RAT.unit_id, UNT.unit_desc
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITM.item_id
				 INNER JOIN public.units UNT ON UNT.unit_id = RAT.unit_id
			WHERE ITM.item_id = iitem_id AND RAT.unit_slno = 0;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, UNIT.unit_desc
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(iitem_ename) AND ITEM.item_comp_id IN (0, iitem_comp_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28) THEN			--select item_id using barcode value
		OPEN icursor FOR
		SELECT item_id FROM public.ean_codes WHERE lower(ean_code) = lower(iitem_ename);
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;


--public.fhold_tmp_invoice
--DROP FUNCTION public.fhold_tmp_invoice;

CREATE OR REPLACE FUNCTION public.fhold_tmp_invoice(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	isession_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_code integer DEFAULT NULL::integer,
	ihld_id bigint DEFAULT NULL::bigint,
	ilines_count integer DEFAULT NULL::integer,
	iparty_name character varying DEFAULT NULL::character varying,
	ihld_refno character varying DEFAULT NULL::character varying,
	ixml_data character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying,
	icounter character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1)	--hold data
	THEN
		IF EXISTS (SELECT 1 FROM public.inv_hold_list WHERE hld_branch = ibranch_id AND hld_id = ihld_id)
		THEN
			UPDATE public.inv_hold_list SET hld_status = false WHERE hld_branch = ibranch_id AND hld_id = ihld_id;
		END IF;
		
		INSERT INTO public.inv_hold_list(
			hld_date, hld_comp_id, hld_party_name, hld_refno, hld_lines, hld_user, hld_counter, hld_data,
			hld_status, hld_reason, hld_voucher, hld_branch, hld_session)
			VALUES (NOW(), icompany_id, iparty_name, ihld_refno, ilines_count, iuser_name,
					icounter, ixml_data::json, true, 'suspended', ivoucher_code, ibranch_id, isession_id);
					
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select held list
	THEN
		OPEN icursor FOR
		SELECT * 
			FROM public.inv_hold_list
			WHERE hld_id = ihld_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--auto populate hold invoice
	THEN
		OPEN icursor FOR
		SELECT hld_id
			FROM public.inv_hold_list
			WHERE
				hld_voucher = ihld_id
				AND hld_counter = icounter
				AND hld_status = true
			ORDER BY hld_date ASC
			LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--delete hold invoice
	THEN
		DELETE FROM public.inv_hold_list
			WHERE hld_branch = ibranch_id
			AND hld_id = ihld_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

--app_utils.fx_pos_session	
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
	iexpect_cash numeric DEFAULT NULL::numeric,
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
		SELECT isess_id AS sess_id, isess_sr_no AS sess_slno;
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
			ATD.atd_total_amt != 0 OR TM.tender_type = 1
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
				sess_expect_cash = iexpect_cash,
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
				 
		DELETE FROM public.pos_sess_denom
			WHERE sdn_branch_id = ibranch_id
				AND sdn_tenant_id = itenant_id
				AND sdn_sess_id = isess_id;
				
		DELETE FROM public.pos_sess_discr
			WHERE psd_branch_id = ibranch_id
				AND psd_tenant_id = itenant_id
				AND psd_sess_id = isess_id;
		
		FOREACH tempXML in array xpath('//DenomList', XMLPARSE(CONTENT idenom_xml))
		LOOP
			INSERT INTO public.pos_sess_denom(
				sdn_denom_id, sdn_branch_id, sdn_tenant_id, sdn_sess_id, sdn_sess_no, sdn_pay_mode, sdn_denom, sdn_sr_no, sdn_count, sdn_amount,
				sdn_status, created_on, created_by)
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
				psd_dicr_status, psd_apvd_status, created_on, created_by, psd_expect_amt)
				VALUES (default, isess_id, itenant_id, ibranch_id,
						((xpath('//tender_type/text()', tempXML))[1]::text)::int,
						((xpath('//tender_id/text()', tempXML))[1]::text)::int,
						((xpath('//open_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_count/text()', tempXML))[1]::text)::numeric,
						((xpath('//colln_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//count_amt/text()', tempXML))[1]::text)::numeric,
						((xpath('//diff_amt/text()', tempXML))[1]::text)::numeric,
						(xpath('//diff_notes/text()', tempXML))[1]::text,
						true, ((xpath('//apvd_status/text()', tempXML))[1]::text)::bool, NOW(), iuser_name,
					    ((xpath('//expect_amt/text()', tempXML))[1]::text)::numeric);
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
		
	ELSIF (iflag = 9) THEN		--net cash in out amount
		OPEN icursor FOR
		SELECT SUM(spay_pay_amt) AS tot_paid_amt
			FROM public.pos_sess_pays
			WHERE spay_branch_id = ibranch_id
				AND spay_tenant_id = itenant_id
				AND spay_sess_id = isess_id
				AND spay_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10) THEN		--check is there any active hold bills for the session
		OPEN icursor FOR
		SELECT 1 FROM public.inv_hold_list
			WHERE hld_branch = ibranch_id
				AND hld_session = isess_id
				AND hld_status = true;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;



--fx_bulk sale entry
DROP FUNCTION app_utils.fx_sale_entry_bulk;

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
					ibill_refno=>(jdetail->>'BillNo'),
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

--
DROP FUNCTION app_utils.fx_line_collection;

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
				VALUES (ibranch_id, (jdetail->>'CompId')::INT, iacc_year, icolln_no, (jdetail->>'ReceiptDate')::TIMESTAMP, string_to_array(icolln_emp,',')::int[],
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
			  AND sale_date::date = (ord.elem ->> 'BillDate')::date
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

