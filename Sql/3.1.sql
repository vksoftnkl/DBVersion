DROP FUNCTION public.fpurchase;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no integer DEFAULT NULL::integer,
	ihold_id integer DEFAULT NULL::integer,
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
	ilog_remarks character varying DEFAULT NULL::character varying,
	ipurchase_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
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
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM public.configs WHERE conf_id = 16);
		loyaltypv = (SELECT conf_value::numeric FROM public.configs WHERE conf_id = 18);
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM public.companys COMP, public.suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipur_supplier);
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ipurchase_type = 'Inward') THEN MIN(godown_id) END FROM public.godowns, public.configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);

		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ihold_id;
		
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 3);
			ipur_no = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
							 (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 3), '-', voucherslno);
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
			SELECT public.faudit_log(iflag=>2, ilog_screen=>20, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
			UPDATE public.gate_inward_dtl
				SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
				FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
				WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
			UPDATE public.gate_inward
				SET gatinv_completed = false
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);				
			
			UPDATE public.purchase_order_details
				SET del_qty = del_qty - (PUR.recd_qty + PUR.free_qty),
					po_completed = CASE WHEN (del_qty - (PUR.recd_qty + PUR.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
				FROM public.purchase_details PUR
				WHERE purchase_order_details.acc_year = iacc_year AND purchase_order_details.po_det_id = PUR.po_detail_id AND
					  PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true;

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
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND PUR.status = true AND
					  purchase_orders.acc_year = iacc_year AND purchase_orders.voucher_no = PUR.po_voucher;
				
			UPDATE public.acc_voucher_header
				SET	voucher_date = ipur_date, bill_date	= iinvoice_date, bill_refno = iinvoice_no,
					bill_amount = ipayable_amt, ledger_code = ipur_supplier, user_id = iuser_id,
					counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
				
			SELECT * INTO purrec FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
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
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id, purchase_type)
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
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id, ipurchase_type) RETURNING pur_id INTO purid;
					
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
					calc_avg_cost, disc_qty, inward_no, inward_qty, service_item)
					VALUES(ivoucher_no, purid, iacc_year, ((xpath('//poid/text()', ixml))[1]::text)::integer,						   
					 	  	((xpath('//poqty/text()', ixml))[1]::text)::numeric, ((xpath('//porate/text()', ixml))[1]::text)::numeric,
					 	  	((xpath('//slno/text()', ixml))[1]::text)::integer, (xpath('//barcode/text()', ixml))[1],
					 	  	((xpath('//itemid/text()', ixml))[1]::text)::integer, ((xpath('//unitid/text()', ixml))[1]::text)::integer,
					 		((xpath('//weight/text()', ixml))[1]::text)::numeric,
						    (CASE WHEN ((xpath('//godownid/text()', batchxml))[1]::text)::integer = 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
						   --(CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godownid/text()', batchxml))[1]::text)::integer END),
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
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric, ((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric,
						    ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//disc_qty/text()', ixml))[1]::text)::numeric,
						  	((xpath('//inward_no/text()', ixml))[1]::text)::bigint, ((xpath('//inward_qty/text()', ixml))[1]::text)::numeric,
						    (xpath('//service_item/text()', ixml))[1]::text);
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_rev_chrg, tax_taxable_val,
				tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val, tax_row_slno,
				tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status, tax_cgst_rate,
				tax_sgst_rate, tax_igst_rate, tax_cess_rate, tax_item_rate, tax_item_val, tax_item_disc)
				VALUES (NOW(), iacc_year, 3, ivoucher_no, icompany_id, ipur_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipur_date, ipur_no, 'N', ((xpath('//gross/text()', ixml))[1]::text)::numeric - CASE WHEN icdaffect_tax THEN ((xpath('//cdamt/text()', ixml))[1]::text)::numeric ELSE 0 END,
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
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
						((xpath('//cessperc/text()', ixml))[1]::text)::numeric,
					    ((xpath('//rate/text()', ixml))[1]::text)::numeric, ((xpath('//total/text()', ixml))[1]::text)::numeric, 0);
			--update pv
			IF (loyaltypv < 0) THEN
				UPDATE public.item_master SET loyalty_pv = ((xpath('//loyalty_pv/text()', ixml))[1]::text)::numeric WHERE item_id = ((xpath('//itemid/text()', ixml))[1]::text)::integer;
			END IF;
		END LOOP;
		
		IF (ipurchase_type = 'Direct')
		THEN
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, icompany_id, PD.pur_det_id, ipur_no, PD.item_eancode,
			 		PD.godown_id, PD.item_id, PD.unit_id, (PD.recd_qty+PD.free_qty), PD.cost_price, PD.sales_pricea,
			 		PD.sales_priceb, PD.sales_pricec, PD.max_price, PD.min_price, PD.pur_price_wot, PD.batch_date,
			 		PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks, (PD.recd_qty+PD.free_qty)
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, ipur_date, iinvoice_date, icompany_id, 3, ipur_no, iinvoice_no,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM public.purchase_details PD
			 			 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.pur_det_id AND STK.voucher_no = PD.voucher_no
			 		WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND ITEM.service_item = false);
					
		ELSIF (ipurchase_type = 'Inward')
		THEN
			FOR temprow IN
				SELECT PD.pur_det_id, PD.inward_no, PD.item_id, PD.unit_id, PD.recd_qty, PD.inward_no, ITEM.item_ename
					FROM public.purchase_details PD
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					WHERE PD.acc_year = iacc_year AND PD.status = true AND PD.voucher_no = ivoucher_no
			LOOP
				purchaseqty = temprow.recd_qty;
				balanceqty = 0;
				
				FOR tempstkrec IN
        			SELECT *, (inwdtl_qty+inwdtl_adj_qty) AS stock FROM public.gate_inward_dtl WHERE inwdtl_acc_year = iacc_year AND inwdtl_voucher_no = temprow.inward_no AND inwdtl_item_id = temprow.item_id AND inwdtl_unit_id = temprow.unit_id
				LOOP
					IF (purchaseqty <= tempstkrec.stock)
					THEN
						balanceqty = purchaseqty;
						purchaseqty = 0;
					ELSE
						balanceqty = tempstkrec.stock;
						purchaseqty = purchaseqty - tempstkrec.stock;
					END IF;
					
					UPDATE public.gate_inward_dtl
						SET inwdtl_adj_qty = (inwdtl_adj_qty - balanceqty),
							inwdtl_completed = CASE WHEN (inwdtl_qty + inwdtl_adj_qty - balanceqty) = 0 THEN true ELSE false END
						WHERE inwdtl_acc_year = iacc_year AND inwdtl_det_id = tempstkrec.inwdtl_det_id;
						
					INSERT INTO public.gate_inward_postings(
						post_date, post_acc_year, post_company_id, post_pur_voucher_no, post_pur_det_id, post_pur_godown_id, post_inw_voucher_no, post_inw_det_id, post_inw_qty)
						VALUES (NOW(), iacc_year, icompany_id, ivoucher_no, temprow.pur_det_id, tempstkrec.inwdtl_godown_id,
								temprow.inward_no, tempstkrec.inwdtl_det_id, -balanceqty);
				END LOOP;
				
				IF (purchaseqty > 0)
				THEN
					RAISE EXCEPTION  '%1 ==> inward qty is not sufficient to purchase', temprow.item_ename;
					RETURN;
				END IF;
				
			END LOOP;
			
			UPDATE public.gate_inward
				SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
				FROM (SELECT INW.inwdtl_voucher_no, count(*) filter (where INW.inwdtl_completed = false) AS status
					  	FROM public.purchase_details PD
					  		 INNER JOIN public.gate_inward_dtl INW ON INW.inwdtl_voucher_no = PD.inward_no
					  	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND INW.inwdtl_acc_year = iacc_year
					 	GROUP BY INW.inwdtl_voucher_no) AA
					WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no = AA.inwdtl_voucher_no;
				
		END IF;
		
		purchaseqty = 0;
		balanceqty = 0;
			
		IF (loyaltypv > 0)
		THEN
			UPDATE public.item_master
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100, modified_on = NOW()
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND item_master.item_id = PD.item_id;
		END IF;
		
		UPDATE public.purchase_order_details
			SET del_qty = del_qty + (PD.recd_qty+PD.free_qty),
				po_completed = CASE WHEN (del_qty + (PD.recd_qty+PD.free_qty)) >= (purchase_order_details.po_qty + purchase_order_details.free_qty) THEN true ELSE false END
			FROM public.purchase_details PD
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
		iremarks := (SELECT price_fixing FROM public.companys WHERE comp_id = icompany_id);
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
						min_price = temprow.min_price, modified_on = NOW()
					WHERE item_id = temprow.item_id AND unit_id = temprow.unit_id;
				PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>temprow.serial_id, ilog_keyname=>temprow.item_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END LOOP;
		ELSIF (/*iremarks = 'Open Change Selling when Purchase' OR*/ iremarks = 'Update Only Cost Price When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = PD.cost_price, modified_on = NOW()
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
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 27 AND conf_value = 'Yes')
		THEN
			SELECT ITEM.barcode_sticker INTO ireal_purchase
				FROM public.purchase_details PUR
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no AND ITEM.barcode_sticker = true LIMIT 1;
		END IF;
		
		--change bom price from purchase entry
		ireverse_charge = false;
		IF EXISTS (SELECT 1 FROM configs WHERE conf_id = 15 AND conf_value = 'Yes')
		THEN
			SELECT true INTO ireverse_charge
				FROM public.purchase_details PUR
					 INNER JOIN public.item_product_boms RAW ON RAW.bom_item_id = PUR.item_id
				WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no LIMIT 1;
		END IF;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO ipurchase_type
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', ipurchase_type;
			RETURN;
		END IF;
		
		--ACCOUNT PENDING VERIFICATION
		IF (ibill_type = 'Credit')
		THEN
			IF NOT EXISTS (SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND payable = ipayable_amt)
			THEN
				RAISE EXCEPTION  'ACCOUNT PENDING INSERT NOT FOUND';
				RETURN;
			END IF;
		END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.recd_qty+DTL.free_qty) INTO ibags_count
			FROM public.purchase_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
		SELECT SUM(DEL.item_qty) INTO itotal_weight
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
		IF (ipurchase_type = 'Direct' AND (ibags_count != coalesce(itotal_weight,0)))
		THEN
			RAISE EXCEPTION  'Purchase Qty: %, Delivery Qty: %', ibags_count, itotal_weight;
			RETURN;
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ipur_no AS pur_no, ireal_purchase AS print_sticker,
			   ireverse_charge AS bom_price, (CASE WHEN iremarks = 'Open Change Selling when Purchase' THEN true ELSE false END) AS update_price;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) -- select purchase
	THEN
		OPEN icursor FOR
		SELECT PUR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS supplier_name,
			   LMAN.loadman_name, AGENT.agent_name			
			FROM public.purchases PUR
				 INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				 LEFT JOIN public.purchase_agents AGENT ON AGENT.agent_id = PUR.pur_agent
				 LEFT JOIN LATERAL (
					SELECT array_to_string(array_agg(emp_name), ',') AS loadman_name
						FROM public.employee_master WHERE emp_id = ANY(PUR.loadman_id)
				 ) LMAN ON true
			WHERE PUR.acc_year = iacc_year AND PUR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) -- purchase detail
	THEN
		OPEN icursor FOR
		SELECT PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
			   PD.billed_qty, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty, PD.unit_id, PD.item_rate,
			   PD.disc_perc, PD.disc_amt, PD.sch_disc_perc, PD.sch_disc_amt, PD.addl_disc_amt1,
			   PD.cash_disc_perc, PD.cash_disc_amt, PD.gross_amt, PD.tax_perc, PD.tax_amt, PD.cess_perc,
			   PD.cess_unit, PD.cess_amt, PD.net_amount, PD.freight_chrg, PD.ownfreight_chrg, PD.loading_chrg,
			   PD.unloading_chrg, PD.other_chrg, PD.agent_commision, PD.cost_price, PD.sales_profita,
			   PD.sales_profitb, PD.sales_profitc, PD.sales_pricea, PD.sales_priceb, PD.sales_pricec,
			   PD.stk_avg_cost, PD.calc_avg_cost, PD.disc_qty, PD.inward_qty, PD.inward_no,
			   PD.max_price, PD.min_price, PD.remarks, PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code,
			   ITEM.batch_config, UNIT.unit_desc, UNIT.decimal_count, RATE.profit_type, RATE.roundoff,
			   CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, PD.bag_amt,
			   PD.old_pricea, PD.old_priceb, PD.old_pricec, '' AS po_item_name, '' AS rate_kg, ITEM.item_code,
			   PD.service_item, NULLIF(count(*), 1) AS item_rows, ITEM.loyalty_pv,
			   CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led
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
				ITEM.item_code, PD.stk_avg_cost, PD.calc_avg_cost, PD.max_price, PD.min_price, PD.remarks, ITEM.loyalty_pv,
				PD.diff_amt, ITEM.shortage_qty, ITEM.item_com_code, PD.bag_amt, ITEM.batch_config, PD.disc_qty, PD.service_item,
				PD.inward_qty, PD.inward_no, UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count, ITEM.service_item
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
				
		UPDATE public.gate_inward_dtl
			SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
			FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
			WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
		UPDATE public.gate_inward
			SET gatinv_completed = false
			WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT inward_no FROM public.purchase_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);								
				 
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		DELETE FROM public.acc_ledger_notes WHERE voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no;
		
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
			public.purchase_order_details DETAIL			
			INNER JOIN public.item_master ITEM ON ITEM.item_id = DETAIL.item_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = DETAIL.unit_id
		WHERE
			DETAIL.po_detail_id = icompany_id;
		RETURN NEXT icursor;
				 
	ELSIF (iflag = 6)	--Select Supplier
	THEN
		OPEN icursor FOR
		SELECT SUP.credit_days, SUP.cash_disc_perc,
			   (SELECT COUNT(*) FROM public.purchase_orders WHERE acc_year = iacc_year AND supplier_id = SUP.sup_id AND po_completed = false AND status = true) AS pocount,
			   (SELECT COUNT(*) FROM public.acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount
			FROM public.suppliers SUP
			WHERE SUP.sup_id = ipur_supplier;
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
			CASE WHEN ipo_voucher > 0 THEN POD.disc_perc ELSE 0 END AS disc_perc, --PUR.disc_perc
			CASE WHEN ipo_voucher > 0 THEN POD.sch_disc_perc ELSE 0 END AS sch_disc_perc, --PUR.sch_disc_perc
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code, ITEM.loyalty_pv,
			ITEM.shortage_qty, ITEM.item_com_code, ITEM.batch_config, RATE.profit_type, RATE.sales_profita,
			RATE.sales_profitb, RATE.sales_profitc, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec,
			RATE.min_price, RATE.max_price, RATE.unit_id, RATE.roundoff, UNIT.unit_desc, UNIT.decimal_count,
			UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.godown_id, GDN.godown_name,
			ifreight_affect_cd AS eancode, EAN.ean_code AS barcode, STK.total_stock, STK.toal_cost, RATE.cost_price,
			iother_charge AS bag_cost, CASE WHEN ITEM.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
			CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led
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
					SELECT SUM(stock) AS total_stock, CASE WHEN SUM(stock) > 0 THEN SUM(stock*cost_price)/SUM(stock) ELSE 0 END AS toal_cost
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
			UPDATE public.item_master SET item_barcode = iinvoice_no WHERE item_id = ibags_count AND item_barcode = '';			

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	----existence of payment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT PD.item_slno, PD.godown_id, GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date,
			   PD.expiry_date, PD.recd_qty, PD.free_qty
			FROM public.purchase_details PD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = PD.godown_id
			WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no
			ORDER BY PD.item_slno, PD.pur_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 20)	--copy invoice
	THEN
		IF EXISTS (SELECT 1 FROM public.purchases WHERE acc_year = iacc_year AND voucher_no = ipo_voucher AND copy_status = true)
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
		SELECT true FROM public.purchase_return WHERE pur_voucherno = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--hold purchase
	THEN
		IF EXISTS (SELECT 1 FROM public.inv_hold_list WHERE hld_id = ivoucher_no)
		THEN
			DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.inv_hold_list(
			hld_date, hld_id, hld_comp_id, hld_party_name, hld_refno, hld_lines, hld_user, hld_counter, hld_data, hld_status, hld_reason, hld_voucher)
			VALUES (NOW(), default, icompany_id, itransport_name, iinvoice_no, iitems_count, ivehicle_no,
					icounter, idetailxml::json, true, 'suspended', 3);
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 26)	--select held list
	THEN
		OPEN icursor FOR
		SELECT * FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)	--auto populate hold invoice
	THEN
		OPEN icursor FOR
		SELECT hld_id FROM public.inv_hold_list WHERE hld_voucher = 3 AND hld_counter = icounter AND hld_status = true ORDER BY hld_date ASC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)	--delete hold invoice
	THEN
		DELETE FROM public.inv_hold_list WHERE hld_id = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 29)	--check is any stock modified
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.stocks WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND stock != stock_recd;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 30)	--batch & expiry
	THEN
		OPEN icursor FOR
		SELECT item_ename, item_tname, expiry_days, batch_based, batch_config FROM public.item_master WHERE item_id = ivoucher_no;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fpurchase(integer, integer, integer, integer, character varying, character varying, timestamp without time zone, integer, character varying, date, numeric, integer, character varying, date, integer, numeric, numeric, character varying, date, character varying, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, character varying, character varying, character varying, character varying, character varying, numeric, numeric, integer, numeric, character varying, numeric, numeric, character varying, numeric, integer, character varying, character varying, integer, boolean, character varying, character varying, numeric, boolean, boolean, boolean, character varying, boolean, numeric, numeric, integer, integer, integer, character varying, character varying)
    OWNER TO postgres;

