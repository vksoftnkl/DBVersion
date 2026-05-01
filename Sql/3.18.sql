ALTER TABLE public.purchases
    ADD COLUMN pur_cgst_amt numeric;
ALTER TABLE public.purchases
    ADD COLUMN pur_sgst_amt numeric;
ALTER TABLE public.purchases
    ADD COLUMN pur_igst_amt numeric;
    
UPDATE public.purchases p
SET pur_cgst_amt = pd.cgst_amt,
    pur_sgst_amt = pd.sgst_amt,
    pur_igst_amt = pd.igst_amt
FROM (
    SELECT voucher_no,
           SUM(cgst_amt) AS cgst_amt,
           SUM(sgst_amt) AS sgst_amt,
           SUM(igst_amt) AS igst_amt
    FROM public.purchase_details
    GROUP BY voucher_no
) pd
WHERE pd.voucher_no = p.voucher_no;
    
ALTER TABLE public.purchases
    ADD COLUMN pur_sup_type character varying COLLATE pg_catalog."default";
    
update public.purchases set pur_sup_type = case when pur_igst_amt > 0 then 'Inter-State Purchase' else 'Local Purchase' end;
ALTER TABLE public.purchases
    ALTER COLUMN pur_sup_type SET NOT NULL;
    
    
    
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_loc_pur bigint;
	
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_igst_pur bigint;
        
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_cgst_tax bigint;
    
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_sgst_tax bigint;
	
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_igst_tax bigint;
	
ALTER TABLE public.purchase_details
    ADD COLUMN lgr_cess_tax bigint;
    
    
update public.purchase_details
set lgr_loc_pur = 100025,
	lgr_igst_pur = 100025,
	lgr_cgst_tax = 100092,
	lgr_sgst_tax = 100092,
	lgr_igst_tax = 100092,
	lgr_cess_tax = 100139;   
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_loc_pur SET NOT NULL;
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_igst_pur SET NOT NULL;
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_cgst_tax SET NOT NULL;
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_sgst_tax SET NOT NULL;
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_igst_tax SET NOT NULL;
	
ALTER TABLE public.purchase_details
    ALTER COLUMN lgr_cess_tax SET NOT NULL;
    
   
            
--insert table columns
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2405,	506,	72,	$$cgst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2406,	506,	73,	$$cgst_amt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2407,	506,	74,	$$sgst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2408,	506,	75,	$$sgst_amt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2409,	506,	76,	$$igst_perc$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2410,	506,	77,	$$igst_amt$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2411,	506,	78,	$$lgr_loc_pur$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2412,	506,	79,	$$lgr_cgst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2413,	506,	80,	$$lgr_sgst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2414,	506,	81,	$$lgr_igst_pur$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2415,	506,	82,	$$lgr_igst_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	2416,	506,	83,	$$lgr_cess_tax$$,	10.00,	$$f$$,	$$f$$,	0,	$$f$$,	0,	45);



--fpurchase function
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
	ipurchase_type character varying DEFAULT NULL::character varying,
	iimage_json json DEFAULT NULL::json,
	itotal_cgst_amt numeric DEFAULT NULL::numeric,
	itotal_sgst_amt numeric DEFAULT NULL::numeric,
	itotal_igst_amt numeric DEFAULT NULL::numeric,
	ipur_sup_type character varying DEFAULT NULL::character varying)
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

