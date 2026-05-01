--test change purchase selling (bulk)



CREATE TABLE public.letterpad_list
(
    lpad_id integer NOT NULL,
    lpad_name character varying COLLATE pg_catalog."default",
    lpad_xml character varying COLLATE pg_catalog."default",
    lpad_text character varying COLLATE pg_catalog."default",
    lpad_image bytea,
    status boolean,
    created_on timestamp without time zone,
    created_by character varying COLLATE pg_catalog."default",
    modified_on timestamp without time zone,
    modified_by character varying COLLATE pg_catalog."default",
    CONSTRAINT pkey_letterpad_list PRIMARY KEY (lpad_id)
)

TABLESPACE pg_default;

ALTER TABLE public.letterpad_list
    OWNER to postgres;
    
CREATE OR REPLACE FUNCTION public.fletter_pad(
	iflag integer,
	ilpad_id integer DEFAULT NULL::integer,
	ilpad_name character varying DEFAULT NULL::character varying,
	ilpad_xml character varying DEFAULT NULL::character varying,
	ilpad_text character varying DEFAULT NULL::character varying,
	ilpad_image bytea DEFAULT NULL::bytea,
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
		IF NOT EXISTS (SELECT 1 FROM public.letterpad_list WHERE lpad_id = ilpad_id) 
		THEN
			SELECT COALESCE(max(lpad_id),0)+1 INTO ilpad_id FROM public.letterpad_list;
			INSERT INTO public.letterpad_list(
				lpad_id, lpad_name, lpad_xml, lpad_text, lpad_image, status, created_on, created_by)
				VALUES (ilpad_id, ilpad_name, ilpad_xml, ilpad_text, ilpad_image, true, NOW(), iuser_name);	
		ELSE
			UPDATE public.letterpad_list
				SET lpad_name=ilpad_name, lpad_xml=ilpad_xml, lpad_text=ilpad_text, lpad_image=ilpad_image,
					modified_on=NOW(), modified_by=iuser_name
				WHERE lpad_id=ilpad_id;
		END IF;
		
		OPEN icursor FOR 
		SELECT ilpad_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.letterpad_list WHERE lpad_id=ilpad_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.letterpad_list SET status = false WHERE lpad_id=ilpad_id;		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;				

	END IF;
END;
$BODY$;

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (708, $$Letter Pad List$$, null, $$SELECT lpad_id, lpad_name FROM letterpad_list WHERE status = true ORDER BY lpad_id;$$, $$QtRPT$$, $$print_xml$$, null, -1, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	708,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	708,	1,	$$Text$$,	$$Letter Pad Name$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
    

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (165, 7, $$Letter Pad$$, null, true, 10, null, null, false, null);
	
ALTER TABLE public.sales ALTER COLUMN sale_no SET NOT NULL;
ALTER TABLE public.sales ALTER COLUMN sale_category SET NOT NULL;
ALTER TABLE public.acc_voucher_header ALTER COLUMN voucher_refno SET NOT NULL;
ALTER TABLE public.acc_voucher_header ALTER COLUMN bill_refno SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN voucher_code SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN voucher_refno SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN bill_refno SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN amount SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN voucher_crdr SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN voucher_date SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN bill_date SET NOT NULL;
ALTER TABLE public.acc_pendings ALTER COLUMN cr_dr SET NOT NULL;
ALTER TABLE public.acc_pendings ALTER COLUMN origin_voucher SET NOT NULL;
ALTER TABLE public.acc_tender_detail ALTER COLUMN voucher_date SET NOT NULL;
ALTER TABLE public.delivery ALTER COLUMN del_date SET NOT NULL;
ALTER TABLE public.sales ALTER COLUMN sale_date SET NOT NULL;
ALTER TABLE public.sales_orders ALTER COLUMN so_no SET NOT NULL;
ALTER TABLE public.sales_orders ALTER COLUMN so_id SET NOT NULL;
ALTER TABLE public.sales_orders ALTER COLUMN so_date SET NOT NULL;
ALTER TABLE public.sales_return ALTER COLUMN sr_date SET NOT NULL;
ALTER TABLE public.sales_return ALTER COLUMN sr_id SET NOT NULL;
ALTER TABLE public.stocks ALTER COLUMN voucher_no SET NOT NULL;
ALTER TABLE public.stocks ALTER COLUMN stock_id SET NOT NULL;
ALTER TABLE public.stocks ALTER COLUMN stock_date SET NOT NULL;
ALTER TABLE public.voucher_taxlog ALTER COLUMN tax_tra_date SET NOT NULL;
ALTER TABLE public.voucher_taxlog ALTER COLUMN tax_item_id SET NOT NULL;
ALTER TABLE public.voucher_taxlog ALTER COLUMN tax_unit_id SET NOT NULL;
ALTER TABLE public.purchases ALTER COLUMN pur_date SET NOT NULL;
ALTER TABLE public.purchases ALTER COLUMN pur_id SET NOT NULL;
ALTER TABLE public.purchases ALTER COLUMN invoice_date SET NOT NULL;
ALTER TABLE public.purchase_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.purchase_return ALTER COLUMN pr_date SET NOT NULL;
ALTER TABLE public.purchase_return ALTER COLUMN cash_type SET NOT NULL;
ALTER TABLE public.purchase_return_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.sale_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.sale_return_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.quote_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.sales_order_details ALTER COLUMN item_slno SET NOT NULL;
ALTER TABLE public.acc_cheque_details ALTER COLUMN voucher_date SET NOT NULL;
ALTER TABLE public.acc_cheque_details ALTER COLUMN voucher_refno SET NOT NULL;
ALTER TABLE public.acc_pendings ALTER COLUMN voucher_no SET NOT NULL;
ALTER TABLE public.acc_tender_detail ALTER COLUMN voucher_refno SET NOT NULL;
ALTER TABLE public.acc_voucher_detail ALTER COLUMN voucher_date SET NOT NULL;
ALTER TABLE public.acc_voucher_detail ALTER COLUMN voucher_refno SET NOT NULL;
ALTER TABLE public.acc_voucher_detail ALTER COLUMN voucher_code SET NOT NULL;
ALTER TABLE public.acc_voucher_header ALTER COLUMN voucher_date SET NOT NULL;
ALTER TABLE public.acc_voucher_header ALTER COLUMN bill_date SET NOT NULL;

--cheque details set not not null columns
ALTER TABLE public.acc_cheque_details ALTER COLUMN cheque_no SET NOT NULL;
ALTER TABLE public.acc_cheque_details ALTER COLUMN cheque_date SET NOT NULL;
ALTER TABLE public.acc_cheque_details ALTER COLUMN cheque_amount SET NOT NULL;
ALTER TABLE public.acc_cheque_details ALTER COLUMN voucher_code SET NOT NULL;

UPDATE public.item_unit_rates SET child_conversion = 1 WHERE child_conversion is null;
ALTER TABLE public.item_unit_rates ALTER COLUMN child_conversion SET NOT NULL;
UPDATE public.item_unit_rates SET cost_price = 0 WHERE cost_price is null;
ALTER TABLE public.item_unit_rates ALTER COLUMN cost_price SET NOT NULL;

INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1099, 547, 25, $$C/Q$$, 8, true, false, 0, false, 0, 23);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1100, 531, 18, $$Bill Profit$$, 8, false, false, 0, false, 0, 12);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1101, 531, 19, $$Net Profit$$, 10, false, false, 0, false, 0, 12);	
	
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
						icheque_no, (ivoucher_amount-coalesce(itds_amount,0)), icheque_date, 'Received',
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