DROP FUNCTION public.fgate_inward;
CREATE OR REPLACE FUNCTION public.fgate_inward(
	iflag integer,
	igatinv_id bigint DEFAULT NULL::bigint,
	igatinv_refno bigint DEFAULT NULL::bigint,
	igatinv_acc_year character DEFAULT NULL::bpchar,
	igatinv_voucher_no bigint DEFAULT NULL::bigint,
	igatinv_company_id integer DEFAULT NULL::integer,
	igatinv_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	igatinv_vchtype integer DEFAULT NULL::integer,
	igatinv_type character varying DEFAULT NULL::character varying,
	igatinv_vehicle integer DEFAULT NULL::integer,
	igatinv_driver integer DEFAULT NULL::integer,
	igatinv_area_id integer DEFAULT NULL::integer,
	igatinv_vehtype character varying DEFAULT NULL::character varying,
	igatinv_user_id integer DEFAULT NULL::integer,
	igatinv_counter character varying DEFAULT NULL::character varying,
	igatinv_transporter integer DEFAULT NULL::integer,
	igatinv_party_code integer DEFAULT NULL::integer,
	igatinv_godown_id bigint DEFAULT NULL::bigint,
	igatinv_remarks character varying DEFAULT NULL::character varying,
	igatinv_supervisor integer DEFAULT NULL::integer,
	ixml_data character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	igatinv_loadman character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE ixml   	    XML;
DECLARE batchxml    XML;

DECLARE voucherslno BIGINT;
DECLARE stkarray    BIGINT[];
DECLARE avail_stock NUMERIC DEFAULT 0;
DECLARE saleqty     NUMERIC DEFAULT 0;
DECLARE balanceqty  NUMERIC DEFAULT 0;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1)	--insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND voucher_code = igatinv_vchtype);
			igatinv_refno = (SELECT COALESCE(max(gatinv_refno), 0)+1 FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (igatinv_acc_year, igatinv_company_id, igatinv_vchtype, igatinv_voucher_no, voucherslno, igatinv_date,
						igatinv_refno, igatinv_date, igatinv_refno, 0, 100163, true, true, igatinv_user_id,
						igatinv_counter) RETURNING trans_id INTO igatinv_voucher_no;
						
			INSERT INTO public.gate_inward(
				gatinv_refno, gatinv_acc_year, gatinv_voucher_no, gatinv_company_id, gatinv_date, gatinv_type, gatinv_vchtype,
				gatinv_vehicle, gatinv_driver, gatinv_area_id, gatinv_vehtype, gatinv_systime, gatinv_user_id,
				gatinv_counter, gatinv_status, gatinv_completed, gatinv_cancelled, gatinv_transporter, gatinv_party_code,
				gatinv_remarks, gatinv_supervisor, gatinv_loadman)
				VALUES (igatinv_refno, igatinv_acc_year, igatinv_voucher_no, igatinv_company_id, igatinv_date, igatinv_type, igatinv_vchtype,
						igatinv_vehicle, igatinv_driver, igatinv_area_id, igatinv_vehtype, NOW(), igatinv_user_id,
						igatinv_counter, true, false, false, igatinv_transporter, igatinv_party_code, igatinv_remarks,
						igatinv_supervisor, string_to_array(igatinv_loadman,',')::int[]) RETURNING gatinv_id INTO igatinv_id;
		ELSE
			UPDATE public.gate_inward
				SET gatinv_vehicle = igatinv_vehicle, gatinv_transporter = igatinv_transporter, gatinv_party_code = igatinv_party_code,
					gatinv_area_id = igatinv_area_id, gatinv_driver = igatinv_driver, gatinv_remarks = igatinv_remarks,
					gatinv_supervisor = igatinv_supervisor, gatinv_loadman = string_to_array(igatinv_loadman,',')::int[]
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				
			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL --AND godown_id = igatinv_godown_id
				WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; -- AND godown_id = igatinv_godown_id;
			DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; -- AND inwdtl_godown_id = igatinv_godown_id;
		END IF;
		
		FOREACH ixml in array xpath('//itemList', XMLPARSE(CONTENT ixml_data))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.gate_inward_dtl(
				inwdtl_inw_id, inwdtl_acc_year, inwdtl_voucher_no, inwdtl_refno, inwdtl_item_slno, inwdtl_item_id, inwdtl_unit_id,
				inwdtl_godown_id, inwdtl_qty, inwdtl_adj_qty, inwdtl_status, inwdtl_completed, inwdtl_canceled,
				inwdtl_return_qty, inwdtl_remarks, inwdtl_curr_stock)
				VALUES (igatinv_id, igatinv_acc_year, igatinv_voucher_no, igatinv_refno, 
					   ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,						
					   ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric, 0, true, false, false,
					   ((xpath('//return_qty/text()', ixml))[1]::text)::numeric,
					   (xpath('//remarks/text()', ixml))[1],
					   ((xpath('//stock_qty/text()', batchxml))[1]::text)::numeric);
			END LOOP;
		END LOOP;
		
INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)			
			(SELECT
				igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_company_id, PD.inwdtl_det_id, igatinv_refno, null,
			 	PD.inwdtl_godown_id, PD.inwdtl_item_id, RAT.split_unit_id, (PD.inwdtl_qty*coalesce(RAT.child_conversion,1))::decimal(15,2),
			 	(IUR.cost_price/coalesce(RAT.child_conversion,1))::decimal(15,2), IUR.sales_pricea,
			 	IUR.sales_priceb, IUR.sales_pricec, IUR.max_price, IUR.min_price,
			 	(IUR.cost_wot/coalesce(RAT.child_conversion,1))::decimal(15,2), null, null, null, null, null, (PD.inwdtl_qty*coalesce(RAT.child_conversion,1))::decimal(15,2)
				FROM public.gate_inward_dtl PD
			 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = PD.inwdtl_item_id AND IUR.unit_id = PD.inwdtl_unit_id
			 		 LEFT JOIN LATERAL (
						SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion, 
						 	   CASE WHEN GDN.split_stock = true THEN IUR.unit_id ELSE PD.inwdtl_unit_id END AS split_unit_id
							FROM public.item_unit_rates IUR
							     INNER JOIN public.godowns GDN ON GDN.godown_id = PD.inwdtl_godown_id
							WHERE item_id = PD.inwdtl_item_id
							ORDER BY IUR.unit_slno DESC LIMIT 1
					) RAT ON TRUE
				WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no AND PD.inwdtl_status = true AND CASE WHEN igatinv_godown_id > 0 THEN PD.inwdtl_godown_id = igatinv_godown_id ELSE PD.inwdtl_godown_id > 0 END); --AND PD.inwdtl_godown_id = igatinv_godown_id
					
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_date, igatinv_company_id, 40, igatinv_refno,
			 	igatinv_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM public.gate_inward_dtl PD
			 		 INNER JOIN public.stocks STK ON STK.acc_year = igatinv_acc_year AND STK.voucher_no = igatinv_voucher_no AND STK.pur_data = PD.inwdtl_det_id
			 	WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no AND PD.inwdtl_status = true AND CASE WHEN igatinv_godown_id > 0 THEN PD.inwdtl_godown_id = igatinv_godown_id ELSE PD.inwdtl_godown_id > 0 END); --AND PD.inwdtl_godown_id = igatinv_godown_id

		OPEN icursor FOR
		SELECT igatinv_refno AS gatinv_refno, igatinv_voucher_no AS voucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select item detail
	THEN
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, ITM.item_code, UNT.unit_desc, STK.stock, ITM.item_tname, ITM.item_ename
			FROM public.item_master ITM
				 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITM.item_id
				 INNER JOIN public.units UNT ON UNT.unit_id = IUR.unit_id
				 LEFT JOIN LATERAL (
					 SELECT SUM(stock) AS stock FROM public.stocks WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND item_id = IUR.item_id AND unit_id = IUR.unit_id AND CASE WHEN igatinv_user_id > 0 THEN godown_id = igatinv_user_id ELSE godown_id > 0 END
				 ) STK ON true
			WHERE ITM.item_id = igatinv_id AND (CASE WHEN igatinv_refno > 0 THEN IUR.unit_id = igatinv_refno ELSE IUR.unit_slno = 0 END);
		RETURN NEXT icursor;
	
		
	ELSIF (iflag = 3)	--select
	THEN
		OPEN icursor FOR
		SELECT GATINV.*, AREA.area_name, TRN.ledger_ename AS tranport_name, EMP.emp_name AS svs_name,
				DRV.emp_name AS driver_name, VEH.vehicle_no,
				(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(GATINV.gatinv_loadman) ) AS loadman_name
			FROM public.gate_inward GATINV
				 INNER JOIN public.area_master AREA ON AREA.area_id = GATINV.gatinv_area_id				 
				 INNER JOIN public.vehicle_list VEH ON VEH.vehicle_id = GATINV.gatinv_vehicle
				 LEFT JOIN public.acc_ledgers TRN ON TRN.ledger_code = GATINV.gatinv_transporter
				 LEFT JOIN public.employee_master EMP ON EMP.emp_id = GATINV.gatinv_supervisor
				 LEFT JOIN public.employee_master DRV ON DRV.emp_id = GATINV.gatinv_driver
			WHERE GATINV.gatinv_acc_year = igatinv_acc_year AND GATINV.gatinv_voucher_no = igatinv_voucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select detail
	THEN
		OPEN icursor FOR
		SELECT GATDET.inwdtl_item_id, GATDET.inwdtl_unit_id, SUM(GATDET.inwdtl_qty) AS inwdtl_qty, ITM.item_code,
			   ITM.item_tname, ITM.item_ename, UNIT.unit_desc,
			   GATDET.inwdtl_return_qty, GATDET.inwdtl_remarks, SUM(GATDET.inwdtl_curr_stock) AS inwdtl_curr_stock			   
			FROM public.gate_inward_dtl GATDET
				 INNER JOIN public.item_master ITM ON ITM.item_id = GATDET.inwdtl_item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = GATDET.inwdtl_unit_id
			WHERE GATDET.inwdtl_acc_year = igatinv_acc_year AND GATDET.inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN GATDET.inwdtl_godown_id = igatinv_godown_id ELSE GATDET.inwdtl_godown_id > 0 END
			GROUP BY GATDET.inwdtl_item_slno, GATDET.inwdtl_item_id, GATDET.inwdtl_unit_id, ITM.item_code, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, GATDET.inwdtl_return_qty, GATDET.inwdtl_remarks --, GATDET.inwdtl_curr_stock
			ORDER BY GATDET.inwdtl_item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL -- AND godown_id = igatinv_godown_id
			WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; --AND godown_id = igatinv_godown_id;
		DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; --AND inwdtl_godown_id = igatinv_godown_id;		
		DELETE FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no; -- AND inwdtl_godown_id = igatinv_godown_id;
		DELETE FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--select voucher no using gate inward number
	THEN
		OPEN icursor FOR
		SELECT gatinv_voucher_no FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type AND gatinv_refno = igatinv_refno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--check delivery status
	THEN
		OPEN icursor FOR
		SELECT COUNT(*) AS items
			FROM public.gate_inward_dtl
			WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND inwdtl_adj_qty < 0 AND inwdtl_status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--previous bill
	THEN
		OPEN icursor FOR
		SELECT MAX(DTL.inwdtl_voucher_no) AS voucher_no
			FROM public.gate_inward_dtl DTL
				 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no
			WHERE DTL.inwdtl_acc_year = igatinv_acc_year AND INV.gatinv_type = igatinv_type AND DTL.inwdtl_status = true AND
				  CASE WHEN igatinv_voucher_no > 0 THEN DTL.inwdtl_voucher_no < igatinv_voucher_no ELSE DTL.inwdtl_status = true END AND
				  CASE WHEN igatinv_refno > 0 THEN DTL.inwdtl_godown_id = igatinv_refno ELSE DTL.inwdtl_status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--next bill
	THEN
		OPEN icursor FOR
		SELECT MAX(DTL.inwdtl_voucher_no) AS voucher_no
			FROM public.gate_inward_dtl DTL
				 INNER JOIN public.gate_inward INV ON INV.gatinv_voucher_no = DTL.inwdtl_voucher_no 
			WHERE DTL.inwdtl_acc_year = igatinv_acc_year AND DTL.inwdtl_status = true AND
				  INV.gatinv_type = igatinv_type AND DTL.inwdtl_voucher_no > igatinv_voucher_no AND
				  CASE WHEN igatinv_refno > 0 THEN DTL.inwdtl_godown_id = igatinv_refno ELSE DTL.inwdtl_status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--min date
	THEN
		OPEN icursor FOR
		SELECT min(gatinv_date) AS gatinv_date FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_status = true AND gatinv_completed = false;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--complete inward
	THEN
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT ixml_data))
		LOOP
			UPDATE public.gate_inward_dtl
				SET inwdtl_canceled = true, inwdtl_completed = true
				WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint AND
			    	  inwdtl_item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND inwdtl_unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer;
				  
			UPDATE public.gate_inward
				SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
				FROM (SELECT count(*) AS status FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint AND inwdtl_completed = false LIMIT 1) AA
					WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint;
		END LOOP;
				  
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--godown name
	THEN
		OPEN icursor FOR
		SELECT GDN.godown_id, GDN.godown_name, SUM(STK.stock) AS stock
			FROM public.godowns GDN
				 LEFT JOIN public.stocks STK ON STK.godown_id = GDN.godown_id AND STK.acc_year = igatinv_acc_year AND STK.item_id = igatinv_id AND STK.unit_id = igatinv_refno
			--WHERE GDN.godown_id = igatinv_voucher_no
			GROUP BY GDN.godown_id, GDN.godown_name;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 13)	--select batch
	THEN
		OPEN icursor FOR
		SELECT PD.inwdtl_item_slno, PD.inwdtl_godown_id, GDN.godown_name, PD.inwdtl_qty, PD.inwdtl_curr_stock
			FROM public.gate_inward_dtl PD
				 INNER JOIN public.godowns GDN ON GDN.godown_id = PD.inwdtl_godown_id
			WHERE PD.inwdtl_acc_year = igatinv_acc_year AND PD.inwdtl_voucher_no = igatinv_voucher_no
			ORDER BY PD.inwdtl_item_slno, PD.inwdtl_det_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--godown list
	THEN
		OPEN icursor FOR
		SELECT STK.godown_id, GDN.godown_name, SUM(STK.stock) AS stock
			FROM public.stocks STK
				 INNER JOIN public.godowns GDN ON GDN.godown_id =  STK.godown_id
			WHERE STK.acc_year = igatinv_acc_year AND STK.item_id = igatinv_voucher_no AND STK.unit_id = igatinv_company_id
			GROUP BY STK.godown_id, GDN.godown_name
			ORDER BY STK.godown_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15)	--outward entry
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND trans_id = igatinv_voucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND voucher_code = igatinv_vchtype);
			igatinv_refno = (SELECT COALESCE(max(gatinv_refno), 0)+1 FROM public.gate_inward WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_company_id = igatinv_company_id AND gatinv_type = igatinv_type);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (igatinv_acc_year, igatinv_company_id, igatinv_vchtype, igatinv_voucher_no, voucherslno,
						igatinv_date, igatinv_refno, igatinv_date, igatinv_refno, 0, 100163, true, true,
						igatinv_user_id, igatinv_counter) RETURNING trans_id INTO igatinv_voucher_no;
						
			INSERT INTO public.gate_inward(
				gatinv_refno, gatinv_acc_year, gatinv_voucher_no, gatinv_company_id, gatinv_date, gatinv_type, gatinv_vchtype,
				gatinv_vehicle_no, gatinv_driver, gatinv_area_id, gatinv_vehtype, gatinv_systime, gatinv_user_id,
				gatinv_counter, gatinv_status, gatinv_completed, gatinv_cancelled, gatinv_transporter, gatinv_party_code,
				gatinv_remarks, gatinv_supervisor)
				VALUES (igatinv_refno, igatinv_acc_year, igatinv_voucher_no, igatinv_company_id, igatinv_date, igatinv_type, igatinv_vchtype,
						igatinv_vehicle_no, igatinv_driver, igatinv_area_id, igatinv_vehtype, NOW(), igatinv_user_id,
						igatinv_counter, true, false, false, igatinv_transporter, igatinv_party_code, igatinv_remarks, igatinv_supervisor);
		ELSE
			UPDATE public.gate_inward
				SET gatinv_vehicle_no = igatinv_vehicle_no, gatinv_transporter = igatinv_transporter, gatinv_party_code = igatinv_party_code,
					gatinv_area_id = igatinv_area_id, gatinv_driver = igatinv_driver, gatinv_remarks = igatinv_remarks, gatinv_supervisor = igatinv_supervisor
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				
			UPDATE public.stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END GROUP BY stock_id) SAL --AND godown_id = igatinv_godown_id
				WHERE stocks.acc_year = igatinv_acc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.delivery WHERE acc_year = igatinv_acc_year AND voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN godown_id = igatinv_godown_id ELSE godown_id > 0 END; -- AND godown_id = igatinv_godown_id;
			DELETE FROM public.gate_inward_dtl WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND CASE WHEN igatinv_godown_id > 0 THEN inwdtl_godown_id = igatinv_godown_id ELSE inwdtl_godown_id > 0 END; -- AND inwdtl_godown_id = igatinv_godown_id;
		END IF;
		
		FOREACH ixml in array xpath('//itemList', XMLPARSE(CONTENT ixml_data))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP	
				INSERT INTO public.gate_inward_dtl(
				inwdtl_inw_id, inwdtl_acc_year, inwdtl_voucher_no, inwdtl_refno, inwdtl_item_slno, inwdtl_item_id, inwdtl_unit_id,
				inwdtl_godown_id, inwdtl_qty, inwdtl_adj_qty, inwdtl_status, inwdtl_completed, inwdtl_canceled,
				inwdtl_return_qty, inwdtl_remarks, inwdtl_curr_stock)
				VALUES (igatinv_id, igatinv_acc_year, igatinv_voucher_no, igatinv_refno, 
					   ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
					   ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//godown_id/text()', batchxml))[1]::text)::integer,						
					   ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric, 0, true, false, false,
					   ((xpath('//return_qty/text()', ixml))[1]::text)::numeric,
					   (xpath('//remarks/text()', ixml))[1],
					   ((xpath('//stock_qty/text()', batchxml))[1]::text)::numeric);
					   
				saleqty = ((xpath('//dispatch_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				avail_stock = 0;
				
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END, STOCK.available_stock
					INTO stkarray, avail_stock
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by godown_id, stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid, SUM(stock) AS available_stock
							FROM public.stocks
							WHERE acc_year = igatinv_acc_year AND company_id = igatinv_company_id AND
						  		  godown_id = ((xpath('//godown_id/text()', batchxml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer) STOCK;
								  
				IF (saleqty > avail_stock)
				THEN
					RAISE EXCEPTION  '%1 ==> not having enough stock, available stock = %', (xpath('//item_name/text()', ixml))[1], avail_stock;
					RETURN;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE acc_year = igatinv_acc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = saleqty;
						saleqty = 0;
					ELSE
						balanceqty = temprow.stock;
						saleqty = saleqty - temprow.stock;
					END IF;
					
					UPDATE public.stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = igatinv_acc_year AND stock_id = temprow.stock_id;
						
					INSERT INTO public.delivery
						(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
						VALUES (igatinv_voucher_no, igatinv_acc_year, igatinv_date, igatinv_date, igatinv_company_id, igatinv_vchtype,
							   igatinv_refno, igatinv_refno, temprow.stock_id, temprow.godown_id, temprow.item_id, temprow.unit_id,
								-balanceqty, temprow.cost_price, temprow.cost_price, temprow.pur_price_wot, temprow.batch_no);
					
					EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;

		OPEN icursor FOR
		SELECT igatinv_refno AS gatinv_refno, igatinv_voucher_no AS voucher_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 16)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = igatinv_godown_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--undo complete inward
	THEN
		UPDATE public.gate_inward_dtl
			SET inwdtl_canceled = false, inwdtl_completed = false
			WHERE inwdtl_acc_year = igatinv_acc_year AND inwdtl_voucher_no = igatinv_voucher_no AND
			      inwdtl_item_id = igatinv_company_id AND inwdtl_unit_id = igatinv_godown_id;
				  
		UPDATE public.gate_inward
			SET gatinv_completed = false
				WHERE gatinv_acc_year = igatinv_acc_year AND gatinv_voucher_no = igatinv_voucher_no;
				  
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 18)	--select default driver
	THEN
		OPEN icursor FOR
		SELECT EMP.emp_id, EMP.emp_name
			FROM public.vehicle_list VEH
				 INNER JOIN public.employee_master EMP ON EMP.emp_id = VEH.driver_id
			WHERE VEH.vehicle_id = igatinv_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 19)	--select godown name
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_id = igatinv_godown_id;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fgate_inward(integer, bigint, bigint, character, bigint, integer, timestamp without time zone, integer, character varying, integer, integer, integer, character varying, integer, character varying, integer, integer, bigint, character varying, integer, character varying, boolean, character varying)
    OWNER TO postgres;
    
    
DROP FUNCTION public.fproduction;

CREATE OR REPLACE FUNCTION public.fproduction(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	iproduction_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iproduction_type character varying DEFAULT NULL::character varying,
	iproduction_refno character varying DEFAULT NULL::character varying,
	igodown_id integer DEFAULT NULL::integer,
	ioutput_godown_id integer DEFAULT NULL::integer,
	iemployee_id character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iproductxml character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$
DECLARE
	icursor 		refcursor DEFAULT 'cursor';
	voucherslno 	BIGINT;
	productionid	BIGINT;
	ixml           	XML;
	bomxml          XML;

	temprow         RECORD;
	stkarray        BIGINT[];
	bomqty          NUMERIC DEFAULT 0.0;
	balanceqty      NUMERIC DEFAULT 0.0;
	checkqty        NUMERIC DEFAULT 0.0;
	ALLSTOCK        BOOLEAN;	

BEGIN
	ALLSTOCK = (SELECT conf_value::boolean FROM configs WHERE conf_id = 69);

	IF (iflag = 1) --select products
	THEN		
		OPEN icursor FOR
		SELECT
			DISTINCT PRODUCT.product_id, PRODUCT.item_id, PRODUCT.unit_id,
			PRODUCT.packing_cost, PRODUCT.other_charge, UNIT.unit_desc, UNIT.unit_weight,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			TO_CHAR(CURRENT_DATE + (interval '1 Day') * ITEM.expiry_days, 'dd/MM/yyyy') AS expiry_date,
			STK.total_stock, RATE.sales_pricea, RATE.max_price
		FROM
			item_product_boms BOMS
			INNER JOIN item_products PRODUCT ON PRODUCT.product_id = BOMS.product_id
			INNER JOIN item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			LEFT JOIN LATERAL (
				SELECT SUM(STOCK.stock) AS total_stock
				FROM stocks STOCK
				WHERE STOCK.acc_year = iacc_year AND STOCK.item_id = PRODUCT.item_id AND STOCK.unit_id = PRODUCT.unit_id AND STOCK.godown_id = igodown_id AND CASE WHEN ALLSTOCK = TRUE THEN STOCK.acc_year = iacc_year ELSE STOCK.company_id = icompany_id END
		) AS STK ON true
		WHERE
			PRODUCT.status = true AND PRODUCT.is_active = true AND (CASE WHEN iproduction_refno = 'BOM' THEN BOMS.bom_item_id = ivoucher_no ELSE BOMS.product_id = ivoucher_no END)
			AND PRODUCT.product_id != ALL(string_to_array(iemployee_id, ',')::int[])
		ORDER BY
			PRODUCT.product_id;
		RETURN NEXT icursor;

	ELSIF(iflag = 2) --select rawmaterials
	THEN
		OPEN icursor FOR
		SELECT
			BOMS.bom_item_id, BOMS.bom_unit_id, (BOMS.bom_qty/PRODUCT.output_qty) AS bom_qty, 
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UNIT.unit_desc, BOMSTOCK.total_stock, RATE.cost_price, ITEM.allow_negative_stock
		FROM
			item_product_boms BOMS
			INNER JOIN item_master ITEM ON ITEM.item_id = BOMS.bom_item_id
			INNER JOIN units UNIT ON UNIT.unit_id = BOMS.bom_unit_id
			INNER JOIN item_products PRODUCT ON PRODUCT.product_id = BOMS.product_id
			INNER JOIN item_unit_rates RATE ON RATE.item_id = BOMS.bom_item_id AND RATE.unit_id = BOMS.bom_unit_id
			LEFT JOIN LATERAL (
				SELECT SUM(STOCK.stock) AS total_stock
				FROM public.stocks STOCK
				WHERE STOCK.acc_year = iacc_year AND STOCK.item_id = BOMS.bom_item_id AND
					  STOCK.unit_id = BOMS.bom_unit_id AND STOCK.godown_id = igodown_id AND
					  CASE WHEN ALLSTOCK = TRUE THEN STOCK.acc_year = iacc_year ELSE STOCK.company_id = icompany_id END
		) AS BOMSTOCK ON true
		WHERE
			BOMS.product_id = ivoucher_no
		ORDER BY
			BOMS.serial_id;
		RETURN NEXT icursor;

	ELSIF(iflag = 3) --packing insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 17);
			iproduction_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									   (SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, bill_amount, ledger_code, voucher_status, status, user_id, counter)
				VALUES (iacc_year, icompany_id, 17, voucherslno, iproduction_date, iproduction_refno,
						iproduction_date, iproduction_refno, 0, 100135, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.stock_id = post.stock_id;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = iproduction_date, bill_date = iproduction_date,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
				
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iproductxml))
		LOOP
			INSERT INTO public.production(
				voucher_no, acc_year, company_id, production_date, production_refno, production_godown,
				employee_id, production_type, item_slno, product_id, item_id, unit_id,
				production_qty, curr_stock, bom_cost, packing_charge, labour_charge, other_charge,
				cost_price, batch_no, batch_date, expiry_date, status, user_id, counter, remarks,
				sales_price, max_price, output_godown)
				VALUES (ivoucher_no, iacc_year, icompany_id, iproduction_date, iproduction_refno, igodown_id,
						string_to_array(iemployee_id, ',')::int[], iproduction_type,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//product_id/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//production_qty/text()', ixml))[1]::text)::numeric, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
						((xpath('//bom_cost/text()', ixml))[1]::text)::numeric, ((xpath('//packing_charge/text()', ixml))[1]::text)::numeric,
						((xpath('//labour_charge/text()', ixml))[1]::text)::numeric, ((xpath('//other_charge/text()', ixml))[1]::text)::numeric,
						0, (xpath('//batch_no/text()', ixml))[1],
						((xpath('//batch_date/text()', ixml))[1]::text)::date, ((xpath('//expiry_date/text()', ixml))[1]::text)::date,
						true, iuser_id, icounter, iremarks, ((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric, ioutput_godown_id) RETURNING production_id INTO productionid;
						
			FOREACH bomxml in array xpath('//MaterialList', ixml)
			LOOP
				bomqty = ((xpath('//bom_qty/text()', bomxml))[1]::text)::numeric;
				balanceqty = 0;
				SELECT
					CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
					INTO stkarray
					FROM (
						SELECT
							array_to_string(array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date), ',') AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND
								  CASE WHEN ALLSTOCK = TRUE THEN acc_year = iacc_year ELSE company_id = icompany_id END AND
								  godown_id = igodown_id AND
								  item_id = ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer AND
								  unit_id = ((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer
						) STOCK;
						
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						(SELECT ivoucher_no, iacc_year, iproduction_date, icompany_id, iproduction_refno,
								igodown_id, ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
								((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer, 0,
								cost_price, sales_pricea, max_price, cost_wot, 0
							   FROM public.item_unit_rates
							   WHERE item_id = ((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer AND unit_id = ((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer)
							   RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT * FROM stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (bomqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = bomqty;
						bomqty = 0;
					ELSE
						balanceqty = temprow.stock;
						bomqty = bomqty - temprow.stock;
					END IF;
					
					INSERT INTO public.production_consumption
						(acc_year, production_id, voucher_no, mat_lineno, cons_mat_id, cons_mat_unit,
						 mat_norm_qty, mat_cons_qty, mat_cons_cost, mat_stock_bal, mat_stock_data, status)
						VALUES (iacc_year, productionid, ivoucher_no, ((xpath('//mat_bom_id/text()', ixml))[1]::text)::integer, 
								((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
								((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer,
								((xpath('//mat_norm_qty/text()', bomxml))[1]::text)::numeric,
								balanceqty, temprow.cost_price, ((xpath('//mat_stock_bal/text()', bomxml))[1]::text)::numeric,
								temprow.stock_id, true);
								
					UPDATE public.stocks
						SET stock = (stock - balanceqty)
						WHERE acc_year = iacc_year AND stock_id = temprow.stock_id;
						
					EXIT WHEN bomqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
		
		--update production item cost price
		UPDATE public.production
			SET cost_price = ((CONS.mat_cost/production.production_qty) + coalesce(production.packing_charge,0) + coalesce(production.other_charge,0))::decimal(15,2)
			FROM (SELECT mat_lineno, SUM(mat_cons_qty*mat_cons_cost) AS mat_cost FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY mat_lineno) CONS
			WHERE production.product_id = CONS.mat_lineno;
		
		/*UPDATE public.stocks
			SET stock = (stock - CONS.mat_cons_qty)
			FROM (SELECT mat_stock_data, SUM(mat_cons_qty) AS mat_cons_qty FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY mat_stock_data) CONS
			WHERE stocks.stock_id = CONS.mat_stock_data;*/
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -CONS.mat_cons_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		public.production_consumption CONS
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = CONS.mat_stock_data
				WHERE
					CONS.acc_year = iacc_year AND CONS.voucher_no = ivoucher_no);
					
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, expiry_date, stock_recd)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, icompany_id, PD.production_id, PD.production_refno,
			 	PD.output_godown, PD.item_id, PD.unit_id, PD.production_qty, PD.cost_price, PD.cost_price,
			 	PD.cost_price, PD.cost_price, 0, 0,
			 	round((PD.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PD.batch_date, PD.batch_no, PD.expiry_date, 0
				FROM public.production PD
			 		 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		 INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		IF EXISTS (SELECT 1 FROM public.companys WHERE comp_id = icompany_id AND price_fixing != 'Do not Update When Purchase')
		THEN
			UPDATE public.item_unit_rates
				SET cost_price = production.cost_price
				FROM public.production
				WHERE item_unit_rates.item_id = production.item_id AND item_unit_rates.unit_id = production.unit_id AND production.acc_year = iacc_year AND production.voucher_no = ivoucher_no;
		END IF;
					
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PD.production_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
			 	FROM public.production PD			 	
			 		 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.voucher_no = PD.voucher_no AND STK.pur_data = PD.production_id
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
				
		--STOCK DATA VERIFICATION
		SELECT SUM(coalesce(production_qty,0)) INTO bomqty
			FROM public.production
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		SELECT SUM(coalesce(mat_cons_qty,0)) INTO checkqty
			FROM public.production_consumption
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
		SELECT SUM(coalesce(DEL.item_qty,0)) INTO balanceqty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
		IF (coalesce(bomqty - checkqty,0) != coalesce(balanceqty,0))
		THEN
			RAISE EXCEPTION  'Production Qty: %, Consumption Qty: %, Delivery Qty: %', bomqty, checkqty, balanceqty;
			RETURN;
		END IF;				
					
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, iproduction_refno AS production_refno, (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 27) AS print_sticker;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 4) --select production items
	THEN
		OPEN icursor FOR
		SELECT
			PRDN.item_id, PRDN.unit_id, SUM(PRDN.production_qty) AS production_qty, PRDN.batch_no,
			PRDN.batch_date, PRDN.expiry_date, PRDN.bom_cost, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
			PRDN.product_id, PRDN.curr_stock, UNIT.unit_desc, UNIT.unit_weight, PRDN.sales_price, PRDN.max_price,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name
			FROM
				production PRDN
				INNER JOIN item_master ITEM ON ITEM.item_id = PRDN.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRDN.unit_id
			WHERE
				PRDN.acc_year = iacc_year AND PRDN.voucher_no = ivoucher_no
			GROUP BY
				PRDN.item_id, PRDN.unit_id, PRDN.batch_no, PRDN.batch_date,
				PRDN.expiry_date, PRDN.bom_cost, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
				PRDN.product_id, PRDN.curr_stock, ITEM.item_tname, ITEM.item_ename,
				UNIT.unit_desc, UNIT.unit_weight, PRDN.item_slno, PRDN.sales_price, PRDN.max_price
			ORDER BY
				PRDN.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) --select BOM
	THEN
		OPEN icursor FOR
		SELECT
			CONS.mat_lineno, CONS.cons_mat_id, CONS.cons_mat_unit, CONS.mat_norm_qty, SUM(CONS.mat_cons_qty) AS mat_cons_qty,
			CONS.mat_stock_bal, UNIT.unit_desc, RATE.cost_price,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, ITEM.allow_negative_stock
			FROM
				production_consumption CONS
				INNER JOIN item_master ITEM ON ITEM.item_id = CONS.cons_mat_id
				INNER JOIN units UNIT ON UNIT.unit_id = CONS.cons_mat_unit
				INNER JOIN item_unit_rates RATE ON RATE.item_id = CONS.cons_mat_id AND RATE.unit_id = CONS.cons_mat_unit
			WHERE
				CONS.acc_year = iacc_year AND CONS.voucher_no = ivoucher_no
			GROUP BY
				CONS.mat_lineno, CONS.cons_mat_id, CONS.cons_mat_unit, CONS.mat_norm_qty, CONS.mat_stock_bal,
				ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, RATE.cost_price, CONS.production_id, ITEM.allow_negative_stock
			ORDER BY
				CONS.production_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) --select production
	THEN
		OPEN icursor FOR
		SELECT
			PRODN.voucher_no, PRODN.production_refno, PRODN.production_date, PRODN.production_godown, PRODN.output_godown,
			PRODN.production_type, PRODN.employee_id, PRODN.company_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE concat(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(PRODN.employee_id) ) AS employee_name
			FROM
				production PRODN
			WHERE
				PRODN.acc_year = iacc_year AND PRODN.voucher_no = ivoucher_no
			LIMIT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 7) --remove
	THEN
		UPDATE production_consumption SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE production SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.stock_id = post.stock_id;
		DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF(iflag = 9) --repack insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 17);
			iproduction_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									   (SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, bill_amount, ledger_code, voucher_status, status, user_id, counter)
				VALUES (iacc_year, icompany_id, 17, voucherslno, iproduction_date, iproduction_refno,
						iproduction_date, iproduction_refno, 0, 100135, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			UPDATE stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.stock_id = post.stock_id;
			DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE acc_voucher_header
				SET	voucher_date = iproduction_date, bill_date = iproduction_date,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iproductxml))
		LOOP
			bomqty = ((xpath('//production_qty/text()', ixml))[1]::text)::numeric;
			balanceqty = 0;
			SELECT
				CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
				INTO stkarray
				FROM (
					SELECT
						array_to_string(array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date), ',') AS stock_id,
						max(stock_id ORDER BY stock_date) AS max_stockid
						FROM
							stocks
						WHERE
							acc_year = iacc_year AND company_id = icompany_id AND godown_id = igodown_id AND
							item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
							unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer
					) STOCK;
					
			FOR temprow IN
        		SELECT * FROM stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    		LOOP
				IF (bomqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
				THEN
					balanceqty = bomqty;
					bomqty = 0;
				ELSE
					balanceqty = temprow.stock;
					bomqty = bomqty - temprow.stock;
				END IF;
				
				INSERT INTO public.production(
					voucher_no, acc_year, company_id, production_date, production_refno, production_godown,
					employee_id, production_type, item_slno, product_id, item_id, unit_id,
					production_qty, stock_data, curr_stock, bom_cost, packing_charge, labour_charge, other_charge,
					cost_price, batch_no, batch_date, expiry_date, status, user_id, counter, remarks, sales_price, max_price)
					VALUES (ivoucher_no, iacc_year, icompany_id, iproduction_date, iproduction_refno, igodown_id,
							string_to_array(iemployee_id, ',')::int[], iproduction_type,
							((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//product_id/text()', ixml))[1]::text)::integer,
							((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							balanceqty, temprow.stock_id, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
							((xpath('//bom_cost/text()', ixml))[1]::text)::numeric, ((xpath('//packing_charge/text()', ixml))[1]::text)::numeric,
							((xpath('//labour_charge/text()', ixml))[1]::text)::numeric, ((xpath('//other_charge/text()', ixml))[1]::text)::numeric,
							((xpath('//cost_price/text()', ixml))[1]::text)::numeric, (xpath('//batch_no/text()', ixml))[1],
							((xpath('//batch_date/text()', ixml))[1]::text)::date, ((xpath('//expiry_date/text()', ixml))[1]::text)::date,
							true, iuser_id, icounter, iremarks, ((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
						   ((xpath('//max_price/text()', ixml))[1]::text)::numeric) RETURNING production_id INTO productionid;
				EXIT WHEN bomqty = 0;
			END LOOP;
			
			FOREACH bomxml in array xpath('//MaterialList', ixml)
			LOOP
				INSERT INTO public.production_consumption
					(acc_year, production_id, voucher_no, mat_lineno, cons_mat_id, cons_mat_unit,
					mat_norm_qty, mat_cons_qty, mat_cons_cost, mat_stock_bal, status)
					VALUES (iacc_year, productionid, ivoucher_no, ((xpath('//mat_bom_id/text()', ixml))[1]::text)::integer,
							((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
							((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer,
							((xpath('//mat_norm_qty/text()', bomxml))[1]::text)::numeric,
							((xpath('//bom_qty/text()', bomxml))[1]::text)::numeric,
							((xpath('//mat_cons_cost/text()', bomxml))[1]::text)::numeric,
							((xpath('//mat_stock_bal/text()', bomxml))[1]::text)::numeric, true);
			END LOOP;
		END LOOP;
		
		--minus stock
		UPDATE stocks
			SET stock = (stock - PRODN.production_qty)
			FROM (SELECT stock_data, SUM(production_qty) AS production_qty FROM production WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_data) PRODN
			WHERE stocks.stock_id = PRODN.stock_data;
			
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -PROD.production_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		production PROD
					INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PROD.stock_data
				WHERE
					PROD.acc_year = iacc_year AND PROD.voucher_no = ivoucher_no);
				
		--plus stock
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot)
			(SELECT
				ivoucher_no, iacc_year, iproduction_date, icompany_id, PD.consumption_serial_id,
			 	iproduction_refno, igodown_id, PD.cons_mat_id, PD.cons_mat_unit, PD.mat_cons_qty,
			 	PD.mat_cons_cost, PD.mat_cons_cost, PD.mat_cons_cost, PD.mat_cons_cost, 0, 0, 0
				FROM
					production_consumption PD
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no);
					
		INSERT INTO public.delivery
			(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, iproduction_date, iproduction_date, icompany_id, 17, iproduction_refno,
			 	iproduction_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PROD.mat_cons_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		production_consumption PROD
					INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.voucher_no = ivoucher_no AND STK.pur_data = PROD.consumption_serial_id
				WHERE
					PROD.acc_year = iacc_year AND PROD.voucher_no = ivoucher_no);

		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iproduction_refno AS production_refno, false AS print_sticker;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fproduction(integer, bigint, character varying, integer, timestamp without time zone, character varying, character varying, integer, integer, character varying, integer, character varying, character varying, character varying, boolean)
    OWNER TO postgres;

ALTER TABLE IF EXISTS public.production
    ADD COLUMN output_godown integer;
    
DROP FUNCTION public.fsalesorder;

CREATE OR REPLACE FUNCTION public.fsalesorder(
	iflag integer,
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
	ilog_remarks character varying DEFAULT NULL::character varying,
	iquick_del boolean DEFAULT NULL::boolean,
	imerge_voucher character varying DEFAULT NULL::character varying)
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
			CUST.cust_id, CUST.area_id, CON.contract_id, CUST.cust_type, CUST.freight_charge, CUST.cooly, CUST.unloading_charge, CUST.overdue_billing, CUST.cust_phone1,
			CUST.allow_promotion, CUST.allow_loyalty, CUST.price_level, CUST.debit_allowed, CUST.allow_discount, concat((CURRENT_DATE - CUST.billed_date),' days : ', to_char(CUST.billed_date, 'dd/MM/yy')) AS billed_date,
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
						WHERE acc_year = iacc_year AND ledger_code = iso_cust_id AND status = true AND
							  CASE WHEN ienable_loyalty = true THEN company_id > 0 ELSE company_id = icompany_id END
						GROUP BY origin_voucher, bill_date, due_date
				) RB ON true
				LEFT JOIN (
					SELECT contract_id FROM public.contracts WHERE customer_id = iso_cust_id AND active_status = true AND status = true LIMIT 1
				) CON ON true
			WHERE
				CUST.cust_id = iso_cust_id
			GROUP BY
				CUST.cust_tname, CUST.cust_ename, CUST.cust_tadd1, CUST.cust_tadd2, CUST.cust_tadd3,
				AREA.distance_km, CUST.cust_eadd1, CUST.cust_eadd2, CUST.cust_eadd3, CUST.cust_id,
				CUST.area_id, CUST.cust_type, CON.contract_id, CUST.freight_charge, CUST.cooly, CUST.unloading_charge,
				CUST.allow_promotion, CUST.allow_loyalty, CUST.overdue_billing, CUST.price_level,
				CUST.debit_allowed, CUST.allow_discount, CUST.debit_limit, CUST.bills_limit, CUST.billed_date;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item details
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.allow_negative_so, UNIT.decimal_count,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iprice_level = 1 THEN RATE.sales_pricea
				 WHEN iprice_level = 2 THEN RATE.sales_priceb
				 WHEN iprice_level = 3 THEN RATE.sales_pricec
				 WHEN iprice_level = 4 THEN RATE.sales_priced
				 WHEN iprice_level = 5 THEN RATE.max_price
				 WHEN iprice_level = 6 THEN RATE.min_price
				 WHEN iprice_level = 7 THEN RATE.cost_price END AS sales_price,
			COALESCE(STOCK.stock, 0) - COALESCE(PENDING.order_qty, 0) AS stock,
			(REORDER.min_level - STOCK.stock) AS reorder_qty, QWS.json_qws
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN iorder_id > 0 THEN iorder_id ELSE RATE.godown_id END)
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT SUM(item_qty-item_del_qty) AS order_qty
						FROM public.sales_order_details
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND so_completed = false AND so_canceled = false
				) PENDING ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT min_level FROM public.item_reorders WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id LIMIT 1
				) REORDER ON TRUE
				LEFT JOIN LATERAL (
					SELECT json_agg(x.jsdata ORDER BY cast(x.jsdata->>'price_level' as integer), cast(x.jsdata->>'start_qty' as numeric)) AS json_qws FROM (
						SELECT json_build_object('price_level', price_level, 'start_qty', start_qty, 'sales_price', sales_price) AS jsdata
							FROM public.master_qtywise_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id
						UNION ALL
						SELECT json_array_elements(json_build_array(json_build_object('price_level', 1, 'start_qty', 0, 'sales_price', sales_pricea),
																	json_build_object('price_level', 2, 'start_qty', 0, 'sales_price', sales_priceb),
										   							json_build_object('price_level', 3, 'start_qty', 0, 'sales_price', sales_pricec),
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced),
																    json_build_object('price_level', 5, 'start_qty', 0, 'sales_price', max_price),
																    json_build_object('price_level', 6, 'start_qty', 0, 'sales_price', min_price),
																    json_build_object('price_level', 7, 'start_qty', 0, 'sales_price', cost_price)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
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
		SELECT PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_item_settings, PS.ps_apl_taxable,
				PS.ps_min_qty, PS.is_coupon, array_to_string(PS.ps_customers, ',') AS ps_customers,
				array_to_string(array_agg(PI.promotion_item order by PI.serial_id), ',') AS promotion_item, 
				array_to_string(array_agg(PI.promotion_uom order by PI.serial_id), ',') AS promotion_uom,
				array_to_string(array_AGG(PI.disc_qty order by PI.serial_id), ',') AS promotion_disc
			FROM public.promotion_schemes PS
				 LEFT JOIN public.promotion_items PI ON PI.ps_id = PS.ps_id
			WHERE PS.ps_active = true
			GROUP BY PS.ps_id, PS.ps_name, PS.ps_type, PS.ps_start, PS.ps_end, PS.ps_cust_settings, PS.ps_customers,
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
		SELECT WOD.item_id, WOD.unit_id, WOD.order_qty, WOD.order_price, WOD.max_price, WOD.disc_perc, WOD.disc_qty,
			   WOD.disc_amount, WOD.detail_id, WOD.promo_flag, WOD.order_id
			FROM public.web_order_detail WOD				
				 INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id
			WHERE WOD.order_id = iorder_id AND WOD.status = true
			ORDER BY ITEM.item_comp_id, WOD.detail_id;
		RETURN NEXT icursor;
																					   
	ELSIF (iflag = 9)	--insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT
				COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 12 AND status = true;
				
			SELECT 
				COALESCE(max(so_no),0)+1 INTO iso_no
				FROM public.sales_orders
				WHERE acc_year = iacc_year;
				
			iso_refno = concat('So/', iso_no);
			
			UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(imerge_voucher,',')::integer[]);
			UPDATE public.sales_orders SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(imerge_voucher,',')::integer[]);
			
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
			salesman_id, enable_loading, enable_unloading, enable_freight, enable_loyalty, enable_promotion, items_count,
			bags_count, gross_amt, item_disc_amt, sch_disc_amt, bill_sch_disc, item_tax_amt, cess_amt,
			item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge, round_off,
			payable_amt, print_count, so_completed, so_canceled, status, user_id, counter, remarks, total_weight,
			packed_by, quick_del, delivery_status)
			VALUES (ivoucher_no, iacc_year, icompany_id, iso_no, iso_refno, iso_date, idelivery_date,
					iso_cust_id, icust_name, icust_place, icust_phone, iorder_id, iorder_date, iprice_level,
					string_to_array(isalesman_id,',')::int[], ienable_loading, ienable_unloading, ienable_freight, ienable_loyalty,
					ienable_promotion, iitems_count, ibags_count, igross_amt, iitem_disc_amt, iitem_sch_disc,
					ibill_sch_disc, iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, icash_disc_perc,
					icash_disc_amt, ifree_disc_amt, iother_charge, iround_off, ipayable_amt, iprint_count,
					false, false, true, iuser_id, icounter, iremarks, itotal_weight,
					string_to_array(ipacked_by,',')::int[], iquick_del, true)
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
				status, so_canceled, so_completed, remarks, supply_qty)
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
						true, false, false, (xpath('//remarks/text()', ixml))[1], null);
		END LOOP;
		
		UPDATE public.web_orders SET completed = true WHERE order_id = iorder_id;
		UPDATE public.web_order_detail SET completed = true WHERE order_id = iorder_id;
		
		--salesman commission
		IF EXISTS (SELECT 1 FROM public.configs WHERE conf_id = 40 AND conf_value = 'Yes')
		THEN
			PERFORM public.fsalesman_commision(1, iacc_year, 'SO', ivoucher_no);
		END IF;
				
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iso_no AS order_no, iorder_id AS order_id, CASE WHEN (active_status AND auto_sms) THEN true ELSE false END AS auto_sms FROM sms_settings WHERE sms_id = 1;
		RETURN NEXT icursor;
																				 
	ELSIF (iflag = 10)	--select so
	THEN
		OPEN icursor FOR
		SELECT
			SO.*, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, USR.user_name,
			(SELECT CASE WHEN SO.salesman_id IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN SO.packed_by IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name
			FROM public.sales_orders SO
				 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
				 INNER JOIN public.users_list USR ON USR.user_id = SO.user_id
			WHERE SO.acc_year = iacc_year AND SO.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 11)	--so detail
	THEN
		OPEN icursor FOR
		SELECT SOD.*, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			   ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name
			FROM public.sales_order_details SOD
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = SOD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				 INNER JOIN public.godowns GDN ON GDN.godown_id = SOD.godown_id
			WHERE SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no
			ORDER BY SOD.so_det_id;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 12)	--cancel so
	THEN
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user, deleted_counter)
			(SELECT acc_year, voucher_no, 12, so_date, so_refno, payable_amt, so_cust_id, current_date, iremarks, user_id, iuser_id, icounter
				FROM public.sales_orders
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);	
				
		UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.sales_orders SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING so_refno INTO iso_refno;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>23, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>iso_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
																									 
	ELSIF (iflag = 13)	--cancel so item
	THEN
		UPDATE public.sales_order_details SET so_completed = true, so_canceled = true WHERE acc_year = iacc_year AND so_det_id = ivoucher_no RETURNING so_id INTO iorder_id;
		UPDATE public.sales_orders
			SET so_completed = CASE WHEN SOD.items_count > 0 THEN false ELSE true END,
				del_items_count = SOD.items_count
			FROM (
				SELECT COUNT(*) AS items_count
					FROM public.sales_order_details
					WHERE acc_year = iacc_year AND so_canceled = false AND so_completed = false AND so_id = iorder_id
				) SOD
			WHERE sales_orders.acc_year = iacc_year AND sales_orders.so_id = iorder_id;
		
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
		SELECT ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, SUM(STK.stock) AS stock
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITEM.item_id AND CASE WHEN iso_cust_id > 0 THEN RAT.unit_id = iso_cust_id ELSE RAT.unit_slno = 0 END
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RAT.unit_id
				 LEFT JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.item_id = ITEM.item_id AND STK.unit_id = RAT.unit_id --AND STK.company_id = icompany_id
			WHERE ITEM.item_id = ivoucher_no
			GROUP BY ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 17)	--so check sheet
	THEN
		SELECT so_no, delivery_status, so_completed, so_canceled INTO temprow
			FROM public.sales_orders
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		UPDATE public.sales_orders
			SET delivery_status = true
			WHERE acc_year = iacc_year AND so_no = ivoucher_no;
			
		OPEN icursor FOR
		SELECT temprow.so_no, temprow.delivery_status, temprow.so_completed, temprow.so_canceled;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 18)	--so uncheck sheet
	THEN
		UPDATE public.sales_orders SET delivery_status = false WHERE acc_year = iacc_year;
			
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
		SELECT  PICK.*, VEH.vehicle_no,
				(SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(PICK.loadman_id) ) AS loadman_name,
				(SELECT emp_name FROM employee_master WHERE emp_id = PICK.driver_id) AS driver_name,
				(SELECT emp_name FROM employee_master WHERE emp_id = PICK.supervisor_id) AS supervisor_name	
			FROM public.sales_order_picklist PICK
				 LEFT JOIN public.vehicle_list VEH ON VEH.vehicle_id = PICK.vehicle_id
			WHERE PICK.picklist_id = iorder_id;
			
		DELETE FROM public.sales_order_picklist WHERE picklist_id = iorder_id;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21)	--select contract items
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, item_qty FROM public.contract_items WHERE contract_id = iso_cust_id ORDER BY item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 22)	--sales order list (tree widget)
	THEN
		OPEN icursor FOR
		SELECT
			SAL.*, MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
			CONCAT(CASE WHEN (SAL.debit_limit > 0 AND (SAL.debit_limit - SUM(RB.balance) - SAL.item_value) < 0) THEN 'Credit Limit Reached ' END,
				   CASE WHEN (SAL.bills_limit > 0 AND (SAL.bills_limit - COUNT(RB.*) filter (where RB.balance > 0) - 1) < 0) THEN 'Bill Limit Reached' END) AS cust_log
			FROM (
				SELECT SO.voucher_no, SO.so_id, SO.so_date, SO.billed_date, SO.so_no, SO.so_cust_id, SO.remarks, SO.print_count, SO.quick_del,
					   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.debit_limit, CUST.bills_limit,			   		  				
					   SOD.items_count, SOD.item_weight, SOD.item_value, SOD.rate_count,
					   CASE WHEN SOD.big_count = SOD.items_count THEN 'Packed' WHEN SO.packed_by != null THEN 'Packed' ELSE 'Pending' END AS packing,
					   CASE WHEN SO.billed_date IS NULL THEN 'Fresh' ELSE 'Pending' END AS order_status			   		
					FROM public.sales_orders SO
		 		 		 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
						 INNER JOIN LATERAL (
						 	SELECT SOD.voucher_no, COUNT(SOD.*) AS items_count, SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * UNIT.unit_weight)::decimal(15,2) AS item_weight,
							       SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * SOD.item_rate)::decimal(15,2) AS item_value,
								   COUNT(SOD.*) filter (where IUR.big_unit = true) AS big_count,
							 	   COUNT(SOD.*) filter (where SOD.item_rate != SOD.selling_price) AS rate_count
								FROM public.sales_order_details SOD
									 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SOD.item_id AND IUR.unit_id = SOD.unit_id
								 	 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
								 WHERE SOD.acc_year = iacc_year AND SOD.so_completed = false AND
							 		   CASE WHEN iso_no > 0 THEN SOD.item_id = iso_no ELSE SOD.status = true END
								 GROUP BY SOD.voucher_no
							 ) SOD ON SOD.voucher_no = SO.voucher_no
					WHERE SO.acc_year = iacc_year AND SO.status = true AND SO.so_completed = false AND SO.so_canceled = false AND
				  		  CASE WHEN iso_cust_id > 0 THEN SO.so_cust_id = iso_cust_id ELSE SO.status = true END AND
				  		  CASE WHEN ienable_freight = true THEN SO.quick_del = true ELSE SO.status = true END AND				  
				  		  CASE WHEN iso_refno = 'Pending' THEN SO.billed_date IS NOT NULL ELSE SO.status = true END AND
				  		  CASE WHEN icust_name != '' THEN CUST.area_id = ANY(string_to_array(icust_name,',')::integer[]) ELSE SO.status = true END
					ORDER BY SO.so_date DESC) SAL
			LEFT JOIN LATERAL (
				SELECT origin_voucher, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = SAL.so_cust_id
					GROUP BY origin_voucher, bill_date
			) RB ON true
			GROUP BY SAL.voucher_no, SAL.so_id, SAL.so_date, SAL.billed_date, SAL.so_no, SAL.so_cust_id, SAL.quick_del,
					 SAL.cust_ename, SAL.cust_eadd2, SAL.cust_tname, SAL.cust_tadd2, SAL.cust_phone1, SAL.debit_limit, SAL.bills_limit,
			   		 SAL.order_status, SAL.items_count, SAL.item_weight, SAL.item_value, SAL.packing, SAL.remarks, SAL.print_count, SAL.rate_count
			ORDER BY SAL.billed_date DESC, SAL.so_no DESC;
		RETURN NEXT icursor;
	
	ELSIF (iflag = 23)	--so management
	THEN
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT iitemsxml))
		LOOP
			UPDATE public.sales_order_details
				SET item_rate = ((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					supply_qty = CASE WHEN (xpath('//supply_qty/text()', ixml))[1]::text = '' THEN null ELSE ((xpath('//supply_qty/text()', ixml))[1]::text)::numeric END
				WHERE so_det_id = ((xpath('//so_det_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 24)	--items order vs customer
	THEN
		OPEN icursor FOR
		SELECT SOD.so_det_id, CUST.cust_id, CUST.cust_tname, CUST.cust_ename, CUST.cust_tadd2, CUST.cust_eadd2, CUST.cust_phone1,
			   (SOD.item_qty-SOD.item_del_qty) AS pending, SOD.supply_qty, SOD.item_rate
			FROM public.sales_order_details SOD
		 		 inner join public.sales_orders SO ON SO.voucher_no = SOD.voucher_no
		 		 inner join public.customers CUST ON CUST.cust_id = SO.so_cust_id
			WHERE SOD.acc_year = iacc_year AND SO.acc_year = iacc_year AND SO.voucher_no = ANY(string_to_array(iso_refno,',')::bigint[]) AND
				  SOD.so_completed = false  AND SOD.item_id = iso_no AND SOD.unit_id = iso_cust_id
			ORDER BY CUST.area_id, CUST.sort_order;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 25)	--order items for modification
	THEN
		OPEN icursor FOR
		SELECT SOD.item_id, SOD.unit_id, SOD.so_det_id, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, UNIT.unit_weight,
			   SOD.item_qty AS order_qty, (SOD.item_qty - SOD.item_del_qty) AS item_qty, SOD.supply_qty, SOD.item_rate, SOD.max_price,
			   SUM(STK.stock) AS stock, (SOD.item_rate - SOD.selling_price) AS diff
			FROM public.sales_order_details SOD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SOD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
				 LEFT JOIN public.stocks STK ON STK.item_id = SOD.item_id AND STK.unit_id = SOD.unit_id AND STK.acc_year = iacc_year
			WHERE SOD.acc_year = iacc_year AND SOD.voucher_no = ivoucher_no AND SOD.so_completed = false
			GROUP BY SOD.item_id, SOD.unit_id, SOD.so_det_id, ITM.item_tname, ITM.item_ename, UNIT.unit_desc, UNIT.unit_weight,
			   		 SOD.item_qty, SOD.item_del_qty, SOD.supply_qty, SOD.item_rate, SOD.max_price, SOD.item_slno, SOD.selling_price			
			ORDER BY SOD.item_slno;
			
	ELSIF (iflag = 26)	--area tree
	THEN
		OPEN icursor FOR
		SELECT CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name, COUNT(SO.*) AS so_count,
			   --(SUM(SOD.item_weight)/25)::DECIMAL(15,2) AS so_count,
			   (SUM(SOD.item_weight)/1000)::DECIMAL(15,2) AS so_weight
		FROM public.sales_orders SO	
			 INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
			 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			 INNER JOIN public.city_master CITY ON CITY.city_id = AREA.city_id
			 INNER JOIN LATERAL (
				SELECT SOD.voucher_no, SUM((SOD.item_qty - SOD.item_del_qty) * UNIT.unit_weight) AS item_weight
					FROM public.sales_order_details SOD
				 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SOD.unit_id
					WHERE SOD.acc_year = iacc_year AND SOD.status = true AND SOD.so_completed = false AND
				 		  CASE WHEN iso_no > 0 THEN SOD.item_id = iso_no ELSE SOD.status = true END
					GROUP BY SOD.voucher_no
			) SOD ON SOD.voucher_no = SO.voucher_no
		WHERE SO.acc_year = iacc_year AND SO.status = true AND SO.so_completed = false AND SO.so_canceled = false
		GROUP BY CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name
		ORDER BY CITY.city_order, AREA.area_sort;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 27)		--merge orders
	THEN
		OPEN icursor FOR
		SELECT item_id, unit_id, SUM(item_qty - item_del_qty) AS item_qty, item_rate, item_disc_perc, item_disc_qty
			FROM public.sales_order_details
			WHERE acc_year = iacc_year AND voucher_no = ANY(string_to_array(iso_refno,',')::integer[]) AND so_completed = false AND status = true
			GROUP BY item_id, unit_id, item_rate, item_disc_perc, item_disc_qty
			ORDER BY item_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 28)		--delivery status
	THEN
		IF (ienable_loading = true)
		THEN
			OPEN icursor FOR
			SELECT delivery_status, delivery_notes FROM public.sales_orders WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			RETURN NEXT icursor;
		ELSE
			UPDATE public.sales_orders
				SET delivery_status = (CASE WHEN delivery_status = true THEN false ELSE true END), delivery_notes = iremarks
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		END IF;
	
		
	ELSIF (iflag = 29)	--get actual weight
	THEN
		OPEN icursor FOR
		SELECT SUM(order_weight)::decimal(15,0) AS actual_weight FROM (
			SELECT SOD.item_id, SOD.unit_id,
	   			CASE WHEN coalesce(STK.stock,0) <= SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)))
	   	 			 THEN STK.stock * UNIT.unit_weight
					 ELSE SUM(coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) * UNIT.unit_weight)::decimal(15,2) END AS order_weight
				FROM public.sales_order_details SOD
		 			 inner join public.units UNIT ON UNIT.unit_id = SOD.unit_id
		 			 left join lateral (
			 			select sum(stock) as stock from public.stocks where acc_year = iacc_year AND item_id = SOD.item_id AND unit_id = SOD.unit_id
		 			 ) STK on true
			WHERE SOD.acc_year = iacc_year AND SOD.so_completed = false AND SOD.status = true AND
		  		  SOD.voucher_no = ANY(string_to_array(icust_name,',')::bigint[])
			GROUP BY SOD.item_id, SOD.unit_id, STK.stock, UNIT.unit_weight
			HAVING STK.stock > 0
		) ORD;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 30)		--quick delivery status
	THEN
		UPDATE public.sales_orders
			SET quick_del = (CASE WHEN quick_del = true THEN false ELSE true END)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 31)	--select for way bill print
	THEN
		OPEN icursor FOR
		SELECT COMP.comp_name, COUNT(SAL.*) AS bill_count, string_agg(SAL.voucher_no::text,',') AS bill_voucher
			FROM public.sales SAL
		 		 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ANY(string_to_array(icust_name,',')::integer[]) AND SAL.status = true
			GROUP BY COMP.comp_id, COMP.comp_name
			ORDER BY COMP.comp_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;

