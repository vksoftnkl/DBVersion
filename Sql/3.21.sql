INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (232, 183, $$Dash Board$$, false, false, 0.01, NULL, NULL, NULL, NULL);
	
	

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (233, 1, $$Sales Bill - Loadman$$, false, false, 24, null, null, null, null);	
	
	

--add report id 823
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (823, $$Sales Bill Approval Pendings$$, null, $$SELECT
	SAL.company_id,
	SAL.voucher_no,
	SAL.bill_amt,
	SAL.bill_refno,
	coalesce(SAL.cust_name, CUS.cust_ename) AS cust_name,
	EMP.emp_name,
	USR.user_name,
	SAL.counter
FROM
	public.sales SAL
	INNER JOIN public.customers CUS ON CUS.cust_id = SAL.sale_cust_id
	INNER JOIN public.users_list USR ON USR.user_id = SAL.user_id
	LEFT JOIN public.employee_master EMP ON EMP.emp_id = SAL.salesman_id [1]
WHERE
	SAL.status = true
	AND SAL.acc_year = ':iacc_year'
	AND SAL.company_id = :icomp_id
	AND SAL.sales_valid = false
ORDER BY
	SAL.sale_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	2,	$$NumericTS$$,	$$Bill Total$$,	8.405,	$$Right$$,	true,	false,	false,	false,	$$#ffd3e5c2$$,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	3,	$$Text$$,	$$Bill No$$,	9.957,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	4,	$$Text$$,	$$Customer$$,	23.715,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	5,	$$Text$$,	$$Salesman$$,	16.756,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	6,	$$Text$$,	$$User$$,	18.522,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	823,	7,	$$Text$$,	$$Counter$$,	20.824,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	


--fx_dash_board
CREATE OR REPLACE FUNCTION app_utils.fx_main_dash(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN	
	IF (iflag = 1) THEN		--company list
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true ORDER BY comp_default = true, comp_id;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 2) THEN		--previous transaction
		OPEN icursor FOR
		SELECT 
			LGR.ledger_code,
			LGR.ledger_ename,
			SUM(CASE WHEN VCH.voucher_crdr = 'Dr' THEN VCH.amount ELSE - VCH.amount END) AS ledger_amount	
		FROM
			public.acc_ledgers LGR
			INNER JOIN public.acc_vouchers VCH ON VCH.ledger_code = LGR.ledger_code
		WHERE
			LGR.status = true
			AND LGR.active_status = true
			AND LGR.acc_group IN (12, 13)			
			AND VCH.branch_id = ibranch_id
			AND (icomp_id = 0 OR VCH.company_id = icomp_id)
			AND VCH.acc_year = iacc_year
			AND VCH.status = true	
		GROUP BY
			LGR.ledger_code, LGR.ledger_ename
		ORDER BY
			LGR.acc_group DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN			--graph data
		OPEN icursor FOR
		SELECT to_char(sale_date, 'dd') AS sale_date, SUM(bill_amt) AS total_amt
		FROM public.sales
		WHERE
			acc_year = iacc_year
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND sale_date::date BETWEEN current_date - interval '10 days' and current_date
			AND status = true
		GROUP BY to_char(sale_date, 'dd')
		ORDER BY to_char(sale_date, 'dd');
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) THEN			--sales data
		OPEN icursor FOR
		SELECT
			SUM(bill_amt) AS sales_total, 
			COUNT (*) AS sales_count,
			SUM(credit_amount) AS credit_total,
			COUNT (*) FILTER (WHERE sale_type = 'Credit') AS credit_count
		FROM public.sales
		WHERE
			status = true
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND acc_year = iacc_year
			AND sale_date::date BETWEEN ifrom_date AND ito_date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) THEN			--sales return data
		OPEN icursor FOR
		SELECT
			SUM(CASE WHEN SR.sales_voucherno != 0 THEN SR.sr_amount ELSE 0 END) AS with_bill_total, 
			COUNT (*) FILTER (WHERE SR.sales_voucherno != 0) AS with_bill_count,
			SUM(CASE WHEN SR.sales_voucherno = 0 THEN SR.sr_amount ELSE 0 END) AS wo_bill_total, 
			COUNT (*) FILTER (WHERE SR.sales_voucherno = 0) AS wo_bill_count,
			SUM(ACC.unadj_amt) AS unadj_amt,
			SUM(ACC.unadj_count) AS unadj_count
			
		FROM public.sales_return SR
			 LEFT JOIN LATERAL (
				 SELECT SUM(payable) AS unadj_amt, COUNT(*) FILTER (WHERE cr_dr = 'Cr')  AS unadj_count
				 	FROM public.acc_pendings
				 	WHERE acc_year = iacc_year AND company_id = SR.company_id AND origin_voucher = SR.voucher_no
			 ) ACC ON TRUE
		WHERE
			SR.status = true
			AND (icomp_id = 0 OR SR.company_id = icomp_id)
			AND SR.acc_year = iacc_year
			AND SR.sr_date::date BETWEEN ifrom_date AND ito_date;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) THEN			--purchase data
		OPEN icursor FOR
		SELECT
			SUM(CASE WHEN bill_type = 'Cash' THEN payable_amt ELSE 0 END) AS cash_total,
			COUNT (*) FILTER (WHERE bill_type = 'Cash') AS cash_count,
			SUM(CASE WHEN bill_type = 'Credit' THEN payable_amt ELSE 0 END) AS credit_total,
			COUNT (*) FILTER (WHERE bill_type = 'Credit') AS credit_count,
			SUM(CASE WHEN real_purchase = false THEN payable_amt ELSE 0 END) AS wo_gst_total,
			COUNT (*) FILTER (WHERE real_purchase = false) AS wo_gst_count
		FROM public.purchases
		WHERE
			status = true
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND acc_year = iacc_year
			AND pur_date::date BETWEEN ifrom_date AND ito_date;
		RETURN NEXT icursor;	
		
		
	ELSIF (iflag = 7) THEN			--sales order data
		OPEN icursor FOR
		SELECT
			SUM(payable_amt) AS order_total,
			COUNT (*) AS order_count
		FROM public.sales_orders
		WHERE
			status = true
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND acc_year = iacc_year
			AND so_date::date BETWEEN ifrom_date AND ito_date;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 8) THEN			--sales order pending data
		OPEN icursor FOR
		SELECT SUM((SOD.item_qty - SOD.item_del_qty) * SOD.sold_price) AS order_total, COUNT (DISTINCT SO.so_id) AS order_count
		FROM
			public.sales_orders SO
		 	INNER JOIN public.sales_order_details SOD ON SOD.so_id = SO.so_id
		WHERE
			SOD.status = true
			AND (icomp_id = 0 OR SO.company_id = icomp_id)
			AND SO.acc_year = iacc_year
			AND SOD.acc_year = iacc_year
		 	AND SOD.so_completed = false
		 	AND SOD.so_canceled = false;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 9) THEN			--stock value data
		OPEN icursor FOR
		SELECT
    		SUM(STK.total_stock * RAT.cost_price)::decimal(15,2) AS stock_value,
			COUNT(*) FILTER (WHERE STK.total_stock != 0) AS items_count,
    		COUNT(*) FILTER (WHERE STK.total_stock < 0) AS negative_stock_items
		FROM (
    		SELECT 
        		item_id,
				unit_id,
        		SUM(stock) AS total_stock
    		FROM public.stocks
    		WHERE (icomp_id = 0 OR company_id = icomp_id)
      				AND acc_year = iacc_year
    		GROUP BY item_id, unit_id
		) AS STK
		INNER JOIN public.item_unit_rates RAT ON RAT.item_id = STK.item_id AND RAT.unit_id = STK.unit_id;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 10) THEN			--stock reorder data
		OPEN icursor FOR
		SELECT COUNT(*) AS reorder_count
		FROM (
    		SELECT
				ORD.item_id,
				ORD.unit_id
    		FROM
				public.item_reorders ORD
		 		INNER JOIN public.item_master ITM ON ITM.item_id = ORD.item_id
    	 		INNER JOIN public.stocks STK ON STK.item_id = ORD.item_id AND STK.unit_id = ORD.unit_id
			WHERE
				(icomp_id = 0 OR STK.company_id = icomp_id)
				AND STK.acc_year = iacc_year
				AND ITM.status = true
				AND ITM.item_status = true
    		GROUP BY
				ORD.item_id, ORD.unit_id, ORD.min_level
    		HAVING
				SUM(STK.stock) <= ORD.min_level
		) AS sub;
		RETURN NEXT icursor;
		
		
		
	ELSIF (iflag = 11) THEN			--customer bill balance
		OPEN icursor FOR
		WITH bill_detail AS (
            SELECT
                AP.origin_voucher,
                AP.ledger_code,
                AP.bill_date,
                AP.due_date,
                SUM(CASE
                    WHEN AP.trans_type = 'P' THEN -AP.payable
                    ELSE (AP.payable + AP.volume_disc)
                END) AS balance
            FROM
                public.acc_pendings AP
                INNER JOIN public.customers CUST ON CUST.cust_id = AP.ledger_code
            WHERE
                AP.acc_year = iacc_year
                AND (icomp_id = 0 OR AP.company_id = icomp_id)
            GROUP BY
                AP.origin_voucher, AP.ledger_code, AP.bill_date, AP.due_date
        )

        SELECT
            -- Total Balance
            SUM(balance) AS total_balance,

            -- Count of total bills with a positive balance
            COUNT(DISTINCT ledger_code) FILTER (WHERE balance != 0) AS total_count,

            -- 0-15 Days Due Balance and Count
            SUM(balance) FILTER (WHERE (current_date - bill_date) <= 15) AS due15_balance,
            COUNT(DISTINCT ledger_code) FILTER (WHERE (current_date - bill_date) <= 15 AND balance != 0) AS due15_count,

            -- 16-30 Days Due Balance and Count
            SUM(balance) FILTER (WHERE (current_date - bill_date) BETWEEN 16 AND 30) AS due30_balance,
            COUNT(DISTINCT ledger_code) FILTER (WHERE (current_date - bill_date) BETWEEN 16 AND 30 AND balance != 0) AS due30_count,

            -- 31+ Days Due Balance and Count
            SUM(balance) FILTER (WHERE (current_date - bill_date) > 30) AS due30_plus_balance,
            COUNT(DISTINCT ledger_code) FILTER (WHERE (current_date - bill_date) > 30 AND balance != 0) AS due30_plus_count
        FROM
            bill_detail
        WHERE
            balance != 0;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 12) THEN			--supplier balance data
		OPEN icursor FOR
		WITH bill_detail AS (
            SELECT
                AP.origin_voucher,
                AP.ledger_code,
                AP.bill_date,
                AP.due_date,
                SUM(CASE
                    WHEN AP.trans_type = 'R' THEN -AP.payable
                    ELSE (AP.payable + AP.volume_disc)
                END) AS balance
            FROM
                public.acc_pendings AP
                INNER JOIN public.suppliers SUP ON SUP.sup_id = AP.ledger_code
            WHERE
                AP.acc_year = iacc_year
                AND (icomp_id = 0 OR AP.company_id = icomp_id)
            GROUP BY
                AP.origin_voucher, AP.ledger_code, AP.bill_date, AP.due_date
        )

        SELECT
            -- Total Balance
            SUM(ACC.balance) AS total_balance,

            -- Total Count
            COUNT(DISTINCT ACC.ledger_code) FILTER (WHERE balance != 0) AS total_count,

            -- today due 
            SUM(ACC.balance) FILTER (WHERE ACC.due_date = current_date) AS due_today_balance,
            COUNT(DISTINCT ACC.ledger_code) FILTER (WHERE ACC.due_date = current_date AND ACC.balance != 0) AS due_today_count,

            -- today collection suppliers
            SUM(ACC.balance) FILTER (WHERE SUP.collection_days = to_char(current_date, 'Day')) AS collection_balance,
            COUNT(DISTINCT ledger_code) FILTER (WHERE SUP.collection_days = to_char(current_date, 'Day') AND balance != 0) AS collection_count,

            -- over dues
            SUM(ACC.balance) FILTER (WHERE ACC.due_date <= current_date) AS over_due_balance,
            COUNT(DISTINCT ACC.ledger_code) FILTER (WHERE ACC.due_date <= current_date AND ACC.balance != 0) AS over_due_count
        FROM
            bill_detail ACC
			INNER JOIN public.suppliers SUP ON SUP.sup_id = ACC.ledger_code
			
        WHERE
            ACC.balance != 0;		
		RETURN NEXT icursor;		
			
		
		
	ELSIF (iflag = 13) THEN			--sales profit data
		OPEN icursor FOR
		SELECT
			SUM(total_profit)::decimal(15,2) AS total_profit,
			SUM(total_profit) FILTER (WHERE total_profit <= 0)::decimal(15,2) AS negative_profit_amt,
			COUNT(*) FILTER (WHERE total_profit <= 0) AS negative_profit_count
		FROM (
			SELECT
				SAL.sale_id, 
				SUM(SD.item_qty * SD.selling_wot) - SUM(SD.item_qty * SD.cost_wot) AS total_profit
			FROM
				public.sales SAL
				INNER JOIN public.sale_details SD ON SD.voucher_no = SAL.voucher_no
			WHERE
				SAL.acc_year = iacc_year
				AND SD.acc_year = iacc_year
				AND (icomp_id = 0 OR SAL.company_id = icomp_id)
				AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date
				AND SAL.status = true
			GROUP BY
				SAL.sale_id) PROFIT;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 14) THEN			--purchase order data
		OPEN icursor FOR
		SELECT
			COUNT(*) AS order_count,
			SUM(payable_amt) AS order_value
		FROM
			public.purchase_orders
		WHERE
			acc_year = iacc_year
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND po_date::date BETWEEN ifrom_date AND ito_date
			AND status = true;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 15) THEN			--purchase order pending data
		OPEN icursor FOR
		SELECT
			COUNT(DISTINCT PO.voucher_no) AS pending_count,
			SUM((POD.po_qty - POD.del_qty) * POD.cost_price) AS pending_value
		FROM
			public.purchase_orders PO
			INNER JOIN public.purchase_order_details POD ON POD.voucher_no = PO.voucher_no
		WHERE
			POD.acc_year = iacc_year
			AND PO.acc_year = iacc_year
			AND (icomp_id = 0 OR PO.company_id = icomp_id)
			AND POD.po_completed = false;
		RETURN NEXT icursor;
		
		
	ELSIF (iflag = 16) THEN			--audit log data
		OPEN icursor FOR
		SELECT
			COUNT(*) FILTER (WHERE AL.log_type = 'Edit') AS edit_count,
			COUNT(*) FILTER (WHERE AL.log_type = 'Delete') AS delete_count
		FROM
			public.audit_logs AL
			INNER JOIN public.audit_screens SCR ON SCR.screen_id = AL.log_screen
		WHERE
			SCR.is_master = false
			AND AL.log_date::date BETWEEN ifrom_date AND ito_date;
		RETURN NEXT icursor;
		
		
		
	ELSIF (iflag = 17) THEN			--accounts data
		OPEN icursor FOR
		SELECT
			RCT.receipt_amount,
			RCT.receipt_count,
			PAY.payment_amount,
			PAY.payment_count
		FROM (
			SELECT
				SUM(bill_amount) AS receipt_amount,
				COUNT(*) AS receipt_count
			FROM
				public.acc_voucher_header
			WHERE
				acc_year = iacc_year
				AND (icomp_id = 0 OR company_id = icomp_id)
				AND voucher_date::date BETWEEN ifrom_date AND ito_date
				AND voucher_code = 2
				AND status = true
		) RCT, (
			SELECT
				SUM(bill_amount) AS payment_amount,
				COUNT(*) AS payment_count
			FROM
				public.acc_voucher_header
			WHERE
				acc_year = iacc_year
				AND (icomp_id = 0 OR company_id = icomp_id)
				AND voucher_date::date BETWEEN ifrom_date AND ito_date
				AND voucher_code = 1
				AND status = true
		) PAY;
		RETURN NEXT icursor;	
		
		
	ELSIF (iflag = 18) THEN			--purchase return data
		OPEN icursor FOR
		SELECT
			COUNT(*) AS return_count,
			SUM(pr_payable) AS return_amount
		FROM
			public.purchase_return
		WHERE
			acc_year = iacc_year
			AND (icomp_id = 0 OR company_id = icomp_id)
			AND pr_date::date BETWEEN ifrom_date AND ito_date
			AND status = true;
		RETURN NEXT icursor;		
		
		
	END IF;