DECLARE json_item JSONB;  -- Variable to hold each JSON object
DECLARE json_detail JSONB;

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
			DELETE FROM public.voucher_images WHERE vimg_acc_year = iacc_year AND vimg_vch_no = ivoucher_no;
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
			tcs_perc, tcs_amt, purchase_rcid, session_id, copy_status, transporter_id, purchase_type,
			pur_cgst_amt, pur_sgst_amt, pur_igst_amt, pur_sup_type)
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
					ipurchase_rcid, isession_id, purrec.copy_status, itransporter_id, ipurchase_type,
				    itotal_cgst_amt, itotal_sgst_amt, itotal_igst_amt, ipur_sup_type) RETURNING pur_id INTO purid;
					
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
		
		--insert attachments
		json_detail := iimage_json->'ImageJSON'; -- Extract the JSON array
		
		FOR json_item IN SELECT * FROM jsonb_array_elements(json_detail::JSONB)
    	LOOP
			INSERT INTO public.voucher_images(
				vimg_branch_id, vimg_tenant_id, vimg_acc_year, vimg_vch_no, vimg_file_data, vimg_file_name, vimg_file_type, vimg_file_size, vimg_uploaded_at, vimg_description)
				VALUES (1, 1, iacc_year, ivoucher_no, (json_item->>'Data')::BYTEA, json_item->>'Name', json_item->>'Type', json_item->>'Size', NOW(), json_item->>'Desc');
		END LOOP;		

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
					 		((xpath('//cgst_perc/text()', ixml))[1]::text)::numeric,  --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		((xpath('//cgst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		((xpath('//sgst_perc/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		((xpath('//sgst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
					 		((xpath('//igst_perc/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
					 		((xpath('//igst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxamt/text()', ixml))[1]::text)::numeric END,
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
						((xpath('//cgst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						((xpath('//sgst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxamt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						((xpath('//igst_amt/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//taxamt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cessamt/text()', ixml))[1]::text)::numeric, ipayable_amt,
						((xpath('//slno/text()', ixml))[1]::text)::integer,
						((xpath('//itemid/text()', ixml))[1]::text)::integer,
						((xpath('//unitid/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true,
					    ((xpath('//cgst_perc/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						((xpath('//sgst_perc/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//taxperc/text()', ixml))[1]::text)::numeric)/2)::numeric,3) END,
						((xpath('//igst_perc/text()', ixml))[1]::text)::numeric, --CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//taxperc/text()', ixml))[1]::text)::numeric END,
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
		/*IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO ipurchase_type
				FROM public.acc_vouchers AV
		 			 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', ipurchase_type;
			RETURN;
		END IF;*/
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (
    		SELECT 1
    			FROM public.acc_vouchers
    			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
    			HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) != 0.00 --> 0.01
		)
		THEN
    		SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, ' ', AV.voucher_crdr), E'\n'),
				    ABS(SUM(CASE WHEN AV.voucher_crdr = 'Cr' THEN AV.amount ELSE -AV.amount END))
    			INTO ilog_remarks, itcs_amt
    			FROM public.acc_vouchers AV
    				INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

    		--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
			RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        	USING DETAIL = format('Difference Amount: %s', itcs_amt),
              	HINT = format('Remarks: %s', ilog_remarks),
              	ERRCODE = 'P0001';
			  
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
		SELECT SUM(DTL.recd_qty + DTL.free_qty) INTO ibags_count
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
			   CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led,
			   PD.cgst_perc, PD.cgst_amt, PD.sgst_perc, PD.sgst_amt, PD.igst_perc, PD.igst_amt,
			   PD.lgr_loc_pur, PD.lgr_igst_pur, PD.lgr_cgst_tax, PD.lgr_sgst_tax, PD.lgr_igst_tax, PD.lgr_cess_tax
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
				PD.inward_qty, PD.inward_no, UNIT.unit_desc, PD.item_slno, RATE.profit_type, RATE.roundoff, UNIT.decimal_count, ITEM.service_item,
			    PD.cgst_perc, PD.cgst_amt, PD.sgst_perc, PD.sgst_amt, PD.igst_perc, PD.igst_amt,
			    PD.lgr_loc_pur, PD.lgr_igst_pur, PD.lgr_cgst_tax, PD.lgr_sgst_tax, PD.lgr_igst_tax, PD.lgr_cess_tax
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
		DELETE FROM public.voucher_images WHERE vimg_acc_year = iacc_year AND vimg_vch_no = ivoucher_no;
		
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
			   (SELECT COUNT(*) FROM public.acc_ledger_notes WHERE ledger_code = SUP.sup_id AND status = true) AS rmkscount,
			   CASE WHEN SUP.state_code = COMP.state_code THEN true ELSE false END AS local_purchase
			FROM public.suppliers SUP
				 INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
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
			CASE WHEN ITEM.batch_config = 0 THEN 'OFF' ELSE 'ON' END AS batch_led,
			TAX.sgst_pur_perc, TAX.cgst_pur_perc, TAX.igst_pur_perc,
			TAX.sgst_pur_lgr, TAX.sgst_purtax_lgr, TAX.cgst_purtax_lgr, TAX.igst_pur_lgr, TAX.igst_purtax_lgr, TAX.cess_purtax_lgr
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
		
	ELSIF (iflag = 31)	--select image list
	THEN
		OPEN icursor FOR
		SELECT vimg_file_data, vimg_file_name, vimg_file_type, vimg_file_size, vimg_description FROM public.voucher_images WHERE vimg_acc_year = iacc_year AND vimg_vch_no = ivoucher_no;
		RETURN NEXT icursor;		
		
	END IF;
END;
$BODY$;



--fx_supplier_payment
DROP FUNCTION app_utils.fx_supplier_payment;

CREATE OR REPLACE FUNCTION app_utils.fx_supplier_payment(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	iledger_code bigint DEFAULT NULL::bigint,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	iadjust_mode character varying DEFAULT NULL::character varying,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iadvance_amount numeric DEFAULT NULL::numeric,
	itds_amount numeric DEFAULT NULL::numeric,
	ipayment_mode character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iuser_name character varying DEFAULT NULL::character varying,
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
    		INV.receipt, INV.discount, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
		FROM (
    		SELECT
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		-RCT.payable AS receipt,
				-RCT.volume_disc AS discount,
        		SUM(CASE WHEN ACC.status = TRUE AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0  END) AS paid,
        		SUM(CASE WHEN ACC.trans_type = 'R' THEN -ACC.payable  ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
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
        			WHERE branch_id = ibranch_id
							AND company_id = icompany_id
							AND acc_year = iacc_year
            				AND voucher_no = ivoucher_no 
            				AND is_voucher_entry = TRUE
    			) RCT ON RCT.origin_voucher = ACC.origin_voucher
    		WHERE
				ACC.branch_id = ibranch_id
				AND ACC.company_id = icompany_id
        		AND ACC.acc_year = iacc_year
        		AND ACC.ledger_code = iledger_code
        		AND ACC.voucher_no != ivoucher_no
    		GROUP BY
        		ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
        		RCT.payable, RCT.volume_disc
			) AS INV
			INNER JOIN public.companys COMP ON COMP.comp_id = INV.company_id
		WHERE
    		INV.balance != 0 OR INV.cheque_amount != 0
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
				AND (ibranch_id = 0 OR tender_id = (SELECT conf_value::int FROM public.configs WHERE conf_id = 110))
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
									  AND voucher_code = 1);
									  
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/')
									 	FROM public.companys
									 	WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 1), '-', tmp_vch_slno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, bill_amount, ledger_code, opp_ledger_code, voucher_status, remarks,
				status, user_id, counter, session_id, employee_id, branch_id)
				VALUES (iacc_year, icompany_id, 1, tmp_vch_slno, ivoucher_date, ivoucher_refno, ibill_date, ivoucher_refno, iuser_refno,
						ivoucher_amount, iledger_code, iopp_ledger_code, true, iremarks, true, iuser_id, icounter, isession_id,
						string_to_array(iemployee_id,',')::integer[], ibranch_id) RETURNING trans_id INTO ivoucher_no;
						
			INSERT INTO public.acc_voucher_trxs(
				avt_branch_id, avt_tenant_id, avt_comp_id, avt_acc_year, avt_sess_id, avt_vchr_type, avt_vchr_no, avt_vchr_date, avt_bill_date,
				avt_vchr_refno, avt_bill_refno, avt_user_refno, avt_employee_id, /*avt_tender_id, avt_tender_type,*/ avt_pay_mode, avt_adj_mode, avt_vchr_amount, avt_adv_amount,
				avt_tds_amount, avt_lgr_code, avt_opplgr_code, avt_pay_notes, avt_user_id, avt_pay_status, avt_act_history,
				avt_created_on, avt_created_by, avt_refund_amt, avt_device_type)
				VALUES (ibranch_id, itenant_id, icompany_id, iacc_year, isession_id, 1, ivoucher_no, ivoucher_date, ibill_date,
						ivoucher_refno, ivoucher_refno, iuser_refno, string_to_array(iemployee_id,',')::BIGINT[], /*itender_id, itender_type,*/ ipayment_mode,
						iadjust_mode, ivoucher_amount, iadvance_amount, itds_amount, iledger_code, iopp_ledger_code, iremarks, iuser_id, TRUE,
						CONCAT(TO_CHAR(NOW(), '[dd/MM/yy hh:mm AM]'), ' Created By ', iuser_name, ' @ ', icounter), NOW(), iuser_name, 0, idevice_type);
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
				
		jdetail := ijson_data->'VoucherJson'; -- Extract the JSON array
		
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, branch_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno, ivoucher_date,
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
				VALUES (icompany_id, ibranch_id, itenant_id, iacc_year, isession_id, 1, ivoucher_no, ivoucher_date, ivoucher_refno,
						iledger_code, (item->>'Type')::INT, (item->>'Id')::INT, (item->>'Lgr')::BIGINT, (item->>'Amt')::NUMERIC,
						(item->>'SChrg')::NUMERIC, (item->>'SAmt')::NUMERIC, (item->>'Total')::NUMERIC, (item->>'Refund')::NUMERIC,
						item->>'Bank', item->>'CardNo', NULLIF(item ->> 'Date', '')::DATE, NULL, NULL, NULL, NULL, 'N',
						NULL, iuser_id, icounter, TRUE, FALSE, item->>'Notes', NOW(), iuser_name);
						
			IF ((item->>'Type')::INT = 2) THEN	--Cheque
				INSERT INTO public.acc_cheque_details(
					acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code, cheque_no,
					cheque_amount, cheque_date, cheque_status, remarks, status, voucher_code)
					VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code, (item->>'Lgr')::BIGINT,
							item->>'CardNo', (item->>'Total')::NUMERIC, (item->>'Date')::DATE, 'Issued',
							CONCAT('Cheque No ', item->>'CardNo', ' Issued On ', to_char(ivoucher_date, 'dd/MM/yy')), true, 1);
							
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
					VALUES (ivoucher_no, iacc_year, icompany_id, 1, ivoucher_date, ivoucher_refno,
							item->>'UsrRefNo', 'R', 1, 'P', 'Cr', ipayment_mode, ivoucher_no, iledger_code, iopp_ledger_code,
							ivoucher_date, ivoucher_refno, ivoucher_date, -(item->>'Payable')::NUMERIC, -(item->>'Payable')::NUMERIC, 0,
							true, iremarks, (item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			ELSE
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno, branch_id)
					VALUES (ivoucher_no, iacc_year, (item->>'CompId')::INTEGER,
						    1, ivoucher_date, item->>'VchRefNo',
					   		CASE WHEN item->>'UsrRefNo' IS NULL THEN '' ELSE item->>'UsrRefNo' END,
							'P', 0, 'P', 'Dr', ipayment_mode,
					    	(item->>'OrginVoucher')::BIGINT,
					    	iledger_code, iopp_ledger_code, (item->>'BillDate')::DATE,
					    	item->>'BillRefNo', (item->>'DueDate')::DATE,
					    	(item->>'BillAmount')::NUMERIC, (item->>'Payable')::NUMERIC,
					    	(item->>'Disc')::NUMERIC, true, iremarks,
					    	(item->>'Status')::BOOLEAN, iuser_id, ivoucher_refno, ibranch_id);
			END IF;
		END LOOP;
		
		SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ivoucher_amount
			FROM public.acc_pendings
			WHERE branch_id = ibranch_id
				AND company_id = icompany_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		SELECT SUM(CASE WHEN voucher_crdr = 'Cr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
				AND company_id = icompany_id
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
					AND company_id = icompany_id
					AND acc_year = iacc_year
					AND origin_voucher IN (SELECT origin_voucher FROM public.acc_pendings
										   		WHERE branch_id = ibranch_id
										   			AND company_id = icompany_id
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
    		JOIN public.wapp_settings WAPP ON WAPP.wap_vchr_code = 1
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
    		AND LGR.company_id IN (0, icompany_id)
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
			SET conf_value = ivoucher_refno WHERE conf_id = 110;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;



--supplier payment whats app setting
INSERT INTO public.wapp_settings(
	wap_vchr_code, wap_vchr_name, wap_vchr_enbl, wap_to_cust, wap_to_intrn, wap_on_create, wap_on_update, wap_attach_pdf, wap_pdf_template, wap_template_text, wap_template_sql, wap_response_sql, wap_copyto_nos, wap_created_at, wap_updated_at, wap_print_grp)
	VALUES (1, $$Supplier Payment$$, false, true, false, true, true, false, 0, $$Hello [ledger_ename],

This is to inform you that a payment of ₹[avt_vchr_amount] has been successfully made to your account on [vchr_date].

Payment Details:
• Mode of Payment: [avt_pay_mode]
• Ref No: [avt_vchr_refno]
• Remarks:

Thank you for your continued support.

Best regards,
[comp_name]
📞 [comp_phone] | 🌐 www.vksoftsolution.com$$, $$SELECT
	LGR.ledger_ename,
	COALESCE(NULLIF(LGR.whatsapp_no, ''), LGR.ledger_phone) AS whatsapp_no,
	TO_CHAR(AVT.avt_vchr_date, 'dd/MM/yyyy') AS vchr_date,
	AVT.avt_vchr_refno,
	AVT.avt_vchr_amount,
	AVT.avt_pay_mode,
	AVT.avt_pay_notes,
	COM.comp_name,
	COM.comp_phone
FROM
	public.acc_voucher_trxs AVT
	INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AVT.avt_lgr_code
	INNER JOIN public.companys COM ON COM.comp_id = AVT.avt_comp_id
WHERE
	AVT.avt_branch_id = :ibranch_id
	AND AVT.avt_comp_id = :icomp_id
	AND AVT.avt_acc_year = ':iacc_year'
	AND AVT.avt_vchr_no = :ivoucher_no;$$, $$UPDATE
	public.acc_voucher_trxs
SET
	avt_wapp_status = 'Y'
WHERE
	avt_branch_id = :ibranch_id
	AND avt_comp_id = :icomp_id
	AND avt_acc_year = ':iacc_year'
	AND avt_vchr_no = :ivoucher_no;$$, NULL, NULL, NULL, 17);
	



--app_utils.fx_printing_master
DROP FUNCTION app_utils.fx_printing_master;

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
	iquery_json json DEFAULT NULL::json,
	ipstyl_platform character varying DEFAULT NULL::character varying)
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
DECLARE tempxml XML;

BEGIN
	IF (iflag = 1) THEN			--insert	
		IF NOT EXISTS (SELECT 1 FROM public.printing_group_style WHERE pstyl_id = ipstyl_id)
		THEN
			ipstyl_id := (select coalesce(max(pstyl_id),0)+1 from public.printing_group_style where pstyl_id < 5000);
			
			INSERT INTO public.printing_group_style(
				pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml, pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, created_on, created_by, pstyl_default, pstyl_platform)
				VALUES (ipstyl_id, ipstyl_group_id, ipstyl_name, ipstyl_size, ipstyl_method, ipstyl_media, ipstyl_xml, ipstyl_machine, ipstyl_sql, ipstyl_preview, ipstyl_status, NOW(), iuser_name, ipstyl_default, ipstyl_platform);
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
					modified_by = iuser_name,
					pstyl_platform = ipstyl_platform
				WHERE pstyl_id = ipstyl_id;
				
			DELETE FROM public.printing_style_sql WHERE pssql_style_id = ipstyl_id;
		END IF;
		
		-- insert style sql's
		jdetail := iquery_json->'DetailJSON'; -- Extract the JSON array
		 
		FOR item IN SELECT * FROM jsonb_array_elements(jdetail::JSONB)
    	LOOP
			INSERT INTO public.printing_style_sql(
				pssql_style_id, pssql_slno, pssql_sql, pssql_status, created_on, created_by)
				VALUES (ipstyl_id, (item->>'slno')::INT, item->>'sql', true, NOW(), iuser_name);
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
		SELECT pgrp_id, pgrp_name FROM public.printing_group_list ORDER BY pgrp_name;
		RETURN icursor;
		
	ELSIF (iflag = 6)	-- select print util
	THEN
		OPEN icursor FOR
		SELECT pstyl_method, pstyl_media, pstyl_xml, pstyl_machine, pstyl_sql
			FROM public.printing_group_style
			WHERE pstyl_id = ipstyl_id;
		RETURN icursor;
		
	ELSIF (iflag = 7) 	--select active style of group
	THEN 
		OPEN icursor FOR
		SELECT pstyl_id, pstyl_name, pstyl_default, pstyl_preview
			FROM public.printing_group_style
			WHERE pstyl_group_id = ipstyl_id
				  AND (ipstyl_group_id IS NULL OR pstyl_default = true)
				  AND pstyl_platform = ipstyl_platform
			ORDER BY pstyl_name;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--select group list (to make default print)
	THEN
		OPEN icursor FOR
		SELECT GRP.pgrp_id, GRP.pgrp_name, PRT.pstyl_id, PRT.pstyl_name
			FROM public.printing_group_list GRP
				 LEFT JOIN LATERAL (
					 SELECT pstyl_id, pstyl_name
					 	FROM public.printing_group_style
					 	WHERE pstyl_group_id = GRP.pgrp_id AND pstyl_default = true
					 	LIMIT 1
				 ) PRT ON TRUE
			ORDER BY GRP.pgrp_name;
		RETURN icursor;
		
	ELSIF (iflag = 9) THEN		--save default print setting
		FOREACH tempxml in array xpath('//VoucherList', XMLPARSE(CONTENT iuser_name))
		LOOP
			UPDATE public.printing_group_style
				SET pstyl_default = false
				WHERE pstyl_group_id = ((xpath('//group_id/text()', tempxml))[1]::text)::integer;
				
			UPDATE public.printing_group_style
				SET pstyl_default = true
				WHERE pstyl_id = ((xpath('//style_id/text()', tempxml))[1]::text)::integer;
		END LOOP;

		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	END IF;
END;
$BODY$;



--app_utils.fx_line_collection
--DROP FUNCTION IF EXISTS app_utils.fx_line_collection;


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



drop index idx_acc_pendings_ledger_code;
drop index idx_acc_pendings_voucher_no;
drop index idx_acc_pendings_company_id;
drop index idx_fkey_acc_pendings_voucher_code;
drop index idx_acc_pendings_origin_voucher;

CREATE INDEX idx_acc_pen_orgn_vchr
    ON public.acc_pendings USING btree
    (branch_id ASC NULLS LAST, company_id ASC NULLS LAST, acc_year COLLATE pg_catalog."default" ASC NULLS LAST, origin_voucher ASC NULLS LAST);
    
CREATE INDEX idx_acc_pend_lgr_code
    ON public.acc_pendings USING btree
    (branch_id ASC NULLS LAST, company_id ASC NULLS LAST, acc_year COLLATE pg_catalog."default" ASC NULLS LAST, ledger_code ASC NULLS LAST);    
    
CREATE INDEX idx_acc_pend_vchr_no
    ON public.acc_pendings USING btree
    (branch_id ASC NULLS LAST, company_id ASC NULLS LAST, acc_year COLLATE pg_catalog."default" ASC NULLS LAST, voucher_no ASC NULLS LAST);    
    
    

ALTER TABLE public.printing_group_style
    ADD COLUMN pstyl_platform character varying COLLATE pg_catalog."default";
update public.printing_group_style set pstyl_platform = 'Linux';
alter table public.printing_group_style alter column pstyl_platform set not null;

delete from public.printing_style_sql where pssql_style_id in (select pstyl_id from printing_group_style where pstyl_group_id = 8);
delete from printing_group_style where pstyl_group_id = 8;

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (231, 7, $$Print Settings$$, false, true, 1.1, null, null, null, null);
	
update public.printing_group_style set pstyl_default = false and pstyl_group_id = 8;

CREATE INDEX IF NOT EXISTS idx_ord_item_detal
    ON public.sales_order_details USING btree
    (acc_year COLLATE pg_catalog."default" ASC NULLS LAST, item_id ASC NULLS LAST, unit_id ASC NULLS LAST, so_completed ASC NULLS LAST, so_canceled ASC NULLS LAST);    
    
alter table public.printing_style_sql alter column pssql_id set data type bigint;
CREATE SEQUENCE public.printing_style_sql_pssql_id_seq
    INCREMENT 1
    START 1000
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1;
alter table printing_style_sql alter column pssql_id set DEFAULT nextval('printing_style_sql_pssql_id_seq'::regclass);    



INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5011,17,$$4 INCH PAYMENT [ENG] WIN$$,$$120 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" programmer="Aleksey Osipov" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" marginsBottom="0" border="0" watermark="0" marginsTop="0" watermarkOpacity="0" borderColor="" marginsRight="0" marginsLeft="0" orientation="0" pageWidth="401" pageNo="1" borderWidth="1" watermarkPixmap="" borderStyle="solid" pageHeight="1188">
    <ReportBand name="MasterHeaderBand1" height="274" showInGroup="0" width="401" type="MasterHeader" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(0,0,0,255)" name="Title" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="2" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(255,255,255,255)" width="401" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="PAYMENT" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Company Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="47" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_address1] [comp_address2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Company Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="28" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_name]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(0,0,0,255)" name="Company Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="65" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field5" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="83" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment No :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment Number" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="83" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="311" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_bill_refno]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment date" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="311" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field8" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Date :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field9" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="123" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Time :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment time" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="123" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="311" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_time]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field11" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="143" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Paid To" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Supplier Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="163" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="    [ledger_ename]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Supplier Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="183" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Supplier Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="201" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="55" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hLeft" renderingMode="0" left="319" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="55" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(0,0,0,255)" name="Paid Amount" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hCenter" renderingMode="0" left="81" fontColor="rgba(255,255,255,255)" width="239" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_amount]" printing="1" format="N#,###.##2" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(0,0,0,255)" name="Number to words" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="1" fontFamily="Arial" top="244" aligmentH="hCenter" renderingMode="0" left="81" fontColor="rgba(255,255,255,255)" width="239" aligmentV="vTop" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" height="38" startNewNumeration="0" width="401" startNewPage="0" type="MasterData" groupingField="" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="spacer2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="38" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="81" fontColor="rgba(0,0,0,255)" width="320" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[tender_name] - [atd_tndr_amt]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="20" aligmentH="hLeft" renderingMode="0" left="81" fontColor="rgba(0,0,0,255)" width="320" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[cheque_no]   [cheque_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand name="MasterFooterBand1" height="78" showInGroup="0" width="401" type="MasterFooter" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field3" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Total Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field4" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="99" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[previous_balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field6" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="232" fontColor="rgba(0,0,0,255)" width="169" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field7" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="232" fontColor="rgba(0,0,0,255)" width="169" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field10" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="99" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field12" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remaining Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field13" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="40" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" Remarks : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field14" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="40" aligmentH="hLeft" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="267" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_pay_notes]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field15" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="60" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="401" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="18" fontStrikeout="0"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5017,8,$$A5 EXTENED REC (ENG) WIN$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" programmer="Aleksey Osipov" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" marginsBottom="596" border="0" watermark="0" marginsTop="20" watermarkOpacity="0" borderColor="" marginsRight="20" marginsLeft="20" orientation="0" pageWidth="840" pageNo="1" borderWidth="1" watermarkPixmap="" borderStyle="solid" pageHeight="1188">
    <ReportBand name="MasterHeaderBand1" height="189" showInGroup="0" width="800" type="MasterHeader" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="14" borderBottom="rgba(0,0,0,255)" name="Title" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(255,255,255,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="RECEIPT" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="28" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="16" borderBottom="rgba(255,255,255,255)" name="Company Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="29" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_name]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Company Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="59" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_address1] [comp_address2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Company phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="84" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Phone : [comp_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="Customer Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hLeft" renderingMode="0" left="164" fontColor="rgba(0,0,0,255)" width="358" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_ename]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field6" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hRight" renderingMode="0" left="521" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="No :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Receipt Number" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hRight" renderingMode="0" left="571" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_bill_refno]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Receipt Date" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hRight" renderingMode="0" left="571" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field9" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hRight" renderingMode="0" left="521" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Date :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Customer Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="404" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_eadd1] [ledger_eadd2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Customer Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="404" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_phone] " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="field12" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hRight" renderingMode="0" left="521" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Time :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Receipt Time" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hRight" renderingMode="0" left="571" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_time]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field17" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="47" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="From " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" height="44" startNewNumeration="0" width="800" startNewPage="0" type="MasterData" groupingField="" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="Tender Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[tender_name] : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="Tender Amt" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[atd_tndr_amt]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Spacing" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="428" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Cheque Details" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="22" aligmentH="hLeft" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[cheque_no]   [cheque_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field20" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="22" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" height="205" width="800" type="ReportSummary" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Received Amount : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="14" borderBottom="rgba(255,255,255,255)" name="field2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_amount]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field3" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="428" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field4" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="30" aligmentH="hLeft" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="40" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field5" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="30" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="40" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field7" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[previous_balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field8" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Total Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field10" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remaining Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field11" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[balance]  " printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field13" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="130" aligmentH="hLeft" renderingMode="0" left="304" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_pay_notes]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field14" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="130" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remarks : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field15" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="428" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field16" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="428" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field18" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="160" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Received By : [salesman_name] " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field19" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="185" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5008,17,$$A5 PAYMENT EXTENDED [ENG] LINUX$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="20" marginsBottom="596" borderColor="" pageHeight="1188" borderWidth="1" orientation="0" pageWidth="840" watermark="0" pageFormat="A4" marginsTop="20" pageNo="1" marginsLeft="20" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="800" name="MasterHeaderBand1" bandNo="1" height="348" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="78" printing="1" fontSize="10" name="field15" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_phone]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="253" printing="1" fontSize="9" name="field12" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_phone]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="2" printing="1" fontSize="14" name="field13" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="PAYMENT" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="228" printing="1" fontSize="9" name="field53" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="10" name="field2" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="228" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="128" printing="1" fontSize="10" name="field16" textWrap="0" format="Ddd.MM.yyyy" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="Dyyyy-MM-dd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="228" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="203" printing="1" fontSize="12" name="field9" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="    [ledger_ename]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="16" name="field19" textWrap="0" format="N#,###.##2" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="377" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="199" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="308" printing="1" fontSize="10" name="field22" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="377" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" ZValue="11" left="199" autoHeight="0" fontFamily="Tahoma [MS  ]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="28" printing="1" fontSize="16" name="field3" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_name]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="53" printing="1" fontSize="10" name="field4" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_address1] [comp_address2]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="178" printing="1" fontSize="10" name="field5" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="  Paid To :" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="153" printing="1" fontSize="10" name="field6" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="228" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="10" name="field10" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment No :" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="128" printing="1" fontSize="10" name="field14" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Date :" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="153" printing="1" fontSize="10" name="field17" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Time :" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="12" name="field1" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="118" autoHeight="0" fontFamily="Arial" height="70"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="575" autoHeight="0" fontFamily="Arial" height="70"/>
    </ReportBand>
    <ReportBand type="MasterData" width="800" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="44" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="10" name="field36" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="458" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]   [cheque_date]" ZValue="11" left="199" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field27" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="458" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[tender_name] - [atd_tndr_amt]" ZValue="11" left="199" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field25" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="44"/>
    </ReportBand>
    <ReportBand type="MasterFooter" width="800" name="MasterFooterBand1" bandNo="1" height="95" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="11" name="field40" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="379" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="278" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="11" name="field43" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Remarks : " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="75" printing="1" fontSize="10" name="field44" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="11" name="field18" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance : " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="11" name="field11" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]" ZValue="11" left="278" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="field20" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="255" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="402" autoHeight="0" fontFamily="Arial" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="10" name="field21" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="255" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="402" autoHeight="0" fontFamily="Arial" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field23" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="278" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field24" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance : " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$false$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5015,8,$$3 INCH REC (ENG) WIN$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" orientation="0" pageFormat="A4" watermark="0" marginsTop="0" watermarkOpacity="0" pageNo="1" pageHeight="1188" watermarkPixmap="" marginsLeft="0" borderColor="" borderStyle="solid" borderWidth="1" pageWidth="294" marginsRight="0" marginsBottom="0">
    <ReportBand name="MasterHeaderBand1" width="294" bandNo="1" type="MasterHeader" height="126" showInGroup="0">
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="11" height="24" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(0,0,0,255)" fontColor="rgba(255,255,255,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Title" value="RECEIPT" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="24" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company Name" value="[comp_name]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="44" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company Address" value="[comp_address1] [comp_address2]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="57" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company phone" value="Phone : [comp_phone]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Name" value="[ledger_ename]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field6" value="No :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Number" value="[avt_bill_refno]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Date" value="[avt_vchr_date]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field9" value="Date :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Address" value="[ledger_eadd1] [ledger_eadd2]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Phone" value="[ledger_phone] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field12" value="Time :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Time" value="[avt_vchr_time]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
    </ReportBand>
    <ReportBand groupingField="" name="MasterDataBand1" width="294" bandNo="1" type="MasterData" startNewNumeration="0" dataSourceName="" startNewPage="0" height="38">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Name" value="[tender_name] : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Amt" value="[atd_tndr_amt]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Spacing" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hCenter" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Cheque Details" value="      [cheque_no]   [cheque_date]" fontItalic="1" borderRight="rgba(0,0,0,255)" left="0" textWrap="1"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" width="294" bandNo="1" type="ReportSummary" height="140">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field1" value="Received Amount : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="14" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field2" value="[avt_vchr_amount]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field3" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hRight" fontSize="8" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="243" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field4" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" fontItalic="1" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field5" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field7" value="[previous_balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field8" value="Total Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field10" value="Remaining Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field11" value="[balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="9" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field13" value="[avt_pay_notes]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field14" value="Remarks : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field15" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field16" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="110" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field18" value="Received By : [salesman_name] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="125" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field19" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5007,17,$$4 INCH PAYMENT [ENG] LINUX$$,$$120 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="0" marginsBottom="0" borderColor="" pageHeight="1188" borderWidth="1" orientation="0" pageWidth="401" watermark="0" pageFormat="A4" marginsTop="0" pageNo="1" marginsLeft="0" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="401" name="MasterHeaderBand1" bandNo="1" height="274" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="65" printing="1" fontSize="7" name="field15" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="201" printing="1" fontSize="7" name="field12" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="2" printing="1" fontSize="11" name="field13" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="PAYMENT" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="183" printing="1" fontSize="7" name="field53" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="83" printing="1" fontSize="8" name="field2" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="311" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="8" name="field16" textWrap="0" format="Ddd.MM.yyyy" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="311" fontUnderline="0" type="label" input_format="Dyyyy-MM-dd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontSize="10" name="field9" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="    [ledger_ename]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field19" textWrap="0" format="N#,###.##2" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="239" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="244" printing="1" fontSize="8" name="field22" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="239" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="28" printing="1" fontSize="10" name="field3" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="19"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="47" printing="1" fontSize="7" name="field4" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_address1] [comp_address2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="143" printing="1" fontSize="8" name="field5" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="  Paid To :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="123" printing="1" fontSize="8" name="field6" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="311" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="179" printing="1" fontSize="12" name="field8" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="83" printing="1" fontSize="8" name="field10" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment No :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="8" name="field14" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Date :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="123" printing="1" fontSize="8" name="field17" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Time :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field1" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="55"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="319" autoHeight="0" fontFamily="Arial" height="55"/>
    </ReportBand>
    <ReportBand type="MasterData" width="401" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="38" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="8" name="field36" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="320" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]   [cheque_date]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field27" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="320" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[tender_name] - [atd_tndr_amt]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field25" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="38"/>
    </ReportBand>
    <ReportBand type="MasterFooter" width="401" name="MasterFooterBand1" bandNo="1" height="78" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontSize="9" name="field40" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="267" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontSize="9" name="field43" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Remarks : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="60" printing="1" fontSize="8" name="field44" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="9" name="field18" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="9" name="field11" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="99" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="11" name="field20" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="169" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="232" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field21" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="169" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="232" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field23" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="99" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field24" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$false$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5009,17,$$A5 PAYMENT ORIGINAL SIZE [ENG] LINUX$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="20" marginsBottom="20" borderColor="" pageHeight="840" borderWidth="1" orientation="0" pageWidth="592" watermark="0" pageFormat="A5" marginsTop="20" pageNo="1" marginsLeft="20" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="552" name="MasterHeaderBand1" bandNo="1" height="348" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="78" printing="1" fontSize="10" name="field15" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="253" printing="1" fontSize="9" name="field12" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="2" printing="1" fontSize="14" name="field13" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="PAYMENT" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="228" printing="1" fontSize="9" name="field53" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="10" name="field2" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="110" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="128" printing="1" fontSize="10" name="field16" textWrap="0" format="Ddd.MM.yyyy" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="Dyyyy-MM-dd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="110" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="203" printing="1" fontSize="12" name="field9" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="    [ledger_ename]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="16" name="field19" textWrap="0" format="N#,###.##2" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="377" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="308" printing="1" fontSize="10" name="field22" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="377" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS  ]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="28" printing="1" fontSize="16" name="field3" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="53" printing="1" fontSize="10" name="field4" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_address1] [comp_address2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="178" printing="1" fontSize="10" name="field5" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="  Paid To :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="153" printing="1" fontSize="10" name="field6" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="429" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="110" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="10" name="field10" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment No :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="128" printing="1" fontSize="10" name="field14" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Date :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="153" printing="1" fontSize="10" name="field17" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="111" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Time :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="12" name="field1" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="70"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="278" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="457" autoHeight="0" fontFamily="Arial" height="70"/>
    </ReportBand>
    <ReportBand type="MasterData" width="552" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="44" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="10" name="field36" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="458" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]   [cheque_date]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field27" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="458" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[tender_name] - [atd_tndr_amt]" ZValue="11" left="81" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field25" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="82" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="44"/>
    </ReportBand>
    <ReportBand type="MasterFooter" width="552" name="MasterFooterBand1" bandNo="1" height="95" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="11" name="field40" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="379" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="160" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="11" name="field43" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Remarks : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="75" printing="1" fontSize="10" name="field44" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="11" name="field18" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="11" name="field11" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]" ZValue="11" left="160" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="field20" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="255" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="284" autoHeight="0" fontFamily="Arial" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="10" name="field21" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="255" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="284" autoHeight="0" fontFamily="Arial" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field23" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="160" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field24" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="161" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5006,17,$$3 INCH PAYMENT [ENG] LINUX$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="0" marginsBottom="0" borderColor="" pageHeight="1188" borderWidth="1" orientation="0" pageWidth="294" watermark="0" pageFormat="A4" marginsTop="0" pageNo="1" marginsLeft="0" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="294" name="MasterHeaderBand1" bandNo="1" height="274" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="65" printing="1" fontSize="7" name="field15" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="201" printing="1" fontSize="7" name="field12" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="2" printing="1" fontSize="11" name="field13" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="PAYMENT" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="183" printing="1" fontSize="7" name="field53" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="83" printing="1" fontSize="8" name="field2" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="199" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="8" name="field16" textWrap="0" format="Ddd.MM.yyyy" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="199" fontUnderline="0" type="label" input_format="Dyyyy-MM-dd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="163" printing="1" fontSize="10" name="field9" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="    [ledger_ename]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field19" textWrap="0" format="N#,###.##2" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="239" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="25" autoHeight="0" fontFamily="Tahoma [MS  ]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="244" printing="1" fontSize="8" name="field22" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="239" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" ZValue="11" left="25" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="28" printing="1" fontSize="10" name="field3" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="19"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="47" printing="1" fontSize="7" name="field4" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_address1] [comp_address2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="143" printing="1" fontSize="8" name="field5" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="  Paid To :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="123" printing="1" fontSize="8" name="field6" textWrap="0" format="D HH:mm" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="199" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="90" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="179" printing="1" fontSize="12" name="field8" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="83" printing="1" fontSize="8" name="field10" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment No :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="103" printing="1" fontSize="8" name="field14" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Date :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="123" printing="1" fontSize="8" name="field17" textWrap="0" format="D HH:mm" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="91" fontUnderline="0" type="label" input_format="DyyyyMMdd" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Payment Time :" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field1" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="26" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="55"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="219" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="26" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="263" autoHeight="0" fontFamily="Arial" height="55"/>
    </ReportBand>
    <ReportBand type="MasterData" width="294" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="38" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="8" name="field36" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="264" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]   [cheque_date]" ZValue="11" left="25" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field27" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="264" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[tender_name] - [atd_tndr_amt]" ZValue="11" left="25" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field25" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="26" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="38"/>
    </ReportBand>
    <ReportBand type="MasterFooter" width="294" name="MasterFooterBand1" bandNo="1" height="78" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontSize="9" name="field40" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="155" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="40" printing="1" fontSize="9" name="field43" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Remarks : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="60" printing="1" fontSize="8" name="field44" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="289" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="9" name="field18" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="9" name="field11" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="99" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="11" name="field20" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="57" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="232" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field21" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="57" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="232" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field23" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="99" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="9" name="field24" textWrap="0" format="N" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance : " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$true$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5013,17,$$A5 PAYMENT ORIGINAL SIZE [ENG] WIN$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report orientation="0" marginsRight="20" marginsTop="20" pageNo="1" pageHeight="840" pageFormat="A5" border="0" marginsLeft="20" watermarkPixmap="" watermarkOpacity="0" marginsBottom="20" borderWidth="1" watermark="0" pageWidth="592" borderStyle="solid" borderColor="">
    <ReportBand bandNo="1" name="MasterHeaderBand1" showInGroup="0" width="552" height="348" type="MasterHeader">
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="PAYMENT" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="2" borderTop="rgba(0,0,0,255)" name="Title" borderWidth="1px" borderBottom="rgba(0,0,0,255)" fontUnderline="0" fontColor="rgba(255,255,255,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(0,0,0,255)" width="539" printing="1" aligmentV="vCenter" fontSize="14" aligmentH="hCenter" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="[comp_address1] [comp_address2]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="53" borderTop="rgba(255,255,255,255)" name="Company Address" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hCenter" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="[comp_name]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="28" borderTop="rgba(255,255,255,255)" name="Company Name" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="16" aligmentH="hCenter" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="[comp_phone]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="78" borderTop="rgba(255,255,255,255)" name="Company Phone" borderWidth="1px" borderBottom="rgba(0,0,0,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hCenter" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value="Payment No :" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="103" borderTop="rgba(255,255,255,255)" name="field5" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="111" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="110" borderRight="rgba(0,0,0,255)" height="25" value=" [avt_bill_refno]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="103" borderTop="rgba(255,255,255,255)" name="Payment Number" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="429" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="110" borderRight="rgba(0,0,0,255)" height="25" value=" [avt_vchr_date]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="128" borderTop="rgba(255,255,255,255)" name="Payment date" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="429" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value="Payment Date :" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="128" borderTop="rgba(255,255,255,255)" name="field8" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="111" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value="Payment Time :" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="153" borderTop="rgba(255,255,255,255)" name="field9" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="111" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="110" borderRight="rgba(0,0,0,255)" height="25" value=" [avt_vchr_time]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="153" borderTop="rgba(255,255,255,255)" name="Payment time" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="429" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="Paid To" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="178" borderTop="rgba(0,0,0,255)" name="field11" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="    [ledger_ename]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="203" borderTop="rgba(255,255,255,255)" name="Supplier Name" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="12" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="     [ledger_eadd1], [ledger_eadd2]" borderLeft="rgba(0,0,0,255)" textWrap="0" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="228" borderTop="rgba(255,255,255,255)" name="Supplier Address" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="9" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(0,0,0,255)" height="25" value="     [ledger_phone]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="253" borderTop="rgba(255,255,255,255)" name="Supplier Phone" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vTop" fontSize="9" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="70" value="" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="278" borderTop="rgba(255,255,255,255)" name="spacer1" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="82" printing="1" aligmentV="vCenter" fontSize="7" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="457" borderRight="rgba(0,0,0,255)" height="70" value="" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="278" borderTop="rgba(255,255,255,255)" name="spacer" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="82" printing="1" aligmentV="vCenter" fontSize="7" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="81" borderRight="rgba(0,0,0,255)" height="30" value="[avt_vchr_amount]" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="278" borderTop="rgba(0,0,0,255)" name="Paid Amount" borderWidth="1px" borderBottom="rgba(0,0,0,255)" fontUnderline="0" fontColor="rgba(255,255,255,255)" type="label" format="N#,###.##2" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(0,0,0,255)" width="377" printing="1" aligmentV="vCenter" fontSize="16" aligmentH="hCenter" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="81" borderRight="rgba(0,0,0,255)" height="40" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="1" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="308" borderTop="rgba(0,0,0,255)" name="Number to words" borderWidth="1px" borderBottom="rgba(0,0,0,255)" fontUnderline="0" fontColor="rgba(255,255,255,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(0,0,0,255)" width="377" printing="1" aligmentV="vTop" fontSize="10" aligmentH="hCenter" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" name="MasterDataBand1" width="552" height="44" startNewPage="0" startNewNumeration="0" type="MasterData" dataSourceName="" groupingField="">
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="44" value="" borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="0" borderTop="rgba(255,255,255,255)" name="spacer2" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="82" printing="1" aligmentV="vCenter" fontSize="8" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="81" borderRight="rgba(0,0,0,255)" height="22" value="[tender_name] - [atd_tndr_amt]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="0" borderTop="rgba(255,255,255,255)" name="field1" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="458" printing="1" aligmentV="vBottom" fontSize="11" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="81" borderRight="rgba(0,0,0,255)" height="22" value="[cheque_no]   [cheque_date]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="1" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="22" borderTop="rgba(255,255,255,255)" name="field2" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="458" printing="1" aligmentV="vTop" fontSize="10" aligmentH="hLeft" input_format=""/>
    </ReportBand>
    <ReportBand bandNo="1" name="MasterFooterBand1" showInGroup="0" width="552" height="95" type="MasterFooter">
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value="Total Balance : " borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="0" borderTop="rgba(0,0,0,255)" name="field3" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="161" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="160" borderRight="rgba(255,255,255,255)" height="25" value="[previous_balance]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="0" borderTop="rgba(0,0,0,255)" name="field4" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="N#,###.##2" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="125" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="284" borderRight="rgba(0,0,0,255)" height="25" value="" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="0" borderTop="rgba(0,0,0,255)" name="field6" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="255" printing="1" aligmentV="vCenter" fontSize="9" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="284" borderRight="rgba(0,0,0,255)" height="25" value="" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="25" borderTop="rgba(255,255,255,255)" name="field7" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="255" printing="1" aligmentV="vCenter" fontSize="9" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="160" borderRight="rgba(255,255,255,255)" height="25" value="[balance]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="25" borderTop="rgba(255,255,255,255)" name="field10" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="N#,###.##2" groupName="" fontBold="1" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="125" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value="Remaining Balance : " borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="25" borderTop="rgba(255,255,255,255)" name="field12" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="161" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="25" value=" Remarks : " borderLeft="rgba(0,0,0,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="50" borderTop="rgba(255,255,255,255)" name="field13" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="161" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hRight" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="160" borderRight="rgba(0,0,0,255)" height="25" value="[avt_pay_notes]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="50" borderTop="rgba(255,255,255,255)" name="field14" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="379" printing="1" aligmentV="vCenter" fontSize="11" aligmentH="hLeft" input_format=""/>
      <TContainerField rotate="0" borderColor="rgba(0,0,0,255)" highlighting="" left="0" borderRight="rgba(255,255,255,255)" height="20" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" borderLeft="rgba(255,255,255,255)" textWrap="1" fontItalic="0" renderingMode="0" fontStrikeout="0" borderStyle="solid" ZValue="11" fontFamily="Arial" top="75" borderTop="rgba(0,0,0,255)" name="field15" borderWidth="1px" borderBottom="rgba(255,255,255,255)" fontUnderline="0" fontColor="rgba(0,0,0,255)" type="label" format="" groupName="" fontBold="0" autoHeight="0" backgroundColor="rgba(255,255,255,255)" width="539" printing="1" aligmentV="vCenter" fontSize="10" aligmentH="hLeft" input_format=""/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5016,8,$$4 INCH REC (ENG) WIN$$,$$120 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" orientation="0" pageFormat="A4" watermark="0" marginsTop="0" watermarkOpacity="0" pageNo="1" pageHeight="1188" watermarkPixmap="" marginsLeft="0" borderColor="" borderStyle="solid" borderWidth="1" pageWidth="401" marginsRight="0" marginsBottom="0">
    <ReportBand name="MasterHeaderBand1" width="401" bandNo="1" type="MasterHeader" height="126" showInGroup="0">
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="11" height="24" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(0,0,0,255)" fontColor="rgba(255,255,255,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Title" value="RECEIPT" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="24" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company Name" value="[comp_name]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="44" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company Address" value="[comp_address1] [comp_address2]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="57" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company phone" value="Phone : [comp_phone]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="303" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Name" value="[ledger_ename]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field6" value="No :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="302" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Number" value="[avt_bill_refno]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="340" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Date" value="[avt_vchr_date]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="340" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field9" value="Date :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="302" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="303" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Address" value="[ledger_eadd1] [ledger_eadd2]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="303" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Phone" value="[ledger_phone] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field12" value="Time :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="302" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Time" value="[avt_vchr_time]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="340" textWrap="0"/>
    </ReportBand>
    <ReportBand groupingField="" name="MasterDataBand1" width="401" bandNo="1" type="MasterData" startNewNumeration="0" dataSourceName="" startNewPage="0" height="38">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Name" value="[tender_name] : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="119" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Amt" value="[atd_tndr_amt]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="139" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Spacing" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="262" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hLeft" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Cheque Details" value="      [cheque_no]   [cheque_date]" fontItalic="1" borderRight="rgba(0,0,0,255)" left="0" textWrap="1"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" width="401" bandNo="1" type="ReportSummary" height="140">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field1" value="Received Amount : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="14" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="119" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field2" value="[avt_vchr_amount]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="139" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field3" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="262" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hRight" fontSize="8" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="263" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field4" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" fontItalic="1" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="139" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field5" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="262" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="119" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field7" value="[previous_balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field8" value="Total Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field10" value="Remaining Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="119" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field11" value="[balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="9" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="257" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field13" value="[avt_pay_notes]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field14" value="Remarks : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="139" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field15" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="262" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="139" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field16" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="262" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="110" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field18" value="Received By : [salesman_name] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="125" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="401" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field19" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5014,8,$$3 INCH REC (TAM) WIN$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report border="0" orientation="0" pageFormat="A4" watermark="0" marginsTop="0" watermarkOpacity="0" pageNo="1" pageHeight="1188" watermarkPixmap="" marginsLeft="0" borderColor="" borderStyle="solid" borderWidth="1" pageWidth="294" marginsRight="0" marginsBottom="0">
    <ReportBand name="MasterHeaderBand1" width="294" bandNo="1" type="MasterHeader" height="126" showInGroup="0">
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="11" height="24" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(0,0,0,255)" fontColor="rgba(255,255,255,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Title" value="RECEIPT" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="24" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Noto Sans Tamil ExtraCondensed" fontStrikeout="0" type="label" name="Company Name" value="[comp_tname]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="44" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Noto Sans Tamil ExtraCondensed" fontStrikeout="0" type="label" name="Company Address" value="[comp_taddress1] [comp_taddress2]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hCenter" fontSize="7" height="13" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="57" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Company phone" value="Phone : [comp_phone]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Noto Sans Tamil ExtraCondensed" fontStrikeout="0" type="label" name="Customer Name" value="[cust_ename]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field6" value="No :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Number" value="[avt_bill_refno]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Date" value="[avt_vchr_date]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field9" value="Date :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Noto Sans Tamil ExtraCondensed" fontStrikeout="0" type="label" name="Customer Address" value="[cust_eadd1] [cust_eadd2]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="7" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="191" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Customer Phone" value="[ledger_phone] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="39" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field12" value="Time :" fontItalic="0" borderRight="rgba(255,255,255,255)" left="190" textWrap="0"/>
      <TContainerField borderBottom="rgba(0,0,0,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="108" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="61" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Receipt Time" value="[avt_vchr_time]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="228" textWrap="0"/>
    </ReportBand>
    <ReportBand groupingField="" name="MasterDataBand1" width="294" bandNo="1" type="MasterData" startNewNumeration="0" dataSourceName="" startNewPage="0" height="38">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Name" value="[tender_name] : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Tender Amt" value="[atd_tndr_amt]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Spacing" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hCenter" fontSize="8" height="18" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="Cheque Details" value="      [cheque_no]   [cheque_date]" fontItalic="1" borderRight="rgba(0,0,0,255)" left="0" textWrap="1"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" width="294" bandNo="1" type="ReportSummary" height="140">
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field1" value="Received Amount : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="14" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field2" value="[avt_vchr_amount]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="0" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field3" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vTop" aligmentH="hRight" fontSize="8" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="243" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field4" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" fontItalic="1" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="30" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="20" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field5" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field7" value="[previous_balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field8" value="Total Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field10" value="Remaining Balance : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="N#,###.##2" width="99" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field11" value="[balance]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hLeft" fontSize="9" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field13" value="[avt_pay_notes]" fontItalic="0" borderRight="rgba(0,0,0,255)" left="144" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="90" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="145" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(0,0,0,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field14" value="Remarks : " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="50" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field15" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vCenter" aligmentH="hRight" fontSize="10" height="20" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="70" input_format="" fontBold="1" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="47" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field16" value="" fontItalic="0" borderRight="rgba(0,0,0,255)" left="242" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(0,0,0,255)" highlighting="" groupName="" top="110" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field18" value="Received By : [salesman_name] " fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
      <TContainerField borderBottom="rgba(255,255,255,255)" borderStyle="solid" rotate="0" printing="1" borderWidth="1px" aligmentV="vBottom" aligmentH="hLeft" fontSize="8" height="15" fontUnderline="0" borderTop="rgba(255,255,255,255)" highlighting="" groupName="" top="125" input_format="" fontBold="0" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" format="" width="289" autoHeight="0" renderingMode="0" ZValue="11" borderLeft="rgba(255,255,255,255)" borderColor="rgba(0,0,0,255)" fontFamily="Arial" fontStrikeout="0" type="label" name="field19" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" fontItalic="0" borderRight="rgba(255,255,255,255)" left="0" textWrap="1"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_tname, COMP.comp_taddress1, COMP.comp_taddress2, COMP.comp_taddress3, COMP.comp_phone, COMP.comp_gst_no,
	COALESCE(LEG.ledger_tname, LEG.ledger_ename) AS cust_ename,
	COALESCE(LEG.ledger_tadd1, LEG.ledger_eadd1) AS cust_eadd1,
	COALESCE(LEG.ledger_tadd2, LEG.ledger_eadd2) AS cust_eadd2,
	COALESCE(LEG.ledger_tadd3, LEG.ledger_eadd3) AS cust_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5002,8,$$4 INCH REC (ENG) LINUX$$,$$120 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="0" marginsBottom="0" borderColor="" pageHeight="1188" borderWidth="1" orientation="0" pageWidth="401" watermark="0" pageFormat="A4" marginsTop="0" pageNo="1" marginsLeft="0" border="0" watermarkOpacity="0" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="401" name="MasterHeaderBand1" bandNo="1" height="129" showInGroup="0">
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="Receipt Title" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="RECEIPT" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="24"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="25" printing="1" fontSize="10" name="Company Name" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_name] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="45" printing="1" fontSize="7" name="Company Adr" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[comp_address1] [comp_address2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="13"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="58" printing="1" fontSize="7" name="Company number" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="Phone : [comp_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="15"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="73" printing="1" fontSize="8" name="Bill No" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="61" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno] " ZValue="11" left="340" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="73" printing="1" fontSize="10" name="customer name" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="303" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" [ledger_ename]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="93" printing="1" fontSize="7" name="customer adds" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="303" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" [ledger_eadd1] [ledger_eadd2]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="111" printing="1" fontSize="7" name="field7" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="303" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" [ledger_phone] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="111" printing="1" fontSize="8" name="field1" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="61" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time] " ZValue="11" left="340" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="93" printing="1" fontSize="8" name="Bill Date &amp; Time" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="61" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date] " ZValue="11" left="340" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="73" printing="1" fontSize="8" name="field12" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="39" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="No :" ZValue="11" left="302" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="93" printing="1" fontSize="8" name="field13" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="39" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Date :" ZValue="11" left="302" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="111" printing="1" fontSize="8" name="field14" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="39" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Time :" ZValue="11" left="302" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
    </ReportBand>
    <ReportBand type="MasterData" width="401" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="38" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="Tender Name" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[tender_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="Tender Amount" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="119" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[atd_tndr_amt]" ZValue="11" left="144" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="8" name="Cheque data" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="      [cheque_no]   [cheque_date]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="18"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field8" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=":" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="field17" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="139" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="262" autoHeight="0" fontFamily="Arial" height="20"/>
    </ReportBand>
    <ReportBand type="ReportSummary" width="401" name="ReportSummaryBand1" bandNo="1" height="140">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="Total Amount" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="119" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="144" autoHeight="0" fontFamily="Tahoma [MS  ]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="field3" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Received Amount" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="8" name="amt in words" textWrap="1" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="263" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="10" name="field5" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="10" name="balance amt" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="119" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]" ZValue="11" left="144" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="110" printing="1" fontSize="8" name="field2" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vBottom" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Received By : [salesman_name] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="15"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="125" printing="1" fontSize="8" name="field6" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="401" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="15"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="90" printing="1" fontSize="10" name="field9" textWrap="1" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remarks" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="90" printing="1" fontSize="9" name="field10" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="257" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" [avt_pay_notes]" ZValue="11" left="144" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="10" name="field11" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="139" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="262" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="10" name="field15" textWrap="1" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="20" printing="1" fontSize="10" name="field4" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="139" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="262" autoHeight="0" fontFamily="Arial" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field18" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=":" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="90" printing="1" fontSize="11" name="field19" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=":" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="11" name="field20" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=":" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="11" name="field16" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="11" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=":" ZValue="11" left="134" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="10" name="field21" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="119" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="144" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="10" name="field22" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="135" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="50" printing="1" fontSize="10" name="field23" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="139" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="262" autoHeight="0" fontFamily="Arial" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="10" name="field24" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="139" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="262" autoHeight="0" fontFamily="Arial" height="20"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5010,17,$$3 INCH PAYMENT [ENG] WIN$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" programmer="Aleksey Osipov" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" marginsBottom="0" border="0" watermark="0" marginsTop="0" watermarkOpacity="0" borderColor="" marginsRight="0" marginsLeft="0" orientation="0" pageWidth="294" pageNo="1" borderWidth="1" watermarkPixmap="" borderStyle="solid" pageHeight="1188">
    <ReportBand name="MasterHeaderBand1" height="274" showInGroup="0" width="294" type="MasterHeader" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(0,0,0,255)" name="Title" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="2" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(255,255,255,255)" width="289" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="PAYMENT" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Company Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="47" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_address1] [comp_address2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Company Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="28" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_name]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(0,0,0,255)" name="Company Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="65" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field5" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="83" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment No :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment Number" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="83" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="199" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_bill_refno]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment date" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="199" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field8" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Date :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field9" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="123" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="91" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Time :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="Payment time" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="123" aligmentH="hLeft" renderingMode="0" left="90" fontColor="rgba(0,0,0,255)" width="199" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_time]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field11" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="143" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Paid To" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Supplier Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="163" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="    [ledger_ename]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Supplier Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="183" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="Supplier Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="201" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="26" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="55" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hLeft" renderingMode="0" left="263" fontColor="rgba(0,0,0,255)" width="26" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="55" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(0,0,0,255)" name="Paid Amount" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="219" aligmentH="hCenter" renderingMode="0" left="25" fontColor="rgba(255,255,255,255)" width="239" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_amount]" printing="1" format="N#,###.##2" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(0,0,0,255)" name="Number to words" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="1" fontFamily="Arial" top="244" aligmentH="hCenter" renderingMode="0" left="25" fontColor="rgba(255,255,255,255)" width="239" aligmentV="vTop" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" height="38" startNewNumeration="0" width="294" startNewPage="0" type="MasterData" groupingField="" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="spacer2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="26" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="38" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="25" fontColor="rgba(0,0,0,255)" width="264" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[tender_name] - [atd_tndr_amt]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="20" aligmentH="hLeft" renderingMode="0" left="25" fontColor="rgba(0,0,0,255)" width="264" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[cheque_no]   [cheque_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="18" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand name="MasterFooterBand1" height="78" showInGroup="0" width="294" type="MasterFooter" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field3" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Total Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field4" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="99" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[previous_balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field6" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="232" fontColor="rgba(0,0,0,255)" width="57" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field7" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="232" fontColor="rgba(0,0,0,255)" width="57" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field10" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="99" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field12" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="20" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remaining Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field13" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="40" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="135" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" Remarks : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field14" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="40" aligmentH="hLeft" renderingMode="0" left="134" fontColor="rgba(0,0,0,255)" width="155" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_pay_notes]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="20" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="field15" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="60" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="289" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="255" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="18" fontStrikeout="0"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5018,8,$$A5 ORIGINAL REC (ENG) WIN$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" programmer="Aleksey Osipov" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A5" marginsBottom="20" border="0" watermark="0" marginsTop="20" watermarkOpacity="0" borderColor="" marginsRight="20" marginsLeft="20" orientation="0" pageWidth="592" pageNo="1" borderWidth="1" watermarkPixmap="" borderStyle="solid" pageHeight="840">
    <ReportBand name="MasterHeaderBand1" height="189" showInGroup="0" width="552" type="MasterHeader" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="14" borderBottom="rgba(0,0,0,255)" name="Title" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(255,255,255,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="RECEIPT" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="28" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="16" borderBottom="rgba(255,255,255,255)" name="Company Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="29" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_name]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Company Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="59" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_address1] [comp_address2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Company phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="84" aligmentH="hCenter" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Phone : [comp_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="Customer Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hLeft" renderingMode="0" left="46" fontColor="rgba(0,0,0,255)" width="358" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_ename]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field6" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hRight" renderingMode="0" left="403" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="No :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Receipt Number" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hRight" renderingMode="0" left="453" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_bill_refno]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Receipt Date" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hRight" renderingMode="0" left="453" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field9" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hRight" renderingMode="0" left="403" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Date :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Customer Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="139" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="404" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_eadd1] [ledger_eadd2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Customer Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="404" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[ledger_phone] " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="field12" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hRight" renderingMode="0" left="403" fontColor="rgba(0,0,0,255)" width="51" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Time :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Receipt Time" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="164" aligmentH="hRight" renderingMode="0" left="453" fontColor="rgba(0,0,0,255)" width="86" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_time]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field17" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="109" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="47" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="From " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" height="44" startNewNumeration="0" width="552" startNewPage="0" type="MasterData" groupingField="" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="Tender Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[tender_name] : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="Tender Amt" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[atd_tndr_amt]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Spacing" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="310" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Cheque Details" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="22" aligmentH="hLeft" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[cheque_no]   [cheque_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field20" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="22" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="22" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" height="205" width="552" type="ReportSummary" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Received Amount : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="14" borderBottom="rgba(255,255,255,255)" name="field2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_amount]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field3" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="310" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field4" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="30" aligmentH="hLeft" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="40" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field5" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="30" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="40" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field7" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[previous_balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field8" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Total Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field10" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remaining Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field11" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field13" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="130" aligmentH="hLeft" renderingMode="0" left="186" fontColor="rgba(0,0,0,255)" width="353" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_pay_notes]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="field14" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="130" aligmentH="hRight" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="187" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remarks : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field15" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="70" aligmentH="hRight" renderingMode="0" left="310" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field16" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="100" aligmentH="hRight" renderingMode="0" left="310" fontColor="rgba(0,0,0,255)" width="229" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field18" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="160" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Received By : [salesman_name] " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field19" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="185" aligmentH="hLeft" renderingMode="0" left="0" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5004,8,$$A5 ORIGINAL REC (ENG) LINUX$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="20" marginsBottom="20" borderColor="" pageHeight="840" borderWidth="1" orientation="0" pageWidth="592" watermark="0" pageFormat="A5" marginsTop="20" pageNo="1" marginsLeft="20" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="552" name="MasterHeaderBand1" bandNo="1" height="189" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="29" printing="1" fontSize="16" name="field1" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" [comp_name] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="59" printing="1" fontSize="10" name="field29" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" [comp_address1] [comp_address2] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field15" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Date : " ZValue="11" left="416" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field14" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" No : " ZValue="11" left="416" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field13" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="466" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field12" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="466" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="84" printing="1" fontSize="10" name="field2" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" Phone : [comp_phone] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="12" name="field6" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="371" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" [ledger_ename]" ZValue="11" left="46" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field19" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="417" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="           [ledger_eadd1] [ledger_eadd2] " ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="14" name="field20" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="RECEIPT" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="28"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field8" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="417" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="           [ledger_phone]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field10" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="466" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field22" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Time : " ZValue="11" left="416" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field32" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="47" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  From" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
    </ReportBand>
    <ReportBand type="MasterData" width="552" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="44" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[atd_tndr_amt]" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS  ]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field25" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     [tender_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS  ]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field9" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="150" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="11" name="field28" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="187" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Arial" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field33" textWrap="0" format="N# ###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="242" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="310" autoHeight="0" fontFamily="Arial" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="10" name="field24" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="366" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]     [cheque_date]" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
    </ReportBand>
    <ReportBand type="ReportSummary" width="552" name="ReportSummaryBand1" bandNo="1" height="205">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field27" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="balance" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]  " ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="12" name="field3" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     Remarks" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="11" name="remarks" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="366" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="30" printing="1" fontSize="11" name="field4" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="187" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field5" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     Received Amount" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="14" name="total" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="30" printing="1" fontSize="10" name="number to words" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="366" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field17" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="150" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field23" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="150" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="12" name="field26" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="150" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontSize="10" name="field21" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="160" printing="1" fontSize="10" name="field11" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="552" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Received By : [salesman_name]" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field16" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="150" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field30" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="186" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field31" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance" ZValue="11" left="0" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field34" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="242" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="310" autoHeight="0" fontFamily="Arial" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field35" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="242" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="310" autoHeight="0" fontFamily="Arial" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field36" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="242" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="310" autoHeight="0" fontFamily="Arial" height="30"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$false$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5005,8,$$3 INCH REC (TAM) LINUX$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports programmer="Aleksey Osipov" lib="QtRPT" email="aliks-os@ukr.net">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" watermarkOpacity="0" borderStyle="solid" pageNo="1" pageHeight="1188" watermarkPixmap="" pageWidth="294" marginsLeft="0" orientation="0" marginsBottom="0" marginsTop="0" border="0" marginsRight="0" watermark="0" borderWidth="1" borderColor="">
    <ReportBand name="MasterHeaderBand1" bandNo="1" showInGroup="0" type="MasterHeader" width="294" height="129">
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="1" highlighting="" fontSize="11" borderWidth="1px" name="Receipt Title" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS  ]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" format="" width="289" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(0,0,0,255)" printing="1" height="24" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(255,255,255,255)" groupName="" top="0" value="RECEIPT"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="Company Name" borderBottom="rgba(255,255,255,255)" fontFamily="Noto Sans Tamil ExtCond SemBd" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="25" value="[comp_tname] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="7" borderWidth="1px" name="Company Adr" borderBottom="rgba(255,255,255,255)" fontFamily="Noto Sans Tamil ExtCond Med" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="13" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="45" value="[comp_taddress1] [comp_taddress2]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="7" borderWidth="1px" name="Company number" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vTop" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="15" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="58" value="Phone : [comp_phone]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="Bill No" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="228" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="61" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="73" value="[avt_bill_refno] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="customer name" borderBottom="rgba(255,255,255,255)" fontFamily="Noto Sans Tamil ExtCond SemBd" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="191" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="73" value=" [cust_ename]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="7" borderWidth="1px" name="customer adds" borderBottom="rgba(255,255,255,255)" fontFamily="Noto Sans Tamil ExtCond Med" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="191" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="93" value=" [cust_eadd1] [cust_eadd2]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="7" borderWidth="1px" name="field7" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="191" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="111" value=" [ledger_phone] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="field1" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS]" left="228" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="61" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="111" value="[avt_vchr_time] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="Bill Date &amp; Time" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="228" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="61" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="93" value="[avt_vchr_date] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="field12" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="190" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="39" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="73" value="No :"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="field13" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="190" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="39" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="93" value="Date :"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="field14" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS]" left="190" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="39" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="111" value="Time :"/>
    </ReportBand>
    <ReportBand name="MasterDataBand1" dataSourceName="" startNewNumeration="0" groupingField="" bandNo="1" startNewPage="0" type="MasterData" width="294" height="38">
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="Tender Name" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS  ]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="135" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value="[tender_name]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="Tender Amount" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS  ]" left="144" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="99" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value="[atd_tndr_amt]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="8" borderWidth="1px" name="Cheque data" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="1" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vTop" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="18" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="20" value="      [cheque_no]   [cheque_date]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="11" borderWidth="1px" name="field8" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="134" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="11" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value=":"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field17" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="242" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="47" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value=""/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" bandNo="1" type="ReportSummary" width="294" height="140">
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="12" borderWidth="1px" name="Total Amount" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS  ]" left="144" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" format="N#,###.##2" width="99" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value="[avt_vchr_amount]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field3" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" format="" width="135" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value="Received Amount"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="1" highlighting="" fontSize="8" borderWidth="1px" name="amt in words" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="243" fontItalic="1" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vTop" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="30" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="20" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field5" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="135" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="70" value="Remaining Balance"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="balance amt" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="144" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="99" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="70" value="[balance]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="1" highlighting="" fontSize="8" borderWidth="1px" name="field2" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vBottom" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="15" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="110" value=" Received By : [salesman_name] "/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="1" highlighting="" fontSize="8" borderWidth="1px" name="field6" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="289" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="15" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="125" value=" Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="1" highlighting="" fontSize="10" borderWidth="1px" name="field9" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="135" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="90" value="Remarks"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(0,0,0,255)" textWrap="1" highlighting="" fontSize="9" borderWidth="1px" name="field10" borderBottom="rgba(0,0,0,255)" fontFamily="Tahoma [MS]" left="144" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="145" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hLeft" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="90" value=" [avt_pay_notes]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field11" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="242" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" format="N#,###.##2" width="47" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value=""/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="1" highlighting="" fontSize="10" borderWidth="1px" name="field15" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="11" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vTop" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="70" value=""/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field4" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="242" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="47" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="30" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="20" value=""/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="11" borderWidth="1px" name="field18" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="134" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" format="" width="11" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="0" value=":"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="11" borderWidth="1px" name="field19" borderBottom="rgba(0,0,0,255)" fontFamily="Arial" left="134" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="11" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="90" value=":"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="11" borderWidth="1px" name="field20" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="134" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="11" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="70" value=":"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="11" borderWidth="1px" name="field16" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="134" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="11" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hCenter" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="50" value=":"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field21" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="144" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="99" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="50" value="[previous_balance]"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="0" borderRight="rgba(255,255,255,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field22" borderBottom="rgba(255,255,255,255)" fontFamily="Tahoma [MS]" left="0" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="" width="135" fontItalic="0" borderLeft="rgba(0,0,0,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="50" value="Total Balance"/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field23" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="242" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="47" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="50" value=""/>
      <TContainerField renderingMode="0" rotate="0" fontBold="1" borderRight="rgba(0,0,0,255)" textWrap="0" highlighting="" fontSize="10" borderWidth="1px" name="field24" borderBottom="rgba(255,255,255,255)" fontFamily="Arial" left="242" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" format="N#,###.##2" width="47" fontItalic="0" borderLeft="rgba(255,255,255,255)" borderStyle="solid" autoHeight="0" aligmentV="vCenter" fontStrikeout="0" type="label" backgroundColor="rgba(255,255,255,255)" printing="1" height="20" input_format="" ZValue="11" aligmentH="hRight" fontUnderline="0" fontColor="rgba(0,0,0,255)" groupName="" top="70" value=""/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_tname, COMP.comp_taddress1, COMP.comp_taddress2, COMP.comp_taddress3, COMP.comp_phone, COMP.comp_gst_no,
	COALESCE(LEG.ledger_tname, LEG.ledger_ename) AS cust_ename,
	COALESCE(LEG.ledger_tadd1, LEG.ledger_eadd1) AS cust_eadd1,
	COALESCE(LEG.ledger_tadd2, LEG.ledger_eadd2) AS cust_eadd2,
	COALESCE(LEG.ledger_tadd3, LEG.ledger_eadd3) AS cust_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$false$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5001,8,$$3 INCH REC (ENG) LINUX$$,$$80 mm$$,$$Graphics$$,$$Roll Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report orientation="0" watermarkPixmap="" border="0" borderStyle="solid" marginsRight="0" marginsLeft="0" marginsTop="0" watermarkOpacity="0" pageFormat="A4" pageWidth="294" watermark="0" borderColor="" pageHeight="1188" pageNo="1" marginsBottom="0" borderWidth="1">
    <ReportBand name="MasterHeaderBand1" type="MasterHeader" bandNo="1" height="129" showInGroup="0" width="294">
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="Receipt Title" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(0,0,0,255)" fontColor="rgba(255,255,255,255)" fontUnderline="0" textWrap="1" left="0" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="24" value="RECEIPT" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="Company Name" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="25" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="[comp_name] " fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="Company Adr" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="7" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="45" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="13" value="[comp_address1] [comp_address2]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="Company number" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="7" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="58" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vTop" borderRight="rgba(0,0,0,255)" height="15" value="Phone : [comp_phone]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="Bill No" type="label" width="61" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="228" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="73" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="[avt_bill_refno] " fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="customer name" type="label" width="191" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="73" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=" [ledger_ename]" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="customer adds" type="label" width="191" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="7" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="93" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="18" value=" [ledger_eadd1] [ledger_eadd2]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field7" type="label" width="191" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="7" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="111" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="18" value=" [ledger_phone] " fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field1" type="label" width="61" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="228" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="111" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="18" value="[avt_vchr_time] " fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="Bill Date &amp; Time" type="label" width="61" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="228" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="93" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="18" value="[avt_vchr_date] " fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field12" type="label" width="39" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="190" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="73" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="No :" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field13" type="label" width="39" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="190" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="93" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="18" value="Date :" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field14" type="label" width="39" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="190" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="111" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="18" value="Time :" fontBold="0" fontFamily="Arial" ZValue="11"/>
    </ReportBand>
    <ReportBand name="MasterDataBand1" type="MasterData" groupingField="" bandNo="1" height="38" dataSourceName="" startNewNumeration="0" width="294" startNewPage="0">
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="Tender Name" type="label" width="135" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="[tender_name]" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="Tender Amount" type="label" width="109" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="144" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="[atd_tndr_amt]" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="1" borderBottom="rgba(255,255,255,255)" format="" name="Cheque data" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="20" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vTop" borderRight="rgba(0,0,0,255)" height="18" value="      [cheque_no]   [cheque_date]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field8" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="134" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=":" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field17" type="label" width="37" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="252" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="" fontBold="1" fontFamily="Arial" ZValue="11"/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" type="ReportSummary" bandNo="1" height="140" width="294">
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="Total Amount" type="label" width="109" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="144" fontSize="12" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="[avt_vchr_amount]" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field3" type="label" width="135" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="Received Amount" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="1" borderBottom="rgba(255,255,255,255)" format="" name="amt in words" type="label" width="253" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="0" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="20" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vTop" borderRight="rgba(255,255,255,255)" height="30" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field5" type="label" width="135" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="70" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="Remaining Balance" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="balance amt" type="label" width="109" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="144" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="70" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="[balance]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field2" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="0" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="110" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vBottom" borderRight="rgba(255,255,255,255)" height="15" value=" Received By : [salesman_name] " fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field6" type="label" width="289" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="0" fontSize="8" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="125" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="15" value=" Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field9" type="label" width="135" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="90" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="Remarks" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field10" type="label" width="145" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hLeft" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="144" fontSize="9" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="90" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value=" [avt_pay_notes]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field11" type="label" width="37" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="252" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field15" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="1" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="70" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vTop" borderRight="rgba(255,255,255,255)" height="20" value="" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field4" type="label" width="37" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="252" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="20" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="30" value="" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field18" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="134" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(0,0,0,255)" highlighting="" autoHeight="0" top="0" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=":" fontBold="0" fontFamily="Tahoma [MS]" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(0,0,0,255)" format="" name="field19" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="134" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="90" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=":" fontBold="0" fontFamily="Tahoma [MS]" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field20" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="134" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="70" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=":" fontBold="0" fontFamily="Tahoma [MS]" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field16" type="label" width="11" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hCenter" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="134" fontSize="11" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="50" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value=":" fontBold="0" fontFamily="Tahoma [MS]" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field21" type="label" width="109" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="144" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="50" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="[previous_balance]" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="" name="field22" type="label" width="135" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="0" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="50" borderLeft="rgba(0,0,0,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(255,255,255,255)" height="20" value="Total Balance" fontBold="0" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field23" type="label" width="37" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="252" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="50" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="" fontBold="1" fontFamily="Arial" ZValue="11"/>
      <TContainerField borderStyle="solid" fontItalic="0" borderBottom="rgba(255,255,255,255)" format="N#,###.##2" name="field24" type="label" width="37" printing="1" renderingMode="0" fontStrikeout="0" borderWidth="1px" input_format="" aligmentH="hRight" backgroundColor="rgba(255,255,255,255)" fontColor="rgba(0,0,0,255)" fontUnderline="0" textWrap="0" left="252" fontSize="10" groupName="" borderColor="rgba(0,0,0,255)" borderTop="rgba(255,255,255,255)" highlighting="" autoHeight="0" top="70" borderLeft="rgba(255,255,255,255)" rotate="0" aligmentV="vCenter" borderRight="rgba(0,0,0,255)" height="20" value="" fontBold="1" fontFamily="Arial" ZValue="11"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$true$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5003,8,$$A5 EXTENED REC (ENG) LINUX$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="UTF-8"?>
<Reports lib="QtRPT" email="aliks-os@ukr.net" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsRight="20" marginsBottom="596" borderColor="" pageHeight="1188" borderWidth="1" orientation="0" pageWidth="840" watermark="0" pageFormat="A4" marginsTop="20" pageNo="1" marginsLeft="20" border="0" watermarkOpacity="0.5" borderStyle="solid" watermarkPixmap="">
    <ReportBand type="MasterHeader" width="800" name="MasterHeaderBand1" bandNo="1" height="189" showInGroup="0">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="29" printing="1" fontSize="16" name="field1" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" [comp_name] " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="59" printing="1" fontSize="10" name="field29" textWrap="1" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" [comp_address1] [comp_address2] " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field15" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Date : " ZValue="11" left="521" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field14" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" No : " ZValue="11" left="521" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field13" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_date]  " ZValue="11" left="571" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field12" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_bill_refno]  " ZValue="11" left="571" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="84" printing="1" fontSize="10" name="field2" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value=" Phone : [comp_phone] " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="12" name="field6" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="358" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" [ledger_ename]" ZValue="11" left="164" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="139" printing="1" fontSize="10" name="field19" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="404" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="           [ledger_eadd1] [ledger_eadd2] " ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(0,0,0,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="14" name="field20" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(255,255,255,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="RECEIPT" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="28"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field8" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="404" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="           [ledger_phone]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field10" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="86" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_vchr_time]  " ZValue="11" left="571" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="164" printing="1" fontSize="10" name="field22" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="51" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Time : " ZValue="11" left="521" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="109" printing="1" fontSize="10" name="field32" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="47" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  From" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
    </ReportBand>
    <ReportBand type="MasterData" width="800" dataSourceName="" name="MasterDataBand1" startNewPage="0" startNewNumeration="0" bandNo="1" height="44" groupingField="">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field7" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[atd_tndr_amt]" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS  ]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="11" name="field25" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     [tender_name]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS  ]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field9" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="268" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="11" name="field28" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="187" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="118" autoHeight="0" fontFamily="Arial" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field33" textWrap="0" format="N# ###.##2" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="229" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="428" autoHeight="0" fontFamily="Arial" height="22"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="22" printing="1" fontSize="10" name="field24" textWrap="0" format="N" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="353" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[cheque_no]     [cheque_date]" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS]" height="22"/>
    </ReportBand>
    <ReportBand type="ReportSummary" width="800" name="ReportSummaryBand1" bandNo="1" height="205">
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field27" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Remaining Balance" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="balance" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[balance]  " ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="12" name="field3" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     Remarks" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="11" name="remarks" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="353" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="[avt_pay_notes]" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="30" printing="1" fontSize="11" name="field4" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="187" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field5" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="     Received Amount" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="14" name="total" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[avt_vchr_amount]" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS  ]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="1" borderColor="rgba(0,0,0,255)" top="30" printing="1" fontSize="10" name="number to words" textWrap="1" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="353" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vTop" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="(&lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only)" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS]" height="40"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field17" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="268" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field23" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="268" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="130" printing="1" fontSize="12" name="field26" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="268" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="185" printing="1" fontSize="10" name="field21" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="  Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="20"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="160" printing="1" fontSize="10" name="field11" textWrap="0" format="" aligmentH="hLeft" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="539" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Received By : [salesman_name]" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="25"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field16" textWrap="0" format="" aligmentH="hCenter" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="37" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value=" : " ZValue="11" left="268" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field30" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="125" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="[previous_balance]" ZValue="11" left="304" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="0" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field31" textWrap="0" format="" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="151" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(0,0,0,255)" rotate="0" borderRight="rgba(255,255,255,255)" groupName="" value="Total Balance" ZValue="11" left="118" autoHeight="0" fontFamily="Tahoma [MS]" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(0,0,0,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="0" printing="1" fontSize="12" name="field34" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="229" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="428" autoHeight="0" fontFamily="Arial" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="70" printing="1" fontSize="12" name="field35" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="229" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="428" autoHeight="0" fontFamily="Arial" height="30"/>
      <TContainerField backgroundColor="rgba(255,255,255,255)" fontBold="1" borderTop="rgba(255,255,255,255)" fontItalic="0" borderColor="rgba(0,0,0,255)" top="100" printing="1" fontSize="12" name="field36" textWrap="0" format="N#,###.##2" aligmentH="hRight" borderWidth="1px" fontStrikeout="0" borderStyle="solid" width="229" fontUnderline="0" type="label" input_format="" renderingMode="0" aligmentV="vCenter" fontColor="rgba(0,0,0,255)" highlighting="" borderBottom="rgba(255,255,255,255)" borderLeft="rgba(255,255,255,255)" rotate="0" borderRight="rgba(0,0,0,255)" groupName="" value="" ZValue="11" left="428" autoHeight="0" fontFamily="Arial" height="30"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone,
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$false$$,$$true$$,$$false$$,$$Linux$$);
INSERT INTO public.printing_group_style
    (pstyl_id, pstyl_group_id, pstyl_name, pstyl_size, pstyl_method, pstyl_media, pstyl_xml,
     pstyl_machine, pstyl_sql, pstyl_preview, pstyl_status, pstyl_default, pstyl_platform)
    VALUES (5012,17,$$A5 PAYMENT EXTENDED [ENG] WIN$$,$$A5$$,$$Graphics$$,$$Fixed Size Paper$$,$$<?xml version="1.0" encoding="System"?>
<Reports email="aliks-os@ukr.net" programmer="Aleksey Osipov" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageFormat="A4" marginsBottom="596" border="0" watermark="0" marginsTop="20" watermarkOpacity="0" borderColor="" marginsRight="20" marginsLeft="20" orientation="0" pageWidth="840" pageNo="1" borderWidth="1" watermarkPixmap="" borderStyle="solid" pageHeight="1188">
    <ReportBand name="MasterHeaderBand1" height="348" showInGroup="0" width="800" type="MasterHeader" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="14" borderBottom="rgba(0,0,0,255)" name="Title" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="2" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(255,255,255,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="PAYMENT" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Company Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="53" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_address1] [comp_address2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="16" borderBottom="rgba(255,255,255,255)" name="Company Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="28" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_name]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Company Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="78" aligmentH="hCenter" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[comp_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field5" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="111" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment No :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Payment Number" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="103" aligmentH="hLeft" renderingMode="0" left="228" fontColor="rgba(0,0,0,255)" width="429" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_bill_refno]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Payment date" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="128" aligmentH="hLeft" renderingMode="0" left="228" fontColor="rgba(0,0,0,255)" width="429" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field8" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="128" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="111" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Date :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field9" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="153" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="111" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Payment Time :" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="Payment time" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="153" aligmentH="hLeft" renderingMode="0" left="228" fontColor="rgba(0,0,0,255)" width="429" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" [avt_vchr_time]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field11" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="178" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Paid To" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="12" borderBottom="rgba(255,255,255,255)" name="Supplier Name" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="203" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="    [ledger_ename]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="Supplier Address" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="228" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_eadd1], [ledger_eadd2]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="0" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="Supplier Phone" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="253" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="     [ledger_phone]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="278" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="70" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="7" borderBottom="rgba(255,255,255,255)" name="spacer" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="278" aligmentH="hLeft" renderingMode="0" left="575" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="70" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="16" borderBottom="rgba(0,0,0,255)" name="Paid Amount" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="278" aligmentH="hCenter" renderingMode="0" left="199" fontColor="rgba(255,255,255,255)" width="377" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_vchr_amount]" printing="1" format="N#,###.##2" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="30" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(0,0,0,255)" name="Number to words" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="1" fontFamily="Arial" top="308" aligmentH="hCenter" renderingMode="0" left="199" fontColor="rgba(255,255,255,255)" width="377" aligmentV="vTop" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" ( &lt;NumberToWords('ENG', [avt_vchr_amount])> Rupees Only )" printing="1" format="" backgroundColor="rgba(0,0,0,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="40" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand dataSourceName="" name="MasterDataBand1" height="44" startNewNumeration="0" width="800" startNewPage="0" type="MasterData" groupingField="" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="8" borderBottom="rgba(255,255,255,255)" name="spacer2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="82" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="44" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field1" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hLeft" renderingMode="0" left="199" fontColor="rgba(0,0,0,255)" width="458" aligmentV="vBottom" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[tender_name] - [atd_tndr_amt]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field2" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="1" fontFamily="Arial" top="22" aligmentH="hLeft" renderingMode="0" left="199" fontColor="rgba(0,0,0,255)" width="458" aligmentV="vTop" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[cheque_no]   [cheque_date]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="22" fontStrikeout="0"/>
    </ReportBand>
    <ReportBand name="MasterFooterBand1" height="95" showInGroup="0" width="800" type="MasterFooter" bandNo="1">
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field3" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="161" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Total Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field4" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="278" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[previous_balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field6" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="0" aligmentH="hRight" renderingMode="0" left="402" fontColor="rgba(0,0,0,255)" width="255" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="9" borderBottom="rgba(255,255,255,255)" name="field7" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="25" aligmentH="hRight" renderingMode="0" left="402" fontColor="rgba(0,0,0,255)" width="255" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field10" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="25" aligmentH="hRight" renderingMode="0" left="278" fontColor="rgba(0,0,0,255)" width="125" aligmentV="vCenter" fontBold="1" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[balance]" printing="1" format="N#,###.##2" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field12" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="25" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="161" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Remaining Balance : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(0,0,0,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field13" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="50" aligmentH="hRight" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="161" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value=" Remarks : " printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="11" borderBottom="rgba(255,255,255,255)" name="field14" rotate="0" type="label" fontUnderline="0" borderTop="rgba(255,255,255,255)" fontItalic="0" fontFamily="Arial" top="50" aligmentH="hLeft" renderingMode="0" left="278" fontColor="rgba(0,0,0,255)" width="379" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="[avt_pay_notes]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(0,0,0,255)" height="25" fontStrikeout="0"/>
      <TContainerField borderLeft="rgba(255,255,255,255)" borderWidth="1px" fontSize="10" borderBottom="rgba(255,255,255,255)" name="field15" rotate="0" type="label" fontUnderline="0" borderTop="rgba(0,0,0,255)" fontItalic="0" fontFamily="Arial" top="75" aligmentH="hLeft" renderingMode="0" left="118" fontColor="rgba(0,0,0,255)" width="539" aligmentV="vCenter" fontBold="0" autoHeight="0" borderColor="rgba(0,0,0,255)" highlighting="" input_format="" groupName="" value="Printed On : &lt;DateTime> / [avt_created_by] / [avt_counter]" printing="1" format="" backgroundColor="rgba(255,255,255,255)" textWrap="1" ZValue="11" borderStyle="solid" borderRight="rgba(255,255,255,255)" height="20" fontStrikeout="0"/>
    </ReportBand>
  </Report>
</Reports>
$$,$$$$,$$SELECT 
	COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_phone,
	LEG.ledger_ename, LEG.ledger_eadd1, LEG.ledger_eadd2, LEG.ledger_eadd3, LEG.ledger_phone, 
	
	TRX.avt_bill_refno,
	to_char(TRX.avt_vchr_date, 'dd/MM/yy') AS avt_vchr_date,
	to_char(TRX.avt_vchr_date, 'hh:mm AM') AS avt_vchr_time,
	TRX.avt_vchr_amount,
	TRX.avt_pay_notes,
	TRX.avt_created_by,
	TRX.avt_counter,
	RB.balance,
	TRX.avt_vchr_amount + COALESCE(RB.balance, 0) AS previous_balance,
	SMAN.salesman_name
FROM
	public.acc_voucher_trxs TRX
	INNER JOIN public.acc_ledgers LEG ON LEG.ledger_code = TRX.avt_lgr_code
	INNER JOIN public.companys COMP ON COMP.comp_id = TRX.avt_comp_id
	INNER JOIN LATERAL (
		SELECT string_agg(concat(emp_name), '') AS salesman_name		
			FROM public.employee_master WHERE emp_id = ANY(TRX.avt_employee_id)
	) SMAN ON true
	LEFT JOIN LATERAL (
		SELECT
			SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
			FROM public.acc_pendings
			WHERE branch_id = :ibranch_id
				AND company_id = :icomp_id
				AND acc_year = ':iacc_year'
				AND ledger_code = TRX.avt_lgr_code
	) RB ON true

WHERE 
	TRX.avt_branch_id = :ibranch_id
	AND TRX.avt_comp_id = :icomp_id
	AND TRX.avt_acc_year = ':iacc_year'
	AND TRX.avt_vchr_no = :ivoucher_no;$$,$$true$$,$$true$$,$$false$$,$$Windows$$);
	
	
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5012,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5015,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5014,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5016,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5018,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5017,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5007,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5008,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5009,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5013,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5001,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5002,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5003,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5004,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5006,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5010,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5011,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
INSERT INTO public.printing_style_sql
    (pssql_style_id, pssql_slno, pssql_sql, pssql_status) VALUES (5005,1,$$SELECT
	TM.tender_name,
	AST.atd_tndr_amt,
	COALESCE (CASE WHEN TM.tender_name = 'CHEQUE' THEN  'Ch.No : ' || AST.atd_card_no END, NULL) AS cheque_no,
	COALESCE (CASE WHEN TM.tender_name= 'CHEQUE' THEN 'Ch.Date : ' || TO_CHAR(AST.atd_card_expiry, 'dd-MM-yyyy') END, NULL) AS cheque_date
FROM
	public.acc_sess_tenders AST
	INNER JOIN public.tender_master TM ON TM.tender_id = AST.atd_tndr_id
WHERE
	AST.atd_branch_id = :ibranch_id AND 
	AST.atd_comp_id = :icomp_id AND 
	AST.atd_acc_year = ':iacc_year' AND  
	AST.atd_vchr_no = :ivoucher_no;$$,$$true$$);