INSERT INTO public.menu_widgets(widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text) VALUES (282, 566, $$lblQuickAddMobileNo$$, NULL, false, $$Mobile No (Quick Add)$$, NULL);


DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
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
    VOLATILE PARALLEL UNSAFE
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val)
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
					 	salesman_id, remarks, status, price_level, service_item, selling_wot, cost_wot)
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
								CASE WHEN (((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1) THEN temprow.pur_price_wot WHEN (mastercost = false) THEN temprow.pur_price_wot ELSE ((xpath('//cost_wot/text()', ixml))[1]::text)::numeric END);
								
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
				ELSE true END AS allow_negative_stock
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
				ITEM.item_ename, UNIT.unit_desc, UNIT.decimal_count, SD.item_slno, SD.price_level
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


DROP FUNCTION public.fsticker_printing;
CREATE OR REPLACE FUNCTION public.fsticker_printing(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	iunit_id integer DEFAULT NULL::integer,
	ibarcodeno character varying DEFAULT NULL::character varying,
	idesign integer DEFAULT NULL::integer,
	idetailxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;

BEGIN
	IF (iflag = 1) --sticker designs
	THEN
		OPEN icursor FOR
		SELECT design_id, design_name FROM public.sticker_configuration WHERE status = true ORDER BY design_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) --design detail
	THEN
		OPEN icursor FOR
		SELECT stickers_row, design_prn, cost_code FROM public.sticker_configuration WHERE design_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select item
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_id, RATE.unit_id, ITEM.item_code, ITEM.item_tname, ITEM.item_ename,
			ITEMGROUP.item_group_name, ITEMBRAND.category_name, UNIT.unit_desc, ITEM.batch_config,
			RATE.cost_price, RATE.sales_pricea, RATE.sales_priceb, RATE.max_price, UNIT.unit_weight, STOCK.stock_qty,
			'' AS sup_short, '' AS sup_name, '' AS batch_no, '' AS serial_no, '' AS sticker_count,
			to_char(current_date, 'dd/MM/yy') AS batch_date, to_char(current_date + ITEM.expiry_days, 'dd/MM/yy') AS expiry_date,
			CASE WHEN EAN.ean_code IS NULL THEN CONCAT('V', LPAD(ITEM.item_id::text, 6, '0')) ELSE EAN.ean_code END AS item_eancode,
			ITEM.expiry_days
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id --AND CASE WHEN iunit_id = 0 THEN RATE.unit_slno = 0 ELSE RATE.unit_id = iunit_id END
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_group_master ITEMGROUP ON ITEMGROUP.item_group_id = ITEM.item_group_id
				INNER JOIN public.item_categories ITEMBRAND ON ITEMBRAND.category_id = ITEM.item_category
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id ORDER BY ean_id ASC LIMIT 1
				) EAN ON true
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock_qty
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = RATE.item_id AND unit_id = RATE.unit_id
			) STOCK ON true
			WHERE ITEM.item_id = iitem_id AND (CASE WHEN iunit_id > 0 THEN RATE.unit_id = iunit_id ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM public.item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --products
	THEN
		OPEN icursor FOR
		SELECT * FROM public.item_products WHERE status = true;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) --purchase detail
	THEN
		OPEN icursor FOR
		SELECT
			PD.item_id, PD.unit_id, ITEM.item_code, ITEM.item_tname, ITEM.item_ename, ITEM.batch_config,
			ITEMGROUP.item_group_name, ITEMBRAND.category_name, UNIT.unit_desc, PD.cost_price, PD.sales_pricea, PD.sales_priceb, PD.max_price,
			UNIT.unit_weight, SUP.sup_name, SUP.sup_short, PD.batch_no, PD.serial_no, to_char(current_date, 'dd/MM/yy') AS batch_date,
			to_char(current_date + ITEM.expiry_days, 'dd/MM/yy') AS expiry_date, SUM(PD.recd_qty + PD.free_qty) AS sticker_count,
			CASE WHEN BARCODE.ean_code IS NULL THEN CONCAT('V', LPAD(PD.item_id::text, 6, '0')) ELSE BARCODE.ean_code END AS item_eancode,
			ITEM.expiry_days
			FROM
				public.purchase_details PD
				INNER JOIN public.purchases PUR ON PUR.voucher_no = PD.voucher_no
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN public.suppliers SUP ON SUP.sup_id = PUR.pur_supplier
				INNER JOIN public.item_group_master ITEMGROUP ON ITEMGROUP.item_group_id = ITEM.item_group_id
				INNER JOIN public.item_categories ITEMBRAND ON ITEMBRAND.category_id = ITEM.item_category
				LEFT JOIN LATERAL (SELECT ean_code FROM public.ean_codes WHERE item_id = PD.item_id AND item_unit = PD.unit_id LIMIT 1) BARCODE ON true
			WHERE
				PUR.acc_year = iacc_year AND PD.acc_year = iacc_year AND PD.voucher_no = iitem_id AND ITEM.barcode_sticker = true
			GROUP BY
				PD.item_id, ITEM.item_code, ITEM.item_tname, ITEM.item_ename, ITEMGROUP.item_group_name,
				ITEMBRAND.category_name, PD.unit_id, UNIT.unit_desc, PD.cost_price, PD.sales_pricea, PD.sales_priceb, PD.max_price,
				UNIT.unit_weight, SUP.sup_name, SUP.sup_short, PD.batch_no, PD.batch_date,
				PD.expiry_date, BARCODE.ean_code, PD.item_slno, ITEM.batch_config, ITEM.expiry_days, PD.serial_no
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) --production
	THEN
		OPEN icursor FOR
		SELECT
			PRODN.item_id, PRODN.unit_id, ITEM.item_code, ITEM.item_tname, ITEM.item_ename, ITEM.batch_config, ITEMGROUP.item_group_name, ITEMBRAND.category_name, 
			UNIT.unit_desc, PRODN.cost_price, RATE.sales_pricea, RATE.max_price, UNIT.unit_weight, '' AS sup_name, 
			'' AS sup_short, PRODN.batch_no, '' AS serial_no, to_char(current_date, 'dd/MM/yy') AS batch_date, to_char(current_date + ITEM.expiry_days, 'dd/MM/yy') AS expiry_date,
			PRODN.production_qty AS sticker_count,
			CASE WHEN BARCODE.ean_code IS NULL THEN CONCAT('V', LPAD(PRODN.item_id::text, 6, '0')) ELSE BARCODE.ean_code END AS item_eancode,
			ITEM.expiry_days
		FROM
			public.production PRODN
			INNER JOIN public.item_master ITEM ON ITEM.item_id = PRODN.item_id
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PRODN.item_id AND RATE.unit_id = PRODN.unit_id
			INNER JOIN public.item_group_master ITEMGROUP ON ITEMGROUP.item_group_id = ITEM.item_group_id
			INNER JOIN public.item_categories ITEMBRAND ON ITEMBRAND.category_id = ITEM.item_category			
			INNER JOIN public.units UNIT ON UNIT.unit_id = PRODN.unit_id
			LEFT JOIN LATERAL (SELECT ean_code FROM public.ean_codes WHERE item_id = PRODN.item_id AND item_unit = PRODN.unit_id LIMIT 1) BARCODE ON true
		WHERE
			PRODN.acc_year = iacc_year AND PRODN.voucher_no = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 7) -- save
	THEN
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			IF NOT EXISTS (SELECT 1 FROM public.ean_codes WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND item_unit = ((xpath('//unit_id/text()', ixml))[1]::text)::integer)
			THEN
				UPDATE public.item_master SET item_barcode = (xpath('//ean_code/text()', ixml))[1]::text, modified_on = NOW() WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer;
				INSERT INTO public.ean_codes(item_id, item_unit, ean_code, status)
					VALUES(((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						  (xpath('//ean_code/text()', ixml))[1]::text, true);
			END IF;

			INSERT INTO	public.sticker_printing(
				print_date, item_eancode, item_id, unit_id, print_designid, sticker_count, user_id)
				VALUES (now(), (xpath('//ean_code/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer, iitem_id, 
						((xpath('//sticker_count/text()', ixml))[1]::text)::integer, iuser_id);
		END LOOP;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) --field detail
	THEN
		OPEN icursor FOR
		SELECT field_name, field_columnno FROM public.sticker_fields WHERE field_columnno is not null ORDER BY field_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM
				 public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE
				EAN.status = true AND ITEM.item_status = true AND
				lower(EAN.ean_code) = lower(iacc_year);
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (1603, 530, 26, $$Price B$$, 10, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (1604, 530, 27, $$cost_Vilasam$$, 10, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (1605, 530, 28, $$priceA_Vilasam$$, 10, true, false, 0, false, 0, 5);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (1606, 530, 29, $$priceB_Vilasam$$, 10, true, false, 0, false, 0, 5);


DROP FUNCTION public.facc_groups;
CREATE OR REPLACE FUNCTION public.facc_groups(
	iflag integer DEFAULT NULL::integer,
	igroup_id integer DEFAULT NULL::integer,
	igroup_name character varying DEFAULT NULL::character varying,
	igroup_short character varying DEFAULT NULL::character varying,
	iparent_group integer DEFAULT NULL::integer,
	igroup_sort integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE crdr        CHARACTER(2);
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		SELECT group_type INTO crdr FROM public.acc_groups WHERE group_id = iparent_group;
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = igroup_id)
		THEN
			INSERT INTO public.acc_groups(
				group_name, parent_group, group_sort, group_company, group_type, group_short, status, sub_group_codes)
				VALUES (igroup_name, iparent_group, igroup_sort, 0, crdr, igroup_short, true, ARRAY[0])
						RETURNING group_id INTO igroup_id;
				
			UPDATE public.acc_groups
				SET sub_group_codes = ARRAY[igroup_id]
				WHERE group_id = igroup_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, iuser_id=>iuser_id);				
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>16, ilog_keyno=>igroup_id) INTO source_json;
			
			with RECURSIVE cte (group_id, parent_group) AS (
  		 		SELECT 0, parent_group
					FROM public.acc_groups
					WHERE group_id = igroup_id
				
  		 		UNION ALL
				
  		 		SELECT acc.group_id, acc.parent_group
					FROM public.acc_groups acc
					INNER JOIN cte ON acc.group_id = cte.parent_group
			)
			
			UPDATE public.acc_groups
				SET sub_group_codes = array_remove(sub_group_codes, igroup_id)
				WHERE group_id IN (SELECT group_id FROM cte);
				
			UPDATE public.acc_groups
				SET group_name = igroup_name, parent_group = iparent_group, group_sort = igroup_sort, 
					group_short = igroup_short, group_type = crdr
				WHERE group_id = igroup_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT group_id, parent_group
				FROM public.acc_groups
				WHERE group_id = iparent_group
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || igroup_id
			WHERE group_id IN (SELECT group_id FROM cte);		
		
		OPEN icursor FOR 
		SELECT igroup_id;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select
	THEN 
	/*	IF EXISTS (SELECT 1 FROM acc_groups WHERE group_id = igroup_id AND group_default = true)
		THEN
			RAISE EXCEPTION 'Default account group cannot be edited';
			return;
		END IF;*/

		OPEN icursor FOR
		SELECT AG.*, PG.group_name AS parent_name
			FROM public.acc_groups AG
				 INNER JOIN public.acc_groups PG ON PG.group_id = AG.parent_group
			WHERE AG.group_id = igroup_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN
		IF EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = igroup_id AND group_default = true) 
		THEN
			RAISE EXCEPTION 'Default account group cannot be deleted';
			return;
		END IF;
		
		UPDATE public.acc_groups SET status = false WHERE group_id = igroup_id RETURNING group_name INTO igroup_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>16, ilog_keyno=>igroup_id, ilog_keyname=>igroup_name, iuser_id=>iuser_id);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5)	--duplicate
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_groups WHERE lower(group_name) = lower(igroup_name) AND group_id != igroup_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)
	THEN
		FOR temprow IN
			select group_id from public.acc_groups order by group_id
		LOOP
			with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT 0, parent_group
				FROM public.acc_groups
				WHERE group_id = temprow.group_id
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || temprow.group_id
			WHERE group_id IN (SELECT group_id FROM cte);
		END LOOP;
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.farea_master;
CREATE OR REPLACE FUNCTION public.farea_master(
	iflag integer,
	iarea_id integer DEFAULT NULL::integer,
	iarea_name character varying DEFAULT NULL::character varying,
	iarea_short character varying DEFAULT NULL::character varying,
	icity_id integer DEFAULT NULL::integer,
	iarea_sort integer DEFAULT NULL::integer,
	ifreightxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	idistance_km integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	  XML;
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = iarea_id)
		THEN
			INSERT INTO public.acc_groups
				(group_name, parent_group, group_sort, group_type, group_short, status, sub_group_codes)
				VALUES (concat(iarea_name, '(Area)'), icity_id, iarea_sort, 'Dr', iarea_short, true, ARRAY[0])
				RETURNING group_id INTO iarea_id;

			INSERT INTO public.area_master
				(area_id, area_name, city_id, area_short, area_sort, status, distance_km)
				VALUES (iarea_id, iarea_name, icity_id, iarea_short, iarea_sort, true, idistance_km);
				
			UPDATE public.acc_groups
				SET sub_group_codes = ARRAY[iarea_id]
				WHERE group_id = iarea_id;
				
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>13, ilog_keyno=>iarea_id, ilog_keyname=>iarea_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>13, ilog_keyno=>iarea_id) INTO source_json;
			
			--DELETE FROM freight_charges WHERE area_id = iarea_id;
			with RECURSIVE cte (group_id, parent_group) AS (
  		 		SELECT 0, parent_group
					FROM public.acc_groups
					WHERE group_id = iarea_id
				
  		 		UNION ALL
				
  		 		SELECT acc.group_id, acc.parent_group
					FROM public.acc_groups acc
					INNER JOIN cte ON acc.group_id = cte.parent_group
			)
			
			UPDATE public.acc_groups
				SET sub_group_codes = array_remove(sub_group_codes, iarea_id)
				WHERE group_id IN (SELECT group_id FROM cte);
			
			UPDATE public.acc_groups
				SET group_name = CONCAT(iarea_name, '(Area)'), parent_group = icity_id,
					group_sort = iarea_sort, group_short = iarea_short, status = true
				WHERE group_id = iarea_id;

			UPDATE public.area_master
				SET area_name = iarea_name, city_id = icity_id,  area_short = iarea_short,
					area_sort = iarea_sort, status = true, modified_on = NOW(), distance_km = idistance_km
				WHERE area_id = iarea_id;
				
			--data log history
			PERFORM public.faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>13, ilog_keyno=>iarea_id, ilog_keyname=>iarea_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT group_id, parent_group
				FROM public.acc_groups
				WHERE group_id = icity_id
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || iarea_id
			WHERE group_id IN (SELECT group_id FROM cte);
		
		/*IF (ifreightxml is not null)
		THEN
			FOREACH ixml in array xpath('//FreightList', XMLPARSE(CONTENT ifreightxml))
			LOOP
				INSERT INTO public.freight_charges
					(area_id, from_weight, to_weight, freight_chrg, status)
					VALUES (iarea_id, ((xpath('//fromweight/text()', ixml))[1]::text)::numeric, ((xpath('//toweight/text()', ixml))[1]::text)::numeric,
				 			((xpath('//freight/text()', ixml))[1]::text)::numeric, true);
			END LOOP;
		END IF;*/
		
		OPEN icursor FOR 
		SELECT iarea_id;
		RETURN icursor;			
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT AREA.*, CITY.city_name
			FROM public.area_master AREA
				 INNER JOIN public.city_master CITY ON CITY.city_id = AREA.city_id
			WHERE area_id = iarea_id;
		RETURN icursor;

	ELSIF (iflag = 3) --select freight
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.freight_charges WHERE area_id = iarea_id ORDER BY freight_id;
		RETURN icursor;

	ELSIF (iflag = 4)	--delete
	THEN
		UPDATE public.acc_groups SET status = false WHERE group_id = iarea_id;
		UPDATE public.area_master SET status = false WHERE area_id = iarea_id RETURNING area_name INTO iarea_name;
		--data log history
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>13, ilog_keyno=>iarea_id, ilog_keyname=>iarea_name, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.area_master WHERE lower(area_name) = lower(iarea_name) AND status = true AND area_id != iarea_id;
		RETURN icursor;
		
	ELSIF (iflag = 6)	--check distance exists in freight charge table
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.freight_charges WHERE iarea_id BETWEEN from_km AND to_km LIMIT 1;
		RETURN icursor;
		
	END IF;
