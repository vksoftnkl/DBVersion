--alter function
--app_utils.fm_sales_categories
DROP FUNCTION IF EXISTS app_utils.fm_sales_categories;

CREATE OR REPLACE FUNCTION app_utils.fm_sales_categories(
	iflag integer,
	icategory_id integer DEFAULT NULL::integer,
	icategory_short character varying DEFAULT NULL::character varying,
	icategory_name character varying DEFAULT NULL::character varying,
	icategory_status character varying DEFAULT NULL::character varying,
	icategory_group integer DEFAULT NULL::integer,
	icategory_config character varying DEFAULT NULL::character varying,
	iinvoice_print_style integer DEFAULT NULL::integer,
	iinvoice_print_copies integer DEFAULT NULL::integer,
	iinvoice_crprint_copies integer DEFAULT NULL::integer,
	iinvoice_no_type character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	istarting_billno integer DEFAULT NULL::integer,
	iprint_style character varying DEFAULT NULL::character varying,
	iinvoice_no_format character varying DEFAULT NULL::character varying,
	iinvoice_no_count integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) THEN --insert OR update	
		IF NOT EXISTS (SELECT 1 FROM public.sales_categories WHERE category_id = icategory_id)
		THEN	
			INSERT INTO public.sales_categories(
				category_short, category_name, category_status, category_group, category_config, invoice_print_style,
				invoice_print_copies, invoice_crprint_copies, invoice_no_type, print_style, invoice_no_format, invoice_no_count,
				cat_created_on, cat_created_by)
				VALUES(icategory_short, icategory_name, icategory_status, icategory_group, icategory_config, iinvoice_print_style,
					   iinvoice_print_copies, iinvoice_crprint_copies, iinvoice_no_type, string_to_array(iprint_style,',')::int[],
					   iinvoice_no_format, iinvoice_no_count, NOW(), iuser_name) RETURNING category_id INTO icategory_id;
		ELSE
			UPDATE public.sales_categories
				SET category_short = icategory_short,
					category_name = icategory_name,
					category_group = icategory_group,
					category_status = icategory_status,
					category_config = icategory_config,
					invoice_print_style = iinvoice_print_style,
					invoice_print_copies = iinvoice_print_copies, 
					invoice_crprint_copies = iinvoice_crprint_copies,
					invoice_no_type = iinvoice_no_type,
					print_style = string_to_array(iprint_style,',')::int[],
					invoice_no_format = iinvoice_no_format,
					invoice_no_count = iinvoice_no_count,
					cat_modified_on = NOW(),
					cat_modified_by = iuser_name
				WHERE category_id = icategory_id;
		END IF;
		
		IF (istarting_billno > 0)
		THEN
			INSERT INTO public.sales(
				acc_year, voucher_no, company_id, sale_category, sale_no, sale_date, sale_cust_id, price_level,
				user_id, bill_refno, status, gst_type, state_code, sal_sup_type)
				VALUES (iacc_year, 0, icategory_group, icategory_id, istarting_billno-1, NOW(),
						(SELECT max(cust_id) FROM public.customers), 1, iuser_id, 'Opn', false, 'UnRegistered', '33', 'Local Sales');
		END IF;		
		
		IF (istarting_billno != -1)
		THEN
			OPEN icursor FOR 
			SELECT 1;
			RETURN icursor;
		ELSE
			RETURN icursor;
		END IF;
		
	ELSIF (iflag = 2) THEN 	--select	 
		OPEN icursor FOR
		SELECT * FROM public.sales_categories WHERE category_id = icategory_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) THEN	--delete
		UPDATE public.sales_categories SET category_status = 'N' WHERE category_id = icategory_id;
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;