DROP FUNCTION public.fchange_selling;

CREATE OR REPLACE FUNCTION public.fchange_selling(
	iflag integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	iunit_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ieancode character varying DEFAULT NULL::character varying,
	ipricexml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE loyaltyPV   NUMERIC;
DECLARE tempXML     XML;
DECLARE originalrec JSON;
DECLARE item_serial BIGINT;
DECLARE item_name   CHARACTER VARYING;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, ITEM.batch_config, RATE.profit_type, RATE.roundoff, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			RATE.cost_price, RATE.sales_profita, RATE.sales_profitb, RATE.sales_profitc, RATE.sales_pricea,
			RATE.sales_priceb, RATE.sales_pricec, RATE.min_price, RATE.max_price, RATE.unit_id, UNIT.unit_desc,			
			STK.stock AS curr_stock, EAN.ean_code AS barcode, RATE.child_conversion
			FROM
				item_master ITEM
				INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iunit_id != 0 THEN RATE.unit_id = iunit_id ELSE ITEM.item_status = true END)
				INNER JOIN units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT unit_id, SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = ITEM.item_id
						GROUP BY unit_id
				) AS STK ON STK.unit_id = RATE.unit_id
				LEFT JOIN LATERAL (
					SELECT ean_code FROM ean_codes WHERE item_id = iitem_id LIMIT 1
				) EAN ON true
			WHERE
				ITEM.item_id = iitem_id
			ORDER BY
				ITEM.item_id, RATE.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE ITEM.status = true AND lower(EAN.ean_code) = lower(ieancode);
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--update
	THEN
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ipricexml))
		LOOP
			SELECT RATE.serial_id, ITEM.item_ename INTO item_serial, item_name
				FROM public.item_master ITEM
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				WHERE RATE.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND RATE.unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
				
			SELECT public.faudit_log(iflag=>2, ilog_screen=>3, ilog_keyno=>item_serial) INTO originalrec;
		
			UPDATE public.item_unit_rates
				SET child_conversion = ((xpath('//conversion/text()', tempXML))[1]::text)::numeric,
					cost_price = ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric,
					sales_profita = ((xpath('//sales_profita/text()', tempXML))[1]::text)::numeric,
					sales_profitb = ((xpath('//sales_profitb/text()', tempXML))[1]::text)::numeric,
					sales_profitc = ((xpath('//sales_profitc/text()', tempXML))[1]::text)::numeric,
					sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
					sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
					sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
					min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric,
					max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
				
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>item_serial, ilog_keyname=>item_name, ioriginal_record=>originalrec, iuser_id=>iuser_id);						

			--IF EXISTS (SELECT 1 FROM public.item_master WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND batch_config = 1)
			--THEN
				UPDATE public.stocks
					SET sales_pricea = ((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric,
						sales_priceb = ((xpath('//sales_priceb/text()', tempXML))[1]::text)::numeric,
						sales_pricec = ((xpath('//sales_pricec/text()', tempXML))[1]::text)::numeric,
						min_price = ((xpath('//min_price/text()', tempXML))[1]::text)::numeric
					WHERE acc_year = iacc_year AND
						  item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND
						  unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer AND
						  max_price = ((xpath('//max_price/text()', tempXML))[1]::text)::numeric;
			--END IF;

			loyaltyPV := (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
			IF (loyaltyPV > 0)
			THEN
				UPDATE public.item_master
					SET loyalty_pv = ((((xpath('//sales_pricea/text()', tempXML))[1]::text)::numeric - ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric) * loyaltyPV) / 100
					WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
			END IF;		
		END LOOP;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--purchase (used)
	THEN
		OPEN icursor FOR
		SELECT
			DISTINCT PD.item_slno, PD.item_id, PD.unit_id, UNIT.unit_desc, PD.cost_price, PD.sales_profita,
			PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb,
			PD.sales_pricec, PD.min_price, PD.max_price, RATE.profit_type, RATE.roundoff,			
			CASE WHEN iregional = true THEN ITEM.item_ename ELSE ITEM.item_tname END AS item_name,
			RATE.unit_slno, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
			FROM
				public.purchase_details PD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				PD.acc_year = iacc_year AND PD.voucher_no = iitem_id AND PD.status = true;
				--AND (PD.sales_pricea != PD.old_pricea OR PD.sales_priceb != PD.old_priceb OR PD.sales_pricec != PD.old_pricec);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--sub units (used)
	THEN
		OPEN icursor FOR
		WITH RECURSIVE CTE AS
		(   SELECT  t1.item_id,
         			t1.unit_id AS unit_from,
      				t2.unit_id AS unit_to,
       				CAST(t2.child_conversion AS DECIMAL(15, 2)) AS factor,
            		t1.child_conversion AS nextlevelfactor,
            		t1.unit_slno
    			FROM public.item_unit_rates t1
					INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno - 1 = t1.unit_slno
 				WHERE   t1.item_id = iitem_id

    		UNION ALL
    		SELECT  t1.item_id,
            		t2.unit_id as unit_from,
            		t1.unit_to AS unit_to,
            		CAST(t1.Factor * t1.nextlevelfactor AS DECIMAL(15, 2)) AS factor,
            		t2.child_conversion as nextlevelfactor,
            		t2.unit_slno
    			FROM    CTE t1
            		INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno = t1.unit_slno - 1
 				WHERE   t2.item_id = iitem_id
		)
		
		SELECT
			RATE.item_id, RATE.unit_id, UNIT.unit_desc, RATE.sales_profita, RATE.sales_profitb, ITEM.batch_config,
			RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.min_price,
			RATE.max_price, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			CASE
				WHEN ipricexml::integer < RATE.unit_slno THEN CAST((ieancode::numeric / CTE.factor) AS DECIMAL(15,2))
				WHEN ipricexml::integer > RATE.unit_slno THEN CAST((ieancode::numeric * CTE.factor) AS DECIMAL(15,2))
			END AS cost_price
			FROM
				public.item_unit_rates RATE
				INNER JOIN item_master ITEM ON ITEM.item_id = RATE.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN CTE ON CTE.item_id = RATE.item_id 
						AND CASE
					   		WHEN ipricexml::integer < RATE.unit_slno THEN CTE.unit_from = iunit_id AND CTE.unit_to = RATE.unit_id
							WHEN ipricexml::integer > RATE.unit_slno THEN CTE.unit_from = RATE.unit_id AND CTE.unit_to = iunit_id
							END
			WHERE
				RATE.item_id = iitem_id AND RATE.unit_id != iunit_id
			ORDER BY
				RATE.unit_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--purchase (production items)
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PRODUCT.item_id, PRODUCT.unit_id, UNIT.unit_desc, ITEM.batch_config, RATE.profit_type,
			RATE.roundoff, RATE.sales_pricea, RATE.min_price, PUR.sales_profita,
			((PUR.max_price * BOM.bom_qty) / PRODUCT.output_qty)::DECIMAL(15,2) AS max_price,
			((SUM(RAWUNIT.cost_price * RAW.bom_qty) / PRODUCT.output_qty) + PRODUCT.packing_cost + PRODUCT.other_charge)::DECIMAL(15,2) AS cost_price
		FROM
			public.purchase_details PUR
			INNER JOIN public.item_product_boms BOM ON BOM.bom_item_id = PUR.item_id AND BOM.bom_unit_id = PUR.unit_id
			INNER JOIN public.item_products PRODUCT ON PRODUCT.product_id = BOM.product_id
			INNER JOIN public.item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			 
			INNER JOIN item_product_boms RAW ON RAW.product_id = BOM.product_id
			INNER JOIN item_unit_rates RAWUNIT ON RAWUNIT.item_id = RAW.bom_item_id AND RAWUNIT.unit_id = RAW.bom_unit_id AND RAW.product_id = BOM.product_id
		WHERE
			PRODUCT.is_active = true AND PUR.acc_year = iacc_year AND PUR.voucher_no = iitem_id AND PUR.status = true
		GROUP BY
			PRODUCT.item_id, PRODUCT.unit_id, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PRODUCT.output_qty,
			BOM.bom_item_id, BOM.bom_qty, PRODUCT.packing_cost, PRODUCT.other_charge,
			RATE.sales_pricea, RATE.min_price, RATE.max_price, RATE.profit_type, RATE.roundoff, 
			PRODUCT.product_id, PUR.max_price, PUR.sales_profita, ITEM.batch_config,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
		ORDER BY
			BOM.bom_item_id;--, PRODUCT.product_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--load items
	THEN
		OPEN icursor FOR
		SELECT RATE.item_id, RATE.unit_id
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
			WHERE ITEM.status = true AND ITEM.item_status = true AND
				  CASE WHEN iitem_id > 0 THEN ITEM.item_group_id = iitem_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iunit_id > 0 THEN ITEM.item_category = iunit_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iuser_id > 0 THEN ITEM.item_section = iuser_id ELSE ITEM.item_status = true END AND
				  CASE WHEN iacc_year::integer > 0 THEN ITEM.supplier_id = iacc_year::integer ELSE ITEM.item_status = true END AND
				  CASE WHEN iregional THEN ITEM.price_list = true ELSE ITEM.item_status = true END
			ORDER BY ITEM.item_category, ITEM.item_group_id, ITEM.item_id, RATE.unit_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--change selling (purchase) used
	THEN
		OPEN icursor FOR
		SELECT
			PD.voucher_no, PD.item_id, PD.unit_id, ITEM.batch_config, PUR.invoice_no, PUR.invoice_date,
			RATE.profit_type, RATE.roundoff, RATE.unit_slno, SUP.sup_name,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			CASE WHEN iregional = true THEN ITEM.item_ename ELSE ITEM.item_tname END AS item_name,
			SUM(PD.recd_qty) AS recd_qty, UNIT.unit_desc, PD.cost_price, RATE.sales_profita, RATE.sales_pricea, RATE.child_conversion,
			RATE.sales_profitb, RATE.sales_priceb, RATE.sales_profitc, RATE.sales_pricec, PD.min_price, PD.max_price
			FROM
				public.purchase_details PD
				INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
				INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id				
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			WHERE
				PD.acc_year = iacc_year AND PUR.acc_year = iacc_year AND PD.status = true AND
				PUR.pur_date::date BETWEEN ieancode::date AND ipricexml::date
			GROUP BY
				PD.voucher_no, PD.item_id, PD.unit_id, ITEM.batch_config, PUR.invoice_no, PUR.invoice_date,
				RATE.profit_type, RATE.roundoff, RATE.unit_slno, SUP.sup_name, TAX.gst_rate, TAX.cess_perc,
				TAX.cess_unit, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PD.cost_price,
				RATE.sales_profita, RATE.sales_pricea, RATE.child_conversion, RATE.sales_profitb,
				RATE.sales_priceb, RATE.sales_profitc, RATE.sales_pricec, PD.min_price, PD.max_price, PD.item_slno
			ORDER BY
				PD.voucher_no, PD.item_slno;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 9)	--select mrp & price detail
	THEN
		OPEN icursor FOR
		SELECT cost_price, sales_pricea, sales_priceb, sales_pricec, max_price
			FROM public.stocks
			WHERE acc_year = iacc_year AND item_id = iitem_id AND unit_id = iunit_id AND max_price = ieancode::numeric
			ORDER BY stock_date DESC LIMIT 1;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;
		
		
		DROP FUNCTION public.fitem_group_master;

CREATE OR REPLACE FUNCTION public.fitem_group_master(
	iflag integer DEFAULT NULL::integer,
	iitem_group_id integer DEFAULT NULL::integer,
	iitem_group_name character varying DEFAULT NULL::character varying,
	iitem_group_short character varying DEFAULT NULL::character varying,
	iitem_group_sort integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE ixml   	    XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM item_group_master WHERE item_group_id = iitem_group_id)
		THEN
			INSERT INTO public.item_group_master
				(item_group_name, item_group_short, item_group_sort, status)
				VALUES (iitem_group_name, iitem_group_short, iitem_group_sort, true)
				RETURNING item_group_id INTO iitem_group_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>5, ilog_keyno=>iitem_group_id) INTO source_json;
			
			UPDATE public.item_group_master
				SET item_group_name = iitem_group_name, item_group_short = iitem_group_short,
					item_group_sort = iitem_group_sort, modified_on = NOW()
				WHERE item_group_id = iitem_group_id;

			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;

		OPEN icursor FOR 
		SELECT iitem_group_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM item_group_master WHERE item_group_id = iitem_group_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE item_group_master SET status = false WHERE item_group_id = iitem_group_id RETURNING item_group_name INTO iitem_group_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>5, ilog_keyno=>iitem_group_id, ilog_keyname=>iitem_group_name, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM item_group_master WHERE lower(item_group_name) = lower(iitem_group_name) AND item_group_id != iitem_group_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select group discounts
	THEN
		OPEN icursor FOR
		SELECT
			IGROUP.item_group_id, IGROUP.item_group_name, IGROUP.pricea_discount, IGROUP.priceb_discount,
			IGROUP.pricec_discount
			FROM
				item_master ITEM
				INNER JOIN item_categories BRAND ON BRAND.category_id = ITEM.item_category
		 		INNER JOIN item_group_master IGROUP ON IGROUP.item_group_id = ITEM.item_group_id
			WHERE
				BRAND.category_id = iitem_group_id
			GROUP BY
				IGROUP.item_group_id, IGROUP.item_group_name, IGROUP.pricea_discount, IGROUP.priceb_discount,
				IGROUP.pricec_discount
			ORDER BY
				IGROUP.item_group_sort;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--save group price
	THEN
		FOREACH ixml in array xpath('//ItemGroupList', XMLPARSE(CONTENT iitem_group_name))
		LOOP
			UPDATE item_group_master
				SET pricea_discount = ((xpath('//pricea/text()', ixml))[1]::text)::numeric,
					priceb_discount = ((xpath('//priceb/text()', ixml))[1]::text)::numeric,
					pricec_discount = ((xpath('//pricec/text()', ixml))[1]::text)::numeric
				WHERE item_group_id = ((xpath('//group_id/text()', ixml))[1]::text)::int;
		END LOOP;
			
		OPEN icursor FOR
		SELECT 1;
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


--run seperately for sv paints

ALTER TABLE voucher_taxlog DROP CONSTRAINT fkey_vtax_item RESTRICT;
ALTER TABLE voucher_taxdtl DROP CONSTRAINT fkey_vtdtl_item RESTRICT;

ALTER TABLE public.voucher_taxlog
    ADD CONSTRAINT fkey_vtax_item FOREIGN KEY (tax_item_id, tax_unit_id)
    REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
    ON UPDATE CASCADE
    ON DELETE RESTRICT;
    
ALTER TABLE public.voucher_taxdtl
    ADD CONSTRAINT fkey_vtdtl_item FOREIGN KEY (vtdtl_item_id, vtdtl_unit_id)
    REFERENCES public.item_unit_rates (item_id, unit_id) MATCH SIMPLE
    ON UPDATE CASCADE
    ON DELETE RESTRICT;    
    
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1102, 506, 66, $$Dis/Qty$$, 10, false, false, 0, false, 0, 45);
	