END;
$BODY$;


DROP FUNCTION public.fcity_master;
CREATE OR REPLACE FUNCTION public.fcity_master(
	iflag integer DEFAULT NULL::integer,
	icity_id integer DEFAULT NULL::integer,
	icity_name character varying DEFAULT NULL::character varying,
	icity_short character varying DEFAULT NULL::character varying,
	istate_id integer DEFAULT NULL::integer,
	icity_order integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_groups WHERE group_id = icity_id)
		THEN
			INSERT INTO public.acc_groups
				(group_name, parent_group, group_sort, group_type, group_short, status, sub_group_codes)
				VALUES (concat(icity_name, '(City)'), istate_id, icity_order, 'Dr', icity_short, true, ARRAY[0])
				RETURNING group_id INTO icity_id;

			INSERT INTO public.city_master
				(city_id, city_name, state_id, city_short, city_order, status)
				VALUES (icity_id, icity_name, istate_id, icity_short, icity_order, true);
				
			UPDATE public.acc_groups
				SET sub_group_codes = ARRAY[icity_id]
				WHERE group_id = icity_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>14, ilog_keyno=>icity_id, ilog_keyname=>icity_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>14, ilog_keyno=>icity_id) INTO source_json;
			
			with RECURSIVE cte (group_id, parent_group) AS (
  		 		SELECT 0, parent_group
					FROM public.acc_groups
					WHERE group_id = icity_id
				
  		 		UNION ALL
				
  		 		SELECT acc.group_id, acc.parent_group
					FROM public.acc_groups acc
					INNER JOIN cte ON acc.group_id = cte.parent_group
			)
			
			UPDATE public.acc_groups
				SET sub_group_codes = array_remove(sub_group_codes, icity_id)
				WHERE group_id IN (SELECT group_id FROM cte);
			
			UPDATE public.acc_groups
				SET group_name = CONCAT(icity_name, '(City)'), parent_group = istate_id,
					group_sort = icity_order, group_short = icity_short
				WHERE group_id = icity_id;

			UPDATE public.city_master
				SET city_name = icity_name, state_id = istate_id, city_short = icity_short,
					city_order = icity_order, modified_on = NOW()
				WHERE city_id  = icity_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>14, ilog_keyno=>icity_id, ilog_keyname=>icity_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;
		
		with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT group_id, parent_group
				FROM public.acc_groups
				WHERE group_id = istate_id
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
					 INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || icity_id
			WHERE group_id IN (SELECT group_id FROM cte);	
		
		OPEN icursor FOR 
		SELECT icity_id;
		RETURN icursor;			
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT
			CITY.*, STAT.state_name
			FROM
				city_master CITY
				INNER JOIN state_master STAT ON STAT.state_id = CITY.state_id
			WHERE
				city_id = icity_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.acc_groups SET status = false WHERE group_id = icity_id;
		UPDATE public.city_master SET status = false WHERE city_id = icity_id RETURNING city_name INTO icity_name;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>14, ilog_keyno=>icity_id, ilog_keyname=>icity_name, iuser_id=>iuser_id);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.city_master WHERE lower(city_name) = lower(icity_name) AND status = true AND city_id != icity_id;
		RETURN icursor;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fstatemaster;