--fsales
DROP FUNCTION IF EXISTS public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ihold_id bigint DEFAULT NULL::bigint,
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
	iaddl_disc1 numeric DEFAULT NULL::numeric,
	ijson_data json DEFAULT NULL::json,
	iclose_cur boolean DEFAULT NULL::boolean,
	itotal_cgst_amt numeric DEFAULT NULL::numeric,
	itotal_sgst_amt numeric DEFAULT NULL::numeric,
	itotal_igst_amt numeric DEFAULT NULL::numeric,
	isal_sup_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE
	jobj JSONB;
	jdetail JSONB;
	jbatchobj JSONB;
	jbatch JSONB;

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
DECLARE temp_deldate      TIMESTAMP WITHOUT TIME ZONE;
DECLARE tmp_salesvalid    BOOLEAN DEFAULT FALSE;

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
DECLARE alw_acc_ent BOOL DEFAULT TRUE;
DECLARE tmp_bill_status CHARACTER VARYING DEFAULT 'Pending';

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		IF (isal_sup_type != 'Local Sales') THEN
			RAISE EXCEPTION 'Supply Type Error';
		END IF;
		
		audit_userid := iuser_id;
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 32);
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);

		DELETE FROM public.inv_hold_list WHERE hld_id = ihold_id;

		/*IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			ivoucher_no = 0;
			ibill_refno = '';
		END IF;*/
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT invoice_prefix FROM public.users_list WHERE user_id = iuser_id) END ,						  
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'ddMonyy'), '/') END) AS tmp_prefix_text,
					invoice_no_type, invoice_no_format, invoice_no_count INTO temprow
				FROM public.sales_categories
				WHERE category_id = isale_category;			
			
			SELECT COALESCE(MAX(sale_no),0)+1 INTO isale_no
				FROM public.sales
				WHERE acc_year = iacc_year
						AND company_id = icompany_id
						AND sale_category = isale_category AND
					  CASE WHEN temprow.invoice_no_type = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN temprow.invoice_no_type = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN temprow.invoice_no_type = 'User Wise' THEN user_id = iuser_id
						   ELSE sale_no > 0 END;

			IF (ibill_refno = '' OR ibill_refno IS NULL) THEN
				ibill_refno := temprow.invoice_no_format;
				ibill_refno := REPLACE(ibill_refno, '[Bill No]', CONCAT(temprow.tmp_prefix_text, CASE WHEN temprow.invoice_no_count > 0 THEN LPAD(isale_no::text, temprow.invoice_no_count, '0') ELSE isale_no::text END));
				ibill_refno := REPLACE(ibill_refno, '[YY-YY]', CONCAT(SUBSTRING(iacc_year,3,2), '-', SUBSTRING(iacc_year,8,2)));
				temprow := null;
			END IF;
				
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id, branch_id)
				VALUES (isale_date, iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
						ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, true, iuser_id,
						icounter, isession_id, ibranch_id) RETURNING trans_id INTO ivoucher_no;
						
			UPDATE public.customers SET billed_date = isale_date::date WHERE cust_id = isale_cust_id;
			
			--Postpone account entries
			alw_acc_ent = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 108);
			tmp_bill_status = (SELECT CASE WHEN alw_acc_ent THEN 'Delivered' ELSE 'Pending' END);
			
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO auditjson;
			
			SELECT session_id, del_chit_no, del_taken, array_to_string(print_count, ','),
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category,
				   sale_no, dispatch_id, user_id, so_id, sal_del_status, del_date, sales_valid
			INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id,
				 inputSlno, tmp_bill_status, temp_deldate, tmp_salesvalid
			FROM
				public.sales
			WHERE
				acc_year = iacc_year
				AND voucher_no = ivoucher_no;
			
			alw_acc_ent = (SELECT CASE WHEN tmp_bill_status = 'Delivered' THEN true ELSE false END);
			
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
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no /*AND ls_tran_type = 5*/ GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no /*AND ls_tran_type = 5*/;
			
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
		
		IF (icredit_amount > 0 AND alw_acc_ent)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks, narration, branch_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date::date, ibill_refno, '', 'R', 0, 'Cr',
						ivoucher_no, isale_cust_id, isale_date::date, ibill_refno, isale_date::date + (interval '1 day' * idue_days),
				 		ibill_amt, icredit_amount, true, ibill_refno, isession_id, iuser_id, iremarks, itmpcredit_detail, 1);
		END IF;
		
		--tender list
		jdetail := ijson_data->'TenderJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
		LOOP
			IF ((jobj->>'Type')::INT = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv
					FROM public.loyaltysch_list
					WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0, -(jobj->>'Amount')::NUMERIC,
							-((jobj->>'Amount')::NUMERIC / loyaltypv)::NUMERIC(15,2), 0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - (jobj->>'Amount')::NUMERIC,
						ls_points = ls_points - ((jobj->>'Amount')::NUMERIC / loyaltypv)::numeric(15,2)
					WHERE ls_id = 1
						  AND ls_cust_id = isale_cust_id;
					
				loyaltypv := 0;
						
			ELSIF ((jobj->>'Type')::INT = 5)	--sales return redemption
			THEN
				jbatch := ijson_data->'RRNJSON';
				FOR jbatchobj IN SELECT * FROM jsonb_array_elements(jbatch::JSONB)
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, 5, isale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -(jbatchobj->>'Amount')::NUMERIC,
					 	0, true, iremarks, true, iuser_id, isession_id, ibill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year
					 		  AND origin_voucher = (jbatchobj->>'VchrNo')::BIGINT
					 		  AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_sess_tenders(
				atd_det_id, atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_card_bank, atd_card_no,
				atd_card_expiry, atd_card_refno, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				VALUES (default, icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 5,
						ivoucher_no, isale_date, ibill_refno, isale_cust_id, (jobj->>'Type')::INT, (jobj->>'Id')::INT, (jobj->>'Lgr')::BIGINT,
						(jobj->>'Amount')::NUMERIC, (jobj->>'SPerc')::NUMERIC, (jobj->>'SAmt')::NUMERIC, (jobj->>'Total')::NUMERIC,
						(jobj->>'Refund')::NUMERIC, jobj->>'Bank', jobj->>'CardNo', NULLIF(jobj->>'Date', '')::DATE,
						jobj->>'Notes', iuser_id, icounter, true, false, NOW(), iuser_name);
						
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, icompany_id, ivoucher_no, isale_date, ibill_refno, isale_cust_id,
					   (jobj->>'Type')::INT, (jobj->>'Id')::INT, (jobj->>'Lgr')::BIGINT, (jobj->>'Amount')::NUMERIC,
					   (jobj->>'SPerc')::NUMERIC, (jobj->>'SAmt')::NUMERIC, iuser_id, true, isession_id, icounter,
					   jobj->>'Bank', jobj->>'CardNo', NULLIF(jobj->>'Date', '')::DATE, jobj->>'Notes');
		END LOOP;
		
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1, sal_del_status, sal_sup_type, del_date)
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
			 		CASE WHEN chitno is null THEN 0 ELSE chitno END, deltaken, false, false, --tmp_salesvalid,
					true, iuser_id,
			 		icounter, iremarks, isurcharge_amt, isession_id, itender_amt, irefund_amt, itcs_perc,
					itcs_amt, itotal_weight, idispatch_id, igst_type, istate_code,
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address, iagent_id, iagent_comm_amt,
					itotal_cgst_amt,	--			    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst_amt, 	--				CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst_amt,	--				CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END,
					iaddl_disc1, tmp_bill_status, isal_sup_type, temp_deldate) RETURNING sale_id INTO saleid;
	
			
		jobj := ijson_data->'EwbJSON';
		INSERT INTO public.sales_tranlog(
			voucher_no, acc_year, company_id, sale_id, sale_date, bill_refno, gross_value, cgst_value, sgst_value, igst_value, cess_value,
			tcs_value, other_charge, discount, round_off, bill_value, bill_remarks, cust_id, cust_name, cust_addr1, cust_addr2, cust_addr3,
			cust_loc, cust_pin, cust_stcd, cust_gsttype, cust_gstin, cust_ecom_gstin, reverse_charge, igston_intra, supply_type, subsupply_type,
			doc_type, ewb_vehno, ewb_transmode, ewb_transid, ewb_transnam, ewb_distance, ewb_docno, ewb_docdate, ewb_vehtype, ewb_tratype,
			ship_trdnm, ship_addr1, ship_addr2, ship_addr3, ship_loc, ship_pin, ship_stcd, ship_gstin, dispatch_trdnm, dispatch_addr1,
			dispatch_addr2, dispatch_addr3, dispatch_loc, dispatch_pin, dispatch_stcd, status, user_id, voucher_type, ship_stnam,
			dispatch_stnam, cust_stnam)
			VALUES (ivoucher_no, iacc_year, icompany_id, saleid, isale_date, ibill_refno, igross_amt,
					itotal_cgst_amt,			--CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_sgst_amt,			--CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_igst_amt,			--CASE WHEN otherstate = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END,
					icess_amt, itcs_amt,
					(iother_charge + iitem_cooly + iitem_freight), icash_disc_amt, iround_off, ibill_amt,
					iremarks, isale_cust_id, jobj->>'CustName', jobj->>'CustAddr1', jobj->>'CustAddr2', jobj->>'CustAddr3', jobj->>'CustLoc',
					NULLIF(jobj->>'CustPin', '')::INT, jobj->>'CustStdcd', igst_type, jobj->>'CustGstin', jobj->>'EcomGstin', 'N', 'N',
					jobj->>'SupplyType', NULLIF(jobj->>'SubSupplyType', '')::INT, CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END,
					jobj->>'VehNo', NULLIF(jobj->>'TransMode', '')::INT, jobj->>'TransId', jobj->>'TransNam', NULLIF(jobj->>'Distance', '')::INT,
					jobj->>'DocNo', NULLIF(jobj->>'DocDate', '')::DATE, jobj->>'VehType', NULLIF(jobj->>'TraType', '')::INT, NULLIF(jobj->>'ShipTrdnm', ''), NULLIF(jobj->>'ShipAddr1', ''),
					NULLIF(jobj->>'ShipAddr2', ''), NULLIF(jobj->>'ShipAddr3', ''), NULLIF(jobj->>'ShipLoc', ''), NULLIF(jobj->>'ShipPin', '')::INT, NULLIF(jobj->>'ShipStcd', ''), NULLIF(jobj->>'ShipGstin', ''),
					NULLIF(jobj->>'DispTrdnm', ''), NULLIF(jobj->>'DispAddr1', ''), NULLIF(jobj->>'DispAddr2', ''), NULLIF(jobj->>'DispAddr3', ''), NULLIF(jobj->>'DispLoc', ''), NULLIF(jobj->>'DispPin', '')::INT,
					NULLIF(jobj->>'DispStcd', ''), true, iuser_id, 5, NULLIF(jobj->>'ShipStnam',''), NULLIF(jobj->>'DispStnam', ''), jobj->>'CustStnam');
					
		IF (auditjson is not null) THEN
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, ioriginal_record=>auditjson, iuser_id=>audit_userid, ilog_remarks=>iedit_remarks);
		END IF;
			 
		IF (alw_acc_ent) THEN
			jdetail := ijson_data->'VoucherJSON';
			FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date, ibill_refno, isale_date,
						   ibill_refno, null, jobj->>'CrDr', (jobj->>'Lgr')::BIGINT, (jobj->>'OLgr')::BIGINT,
					   	(jobj->>'Amount')::NUMERIC, 'Y', jobj->>'Notes', true, isession_id);
			END LOOP;
		END IF;

		
		jdetail := ijson_data->'ItemJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB) LOOP	
			jbatch := jobj->'BatchArr';
			FOR jbatchobj IN SELECT * FROM jsonb_array_elements(jbatch::JSONB) LOOP
			
				saleqty = ((jbatchobj->>'Qty')::NUMERIC *
						   CASE WHEN (jobj->>'UomQty')::NUMERIC = 0
						   		THEN COALESCE(NULLIF((jobj->>'QtyLen')::NUMERIC,0),1)
						   ELSE 1 END);
						   
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year
						  		  AND company_id = icompany_id
						  		  AND item_id = (jobj->>'ItemId')::BIGINT
						  		  AND unit_id = (jobj->>'UnitId')::BIGINT
						  		  AND godown_id = (jbatchobj->'Godown')::BIGINT
						  		  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  AND CASE
						  				WHEN (jobj->>'Batch')::INT = 1 THEN max_price = (jobj->>'Mrp')::NUMERIC
						  			   	WHEN (jobj->>'Batch')::INT = 2 THEN batch_no = jbatchobj->>'BatchNo'
									ELSE unit_id > 0 END
						 )STOCK;
								  
				IF EXISTS (SELECT 1 FROM public.item_unit_rates IUR
						   			 INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
						   		WHERE IUR.item_id = (jobj->>'ItemId')::BIGINT
						   			  AND IUR.unit_id = (jobj->>'UnitId')::BIGINT
						   			  AND IUR.unit_slno != 0
						   			  AND ITM.batch_config = 0
						   			  AND ITM.auto_break = true
						   			  AND saleqty > COALESCE(avail_stock,0))
				THEN
					SELECT unit_id FROM public.item_unit_rates INTO inputUnitID
						WHERE item_id = (jobj->>'ItemId')::BIGINT AND
							  unit_slno = (SELECT unit_slno - 1 FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = (jobj->>'UnitId')::INT);
							  
					SELECT unit_slno INTO inputSlno  FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = inputUnitID;
					SELECT unit_slno INTO outputSlno FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = (jobj->>'UnitId')::BIGINT;
					convFactor := 1;
					FOR temprow IN
						SELECT child_conversion FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_slno BETWEEN inputSlno+1 AND outputSlno ORDER BY unit_slno ASC
					LOOP
						convFactor = convFactor * temprow.child_conversion;
					END LOOP;
					
					splitQty := CEIL((saleqty - coalesce(avail_stock,0))/convFactor);

					PERFORM public.fsplit_stock(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, iregional:=true, isplit_date:=isale_date,
												igodown_id:=(jbatchobj->>'Godown')::INT, iitem_id:=(jobj->>'ItemId')::INT, ifrom_unit:=inputUnitID,
											    ito_unit:=(jobj->>'UnitId')::INT, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id,
											    iitem_name:=jobj->>'Name', inegatvie_stock:=(jobj->>'NegStock')::BOOLEAN);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year
								  	  AND company_id = icompany_id
								  	  AND godown_id = (jbatchobj->>'Godown')::BIGINT
							    	  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  	  AND item_id = (jobj->>'ItemId')::BIGINT
								  	  AND unit_id = (jobj->>'UnitId')::BIGINT
									  AND CASE
						  					WHEN (jobj->>'Batch')::INT = 1 THEN max_price = (jobj->>'Mrp')::NUMERIC
						  			   		WHEN (jobj->>'Batch')::INT = 2 THEN batch_no = jbatchobj->>'BatchNo'
										ELSE unit_id > 0 END
								 ) STOCK;
				END IF;
						
				IF ((jobj->>'NegStock')::BOOLEAN = FALSE AND saleqty > coalesce(avail_stock,0)) THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', jobj->>'Name', avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								jobj->>'Ean', (jbatchobj->>'Godown')::BIGINT, (jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::BIGINT, 0,
								(jobj->>'Cost')::NUMERIC, (jobj->>'Actual')::NUMERIC, (jobj->>'Mrp')::NUMERIC, (jobj->>'CostWot')::NUMERIC, 0)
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
						(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no, serial_no, expiry_date,
					 	 curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, order_qty, item_qty, qty_length, free_tag,
					 	 item_rate, rate_btax, item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
						 bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt, inclusive_tax, item_tax_perc, item_tax_amt,
						 cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit, cess_amt, item_freight,
					 	 item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price, min_price, selling_price, sold_price,
						 item_profit, ps_id, ps_remarks, is_free, salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot,
						 item_adis1_perc, item_adis1_amt, item_uom_qty, lgr_loc_sal, lgr_igst_sal, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax)
						VALUES (ivoucher_no, iacc_year, saleid, (jobj->>'Slno')::INT, (jobj->>'OrdDetId')::BIGINT,
								temprow.stock_id, temprow.batch_date, temprow.batch_no, temprow.serial_no, temprow.expiry_date,
								(jobj->>'Stock')::NUMERIC, jobj->>'Ean', (jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::BIGINT, temprow.godown_id,
					 			(jobj->>'Weight')::NUMERIC, (jobj->>'OrdQty')::NUMERIC, balanceqty, (jobj->>'QtyLen')::NUMERIC, jobj->>'FreeTag',
								(jobj->>'Rate')::NUMERIC, (jobj->>'RateBtax')::NUMERIC, (jobj->>'DisPerc')::NUMERIC, (jobj->>'DisQty')::NUMERIC,
								(jobj->>'Discount')::NUMERIC, (jobj->>'SchPerc')::NUMERIC, (jobj->>'SchQty')::NUMERIC, (jobj->>'SchAmt')::NUMERIC,
								(jobj->>'BSchPerc')::NUMERIC, (jobj->>'BSchAmt')::NUMERIC, (jobj->>'CDPerc')::NUMERIC, (jobj->>'CDAmt')::NUMERIC,
								(jobj->>'Gross')::NUMERIC, iinclusive_tax, (jobj->>'TaxPerc')::NUMERIC, (jobj->>'TaxAmt')::NUMERIC,
								(jobj->>'CgstPerc')::NUMERIC, (jobj->>'CgstAmt')::NUMERIC, (jobj->>'SgstPerc')::NUMERIC, (jobj->>'SgstAmt')::NUMERIC,
								(jobj->>'IgstPerc')::NUMERIC, (jobj->>'IgstAmt')::NUMERIC,
	 				 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::numeric,3) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::numeric,3) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
					 			--CASE WHEN otherstate = false THEN 0 ELSE (jobj->>'TaxPerc')::NUMERIC END,
						 		--CASE WHEN otherstate = false THEN 0 ELSE ROUND((jobj->>'TaxAmt')::NUMERIC,12) END,
						 		(jobj->>'CessPerc')::NUMERIC, (jobj->>'CessUom')::NUMERIC, (jobj->>'CessAmt')::NUMERIC, (jobj->>'Fright')::NUMERIC,
								(jobj->>'FrightAmt')::NUMERIC, (jobj->>'Cooly')::NUMERIC, (jobj->>'CoolyAmt')::NUMERIC, (jobj->>'NetAmt')::NUMERIC,
								CASE WHEN (jobj->>'Batch')::INT = 1 THEN temprow.cost_price WHEN (mastercost = false) THEN temprow.cost_price ELSE (jobj->>'Cost')::NUMERIC END,
								(jobj->>'Mrp')::NUMERIC, (jobj->>'Min')::NUMERIC, (jobj->>'Actual')::NUMERIC, (jobj->>'Sold')::NUMERIC, (jobj->>'Profit')::NUMERIC,
								(jobj->>'PsId')::INT, jobj->>'PsName', jobj->>'IsFree', (jobj->>'SmanId')::BIGINT, jobj->>'Remarks', true, (jobj->>'PriceLvl')::INT,
							   	jobj->>'Service', (jobj->>'SoldWot')::NUMERIC,
								CASE WHEN (jobj->>'Batch')::INT = 1 THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE (jobj->>'CostWot')::NUMERIC END,
							   	NULL, NULL, (jobj->>'UomQty')::NUMERIC,
							   (jobj->>'lgr_loc_sal')::bigint, (jobj->>'lgr_igst_sal')::bigint, (jobj->>'lgr_cgst_tax')::bigint,
								(jobj->>'lgr_sgst_tax')::bigint, (jobj->>'lgr_igst_tax')::bigint, (jobj->>'lgr_cess_tax')::bigint);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year
								AND stock_id = temprow.stock_id
								AND jobj->>'Service' = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
			
			IF ((jobj->>'CgstAmt')::NUMERIC IS NULL) THEN
				RAISE EXCEPTION '%, %',(jobj->>'CgstAmt')::numeric, jobj->>'Name';
			END IF;
			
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
						((jobj->>'Gross')::NUMERIC - (jobj->>'CDAmt')::NUMERIC), (jobj->>'TaxPerc')::NUMERIC, 
						(jobj->>'CgstAmt')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'SgstAmt')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'IgstAmt')::NUMERIC, --CASE WHEN otherstate = false THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'CessAmt')::NUMERIC,
						ibill_amt,
						(jobj->>'Slno')::INT,
						(jobj->>'ItemId')::BIGINT,
						(jobj->>'UnitId')::INT,
						(jobj->>'TaxQty')::NUMERIC,
						jobj->>'HSN', jobj->>'Service', true,
					    (jobj->>'CgstPerc')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::NUMERIC,3) END,
						(jobj->>'SgstPerc')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::NUMERIC,3) END,
						(jobj->>'IgstPerc')::NUMERIC, --CASE WHEN otherstate = false THEN 0 ELSE (jobj->>'TaxPerc')::NUMERIC END,
						(jobj->>'CessPerc')::NUMERIC,
						(jobj->>'RateBtax')::NUMERIC,
						(jobj->>'NetAmt')::NUMERIC,
					   	((jobj->>'Discount')::NUMERIC + (jobj->>'SchAmt')::NUMERIC + (jobj->>'BSchAmt')::NUMERIC + (jobj->>'CDAmt')::NUMERIC));
						
			INSERT INTO public.sale_bill_items(
				bill_seq_id, bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id,
				bill_unit_id, bill_item_qty, bill_item_rate, bill_item_disc_perc, bill_item_disc_amt,
				bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
				VALUES (DEFAULT, NOW(), ivoucher_no, ibill_refno, isale_date, isale_cust_id,
						(jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::INT, (jobj->>'TaxQty')::NUMERIC, (jobj->>'Rate')::NUMERIC, (jobj->>'DisPerc')::NUMERIC,
						(jobj->>'Discount')::NUMERIC, (jobj->>'Sold')::NUMERIC, (jobj->>'Mrp')::NUMERIC, (jobj->>'Cost')::NUMERIC, icompany_id);
		END LOOP;
			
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
					SELECT SUM(LY.loyalty_pv)::decimal(15,2), SUM(LY.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
					FROM 
						(
						SELECT DISTINCT SD.item_slno, SD.net_amount, SUM(SD.item_qty*ITEM.loyalty_pv) AS loyalty_pv
						FROM public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true
						GROUP BY SD.item_slno, SD.net_amount) LY;
											
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(LY.net_amount)::decimal(15,2) INTO loyaltyamt
					FROM 
						(SELECT DISTINCT SD.item_slno, SD.net_amount 
						FROM public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true
						GROUP BY SD.item_slno, SD.net_amount) LY;			
				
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
						SELECT SUM(LY.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM 
							(SELECT DISTINCT SD.item_slno, SD.net_amount 
							FROM 
	 							public.sale_details SD
								INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
								WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
		  							CASE
	 								WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
									END
							GROUP BY SD.item_slno, SD.net_amount) LY;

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
	IF EXISTS (
    	SELECT 1
    		FROM public.acc_vouchers
    		WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
    		HAVING ROUND(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END), 2) > 0.01 --> 0.01
	)
	THEN
    	SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n'),
			    ABS(SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE -AV.amount END))
    		INTO iremarks, ibill_amt
    		FROM public.acc_vouchers AV
    			INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    		WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

    	--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
		RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        USING DETAIL = format('Difference Amount: %s', ibill_amt),
              HINT = format('Remarks: %s', iremarks),
              ERRCODE = 'P0001';
			  
    	RETURN;
	END IF;

		
	--STOCK DATA VERIFICATION
	SELECT
    	COALESCE(SUM(dtl.item_qty), 0),
    	COALESCE(SUM(dtl.item_qty) FILTER (WHERE dtl.service_item = 'N'), 0)
	INTO
    	ibank_amount,
    	itender_amt
	FROM
    	public.sale_details AS dtl
	WHERE
    	dtl.acc_year   = iacc_year
    	AND dtl.voucher_no = ivoucher_no;

			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (coalesce(itender_amt, 0) != -coalesce(igross_amt, 0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', itender_amt, igross_amt;
		RETURN;
	END IF;
	
	IF (coalesce(ibags_count, 0) != coalesce(ibank_amount, 0))
	THEN
		RAISE EXCEPTION  'Bags Count: %, Inserted Bags Count: %', ibags_count, itender_amt;
		RETURN;
	END IF;
	
	OPEN icursor FOR
	SELECT
		ivoucher_no AS voucher_no,
		ibill_refno AS bill_refno,
		iso_id AS so_no,
		iregional AS data_exp_apl,
		ienable_loyalty AS einvoice,
		ienable_freight AS eway_bill,
		ienable_promotion AS auto_sms;
	RETURN NEXT icursor;
	
	IF (iclose_cur)
	THEN
		CLOSE icursor;
	END IF;
	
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
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, SD.item_uom_qty,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, AVG(SD.cost_wot) AS cost_price_wot, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount,
			CASE WHEN SD.service_item = 'Y' THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock, SD.item_adis1_perc, SD.item_adis1_amt,
			SD.cgst_perc, SD.cgst_amt, SD.sgst_perc, SD.sgst_amt, SD.igst_perc, SD.igst_amt,
			SD.lgr_loc_sal, SD.lgr_igst_sal, SD.lgr_cgst_tax, SD.lgr_sgst_tax, SD.lgr_igst_tax, SD.lgr_cess_tax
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
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code, SD.item_uom_qty,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname, ITEM.item_com_code,
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level, SD.item_adis1_perc, SD.item_adis1_amt,
				SD.cgst_perc, SD.cgst_amt, SD.sgst_perc, SD.sgst_amt, SD.igst_perc, SD.igst_amt,
				SD.lgr_loc_sal, SD.lgr_igst_sal, SD.lgr_cgst_tax, SD.lgr_sgst_tax, SD.lgr_igst_tax, SD.lgr_cess_tax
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
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no AND ls_tran_type = 5 GROUP BY ls_id, ls_cust_id) SCH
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
		
		ibill_refno := CONCAT('Hld/', (SELECT coalesce(max(sale_id)+1, 0) FROM sales WHERE sales_held = true));
		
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
			 user_id, counter, remarks, gst_type, state_code, sal_sup_type)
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
					iuser_id, icounter, iremarks, igst_type, istate_code, isal_sup_type) RETURNING sale_id INTO saleid;
					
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
			 	salesman_id, remarks, status, price_level, service_item, cost_wot,
				lgr_loc_sal, lgr_igst_sal, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax,
				cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt)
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
					   	(xpath('//service_item/text()', ixml))[1], ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
					    ((xpath('//lgr_loc_sal/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_igst_sal/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_cgst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_igst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_sgst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_cess_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//cgst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//cgst_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//sgst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//sgst_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//igst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//igst_amt/text()', ixml))[1]::text)::numeric);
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
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan,
			CASE WHEN CUST.state_code = COMP.state_code THEN true ELSE false END AS local_sales
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT ls_points AS cust_points
						FROM public.loyaltysch_tran_hdr
						WHERE ls_cust_id = isale_cust_id --AND ls_id = 1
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
		-- bcoz the price level changes query is there only 9944660434
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.weigh_scale,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name, RATE.unit_rmks,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS cess_perc,			
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS cess_unit,
			UNIT.decimal_count, ITEM.batch_config,
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 2 THEN RATE.sales_priceb - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 3 THEN RATE.sales_pricec - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 4 THEN RATE.sales_priced - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount
				 WHEN iprice_level = 2 THEN IGROUP.priceb_discount
				 WHEN iprice_level = 3 THEN IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, ITEM.item_barcode AS barcode,
			(REORDER.min_level - coalesce(STOCK.stock, 0)) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				 ELSE true END AS allow_negative_stock, QWS.json_qws,
			CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS sgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS cgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS igst_perc,
			TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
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
					WHERE acc_year = iacc_year
						  AND item_id = RATE.item_id
						  AND unit_id = RATE.unit_id
						  AND company_id = icompany_id
						  AND CASE WHEN ienable_loading = false THEN godown_id = GDN.godown_id ELSE godown_id > 0 END
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT min_level
					FROM public.item_reorders
					WHERE item_id = RATE.item_id
						  AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
			LEFT JOIN LATERAL (
				SELECT csr_disc_qty
					FROM public.cust_item_rates
					WHERE csr_cust_id = iso_id
						  AND csr_item_id = RATE.item_id
						  AND csr_unit_id = RATE.unit_id
			) CSR ON TRUE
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
		SELECT WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty, WOD.disc_amount,
				WOD.detail_id, WOD.promo_flag
			FROM public.web_order_detail WOD				
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE WOD.order_id = ivoucher_no
				AND ITEM.item_comp_id IN (0, icompany_id)
				AND WOD.status = true
				AND WOD.completed = false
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
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt * 100 / ((SOD.item_qty * SOD.rate_btax) - SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,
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
			ITEM.item_com_code, (REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS tax_gst_rate,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS tax_cess_perc,			
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS tax_cess_unit,
			CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS tax_sgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS tax_cgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS tax_igst_perc,
			TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year
								AND company_id = icompany_id
								AND item_id = SOD.item_id
								AND unit_id = SOD.unit_id
								AND CASE WHEN allgdnstk = false THEN godown_id = SOD.godown_id ELSE godown_id > 0 END
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN public.item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year
							AND RSOD.so_id = iso_id
							AND RSOD.so_completed = false
							AND RSOD.so_canceled = false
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
		SELECT return_refno, sr_date FROM public.sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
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
		SELECT TNDR.*, LGR.ledger_ename
			FROM public.acc_sess_tenders TNDR
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TNDR.atd_tndr_ledger
			WHERE TNDR.atd_acc_year = iacc_year AND TNDR.atd_vchr_no = ivoucher_no
			ORDER BY TNDR.atd_det_id;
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
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, 100151, temprow.sale_cust_id);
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
		IF EXISTS (
    		SELECT 1
    			FROM public.acc_vouchers
    			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
    			GROUP BY voucher_no
    			HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) > 0.01
		)
		THEN
    		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n'),
				    ABS(SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE -AV.amount END))
    			INTO iremarks, ibill_amt
    			FROM public.acc_vouchers AV
    				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

			--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
			RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        	USING DETAIL = format('Difference Amount: %s', ibill_amt),
              	HINT = format('Remarks: %s', iremarks),
              	ERRCODE = 'P0001';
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
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 2 THEN RATE.sales_priceb - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 3 THEN RATE.sales_pricec - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 4 THEN RATE.sales_priced - COALESCE(CSR.csr_disc_qty, 0)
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
				SELECT csr_disc_qty
					FROM public.cust_item_rates
					WHERE csr_cust_id = isale_cust_id
						  AND csr_item_id = RATE.item_id
						  AND csr_unit_id = RATE.unit_id
			) CSR ON TRUE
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
		
	ELSIF (iflag = 57) THEN			--update bill delivery status	
		jdetail := ijson_data->'BillsJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
		LOOP
			UPDATE public.sales
				SET sal_del_status = jobj->>'status'
				WHERE acc_year = iacc_year
					AND voucher_no = (jobj->>'voucher_no')::bigint
				RETURNING * INTO temprow;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint;
					
			IF (temprow.credit_amount > 0) THEN
				INSERT INTO public.acc_pendings
					(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
					VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
							temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date, temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
				 			temprow.bill_amt, temprow.credit_amount, true, temprow.bill_refno, temprow.session_id, temprow.user_id, temprow.remarks);
			END IF;
			
			jbatchobj := jobj->'VoucherJSON';
			FOR jbatch IN SELECT * FROM jsonb_array_elements(jbatchobj::JSONB)
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES ((jobj->>'voucher_no')::bigint, iacc_year, temprow.company_id, 5, temprow.sale_date, temprow.bill_refno, temprow.sale_date,
						    temprow.bill_refno, null, jbatch->>'CrDr', (jbatch->>'Lgr')::bigint, (jbatch->>'OLgr')::bigint,
					   		(jbatch->>'Amount')::numeric, 'Y', jbatch->>'Notes', true, temprow.session_id);
			END LOOP;
			
			--credit and debit verification
			IF EXISTS (
    			SELECT 1 FROM public.acc_vouchers
    				WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint
    				GROUP BY voucher_no
    				HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) > 0.04
			)
			THEN
    			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n') 
    				INTO iremarks
					FROM public.acc_vouchers AV
    					 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
					WHERE AV.acc_year = iacc_year AND AV.voucher_no = (jobj->>'voucher_no')::bigint;

    			RAISE EXCEPTION '%', iremarks;
    			RETURN;
			END IF;
			
		END LOOP;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 58) THEN			--update bill delivery status
		UPDATE public.sales
			SET sal_del_status = icust_address
			WHERE acc_year = iacc_year
				AND voucher_no = ANY(string_to_array(icust_name, ',')::bigint[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 59) THEN			--update bill remarks
		UPDATE public.sales
			SET remarks = iremarks
			WHERE acc_year = iacc_year
				AND voucher_no = ivoucher_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;				
		
	END IF;
END;
$BODY$;


--app_utils fm_item_master
DROP FUNCTION IF EXISTS public.fitem;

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
    VOLATILE PARALLEL UNSAFE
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

	ELSIF (iflag = 13) THEN		--delete unit
	
		IF NOT EXISTS (
        	SELECT 1 
        	FROM public.stocks 
        	WHERE item_id = iitem_id 
          		AND unit_id = iitem_comp_id
    	)
		THEN
    		-- delete specific unit-rate
    		DELETE FROM public.item_unit_rates
     			WHERE item_id = iitem_id
       				AND unit_id = iitem_comp_id;

    		-- re-order remaining unit numbers
    		UPDATE public.item_unit_rates
       			SET unit_slno = unit_slno - 1,
           			modified_on = NOW()
     			WHERE item_id = iitem_id
       				AND unit_slno > isupplier_id;

    		OPEN icursor FOR SELECT 1;
    		RETURN NEXT icursor;

		ELSE
    		OPEN icursor FOR SELECT 2;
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
						
			--stock insert
			IF (((xpath('//stock/text()', tempxml))[1]::text)::numeric > 0) THEN
				INSERT INTO public.stocks
					(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
					godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
					VALUES (0, '2025-2026', NOW(), 1, 'Opn', NULL, 8, iitem_id, isupplier_id,
							((xpath('//stock/text()', tempxml))[1]::text)::numeric, 0, 0, 0, 0, 0);
			END IF;
			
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
		
	ELSIF (iflag = 18) THEN		--get current stock
	
		OPEN icursor FOR		
		SELECT
    		u.unit_desc,
    		SUM(COALESCE(s.stock, 0)) AS stock
		FROM public.stocks s
			JOIN public.units u ON u.unit_id = s.unit_id
		WHERE s.acc_year = iitem_code
  				AND s.item_id  = iitem_id
		GROUP BY u.unit_desc
		HAVING SUM(COALESCE(s.stock, 0)) <> 0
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
		
	ELSIF (iflag = 20) THEN	--company list
		OPEN icursor FOR
		SELECT comp_id, comp_name
			FROM public.companys
			WHERE is_active = true
			
		UNION ALL
		
		SELECT 0, 'All Company'
			FROM public.configs
			WHERE conf_id = 65
			AND conf_value = 'No'
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) THEN 	--tax list
	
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
		
	ELSIF (iflag = 24) THEN		--select unit detail
	
		OPEN icursor FOR
		SELECT 
    		unit_id,
			CASE 
        		WHEN unit_weight > 0 
            	THEN FORMAT('%s-%s', unit_desc, unit_weight)
        		ELSE unit_desc
    		END AS unit_desc
		FROM public.units
		WHERE unit_id = iitem_id;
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
		
	ELSIF (iflag = 29) THEN			--select bill categories
		OPEN icursor FOR
		SELECT CAT.category_id, CONCAT(CAT.category_name, ' (', CMP.comp_short, ')') AS category_name
	   		FROM public.sales_categories CAT
				 INNER JOIN public.companys CMP ON CMP.comp_id = CAT.category_group
			WHERE CAT.category_status = 'Y'
				AND CAT.invoice_print_apl is not null
		UNION ALL
		SELECT 0, 'Do Not Copy';
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;


--alter grid_query 627
update grid_details set grid_sql = $$SELECT
	CUST.gst_no, CUST.cust_ename, SAL.bill_refno, to_char(SAL.sale_date, 'dd-Mon-yyyy'), SAL.bill_amt, CONCAT(SC.state_code,'-',SC.state_name), 'N' AS rev_charge,
	'Regular B2B' AS invoice_type, '' AS ecommerce_gstin,
	SD.item_tax_perc, SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable_value,
	SUM(SD.cess_amt)::DECIMAL(15,2) AS cess_amt
FROM
	sales SAL
	INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
	INNER JOIN state_codes SC ON SC.state_code = SAL.state_code
	INNER JOIN LATERAL (
		SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cess_amt, SD.item_tax_perc, SD.item_tax_amt
			FROM sale_details SD 
			WHERE SD.acc_year = 'iacc_year' AND SD.voucher_no = SAL.voucher_no AND SD.status = true
	) SD ON SD.voucher_no = SAL.voucher_no
WHERE
	SAL.acc_year = 'iacc_year' AND SAL.company_id = icompany_id AND SAL.status = true AND
	SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
	SAL.gst_type = 'Regular' --AND (SD.item_tax_perc > 0 OR SD.cess_amt > 0)
GROUP BY
	CUST.gst_no, CUST.cust_ename, SAL.bill_refno, SAL.sale_date, SAL.bill_amt, SC.state_code, SC.state_name, SD.item_tax_perc
ORDER BY
	SAL.sale_date;$$ where grid_id = 627;



--add menu for perumal agency sticker printing menu
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (238, 3, $$Custom Sticker$$, null, false, 5.1, null, null, null, null);
	
--add grids 838, 839, 840
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (838, $$Customer Sticker (1) - Perumal Agency$$, null, NULL, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (839, $$Customer Sticker (2) - Perumal Agency$$, null, NULL, $$QtRPT$$, null, -1, $$Ascending$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (840, $$Customer Sticker (3) - Perumal Agency$$, null, NULL, $$QtRPT$$, null, -1, $$Ascending$$, true, null);	
	
	
DROP FUNCTION IF EXISTS public.fthird_party_bills;

CREATE OR REPLACE FUNCTION public.fthird_party_bills(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	icity_id character varying DEFAULT NULL::character varying,
	iarea_id character varying DEFAULT NULL::character varying,
	icustomer_id integer DEFAULT NULL::integer,
	isalesman_id character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ibill_xml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml           XML;
DECLARE voucherslno    BIGINT;
DECLARE ivoucher_no    BIGINT;
DECLARE isale_category INTEGER;

BEGIN
	IF (iflag = 1) 	--select customers
	THEN
		OPEN icursor FOR
				SELECT SAL.voucher_no, SAL.bill_refno, SAL.bill_amt, SAL.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, '' AS second_id, '' AS second_name,
			   '' AS second_add1, '' AS second_add2, SAL.salesman_id[1] AS sman_id,
			   (SELECT emp_name FROM public.employee_master WHERE emp_id = SAL.salesman_id[1]) AS sman_name
		 	FROM public.sales SAL
		    	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 /*LEFT JOIN LATERAL (
					 SELECT sale_cust_id, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
				 LEFT JOIN public.customers SECCUST ON SECCUST.cust_id = DSR.session_id*/
			WHERE SAL.acc_year = iacc_year AND company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END AND
				  CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
		 	/*GROUP BY DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, CUST.cust_id, CUST.cust_ename,
					 CUST.cust_eadd1, CUST.cust_eadd2, AREA.area_sort, CUST.sort_order,
					 SECCUST.cust_id, SECCUST.cust_ename, SECCUST.cust_eadd1, SECCUST.cust_eadd2, SAL.salesman_id
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;*/
			ORDER BY SAL.voucher_no;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --save bills
	THEN	
		FOREACH ixml in array xpath('//BillsList', XMLPARSE(CONTENT ibill_xml))
		LOOP
			SELECT category_id INTO isale_category
				FROM public.sales_categories
				WHERE category_group = ((xpath('//company_id/text()', ixml))[1]::text)::integer AND category_status = 'Y' LIMIT 1;
			
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = ((xpath('//company_id/text()', ixml))[1]::text)::integer AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id)
				VALUES (((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, voucherslno,
						((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
						(xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
						(xpath('//bill_refno/text()', ixml))[1],
						((xpath('//bill_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//customer_id/text()', ixml))[1]::text)::integer, true, true, iuser_id)
						RETURNING trans_id INTO ivoucher_no;
						
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, surcharge_amt, tender_amt, refund_amt, tcs_perc,
			 tcs_amt, salesman_id, session_id, gst_type, state_code, sal_sup_type)
			VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone, 0,
					((xpath('//customer_id/text()', ixml))[1]::text)::integer, null,
					null, null, null, null, null, isale_category, 1, null,
					(xpath('//bill_refno/text()', ixml))[1], 'Third Party', 'Credit', 0, null,
			 		null,
			 		null, null, null,
			 		null, null, null, null, null,
			 		null, 0, 0, 0, 0, 0,
			 		0, 0, 0, 0, 0, 0,
			 		0, 0, 0, 0, ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 0,
			 		null, 0, 0, 0,
					null, null,
			 		null, null, false, false, true, iuser_id,
			 		null, null, 0, 0, 0, 0, 0, string_to_array((xpath('//sman_id/text()', ixml))[1]::text,',')::int[],
				   ((xpath('//session_id/text()', ixml))[1]::text)::integer, 'UnRegistered', '33', 'Local Sales');
						
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
						(xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Cr',
					   100020, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				status)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
					   (xpath('//bill_refno/text()', ixml))[1], ((xpath('//bill_date/text()', ixml))[1]::text)::timestamp without time zone,
					   (xpath('//bill_refno/text()', ixml))[1], null, 'Dr',
					   ((xpath('//customer_id/text()', ixml))[1]::text)::integer, 100020,
					   ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, 'Y', true);
					   
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer, 5, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
						(xpath('//bill_refno/text()', ixml))[1], '', 'R', 0, 'Cr',
						ivoucher_no, ((xpath('//customer_id/text()', ixml))[1]::text)::integer,
						((xpath('//bill_date/text()', ixml))[1]::text)::date, (xpath('//bill_refno/text()', ixml))[1],
						((xpath('//bill_date/text()', ixml))[1]::text)::date + (interval '1 day' * 1),
				 		((xpath('//bill_amount/text()', ixml))[1]::text)::numeric,
						((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, true,
						(xpath('//bill_refno/text()', ixml))[1], null, iuser_id, null);
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--companys list
	THEN
		OPEN icursor FOR
		--NEIVELI ITC
		SELECT comp_id, comp_name FROM companys WHERE is_active = true /*and comp_id IN (3,4)*/ ORDER BY comp_id;
		--SELECT comp_id, comp_name FROM companys WHERE is_active = true and comp_id IN (3,4) ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	----Existence of Payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable FROM acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = iuser_id AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete bill
	THEN
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = iuser_id;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = iuser_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select customer
	THEN
		OPEN icursor FOR
		SELECT cust_id, cust_ename, cust_eadd1, cust_eadd2, cust_phone1 FROM public.customers WHERE cust_id = iuser_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select customer using name
	THEN
		OPEN icursor FOR
		SELECT cust.cust_id, cust.cust_ename, cust.cust_eadd1, cust.cust_eadd2, emp.emp_id, emp.emp_name
			FROM public.customers cust
				 inner join public.employee_master emp on lower(emp.emp_name) = lower(isalesman_id)
			WHERE lower(cust.cust_ename) = lower(iacc_year);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)
	THEN
		OPEN icursor FOR
		select comp.comp_id, comp.comp_short, bill.voucher_no, bill.bill_refno, bill.sale_date, bill.bill_amt
			from public.companys comp
	 			 left join lateral (select voucher_no, company_id, bill_refno, sale_date, bill_amt from public.sales where sale_cust_id = iuser_id and sale_date::date = ifrom_date order by voucher_no) bill on bill.company_id = comp.comp_id
			where comp.is_active = true
			order by comp_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


DROP FUNCTION IF EXISTS app_utils.fx_pos_session;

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
    VOLATILE PARALLEL UNSAFE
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
				END AS status_text,
			 	EXISTS (
        			SELECT 1
        				FROM public.inv_hold_list h
        				WHERE h.hld_voucher = 5
          					AND h.hld_session = ps.sess_id
          					AND h.hld_status = TRUE
				) AS has_hold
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


DROP FUNCTION IF EXISTS public.floyalty_schemes;

CREATE OR REPLACE FUNCTION public.floyalty_schemes(
	iflag integer,
	ils_id integer DEFAULT NULL::integer,
	ils_name character varying DEFAULT NULL::character varying,
	ils_start_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ils_end_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ils_active boolean DEFAULT NULL::boolean,
	ils_type character varying DEFAULT NULL::character varying,
	ils_bill_type character varying DEFAULT NULL::character varying,
	ils_cust_type character varying DEFAULT NULL::character varying,
	ils_cust_codes character varying DEFAULT NULL::character varying,
	ils_comp_id integer DEFAULT NULL::integer,
	ils_item_type character varying DEFAULT NULL::character varying,
	ils_recur_apl boolean DEFAULT NULL::boolean,
	ils_bal_apl boolean DEFAULT NULL::boolean,
	ipoints_xml character varying DEFAULT NULL::character varying,
	igift_xml character varying DEFAULT NULL::character varying,
	iuser_code integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ils_point_inr numeric DEFAULT NULL::numeric)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor      refcursor DEFAULT 'cursor';
DECLARE ils_code     varchar;
DECLARE ixml   	     XML;
DECLARE ilsrdm_no    INTEGER;
DECLARE ilsrdm_refno INTEGER;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.loyaltysch_list WHERE ls_id = ils_id)
		THEN
			ils_id := (SELECT COALESCE(max(ls_id),0)+1 FROM public.loyaltysch_list);
			ils_code := CONCAT('Loy-', ils_id);
			
			INSERT INTO public.loyaltysch_list(
				ls_id, ls_code, ls_name, ls_type, ls_start_date, ls_end_date, ls_recur_apl, ls_bal_apl,
				ls_comp_id, ls_bill_type, ls_cust_type, ls_item_type, ls_cust_codes, ls_point_inr,
				ls_active, status, ts_date)
				VALUES (ils_id, ils_code, ils_name, ils_type, ils_start_date, ils_end_date, ils_recur_apl,
						ils_bal_apl, ils_comp_id, ils_bill_type, ils_cust_type, ils_item_type,
						string_to_array(ils_cust_codes, ',')::int[], ils_point_inr, ils_active, true, NOW());

		ELSE
			DELETE FROM public.loyaltysch_points WHERE lspt_ls_id = ils_id;
			DELETE FROM public.loyaltysch_gift WHERE gift_ls_id = ils_id;
			
			UPDATE public.loyaltysch_list
				SET ls_name=ils_name, ls_type=ils_type, ls_start_date=ils_start_date, ls_end_date=ils_end_date,
					ls_recur_apl=ils_recur_apl, ls_bal_apl=ils_bal_apl, ls_comp_id=ils_comp_id,
					ls_bill_type=ils_bill_type, ls_cust_type=ils_cust_type, ls_item_type=ils_item_type,
					ls_cust_codes=string_to_array(ils_cust_codes, ',')::int[], ls_point_inr=ils_point_inr,
					ls_active=ils_active, ts_date=NOW()
				WHERE ls_id=ils_id;
		END IF;	
		
		FOREACH ixml in array xpath('//PVList', XMLPARSE(CONTENT ipoints_xml))
		LOOP
			INSERT INTO public.loyaltysch_points(
				lspt_ls_id, lspt_slno, lspt_item_id, lspt_unit_id, lspt_exceeds, lspt_each, lspt_factor,
				lspt_points, status, ts_date)
				VALUES (ils_id, ((xpath('//lspt_slno/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//lspt_exceeds/text()', ixml))[1]::text)::numeric,
						((xpath('//lspt_each/text()', ixml))[1]::text)::numeric,
						(((xpath('//lspt_points/text()', ixml))[1]::text)::numeric / ((xpath('//lspt_each/text()', ixml))[1]::text)::numeric)::DECIMAL(15,4),
						((xpath('//lspt_points/text()', ixml))[1]::text)::numeric, true, NOW());
		END LOOP;
		
		FOREACH ixml in array xpath('//PrizeList', XMLPARSE(CONTENT igift_xml))
		LOOP
			INSERT INTO public.loyaltysch_gift(
				gift_ls_id, gift_slno, gift_item_id, gift_unit_id, gift_points,
				gift_repeat, status, ts_date)
				VALUES (ils_id, ((xpath('//gift_slno/text()', ixml))[1]::text)::integer,
						((xpath('//gift_item_id/text()', ixml))[1]::text)::integer,
						((xpath('//gift_unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//gift_points/text()', ixml))[1]::text)::numeric,
						((xpath('//gift_repeat/text()', ixml))[1]::text)::boolean, true, NOW());
		END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select scheme
	THEN
		OPEN icursor FOR
		SELECT * FROM public.loyaltysch_list WHERE ls_id = ils_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --select customers
	THEN
		OPEN icursor FOR
		SELECT TMP.*
			FROM
				public.loyaltysch_list SCHEME
				LEFT JOIN LATERAL (
					SELECT type_id AS group_id, type_name AS group_name FROM cust_types WHERE type_id = ANY(SCHEME.ls_cust_codes) AND SCHEME.ls_cust_type = 'Selected Types'
					UNION ALL
					SELECT area_id, area_name FROM area_master WHERE area_id = ANY(SCHEME.ls_cust_codes) AND SCHEME.ls_cust_type = 'Selected Areas'
					UNION ALL
					SELECT cust_id, CASE WHEN iregional THEN cust_tname ELSE cust_ename END FROM customers WHERE cust_id = ANY(SCHEME.ls_cust_codes) AND SCHEME.ls_cust_type = 'Selected Customers'
				) TMP ON true
			WHERE
				SCHEME.ls_id = ils_id -- AND TMP.group_id > 0
			ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) --select pv detail
	THEN
		OPEN icursor FOR
		SELECT
			TMP.*, PV.lspt_item_id, PV.lspt_unit_id, PV.lspt_exceeds, PV.lspt_each, PV.lspt_points
			FROM
				public.loyaltysch_points PV
				INNER JOIN public.loyaltysch_list SCHEME ON SCHEME.ls_id = PV.lspt_ls_id
				LEFT JOIN LATERAL (
					SELECT category_name AS group_name, '' AS unit_desc FROM item_categories WHERE category_id = PV.lspt_item_id AND SCHEME.ls_item_type = 'Selected Brands'
					UNION ALL
					SELECT item_group_name, '' FROM item_group_master WHERE item_group_id = PV.lspt_item_id AND SCHEME.ls_item_type = 'Selected Groups'
					UNION ALL
					SELECT CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END, UNIT.unit_desc FROM item_master ITEM LEFT JOIN units UNIT ON UNIT.unit_id = PV.lspt_unit_id WHERE ITEM.item_id = PV.lspt_item_id AND SCHEME.ls_item_type = 'Selected Items'
				)TMP ON true
			WHERE PV.lspt_ls_id = ils_id
			ORDER BY PV.lspt_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) --select prize
	THEN
		OPEN icursor FOR
		SELECT
			GIFT.gift_points, GIFT.gift_item_id, GIFT.gift_unit_id, UNIT.unit_desc,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN GIFT.gift_repeat THEN 'Yes' ELSE 'No' END AS repeated
			FROM
				public.loyaltysch_gift GIFT
				INNER JOIN public.item_master ITEM ON ITEM.item_id = GIFT.gift_item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = GIFT.gift_unit_id
			WHERE
				GIFT.gift_ls_id = ils_id
			ORDER BY
				GIFT.gift_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--prize for current pv
	THEN
		OPEN icursor FOR
		SELECT
			CUST.cust_id, SAL.ls_points, GIFT.item_ename, GIFT.gift_points, SCHEME.ls_recur_apl,
			CASE WHEN iregional THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name, CUST.cust_phone1,
			CASE
				WHEN GIFT.gift_repeat THEN trunc(SAL.ls_points / GIFT.gift_points, 0)::numeric
				WHEN GIFT.gift_points is not null THEN 1
			END AS gift_qty
			FROM
				public.loyaltysch_tran_hdr SAL
				INNER JOIN public.customers CUST ON CUST.cust_id = SAL.ls_cust_id
				INNER JOIN public.loyaltysch_list SCHEME ON SCHEME.ls_id = SAL.ls_id
				LEFT JOIN LATERAL (
					SELECT ITEM.item_ename, GIFT.gift_repeat, GIFT.gift_points
						FROM public.loyaltysch_gift GIFT
							 INNER JOIN item_master ITEM ON ITEM.item_id = GIFT.gift_item_id
						WHERE GIFT.gift_ls_id = SAL.ls_id AND
							  GIFT.gift_points <= SAL.ls_points
						ORDER BY GIFT.gift_slno DESC LIMIT 1
				) GIFT ON true
			WHERE
				SAL.ls_id = ils_id AND SAL.ls_cust_id = ils_comp_id;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 8)	--insert redeem
	THEN
		SELECT
			coalesce(max(lsrdm_no), 0)+1 INTO ilsrdm_no
			FROM public.loyaltysch_redeem;
			
		SELECT
			coalesce(max(lsrdm_refno), 0)+1 INTO ilsrdm_refno
			FROM public.loyaltysch_redeem
			WHERE lsrdm_ls_id = ils_id;
			
		INSERT INTO public.loyaltysch_redeem(
			lsrdm_no, lsrdm_refno, lsrdm_date, lsrdm_ls_id, lsrdm_cust_id, lsrdm_rdmamt, lsrdm_balamt, lsrdm_gift_id, lsrdm_gift_qty, lsrdm_remarks, lsrdm_user_id, lsrdm_counter, ts_date, ts_status)
			VALUES (ilsrdm_no, ilsrdm_refno, ils_start_date, ils_id, ils_comp_id, ils_point_inr, 0, 0, ils_name::numeric, ils_cust_type, iuser_code, ils_cust_codes, NOW(), true);
			
		INSERT INTO public.loyaltysch_tran_dtl(
			ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
			ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
			VALUES (ils_id, ils_comp_id, 24, ils_start_date, 0, ilsrdm_refno::text,
					ilsrdm_refno, 0, 0, -ils_point_inr, 0, NOW(), true);
					
		UPDATE public.loyaltysch_tran_hdr
			SET ls_points = ls_points - ils_point_inr
			WHERE ls_id = ils_id AND ls_cust_id = ils_comp_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--select item group
	THEN
		IF (ils_item_type = 'Selected Items')
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
					RATE.unit_id, UOM.unit_desc
				FROM public.item_master ITEM
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
					 INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
				WHERE ITEM.item_id = ils_id;
		ELSIF (ils_item_type = 'Selected Groups')
		THEN
			OPEN icursor FOR
			SELECT item_group_name AS item_name, '' AS unit_id, '' AS unit_desc FROM public.item_group_master WHERE item_group_id = ils_id;
		ELSIF (ils_item_type = 'Selected Brands')
		THEN
			OPEN icursor FOR
			SELECT category_name AS item_name, '' AS unit_id, '' AS unit_desc FROM public.item_categories WHERE category_id = ils_id;
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--select customer group
	THEN
		IF (ils_cust_type = 'Selected Customers')
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN iregional THEN cust_tname ELSE cust_ename END AS cust_name FROM public.customers WHERE cust_id = ils_id;
			RETURN NEXT icursor;
		ELSIF (ils_cust_type = 'Selected Types')
		THEN
			OPEN icursor FOR
			SELECT type_name AS cust_name FROM public.cust_types WHERE type_id = ils_id;
			RETURN NEXT icursor;
		ELSIF (ils_cust_type = 'Selected Areas')
		THEN
			OPEN icursor FOR
			SELECT area_name AS cust_name FROM public.area_master WHERE area_id = ils_id;
			RETURN NEXT icursor;
		END IF;
		
	ELSIF (iflag = 13)	--prize product
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, RATE.unit_id, UOM.unit_desc
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
				 INNER JOIN public.units UOM ON UOM.unit_id = RATE.unit_id
			WHERE ITEM.item_id = ils_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--delete
	THEN
		UPDATE public.loyaltysch_list SET status = false, ts_date = NOW() WHERE ls_id = ils_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15) --loyalty programs
	THEN 		
		OPEN icursor FOR
		SELECT ls_id, ls_name FROM public.loyaltysch_list WHERE ls_active = true AND status = true ORDER BY ls_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 16)	--select customer using mobile no
	THEN
		OPEN icursor FOR
		SELECT cust_id FROM customers WHERE REPLACE(cust_phone1,' ','') = REPLACE(ils_name,' ','') LIMIT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