ALTER TABLE public.purchase_details
    ADD COLUMN disc_qty numeric;
    
CREATE TABLE public.mytemp_table();

INSERT INTO public.print_styles(
	style_name, voucher_type, query1, query2, query3, query4, query5, style_id, active_status, print_method, xml_text, data_band_height, report_band_height, printer_name, preview, voucher_code, status, media_type, crosstab_query)
	VALUES ($$E-Way Bill (Detailed)$$, $$e-Way Bill$$, $$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone, COMP.comp_gst_no, COMP.pan_no, 
	COMP.comp_pin, COMP.fssai_no, COMP.state_name AS comp_stnam,
	
	coalesce(TRN.dispatch_trdnm, COMP.comp_name) AS dispatch_trdnm,
	coalesce(TRN.dispatch_addr1, COMP.comp_address1) AS dispatch_addr1,
	CASE WHEN TRN.dispatch_addr2 IS NOT NULL THEN TRN.dispatch_addr2 ELSE COMP.comp_address2 END AS dispatch_addr2,
	coalesce(TRN.dispatch_loc, COMP.comp_address3) AS dispatch_addr3,
	coalesce(TRN.dispatch_stnam, COMP.state_name) AS dispatch_stnam,
	coalesce(TRN.dispatch_pin::text, COMP.comp_pin) AS dispatch_pin,
	
	coalesce(SAL.cust_name, CUST.cust_ename) AS cust_ename, CUST.cust_eadd1, coalesce(SAL.cust_place, CUST.cust_eadd2) AS cust_eadd2, CUST.cust_eadd3, coalesce(SAL.cust_phone, CUST.cust_phone1) AS cust_phone1, CUST.cust_pin, 
	CUST.gst_no, CUST.pan_no AS cust_pan, CUST.state_name AS cust_stnam,	
	
	SAL.bill_refno, to_char(SAL.sale_date, 'dd/MM/yyyy') AS sale_date, SAL.gross_amt, SAL.cgst_val, SAL.sgst_val, SAL.igst_val, 
	SAL.item_freight, SAL.item_cooly, SAL.cash_disc_amt, SAL.tcs_amt, SAL.round_off, SAL.bill_amt, 
	
	coalesce(TRN.ship_trdnm, CUST.cust_ename) AS ship_trdnm,
	coalesce(TRN.ship_addr1, CUST.cust_eadd1) AS ship_addr1,
	CASE WHEN TRN.ship_addr2 IS NOT NULL THEN TRN.ship_addr2 ELSE CUST.cust_eadd2 END AS ship_addr2,
	coalesce(TRN.ship_loc, CUST.cust_eadd3) AS ship_addr3,
	coalesce(TRN.ship_stnam, CUST.state_name) AS ship_stnam,
	coalesce(TRN.ship_pin::text, CUST.cust_pin) AS ship_pin,	 
	CASE WHEN TRN.ship_gstin IS NOT NULL THEN CONCAT('GSTIN: ', TRN.ship_gstin) ELSE '' END AS ship_gstin, 
	
	TRN.einv_qrcode, TRN.einv_irn, TRN.einv_ackno, to_char(TRN.einv_ackdate, 'dd/MM/yyyy hh:mi AM') AS einv_ackdate, 
	TRN.ewb_no, to_char(TRN.ewb_date, 'dd-MM-yyyy hh:mi AM') AS ewb_date, to_char(TRN.ewb_valid, 'dd-MM-yyyy hh:mi AM') AS ewb_valid, TRN.ewb_vehno, TRN.ewb_transid,TRN.ewb_transnam, TRN.ewb_distance, TRN.ewb_docno, to_char(TRN.ewb_docdate, 'dd-MM-yyyy') AS ewb_docdate,
	CASE WHEN TRN.ewb_transmode = 1 THEN 'Road' WHEN TRN.ewb_transmode = 2 THEN 'Rail' WHEN TRN.ewb_transmode = 3 THEN 'Air' ELSE 'Ship/Road cum Ship' END AS ewb_transmode, 
	CASE WHEN TRN.ewb_tratype = 1 THEN 'Regular' WHEN TRN.ewb_tratype = 2 THEN 'Bill To-Ship To' WHEN TRN.ewb_tratype = 3 THEN 'Bill From-Dispatch From' ELSE 'Combination of 2 and 3' END AS ewb_tratype,
	concat('e-Way Bill No : ', TRN.ewb_no) AS ewb_qrcode
	
FROM 
	public.sales SAL
	INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
	INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
	INNER JOIN public.sales_tranlog TRN ON TRN.voucher_no = SAL.voucher_no	
WHERE 
	SAL.acc_year = '%1' AND TRN.acc_year = '%1' AND SAL.voucher_no = %2;
	$$, $$SELECT 
	SD.item_slno, ITEM.item_ename, ITEM.item_com_code, SUM(SD.item_qty) AS item_qty, UNIT.unit_desc, 	
	SD.item_gross_amt, CASE WHEN SD.item_tax_perc > 0 THEN concat(SD.item_tax_perc, ' %') ELSE '' END AS item_tax_perc
FROM 
	sale_details SD
	INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
	INNER JOIN units UNIT ON UNIT.unit_id = SD.unit_id	
WHERE
	SD.acc_year = '%1' AND SD.voucher_no = %2
GROUP BY
	SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_desc, SD.item_rate, 
	SD.item_discount, SD.sch_disc_amt, SD.bill_schm_amt, SD.rate_btax, SD.item_gross_amt, SD.item_tax_perc, SD.item_tax_amt, SD.net_amount
ORDER BY
	SD.item_slno;$$, null, null, null, (SELECT max(style_id)+1 FROM print_styles), true, $$Graphics$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports programmer="Aleksey Osipov" email="aliks-os@ukr.net" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report marginsLeft="40" watermarkPixmap="" border="0" pageWidth="840" marginsBottom="40" marginsTop="40" borderWidth="2" borderStyle="solid" pageFormat="A4" pageNo="1" marginsRight="40" orientation="0" borderColor="rgba(0,0,0,255)" watermarkOpacity="0.5" pageHeight="1188" watermark="0">
    <ReportBand name="PageHeaderBand" type="PageHeader" bandNo="1" height="569" width="760">
      <TContainerLine lineStartY="199" name="line1" printing="1" ZValue="2" arrowStart="0" type="line" borderWidth="1px" borderStyle="solid" lineEndX="543" arrowEnd="0" lineStartX="543" groupName="" lineEndY="199" borderColor="rgba(0,0,0,255)"/>
      <TContainerLine lineStartY="138" name="line2" printing="1" ZValue="2" arrowStart="0" type="line" borderWidth="1px" borderStyle="solid" lineEndX="521" arrowEnd="0" lineStartX="521" groupName="" lineEndY="138" borderColor="rgba(0,0,0,255)"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[cust_eadd1], [cust_eadd2]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="325" fontColor="rgba(0,0,0,255)" input_format="" name="cust_eadd1"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[comp_name]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="300" fontColor="rgba(0,0,0,255)" input_format="" name="field2"/>
      <TContainerField fontSize="11" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hCenter" width="759" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="22" value="e-Way Bill" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="1" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field5"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="GSTIN : [gst_no]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="365" fontColor="rgba(0,0,0,255)" input_format="" name="field31"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[cust_ename]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="300" fontColor="rgba(0,0,0,255)" input_format="" name="field95"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vTop" type="label" fontItalic="0" height="26" value="Dispatched From" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="400" fontColor="rgba(0,0,0,255)" input_format="" name="field38"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[comp_address1], [comp_address2]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="325" fontColor="rgba(0,0,0,255)" input_format="" name="comp_name"/>
      <TContainerField fontSize="9" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(0,0,0,255)" backgroundColor="rgba(255,255,255,255)" barcodeFrameType="0" autoHeight="0" aligmentH="hLeft" width="158" borderTop="rgba(0,0,0,255)" groupName="" fontBold="0" aligmentV="vCenter" type="barcode" fontItalic="0" height="114" value="[ewb_qrcode]" fontStrikeout="0" fontFamily="Sans Serif" renderingMode="0" barcodeType="58" ZValue="11" fontUnderline="0" borderLeft="rgba(0,0,0,255)" left="598" borderStyle="solid" barcodeHeight="50" borderWidth="1px" top="25" fontColor="rgba(0,0,0,255)" name="barcode1"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="537" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [einv_irn]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="71" borderStyle="solid" borderWidth="2px" top="75" fontColor="rgba(0,0,0,255)" input_format="" name="field25"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="194" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [einv_ackno]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="71" borderStyle="solid" borderWidth="2px" top="95" fontColor="rgba(0,0,0,255)" input_format="" name="field32"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="194" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [einv_ackdate]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="71" borderStyle="solid" borderWidth="2px" top="115" fontColor="rgba(0,0,0,255)" input_format="" name="field34"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[cust_eadd3], [cust_stnam] - [cust_pin]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="345" fontColor="rgba(0,0,0,255)" input_format="" name="field37"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[comp_address3], [comp_stnam] - [comp_pin]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="345" fontColor="rgba(0,0,0,255)" input_format="" name="field47"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Ack Date" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="115" fontColor="rgba(0,0,0,255)" input_format="" name="field90"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Ack No  " fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="95" fontColor="rgba(0,0,0,255)" input_format="" name="field92"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[ship_addr3], [ship_stnam] - [ship_pin] " fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="471" fontColor="rgba(0,0,0,255)" input_format="" name="field1"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vTop" type="label" fontItalic="0" height="26" value="Ship To" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="400" fontColor="rgba(0,0,0,255)" input_format="" name="field8"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[ship_trdnm]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="426" fontColor="rgba(0,0,0,255)" input_format="" name="field29"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[ship_gstin]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="491" fontColor="rgba(0,0,0,255)" input_format="" name="field43"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[ship_addr1], [ship_addr2]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="451" fontColor="rgba(0,0,0,255)" input_format="" name="field44"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="83" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="e-Way Bill No" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field63"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="176" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_no]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="83" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field59"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[dispatch_addr1], [dispatch_addr2]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="451" fontColor="rgba(0,0,0,255)" input_format="" name="field12"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[dispatch_trdnm]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="426" fontColor="rgba(0,0,0,255)" input_format="" name="field48"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vTop" type="label" fontItalic="0" height="26" value="Bill To" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="380" borderStyle="solid" borderWidth="2px" top="274" fontColor="rgba(0,0,0,255)" input_format="" name="field68"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="GSTIN : [comp_gst_no] , PAN : [pan_no]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="365" fontColor="rgba(0,0,0,255)" input_format="" name="field69"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="347" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="Material Description" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="93" borderStyle="solid" borderWidth="2px" top="544" fontColor="rgba(0,0,0,255)" input_format="" name="field41"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hCenter" width="101" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="Quantity" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="439" borderStyle="solid" borderWidth="2px" top="544" fontColor="rgba(0,0,0,255)" input_format="" name="field42"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hRight" width="121" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="Taxable Amt" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="539" borderStyle="solid" borderWidth="2px" top="544" fontColor="rgba(0,0,0,255)" input_format="" name="field51"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="93" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="HSN Code" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="544" fontColor="rgba(0,0,0,255)" input_format="" name="field53"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hCenter" width="101" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="Tax Rate" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="659" borderStyle="solid" borderWidth="2px" top="544" fontColor="rgba(0,0,0,255)" input_format="" name="field54"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[dispatch_addr3], [dispatch_stnam] - [dispatch_pin]" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="471" fontColor="rgba(0,0,0,255)" input_format="" name="field7"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vTop" type="label" fontItalic="0" height="26" value="Bill From" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="274" fontColor="rgba(0,0,0,255)" input_format="" name="field16"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Ack No  " fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="75" fontColor="rgba(0,0,0,255)" input_format="" name="field6"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Doc No  " fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="28" fontColor="rgba(0,0,0,255)" input_format="" name="field17"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Date" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="48" fontColor="rgba(0,0,0,255)" input_format="" name="field18"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="194" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [sale_date]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="71" borderStyle="solid" borderWidth="2px" top="48" fontColor="rgba(0,0,0,255)" input_format="" name="field10"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="194" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [bill_refno]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="71" borderStyle="solid" borderWidth="2px" top="28" fontColor="rgba(0,0,0,255)" input_format="" name="field19"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="1. e-Way Bill Details" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="150" fontColor="rgba(0,0,0,255)" input_format="" name="field21"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="176" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":  [comp_gst_no]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="83" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field23"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="83" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Generated By" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field26"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="83" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Supply Type" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field28"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="176" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": Outward-Supply" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="83" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field39"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="252" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_tratype]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="358" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field40"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Transaction Type" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="258" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field46"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Approx Distance" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="258" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field56"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_distance] KM" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="358" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field58"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_transmode]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="358" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field62"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Mode" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="258" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field64"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Generated Date" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="508" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field66"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="152" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_date] " fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="608" borderStyle="solid" borderWidth="2px" top="179" fontColor="rgba(0,0,0,255)" input_format="" name="field67"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="152" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_valid]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="608" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field70"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Valid Upto" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="508" borderStyle="solid" borderWidth="2px" top="199" fontColor="rgba(0,0,0,255)" input_format="" name="field71"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="508" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field72"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="152" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="608" borderStyle="solid" borderWidth="2px" top="219" fontColor="rgba(0,0,0,255)" input_format="" name="field73"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="2. Address Details" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="245" fontColor="rgba(0,0,0,255)" input_format="" name="field74"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="380" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="491" fontColor="rgba(0,0,0,255)" input_format="" name="field9"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="3. Goods Details" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="0" borderStyle="solid" borderWidth="1px" top="516" fontColor="rgba(0,0,0,255)" input_format="" name="field75"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand" startNewPage="0" type="MasterData" startNewNumeration="0" bandNo="1" height="25" groupingField="" width="760">
      <TContainerField fontSize="9" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hCenter" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[item_tax_perc]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="659" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field11"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="93" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[item_com_code]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field14"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="41" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[unit_desc]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="499" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field27"/>
      <TContainerField fontSize="9" format="N# ###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hRight" width="61" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[item_qty] " fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="439" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field45"/>
      <TContainerField fontSize="9" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="347" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[item_ename]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="93" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field55"/>
      <TContainerField fontSize="9" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hRight" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="[item_gross_amt]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="539" borderStyle="solid" borderWidth="2px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field20"/>
    </ReportBand>
    <ReportBand name="PageFooterBand" type="PageFooter" bandNo="1" height="204" width="760">
      <TContainerField fontSize="10" format="N" printing="&lt;Page> == &lt;TotalPages>?1:0" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Total Taxable Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field104"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="&lt;Page> == &lt;TotalPages>?1:0" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[gross_amt]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="131" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field111"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="121" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field3"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="371" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field15"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[cgst_val]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="381" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field24"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="     CGST Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="251" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field30"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="     SGST Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="501" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field35"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="129" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[sgst_val]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="631" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field49"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="621" borderStyle="solid" borderWidth="2px" top="11" fontColor="rgba(0,0,0,255)" input_format="" name="field50"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="121" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field52"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[igst_val]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="131" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field57"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="IGST Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field60"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="371" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field61"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[tcs_amt]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="381" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field65"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="     TCS Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="251" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field76"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hCenter" width="11" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=":" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="621" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field77"/>
      <TContainerField fontSize="10" format="N#,###.##2" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hRight" width="129" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="[bill_amt]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="631" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field78"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="121" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="     Total Inv Amt" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="501" borderStyle="solid" borderWidth="2px" top="31" fontColor="rgba(0,0,0,255)" input_format="" name="field79"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="4. Transportation Details" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="55" fontColor="rgba(0,0,0,255)" input_format="" name="field13"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Name" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="104" fontColor="rgba(0,0,0,255)" input_format="" name="field4"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="251" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_transname]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="101" borderStyle="solid" borderWidth="2px" top="104" fontColor="rgba(0,0,0,255)" input_format="" name="field22"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="251" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_transid]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="101" borderStyle="solid" borderWidth="2px" top="84" fontColor="rgba(0,0,0,255)" input_format="" name="field80"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Transporter ID" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="84" fontColor="rgba(0,0,0,255)" input_format="" name="field81"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Doc No." fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="509" borderStyle="solid" borderWidth="2px" top="84" fontColor="rgba(0,0,0,255)" input_format="" name="field33"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_docno]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="609" borderStyle="solid" borderWidth="2px" top="84" fontColor="rgba(0,0,0,255)" input_format="" name="field36"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_docdate]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="609" borderStyle="solid" borderWidth="2px" top="104" fontColor="rgba(0,0,0,255)" input_format="" name="field82"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="101" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Date" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="509" borderStyle="solid" borderWidth="2px" top="104" fontColor="rgba(0,0,0,255)" input_format="" name="field83"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="25" value="5. Vehicle Details" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="127" fontColor="rgba(0,0,0,255)" input_format="" name="field84"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [ewb_vehno]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="76" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field85"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="76" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="Vehicle No" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field86"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="71" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="     From" fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="226" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field87"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="222" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": [dispatch_addr3]" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="301" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field88"/>
      <TContainerField fontSize="10" format="N" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="1" aligmentH="hLeft" width="151" borderTop="rgba(255,255,255,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="20" value=": " fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="609" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field89"/>
      <TContainerField fontSize="10" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="76" borderTop="rgba(255,255,255,255)" groupName="" fontBold="0" aligmentV="vCenter" type="label" fontItalic="0" height="20" value="CEWB No." fontStrikeout="0" fontFamily="Tahoma [MS]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="534" borderStyle="solid" borderWidth="2px" top="156" fontColor="rgba(0,0,0,255)" input_format="" name="field91"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="10" value="" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="184" fontColor="rgba(0,0,0,255)" input_format="" name="field93"/>
      <TContainerField fontSize="8" format="" printing="1" borderBottom="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" borderRight="rgba(255,255,255,255)" rotate="0" backgroundColor="rgba(255,255,255,255)" highlighting="" autoHeight="0" textWrap="0" aligmentH="hLeft" width="759" borderTop="rgba(0,0,0,255)" groupName="" fontBold="1" aligmentV="vCenter" type="label" fontItalic="0" height="10" value="" fontStrikeout="0" fontFamily="Tahoma [MS  ]" renderingMode="0" ZValue="11" fontUnderline="0" borderLeft="rgba(255,255,255,255)" left="1" borderStyle="solid" borderWidth="1px" top="1" fontColor="rgba(0,0,0,255)" input_format="" name="field94"/>
    </ReportBand>
  </Report>