CREATE OR REPLACE FUNCTION public.fstatemaster(
	iflag integer DEFAULT NULL::integer,
	istate_id integer DEFAULT NULL::integer,
	istate_name character varying DEFAULT NULL::character varying,
	istate_short character varying DEFAULT NULL::character varying,
	isort_order integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_groups WHERE group_id = istate_id)
		THEN
			INSERT INTO public.acc_groups
				(group_name, parent_group, group_sort, group_type, group_short, status, sub_group_codes)
				VALUES (concat(istate_name, '(State)'), 53, isort_order, 'Dr', istate_short, true, ARRAY[0])
						RETURNING group_id INTO istate_id;

			INSERT INTO public.state_master
				(state_id, state_name, state_short, sort_order, status)
				VALUES (istate_id, istate_name, istate_short, isort_order, true);
				
			UPDATE public.acc_groups SET sub_group_codes = ARRAY[istate_id] WHERE group_id = istate_id;
		ELSE
			with RECURSIVE cte (group_id, parent_group) AS (
  		 		SELECT 0, parent_group
					FROM public.acc_groups
					WHERE group_id = istate_id
				
  		 		UNION ALL
				
  		 		SELECT acc.group_id, acc.parent_group
					FROM public.acc_groups acc
					INNER JOIN cte ON acc.group_id = cte.parent_group
			)
			
			UPDATE public.acc_groups
				SET sub_group_codes = array_remove(sub_group_codes, istate_id)
				WHERE group_id IN (SELECT group_id FROM cte);
			
			UPDATE public.acc_groups
				SET group_name = concat(istate_name, '(State)'), group_sort = isort_order,  group_short = istate_short
				WHERE group_id = istate_id;

			UPDATE public.state_master
				SET state_name = istate_name, state_short = istate_short, sort_order = isort_order
				WHERE state_id = istate_id;
		END IF;
		
		with RECURSIVE cte (group_id, parent_group) AS (
  		 	SELECT group_id, parent_group
				FROM public.acc_groups
				WHERE group_id = 53
			
  		 	UNION ALL
			
  		 	SELECT acc.group_id, acc.parent_group
				FROM public.acc_groups acc
				INNER JOIN cte ON acc.group_id = cte.parent_group
		)
		
		UPDATE public.acc_groups
			SET sub_group_codes = sub_group_codes || istate_id
			WHERE group_id IN (SELECT group_id FROM cte);	
		
		OPEN icursor FOR 
		SELECT istate_id;
		RETURN icursor;			
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM state_master WHERE state_id = istate_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_groups SET status = false WHERE group_id = istate_id;
		UPDATE state_master SET status = false WHERE state_id = istate_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate entry
	THEN
		OPEN icursor FOR
		SELECT 1 FROM state_master WHERE lower(state_name) = lower(istate_name) AND status = true AND state_id != istate_id;
		RETURN icursor;
	END IF;