DROP FUNCTION IF EXISTS app_utils.fx_loy_item_redemption;

CREATE OR REPLACE FUNCTION app_utils.fx_loy_item_redemption(
	iflag integer,
	ilrdm_br_id integer DEFAULT NULL::integer,
	ilrdm_div_id integer DEFAULT NULL::integer,
	ilrdm_comp_id integer DEFAULT NULL::integer,
	ilrdm_acc_year character varying DEFAULT NULL::character varying,
	ilrdm_vchr_no bigint DEFAULT NULL::bigint,
	ilrdm_rdm_id bigint DEFAULT NULL::bigint,
	ilrdm_rdm_no character varying DEFAULT NULL::character varying,
	ilrdm_rdm_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ilrdm_cust_id bigint DEFAULT NULL::bigint,
	ilrdm_total_pts numeric DEFAULT NULL::numeric,
	ilrdm_less_pts numeric DEFAULT NULL::numeric,
	ilrdm_bal_pts numeric DEFAULT NULL::numeric,
	ilrdm_usr_id integer DEFAULT NULL::integer,
	ilrdm_emp_id bigint DEFAULT NULL::bigint,
	ilrdm_usr_name character varying DEFAULT NULL::character varying,
	ilrdm_counter character varying DEFAULT NULL::character varying,
	ilrdm_otp_no character varying DEFAULT NULL::character varying,
	ilrdm_rdm_notes character varying DEFAULT NULL::character varying,
	iitem_xml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE
	icursor REFCURSOR DEFAULT 'cursor';
	v_vchno	BIGINT;
	ixml XML;

	temprow RECORD;
	v_stkarray BIGINT[];
	v_qty NUMERIC DEFAULT 0;
	v_balqty NUMERIC DEFAULT 0;
	v_tot_wot NUMERIC DEFAULT 0;
	v_tot_price	NUMERIC DEFAULT 0;

BEGIN
	IF (iflag = 1) THEN		--item detail
	
		OPEN icursor FOR
		SELECT
			ITM.item_id, ITM.batch_config, ITM.item_tname, ITM.item_ename, ITM.item_barcode,
			RAT.unit_id, RAT.cost_price, RAT.cost_wot, RAT.max_price, RAT.godown_id, UN.unit_desc, STK.stock, STK.godown_name,
			CASE WHEN ilrdm_cust_id = 1 THEN RAT.sales_pricea
				 WHEN ilrdm_cust_id = 2 THEN RAT.sales_priceb
				 WHEN ilrdm_cust_id = 3 THEN RAT.sales_pricec
				 WHEN ilrdm_cust_id = 4 THEN RAT.sales_priced
			END AS selling_price
		FROM
			public.item_master ITM
			INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITM.item_id AND RAT.unit_id = ilrdm_rdm_id
			INNER JOIN public.units UN ON UN.unit_id = RAT.unit_id
			LEFT JOIN LATERAL (
				SELECT
				 	SUM(STK.stock) AS stock,
					GDN.godown_id,
					GDN.godown_name
				FROM
				 	public.stocks STK
					INNER JOIN public.godowns GDN ON GDN.godown_id = STK.godown_id
				WHERE
					STK.branch_id = ilrdm_br_id
					AND STK.company_id = ilrdm_comp_id
					AND STK.acc_year = ilrdm_acc_year
					AND STK.item_id = RAT.item_id
					AND STK.unit_id = RAT.unit_id
					AND STK.godown_id = RAT.godown_id
				GROUP BY
					GDN.godown_id,
					GDN.godown_name
			) STK ON true
		WHERE
			ITM.item_id = ilrdm_vchr_no
			AND ITM.service_item = false;
				 
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2) THEN		--barcode
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITM.item_status, ITM.batch_config
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITM ON ITM.item_id = EAN.item_id
			WHERE lower(EAN.ean_code) = lower(ilrdm_acc_year)
				AND ITM.status = true;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 3) THEN		--customer info
	
		OPEN icursor FOR
		SELECT CUS.cust_id, CUS.cust_ename, CUS.cust_eadd2, CUS.cust_phone1, CUS.whatsapp_no, CUS.cust_tname, CUS.price_level, TYP.type_name
			FROM public.customers CUS
				 INNER JOIN public.cust_types TYP ON TYP.type_id = CUS.cust_type
			WHERE CUS.cust_id = ilrdm_vchr_no;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 4) THEN		--loyalty points
		OPEN icursor FOR
		SELECT SUM(HDR.ls_points * SCH.ls_point_inr)::decimal(15, 2) AS total_pts
			FROM public.loyaltysch_tran_hdr HDR
				 INNER JOIN public.loyaltysch_list SCH ON SCH.ls_id = HDR.ls_id
			WHERE HDR.ls_cust_id = ilrdm_vchr_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN 		--insert
	
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header
					  	WHERE branch_id = ilrdm_br_id
					  		  AND company_id = ilrdm_comp_id
					  		  AND acc_year = ilrdm_acc_year
					  		  AND trans_id = ilrdm_vchr_no)
		THEN
			v_vchno = (SELECT COALESCE(max(voucher_slno), 0)+1
							 	FROM public.acc_voucher_header
				   					WHERE branch_id = ilrdm_br_id
				   			  			AND company_id = ilrdm_comp_id
				   			  			AND acc_year = ilrdm_acc_year
				   			  			AND voucher_code = 52);
					   
			ilrdm_rdm_no = CONCAT((SELECT CONCAT(prefix_code, '/')
									FROM public.companys
									WHERE comp_id = ilrdm_comp_id
								   			AND prefix_code != ''),
								  (SELECT voucher_short
							  		FROM public.acc_voucher_types
							  		WHERE voucher_id = 52),
								  '-', v_vchno);
							
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno,
				bill_date, bill_amount, bill_refno, ledger_code, voucher_status, sms, status, user_id, counter,
				session_id, branch_id)
				VALUES(ilrdm_rdm_date, ilrdm_acc_year, ilrdm_comp_id, 52, v_vchno, ilrdm_rdm_date, ilrdm_rdm_no, ilrdm_rdm_date,
					   ilrdm_less_pts, ilrdm_rdm_no, ilrdm_cust_id, true, false, true, ilrdm_usr_id, ilrdm_counter,
					   0, ilrdm_br_id) RETURNING trans_id INTO ilrdm_vchr_no;
						
			INSERT INTO public.loy_item_rdm_hdr(
				lrdm_br_id, lrdm_div_id, lrdm_comp_id, lrdm_acc_year, lrdm_vchr_no, lrdm_rdm_id, lrdm_rdm_no, lrdm_rdm_date, lrdm_cust_id,
				lrdm_cust_code, lrdm_total_pts, lrdm_less_pts, lrdm_bal_pts, lrdm_usr_id, lrdm_emp_id, lrdm_usr_name, lrdm_counter, lrdm_otp_no,
				lrdm_sys_date, lrdm_status, lrdm_rdm_notes, lrdm_created_by, lrdm_created_at)
				VALUES (ilrdm_br_id, ilrdm_div_id, ilrdm_comp_id, ilrdm_acc_year, ilrdm_vchr_no, DEFAULT, ilrdm_rdm_no, ilrdm_rdm_date, ilrdm_cust_id,
						NULL, ilrdm_total_pts, ilrdm_less_pts, ilrdm_bal_pts, ilrdm_usr_id, ilrdm_emp_id, ilrdm_usr_name, ilrdm_counter, ilrdm_otp_no,
						NOW(), 'Y', ilrdm_rdm_notes, ilrdm_usr_name, NOW()) RETURNING lrdm_rdm_id INTO ilrdm_rdm_id;	
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (select stock_id, sum(item_qty) AS qty
						  	from public.delivery
						  	where branch_id = ilrdm_br_id
					  				AND company_id = ilrdm_comp_id
					  				AND acc_year = ilrdm_acc_year
					  				AND voucher_no = ilrdm_vchr_no
					  		group by stock_id) post
				WHERE
					stocks.branch_id = ilrdm_br_id
					AND stocks.company_id = ilrdm_comp_id
					AND stocks.acc_year = ilrdm_acc_year
					AND stocks.stock_id = post.stock_id;

			DELETE FROM public.delivery
				WHERE branch_id = ilrdm_br_id
					AND company_id = ilrdm_comp_id
					AND acc_year = ilrdm_acc_year
					AND voucher_no = ilrdm_vchr_no;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = ilrdm_rdm_date, bill_date = ilrdm_rdm_date, bill_amount = ilrdm_less_pts,
					user_id = ilrdm_usr_id, counter = ilrdm_counter, status = true
				WHERE branch_id = ilrdm_br_id
					  AND company_id = ilrdm_comp_id
					  AND acc_year = ilrdm_acc_year
					  AND trans_id = ilrdm_vchr_no;
					  
			UPDATE public.loy_item_rdm_hdr
				SET lrdm_rdm_date = ilrdm_rdm_date, lrdm_cust_id = ilrdm_cust_id, lrdm_total_pts = ilrdm_total_pts, lrdm_less_pts = ilrdm_less_pts,
					lrdm_bal_pts = ilrdm_bal_pts, lrdm_emp_id = ilrdm_emp_id, lrdm_otp_no = ilrdm_otp_no, lrdm_status = 'Y',
					lrdm_rdm_notes = ilrdm_rdm_notes, lrdm_modified_by = ilrdm_usr_name, lrdm_modified_at = NOW()
				WHERE lrdm_br_id = ilrdm_br_id
					AND lrdm_comp_id = ilrdm_comp_id
					AND lrdm_acc_year = ilrdm_acc_year
					AND lrdm_vchr_no = ilrdm_vchr_no
				RETURNING lrdm_rdm_id INTO ilrdm_rdm_id;
										
			DELETE FROM public.loy_item_rdm_items
				WHERE lri_br_id = ilrdm_br_id
					AND lri_comp_id = ilrdm_comp_id
					AND lri_acc_year = ilrdm_acc_year
					AND lri_vchr_no = ilrdm_vchr_no;
					
			DELETE FROM public.loy_item_rdm_itm_det
				WHERE ird_br_id = ilrdm_br_id
					AND ird_comp_id = ilrdm_comp_id
					AND ird_acc_year = ilrdm_acc_year
					AND ird_vchr_no = ilrdm_vchr_no;
					
			UPDATE public.loyaltysch_tran_hdr AS hdr
				SET
    				ls_amount = hdr.ls_amount - sch.ls_amt,
    				ls_points = hdr.ls_points - sch.ls_points
			FROM (
    			SELECT 
        			ls_id,
        			ls_cust_id,
        			SUM(ls_amt) AS ls_amt,
        			SUM(ls_points) AS ls_points
    			FROM public.loyaltysch_tran_dtl
    			WHERE ls_tran_no = ilrdm_vchr_no
    				 AND ls_tran_type = 52
    			GROUP BY ls_id, ls_cust_id
			) AS sch
			WHERE 
    			hdr.ls_id = sch.ls_id
    			AND hdr.ls_cust_id = sch.ls_cust_id;
				
			DELETE FROM public.loyaltysch_tran_dtl
				WHERE ls_tran_no = ilrdm_vchr_no
					AND ls_tran_type = 52;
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
						WHERE branch_id = ilrdm_br_id
					  			AND company_id = ilrdm_comp_id
					  			AND acc_year = ilrdm_acc_year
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
					VALUES (ilrdm_vchr_no, ilrdm_acc_year, ilrdm_rdm_date, ilrdm_comp_id, ilrdm_rdm_no,
							(xpath('//item_barcode/text()', ixml))[1],
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric, 
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							((xpath('//max_price/text()', ixml))[1]::text)::numeric, 
						    ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric, 0, ilrdm_br_id)
							RETURNING ARRAY[stock_id] INTO v_stkarray;
			END IF;
				
			FOR temprow IN
        		SELECT *
					FROM public.stocks
					WHERE branch_id = ilrdm_br_id
							AND company_id = ilrdm_comp_id
							AND acc_year = ilrdm_acc_year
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
				
				INSERT INTO public.loy_item_rdm_itm_det(
					ird_br_id, ird_div_id, ird_comp_id, ird_acc_year, ird_vchr_no, ird_serial_id, ird_rdm_id, ird_rdm_no, ird_rdm_date,
					ird_item_slno, ird_item_barcode, ird_item_id, ird_unit_id, ird_godown_id, ird_item_stock, ird_item_rate,
					ird_item_qty, ird_item_length, ird_item_total, ird_max_price, ird_cost_price, ird_cost_wot, ird_batch_no, ird_serial_no,
					ird_batch_date, ird_expiry_date, ird_item_notes, ird_status, ird_created_by, ird_created_at)
					VALUES (ilrdm_br_id, ilrdm_div_id, ilrdm_comp_id, ilrdm_acc_year, ilrdm_vchr_no, default, ilrdm_rdm_id, ilrdm_rdm_no,
							ilrdm_rdm_date, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							(xpath('//item_barcode/text()', ixml))[1]::text,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
							v_balqty, null,
							((xpath('//item_total/text()', ixml))[1]::text)::numeric,
							((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							temprow.cost_price,
							temprow.pur_price_wot,
							temprow.batch_no,
							temprow.serial_no,
							temprow.batch_date,
							temprow.expiry_date,
							(xpath('//item_notes/text()', ixml))[1]::text,
							'Y', ilrdm_usr_name, NOW());
								
				INSERT INTO public.delivery(
					voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno,
					bill_refno, stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price,
					pur_price_wot, batch_no, branch_id)
					VALUES (ilrdm_vchr_no, ilrdm_acc_year, ilrdm_rdm_date, ilrdm_rdm_date, ilrdm_comp_id, 52, ilrdm_rdm_no,
							ilrdm_rdm_no, temprow.stock_id, temprow.godown_id, temprow.item_id, temprow.unit_id,
							-v_balqty, temprow.cost_price, temprow.sales_pricea, temprow.pur_price_wot,
							temprow.batch_no, ilrdm_br_id);
							
				UPDATE public.stocks
					SET stock = (stock - v_balqty)
					WHERE branch_id = ilrdm_br_id
						AND company_id = ilrdm_comp_id
						AND acc_year = ilrdm_acc_year
						AND stock_id = temprow.stock_id;
									
			IF (v_qty = 0)
			THEN
				INSERT INTO public.loy_item_rdm_items(
					lri_br_id, lri_div_id, lri_comp_id, lri_acc_year, lri_vchr_no, lri_serial_id, lri_rdm_id, lri_rdm_no, lri_rdm_date,
					lri_item_slno, lri_item_barcode, lri_item_id, lri_unit_id, lri_godown_id, lri_item_stock, lri_item_rate, lri_item_qty,
					lri_item_length, lri_item_total, lri_max_price, lri_cost_price, lri_cost_wot, lri_batch_no, lri_serial_no, lri_batch_date,
					lri_expiry_date, lri_item_notes, lri_status, lri_created_by, lri_created_at)
					VALUES (ilrdm_br_id, ilrdm_div_id, ilrdm_comp_id, ilrdm_acc_year, ilrdm_vchr_no, default, ilrdm_rdm_id, ilrdm_rdm_no,
							ilrdm_rdm_date,
							((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							(xpath('//item_barcode/text()', ixml))[1]::text,
							((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							((xpath('//godown_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
							((xpath('//item_qty/text()', ixml))[1]::text)::numeric, NULL,
							((xpath('//item_total/text()', ixml))[1]::text)::numeric,
							((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
							(xpath('//batch_no/text()', ixml))[1]::text,
							(xpath('//serial_no/text()', ixml))[1]::text,
							((xpath('//batch_date/text()', ixml))[1]::text)::date,
							((xpath('//expiry_date/text()', ixml))[1]::text)::date,
							(xpath('//item_notes/text()', ixml))[1]::text,
							'Y', ilrdm_usr_name, NOW());
							
				v_tot_price := ((xpath('//tot_price/text()', ixml))[1]::text)::numeric;
			END IF;
			EXIT WHEN v_qty = 0;
			
			END LOOP;				
		END LOOP;
		
		
		v_qty := ilrdm_less_pts;
		v_balqty := 0;
		
		FOR temprow IN
        	SELECT * FROM public.loyaltysch_tran_hdr WHERE ls_cust_id = ilrdm_cust_id AND ls_points > 0 ORDER BY ls_id
		LOOP
			IF (v_qty <= temprow.ls_points)
			THEN
				v_balqty := v_qty;
				v_qty := 0;
			ELSE
				v_balqty := temprow.ls_points;
				v_qty := v_qty - temprow.ls_points;
			END IF;
			
			INSERT INTO public.loyaltysch_tran_dtl(
				ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno, ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
				VALUES (temprow.ls_id, ilrdm_cust_id, 52, ilrdm_rdm_date, ilrdm_vchr_no, ilrdm_rdm_no, 0, 0, -v_balqty,
						-v_balqty, (temprow.ls_points - v_balqty), NOW(), true);
						
			UPDATE public.loyaltysch_tran_hdr
				SET ls_amount = ls_amount - v_balqty::decimal(15,4),
					ls_points = ls_points - v_balqty::decimal(15,4),
					ls_redeem_date = ilrdm_rdm_date
				WHERE ls_id = temprow.ls_id
					AND ls_cust_id = ilrdm_cust_id;
						
			EXIT WHEN v_qty = 0;
		END LOOP;
		
		IF (v_qty > 0.0) THEN
			RAISE EXCEPTION  'Redeem points > Points available';
			RETURN;
		END IF;
							
		--STOCK DATA VERIFICATION
		SELECT SUM(-item_qty) INTO ilrdm_total_pts
			FROM public.delivery
			WHERE branch_id = ilrdm_br_id
					AND company_id = ilrdm_comp_id
					AND acc_year = ilrdm_acc_year
					AND voucher_no = ilrdm_vchr_no;
				
		SELECT SUM(ird_item_qty) INTO ilrdm_less_pts
			FROM public.loy_item_rdm_itm_det DTL
			WHERE ird_br_id = ilrdm_br_id
					AND ird_comp_id = ilrdm_comp_id
					AND ird_acc_year = ilrdm_acc_year
					AND ird_vchr_no = ilrdm_vchr_no;
		
		IF (ilrdm_total_pts != ilrdm_less_pts) THEN
			RAISE EXCEPTION  'Delivery Qty: %, Redemption Qty: %', ilrdm_total_pts, ilrdm_less_pts;
			RETURN;
		END IF;
				
	OPEN icursor FOR
	SELECT ilrdm_rdm_no AS lrdm_rdm_no, ilrdm_vchr_no AS voucher_no;
	RETURN NEXT icursor;

	ELSIF (iflag = 6) THEN		--redemption detail
		OPEN icursor FOR
		SELECT HDR.*
			FROM public.loy_item_rdm_hdr HDR
			WHERE HDR.lrdm_br_id = ilrdm_br_id
					AND HDR.lrdm_comp_id = ilrdm_comp_id
					AND HDR.lrdm_acc_year = ilrdm_acc_year
					AND HDR.lrdm_vchr_no = ilrdm_vchr_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 7) THEN		--item detail	
		OPEN icursor FOR
		SELECT
			DET.*, ITM.item_tname, ITM.item_ename, ITM.allow_negative_stock, ITM.batch_config, UN.unit_desc, GDN.godown_name
		FROM
			public.loy_item_rdm_items DET
			INNER JOIN public.item_master ITM ON ITM.item_id = DET.lri_item_id
			INNER JOIN public.units UN ON UN.unit_id = DET.lri_unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = DET.lri_godown_id
		WHERE
			DET.lri_br_id = ilrdm_br_id
			AND DET.lri_comp_id = ilrdm_comp_id
			AND DET.lri_acc_year = ilrdm_acc_year
			AND DET.lri_vchr_no = ilrdm_vchr_no
			AND DET.lri_status = 'Y'
		ORDER BY
			DET.lri_item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) THEN		--delete
	
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (select stock_id, sum(item_qty) AS qty
					  	from public.delivery
					  	where branch_id = ilrdm_br_id
					  			AND company_id = ilrdm_comp_id
					  			AND acc_year = ilrdm_acc_year
					  			AND voucher_no = ilrdm_vchr_no
					  	group by stock_id) post
			WHERE
				stocks.branch_id = ilrdm_br_id
				AND stocks.company_id = ilrdm_comp_id
				AND stocks.acc_year = ilrdm_acc_year
				AND stocks.stock_id = post.stock_id;

		DELETE FROM public.delivery
			WHERE branch_id = ilrdm_br_id
				AND company_id = ilrdm_comp_id
				AND acc_year = ilrdm_acc_year
				AND voucher_no = ilrdm_vchr_no;
		
		DELETE FROM public.acc_vouchers
			WHERE branch_id = ilrdm_br_id
				AND company_id = ilrdm_comp_id
				AND acc_year = ilrdm_acc_year 
				AND voucher_no = ilrdm_vchr_no;
				
		UPDATE public.loy_item_rdm_hdr SET lrdm_status = 'N'
			WHERE lrdm_br_id = ilrdm_br_id
				AND lrdm_comp_id = ilrdm_comp_id
				AND lrdm_acc_year = ilrdm_acc_year
				AND lrdm_vchr_no = ilrdm_vchr_no;				
		
		UPDATE public.loy_item_rdm_items SET lri_status = 'N'
			WHERE lri_br_id = ilrdm_br_id
				AND lri_comp_id = ilrdm_comp_id
				AND lri_acc_year = ilrdm_acc_year
				AND lri_vchr_no = ilrdm_vchr_no;
				
		UPDATE public.loy_item_rdm_itm_det SET ird_status = 'N'
			WHERE ird_br_id = ilrdm_br_id
				AND ird_comp_id = ilrdm_comp_id
				AND ird_acc_year = ilrdm_acc_year
				AND ird_vchr_no = ilrdm_vchr_no;
				
		UPDATE public.acc_voucher_header SET status = false
			WHERE branch_id = ilrdm_br_id
				AND company_id = ilrdm_comp_id
				AND acc_year = ilrdm_acc_year
				AND trans_id = ilrdm_vchr_no;
				
		UPDATE public.loyaltysch_tran_hdr AS hdr
			SET
    			ls_amount = hdr.ls_amount - sch.ls_amt,
    			ls_points = hdr.ls_points - sch.ls_points
		FROM (
    		SELECT 
        		ls_id,
        		ls_cust_id,
        		SUM(ls_amt) AS ls_amt,
        		SUM(ls_points) AS ls_points
    		FROM public.loyaltysch_tran_dtl
    		WHERE ls_tran_no = ilrdm_vchr_no
    			 AND ls_tran_type = 52
    		GROUP BY ls_id, ls_cust_id
		) AS sch
			WHERE 
    			hdr.ls_id = sch.ls_id
    			AND hdr.ls_cust_id = sch.ls_cust_id;
				
			DELETE FROM public.loyaltysch_tran_dtl
				WHERE ls_tran_no = ilrdm_vchr_no
					AND ls_tran_type = 52;				

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9) THEN			--update print count
		UPDATE public.loy_item_rdm_hdr SET lrdm_print_count = lrdm_print_count + 1
			WHERE lrdm_br_id = ilrdm_br_id
				AND lrdm_comp_id = ilrdm_comp_id
				AND lrdm_acc_year = ilrdm_acc_year
				AND lrdm_vchr_no = ilrdm_vchr_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;



DROP FUNCTION IF EXISTS app_utils.fm_item_master;

CREATE OR REPLACE FUNCTION app_utils.fm_item_master(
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
	iitem_barcode character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE
	icursor refcursor DEFAULT 'cursor';
	item JSONB;  -- Variable to hold each JSON object
	jdetail JSONB;
	originalrec JSON;

BEGIN
	IF (iflag = 1) THEN  		--insert
	               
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
						
			PERFORM public.faudit_log(iflag=>1,
									  ilog_type=> 'New',
									  ilog_screen=>2,
									  ilog_keyno=>iitem_id,
									  ilog_keyname=>iitem_ename,
									  iuser_id=>iuser_id);						
		ELSE
			SELECT public.faudit_log(iflag=>2,
									 ilog_screen=>2,
									 ilog_keyno=>iitem_id) INTO originalrec;
			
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
				
			PERFORM public.faudit_log(iflag=>1, 
									  ilog_type=> 'Edit',
									  ilog_screen=>2,
									  ilog_keyno=>iitem_id,
									  ilog_keyname=>iitem_ename,
									  ioriginal_record=>originalrec,
									  iuser_id=>iuser_id);
		END IF;			
		
		-----//insert or update on uom table//-----	
		jdetail := ijson_data->'UomJSON';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			IF NOT EXISTS (SELECT 1 FROM public.item_unit_rates WHERE serial_id = (item->>'serial_id')::bigint)
			THEN
				INSERT INTO public.item_unit_rates(
					unit_slno, item_id, unit_id, godown_id, cost_price, child_conversion, sales_profita, sales_pricea, sales_profitb,
					sales_priceb, sales_profitc, sales_pricec, max_price, min_price, disc_perc, disc_qty, addl_cess, status,
					profit_type, roundoff, big_unit, sales_profitd, sales_priced, unit_rmks, cost_wot, created_on, modified_on,
					pricea_wot, priceb_wot, pricec_wot, priced_wot, pricea_mar, priceb_mar, pricec_mar, priced_mar, uom_weight)
					VALUES ((item->>'unit_slno')::integer, iitem_id, (item->>'unit_id')::integer, (item->>'godown_id')::integer,
							(item->>'cost_price')::numeric, (item->>'conv')::numeric, (item->>'sales_profita')::numeric,
							(item->>'sales_pricea')::numeric, (item->>'sales_profitb')::numeric, (item->>'sales_priceb')::numeric,
							(item->>'sales_profitc')::numeric, (item->>'sales_pricec')::numeric, (item->>'max_price')::numeric,
							(item->>'min_price')::numeric, (item->>'disc_perc')::numeric, (item->>'disc_qty')::numeric,
							(item->>'addl_cess')::numeric, true, item->>'profit_type', (item->>'round_off')::numeric, (item->>'big_unit' = 'Yes')::boolean,
							(item->>'sales_profitd')::numeric, (item->>'sales_priced')::numeric, item->>'unit_rmks',
							(item->>'cost_wot')::numeric, NOW(), NULL, (item->>'pricea_wot')::numeric,
							(item->>'priceb_wot')::numeric, (item->>'pricec_wot')::numeric, (item->>'priced_wot')::numeric,
							(item->>'pricea_mar')::numeric, (item->>'priceb_mar')::numeric, (item->>'pricec_mar')::numeric,
							(item->>'priced_mar')::numeric, (item->>'uom_weight')::numeric)  RETURNING serial_id INTO iitem_group_id;
							
				PERFORM public.faudit_log(iflag=>1,
										  ilog_type=>'New',
										  ilog_screen=>3,
										  ilog_keyno=>iitem_group_id,
										  ilog_keyname=>iitem_ename,
										  iuser_id=>iuser_id);
			ELSE
				SELECT public.faudit_log(iflag=>2,
										 ilog_screen=>3,
										 ilog_keyno=>(item->>'serial_id')::bigint) INTO originalrec;										 				
				
				--update unit id through out db
				IF NOT EXISTS (SELECT 1 FROM public.item_unit_rates
							   WHERE serial_id = (item->>'serial_id')::bigint
							   		AND unit_id = (item->>'unit_id')::integer)
				THEN
					SELECT unit_id INTO iitem_group_id
						FROM public.item_unit_rates
						WHERE serial_id = (item->>'serial_id')::bigint;
						
					UPDATE public.loyaltysch_gift
						SET gift_unit_id = (item->>'unit_id')::integer
						WHERE gift_item_id = iitem_id
							AND gift_unit_id = iitem_group_id;
							
					UPDATE public.loyaltysch_points
						SET lspt_unit_id = (item->>'unit_id')::integer
						WHERE lspt_item_id = iitem_id
							AND lspt_unit_id = iitem_group_id;
							
					UPDATE public.promotion_items
						SET promotion_uom = (item->>'unit_id')::integer
						WHERE promotion_item = iitem_id
							AND promotion_uom = iitem_group_id;
							
					UPDATE public.promotion_offers
						SET ps_unit = (item->>'unit_id')::integer
						WHERE ps_item = iitem_id
							AND ps_unit = iitem_group_id;
							
					UPDATE public.salesman_scheme_items
						SET unit_id = (item->>'unit_id')::integer
						WHERE item_id = iitem_id
							AND unit_id = iitem_group_id;
				END IF;
				
				UPDATE public.item_unit_rates
					SET unit_slno = (item->>'unit_slno')::integer,
						unit_id = (item->>'unit_id')::integer,
						godown_id = (item->>'godown_id')::integer,
						cost_price = (item->>'cost_price')::numeric,
						child_conversion = (item->>'conv')::numeric,
						sales_profita = (item->>'sales_profita')::numeric,
						sales_pricea = (item->>'sales_pricea')::numeric,
						sales_profitb = (item->>'sales_profitb')::numeric,
						sales_priceb = (item->>'sales_priceb')::numeric,
						sales_profitc = (item->>'sales_profitc')::numeric,
						sales_pricec = (item->>'sales_pricec')::numeric,
						max_price = (item->>'max_price')::numeric,
						min_price = (item->>'min_price')::numeric,
						disc_perc = (item->>'disc_perc')::numeric,
						disc_qty = (item->>'disc_qty')::numeric,
						addl_cess = (item->>'addl_cess')::numeric,
						status = true,
						profit_type = item->>'profit_type',
						roundoff = (item->>'round_off')::numeric,
						big_unit = (item->>'big_unit' = 'Yes')::boolean,
						sales_profitd = (item->>'sales_profitd')::numeric,
						sales_priced = (item->>'sales_priced')::numeric,
						unit_rmks = item->>'unit_rmks',
						cost_wot = (item->>'cost_wot')::numeric,
						modified_on = NOW(),
						pricea_wot = (item->>'pricea_wot')::numeric,
						priceb_wot = (item->>'priceb_wot')::numeric,
						pricec_wot = (item->>'pricec_wot')::numeric,
						priced_wot = (item->>'priced_wot')::numeric,
						pricea_mar = (item->>'pricea_mar')::numeric,
						priceb_mar = (item->>'priceb_mar')::numeric,
						pricec_mar = (item->>'pricec_mar')::numeric,
						priced_mar = (item->>'priced_mar')::numeric,
						uom_weight = (item->>'uom_weight')::numeric
					WHERE serial_id = (item->>'serial_id')::bigint;
								
						
				UPDATE public.stocks
					SET sales_pricea = (item->>'sales_pricea')::numeric,
						sales_priceb = (item->>'sales_priceb')::numeric,
						sales_pricec = (item->>'sales_pricec')::numeric,
						min_price = (item->>'min_price')::numeric
					WHERE item_id = iitem_id
						AND ibatch_config = 0
						AND unit_id = (item->>'unit_id')::integer
					  	AND max_price = (item->>'max_price')::numeric;
						
				PERFORM public.faudit_log(iflag=>1,
										  ilog_type=>'Edit',
										  ilog_screen=>3,
										  ilog_keyno=>(item->>'serial_id')::bigint,
										  ilog_keyname=>iitem_ename,
										  ioriginal_record=>originalrec,
										  iuser_id=>iuser_id);
			END IF;
		END LOOP;
		
		-----//insert barcode table//-----
		jdetail := ijson_data->'EanJSON';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.ean_codes 
				(item_id, ean_code, item_unit, status)
				VALUES (iitem_id, item->>'ean_code', (item->>'item_unit')::integer, true);
		END LOOP;
		
		-----//insert reorder table//-----
		jdetail := ijson_data->'RordJSON';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO	public.item_reorders
				(godown_id, unit_id, min_level, max_level, reorder_level, reorder_type, item_id, status)
				VALUES ((item->>'godown_id')::integer,
						(item->>'unit_id')::integer,
						(item->>'min_level')::numeric,
						(item->>'max_level')::numeric,
						(item->>'reorder_level')::numeric,
						item->>'reorder_type', iitem_id, true);
		END LOOP;
		
		-----//insert qty wise selling table//-----
		jdetail := ijson_data->'RateJSON';
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.item_qty_rates
				(item_id, start_qty, end_qty, sales_pricea, sales_priceb, sales_pricec, disc_perc, disc_qty, status)
				VALUES (iitem_id, (item->>'start_qty')::numeric,
						(item->>'end_qty')::numeric,
						(item->>'sales_pricea')::numeric,
						(item->>'sales_priceb')::numeric,
						(item->>'sales_pricec')::numeric,
						(item->>'disc_perc')::numeric,
						(item->>'disc_qty')::numeric, true);
		END LOOP;
		
	OPEN icursor FOR
	SELECT iitem_id;
	RETURN NEXT icursor;

	ELSIF (iflag = 2) THEN 		--select Item
	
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

	ELSIF (iflag = 3) THEN  	--unit detail
	
		OPEN icursor FOR		
		SELECT IUR.*,
    			CONCAT_WS('-', UNIT.unit_desc,  CASE WHEN UNIT.unit_weight > 0 THEN UNIT.unit_weight::text END) AS unit_desc,
    			GDN.godown_name
		FROM 
    		public.item_unit_rates AS IUR
			INNER JOIN public.units AS UNIT ON UNIT.unit_id = IUR.unit_id
			INNER JOIN public.godowns AS GDN ON GDN.godown_id = IUR.godown_id
		WHERE
    		IUR.item_id = iitem_id
		ORDER BY 
    		IUR.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) THEN  		--qtywise sellings
	
		OPEN icursor FOR		
		SELECT * FROM public.item_qty_rates WHERE item_id = iitem_id ORDER BY serial_id;			
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN  		--reorder level
	
		OPEN icursor FOR		
		SELECT REORDER.*,
				UNIT.unit_desc,
				GDN.godown_name
		FROM
			public.item_reorders REORDER
			INNER JOIN public.units UNIT ON UNIT.unit_id = REORDER.unit_id
			INNER JOIN public.godowns GDN ON GDN.godown_id = REORDER.godown_id
		WHERE
			REORDER.item_id = iitem_id
		ORDER BY
			REORDER.serial_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) THEN  	--select barcodes
	
		OPEN icursor FOR
		SELECT EAN.*,
				UNIT.unit_desc
		FROM
			public.ean_codes EAN
			INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
		WHERE
			EAN.item_id = iitem_id
		ORDER BY
			EAN.ean_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN  --delete
	
		iitem_status := (SELECT NOT item_status FROM public.item_master WHERE item_id = iitem_id);
	
		UPDATE public.item_master
			SET item_status = iitem_status,
				modified_on = NOW()
			WHERE item_id = iitem_id
			RETURNING item_ename INTO iitem_ename;
		
		UPDATE public.item_reorders
			SET status = iitem_status
			WHERE item_id = iitem_id;
			
		UPDATE public.ean_codes
			SET status = iitem_status
			WHERE item_id = iitem_id;
			
		UPDATE public.item_qty_rates
			SET status = iitem_status
			WHERE item_id = iitem_id;
			
		UPDATE public.item_unit_rates
			SET status = iitem_status,
			modified_on = NOW()
		WHERE item_id = iitem_id;
		
		PERFORM public.faudit_log(iflag=>1,
								  ilog_type=> 'Edit',
								  ilog_screen=>2,
						   		  ilog_keyno=>iitem_id,
						   		  ilog_keyname=>iitem_ename,
						   		  iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 8) THEN  		--update price list status
			
		UPDATE public.item_master
			SET price_list = NOT price_list,
    			modified_on = NOW()
			WHERE item_id = iitem_id;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
			 
	ELSIF (iflag = 10) THEN 		--duplicate item name
	
		OPEN icursor FOR
		SELECT 1 FROM public.item_master
			WHERE lower(item_ename) = lower(iitem_ename)
				AND item_id != iitem_id
				AND status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 13) THEN		--delete unit
	
		IF NOT EXISTS (
        	SELECT 1 
        	FROM public.stocks 
        	WHERE item_id = iitem_id 
          		AND unit_id = iitem_comp_id
    	)
		THEN
    		-- delete specific unit-rate
    		DELETE FROM public.item_unit_rates
     			WHERE item_id = iitem_id
       				AND unit_id = iitem_comp_id;

    		-- re-order remaining unit numbers
    		UPDATE public.item_unit_rates
       			SET unit_slno = unit_slno - 1,
           			modified_on = NOW()
     			WHERE item_id = iitem_id
       				AND unit_slno > isupplier_id;

    		OPEN icursor FOR SELECT 1;
    		RETURN NEXT icursor;

		ELSE
    		OPEN icursor FOR SELECT 2;
    		RETURN NEXT icursor;

		END IF;

	ELSIF (iflag = 14) THEN			--validate duplicate barcode
	
		OPEN icursor FOR
		SELECT 1 FROM public.ean_codes
			WHERE lower(ean_code) = lower(iitem_ename)
				AND item_id != iitem_id
				AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18) THEN		--get current stock
			
    	IF EXISTS (
        	SELECT 1
        	FROM public.configs
        	WHERE conf_id = 113 AND conf_value = 'No'
    	) THEN
        	-- Return one row only if stock exists
			OPEN icursor FOR
        	SELECT
            	u.unit_desc,
            	SUM(COALESCE(s.stock, 0)) AS stock
        	FROM public.stocks s
        		JOIN public.units u ON u.unit_id = s.unit_id
			WHERE s.acc_year = iitem_code
          		AND s.item_id  = iitem_id
        	GROUP BY u.unit_desc
        	HAVING SUM(COALESCE(s.stock, 0)) <> 0
        	LIMIT 1;
			RETURN NEXT icursor;
    	ELSE
        	-- Return empty result
			OPEN icursor FOR
        	SELECT NULL::text AS unit_desc, 0::numeric AS stock WHERE FALSE;
			RETURN NEXT icursor;
    	END IF;
		
	ELSIF (iflag = 19) THEN			--check duplicate search code
					
		OPEN icursor FOR
		SELECT item_ename, (SELECT conf_value FROM public.configs WHERE conf_id = 103) AS allow_dup
			FROM public.item_master
			WHERE lower(item_code) = lower(iitem_code)
				   AND item_id != iitem_id
			   	   AND status = true
			       AND item_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20) THEN			--company list
	
		OPEN icursor FOR
		SELECT comp_id, comp_name
			FROM public.companys
			WHERE is_active = true
			
		UNION ALL
		
		SELECT 0, 'All Company'
			FROM public.configs
			WHERE conf_id = 65
			AND conf_value = 'No'
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) THEN 		--tax list
	
		OPEN icursor FOR
		SELECT tax_id, tax_name FROM public.item_tax_master WHERE status = true ORDER BY tax_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22) THEN			--save template
	
		UPDATE public.configs SET conf_value = iitem_ename WHERE conf_id = 78;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 23) THEN			--select template
	
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 78;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 24) THEN			--select unit detail
	
		OPEN icursor FOR
		SELECT 
    		unit_id,
			CASE 
        		WHEN unit_weight > 0 
            	THEN FORMAT('%s-%s', unit_desc, unit_weight)
        		ELSE unit_desc
    		END AS unit_desc
		FROM public.units
		WHERE unit_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25) THEN 		--tax detail
	
		OPEN icursor FOR
		SELECT gst_rate, cess_perc, cess_unit FROM public.item_tax_master WHERE tax_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26) THEN			--item detail
	
		OPEN icursor FOR
		SELECT ITM.item_id, ITM.item_ename, RAT.unit_id, UNT.unit_desc
		FROM
			public.item_master ITM
			INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITM.item_id
			INNER JOIN public.units UNT ON UNT.unit_id = RAT.unit_id
		WHERE
			ITM.item_id = iitem_id
			AND RAT.unit_slno = 0;
		RETURN NEXT icursor;
		
	/*ELSIF (iflag = 27)
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, UNIT.unit_desc
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = EAN.item_unit
			WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(iitem_ename) AND ITEM.item_comp_id IN (0, iitem_comp_id);
		RETURN NEXT icursor;*/
		
	ELSIF (iflag = 28) THEN			--select item_id using barcode value
	
		OPEN icursor FOR
		SELECT item_id FROM public.ean_codes WHERE lower(ean_code) = lower(iitem_ename);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29) THEN			--select bill categories
	
		OPEN icursor FOR
		SELECT CAT.category_id, CONCAT(CAT.category_name, ' (', CMP.comp_short, ')') AS category_name
	   		FROM public.sales_categories CAT
				 INNER JOIN public.companys CMP ON CMP.comp_id = CAT.category_group
			WHERE CAT.category_status = 'Y'
				AND CAT.invoice_print_apl is not null
		UNION ALL
		SELECT 0, 'Do Not Copy';
		RETURN NEXT icursor;
		
	ELSIF (iflag = 30) THEN			--select godown detail
		
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 31) THEN			--select weighable items list
	
		OPEN icursor FOR
		SELECT
			IM.item_barcode, IM.item_ename, RM.sales_pricea, 'Y' AS weigh_flag
		FROM
			public.item_master IM
			JOIN public.item_unit_rates RM ON RM.item_id = IM.item_id
		WHERE
			IM.item_status = true
			AND IM.weigh_scale = true
		ORDER BY
			IM.item_ename;
		RETURN NEXT icursor;

		
	END IF;
		
