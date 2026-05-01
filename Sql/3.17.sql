--insert into table columns from 2382
ALTER TABLE public.sales_return
    ADD COLUMN ret_sup_type character varying COLLATE pg_catalog."default";
update public.sales_return set ret_sup_type = case when igst_val > 0 then 'Inter-State Sales' else 'Local Sales' end;
ALTER TABLE public.sales_return
    ALTER COLUMN ret_sup_type SET NOT NULL;


ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_loc_sal bigint;
	
ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_igst_sal bigint;
        
ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_cgst_tax bigint;
    
ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_sgst_tax bigint;
	
ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_igst_tax bigint;
	
ALTER TABLE public.sale_return_details
    ADD COLUMN lgr_cess_tax bigint;
    
update public.sale_return_details
set lgr_loc_sal = 100020,
	lgr_igst_sal = 100020,
	lgr_cgst_tax = 100092,
	lgr_sgst_tax = 100092,
	lgr_igst_tax = 100092,
	lgr_cess_tax = 100139;    
    
    
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_loc_sal SET NOT NULL;
	
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_igst_sal SET NOT NULL;
	
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_cgst_tax SET NOT NULL;
	
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_sgst_tax SET NOT NULL;
	
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_igst_tax SET NOT NULL;
	
ALTER TABLE public.sale_return_details
    ALTER COLUMN lgr_cess_tax SET NOT NULL;	    
    
    
--insert into table columns from 2382
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2394,	529,	44,	$$cgst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2395,	529,	45,	$$cgst_amt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2396,	529,	46,	$$sgst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2397,	529,	47,	$$igst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2398,	529,	48,	$$igst_amt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2399,	529,	49,	$$lgr_loc_ret$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2400,	529,	50,	$$lgr_cgst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2401,	529,	51,	$$lgr_sgst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2402,	529,	52,	$$lgr_igst_ret$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2403,	529,	53,	$$lgr_igst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2404,	529,	54,	$$lgr_cess_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	28);

    
    
                
--fsalesreturn function   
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
	ireturn_apprvd boolean DEFAULT NULL::boolean,
	itotal_cgst numeric DEFAULT NULL::numeric,
	itotal_sgst numeric DEFAULT NULL::numeric,
	itotal_igst numeric DEFAULT NULL::numeric,
	iret_sup_type character varying DEFAULT NULL::character varying)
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
			agent_id, cgst_val, sgst_val, igst_val, return_type, enable_unloading, return_apprvd, ret_sup_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    itotal_cgst, --CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst, --CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst, --CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END,
				    ireturn_type, ienable_unloading, ireturn_apprvd, iret_sup_type) RETURNING sr_id INTO var_returnid;
					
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
					itotal_cgst, --CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_sgst, --CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_igst, --CASE WHEN var_cgst = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END,
					icess_amt, 0, (iother_charge + iitem_cooly + iitem_freight), 0, iround_off, isr_amount,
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
					sale_det_id, sales_data, lgr_loc_sal, lgr_igst_sal, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax)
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
							((xpath('//item_cgst_perc/text()', var_xml))[1]::text)::numeric,  --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							((xpath('//item_cgst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							((xpath('//item_sgst_perc/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							((xpath('//item_sgst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							((xpath('//item_igst_perc/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
							((xpath('//item_igst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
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
							var_temprow.sale_det_id, var_salesarray,
							((xpath('//lgr_loc_sal/text()', var_xml))[1]::text)::bigint,
							((xpath('//lgr_igst_sal/text()', var_xml))[1]::text)::bigint,
							((xpath('//lgr_cgst_tax/text()', var_xml))[1]::text)::bigint,
							((xpath('//lgr_sgst_tax/text()', var_xml))[1]::text)::bigint,
							((xpath('//lgr_igst_tax/text()', var_xml))[1]::text)::bigint,
							((xpath('//lgr_cess_tax/text()', var_xml))[1]::text)::bigint);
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
						((xpath('//item_cgst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						((xpath('//item_sgst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						((xpath('//item_igst_amt/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, isr_amount,
						((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
						((xpath('//item_id/text()', var_xml))[1]::text)::integer,
						((xpath('//unit_id/text()', var_xml))[1]::text)::integer,
						((xpath('//item_qty/text()', var_xml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', var_xml))[1]::text,
						(xpath('//service_item/text()', var_xml))[1]::text, true,
					   	((xpath('//item_cgst_perc/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
					    ((xpath('//item_sgst_perc/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
						((xpath('//item_igst_perc/text()', var_xml))[1]::text)::numeric, --CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			SRD.cgst_perc, SRD.cgst_amt, SRD.sgst_perc, SRD.sgst_amt, SRD.igst_perc, SRD.igst_amt,
			SRD.lgr_loc_sal, SRD.lgr_igst_sal, SRD.lgr_cgst_tax, SRD.lgr_sgst_tax, SRD.lgr_igst_tax, SRD.lgr_cess_tax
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
				ITEM.service_item, ITEM.item_com_code,
				SRD.cgst_perc, SRD.cgst_amt, SRD.sgst_perc, SRD.sgst_amt, SRD.igst_perc, SRD.igst_amt,
				SRD.lgr_loc_sal, SRD.lgr_igst_sal, SRD.lgr_cgst_tax, SRD.lgr_sgst_tax, SRD.lgr_igst_tax, SRD.lgr_cess_tax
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
			CUST.cust_ename, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_pin, CUST.ecommerce_gstin,
			CASE WHEN CUST.state_code = COMP.state_code THEN true ELSE false END AS local_sales
		FROM
			public.customers CUST
			INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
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
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb WHEN iprice_level = 3 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
				CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount WHEN iprice_level = 2 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
				STOCK.stock, EAN.ean_code, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS cess_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS cgst_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS sgst_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS igst_perc,
				TAX.sgst_retsal_lgr, TAX.sgst_retsaltax_lgr, TAX.cgst_retsaltax_lgr, TAX.igst_retsal_lgr, TAX.igst_retsaltax_lgr, TAX.cess_retsaltax_lgr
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

    