</Reports>
$$, 0, 0, null, false, 2013, true, $$Fixed Size Paper$$, null);
    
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
					min_price, remarks, status, old_pricea, old_priceb, old_pricec, bag_amt, stk_avg_cost,
					calc_avg_cost, disc_qty)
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
						  	((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric,
						    ((xpath('//disc_qty/text()', ixml))[1]::text)::numeric);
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
			PD.stk_avg_cost, PD.calc_avg_cost, PD.disc_qty,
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
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config, PD.disc_qty,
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


CREATE TABLE public.acc_ship_addrs
(
    ship_slno integer NOT NULL,
    ship_lgrtype character varying COLLATE pg_catalog."default" NOT NULL,
    ship_lgrcode integer NOT NULL,
    ship_addrtyp character varying COLLATE pg_catalog."default" NOT NULL,
    ship_trdnm character varying COLLATE pg_catalog."default",
    ship_connam character varying COLLATE pg_catalog."default",
    ship_addr1 character varying COLLATE pg_catalog."default",
    ship_addr2 character varying COLLATE pg_catalog."default",
    ship_addr3 character varying COLLATE pg_catalog."default",
    ship_loc character varying COLLATE pg_catalog."default",
    ship_pin character varying COLLATE pg_catalog."default",
    ship_stcd character varying COLLATE pg_catalog."default",
    ship_stnam character varying COLLATE pg_catalog."default",
    ship_distance integer,
    ship_phone character varying COLLATE pg_catalog."default",
    ship_email character varying COLLATE pg_catalog."default",
    ship_gstin character varying COLLATE pg_catalog."default",
    ship_pan character varying COLLATE pg_catalog."default",
    status boolean NOT NULL,
    CONSTRAINT acc_ship_addrs_pkey PRIMARY KEY (ship_slno)
)

TABLESPACE pg_default;

ALTER TABLE public.acc_ship_addrs
    OWNER to postgres;
-- Index: idx_lgrcode_typ

-- DROP INDEX public.idx_lgrcode_typ;

CREATE INDEX idx_lgrcode_typ
    ON public.acc_ship_addrs USING btree
    (ship_lgrtype COLLATE pg_catalog."default" ASC NULLS LAST, ship_lgrcode ASC NULLS LAST)
    TABLESPACE pg_default;
    
CREATE OR REPLACE FUNCTION public.facc_ship_addrs(
	iflag integer,
	iship_slno integer DEFAULT NULL::integer,
	iship_lgrtype character varying DEFAULT NULL::character varying,
	iship_lgrcode integer DEFAULT NULL::integer,
	iship_addrtyp character varying DEFAULT NULL::character varying,
	iship_trdnm character varying DEFAULT NULL::character varying,
	iship_connam character varying DEFAULT NULL::character varying,
	iship_addr1 character varying DEFAULT NULL::character varying,
	iship_addr2 character varying DEFAULT NULL::character varying,
	iship_addr3 character varying DEFAULT NULL::character varying,
	iship_loc character varying DEFAULT NULL::character varying,
	iship_pin character varying DEFAULT NULL::character varying,
	iship_stcd character varying DEFAULT NULL::character varying,
	iship_stnam character varying DEFAULT NULL::character varying,
	iship_distance integer DEFAULT NULL::integer,
	iship_phone character varying DEFAULT NULL::character varying,
	iship_email character varying DEFAULT NULL::character varying,
	iship_gstin character varying DEFAULT NULL::character varying,
	iship_pan character varying DEFAULT NULL::character varying,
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
		IF NOT EXISTS (SELECT 1 FROM public.acc_ship_addrs WHERE ship_slno = iship_slno) 
		THEN
			SELECT COALESCE(max(ship_slno),0)+1 INTO iship_slno FROM public.acc_ship_addrs;
			INSERT INTO public.acc_ship_addrs(
				ship_slno, ship_lgrtype, ship_lgrcode, ship_addrtyp, ship_trdnm, ship_connam, ship_addr1, ship_addr2,
				ship_addr3, ship_loc, ship_pin, ship_stcd, ship_stnam, ship_distance, ship_phone, ship_email,
				ship_gstin, ship_pan, status)
				VALUES (iship_slno, iship_lgrtype, iship_lgrcode, iship_addrtyp, iship_trdnm, iship_connam, iship_addr1, iship_addr2,
						iship_addr3, iship_loc, iship_pin, iship_stcd, iship_stnam, iship_distance, iship_phone, iship_email,
						iship_gstin, iship_pan, true);
		ELSE
			UPDATE public.acc_ship_addrs
				SET ship_addrtyp=iship_addrtyp, ship_trdnm=iship_trdnm, ship_connam=iship_connam, ship_addr1=iship_addr1,
					ship_addr2=iship_addr2, ship_addr3=iship_addr3, ship_loc=iship_loc, ship_pin=iship_pin,
					ship_stcd=iship_stcd, ship_stnam=iship_stnam, ship_distance=iship_distance, ship_phone=iship_phone, ship_email=iship_email,
					ship_gstin=iship_gstin, ship_pan=iship_pan
				WHERE ship_slno = iship_slno;
		END IF;
		
		OPEN icursor FOR 
		SELECT iship_slno;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.acc_ship_addrs WHERE ship_slno=iship_slno;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--select ledger site list
	THEN
		OPEN icursor FOR
		SELECT ship_slno, ship_addrtyp FROM public.acc_ship_addrs WHERE ship_lgrcode=iship_lgrcode AND ship_lgrtype=iship_lgrtype AND status=true ORDER BY ship_slno;
		RETURN icursor;

	ELSIF (iflag = 4)	--delete
	THEN
		UPDATE public.acc_ship_addrs SET status = false WHERE ship_slno=iship_slno;
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;				

	END IF;
END;
$BODY$;


DROP FUNCTION public.fcontract;

CREATE OR REPLACE FUNCTION public.fcontract(
	iflag integer,
	icontract_id integer DEFAULT NULL::integer,
	icontract_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icustomer_id integer DEFAULT NULL::integer,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	iremarks text DEFAULT NULL::text,
	iactive_status boolean DEFAULT NULL::boolean,
	iitem_xml text DEFAULT NULL::text,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.contracts WHERE contract_id = icontract_id)
		THEN
			icontract_id := (SELECT coalesce(max(contract_id),0)+1 FROM contracts);
			INSERT INTO public.contracts(
				contract_id, contract_date, customer_id, from_date, to_date, remarks, active_status, status)
				VALUES (icontract_id, icontract_date, icustomer_id, ifrom_date, ito_date, iremarks, iactive_status, true);
		ELSE
			UPDATE public.contracts
				SET contract_date = icontract_date, customer_id = icustomer_id, from_date = ifrom_date,
					to_date = ito_date, remarks = iremarks, active_status = iactive_status
				WHERE contract_id = icontract_id;
				
			DELETE FROM contract_items WHERE contract_id = icontract_id;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			INSERT INTO public.contract_items(
				contract_id, item_slno, item_id, unit_id, item_qty, item_rate, disc_perc, notes, status)
				VALUES (icontract_id, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//item_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
						((xpath('//disc_perc/text()', ixml))[1]::text)::numeric,
						(xpath('//notes/text()', ixml))[1], true);
		END LOOP;
		
		OPEN icursor FOR 
		SELECT icontract_id AS contract_id;
		RETURN icursor;			
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT * FROM contracts WHERE contract_id = icontract_id;
		RETURN icursor;

	ELSIF (iflag = 3) --select items
	THEN 
		OPEN icursor FOR
		SELECT CI.*,
			   CASE WHEN iactive_status = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			   UNIT.unit_desc
			FROM contract_items CI
				 INNER JOIN item_master ITEM ON ITEM.item_id = CI.item_id
				 INNER JOIN units UNIT ON UNIT.unit_id = CI.unit_id
			WHERE CI.contract_id = icontract_id
			ORDER BY CI.item_slno;
		RETURN icursor;

	ELSIF (iflag = 4)	--delete
	THEN
		DELETE FROM contract_items WHERE contract_id = icontract_id;
		DELETE FROM contracts WHERE contract_id = icontract_id;		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--customer detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iactive_status = true THEN cust_tname ELSE cust_ename END AS cust_name,
			CASE WHEN iactive_status = true THEN cust_tadd1 ELSE cust_eadd1 END AS cust_address,
			CASE WHEN iactive_status = true THEN cust_tadd2 ELSE cust_eadd2 END AS cust_place,
			cust_id, cust_phone1
			FROM customers
			WHERE cust_id = icustomer_id;
		RETURN icursor;
		
	ELSIF (iflag = 6)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iactive_status = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			ITEM.item_id, IUR.sales_pricea, IUR.max_price, IUR.unit_id, IUR.cost_price, IUR.min_price,
			UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code
			FROM
				item_master ITEM
				INNER JOIN item_unit_rates IUR ON IUR.item_id = ITEM.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = IUR.unit_id
			WHERE ITEM.item_id = icustomer_id AND (CASE WHEN iuser_id > 0 THEN IUR.unit_id = iuser_id ELSE IUR.unit_slno = 0 END);
		RETURN icursor;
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
		SELECT item_id, unit_id, item_qty FROM public.contract_items WHERE contract_id = iso_cust_id ORDER BY item_slno;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