END;
$BODY$;



DROP FUNCTION IF EXISTS app_utils.fm_sales_categories;

CREATE OR REPLACE FUNCTION app_utils.fm_sales_categories(
	iflag integer,
	icategory_id integer DEFAULT NULL::integer,
	icategory_short character varying DEFAULT NULL::character varying,
	icategory_name character varying DEFAULT NULL::character varying,
	icategory_status character varying DEFAULT NULL::character varying,
	icategory_group integer DEFAULT NULL::integer,
	icategory_config character varying DEFAULT NULL::character varying,
	iinvoice_print_style integer DEFAULT NULL::integer,
	iinvoice_print_copies integer DEFAULT NULL::integer,
	iinvoice_crprint_copies integer DEFAULT NULL::integer,
	iinvoice_no_type character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	istarting_billno integer DEFAULT NULL::integer,
	iprint_style character varying DEFAULT NULL::character varying,
	iinvoice_no_format character varying DEFAULT NULL::character varying,
	iinvoice_no_count integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) THEN --insert OR update	
		IF NOT EXISTS (SELECT 1 FROM public.sales_categories WHERE category_id = icategory_id)
		THEN	
			INSERT INTO public.sales_categories(
				category_short, category_name, category_status, category_group, category_config, invoice_print_style,
				invoice_print_copies, invoice_crprint_copies, invoice_no_type, print_style, invoice_no_format, invoice_no_count,
				cat_created_on, cat_created_by)
				VALUES(icategory_short, icategory_name, icategory_status, icategory_group, icategory_config, iinvoice_print_style,
					   iinvoice_print_copies, iinvoice_crprint_copies, iinvoice_no_type, string_to_array(iprint_style,',')::int[],
					   iinvoice_no_format, iinvoice_no_count, NOW(), iuser_name) RETURNING category_id INTO icategory_id;
		ELSE
			UPDATE public.sales_categories
				SET category_short = icategory_short,
					category_name = icategory_name,
					category_group = icategory_group,
					category_status = icategory_status,
					category_config = icategory_config,
					invoice_print_style = iinvoice_print_style,
					invoice_print_copies = iinvoice_print_copies, 
					invoice_crprint_copies = iinvoice_crprint_copies,
					invoice_no_type = iinvoice_no_type,
					print_style = string_to_array(iprint_style,',')::int[],
					invoice_no_format = iinvoice_no_format,
					invoice_no_count = iinvoice_no_count,
					cat_modified_on = NOW(),
					cat_modified_by = iuser_name
				WHERE category_id = icategory_id;
		END IF;
		
		IF (istarting_billno > 0)
		THEN
			INSERT INTO public.sales(
				acc_year, voucher_no, company_id, sale_category, sale_no, sale_date, sale_cust_id, price_level,
				user_id, bill_refno, status, gst_type, state_code, sal_sup_type)
				VALUES (iacc_year, 0, icategory_group, icategory_id, istarting_billno-1, NOW(),
						(SELECT max(cust_id) FROM public.customers), 1, iuser_id, 'Opn', false, 'UnRegistered', '33', 'Local Sales');
		END IF;		
		
		IF (istarting_billno != -1)
		THEN
			OPEN icursor FOR 
			SELECT 1;
			RETURN icursor;
		ELSE
			RETURN icursor;
		END IF;
		
	ELSIF (iflag = 2) THEN 	--select	 
		OPEN icursor FOR
		SELECT * FROM public.sales_categories WHERE category_id = icategory_id;
		RETURN icursor;
		
	ELSIF (iflag = 3) THEN	--delete
		UPDATE public.sales_categories SET category_status = 'N' WHERE category_id = icategory_id;
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;