END;
$BODY$;

DROP FUNCTION public.fbalance_sheet;
CREATE OR REPLACE FUNCTION public.fbalance_sheet(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	igroup_id character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	icrdr character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --trading & profit account
	THEN
		OPEN icursor FOR
		SELECT
			AG.group_id,
			AG.group_name,
			SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE -AV.amount END) AS balance
		FROM
			public.acc_groups AG
			INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(AG.sub_group_codes)
			INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
		WHERE
			AV.acc_year = iacc_year
			AND AV.voucher_date::date BETWEEN ifrom_date AND ito_date
			AND AG.parent_group = igroup_id::integer
			AND AV.company_id = icompany_id
		GROUP BY
			AG.group_id, AG.group_name
		ORDER BY
			AG.group_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--closing stock
	THEN
		OPEN icursor FOR
		SELECT SUM(item_qty * pur_price_wot) AS stock_value
			FROM public.delivery
			WHERE acc_year = iacc_year
				  AND del_date::date < ifrom_date
				  AND company_id = icompany_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--group & ledger detail
	THEN
		OPEN icursor FOR
		SELECT * FROM 
		(
			SELECT
				AG.parent_group,
				AG.group_id, 'Group' AS detail,
				AG.group_name,
				SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
			FROM
				public.acc_groups AG
				INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(AG.sub_group_codes)
			 	INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
			WHERE
				AV.acc_year = iacc_year
				AND AG.parent_group = ANY(string_to_array(igroup_id, ',')::int[])
				AND AV.voucher_date::date BETWEEN ifrom_date AND ito_date
				AND AV.company_id = icompany_id
			GROUP BY
				AG.group_id,
				AG.group_name		
			
		UNION ALL
			
			SELECT
				AL.acc_group,
				AL.ledger_code, 'Ledger',
				AL.ledger_ename,
				SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
			FROM
				public.acc_vouchers AV
				 INNER JOIN public.acc_ledgers AL ON AL.ledger_code = AV.ledger_code
			WHERE
				AV.acc_year = iacc_year
				AND AL.acc_group = ANY(string_to_array(igroup_id, ',')::int[])
				AND AV.voucher_date::date BETWEEN ifrom_date AND ito_date
				AND AV.company_id = icompany_id
			GROUP BY
				AL.ledger_code,
				AL.ledger_ename
		) ABST		
		WHERE balance != 0 
		ORDER BY 3, 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--balance sheet
	THEN
		OPEN icursor FOR
		SELECT AG.group_id, 'Group' AS detail, AG.group_name, SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
			FROM public.acc_groups AG
				 INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(AG.sub_group_codes)
				 INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
			WHERE AV.acc_year = iacc_year AND --AG.parent_group = igroup_id::int AND --AV.status = true AND
				  AG.group_id = ANY((SELECT sub_group_codes FROM acc_groups WHERE group_id = igroup_id::int)::int[]) AND
				  AV.voucher_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icompany_id > 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
			GROUP BY AG.group_id, AG.group_name;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--sale profit
	THEN
		OPEN icursor FOR
		SELECT SUM(SD.sold_price*SD.item_qty) AS total_sal,
			   SUM(CASE WHEN SD.cost_price = 0 THEN 1 ELSE SD.cost_price END*SD.item_qty) AS total_cost
		FROM public.sales SAL
			 INNER JOIN public.sale_details SD ON SD.sale_id = SAL.sale_id
		WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.status = true AND
			  SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
			 CASE WHEN icompany_id > 0 THEN SAL.company_id = icompany_id ELSE SAL.status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--sales return profit
	THEN
		OPEN icursor FOR
		SELECT SUM(SD.return_rate*SD.item_qty) AS total_return,
			   SUM(CASE WHEN SD.cost_price = 0 THEN 1 ELSE SD.cost_price END*SD.item_qty) AS total_cost
		FROM public.sales_return SAL
			 INNER JOIN public.sale_return_details SD ON SD.voucher_no = SAL.voucher_no
		WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.status = true AND
			  SAL.sr_date::date BETWEEN ifrom_date AND ito_date AND
			 CASE WHEN icompany_id > 0 THEN SAL.company_id = icompany_id ELSE SAL.status = true END;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--trial balance
	THEN
		OPEN icursor FOR
		WITH RECURSIVE group_hierarchy AS (
    		-- Base case: Select top-level groups (those with no parent)
    		SELECT 
        		g.group_id AS id, 
        		g.group_name AS name, 
        		g.parent_group,
        		1 AS level,
        		CAST(g.group_id AS TEXT) AS path
    		FROM public.acc_groups g
    		WHERE g.group_id = any(string_to_array(igroup_id, ',')::int[])
    
    		UNION ALL
    
    		-- Recursive step: Add sub-groups
    		SELECT 
        		g.group_id AS id, 
        		g.group_name AS name, 
        		g.parent_group,
        		gh.level + 1 AS level,
        		CONCAT(gh.path, '-', g.group_id) AS path
    		FROM public.acc_groups g
    		INNER JOIN group_hierarchy gh ON g.parent_group = gh.id
		)

		, ledger_hierarchy AS (
    		-- Join ledgers to the group hierarchy
    		SELECT 
        		l.ledger_code AS id, 
        		l.ledger_ename AS name, 
        		l.acc_group AS parent_group,
				SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_dr,
				SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_cr,
        		SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS debit,
        		SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS credit,
        		gh.level + 1 AS level,
        		CONCAT(gh.path, '-', 0) AS path
    		FROM
        		public.acc_vouchers av
        		INNER JOIN public.acc_ledgers l ON l.ledger_code = av.ledger_code
        		INNER JOIN group_hierarchy gh ON l.acc_group = gh.id
    		WHERE
        		av.acc_year = iacc_year
				AND av.company_id = icompany_id
				AND av.bill_date::date <= ito_date
				--AND (igroup_id::integer = 0 OR l.acc_group = igroup_id::integer)
    		GROUP BY
        		l.ledger_code,
        		l.ledger_ename, 
        		l.acc_group,
        		gh.level,
        		gh.path
		)

		, relevant_groups AS (
    		-- Filter groups that have either subgroups or ledgers
    		SELECT DISTINCT
        		gh.id
    		FROM group_hierarchy gh
    			 LEFT JOIN group_hierarchy sub_g ON sub_g.parent_group = gh.id
    			 LEFT JOIN ledger_hierarchy lh ON lh.parent_group = gh.id
    		WHERE sub_g.id IS NOT NULL OR lh.id IS NOT NULL
		)

		-- Combine groups and ledgers into a single tree, only showing relevant groups
		SELECT * FROM (
    		SELECT 
        		REPEAT('-', gh.level - 1) || gh.name AS group_name,
        		gh.level AS group_level, 
        		'group' AS group_type,
        		gh.id AS group_id,
        		gh.path,
				0 AS ob_dr,
				0 AS ob_cr,
        		0 AS debit,
        		0 AS credit,
				gh.parent_group
    		FROM group_hierarchy gh
    			 INNER JOIN relevant_groups rg ON gh.id = rg.id

    		UNION ALL

    		SELECT 
        		REPEAT('  ', lh.level - 1) || lh.name AS group_name,
        		lh.level AS group_level, 
        		'ledger' AS group_type,
        		lh.id AS group_id,
        		lh.path,
				lh.ob_dr,
				lh.ob_cr,
        		lh.debit,
        		lh.credit,
				lh.parent_group
    		FROM ledger_hierarchy lh
		) AS combined_result

		-- Order by numeric parts of the path
		ORDER BY 
    		string_to_array(path, '-')::int[], group_type;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 8)	--summary
	THEN
		OPEN icursor FOR
		SELECT
			ag.group_id,
			ag.group_name,
			'group' AS group_type,
			0 AS group_level,
			0 AS parent_group,
			SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_dr,
			SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_cr,
        	SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS debit,
        	SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS credit
		FROM
			public.acc_groups ag
			INNER JOIN public.acc_ledgers al ON al.acc_group = ANY(ag.sub_group_codes)
			INNER JOIN public.acc_vouchers av ON av.ledger_code = al.ledger_code
		WHERE
			av.company_id = icompany_id
			AND av.acc_year = iacc_year
			AND ag.parent_group = ANY(string_to_array(igroup_id, ',')::int[])
			AND av.bill_date::date <= ito_date
		GROUP BY
			ag.group_id,
			ag.group_name

		UNION ALL

		SELECT
			al.ledger_code AS group_id,
			al.ledger_ename AS group_name,
			'ledger' AS group_type,
			1 AS group_level,
			acc_group AS parent_group,
			SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_dr,
			SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date < ifrom_date THEN av.amount ELSE 0 END) AS ob_cr,
        	SUM(CASE WHEN av.voucher_crdr = 'Dr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS debit,
        	SUM(CASE WHEN av.voucher_crdr = 'Cr' AND av.bill_date::date >= ifrom_date THEN av.amount ELSE 0 END) AS credit
		FROM
			public.acc_vouchers av
			INNER JOIN public.acc_ledgers al ON al.ledger_code = av.ledger_code
		WHERE
			av.company_id = icompany_id
			AND av.acc_year = iacc_year
			AND al.acc_group = ANY(string_to_array(igroup_id, ',')::int[])
			AND av.bill_date::date <= ito_date
		GROUP BY
			al.ledger_code,
			al.ledger_ename,
			al.acc_group
			
		ORDER BY group_id;
				
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--profit and loss a/c
	THEN
		OPEN icursor FOR
		WITH RECURSIVE group_hierarchy AS (
    		-- Base case: Select top-level groups (those with no parent)
    		SELECT 
        		g.group_id AS id, 
        		g.group_name AS name, 
        		g.parent_group,
        		1 AS level,
        		CAST(g.group_id AS TEXT) AS path
    		FROM public.acc_groups g
    		WHERE g.group_id = any(string_to_array(igroup_id, ',')::int[])
    
    		UNION ALL
    
    		-- Recursive step: Add sub-groups
    		SELECT 
        		g.group_id AS id, 
        		g.group_name AS name, 
        		g.parent_group,
        		gh.level + 1 AS level,
        		CONCAT(gh.path, '-', g.group_id) AS path
    		FROM public.acc_groups g
    		INNER JOIN group_hierarchy gh ON g.parent_group = gh.id
		)

		, ledger_hierarchy AS (
    		-- Join ledgers to the group hierarchy
    		SELECT 
        		l.ledger_code AS id, 
        		l.ledger_ename AS name, 
        		l.acc_group AS parent_group,
				SUM(CASE WHEN av.voucher_crdr = 'Dr' THEN av.amount ELSE 0 END) AS debit,
				SUM(CASE WHEN av.voucher_crdr = 'Cr' THEN av.amount ELSE 0 END) AS credit,
        		SUM(CASE WHEN av.voucher_crdr = 'Dr' THEN av.amount ELSE -av.amount END) AS balance,
        		gh.level + 1 AS level,
        		CONCAT(gh.path, '-', 0) AS path
    		FROM
        		public.acc_vouchers av
        		INNER JOIN public.acc_ledgers l ON l.ledger_code = av.ledger_code
        		INNER JOIN group_hierarchy gh ON l.acc_group = gh.id
    		WHERE
        		av.acc_year = iacc_year
				AND av.company_id = icompany_id
				AND av.bill_date::date <= ito_date
				--AND (igroup_id::integer = 0 OR l.acc_group = igroup_id::integer)
    		GROUP BY
        		l.ledger_code,
        		l.ledger_ename, 
        		l.acc_group,
        		gh.level,
        		gh.path
		)

		, relevant_groups AS (
    		-- Filter groups that have either subgroups or ledgers
    		SELECT DISTINCT
        		gh.id
    		FROM group_hierarchy gh
    			 LEFT JOIN group_hierarchy sub_g ON sub_g.parent_group = gh.id
    			 LEFT JOIN ledger_hierarchy lh ON lh.parent_group = gh.id
    		WHERE sub_g.id IS NOT NULL OR lh.id IS NOT NULL
		)

		-- Combine groups and ledgers into a single tree, only showing relevant groups
		SELECT * FROM (
    		SELECT 
        		REPEAT('-', gh.level - 1) || gh.name AS group_name,
        		gh.level AS group_level, 
        		'group' AS group_type,
        		gh.id AS group_id,
        		gh.path,
				0 AS debit,
				0 AS credit,
				0 AS balance,
				gh.parent_group
    		FROM group_hierarchy gh
    			 INNER JOIN relevant_groups rg ON gh.id = rg.id

    		UNION ALL

    		SELECT 
        		REPEAT('  ', lh.level - 1) || lh.name AS group_name,
        		lh.level AS group_level, 
        		'ledger' AS group_type,
        		lh.id AS group_id,
        		lh.path,
				lh.debit,
				lh.credit,
				lh.balance,
				lh.parent_group
    		FROM ledger_hierarchy lh
		) AS combined_result

		-- Order by numeric parts of the path
		ORDER BY 
    		string_to_array(path, '-')::int[], group_type;
	RETURN NEXT icursor;		
	END IF;
END;
$BODY$;

UPDATE acc_groups SET sub_group_codes = NULL;
alter table acc_groups alter column sub_group_codes SET DATA TYPE integer[] USING sub_group_codes::integer[];

UPDATE acc_groups SET sub_group_codes = ARRAY[group_id];
SELECT * FROM facc_groups(iflag:=6);

--change trial balance print in grid 660
UPDATE public.grid_details SET print_xml = ($$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" watermarkOpacity="0.5" marginsRight="20" borderColor="" watermarkPixmap="" orientation="0" pageWidth="840" borderWidth="1" pageNo="1" pageHeight="1426" marginsLeft="20" watermark="0" marginsTop="20" marginsBottom="60" borderStyle="solid" pageFormat="A4">
    <ReportBand bandNo="1" type="PageHeader" width="800" height="83" name="PageHeaderBand">
      <TContainerField left="150" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Trial Balance" aligmentH="hCenter" fontSize="12" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field1" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="460" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="101" borderTop="rgba(0,0,0,255)" fontItalic="0" value=": [icompany] ([iacc_year])" aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(255,255,255,255)" name="report_condition" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="37" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="699" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="609" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Login : &lt;UserName>" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field9" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="191" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Time : &lt;DateTime> " aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field15" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="171" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Date Range" aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(0,0,0,255)" name="field22" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="60" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Company Name " aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field23" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="37" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="101" borderTop="rgba(255,255,255,255)" fontItalic="0" value=": [istart_date] to [iend_date]" aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field24" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="60" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="699" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" type="MasterHeader" width="800" height="21" showInGroup="0" name="MasterHeaderBand">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Account Name" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field10" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="279" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="379" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Opening" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field2" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="279" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Place" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field6" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="489" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Debit" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field13" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="589" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Credit" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field14" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="689" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Balance" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field16" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" dataSourceName="" startNewNumeration="0" type="MasterData" startNewPage="0" width="800" height="23" name="MasterDataBand" groupingField="">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Account Name]" aligmentH="hLeft" fontSize="9" highlighting="[#Typ] == 'group';bold=?1:0;" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field3" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="279" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="489" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Debit]" aligmentH="hRight" fontSize="9" highlighting="[#Typ] == 'group';bold=?1:0;" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field7" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="689" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Balance]" aligmentH="hRight" fontSize="9" highlighting="[#Typ] == 'group';bold=?1:0;" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field8" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="379" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Opening]" aligmentH="hRight" fontSize="9" highlighting="[#Typ] == 'group';bold=?1:0;" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field12" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="589" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Credit]" aligmentH="hRight" fontSize="9" highlighting="[#Typ] == 'group';bold=?1:0;" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field4" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="279" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[Place]" aligmentH="hLeft" fontSize="9" highlighting="[#Typ] == 'group';" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field5" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" type="ReportSummary" width="800" height="47" name="ReportSummaryBand1">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Total : " aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field18" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="489" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="489" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[itotal_debit]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field19" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="589" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[itotal_credit]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field20" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="689" borderTop="rgba(0,0,0,255)" fontItalic="0" value="" aligmentH="hRight" fontSize="8" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field21" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Difference : " aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field25" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="24" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="489" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="489" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[idiff_debit]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field26" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="24" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="589" borderTop="rgba(0,0,0,255)" fontItalic="0" value="[idiff_credit]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field27" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="24" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="101" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="689" borderTop="rgba(0,0,0,255)" fontItalic="0" value="" aligmentH="hRight" fontSize="8" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field17" fontUnderline="0" borderStyle="solid" type="label" format="N#,###.##2" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="24" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="111" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" type="PageFooter" width="800" height="23" name="PageFooterBand1">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Page No : &lt;Page> of &lt;TotalPages>" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field11" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="799" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
  </Report>
</Reports>
$$) WHERE grid_id = 660;

-- change balance sheet print in grid 685
UPDATE public.grid_details SET print_xml = ($$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" watermarkOpacity="0.5" marginsRight="20" borderColor="" watermarkPixmap="" orientation="0" pageWidth="840" borderWidth="1" pageNo="1" pageHeight="1426" marginsLeft="20" watermark="0" marginsTop="20" marginsBottom="60" borderStyle="solid" pageFormat="A4">
    <ReportBand bandNo="1" type="PageHeader" width="800" height="60" name="PageHeaderBand">
      <TContainerField left="150" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Balance Sheet" aligmentH="hCenter" fontSize="12" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field1" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="460" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Company: [icomp_name] ([iacc_year]), Date Range: [ifrom_date] - [ito_date]" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="report_condition" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="37" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="799" textWrap="1" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="609" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Login : &lt;UserName>" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field9" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="191" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="1" borderTop="rgba(255,255,255,255)" fontItalic="0" value="Time : &lt;DateTime> " aligmentH="hLeft" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field15" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="36" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="171" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" type="MasterHeader" width="800" height="21" showInGroup="0" name="MasterHeaderBand">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Liabilities" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field10" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="401" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
      <TContainerField left="401" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Assets" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field2" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="20" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="399" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(223,223,223,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" dataSourceName="" startNewNumeration="0" type="MasterData" startNewPage="0" width="800" height="23" name="MasterDataBand" groupingField="">
      <TContainerField left="1" borderTop="rgba(255,255,255,255)" fontItalic="0" value="[A_2]" aligmentH="hLeft" fontSize="9" highlighting="[A_1] == 'group';bold=?1:0;" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field3" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="228" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="401" borderTop="rgba(255,255,255,255)" fontItalic="0" value="[A_6]" aligmentH="hLeft" fontSize="9" highlighting="[A_1] == 'group';bold=?1:0;" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field5" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="228" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="308" borderTop="rgba(255,255,255,255)" fontItalic="0" value="[A_4]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(255,255,255,255)" name="field7" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="94" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="708" borderTop="rgba(255,255,255,255)" fontItalic="0" value="[A_8]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(255,255,255,255)" name="field8" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="92" textWrap="0" printing="1" fontBold="1" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="228" borderTop="rgba(255,255,255,255)" fontItalic="1" value="[A_3]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field12" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="81" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
      <TContainerField left="628" borderTop="rgba(255,255,255,255)" fontItalic="1" value="[A_7]" aligmentH="hRight" fontSize="9" highlighting="" borderRight="rgba(255,255,255,255)" borderBottom="rgba(255,255,255,255)" name="field4" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="22" borderLeft="rgba(255,255,255,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="81" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" type="ReportSummary" width="800" height="24" name="ReportSummaryBand1">
      <TContainerField left="1" borderTop="rgba(0,0,0,255)" fontItalic="0" value="Page No : &lt;Page> of &lt;TotalPages>" aligmentH="hCenter" fontSize="9" highlighting="" borderRight="rgba(0,0,0,255)" borderBottom="rgba(0,0,0,255)" name="field11" fontUnderline="0" borderStyle="solid" type="label" format="" rotate="0" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" height="23" borderLeft="rgba(0,0,0,255)" ZValue="11" fontColor="rgba(0,0,0,255)" fontFamily="Arial" top="1" autoHeight="0" renderingMode="0" groupName="" borderWidth="2px" width="799" textWrap="0" printing="1" fontBold="0" fontStrikeout="0" backgroundColor="rgba(255,255,255,255)" input_format=""/>
    </ReportBand>
  </Report>
</Reports>
$$) WHERE grid_id = 685;

-- change profit loss print in grid 686
UPDATE public.grid_details SET print_xml = ($$<?xml version="1.0" encoding="UTF-8"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" pageWidth="840" orientation="0" marginsRight="20" borderColor="" border="0" marginsLeft="20" borderStyle="solid" watermarkPixmap="" marginsBottom="60" marginsTop="20" watermarkOpacity="0.5" pageHeight="1426" pageNo="1" borderWidth="1" watermark="0">
    <ReportBand type="PageHeader" width="800" height="60" bandNo="1" name="PageHeaderBand">
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="150" printing="1" name="field1" borderColor="rgba(0,0,0,255)" fontSize="12" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="1" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="36" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="Profit &amp; Loss A/C" fontItalic="0" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="460" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(0,0,0,255)" renderingMode="0" left="1" printing="1" name="report_condition" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="1" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="37" borderRight="rgba(0,0,0,255)" autoHeight="0" input_format="" borderTop="rgba(0,0,0,255)" height="23" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="Company: [icomp_name] ([iacc_year]), Date Range: [ifrom_date] - [ito_date]" fontItalic="0" fontFamily="Arial" borderLeft="rgba(0,0,0,255)" ZValue="11" width="799" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="609" printing="1" name="field9" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="36" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="Login : &lt;UserName>" fontItalic="0" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="191" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="1" printing="1" name="field15" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="36" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="Time : &lt;DateTime> " fontItalic="0" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="171" aligmentV="vCenter"/>
    </ReportBand>
    <ReportBand type="MasterData" startNewNumeration="0" dataSourceName="" width="800" height="23" startNewPage="0" bandNo="1" name="MasterDataBand" groupingField="">
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="401" printing="1" name="field5" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="[A_5] == 'group';bold=?1:0;" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_6]" fontItalic="0" fontFamily="Arial" borderLeft="rgba(0,0,0,255)" ZValue="11" width="228" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="308" printing="1" name="field7" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="1" borderWidth="2px" top="1" borderRight="rgba(0,0,0,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_4]" fontItalic="0" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="94" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="708" printing="1" name="field8" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="1" borderWidth="2px" top="1" borderRight="rgba(0,0,0,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_8]" fontItalic="0" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="92" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="228" printing="1" name="field12" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_3]" fontItalic="1" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="81" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="628" printing="1" name="field4" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_7]" fontItalic="1" fontFamily="Arial" borderLeft="rgba(255,255,255,255)" ZValue="11" width="81" aligmentV="vCenter"/>
      <TContainerField format="" borderBottom="rgba(255,255,255,255)" renderingMode="0" left="1" printing="1" name="field2" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="[A_1] == 'group';bold=?1:0;" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(255,255,255,255)" autoHeight="0" input_format="" borderTop="rgba(255,255,255,255)" height="22" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="[A_2]" fontItalic="0" fontFamily="Arial" borderLeft="rgba(0,0,0,255)" ZValue="11" width="227" aligmentV="vCenter"/>
    </ReportBand>
    <ReportBand type="ReportSummary" width="800" height="24" bandNo="1" name="ReportSummaryBand1">
      <TContainerField format="" borderBottom="rgba(0,0,0,255)" renderingMode="0" left="1" printing="1" name="field11" borderColor="rgba(0,0,0,255)" fontSize="9" borderStyle="solid" textWrap="0" fontStrikeout="0" type="label" highlighting="" fontBold="0" borderWidth="2px" top="1" borderRight="rgba(0,0,0,255)" autoHeight="0" input_format="" borderTop="rgba(0,0,0,255)" height="23" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" groupName="" rotate="0" fontUnderline="0" fontColor="rgba(0,0,0,255)" value="Page No : &lt;Page> of &lt;TotalPages>" fontItalic="0" fontFamily="Arial" borderLeft="rgba(0,0,0,255)" ZValue="11" width="799" aligmentV="vCenter"/>
    </ReportBand>
  </Report>
</Reports>
$$) WHERE grid_id = 686;