END;
$BODY$;


--fsales_dispatch	
DROP FUNCTION public.fsales_dispatch;

CREATE OR REPLACE FUNCTION public.fsales_dispatch(
	iflag integer,
	idispatch_id bigint DEFAULT NULL::bigint,
	idispatch_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	idispatch_bills character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	itransporter_id integer DEFAULT NULL::integer,
	itrans_doc_no character varying DEFAULT NULL::character varying,
	itrans_doc_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	itrans_vehicle_no character varying DEFAULT NULL::character varying,
	itrans_mode character varying DEFAULT NULL::character varying,
	idriver_name character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	itotal_weight numeric DEFAULT NULL::numeric,
	itotal_bags integer DEFAULT NULL::integer,
	itotal_freight numeric DEFAULT NULL::numeric,
	itotal_cooly numeric DEFAULT NULL::numeric,
	ieway_applicable boolean DEFAULT NULL::boolean,
	ibill_xml text DEFAULT NULL::text,
	iuser_id integer DEFAULT NULL::integer,
	isupervisor_id integer DEFAULT NULL::integer,
	ivehicle_id integer DEFAULT NULL::integer,
	idriver_id integer DEFAULT NULL::integer,
	iloadman_id character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	XML;
DECLARE temprow RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.sales_dispatch WHERE dispatch_id = idispatch_id)
		THEN
			INSERT INTO public.sales_dispatch(
				dispatch_date, acc_year, company_id, transporter_id, trans_doc_no, trans_doc_date, trans_vehicle_no,
				trans_mode, driver_name, remarks, eway_applicable, total_weight, total_bags,
				user_id, status, supervisor_id, total_freight, total_cooly, driver_id, loadman_id, vehicle_id)
				VALUES (idispatch_date, iacc_year, icompany_id, itransporter_id, itrans_doc_no, itrans_doc_date,
						itrans_vehicle_no, itrans_mode, idriver_name, iremarks,
						ieway_applicable, itotal_weight, itotal_bags, iuser_id, true, isupervisor_id,
					    itotal_freight, itotal_cooly, idriver_id, string_to_array(iloadman_id,',')::int[], ivehicle_id) RETURNING dispatch_id INTO idispatch_id;
		ELSE
			UPDATE public.sales_dispatch
				SET transporter_id = itransporter_id, trans_doc_no = itrans_doc_no,
					trans_doc_date = itrans_doc_date, trans_vehicle_no = itrans_vehicle_no,
					trans_mode = itrans_mode, driver_name = idriver_name,
					remarks = iremarks, total_weight = itotal_weight, total_bags = itotal_bags, user_id = iuser_id,
					supervisor_id = isupervisor_id, total_freight = itotal_freight,
					total_cooly = itotal_cooly, driver_id = idriver_id, vehicle_id = ivehicle_id, loadman_id = string_to_array(iloadman_id,',')::int[]
				WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
				
			UPDATE public.sales
				SET dispatch_id = null, del_taken = false, bill_del = false, del_chit_no = null, supervisor_id = null, vehicle_id = null, vehicle_no = null, loadman_id = null, driver_id = null
				WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
				
			DELETE FROM public.sales_dispatch_bills WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		END IF;
		
		FOREACH ixml in array xpath('//BillList', XMLPARSE(CONTENT ibill_xml))
		LOOP
			INSERT INTO public.sales_dispatch_bills(
				dispatch_id, acc_year, bill_vchno, bill_slno, bill_refno, bill_amt, weight_kg, small_bags, big_bags,
				freight_amt, cooly_amt, status)
				VALUES (idispatch_id, iacc_year, ((xpath('//voucher_no/text()', ixml))[1]::text)::bigint,
						((xpath('//bill_slno/text()', ixml))[1]::text)::integer,
						(xpath('//bill_refno/text()', ixml))[1]::text,
						((xpath('//bill_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//weight_kg/text()', ixml))[1]::text)::numeric,
						((xpath('//small_bags/text()', ixml))[1]::text)::integer,
						((xpath('//big_bags/text()', ixml))[1]::text)::integer,
						((xpath('//freight_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//cooly_amt/text()', ixml))[1]::text)::numeric, true);
	
			UPDATE public.sales
				SET del_taken = true, bill_del = true, del_chit_no = -1, dispatch_id = idispatch_id,
					supervisor_id = string_to_array(isupervisor_id::text,',')::int[],
					vehicle_no = itrans_vehicle_no, vehicle_id = string_to_array(ivehicle_id::text,',')::int[],
					driver_id = string_to_array(idriver_id::text,',')::int[],
					loadman_id = string_to_array(iloadman_id,',')::int[]
					--eway_no = (xpath('//eway_no/text()', ixml))[1]::text,
					--eway_date = ((xpath('//eway_date/text()', ixml))[1]::text)::date,
					--eway_valid = ((xpath('//eway_valid/text()', ixml))[1]::text)::date
				WHERE acc_year = iacc_year AND voucher_no = ((xpath('//voucher_no/text()', ixml))[1]::text)::integer;
		END LOOP;		
		
		OPEN icursor FOR
		SELECT idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select dispatch
	THEN
		OPEN icursor FOR
		SELECT SD.* , TRAN.ledger_ename AS trans_name,			   
			   (SELECT CASE WHEN ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SD.loadman_id) ) AS loadman_name,
			   (SELECT emp_name FROM public.employee_master WHERE emp_id = SD.supervisor_id) AS supervisor_name,
			   (SELECT emp_name FROM public.employee_master WHERE emp_id = SD.driver_id) AS driver_name
			FROM public.sales_dispatch SD
				 INNER JOIN public.acc_ledgers TRAN ON TRAN.ledger_code = SD.transporter_id
			WHERE SD.acc_year = iacc_year AND SD.dispatch_id = idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--edit dispatch bills
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight, 
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SALDISPATCH.small_bags, SALDISPATCH.big_bags, SALDISPATCH.freight_amt, SALDISPATCH.cooly_amt
		FROM public.sales_dispatch_bills SALDISPATCH
			 INNER JOIN public.sales SAL ON SAL.voucher_no = SALDISPATCH.bill_vchno
			 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE SALDISPATCH.acc_year = iacc_year AND SAL.acc_year = iacc_year AND
			  SAL.status = true AND SALDISPATCH.dispatch_id = idispatch_id
		ORDER BY SALDISPATCH.bill_slno;
		RETURN icursor;

	ELSIF (iflag = 4)	--select bills
	THEN
		OPEN icursor FOR
		SELECT
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid,
			SAL.total_weight, SAL.bags_count,
			CUST.cust_ename, CUST.cust_eadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km
		FROM
			sales SAL
			INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
		WHERE
			SAL.acc_year = iremarks AND SAL.status = true AND
			SAL.sale_date::date BETWEEN idispatch_date::date AND itrans_doc_date AND
			CASE WHEN icompany_id != 0 THEN SAL.company_id = icompany_id ELSE SAL.status = true END AND
			CASE WHEN itransporter_id != 0 THEN SAL.sale_cust_id = itransporter_id ELSE SAL.status = true END AND
			CASE WHEN itrans_doc_no != '' THEN SAL.bill_refno = itrans_doc_no ELSE SAL.status = true END
		ORDER BY
			SAL.sale_date;
		RETURN icursor;
		
	ELSIF (iflag = 5)	--eway bill generation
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
					'transactionType', SAL.ewb_tratype,
					'fromGstin', COMP.comp_gst_no,
					'fromTrdName', COMP.comp_name,
					'fromAddr1', COMP.comp_address1,
					'fromAddr2', COMP.comp_address2,
					'fromPlace', COMP.comp_address3,
					'fromPincode', CASE WHEN COMP.comp_pin = '' THEN null ELSE COMP.comp_pin::int END,
					'fromStateCode', COMP.state_code::int,
					'actFromStateCode', CASE WHEN SAL.dispatch_stcd is null THEN COMP.state_code::int ELSE SAL.dispatch_stcd::int END,
				
					'toGstin', SAL.cust_gstin,
					'toTrdName', SAL.cust_name,
					'toAddr1', SAL.cust_addr1,
					'toAddr2', SAL.cust_addr2,
					'toPlace', SAL.cust_loc,
					'toPincode', SAL.cust_pin,
					'toStateCode', SAL.cust_stcd::int,
					'actToStateCode', CASE WHEN SAL.ship_stcd is null THEN SAL.cust_stcd::int ELSE SAL.ship_stcd::int END,
				
					'totalValue', ROUND(SAL.gross_value,2),
					'cgstValue', ROUND(SAL.cgst_value,2),
					'sgstValue', ROUND(SAL.sgst_value,2),
					'igstValue', ROUND(SAL.igst_value,2),
					'cessValue', ROUND(SAL.cess_value,2),
					'TotNonAdvolVal', 0,
					'OthValue', 0,
					'totInvValue', SAL.bill_value,
					'transMode', SAL.ewb_transmode::text,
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
										'itemNo', SD.item_slno,
                    			    	'productName', ITEM.item_ename,
                        				'productDesc', ITEM.item_ename,
                        				'hsnCode', ITEM.item_com_code,						
					 					'quantity', ROUND(SUM(SD.item_qty),3),
										'qtyUnit', split_part(UNIT.unit_code,'-',1),
					 					'taxableAmount', ROUND(SD.item_gross_amt,2),
					 					'sgstRate', ROUND(SD.sgst_perc,2),
					 					'cgstRate', ROUND(SD.cgst_perc,2),
					 					'igstRate', ROUND(SD.igst_perc,2),
										'cessRate', ROUND(SD.cess_perc,2),
										'cessNonAdvol', 0) AS param
									FROM
										public.sale_details SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE
										SD.acc_year = iremarks AND SD.voucher_no = SAL.voucher_no AND SD.status = true
									GROUP BY
										SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_code, SD.item_gross_amt,
										SD.item_gross_amt, SD.sgst_perc, SD.cgst_perc, SD.igst_perc, SD.cess_perc
									ORDER BY
										SD.item_slno) item
						) ) ) AS json_agg
		FROM
			public.sales_tranlog SAL
			INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
		WHERE
			SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true;
	RETURN icursor;
	
	ELSIF (iflag = 6)	--select transporters
	THEN
		OPEN icursor FOR
		SELECT ledger_code, ledger_ename FROM public.acc_ledgers WHERE acc_group = 63 AND active_status = true AND status = true ORDER BY ledger_code;
		RETURN icursor;
		
	ELSIF (iflag = 7)	--select bill using bill_no
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, false AS del_taken, SAL.dispatch_id, SAL.status,
			   SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, (coalesce(SAL.total_weight,0) + coalesce(small_weight,0)) AS total_weight,
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SMALL.small_bags, SD.big_bags, SAL.item_freight AS freight_charge, coalesce(SMALL.small_freight,0) AS cooly_charge
			   --(coalesce(SD.freight_charge,0) + coalesce(SMALL.small_freight,0)) AS freight_charge,
			   --(coalesce(SD.big_cooly,0) + coalesce(SMALL.small_cooly,0)) AS cooly_charge
			FROM public.sales SAL
				 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 INNER JOIN LATERAL (
					 SELECT --SUM(SD.item_freight_amt) AS freight_charge, SUM(SD.item_cooly_amt*2) AS big_cooly,
					 	    SUM(CASE WHEN IUR.big_unit = true THEN 1 ELSE 0 END) AS big_bags
					 	FROM public.sale_details SD
					 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					 	WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no
				 ) SD ON TRUE
				 LEFT JOIN LATERAL (
					 SELECT SUM(SDP.unit_count) AS small_bags, SUM(SDP.unit_count * UNIT.unit_weight) AS small_weight, SUM(SDP.freight_chrg) AS small_freight --, SUM(SDP.unit_count*2*UNIT.unit_loading) AS small_cooly
					 	FROM public.sale_dtl_pack SDP
					 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SDP.unit_id
					 		 --LEFT JOIN public.freight_charges FRT ON UNIT.unit_weight BETWEEN FRT.from_weight AND FRT.to_weight AND AREA.distance_km BETWEEN FRT.from_km AND FRT.to_km
					 	WHERE SDP.acc_year = iacc_year AND SDP.voucher_no = SAL.voucher_no
				 ) SMALL ON TRUE
			WHERE SAL.acc_year = iacc_year AND SAL.bill_refno = itrans_doc_no;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--select vehicle loading weight
	THEN
		OPEN icursor FOR
		SELECT loading_weight FROM vehicle_list WHERE vehicle_id = idispatch_id;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--select bill using voucher Nos
	THEN
		OPEN icursor FOR
		SELECT SAL.voucher_no, SAL.bill_refno, false AS del_taken, SAL.dispatch_id, SAL.status,
			   SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight,
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.gst_no, CUST.distance_km,
			   SMALL.small_bags, SD.big_bags, SAL.item_freight AS freight_charge, coalesce(SMALL.small_freight,0) AS cooly_charge
			   --(coalesce(SD.freight_charge,0) + coalesce(SMALL.small_freight,0)) AS freight_charge,
			   --(coalesce(SD.big_cooly,0) + coalesce(SMALL.small_cooly,0)) AS cooly_charge
			FROM public.sales SAL
				 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 INNER JOIN LATERAL (
					 SELECT --SUM(item_freight_amt) AS freight_charge, SUM(item_cooly_amt*2) AS big_cooly,
					 	    SUM(CASE WHEN IUR.big_unit = true THEN 1 ELSE 0 END) AS big_bags
					 	FROM public.sale_details SD
					 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = SD.item_id AND IUR.unit_id = SD.unit_id
					 	WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no
				 ) SD ON TRUE
				 LEFT JOIN LATERAL (
					 SELECT SUM(SDP.unit_count) AS small_bags, SUM(SDP.freight_chrg) AS small_freight --SUM(SDP.unit_count*2*UNIT.unit_loading) AS small_cooly,
					 	FROM public.sale_dtl_pack SDP
					 		 INNER JOIN public.units UNIT ON UNIT.unit_id = SDP.unit_id
					 		 --LEFT JOIN public.freight_charges FRT ON UNIT.unit_weight BETWEEN FRT.from_weight AND FRT.to_weight AND AREA.distance_km BETWEEN FRT.from_km AND FRT.to_km
					 	WHERE SDP.acc_year = iacc_year AND SDP.voucher_no = SAL.voucher_no
				 ) SMALL ON TRUE
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ANY(string_to_array(itrans_doc_no, ',')::int[]);			
		RETURN icursor;

	ELSIF (iflag = 10) --delete bill from dispatch
	THEN
		UPDATE public.sales
			SET dispatch_id = null, del_taken = false, bill_del = false, del_chit_no = null, supervisor_id = null, vehicle_no = null
			WHERE voucher_no = icompany_id AND dispatch_id = idispatch_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)	--e-Invoice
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
							       		'Typ', 'INV',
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
      									'Discount', ROUND(SAL.discount,2),
      									'OthChrg', ROUND(SAL.tcs_value + SAL.other_charge, 2),
      									'RndOffAmt', ROUND(SAL.round_off,2),
      									'TotInvVal', SAL.bill_value),
						   'RefDtls', json_build_object (
      									'InvRm', 'VKSOFTWARES'),
							
							'ItemList', (SELECT json_agg(item.param)
									FROM (SELECT json_build_object(
										'SlNo', SD.item_slno::text,
                        				'PrdDesc', ITEM.item_ename,
                        				'IsServc', SD.service_item,
                        				'HsnCd', ITEM.item_com_code,						
					 					'Qty', ROUND(SUM(SD.item_qty),3),
										'FreeQty', 0,
					 					'Unit', split_part(UNIT.unit_code,'-',1),
					 					'UnitPrice', ROUND(SD.rate_btax,3),
					 					'TotAmt', ROUND(SUM(SD.item_qty) * SD.rate_btax,2),
					 					'Discount', ROUND(SD.item_discount+SD.sch_disc_amt+SD.bill_schm_amt+SD.cash_disc_amt, 2),
										'PreTaxVal', 0,
										'AssAmt', ROUND(SD.item_gross_amt-SD.cash_disc_amt, 2),
										'GstRt', ROUND(SD.item_tax_perc, 3),
										'IgstAmt', ROUND(SD.igst_amt,2),
										'CgstAmt', ROUND(SD.cgst_amt,2),
										'SgstAmt', ROUND(SD.sgst_amt,2),
										'CesRt', ROUND(SD.cess_perc, 2),
										'CesAmt', ROUND(SD.cess_amt, 2),
										'CesNonAdvlAmt', 0,
										'StateCesRt', 0,
										'StateCesAmt', 0,
										'StateCesNonAdvlAmt', 0,
										'OthChrg', 0,
										'TotItemVal', SD.net_amount) AS param
									FROM
										public.sale_details SD
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
										INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE
										SD.acc_year = iremarks AND SD.voucher_no = SAL.voucher_no AND SD.status = true
									GROUP BY
										SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_desc, SD.item_gross_amt, SD.item_tax_perc,
										SD.item_gross_amt, SD.sgst_perc, SD.cgst_perc, SD.igst_perc, SD.cess_perc, SD.rate_btax,
								 		SD.item_discount, SD.sch_disc_amt, SD.bill_schm_amt, SD.cash_disc_amt, SD.net_amount,
								 		SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, UNIT.unit_code, SD.service_item
									ORDER BY SD.item_slno) item),
							'EwbDtls', CASE WHEN SAL.ewb_vehno is not null THEN json_build_object (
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
			SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true
		GROUP BY
			SAL.company_id, COMP.comp_gst_no;
		RETURN icursor;
		
	ELSIF (iflag = 12)	--delete dispatch
	THEN
		UPDATE public.sales
			SET del_taken = false, bill_del = false, del_chit_no = 0, dispatch_id = null, supervisor_id = null, vehicle_no = null
			WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		DELETE FROM public.sales_dispatch_bills WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		DELETE FROM public.sales_dispatch WHERE acc_year = iacc_year AND dispatch_id = idispatch_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 13)	--update direct delivery
	THEN
		UPDATE public.sales
			SET del_taken = true, bill_del = true, del_chit_no = -2
			WHERE voucher_no = ANY(string_to_array(iremarks,',')::int[]);
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 14)	--update irn detail
	THEN
		UPDATE public.sales_tranlog
			SET einv_qrcode=ibill_xml, einv_irn=itrans_mode, einv_ackno=idriver_name,
				einv_ackdate=idispatch_date, ewb_no=itrans_doc_no, ewb_date=itrans_doc_date, ewb_valid=isupervisor_id::timestamp without time zone
			WHERE acc_year=iremarks AND voucher_no=idispatch_id::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 15)	--trans distance
	THEN
		OPEN icursor FOR
		SELECT ewb_distance FROM public.sales_tranlog WHERE cust_id = idispatch_id AND company_id = icompany_id ORDER BY tranlog_id DESC LIMIT 1;
		RETURN icursor;
		
	ELSIF (iflag = 16)	--einvoice enabled companys
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM companys WHERE is_active = true AND einvoice_applicable = true ORDER BY comp_id;
		RETURN icursor;
		
	ELSIF (iflag = 17)	--einv preparation
	THEN
		OPEN icursor FOR
		SELECT SAL.*, COMP.comp_gst_no, COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_pin
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint AND SAL.status = true;
		RETURN icursor;
		
	ELSIF (iflag = 18)	--einv preparation	item
	THEN
		OPEN icursor FOR
		SELECT ITM.item_ename, ITM.item_com_code, split_part(UNIT.unit_code,'-',1) AS unit_code
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
			WHERE SD.acc_year = iremarks AND SD.voucher_no = idispatch_bills::bigint AND SD.status = true;
		RETURN icursor;	
		
	ELSIF (iflag = 19)	--cancel IRN
	THEN
		OPEN icursor FOR
		SELECT
			SAL.company_id, COMP.comp_gst_no, json_strip_nulls(json_build_object(				
						'Irn', SAL.einv_irn,
						'CnlRsn', '1',
						'CnlRem', 'Wrong entry')) AS json_agg
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
			WHERE SAL.acc_year = iremarks AND SAL.voucher_no = idispatch_bills::bigint;
		RETURN icursor;
		
	ELSIF (iflag = 20)	--save canceled IRN
	THEN
		UPDATE public.sales_tranlog SET einv_canceled=1 WHERE acc_year = iremarks AND voucher_no = idispatch_bills::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 21)	--update e-Way bill detail
	THEN
		UPDATE public.sales_tranlog SET ewb_no=itrans_doc_no, ewb_date=itrans_doc_date, ewb_valid=idispatch_date
			WHERE acc_year=iremarks AND voucher_no=idispatch_id::bigint;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 22)	--dispatch tree list
	THEN
		OPEN icursor FOR
		SELECT CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name, COUNT(SAL.*) AS bill_count, (SUM(SAL.total_weight)/1000)::decimal(15,2) AS total_weight
			FROM public.sales SAL
			 	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
			 	 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
			 	 INNER JOIN public.city_master CITY ON CITY.city_id = AREA.city_id
			WHERE SAL.acc_year = iacc_year AND SAL.status = true AND SAL.del_taken = false --AND
				  --CASE WHEN icompany_id != 0 THEN SAL.company_id = icompany_id ELSE SAL.status = true END
			GROUP BY CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name
			ORDER BY CITY.city_name, AREA.area_sort;
		RETURN icursor;
		
		
	ELSIF (iflag = 23) THEN		--get voucher no
		OPEN icursor FOR
		
		SELECT
    		voucher_no,
    		sales_valid,
    		array_to_string(loadman_id, ',') AS loadman_id,
    		COALESCE(
				(
            		SELECT STRING_AGG(emp_name, ', ')
            		FROM public.employee_master
            		WHERE emp_id = ANY(s.loadman_id)
        		), ''
    		) AS loadman_name
		FROM public.sales AS s
		WHERE
    		acc_year = iacc_year
    		AND company_id = icompany_id
    		AND LOWER(bill_refno) = LOWER(itrans_doc_no);

		RETURN icursor;
		
		
	ELSIF (iflag = 24) THEN		--update bill validation
		UPDATE public.sales
			SET sales_valid = true
			WHERE acc_year = iacc_year
				AND company_id = icompany_id
				AND voucher_no = idispatch_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 25) THEN		--update loadman
		UPDATE public.sales
			SET loadman_id = string_to_array(itrans_doc_no,',')::int[]
			WHERE acc_year = iacc_year
				AND company_id = icompany_id
				AND voucher_no = idispatch_id;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;		
	
	END IF;
END;
$BODY$;