DROP FUNCTION IF EXISTS public.feinvoice_system;

CREATE OR REPLACE FUNCTION public.feinvoice_system(
	iflag integer,
	igsp_id integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ieinv_qrcode character varying DEFAULT NULL::character varying,
	ieinv_irn character varying DEFAULT NULL::character varying,
	ieinv_ackno character varying DEFAULT NULL::character varying,
	ieinv_ackdate timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iewb_no character varying DEFAULT NULL::character varying,
	iewb_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iewb_valid timestamp without time zone DEFAULT NULL::timestamp without time zone,
	itransit_type character varying DEFAULT NULL::character varying,
	iconsignment_status character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   xml;

BEGIN		
	IF (iflag = 1)	--gsp client detail
	THEN
		OPEN icursor FOR
		SELECT GSP.*, COMP.comp_gst_no
			FROM public.gsp_master GSP
				 INNER JOIN public.companys COMP ON COMP.comp_id = GSP.company_id
			WHERE GSP.company_id = icompany_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--update token validity
	THEN
		UPDATE public.gsp_master
			SET eauth_token = ieinv_ackno, eauth_token_validity = ieinv_ackdate
			WHERE company_id = icompany_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 3)	--einvoice enabled companys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true AND einvoice_applicable = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --invoice detail
	THEN
		OPEN icursor FOR
		SELECT SAL.*, COMP.comp_gst_no
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5)	--check einv preparation
	THEN
		OPEN icursor FOR
		SELECT SAL.*, GSP.gsp_route, COMP.comp_gst_no, COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_pin
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--check einv preparation item
	THEN
		OPEN icursor FOR
		SELECT ITM.item_ename, ITM.item_com_code, split_part(UNIT.unit_code,'-',1) AS unit_code
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
			WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND SD.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--update irn detail
	THEN
		UPDATE public.sales_tranlog
			SET einv_qrcode = ieinv_qrcode, einv_irn = ieinv_irn, einv_ackno = ieinv_ackno,
				einv_ackdate = ieinv_ackdate
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
		UPDATE public.sales_tranlog
			SET ewb_no = iewb_no, ewb_date = iewb_date, ewb_valid = iewb_valid
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ewb_no is null;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 8)	--cancel IRN
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'Irn', SAL.einv_irn,
						'CnlRsn', ieinv_ackno,
						'CnlRem', iewb_no)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--save canceled IRN
	THEN
		UPDATE public.sales_tranlog SET einv_canceled=1, einv_canreason=ieinv_ackno, einv_candate=ieinv_ackdate WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--generate eway bill using IRN
	THEN
		UPDATE public.sales_tranlog
			SET ewb_vehno=ieinv_ackno, ewb_transid=ieinv_qrcode, ewb_transnam=ieinv_irn, ewb_distance=icompany_id
			WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
			
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'Irn', SAL.einv_irn,
						'Distance', SAL.ewb_distance,
						'TransMode', CASE WHEN NULLIF(BTRIM(SAL.ewb_vehno), '') IS NULL THEN NULL ELSE SAL.ewb_transmode::text END,
						'TransId', SAL.ewb_transid,
						'TransName', CASE WHEN SAL.ewb_transnam = '' THEN NULL ELSE SAL.ewb_transnam END,
						'TransDocDt', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
						'TransDocNo', SAL.ewb_docno,
						'VehNo', SAL.ewb_vehno,
						'VehType', SAL.ewb_vehtype)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 11)	--save generated e-way bill	detail
	THEN
		UPDATE public.sales_tranlog
			SET ewb_no = iewb_no, ewb_date = iewb_date, ewb_valid = iewb_valid
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--cancel e-Way Bill
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'ewbNo', SAL.ewb_no::bigint,
						'cancelRsnCode', ieinv_ackno::integer,
						'cancelRmrk', iewb_no)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 13)	--save canceled e-Way Bill
	THEN
		UPDATE public.sales_tranlog SET ewb_canceled=1, ewb_canreason=ieinv_ackno, ewb_candate=ieinv_ackdate WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 14)	--generate sales e-Invoice JSON
	THEN			
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_agg(json_build_object('Version','1.1',
						'TranDtls', json_build_object (
										'TaxSch', 'GST',
										'SupTyp', 'B2B',
										'IgstOnIntra', SAL.igston_intra,
										'RegRev', SAL.reverse_charge,
										'EcmGstin', null),
						 'DocDtls', json_build_object (
							       		'Typ', CASE WHEN SAL.supply_type = 'I' THEN 'CRN' ELSE 'INV' END,
      									'No', SAL.bill_refno,
      									'Dt', to_char(SAL.sale_date, 'dd/MM/yyyy')),
						  'SellerDtls', json_build_object (
      									'Gstin', COMP.comp_gst_no,
      									'LglNm', COMP.comp_name,
      									'Addr1', COMP.comp_address1,
      									'Addr2', COMP.comp_address2,
      									'Loc', COMP.comp_address3,
      									'Pin', CASE WHEN COMP.comp_pin = '' THEN null ELSE COMP.comp_pin::int END,
      									'Stcd', COMP.state_code,
      									'Ph', null,
      									'Em', null),
						 'BuyerDtls', json_build_object (
      									'Gstin', SAL.cust_gstin,
      									'LglNm', SAL.cust_name,
      									'Addr1', SAL.cust_addr1,
      									'Addr2', SAL.cust_addr2,
      									'Loc', SAL.cust_loc,
      									'Pin', SAL.cust_pin,
      									'Pos', SAL.cust_stcd,
      									'Stcd', SAL.cust_stcd,
      									'Ph', null,
      									'Em', null),
						   'DispDtls', CASE WHEN SAL.ewb_tratype IN (1, 2) then null ELSE json_build_object (
							   			'Nm', SAL.dispatch_trdnm,
							   			'Addr1', SAL.dispatch_addr1,
							   			'Addr2', SAL.dispatch_addr2,
							   			'Loc', SAL.dispatch_loc,
							   			'Pin', CASE WHEN SAL.dispatch_pin = 0 THEN null ELSE SAL.dispatch_pin END,
							   			'Stcd', SAL.dispatch_stcd) END,
  							'ShipDtls', CASE WHEN SAL.ewb_tratype IN (1, 3) then null ELSE json_build_object (
    									'Gstin', SAL.ship_gstin,
    									'LglNm', SAL.ship_trdnm,
    									'TrdNm', SAL.ship_trdnm,
    									'Addr1', SAL.ship_addr1,
    									'Addr2', SAL.ship_addr2,
    									'Loc', SAL.ship_loc,
    									'Pin', CASE WHEN SAL.ship_pin = 0 THEN null ELSE SAL.ship_pin END,
    									'Stcd', SAL.ship_stcd) END,
						   'ValDtls', json_build_object (
      									'AssVal', ROUND(SAL.gross_value-SAL.discount,2),
      									'IgstVal', ROUND(SAL.igst_value,2),
      									'CgstVal', ROUND(SAL.cgst_value,2),
      									'SgstVal', ROUND(SAL.sgst_value,2),
      									'CesVal', ROUND(SAL.cess_value,2),
      									'StCesVal', ROUND(SAL.stcess_value,2),
      									'Discount', 0,
      									'OthChrg', ROUND(SAL.tcs_value + SAL.other_charge, 2),
      									'RndOffAmt', ROUND(SAL.round_off,2),
      									'TotInvVal', SAL.bill_value),
						   'RefDtls', json_build_object (
      									'InvRm', 'VKSOFTWARES'),
							
							'ItemList', (SELECT json_agg(item.param)
									FROM (SELECT json_build_object(
										'SlNo', SD.tax_row_slno::text,
                        				'PrdDesc', ITEM.item_ename,
                        				'IsServc', SD.tax_service_item,
                        				--'HsnCd', left(ITEM.item_com_code,4),
										'HsnCd', ITEM.item_com_code,
					 					'Qty', ROUND(SD.tax_item_qty,3),
										'FreeQty', 0,
					 					'Unit', split_part(UNIT.unit_code,'-',1),
					 					'UnitPrice', ROUND(SD.tax_item_rate,3),
					 					--'TotAmt', ROUND(SUM(SD.item_qty) * SD.rate_btax,2),
					 					--'Discount', ROUND(SD.item_discount+SD.sch_disc_amt+SD.bill_schm_amt+SD.cash_disc_amt, 2),										
					 					'TotAmt', ROUND(SD.tax_taxable_val,2),
					 					'Discount', 0,
										'PreTaxVal', 0,
										'AssAmt', ROUND(SD.tax_taxable_val, 2),
										'GstRt', ROUND(SD.tax_rate, 3),
										'IgstAmt', ROUND(SD.tax_igst_val,2),
										'CgstAmt', ROUND(SD.tax_cgst_val,2),
										'SgstAmt', ROUND(SD.tax_sgst_val,2),
										'CesRt', ROUND(SD.tax_cess_rate, 2),
										'CesAmt', ROUND(SD.tax_cess_val, 2),
										'CesNonAdvlAmt', 0,
										'StateCesRt', 0,
										'StateCesAmt', 0,
										'StateCesNonAdvlAmt', 0,
										'OthChrg', 0,
										'TotItemVal', SD.tax_item_val) AS param
									FROM
										public.voucher_taxlog SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.tax_item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.tax_unit_id
									WHERE
										SD.tax_acc_year = iacc_year AND SD.tax_vch_no = SAL.voucher_no AND SD.tax_status = true
									ORDER BY SD.tax_row_slno) item),
							'EwbDtls', CASE WHEN (SAL.ewb_vehno is not null and SAL.ewb_no is not null) THEN json_build_object (
      									'Transid', SAL.ewb_transid,
      									'Transname', SAL.ewb_transnam,
      									'Distance', SAL.ewb_distance,
      									'Transdocno', SAL.ewb_docno,
      									'TransdocDt', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
      									'Vehno', SAL.ewb_vehno,
      									'Vehtype', SAL.ewb_vehtype,
      									'TransMode', SAL.ewb_transmode::text) END)
				)) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true
		GROUP BY
			SAL.company_id, COMP.comp_gst_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 15)	--select only eway bill ompanys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true AND eway_applicable = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 16)	-- eway bill generation
	THEN
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
					'supplyType', SAL.supply_type,
					'subSupplyType', SAL.subsupply_type::text,
					'subSupplyDesc', '',
					'docType', SAL.doc_type,
					'docNo', SAL.bill_refno,
					'docDate', to_char(SAL.sale_date, 'dd/MM/yyyy'),
				
					'fromGstin', CASE WHEN SAL.supply_type = 'O' THEN COMP.comp_gst_no ELSE (CASE WHEN SAL.cust_gsttype = 'UnRegistered' THEN 'URP' ELSE SAL.cust_gstin END) END,
					'fromTrdName', CASE WHEN SAL.supply_type = 'O' THEN COMP.comp_name ELSE SAL.cust_name END,
					'fromAddr1', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_addr1, COMP.comp_address1) ELSE coalesce(SAL.dispatch_addr1, SAL.cust_addr1) END,
					'fromAddr2', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_addr2, COMP.comp_address2) ELSE coalesce(SAL.dispatch_addr2, SAL.cust_addr2) END,
					'fromPlace', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_loc, COMP.comp_address3) ELSE coalesce(SAL.dispatch_loc, SAL.cust_loc) END,
					'fromPincode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_pin::text, COMP.comp_pin)::int ELSE coalesce(SAL.dispatch_pin, SAL.cust_pin) END,
					'fromStateCode', CASE WHEN SAL.supply_type = 'O' THEN COMP.state_code::int ELSE SAL.cust_stcd::int END,
					'actFromStateCode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.dispatch_stcd, COMP.state_code)::int ELSE coalesce(SAL.dispatch_stcd, SAL.cust_stcd)::int END,
				
					'toGstin', CASE WHEN SAL.supply_type = 'O' THEN (CASE WHEN SAL.cust_gsttype = 'UnRegistered' THEN 'URP' ELSE SAL.cust_gstin END) ELSE COMP.comp_gst_no END,
					'toTrdName', CASE WHEN SAL.supply_type = 'O' THEN SAL.cust_name ELSE COMP.comp_name END,
					'toAddr1', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_addr1, SAL.cust_addr1) ELSE coalesce(SAL.ship_addr1, COMP.comp_address1) END,
					'toAddr2', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_addr2, SAL.cust_addr2) ELSE coalesce(SAL.ship_addr2, COMP.comp_address2) END,
					'toPlace', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_loc, SAL.cust_loc) ELSE coalesce(SAL.ship_loc, COMP.comp_address3) END,
					'toPincode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_pin, SAL.cust_pin) ELSE coalesce(SAL.ship_pin::text, COMP.comp_pin)::int END,
					'toStateCode', CASE WHEN SAL.supply_type = 'O' THEN SAL.cust_stcd::int ELSE COMP.state_code::int END,
					'actToStateCode', CASE WHEN SAL.supply_type = 'O' THEN coalesce(SAL.ship_stcd, SAL.cust_stcd)::int ELSE coalesce(SAL.ship_stcd, COMP.state_code)::int END,
				
					'totalValue', ROUND(SAL.gross_value,2),
					'cgstValue', ROUND(SAL.cgst_value,2),
					'sgstValue', ROUND(SAL.sgst_value,2),
					'igstValue', ROUND(SAL.igst_value,2),
					'cessValue', ROUND(SAL.cess_value,2),
					--'TotNonAdvolVal', 0,
					--'OthValue', 0,
					'otherValue', 0,
					'totInvValue', SAL.bill_value,
				
					'transactionType', SAL.ewb_tratype,
					'dispatchFromGSTIN', SAL.dispatch_gstin,
					'dispatchFromTradeName', SAL.dispatch_trdnm,
					'shipToGSTIN', SAL.ship_gstin,
					'shipToTradeName', SAL.ship_trdnm,
				
					'transMode', CASE WHEN NULLIF(BTRIM(SAL.ewb_vehno), '') IS NULL THEN NULL ELSE SAL.ewb_transmode::text END,
					'transDistance', SAL.ewb_distance::text,
					'transporterName', SAL.ewb_transnam,
					'transporterId', SAL.ewb_transid,
					'transDocNo', SAL.ewb_docno,
					'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
					'vehicleNo', SAL.ewb_vehno,
					'vehicleType', SAL.ewb_vehtype,
					--'mainHsnCode', '',
					'itemList', (SELECT json_agg(item.param) FROM (
									SELECT json_build_object(
										'itemNo', SD.tax_row_slno,
                    			    	'productName', ITEM.item_ename,
                        				'productDesc', ITEM.item_ename,
                        				--'hsnCode', left(ITEM.item_com_code,4),
										'hsnCode', ITEM.item_com_code,
					 					'quantity', ROUND(SD.tax_item_qty,3),
										'qtyUnit', split_part(UNIT.unit_code,'-',1),
					 					'taxableAmount', ROUND(SD.tax_taxable_val,2),
					 					'sgstRate', ROUND(SD.tax_sgst_rate,2),
					 					'cgstRate', ROUND(SD.tax_cgst_rate,2),
					 					'igstRate', ROUND(SD.tax_igst_rate,2),
										'cessRate', ROUND(SD.tax_cess_rate,2),
										'cessNonAdvol', 0) AS param
									FROM
										public.voucher_taxlog SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.tax_item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.tax_unit_id
									WHERE
										SD.tax_acc_year = iacc_year AND SD.tax_vch_no = SAL.voucher_no AND SD.tax_status = true
									ORDER BY
										SD.tax_row_slno) item
						) ) ) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND SAL.status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--part b updation
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
						'ewbNo', SAL.ewb_no::bigint,
						'vehicleNo', ieinv_qrcode,
						'fromPlace', COMP.comp_address3,
						'fromState', COMP.state_code::int,
						'reasonCode', ieinv_irn,
						'reasonRem', ieinv_ackno,
						'transDocNo', SAL.ewb_docno,
						'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
						'transMode', SAL.ewb_transmode::text,
						'vehicleType', SAL.ewb_vehtype)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--save part b
	THEN
		UPDATE public.sales_tranlog SET ewb_vehno = ieinv_ackno WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--extension
	THEN
		OPEN icursor FOR
		SELECT SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(
				'ewbNo', SAL.ewb_no::bigint,
 				'vehicleNo', SAL.ewb_vehno,		
 				'fromPlace', iewb_no,
 				'fromState', ieinv_qrcode::int,
 				'remainingDistance', icompany_id,
 				'transDocNo', SAL.ewb_docno,
 				'transDocDate', to_char(SAL.ewb_docdate, 'dd/MM/yyyy'),
 				'transMode', SAL.ewb_transmode::text,
 				'extnRsnCode', igsp_id,
 				'extnRemarks', ieinv_ackno,
 				'fromPincode', ieinv_irn::int,
 				'consignmentStatus', iconsignment_status,
 				--'transitType', itransit_type,
 				'addressLine1', null,
 				'addressLine2', null,
 				'addressLine3', null)) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--update eway detail
	THEN
		ixml = XMLPARSE(CONTENT ieinv_irn);
		
		UPDATE public.sales_tranlog
			SET ewb_vehno = (xpath('//ewb_vehno/text()', ixml))[1]::text,
				ewb_transmode = ((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer,
				ewb_transid = (xpath('//ewb_transid/text()', ixml))[1]::text,
				ewb_transnam = (xpath('//ewb_transnam/text()', ixml))[1]::text,
				ewb_distance = ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
				ewb_docno = (xpath('//ewb_docno/text()', ixml))[1]::text,
				ewb_docdate = ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
				ewb_vehtype = (xpath('//ewb_vehtype/text()', ixml))[1]::text,
				ewb_tratype = ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
				ship_trdnm = (xpath('//ship_trdnm/text()', ixml))[1]::text,
				ship_addr1 = (xpath('//ship_addr1/text()', ixml))[1]::text,
				ship_addr2 = (xpath('//ship_addr2/text()', ixml))[1]::text,
				ship_addr3 = (xpath('//ship_addr3/text()', ixml))[1]::text,
				ship_loc = (xpath('//ship_loc/text()', ixml))[1]::text,
				ship_pin = ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
				ship_stcd = (xpath('//ship_stcd/text()', ixml))[1]::text,
				ship_gstin = (xpath('//ship_gstin/text()', ixml))[1]::text,
				dispatch_trdnm = (xpath('//dispatch_trdnm/text()', ixml))[1]::text,
				dispatch_addr1 = (xpath('//dispatch_addr1/text()', ixml))[1]::text,
				dispatch_addr2 = (xpath('//dispatch_addr2/text()', ixml))[1]::text,
				dispatch_addr3 = (xpath('//dispatch_addr3/text()', ixml))[1]::text,
				dispatch_loc = (xpath('//dispatch_loc/text()', ixml))[1]::text,
				dispatch_pin = ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
				dispatch_stcd = (xpath('//dispatch_stcd/text()', ixml))[1]::text,
				ship_stnam = (xpath('//ship_stnam/text()', ixml))[1]::text,
				dispatch_stnam = (xpath('//dispatch_stnam/text()', ixml))[1]::text
		WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--is valid to gen einvoice
	THEN
		OPEN icursor FOR
		SELECT GSP.gsp_route, CASE WHEN (cust_gsttype = 'Regular' AND (cgst_value > 0 OR igst_value > 0) AND
				  COMP.einvoice_applicable = true AND sale_date::date >= COMP.einvoice_date) THEN true ELSE false END AS einv_apl
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 22)	--is valid to gen eway bill
	THEN
		OPEN icursor FOR
		SELECT GSP.gsp_route, CASE WHEN (COMP.eway_applicable = true AND sale_date::date >= COMP.eway_date) THEN true ELSE false END AS eway_apl
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
				 INNER JOIN public.gsp_master GSP ON GSP.company_id = COMP.comp_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;

DROP FUNCTION IF EXISTS public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ihold_id bigint DEFAULT NULL::bigint,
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
	iaddl_disc1 numeric DEFAULT NULL::numeric,
	ijson_data json DEFAULT NULL::json,
	iclose_cur boolean DEFAULT NULL::boolean,
	itotal_cgst_amt numeric DEFAULT NULL::numeric,
	itotal_sgst_amt numeric DEFAULT NULL::numeric,
	itotal_igst_amt numeric DEFAULT NULL::numeric,
	isal_sup_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE
	jobj JSONB;
	jdetail JSONB;
	jbatchobj JSONB;
	jbatch JSONB;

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
DECLARE temp_deldate      TIMESTAMP WITHOUT TIME ZONE;
DECLARE tmp_salesvalid    BOOLEAN DEFAULT FALSE;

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
DECLARE alw_acc_ent BOOL DEFAULT TRUE;
DECLARE tmp_bill_status CHARACTER VARYING DEFAULT 'Pending';

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		IF (isal_sup_type != 'Local Sales') THEN
			RAISE EXCEPTION 'Supply Type Error';
		END IF;
		
		audit_userid := iuser_id;
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 32);
		allgdnstk = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 83);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP WHERE COMP.comp_id = icompany_id);

		DELETE FROM public.inv_hold_list WHERE hld_id = ihold_id;

		/*IF (SELECT 1 FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			DELETE FROM public.sale_bill_items WHERE bill_voucher_no = ivoucher_no;
			ivoucher_no = 0;
			ibill_refno = '';
		END IF;*/
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT invoice_prefix FROM public.users_list WHERE user_id = iuser_id) END ,						  
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'ddMonyy'), '/') END) AS tmp_prefix_text,
					invoice_no_type, invoice_no_format, invoice_no_count INTO temprow
				FROM public.sales_categories
				WHERE category_id = isale_category;			
			
			SELECT COALESCE(MAX(sale_no),0)+1 INTO isale_no
				FROM public.sales
				WHERE acc_year = iacc_year
						AND company_id = icompany_id
						AND sale_category = isale_category AND
					  CASE WHEN temprow.invoice_no_type = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN temprow.invoice_no_type = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN temprow.invoice_no_type = 'User Wise' THEN user_id = iuser_id
						   ELSE sale_no > 0 END;

			IF (ibill_refno = '' OR ibill_refno IS NULL) THEN
				ibill_refno := temprow.invoice_no_format;
				ibill_refno := REPLACE(ibill_refno, '[Bill No]', CONCAT(temprow.tmp_prefix_text, CASE WHEN temprow.invoice_no_count > 0 THEN LPAD(isale_no::text, temprow.invoice_no_count, '0') ELSE isale_no::text END));
				ibill_refno := REPLACE(ibill_refno, '[YY-YY]', CONCAT(SUBSTRING(iacc_year,3,2), '-', SUBSTRING(iacc_year,8,2)));
				temprow := null;
			END IF;
				
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 5;
				
			INSERT INTO public.acc_voucher_header(
				trans_date, acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter, session_id, branch_id)
				VALUES (isale_date, iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
						ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, true, iuser_id,
						icounter, isession_id, ibranch_id) RETURNING trans_id INTO ivoucher_no;
						
			UPDATE public.customers SET billed_date = isale_date::date WHERE cust_id = isale_cust_id;
			
			--Postpone account entries
			alw_acc_ent = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 108);
			tmp_bill_status = (SELECT CASE WHEN alw_acc_ent THEN 'Delivered' ELSE 'Pending' END);
			
		ELSE
			SELECT public.faudit_log(iflag=>2, ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO auditjson;
			
			SELECT session_id, del_chit_no, del_taken, array_to_string(print_count, ','),
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category,
				   sale_no, dispatch_id, user_id, so_id, sal_del_status, del_date, sales_valid
			INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id,
				 inputSlno, tmp_bill_status, temp_deldate, tmp_salesvalid
			FROM
				public.sales
			WHERE
				acc_year = iacc_year
				AND voucher_no = ivoucher_no;
			
			alw_acc_ent = (SELECT CASE WHEN tmp_bill_status = 'Delivered' THEN true ELSE false END);
			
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
				FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no /*AND ls_tran_type = 5*/ GROUP BY ls_id, ls_cust_id) SCH
				WHERE loyaltysch_tran_hdr.ls_id = SCH.ls_id AND loyaltysch_tran_hdr.ls_cust_id = SCH.ls_cust_id;
			DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no /*AND ls_tran_type = 5*/;
			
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
		
		IF (icredit_amount > 0 AND alw_acc_ent)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks, narration, branch_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date::date, ibill_refno, '', 'R', 0, 'Cr',
						ivoucher_no, isale_cust_id, isale_date::date, ibill_refno, isale_date::date + (interval '1 day' * idue_days),
				 		ibill_amt, icredit_amount, true, ibill_refno, isession_id, iuser_id, iremarks, itmpcredit_detail, 1);
		END IF;
		
		--tender list
		jdetail := ijson_data->'TenderJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
		LOOP
			IF ((jobj->>'Type')::INT = 6)	--loyalty redemption
			THEN
				SELECT ls_point_inr INTO loyaltypv
					FROM public.loyaltysch_list
					WHERE ls_id = 1;
			
				INSERT INTO public.loyaltysch_tran_dtl(
					ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
					ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
					VALUES (1, isale_cust_id, 24, isale_date, ivoucher_no, ibill_refno, 0, 0, -(jobj->>'Amount')::NUMERIC,
							-((jobj->>'Amount')::NUMERIC / loyaltypv)::NUMERIC(15,2), 0, NOW(), true);
						
				UPDATE public.loyaltysch_tran_hdr
					SET ls_amount = ls_amount - (jobj->>'Amount')::NUMERIC,
						ls_points = ls_points - ((jobj->>'Amount')::NUMERIC / loyaltypv)::numeric(15,2)
					WHERE ls_id = 1
						  AND ls_cust_id = isale_cust_id;
					
				loyaltypv := 0;
						
			ELSIF ((jobj->>'Type')::INT = 5)	--sales return redemption
			THEN
				jbatch := ijson_data->'RRNJSON';
				FOR jbatchobj IN SELECT * FROM jsonb_array_elements(jbatch::JSONB)
				LOOP
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
						user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
						ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
						volume_disc, is_voucher_entry, remarks, status, user_id, session_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, 5, isale_date, voucher_refno, user_refno, 'P', 0,
					 	'P', 'Dr', 'Sales', origin_voucher, ledger_code, 100020, bill_date, bill_refno,
					 	due_date, bill_amount, -(jbatchobj->>'Amount')::NUMERIC,
					 	0, true, iremarks, true, iuser_id, isession_id, ibill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year
					 		  AND origin_voucher = (jbatchobj->>'VchrNo')::BIGINT
					 		  AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_sess_tenders(
				atd_det_id, atd_comp_id, atd_branch_id, atd_tenant_id, atd_acc_year, atd_sess_id, atd_vchr_code,
				atd_vchr_no, atd_vchr_date, atd_vchr_refno, atd_vchr_ledger, atd_tndr_type, atd_tndr_id, atd_tndr_ledger,
				atd_tndr_amt, atd_schrg_perc, atd_schrg_amt, atd_total_amt, atd_refund_amt, atd_card_bank, atd_card_no,
				atd_card_expiry, atd_card_refno, atd_user_id, atd_counter, atd_status, atd_appvd, created_on, created_by)
				VALUES (default, icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 5,
						ivoucher_no, isale_date, ibill_refno, isale_cust_id, (jobj->>'Type')::INT, (jobj->>'Id')::INT, (jobj->>'Lgr')::BIGINT,
						(jobj->>'Amount')::NUMERIC, (jobj->>'SPerc')::NUMERIC, (jobj->>'SAmt')::NUMERIC, (jobj->>'Total')::NUMERIC,
						(jobj->>'Refund')::NUMERIC, jobj->>'Bank', jobj->>'CardNo', NULLIF(jobj->>'Date', '')::DATE,
						jobj->>'Notes', iuser_id, icounter, true, false, NOW(), iuser_name);
						
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter, card_bank, card_no, card_expiry, card_payrefno)
				VALUES (iacc_year, 5, icompany_id, ivoucher_no, isale_date, ibill_refno, isale_cust_id,
					   (jobj->>'Type')::INT, (jobj->>'Id')::INT, (jobj->>'Lgr')::BIGINT, (jobj->>'Amount')::NUMERIC,
					   (jobj->>'SPerc')::NUMERIC, (jobj->>'SAmt')::NUMERIC, iuser_id, true, isession_id, icounter,
					   jobj->>'Bank', jobj->>'CardNo', NULLIF(jobj->>'Date', '')::DATE, jobj->>'Notes');
		END LOOP;
		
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1, sal_del_status, sal_sup_type, del_date)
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
			 		CASE WHEN chitno is null THEN 0 ELSE chitno END, deltaken, false, false, --tmp_salesvalid,
					true, iuser_id,
			 		icounter, iremarks, isurcharge_amt, isession_id, itender_amt, irefund_amt, itcs_perc,
					itcs_amt, itotal_weight, idispatch_id, igst_type, istate_code,
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address, iagent_id, iagent_comm_amt,
					itotal_cgst_amt,	--			    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst_amt, 	--				CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst_amt,	--				CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END,
					iaddl_disc1, tmp_bill_status, isal_sup_type, temp_deldate) RETURNING sale_id INTO saleid;
	
			
		jobj := ijson_data->'EwbJSON';
		INSERT INTO public.sales_tranlog(
			voucher_no, acc_year, company_id, sale_id, sale_date, bill_refno, gross_value, cgst_value, sgst_value, igst_value, cess_value,
			tcs_value, other_charge, discount, round_off, bill_value, bill_remarks, cust_id, cust_name, cust_addr1, cust_addr2, cust_addr3,
			cust_loc, cust_pin, cust_stcd, cust_gsttype, cust_gstin, cust_ecom_gstin, reverse_charge, igston_intra, supply_type, subsupply_type,
			doc_type, ewb_vehno, ewb_transmode, ewb_transid, ewb_transnam, ewb_distance, ewb_docno, ewb_docdate, ewb_vehtype, ewb_tratype,
			ship_trdnm, ship_addr1, ship_addr2, ship_addr3, ship_loc, ship_pin, ship_stcd, ship_gstin, dispatch_trdnm, dispatch_addr1,
			dispatch_addr2, dispatch_addr3, dispatch_loc, dispatch_pin, dispatch_stcd, status, user_id, voucher_type, ship_stnam,
			dispatch_stnam, cust_stnam)
			VALUES (ivoucher_no, iacc_year, icompany_id, saleid, isale_date, ibill_refno, igross_amt,
					itotal_cgst_amt,			--CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_sgst_amt,			--CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::DECIMAL(15,5) END,
					itotal_igst_amt,			--CASE WHEN otherstate = false THEN 0 ELSE iitem_tax_amt::DECIMAL(15,5) END,
					icess_amt, itcs_amt,
					(iother_charge + iitem_cooly + iitem_freight), icash_disc_amt, iround_off, ibill_amt,
					iremarks, isale_cust_id, jobj->>'CustName', jobj->>'CustAddr1', jobj->>'CustAddr2', jobj->>'CustAddr3', jobj->>'CustLoc',
					NULLIF(jobj->>'CustPin', '')::INT, jobj->>'CustStdcd', igst_type, jobj->>'CustGstin', jobj->>'EcomGstin', 'N', 'N',
					jobj->>'SupplyType', NULLIF(jobj->>'SubSupplyType', '')::INT, CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END,
					jobj->>'VehNo', NULLIF(jobj->>'TransMode', '')::INT, jobj->>'TransId', jobj->>'TransNam', NULLIF(jobj->>'Distance', '')::INT,
					jobj->>'DocNo', NULLIF(jobj->>'DocDate', '')::DATE, jobj->>'VehType', NULLIF(jobj->>'TraType', '')::INT, NULLIF(jobj->>'ShipTrdnm', ''), NULLIF(jobj->>'ShipAddr1', ''),
					NULLIF(jobj->>'ShipAddr2', ''), NULLIF(jobj->>'ShipAddr3', ''), NULLIF(jobj->>'ShipLoc', ''), NULLIF(jobj->>'ShipPin', '')::INT, NULLIF(jobj->>'ShipStcd', ''), NULLIF(jobj->>'ShipGstin', ''),
					NULLIF(jobj->>'DispTrdnm', ''), NULLIF(jobj->>'DispAddr1', ''), NULLIF(jobj->>'DispAddr2', ''), NULLIF(jobj->>'DispAddr3', ''), NULLIF(jobj->>'DispLoc', ''), NULLIF(jobj->>'DispPin', '')::INT,
					NULLIF(jobj->>'DispStcd', ''), true, iuser_id, 5, NULLIF(jobj->>'ShipStnam',''), NULLIF(jobj->>'DispStnam', ''), jobj->>'CustStnam');
					
		IF (auditjson is not null) THEN
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>4, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ibill_refno, ioriginal_record=>auditjson, iuser_id=>audit_userid, ilog_remarks=>iedit_remarks);
		END IF;
			 
		IF (alw_acc_ent) THEN
			jdetail := ijson_data->'VoucherJSON';
			FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date, ibill_refno, isale_date,
						   ibill_refno, null, jobj->>'CrDr', (jobj->>'Lgr')::BIGINT, (jobj->>'OLgr')::BIGINT,
					   	(jobj->>'Amount')::NUMERIC, 'Y', jobj->>'Notes', true, isession_id);
			END LOOP;
		END IF;

		
		jdetail := ijson_data->'ItemJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB) LOOP	
			jbatch := jobj->'BatchArr';
			FOR jbatchobj IN SELECT * FROM jsonb_array_elements(jbatch::JSONB) LOOP
			
				saleqty = ((jbatchobj->>'Qty')::NUMERIC *
						   CASE WHEN (jobj->>'UomQty')::NUMERIC = 0
						   		THEN COALESCE(NULLIF((jobj->>'QtyLen')::NUMERIC,0),1)
						   ELSE 1 END);
						   
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = iacc_year
						  		  AND company_id = icompany_id
						  		  AND item_id = (jobj->>'ItemId')::BIGINT
						  		  AND unit_id = (jobj->>'UnitId')::BIGINT
						  		  AND godown_id = (jbatchobj->'Godown')::BIGINT
						  		  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  AND CASE
						  				WHEN (jobj->>'Batch')::INT = 1 THEN max_price = (jobj->>'Mrp')::NUMERIC
						  			   	WHEN (jobj->>'Batch')::INT = 2 THEN batch_no = jbatchobj->>'BatchNo'
									ELSE unit_id > 0 END
						 )STOCK;
								  
				IF EXISTS (SELECT 1 FROM public.item_unit_rates IUR
						   			 INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
						   		WHERE IUR.item_id = (jobj->>'ItemId')::BIGINT
						   			  AND IUR.unit_id = (jobj->>'UnitId')::BIGINT
						   			  AND IUR.unit_slno != 0
						   			  AND ITM.batch_config = 0
						   			  AND ITM.auto_break = true
						   			  AND saleqty > COALESCE(avail_stock,0))
				THEN
					SELECT unit_id FROM public.item_unit_rates INTO inputUnitID
						WHERE item_id = (jobj->>'ItemId')::BIGINT AND
							  unit_slno = (SELECT unit_slno - 1 FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = (jobj->>'UnitId')::INT);
							  
					SELECT unit_slno INTO inputSlno  FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = inputUnitID;
					SELECT unit_slno INTO outputSlno FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_id = (jobj->>'UnitId')::BIGINT;
					convFactor := 1;
					FOR temprow IN
						SELECT child_conversion FROM public.item_unit_rates WHERE item_id = (jobj->>'ItemId')::BIGINT AND unit_slno BETWEEN inputSlno+1 AND outputSlno ORDER BY unit_slno ASC
					LOOP
						convFactor = convFactor * temprow.child_conversion;
					END LOOP;
					
					splitQty := CEIL((saleqty - coalesce(avail_stock,0))/convFactor);

					PERFORM public.fsplit_stock(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, iregional:=true, isplit_date:=isale_date,
												igodown_id:=(jbatchobj->>'Godown')::INT, iitem_id:=(jobj->>'ItemId')::INT, ifrom_unit:=inputUnitID,
											    ito_unit:=(jobj->>'UnitId')::INT, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id,
											    iitem_name:=jobj->>'Name', inegatvie_stock:=(jobj->>'NegStock')::BOOLEAN);
					temprow := null;
					
					SELECT
						CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
						INTO stkarray, avail_stock
							FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
								max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
								FROM public.stocks
								WHERE acc_year = iacc_year
								  	  AND company_id = icompany_id
								  	  AND godown_id = (jbatchobj->>'Godown')::BIGINT
							    	  --CASE WHEN allgdnstk = false THEN godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer ELSE unit_id > 0 END AND
								  	  AND item_id = (jobj->>'ItemId')::BIGINT
								  	  AND unit_id = (jobj->>'UnitId')::BIGINT
									  AND CASE
						  					WHEN (jobj->>'Batch')::INT = 1 THEN max_price = (jobj->>'Mrp')::NUMERIC
						  			   		WHEN (jobj->>'Batch')::INT = 2 THEN batch_no = jbatchobj->>'BatchNo'
										ELSE unit_id > 0 END
								 ) STOCK;
				END IF;
						
				IF ((jobj->>'NegStock')::BOOLEAN = FALSE AND saleqty > coalesce(avail_stock,0)) THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', jobj->>'Name', avail_stock;
					RETURN;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, isale_date, icompany_id, 'Opn',
								jobj->>'Ean', (jbatchobj->>'Godown')::BIGINT, (jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::BIGINT, 0,
								(jobj->>'Cost')::NUMERIC, (jobj->>'Actual')::NUMERIC, (jobj->>'Mrp')::NUMERIC, (jobj->>'CostWot')::NUMERIC, 0)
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
						(voucher_no, acc_year, sale_id, item_slno, order_det_id, stock_id, batch_date, batch_no, serial_no, expiry_date,
					 	 curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, order_qty, item_qty, qty_length, free_tag,
					 	 item_rate, rate_btax, item_disc_perc, item_disc_qty, item_discount, sch_disc_perc, sch_disc_qty, sch_disc_amt,
						 bill_sch_perc, bill_schm_amt, cash_disc_perc, cash_disc_amt, item_gross_amt, inclusive_tax, item_tax_perc, item_tax_amt,
						 cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt, cess_perc, cess_unit, cess_amt, item_freight,
					 	 item_freight_amt, item_cooly, item_cooly_amt, net_amount, cost_price, max_price, min_price, selling_price, sold_price,
						 item_profit, ps_id, ps_remarks, is_free, salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot,
						 item_adis1_perc, item_adis1_amt, item_uom_qty, lgr_loc_sal, lgr_igst_sal, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax)
						VALUES (ivoucher_no, iacc_year, saleid, (jobj->>'Slno')::INT, (jobj->>'OrdDetId')::BIGINT,
								temprow.stock_id, temprow.batch_date, temprow.batch_no, temprow.serial_no, temprow.expiry_date,
								(jobj->>'Stock')::NUMERIC, jobj->>'Ean', (jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::BIGINT, temprow.godown_id,
					 			(jobj->>'Weight')::NUMERIC, (jobj->>'OrdQty')::NUMERIC, balanceqty, (jobj->>'QtyLen')::NUMERIC, jobj->>'FreeTag',
								(jobj->>'Rate')::NUMERIC, (jobj->>'RateBtax')::NUMERIC, (jobj->>'DisPerc')::NUMERIC, (jobj->>'DisQty')::NUMERIC,
								(jobj->>'Discount')::NUMERIC, (jobj->>'SchPerc')::NUMERIC, (jobj->>'SchQty')::NUMERIC, (jobj->>'SchAmt')::NUMERIC,
								(jobj->>'BSchPerc')::NUMERIC, (jobj->>'BSchAmt')::NUMERIC, (jobj->>'CDPerc')::NUMERIC, (jobj->>'CDAmt')::NUMERIC,
								(jobj->>'Gross')::NUMERIC, iinclusive_tax, (jobj->>'TaxPerc')::NUMERIC, (jobj->>'TaxAmt')::NUMERIC,
								(jobj->>'CgstPerc')::NUMERIC, (jobj->>'CgstAmt')::NUMERIC, (jobj->>'SgstPerc')::NUMERIC, (jobj->>'SgstAmt')::NUMERIC,
								(jobj->>'IgstPerc')::NUMERIC, (jobj->>'IgstAmt')::NUMERIC,
	 				 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::numeric,3) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::numeric,3) END,
					 			--CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
					 			--CASE WHEN otherstate = false THEN 0 ELSE (jobj->>'TaxPerc')::NUMERIC END,
						 		--CASE WHEN otherstate = false THEN 0 ELSE ROUND((jobj->>'TaxAmt')::NUMERIC,12) END,
						 		(jobj->>'CessPerc')::NUMERIC, (jobj->>'CessUom')::NUMERIC, (jobj->>'CessAmt')::NUMERIC, (jobj->>'Fright')::NUMERIC,
								(jobj->>'FrightAmt')::NUMERIC, (jobj->>'Cooly')::NUMERIC, (jobj->>'CoolyAmt')::NUMERIC, (jobj->>'NetAmt')::NUMERIC,
								CASE WHEN (jobj->>'Batch')::INT = 1 THEN temprow.cost_price WHEN (mastercost = false) THEN temprow.cost_price ELSE (jobj->>'Cost')::NUMERIC END,
								(jobj->>'Mrp')::NUMERIC, (jobj->>'Min')::NUMERIC, (jobj->>'Actual')::NUMERIC, (jobj->>'Sold')::NUMERIC, (jobj->>'Profit')::NUMERIC,
								(jobj->>'PsId')::INT, jobj->>'PsName', jobj->>'IsFree', (jobj->>'SmanId')::BIGINT, jobj->>'Remarks', true, (jobj->>'PriceLvl')::INT,
							   	jobj->>'Service', (jobj->>'SoldWot')::NUMERIC,
								CASE WHEN (jobj->>'Batch')::INT = 1 THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE (jobj->>'CostWot')::NUMERIC END,
							   	NULL, NULL, (jobj->>'UomQty')::NUMERIC,
							   (jobj->>'lgr_loc_sal')::bigint, (jobj->>'lgr_igst_sal')::bigint, (jobj->>'lgr_cgst_tax')::bigint,
								(jobj->>'lgr_sgst_tax')::bigint, (jobj->>'lgr_igst_tax')::bigint, (jobj->>'lgr_cess_tax')::bigint);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year
								AND stock_id = temprow.stock_id
								AND jobj->>'Service' = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
			
			IF ((jobj->>'CgstAmt')::NUMERIC IS NULL) THEN
				RAISE EXCEPTION '%, %',(jobj->>'CgstAmt')::numeric, jobj->>'Name';
			END IF;
			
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
						((jobj->>'Gross')::NUMERIC - (jobj->>'CDAmt')::NUMERIC), (jobj->>'TaxPerc')::NUMERIC, 
						(jobj->>'CgstAmt')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'SgstAmt')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'IgstAmt')::NUMERIC, --CASE WHEN otherstate = false THEN 0 ELSE ROUND(((jobj->>'TaxAmt')::NUMERIC/2)::numeric,12) END,
						(jobj->>'CessAmt')::NUMERIC,
						ibill_amt,
						(jobj->>'Slno')::INT,
						(jobj->>'ItemId')::BIGINT,
						(jobj->>'UnitId')::INT,
						(jobj->>'TaxQty')::NUMERIC,
						jobj->>'HSN', jobj->>'Service', true,
					    (jobj->>'CgstPerc')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::NUMERIC,3) END,
						(jobj->>'SgstPerc')::NUMERIC, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((jobj->>'TaxPerc')::NUMERIC/2)::NUMERIC,3) END,
						(jobj->>'IgstPerc')::NUMERIC, --CASE WHEN otherstate = false THEN 0 ELSE (jobj->>'TaxPerc')::NUMERIC END,
						(jobj->>'CessPerc')::NUMERIC,
						(jobj->>'RateBtax')::NUMERIC,
						(jobj->>'NetAmt')::NUMERIC,
					   	((jobj->>'Discount')::NUMERIC + (jobj->>'SchAmt')::NUMERIC + (jobj->>'BSchAmt')::NUMERIC + (jobj->>'CDAmt')::NUMERIC));
						
			INSERT INTO public.sale_bill_items(
				bill_seq_id, bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id,
				bill_unit_id, bill_item_qty, bill_item_rate, bill_item_disc_perc, bill_item_disc_amt,
				bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
				VALUES (DEFAULT, NOW(), ivoucher_no, ibill_refno, isale_date, isale_cust_id,
						(jobj->>'ItemId')::BIGINT, (jobj->>'UnitId')::INT, (jobj->>'TaxQty')::NUMERIC, (jobj->>'Rate')::NUMERIC, (jobj->>'DisPerc')::NUMERIC,
						(jobj->>'Discount')::NUMERIC, (jobj->>'Sold')::NUMERIC, (jobj->>'Mrp')::NUMERIC, (jobj->>'Cost')::NUMERIC, icompany_id);
		END LOOP;
			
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
					SELECT SUM(LY.loyalty_pv)::decimal(15,2), SUM(LY.net_amount)::decimal(15,2) INTO loyaltypv, loyaltyamt
					FROM 
						(
						SELECT DISTINCT SD.item_slno, SD.net_amount, SUM(SD.item_qty*ITEM.loyalty_pv) AS loyalty_pv
						FROM public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true
						GROUP BY SD.item_slno, SD.net_amount) LY;
											
					loyarray := array[0, 0, loyaltyamt, loyaltypv];
							
				ELSIF (temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(LY.net_amount)::decimal(15,2) INTO loyaltyamt
					FROM 
						(SELECT DISTINCT SD.item_slno, SD.net_amount 
						FROM public.sale_details SD
						INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true
						GROUP BY SD.item_slno, SD.net_amount) LY;			
				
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
						SELECT SUM(LY.net_amount)::decimal(15,2) INTO loyaltyamt
						FROM 
							(SELECT DISTINCT SD.item_slno, SD.net_amount 
							FROM 
	 							public.sale_details SD
								INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
								WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
		  							CASE
	 								WHEN (temprow.ls_item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.lspt_item_id
									WHEN (temprow.ls_item_type = 'Selected Items') THEN SD.item_id = tempitemrow.lspt_item_id AND SD.unit_id = tempitemrow.lspt_unit_id
									END
							GROUP BY SD.item_slno, SD.net_amount) LY;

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
	IF EXISTS (
    	SELECT 1
    		FROM public.acc_vouchers
    		WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
    		HAVING ROUND(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END), 2) > 0.01 --> 0.01
	)
	THEN
    	SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n'),
			    ABS(SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE -AV.amount END))
    		INTO iremarks, ibill_amt
    		FROM public.acc_vouchers AV
    			INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    		WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

    	--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
		RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        USING DETAIL = format('Difference Amount: %s', ibill_amt),
              HINT = format('Remarks: %s', iremarks),
              ERRCODE = 'P0001';
			  
    	RETURN;
	END IF;

		
	--STOCK DATA VERIFICATION
	SELECT
    	COALESCE(SUM(dtl.item_qty), 0),
    	COALESCE(SUM(dtl.item_qty) FILTER (WHERE dtl.service_item = 'N'), 0)
	INTO
    	ibank_amount,
    	itender_amt
	FROM
    	public.sale_details AS dtl
	WHERE
    	dtl.acc_year   = iacc_year
    	AND dtl.voucher_no = ivoucher_no;

			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (coalesce(itender_amt, 0) != -coalesce(igross_amt, 0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', itender_amt, igross_amt;
		RETURN;
	END IF;
	
	IF (coalesce(ibags_count, 0) != coalesce(ibank_amount, 0))
	THEN
		RAISE EXCEPTION  'Bags Count: %, Inserted Bags Count: %', ibags_count, itender_amt;
		RETURN;
	END IF;
	
	OPEN icursor FOR
	SELECT
		ivoucher_no AS voucher_no,
		ibill_refno AS bill_refno,
		iso_id AS so_no,
		iregional AS data_exp_apl,
		ienable_loyalty AS einvoice,
		ienable_freight AS eway_bill,
		ienable_promotion AS auto_sms;
	RETURN NEXT icursor;
	
	IF (iclose_cur)
	THEN
		CLOSE icursor;
	END IF;
	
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
			SD.salesman_id, SD.remarks, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, SD.item_uom_qty,
			ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count,
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			AVG(SD.cost_price) AS cost_price, AVG(SD.cost_wot) AS cost_price_wot, SD.price_level, ITEM.item_code,
			CASE WHEN ITEM.allow_loyalty THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			SUM((SD.sold_price - SD.cost_price) * SD.item_qty) AS profit_amount,
			CASE WHEN SD.service_item = 'Y' THEN true
				 WHEN (GDN.negative_stock = false AND ienable_loading = false AND ITEM.allow_negative_stock = false) THEN false
				ELSE true END AS allow_negative_stock, SD.item_adis1_perc, SD.item_adis1_amt,
			SD.cgst_perc, SD.cgst_amt, SD.sgst_perc, SD.sgst_amt, SD.igst_perc, SD.igst_amt,
			SD.lgr_loc_sal, SD.lgr_igst_sal, SD.lgr_cgst_tax, SD.lgr_sgst_tax, SD.lgr_igst_tax, SD.lgr_cess_tax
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
				ITEM.loyalty_pv, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.item_code, SD.item_uom_qty,
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname, ITEM.item_com_code,
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level, SD.item_adis1_perc, SD.item_adis1_amt,
				SD.cgst_perc, SD.cgst_amt, SD.sgst_perc, SD.sgst_amt, SD.igst_perc, SD.igst_amt,
				SD.lgr_loc_sal, SD.lgr_igst_sal, SD.lgr_cgst_tax, SD.lgr_sgst_tax, SD.lgr_igst_tax, SD.lgr_cess_tax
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
			FROM (SELECT ls_id, ls_cust_id, sum(ls_amt) AS ls_amt, sum(ls_points) AS ls_points FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no AND ls_tran_type = 5 GROUP BY ls_id, ls_cust_id) SCH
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
		
		ibill_refno := CONCAT('Hld/', (SELECT coalesce(max(sale_id)+1, 0) FROM sales WHERE sales_held = true));
		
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
			 user_id, counter, remarks, gst_type, state_code, sal_sup_type)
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
					iuser_id, icounter, iremarks, igst_type, istate_code, isal_sup_type) RETURNING sale_id INTO saleid;
					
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
			 	salesman_id, remarks, status, price_level, service_item, cost_wot,
				lgr_loc_sal, lgr_igst_sal, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax,
				cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt)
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
					   	(xpath('//service_item/text()', ixml))[1], ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
					    ((xpath('//lgr_loc_sal/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_igst_sal/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_cgst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_igst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_sgst_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//lgr_cess_tax/text()', ixml))[1]::text)::bigint,
						((xpath('//cgst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//cgst_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//sgst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//sgst_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//igst_perc/text()', ixml))[1]::text)::numeric,
						((xpath('//igst_amt/text()', ixml))[1]::text)::numeric);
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
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan,
			CASE WHEN CUST.state_code = COMP.state_code THEN true ELSE false END AS local_sales
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT ls_points AS cust_points
						FROM public.loyaltysch_tran_hdr
						WHERE ls_cust_id = isale_cust_id --AND ls_id = 1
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
		-- bcoz the price level changes query is there only 9944660434
		SELECT
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.weigh_scale,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name, RATE.unit_rmks,
			RATE.disc_perc, RATE.disc_qty, RATE.addl_cess, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS cess_perc,			
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS cess_unit,
			UNIT.decimal_count, ITEM.batch_config,
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 2 THEN RATE.sales_priceb - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 3 THEN RATE.sales_pricec - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 4 THEN RATE.sales_priced - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount
				 WHEN iprice_level = 2 THEN IGROUP.priceb_discount
				 WHEN iprice_level = 3 THEN IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, ITEM.item_barcode AS barcode,
			(REORDER.min_level - coalesce(STOCK.stock, 0)) AS reorder_qty,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			CASE WHEN ITEM.service_item = true THEN true
				 WHEN (GDN.negative_stock = false AND COMP.negstk_apl = false AND ITEM.allow_negative_stock = false) THEN false
				 ELSE true END AS allow_negative_stock, QWS.json_qws,
			CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS sgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS cgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS igst_perc,
			TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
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
					WHERE acc_year = iacc_year
						  AND item_id = RATE.item_id
						  AND unit_id = RATE.unit_id
						  AND company_id = icompany_id
						  AND CASE WHEN ienable_loading = false THEN godown_id = GDN.godown_id ELSE godown_id > 0 END
			) STOCK ON true
			LEFT JOIN LATERAL (
				SELECT min_level
					FROM public.item_reorders
					WHERE item_id = RATE.item_id
						  AND unit_id = RATE.unit_id LIMIT 1
			) REORDER ON TRUE
			LEFT JOIN LATERAL (
				SELECT csr_disc_qty
					FROM public.cust_item_rates
					WHERE csr_cust_id = iso_id
						  AND csr_item_id = RATE.item_id
						  AND csr_unit_id = RATE.unit_id
			) CSR ON TRUE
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
		SELECT WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty, WOD.disc_amount,
				WOD.detail_id, WOD.promo_flag
			FROM public.web_order_detail WOD				
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE WOD.order_id = ivoucher_no
				AND ITEM.item_comp_id IN (0, icompany_id)
				AND WOD.status = true
				AND WOD.completed = false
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
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt * 100 / ((SOD.item_qty * SOD.rate_btax) - SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,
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
			ITEM.item_com_code, (REORDER.min_level - STOCK.stock) AS reorder_qty,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS tax_gst_rate,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS tax_cess_perc,			
			CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS tax_cess_unit,
			CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS tax_sgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS tax_cgst_perc,
			CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS tax_igst_perc,
			TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
			FROM
				public.sales_order_details SOD
				INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
				INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year
								AND company_id = icompany_id
								AND item_id = SOD.item_id
								AND unit_id = SOD.unit_id
								AND CASE WHEN allgdnstk = false THEN godown_id = SOD.godown_id ELSE godown_id > 0 END
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT RSOD.item_id, RSOD.unit_id, RORD.min_level
						FROM public.sales_order_details RSOD
							 INNER JOIN public.item_reorders RORD ON RORD.item_id = RSOD.item_id AND RORD.unit_id = RSOD.unit_id
						WHERE RSOD.acc_year = iacc_year
							AND RSOD.so_id = iso_id
							AND RSOD.so_completed = false
							AND RSOD.so_canceled = false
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
		SELECT return_refno, sr_date FROM public.sales_return WHERE sales_voucherno = ivoucher_no AND status = true;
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
		SELECT TNDR.*, LGR.ledger_ename
			FROM public.acc_sess_tenders TNDR
				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = TNDR.atd_tndr_ledger
			WHERE TNDR.atd_acc_year = iacc_year AND TNDR.atd_vchr_no = ivoucher_no
			ORDER BY TNDR.atd_det_id;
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
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, 100151, temprow.sale_cust_id);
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
		IF EXISTS (
    		SELECT 1
    			FROM public.acc_vouchers
    			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
    			GROUP BY voucher_no
    			HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) > 0.01
		)
		THEN
    		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n'),
				    ABS(SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE -AV.amount END))
    			INTO iremarks, ibill_amt
    			FROM public.acc_vouchers AV
    				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

			--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
			RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        	USING DETAIL = format('Difference Amount: %s', ibill_amt),
              	HINT = format('Remarks: %s', iremarks),
              	ERRCODE = 'P0001';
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
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 2 THEN RATE.sales_priceb - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 3 THEN RATE.sales_pricec - COALESCE(CSR.csr_disc_qty, 0)
				 WHEN iprice_level = 4 THEN RATE.sales_priced - COALESCE(CSR.csr_disc_qty, 0)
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
				SELECT csr_disc_qty
					FROM public.cust_item_rates
					WHERE csr_cust_id = isale_cust_id
						  AND csr_item_id = RATE.item_id
						  AND csr_unit_id = RATE.unit_id
			) CSR ON TRUE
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
		
	ELSIF (iflag = 57) THEN			--update bill delivery status	
		jdetail := ijson_data->'BillsJSON';
		FOR jobj IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
		LOOP
			UPDATE public.sales
				SET sal_del_status = jobj->>'status'
				WHERE acc_year = iacc_year
					AND voucher_no = (jobj->>'voucher_no')::bigint
				RETURNING * INTO temprow;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint;
					
			IF (temprow.credit_amount > 0) THEN
				INSERT INTO public.acc_pendings
					(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 	trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 	bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
					VALUES (temprow.voucher_no, temprow.acc_year, temprow.company_id, 5, temprow.sale_date::date, temprow.bill_refno, '', 'R', 0, 'Cr',
							temprow.voucher_no, temprow.sale_cust_id, temprow.sale_date::date, temprow.bill_refno, temprow.sale_date::date + (interval '1 day' * temprow.due_days),
				 			temprow.bill_amt, temprow.credit_amount, true, temprow.bill_refno, temprow.session_id, temprow.user_id, temprow.remarks);
			END IF;
			
			jbatchobj := jobj->'VoucherJSON';
			FOR jbatch IN SELECT * FROM jsonb_array_elements(jbatchobj::JSONB)
			LOOP
				INSERT INTO public.acc_vouchers(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
					bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
					remarks, status, session_id)
					VALUES ((jobj->>'voucher_no')::bigint, iacc_year, temprow.company_id, 5, temprow.sale_date, temprow.bill_refno, temprow.sale_date,
						    temprow.bill_refno, null, jbatch->>'CrDr', (jbatch->>'Lgr')::bigint, (jbatch->>'OLgr')::bigint,
					   		(jbatch->>'Amount')::numeric, 'Y', jbatch->>'Notes', true, temprow.session_id);
			END LOOP;
			
			--credit and debit verification
			IF EXISTS (
    			SELECT 1 FROM public.acc_vouchers
    				WHERE acc_year = iacc_year AND voucher_no = (jobj->>'voucher_no')::bigint
    				GROUP BY voucher_no
    				HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) > 0.04
			)
			THEN
    			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n') 
    				INTO iremarks
					FROM public.acc_vouchers AV
    					 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
					WHERE AV.acc_year = iacc_year AND AV.voucher_no = (jobj->>'voucher_no')::bigint;

    			RAISE EXCEPTION '%', iremarks;
    			RETURN;
			END IF;
			
		END LOOP;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 58) THEN			--update bill delivery status
		UPDATE public.sales
			SET sal_del_status = icust_address
			WHERE acc_year = iacc_year
				AND voucher_no = ANY(string_to_array(icust_name, ',')::bigint[]);
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 59) THEN			--update bill remarks
		UPDATE public.sales
			SET remarks = iremarks
			WHERE acc_year = iacc_year
				AND voucher_no = ivoucher_no;
				
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;				
		
	END IF;
END;
$BODY$;