--grid & dropdown replace (acc_group)
DELETE FROM public.grid_columns WHERE grid_id = 598;
DELETE FROM public.grid_columns WHERE grid_id = 622;
DELETE FROM public.grid_details WHERE grid_id = 598;
DELETE FROM public.grid_details WHERE grid_id = 622;

INSERT INTO public.grid_details(grid_id, grid_name, grid_sql, print_method, sort_column, sort_order, grid_status) VALUES (598, $$Ledgers List$$, $$SELECT
	ACC.ledger_code, ACC.ledger_short, ACC.ledger_ename, AG.group_name
FROM
	public.acc_ledgers ACC
	INNER JOIN public.acc_groups AG ON AG.group_id = ACC.acc_group
WHERE
	ACC.status = true
	AND ACC.active_status = true
	AND (icompany_id = 0 OR ACC.company_id IN (0, icompany_id))
	AND CASE
			WHEN 'igroup_id' = '-1' THEN ACC.status = true
			ELSE ACC.acc_group = ANY(ARRAY(SELECT sub_group_codes FROM public.acc_groups WHERE group_id IN (igroup_id)))
		END
ORDER BY
	ACC.ledger_ename;$$, $$QtRPT$$, 2, $$Ascending$$, true);
	
INSERT INTO public.grid_details(grid_id, grid_name, grid_sql, print_method, sort_column, sort_order, grid_status) VALUES (622, $$Financial Ledgers$$, $$WITH vchgroup AS (
	SELECT array_agg(array_element) AS fin_groups
		FROM (
    		SELECT unnest(sub_group_codes) AS array_element
    			FROM public.acc_groups
				WHERE group_id IN (12, 13, 25)
		) AS subquery
)

SELECT
	LED.ledger_code, LED.ledger_short, LED.ledger_ename, AG.group_name
FROM
	public.acc_ledgers LED
	INNER JOIN public.acc_groups AG ON AG.group_id = LED.acc_group
	INNER JOIN vchgroup VCH ON true 
WHERE
	LED.status = true AND LED.active_status = true AND LED.company_id IN (0, icompany_id) AND
	CASE WHEN ('icrdr' IN ('Dr', 'To') AND ivoucher_type = 35) THEN NOT(LED.acc_group = ANY(VCH.fin_groups)) --AND LED.bill_balance = false
		 WHEN ('icrdr' IN ('Cr', 'By') AND ivoucher_type = 35) THEN (LED.acc_group = ANY(VCH.fin_groups))
		 
		 WHEN ('icrdr' IN ('Dr', 'To') AND ivoucher_type = 36) THEN (LED.acc_group = ANY(VCH.fin_groups))
		 WHEN ('icrdr' IN ('Cr', 'By') AND ivoucher_type = 36) THEN NOT(LED.acc_group = ANY(VCH.fin_groups)) --AND LED.bill_balance = false
		 
		 WHEN ('icrdr' IN ('Cr', 'By') AND ivoucher_type = 10) THEN (LED.acc_group = ANY(VCH.fin_groups))
		 WHEN ('icrdr' IN ('Dr', 'To') AND ivoucher_type = 10) THEN (LED.acc_group = ANY(VCH.fin_groups))
		 ELSE LED.status = true
	END
ORDER BY
	LED.ledger_ename;$$, $$QtRPT$$, 2, $$Ascending$$, true);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	598,	0,	$$Text$$,	$$Ledger Code$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	598,	1,	$$Text$$,	$$Code$$,	27.30,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	598,	2,	$$Text$$,	$$Account Name$$,	37.28,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	598,	3,	$$Text$$,	$$Group Name$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	622,	0,	$$Text$$,	$$Ledger Code$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	622,	1,	$$Text$$,	$$Search Code$$,	10.00,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	622,	2,	$$Text$$,	$$Ledger Name$$,	54.45,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	622,	3,	$$Text$$,	$$Group Name$$,	45.87,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);


DELETE FROM public.dropdown_columns WHERE dropdown_id  IN(5031, 5032, 5033);
DELETE FROM public.dropdown_list WHERE dropdown_id  IN(5031, 5032, 5033);

INSERT INTO public.dropdown_list(dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5031, $$Customer Ledgers List (Bill Balance = true)$$, $$SELECT
	ledger_code, ledger_ename, ledger_eadd2, ledger_short
FROM
	public.acc_ledgers
WHERE
	status = true
	AND active_status = true
	AND bill_balance = true
	--AND /*company_id IN (0, icompany_id) AND*/
	AND acc_group = ANY(ARRAY(SELECT sub_group_codes
								FROM public.acc_groups
								WHERE group_id =  COALESCE(NULLIF(iledger_group, 0), 53)))
ORDER BY
	ledger_ename;$$, 1, $$A$$, 1, $$1,3$$, 15, true, 40);
	
INSERT INTO public.dropdown_list(dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5032, $$Ledger Groups (Bill Balance = true)$$, $$SELECT
	AGC.group_id, AGC.group_name, AGC.group_short
FROM
	public.acc_groups AG
	INNER JOIN public.acc_groups AGC ON AGC.group_id = ANY(AG.sub_group_codes)
WHERE
	AG.status = true AND AG.group_id IN (49,53) 
ORDER BY
	AG.group_name;$$, 1, $$A$$, 1, $$1,2$$, 10, false, 1);
	
INSERT INTO public.dropdown_list(dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5033, $$Supplier Ledgers List (Bill Balance = true)$$, $$SELECT
	ledger_code, ledger_ename, ledger_eadd2, ledger_short
FROM
	public.acc_ledgers
WHERE
	status = true
	AND active_status = true
	AND bill_balance = true
	AND company_id IN (0, icompany_id)
	AND CASE
			WHEN 'iledger_group' = 'Supplier' THEN acc_group = 49
			ELSE acc_group = ANY(ARRAY(SELECT sub_group_codes FROM public.acc_groups WHERE group_id = 53))
		END
ORDER BY
	ledger_ename;$$, 1, $$A$$, 1, $$1,3$$, 15, false, 30);

INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1133, 5031, 0, $$Text$$, $$Ledger Code$$, 0, false, $$Left$$, false);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1134, 5031,	1, $$Text$$, $$Account Name$$, 60, true, $$Left$$, true);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1135, 5031,	2, $$Text$$, $$Place$$, 40, true, $$Left$$,false);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1136, 5031,	3, $$Text$$, $$Code$$, 0, false, $$Left$$, true);	
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1137, 5032,	0, $$Text$$, $$ID$$, 0, false, $$Left$$, false);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1138, 5032, 1, $$Text$$, $$Group$$, 0, true, $$Left$$, true);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1139, 5032, 2, $$Text$$, $$Code$$, 0, false, $$Left$$, true);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1202, 5033, 0, $$Text$$, $$Code$$, 0, false, $$Left$$, false);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1203, 5033,	1, $$Text$$, $$Supplier Name$$,	60,	true, $$Left$$, true);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1204, 5033, 2, $$Text$$, $$Place$$,	40,	true, $$Left$$,	false);
INSERT INTO public.dropdown_columns(
	serial_id, dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)
	VALUES (1205, 5033, 3, $$Text$$, $$Short$$,	0,	false, $$Left$$, true);	
	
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
    VOLATILE PARALLEL UNSAFE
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
			ORDER BY CASE LEDGER.ledger_code WHEN 100013 THEN 1 ELSE 2 END, LEDGER.ledger_code;		RETURN NEXT icursor;
		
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

DROP FUNCTION public.fbillwise_payment;

CREATE OR REPLACE FUNCTION public.fbillwise_payment(
	iflag integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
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
	icheque_printname character varying DEFAULT NULL::character varying,
	icheque_accpayable boolean DEFAULT NULL::boolean,
	iremarks character varying DEFAULT NULL::character varying,
	invoicexml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	itds_amount numeric DEFAULT NULL::numeric,
	iadjust_mode character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'
    COST 100
    VOLATILE PARALLEL UNSAFE
    ROWS 1000

AS $BODY$

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE ixml        XML;
DECLARE voucherslno bigint;
DECLARE source_json JSON;
DECLARE temprow     RECORD;

BEGIN
	IF(iflag = 1)	--balance detail
	THEN
		OPEN icursor FOR
		SELECT
			INV.company_id, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			current_date - INV.bill_date AS days, INV.receipt, INV.discount,
			INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher, -RCT.payable AS receipt, -RCT.volume_disc AS discount,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = 'R' THEN (-ACC.payable-ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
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
						ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code
						AND ACC.voucher_no != ivoucher_no AND CASE WHEN iregional = false THEN ACC.company_id = icompany_id ELSE ACC.company_id > 0 END
					GROUP BY
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher, RCT.payable, RCT.volume_disc
				) AS INV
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
			CASE WHEN iregional = true THEN LEDGER.ledger_tadd2 ELSE LEDGER.ledger_eadd2 END AS ledger_place/*,
			CASE WHEN iregional = true THEN CONCAT(LEDGER.ledger_tadd1, E'\n', LEDGER.ledger_tadd2, E'\n', LEDGER.ledger_tadd3)
				 WHEN iregional = false THEN CONCAT(LEDGER.ledger_eadd1, E'\n', LEDGER.ledger_eadd2, E'\n', LEDGER.ledger_eadd3) END AS ledger_address*/
			FROM public.acc_ledgers LEDGER
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
			WHERE LEDGER.ledger_code = iledger_code;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)  --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 1);
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 1), '-', voucherslno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, 1, voucherslno, ivoucher_date::date, ivoucher_refno,
						ivoucher_date, ivoucher_refno, iuser_refno, ivoucher_amount, iledger_code,
						iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date, bill_date = ivoucher_date, bill_amount = ivoucher_amount,
					ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code, remarks = iremarks,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno, ivoucher_date,
					   ivoucher_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id);
		END LOOP;
		
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, user_refno, payment_mode,
			voucher_amount, advance_amount, ledger_code, opp_ledger_code, bank_commision, cheque_no, cheque_date,
			remarks, user_id, status, employee_id, cheque_printname, cheque_accpayable, voucher_code, tds_amount, adjust_mode)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iuser_refno, ipayment_mode,
					ivoucher_amount, iadvance_amount, iledger_code, iopp_ledger_code, ibank_commision,
					icheque_no, icheque_date, iremarks, iuser_id, true, string_to_array(iemployee_id, ',')::int[],
				    icheque_printname, icheque_accpayable, 1, itds_amount, iadjust_mode);
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;					
		
		IF (ipayment_mode = 'Cheque')
		THEN
			INSERT INTO public.acc_cheque_details(
				acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code,
				cheque_printname, cheque_no, cheque_date, cheque_amount, cheque_status, cheque_printed,
				cheque_accpayable, remarks, status, voucher_code)
				VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
						iopp_ledger_code, icheque_printname, icheque_no, icheque_date, (ivoucher_amount-itds_amount),
					   	'Issued', 'N', icheque_accpayable, CONCAT('Cheque No ', icheque_no, ' Issued On ', to_char(ivoucher_date, 'dd/MM/yy')),
						true, 1);
		END IF;
		
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT invoicexml))
		LOOP
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					    1, ivoucher_date, (xpath('//voucher_refno/text()', ixml))[1],
					    CASE WHEN (xpath('//user_refno/text()', ixml))[1]::text is null THEN '' ELSE (xpath('//user_refno/text()', ixml))[1]::text END,
						'P', 0, 'P', 'Dr', ipayment_mode,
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
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno,
						CASE WHEN iuser_refno is null THEN '' ELSE iuser_refno END,
						'R', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
						ivoucher_date, ivoucher_refno, ivoucher_date, iadvance_amount, iadvance_amount, 0,
						true, iremarks, CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END,
						iuser_id, ivoucher_refno);
		END IF;
		
		SELECT SUM(CASE WHEN trans_type = 'R' THEN (-payable-volume_disc) ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id;
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id;
		IF (ivoucher_amount != iadvance_amount) THEN
			RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', iadvance_amount, ivoucher_amount;
			RETURN;
		END IF;
		
		FOR temprow IN
			select bill_refno, origin_voucher, bill_amount, sum(payable) as payable
				from public.acc_pendings
				where acc_year = iacc_year and origin_voucher in (select origin_voucher from acc_pendings where acc_year = iacc_year and voucher_no = ivoucher_no)
				group by bill_refno, origin_voucher, bill_amount
		LOOP
			IF (temprow.payable < 0) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', temprow.bill_refno, temprow.payable;
				RETURN;
			END IF;
		END LOOP;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno;
--		SELECT ivoucher_no AS voucher_no, sms_name, CASE WHEN (is_active AND is_auto) THEN true ELSE false END AS autosms FROM sms_settings WHERE sms_name = CASE WHEN ivouchercode = 2 THEN 'Receipt' ELSE 'Payment' END;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)  --select
	THEN
		OPEN icursor FOR
		SELECT
			AVD.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(AVD.employee_id)) AS employee_name
			FROM public.acc_voucher_detail AVD
			WHERE AVD.acc_year = iacc_year AND AVD.voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)  --delete
	THEN		
		PERFORM public.faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>22, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ivoucher_refno, iuser_id=>iuser_id, ilog_remarks=>iremarks);
		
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
		SELECT LEDGER.ledger_code, LEDGER.ledger_ename
			FROM public.acc_ledgers LEDGER
				 INNER JOIN public.acc_groups ACCGROUP ON LEDGER.acc_group = any(ACCGROUP.sub_group_codes)
			WHERE LEDGER.status = true AND LEDGER.active_status = true AND
				  CASE WHEN ivoucher_no = 0 THEN ACCGROUP.group_id = 13 ELSE ACCGROUP.group_id IN (12, 25) END AND
				  --ACCGROUP.group_id = CASE WHEN ivoucher_no = 0 THEN 13 ELSE 12 END AND
				  LEDGER.company_id IN (0, icompany_id)
			ORDER BY CASE LEDGER.ledger_code WHEN 100013 THEN 1 ELSE 2 END, LEDGER.ledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)  --duplicate check no
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND cheque_no = icheque_no AND cheque_status != 'Cheque Returned' AND status = true;
		RETURN NEXT icursor;
					
	ELSIF (iflag = 8) --clear cheque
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

	ELSIF (iflag = 9)  --cheque return from supplier
	THEN
		UPDATE public.acc_cheque_details
			SET cheque_status = 'Canceled', status = false,
				remarks = CONCAT(remarks, E'\n', 'Cheque Canceled & Returned ', to_char(ivoucher_date, 'dd/MM/yy'), ' ', iremarks)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_pendings WHERE  acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 11)	--ledger closing balance
	THEN
		OPEN icursor FOR
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS total_balance
			FROM public.acc_vouchers
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id AND bill_date < ivoucher_date;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;
