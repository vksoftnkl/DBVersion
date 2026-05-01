--change report grid 737 after updating SAS


--add table optical prescription
-- Table: public.optical_prescription

-- DROP TABLE public.optical_prescription;

CREATE TABLE public.optical_prescription
(
    presc_no bigserial NOT NULL,
    presc_date timestamp without time zone,
    customer_no integer,
    customer_name character varying COLLATE pg_catalog."default",
    customer_address character varying COLLATE pg_catalog."default",
    customer_phone character varying COLLATE pg_catalog."default",
    customer_age integer,
    customer_gender character varying COLLATE pg_catalog."default",
    r_dv_sph character varying COLLATE pg_catalog."default",
    r_dv_cyl character varying COLLATE pg_catalog."default",
    r_dv_axis character varying COLLATE pg_catalog."default",
    r_dv_va character varying COLLATE pg_catalog."default",
    r_nv_sph character varying COLLATE pg_catalog."default",
    r_nv_cyl character varying COLLATE pg_catalog."default",
    r_nv_axis character varying COLLATE pg_catalog."default",
    r_nv_va character varying COLLATE pg_catalog."default",
    l_dv_sph character varying COLLATE pg_catalog."default",
    l_dv_cyl character varying COLLATE pg_catalog."default",
    l_dv_axis character varying COLLATE pg_catalog."default",
    l_dv_va character varying COLLATE pg_catalog."default",
    l_nv_sph character varying COLLATE pg_catalog."default",
    l_nv_cyl character varying COLLATE pg_catalog."default",
    l_nv_axis character varying COLLATE pg_catalog."default",
    l_nv_va character varying COLLATE pg_catalog."default",
    lens_type character varying COLLATE pg_catalog."default",
    lens_coating character varying COLLATE pg_catalog."default",
    frame_type character varying COLLATE pg_catalog."default",
    lens_price numeric,
    frame_price numeric,
    extra_charge numeric,
    total_amount numeric,
    paid_amount numeric,
    pending_amount numeric,
    remarks character varying COLLATE pg_catalog."default",
    status boolean,
    CONSTRAINT pkey_optical_presc PRIMARY KEY (presc_no)
)

TABLESPACE pg_default;

ALTER TABLE public.optical_prescription
    OWNER to postgres;
-- Index: idx_pkey_opticasl_presc

-- DROP INDEX public.idx_pkey_opticasl_presc;

CREATE INDEX idx_pkey_opticasl_presc
    ON public.optical_prescription USING btree
    (presc_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
--add grid 753
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (753, $$Glass Prescription$$, null, $$SELECT OP.presc_no, CUST.cust_ename, CUST.cust_phone1, OP.presc_date, OP.customer_age, CUST.cust_eadd1, CUST.cust_landmark, CASE WHEN OP.pending_amount > 0 THEN 'Y' ELSE 'N' END
	FROM public.optical_prescription OP
		 INNER JOIN public.customers CUST ON CUST.cust_id = OP.customer_no
	WHERE OP.status = true AND
		  CASE WHEN iinclude_date = true THEN OP.presc_date::date BETWEEN 'ifrom_date' AND 'ito_date' ELSE OP.status = true END AND
		  CASE WHEN icustomer_no != 0 THEN OP.customer_no = icustomer_no ELSE OP.status = true END AND
		  CASE WHEN 'ipending' = 'Pending' THEN OP.pending_amount > 0 ELSE OP.status = true END
	ORDER BY OP.presc_date;$$, $$QtRPT$$, null, -1, null, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	1,	$$Text$$,	$$Customer$$,	19.54,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	2,	$$Text$$,	$$Phone$$,	15.88,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	3,	$$Text$$,	$$Visit Date$$,	16.49,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	4,	$$Text$$,	$$Age$$,	9.92,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	5,	$$Text$$,	$$Address$$,	23.21,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	6,	$$Text$$,	$$Gender$$,	13.89,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	753,	7,	$$Text$$,	$$Pending$$,	10.00,	$$Center$$,	true,	false,	false,	false,	$$#ffffffff$$,	$$'[8]' == 'Y'$$,	$$#fff57900$$,	$$None$$);
	
	
	
	

--add dropddown 5062
INSERT INTO public.dropdown_list(
	dropdown_id, dropdown_name, dropdown_sql, sort_column, sort_order, completion_column, filter_columns, max_visible_items, show_header, width_perc)
	VALUES (5062, $$Item Group && Brand List$$, $$SELECT item_group_id, item_group_name, item_group_short
	FROM public.item_group_master
	WHERE status = true AND 'igroup_type' = 'base group'
	
UNION ALL
	
SELECT category_id, category_name, category_short
	FROM public.item_categories
	WHERE status = true AND 'igroup_type' = 'base brand'
	
ORDER BY 1$$, $$1$$, $$A$$, $$1$$, $$1,2$$, 10, false, 1);

INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5062,	0,	$$Text$$,	$$#$$,	0,	false,	$$Left$$,	false);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5062,	1,	$$Text$$,	$$Group Name$$,	0,	true,	$$Left$$,	true);
INSERT INTO public.dropdown_columns(dropdown_id, column_no, data_type, column_name, column_width, column_visibility, column_alignment, column_filter)  VALUES (	5062,	2,	$$Text$$,	$$Short$$,	0,	false,	$$Left$$,	true);

--add voucher type glass prescription
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2016, $$Optical$$, $$Optical Prescription$$, null, null, null, null);
	
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2017, $$Optical Bill$$, $$Optical Bill$$, null, null, null, null);
	
/*INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (189, 1, $$Optical Prescription$$, null, true, 1.1, null, null, null, null);*/	
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (190, 60, $$Software License$$, null, true, 5, null, null, null, null);	
	
--fline receipt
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
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE;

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
			colln_counter, colln_status, colln_type, colln_count, colln_exp_xml, colln_sync_date, colln_sync_user)
			VALUES (icolln_date, icolln_beat, icolln_amt, string_to_array(icolln_emp,',')::int[], icolln_exp,
					icolln_cash, icolln_cheque, icolln_bank, icolln_user, icolln_counter, iregional, 'Manual',
					icolln_count, ifinpay_xml, CASE WHEN iregional = false THEN NOW() ELSE NULL END,
				    CASE WHEN iregional = false THEN icolln_user ELSE NULL END) RETURNING colln_no INTO icolln_no;
					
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
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_detail WHERE colln_no = icolln_no AND status = true
    	LOOP						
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
		
		UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user WHERE colln_no = icolln_no;
		UPDATE public.line_colln_detail SET status = false WHERE colln_no = icolln_no;
		
		PERFORM public.fline_receipt(iflag:=8, icolln_no:=icolln_no, iacc_year:=iacc_year, icompany_id:=icompany_id, icolln_user:=icolln_user, icolln_counter:=icolln_counter);
		CLOSE icursor;
		
		OPEN icursor FOR
		SELECT icolln_no AS colln_no;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 6)	--select collection detail nos
	THEN
		OPEN icursor FOR
		SELECT array_to_string(array_agg(colln_det_no),',') AS colln_no FROM public.line_colln_detail WHERE colln_no = icolln_no AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cancel pending approvals
	THEN
		UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user, colln_remarks = 'Cancelled by user' WHERE colln_no = icolln_no;
		UPDATE public.line_colln_detail SET status = false WHERE colln_no = icolln_no;
		UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = icolln_no;
		UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = icolln_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 8)	--approve financial payments
	THEN
		rcddate = current_timestamp;
		IF EXISTS (SELECT 1 FROM public.line_colln_exp WHERE colln_no = icolln_no AND exp_status = true LIMIT 1) THEN
			SELECT colln_exp, colln_exp_xml INTO icolln_exp, ifinpay_xml FROM public.line_colln WHERE colln_no = icolln_no;
			PERFORM public.ffinancial_entry(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, 
											ivoucher_code:=35, ivoucher_date:=rcddate, 
											ivoucher_amount:=icolln_exp, iledger_code:=100164, 
											iopp_ledger_code:=100013, ivoucherxml:=ifinpay_xml,
											iuser_id:=icolln_user, icounter:=icolln_counter);
			CLOSE icursor;
		END IF;
		
		UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = icolln_no;
		UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = icolln_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select colln
	THEN
		OPEN icursor FOR
		SELECT * FROM public.line_colln WHERE colln_no = icolln_no;
		RETURN NEXT icursor;
		
								
	END IF;
END;
$BODY$;


--fweb orders
DROP FUNCTION public.fweb_orders;

CREATE OR REPLACE FUNCTION public.fweb_orders(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	iorder_id bigint DEFAULT NULL::bigint,
	iorder_xml text DEFAULT NULL::text,
	idevice_id text DEFAULT NULL::text,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor    REFCURSOR DEFAULT 'cursor';
DECLARE orderXML   XML;
DECLARE detailXML  XML;
DECLARE icolln_exp NUMERIC;
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE;
DECLARE temprow    RECORD;

BEGIN
	IF (iflag = 1)
	THEN
		FOREACH orderXML in array xpath('//OrderList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.web_orders(
				order_date, received_date, customer_id, salesman_id, order_type, bill_type, items_count,
				del_items_count, bags_count, gross_amount, disc_perc, disc_amount, net_amount, remarks,
				status, completed, canceled, company_id)
				VALUES (((xpath('//order_date/text()', orderXML))[1]::text)::timestamp without time zone, NOW(),
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						string_to_array(((xpath('//salesman_id/text()', orderXML))[1]::text)::text,',')::int[],
						(xpath('//order_type/text()', orderXML))[1]::text, null, ((xpath('//items_count/text()', orderXML))[1]::text)::integer, 0,
						((xpath('//bags_count/text()', orderXML))[1]::text)::numeric,
						((xpath('//gross_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//disc_perc/text()', orderXML))[1]::text)::numeric,
						((xpath('//disc_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//total_amount/text()', orderXML))[1]::text)::numeric,
						(xpath('//remarks/text()', orderXML))[1], true, false, false,
					    ((xpath('//company_id/text()', orderXML))[1]::text)::integer) RETURNING order_id INTO iorder_id;
						
			FOREACH detailXML in array xpath('//OrderDetailList', orderXML) 
			LOOP
				INSERT INTO public.web_order_detail(
					order_id, item_id, unit_id, promo_flag, order_qty, order_price, max_price,
					disc_perc, disc_amount, net_amount, status, disc_qty)
					VALUES (iorder_id, ((xpath('//item_id/text()', detailXML))[1]::text)::integer,
							((xpath('//unit_id/text()', detailXML))[1]::text)::integer,
							(xpath('//promo_flag/text()', detailXML))[1],
							((xpath('//item_qty/text()', detailXML))[1]::text)::numeric,
							((xpath('//item_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//max_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//disc_perc/text()', detailXML))[1]::text)::numeric,
							((xpath('//disc_amount/text()', detailXML))[1]::text)::numeric,
							((xpath('//net_amount/text()', detailXML))[1]::text)::numeric, true,
						    ((xpath('//disc_qty/text()', detailXML))[1]::text)::numeric);
			END LOOP;
		END LOOP;
		
	OPEN icursor FOR
	SELECT 1;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 2)	--cancel order
	THEN
		UPDATE public.web_order_detail SET canceled = true, completed = true WHERE order_id = iorder_id;
		UPDATE public.web_orders SET canceled = true, completed = true WHERE order_id = iorder_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--pending orders
	THEN
		OPEN icursor FOR
		SELECT WO.order_id, WO.order_date, WO.remarks, WO.received_date,
			   CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			   CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			   CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			   (SELECT CASE WHEN WO.salesman_id is null THEN '' ELSE array_to_string(array_agg(emp_name), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM public.web_orders WO
			     INNER JOIN public.customers CUST ON CUST.cust_id = WO.customer_id
			WHERE WO.status = true AND WO.completed = false AND WO.canceled = false AND WO.order_type != 'Checkin'
			ORDER BY WO.order_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)		--bind orders
	THEN
		OPEN icursor FOR
		SELECT ORD.order_id, CASE WHEN WO.item_comp_id is null THEN 1 ELSE WO.item_comp_id END AS item_comp_id
		FROM public.web_orders ORD
			LEFT JOIN LATERAL (
				SELECT ITEM.item_comp_id, WO.order_id
					FROM public.web_orders WO
						 INNER JOIN public.web_order_detail WOD ON WOD.order_id = WO.order_id				
						 INNER JOIN public.item_master ITEM ON ITEM.item_id = WOD.item_id				 
					WHERE WO.order_id = ANY(string_to_array(idevice_id, ',')::int[]) AND ITEM.item_comp_id > 0 AND WOD.completed = false
					GROUP BY ITEM.item_comp_id, WO.order_id
					ORDER BY WO.order_id, ITEM.item_comp_id
			) WO ON WO.order_id = ORD.order_id
			WHERE ORD.order_id = ANY(string_to_array(idevice_id, ',')::int[]);
		RETURN NEXT icursor;		
		
	/*ELSIF (iflag = 5)	--save receipt
	THEN
		FOREACH orderXML in array xpath('//ReceiptList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			chqstatus := (CASE WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cheque') THEN 'false' ELSE 'true' END);
			oppledger := (CASE WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cheque') THEN 100002 
						       WHEN ((xpath('//payment_mode/text()', orderXML))[1]::text = 'Cash') THEN 100013
						  	   ELSE ((xpath('//bank_id/text()', orderXML))[1]::text)::integer END);
			receipt := ((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric;
			
			voucherxml := ('<VoucherXML>' ||
						  	'<VoucherList>' ||
								'<ledger_code>'		|| (xpath('//customer_id/text()', orderXML))[1] ||'</ledger_code>'||
								'<voucher_crdr>'	|| 'Cr' ||'</voucher_crdr>'||
								'<amount>'			|| receipt ||'</amount>'||
								'<opp_ledger_code>'	|| oppledger ||'</opp_ledger_code>'||
								'<status>'			|| chqstatus || '</status>'||
							'</VoucherList>'||
							'<VoucherList>' ||
								'<ledger_code>'		|| oppledger ||'</ledger_code>'||
								'<voucher_crdr>'	|| 'Dr' ||'</voucher_crdr>'||
								'<amount>'			|| receipt ||'</amount>'||
								'<opp_ledger_code>'	|| (xpath('//customer_id/text()', orderXML))[1] ||'</opp_ledger_code>'||
								'<status>'			|| chqstatus ||'</status>'||
							'</VoucherList>'||
						   '</VoucherXML>');
			
		PERFORM fbillwise_receipt(iflag:=3, iregional:=true,
								  iacc_year:=(SELECT year_name FROM fiscal_years ORDER BY year_id DESC LIMIT 1),
								  icompany_id:=((xpath('//company_id/text()', orderXML))[1]::text)::integer,
								  ivoucher_date:=((xpath('//bill_date/text()', orderXML))[1]::text)::timestamp without time zone,
								  ibill_date:=((xpath('//bill_date/text()', orderXML))[1]::text)::timestamp without time zone,
								  iemployee_id:=(xpath('//salesman_id/text()', orderXML))[1]::text,
								  iledger_code:=((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
								  ivoucher_amount:=((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric,
								  iadvance_amount:=((xpath('//advance_amount/text()', orderXML))[1]::text)::numeric,
								  ipayment_mode:=(xpath('//payment_mode/text()', orderXML))[1]::text,
								  iopp_ledger_code:=oppledger,
								  icheque_no:=(xpath('//cheque_no/text()', orderXML))[1]::text,
								  icheque_date:=((xpath('//cheque_date/text()', orderXML))[1]::text)::date,
								  iremarks:=(xpath('//remarks/text()', orderXML))[1]::text,
								  invoice_xml:=CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', orderXML)),' ')::text ||'</PaymentXML>'),
								  ivoucher_xml:=voucherxml,
								  iuser_id:=((xpath('//user_id/text()', orderXML))[1]::text)::integer,
								  icounter:=(xpath('//device_id/text()', orderXML))[1]::text,
								  itds_amount:=0.00);
		END LOOP;*/
		
	ELSIF (iflag = 6)	--insert line collection receipts
	THEN
	   detailXML = XMLPARSE(CONTENT iorder_xml);
			
		INSERT INTO public.line_colln(
			colln_date, colln_beat, colln_amt, colln_emp, colln_exp, colln_cash, colln_cheque, colln_bank, colln_user,
			colln_counter, colln_status, colln_type, colln_count, colln_exp_xml, colln_sync_date, colln_sync_user)
			VALUES (NOW(), NULL, ((xpath('//receipt_value/text()', detailXML))[1]::text)::numeric,
					string_to_array((xpath('//salesman_id/text()', detailXML))[1]::text,',')::integer[],
					((xpath('//expense_amt/text()', detailXML))[1]::text)::numeric,
					((xpath('//cash_value/text()', detailXML))[1]::text)::numeric,
					((xpath('//cheque_value/text()', detailXML))[1]::text)::numeric,
					((xpath('//bank_value/text()', detailXML))[1]::text)::numeric,
					((xpath('//user_id/text()', detailXML))[1]::text)::integer,
					(xpath('//device_id/text()', detailXML))[1]::text, true, 'Mobile',
					((xpath('//receipt_count/text()', detailXML))[1]::text)::integer,
					array_to_string((xpath('//ExpenseXML', detailXML)),' ')::text, NULL, NULL) RETURNING colln_no INTO iorder_id;
					
		IF (((xpath('//expense_amt/text()', detailXML))[1]::text)::numeric > 0)
		THEN
			INSERT INTO public.line_colln_exp(
				colln_no, exp_lgrcod, exp_amount, exp_detail, exp_status)
				VALUES (iorder_id, 100164, ((xpath('//expense_amt/text()', detailXML))[1]::text)::numeric, '', true);
		END IF;					
					
		FOREACH orderXML in array xpath('//ReceiptList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.line_colln_detail(
				colln_no, colln_date, colln_emp, company_id, cust_rowno, customer_id, opp_ledger, receipt_amount,
				disc_amount, payment_mode, cheque_no, cheque_date, remarks, bill_detail, vch_detail, status)
				VALUES (iorder_id, ((xpath('//receipt_date/text()', orderXML))[1]::text)::timestamp,
						string_to_array((xpath('//salesman_id/text()', orderXML))[1]::text,',')::integer[],
						((xpath('//company_id/text()', orderXML))[1]::text)::integer,
						((xpath('//row_no/text()', orderXML))[1]::text)::integer,
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						((xpath('//bank_id/text()', orderXML))[1]::text)::integer,
						((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric, 0,
						(xpath('//payment_mode/text()', orderXML))[1]::text,
						(xpath('//cheque_no/text()', orderXML))[1]::text,
						((xpath('//cheque_date/text()', orderXML))[1]::text)::date,
						(xpath('//remarks/text()', orderXML))[1]::text,
						CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', orderXML)),' ')::text ||'</PaymentXML>'),
						CONCAT('<VoucherXML>'|| array_to_string((xpath('//VoucherList', orderXML)),' ')::text ||'</VoucherXML>'), true);
		END LOOP;
		
		FOREACH orderXML in array xpath('//denomList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.line_colln_denom(
				colln_no, denom_name, denom_count, denom_amount, denom_status)
				VALUES (iorder_id, (xpath('//denom_name/text()', orderXML))[1]::text,
						((xpath('//denom_count/text()', orderXML))[1]::text)::integer,
						((xpath('//denom_amt/text()', orderXML))[1]::text)::numeric, true);
		END LOOP;
	
		
	ELSIF (iflag = 7)	--amount detail
	THEN
		OPEN icursor FOR
		SELECT	
			sum(case when payment_mode = 'Cash' then receipt_amount else 0 end) as cash_amt, 
			sum(case when payment_mode = 'Cheque' then receipt_amount else 0 end) as cheque_amt, 
			sum(case when payment_mode = 'Cheque' then 1 else 0 end) as cheque_count,
			sum(case when payment_mode = 'Bank Transfer' then receipt_amount else 0 end) as bank_amt,
			sum(receipt_amount) as total_amt
		FROM public.web_receipts
		WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--receipt approval
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
        	--SELECT * FROM public.web_receipts WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]) AND status = true
			SELECT * FROM public.line_colln_detail WHERE colln_no = iorder_id AND status = true
    	LOOP
			/*chqstatus := (CASE WHEN temprow.payment_mode = 'Cheque' THEN 'false' ELSE 'true' END);
			oppledger := (CASE WHEN temprow.payment_mode = 'Cheque' THEN 100002 
						       WHEN temprow.payment_mode = 'Cash' THEN 100013
						       ELSE temprow.bank_ledger END);			
			
			voucherxml := ('<VoucherXML>'||
						  	'<VoucherList>'||
								'<ledger_code>'||temprow.customer_id||'</ledger_code>'||
								'<voucher_crdr>'||'Cr'||'</voucher_crdr>'||
								'<amount>'||temprow.receipt_amount||'</amount>'||
								'<opp_ledger_code>'||oppledger||'</opp_ledger_code>'||
								'<status>'||chqstatus ||'</status>'||
							'</VoucherList>'||
							'<VoucherList>'||
								'<ledger_code>'||oppledger||'</ledger_code>'||
								'<voucher_crdr>'||'Dr'||'</voucher_crdr>'||
								'<amount>'||temprow.receipt_amount||'</amount>'||
								'<opp_ledger_code>'||temprow.customer_id||'</opp_ledger_code>'||
								'<status>'||chqstatus||'</status>'||
							'</VoucherList>'||
						   '</VoucherXML>');*/
			
		PERFORM public.fbillwise_receipt(iflag=>3, iregional=>true,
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
								  iuser_id=>idevice_id::integer,
								  icounter=>iorder_xml);
		END LOOP;
		
		UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = idevice_id::integer WHERE colln_no = iorder_id RETURNING colln_exp, colln_exp_xml INTO icolln_exp, iorder_xml;
		UPDATE public.line_colln_detail SET status = false WHERE colln_no = iorder_id;
		UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = iorder_id;
		UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = iorder_id;		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--cancel pending approvals
	THEN
		UPDATE public.web_receipts SET status = false, user_id = iorder_id::integer, remarks = 'Cancelled'  WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]) AND status = true;		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--insert expiry returns
	THEN
		FOREACH orderXML in array xpath('//ReturnList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.expiry_return(
				expret_date, customer_id, company_id, salesman_id, items_count, bags_count, expret_amount,
				status, remarks, print_count, ts_date)
				VALUES (((xpath('//ret_date/text()', orderXML))[1]::text)::timestamp without time zone,
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						((xpath('//company_id/text()', orderXML))[1]::text)::integer,
						string_to_array(((xpath('//salesman_id/text()', orderXML))[1]::text)::text,',')::int[],
						((xpath('//items_count/text()', orderXML))[1]::text)::integer,
						((xpath('//bags_count/text()', orderXML))[1]::text)::numeric,
						((xpath('//total_amount/text()', orderXML))[1]::text)::numeric, true,
						(xpath('//remarks/text()', orderXML))[1]::text, 0, NOW()) RETURNING expret_id INTO iorder_id;
						
			FOREACH detailXML in array xpath('//ReturnDetailList', orderXML) 
			LOOP
				INSERT INTO public.expiry_return_detail(
					ret_id, ret_type, ret_item_id, ret_unit_id, ret_batch_no, ret_batch_date, ret_expiry_date,
					ret_qty, ret_price, ret_mrp, ret_amount, ret_reamarks, ret_status)
					VALUES (iorder_id, (xpath('//ret_type/text()', detailXML))[1]::text,
							((xpath('//item_id/text()', detailXML))[1]::text)::integer,
							((xpath('//unit_id/text()', detailXML))[1]::text)::integer,
							(xpath('//batch_no/text()', detailXML))[1]::text,
							(xpath('//batch_date/text()', detailXML))[1]::text,
							(xpath('//expiry_date/text()', detailXML))[1]::text,
							((xpath('//return_qty/text()', detailXML))[1]::text)::numeric,
							((xpath('//sale_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//max_price/text()', detailXML))[1]::text)::numeric,
							((xpath('//net_amount/text()', detailXML))[1]::text)::numeric,
							(xpath('//remarks/text()', detailXML))[1]::text, 'Open');
			END LOOP;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	
		
	END IF;
END;
$BODY$;


--fsales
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
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.cost_wot, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, ITEM.item_code,
			CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.weigh_scale, UNIT.decimal_count, ITEM.batch_config,			
			CASE WHEN ITEM.allow_loyalty = true THEN ITEM.loyalty_pv ELSE 0 END AS loyalty_pv,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
			CASE WHEN iprice_level = 0 THEN IGROUP.pricea_discount WHEN iprice_level = 1 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
			STOCK.stock, EAN.ean_code AS barcode,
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
				SELECT ean_code FROM public.ean_codes WHERE item_id = isale_cust_id AND status = true LIMIT 1
			) EAN ON true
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
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced)))
							FROM public.item_unit_rates
							WHERE item_id = RATE.item_id AND unit_id = RATE.unit_id AND ienable_freight = true) x
				) QWS ON TRUE
		WHERE
			ITEM.item_id = isale_cust_id AND (CASE WHEN ivoucher_no > 0 THEN RATE.unit_id = ivoucher_no ELSE RATE.unit_slno = (CASE WHEN ITEM.item_retail_item = false THEN 0 ELSE (SELECT MAX(unit_slno) FROM item_unit_rates WHERE item_id = ITEM.item_id) END) END);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.batch_config, ITEM.allow_sales, ITEM.item_ename, ITEM.item_status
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
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) >= STOCK.stock) THEN STOCK.stock ELSE coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) END AS order_qty,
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
				SOD.acc_year = iacc_year AND SOD.so_id = iso_id AND ITEM.item_comp_id IN (0, icompany_id) AND SOD.so_completed = false AND SOD.so_canceled = false AND
				CASE WHEN closeorder = true THEN STOCK.stock > 0 ELSE SOD.status = true END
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
	
	END IF;
END;
$BODY$;


--fcompany_master
DROP FUNCTION public.fcompany_master;

CREATE OR REPLACE FUNCTION public.fcompany_master(
	iflag integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	icomp_name character varying DEFAULT NULL::character varying,
	icomp_address1 character varying DEFAULT NULL::character varying,
	icomp_address2 character varying DEFAULT NULL::character varying,
	icomp_address3 character varying DEFAULT NULL::character varying,
	icomp_tname character varying DEFAULT NULL::character varying,
	icomp_taddress1 character varying DEFAULT NULL::character varying,
	icomp_taddress2 character varying DEFAULT NULL::character varying,
	icomp_taddress3 character varying DEFAULT NULL::character varying,
	icomp_short character varying DEFAULT NULL::character varying,
	icomp_tel character varying DEFAULT NULL::character varying,
	icomp_phone character varying DEFAULT NULL::character varying,
	icomp_mail character varying DEFAULT NULL::character varying,
	istate_name character varying DEFAULT NULL::character varying,
	iis_active boolean DEFAULT NULL::boolean,
	iwebsite_name character varying DEFAULT NULL::character varying,
	icomp_gst_no character varying DEFAULT NULL::character varying,
	icomp_pin character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	istylesheet_id integer DEFAULT NULL::integer,
	ibank_id integer DEFAULT NULL::integer,
	igst_applicable boolean DEFAULT NULL::boolean,
	itcs_applicable boolean DEFAULT NULL::boolean,
	icomp_default boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	ibill_greeting text DEFAULT NULL::text,
	ifssai_no text DEFAULT NULL::text,
	ipan_no text DEFAULT NULL::text,
	iprice_fixing text DEFAULT NULL::text,
	ieinvoice_applicable boolean DEFAULT NULL::boolean,
	ieinvoice_date date DEFAULT NULL::date,
	ieinvoice_incl_eway boolean DEFAULT NULL::boolean,
	ieway_applicable boolean DEFAULT NULL::boolean,
	ieway_date date DEFAULT NULL::date,
	ieway_inter_limit numeric DEFAULT NULL::numeric,
	ieway_intra_apl boolean DEFAULT NULL::boolean,
	ieway_intra_limit numeric DEFAULT NULL::numeric,
	inegstk_apl boolean DEFAULT NULL::boolean,
	iprefix_code character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert (OR) update
	THEN
		IF NOT EXISTS (SELECT 1 FROM companys WHERE comp_id = icomp_id)
		THEN		
			INSERT INTO public.companys(
				comp_name, comp_address1, comp_address2, comp_address3, comp_tname, comp_taddress1,
				comp_taddress2, comp_taddress3, comp_short, comp_tel, comp_phone, comp_mail, state_name,
				is_active, website_name, comp_gst_no, comp_pin, state_code, stylesheet_id, bank_id,
				gst_applicable, tcs_applicable, bill_greeting, comp_default, fssai_no, pan_no, price_fixing,
				einvoice_applicable, comp_remarks, einvoice_date, eway_applicable, eway_date, eway_inter_limit,
				einvoice_incl_eway, eway_intra_apl, eway_intra_limit, negstk_apl, prefix_code, nrm_user_apl)
				VALUES (icomp_name, icomp_address1, icomp_address2, icomp_address3, icomp_tname,
						icomp_taddress1, icomp_taddress2, icomp_taddress3, icomp_short, icomp_tel,
						icomp_phone, icomp_mail, istate_name, true, iwebsite_name, icomp_gst_no, icomp_pin,
						istate_code, istylesheet_id, ibank_id, igst_applicable, itcs_applicable,
						ibill_greeting, icomp_default, ifssai_no, ipan_no, iprice_fixing, ieinvoice_applicable, ' ',
					    ieinvoice_date, ieway_applicable, ieway_date, ieway_inter_limit, ieinvoice_incl_eway,
					   	ieway_intra_apl, ieway_intra_limit, inegstk_apl, iprefix_code, true) RETURNING comp_id INTO icomp_id;
						
			SELECT style_id INTO ibank_id FROM print_styles WHERE voucher_code = 5 LIMIT 1;
			PERFORM public.fsales_categories(iflag:=1, icategory_name:='Default Sale Category', icategory_short:='',
											 icategory_status:='Y', icategory_group:=icomp_id, icategory_config:='N',
											 iinvoice_print_copies:=1, iinvoice_crprint_copies:=1,
											 iinvoice_no_type:='Continuous', istarting_billno:=-1,
											 iinvoice_print_style:=ibank_id,
											 iprint_style:=concat(ibank_id,',',ibank_id,',',ibank_id, ',',ibank_id));
											 
			SELECT coalesce(max(year_id),0)+1 INTO ibank_id FROM public.fiscal_years;
			--SELECT date_part('year', current_date) INTO istylesheet_id;
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id, voucher_no, cheques)
				(SELECT ibank_id, year_name, begin_date, end_date, icomp_id, null, null
					FROM public.fiscal_years WHERE year_id = ibank_id-1);
				/*VALUES (ibank_id, concat(istylesheet_id,'-', istylesheet_id+1),
						make_date(istylesheet_id,04,01), make_date(istylesheet_id+1,03,31), icomp_id, null, null);
						
			INSERT INTO public.fiscal_years(
				year_id, year_name, begin_date, end_date, comp_id, voucher_no, cheques)
				VALUES (ibank_id, concat(istylesheet_id,'-', istylesheet_id+1),
						make_date(istylesheet_id,04,01), make_date(istylesheet_id+1,03,31), icomp_id, null, null);*/
											 
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>24, ilog_keyno=>icomp_id, ilog_keyname=>icomp_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>24, ilog_keyno=>icomp_id) INTO source_json;
			
			UPDATE public.companys
				SET comp_name = icomp_name, comp_address1 = icomp_address1, comp_address2 = icomp_address2,
					comp_address3 = icomp_address3, comp_tname = icomp_tname, comp_taddress1 = icomp_taddress1,
					comp_taddress2 = icomp_taddress2, comp_taddress3 = icomp_taddress3, comp_short = icomp_short,
					comp_tel = icomp_tel, comp_phone = icomp_phone, comp_mail = icomp_mail, state_name = istate_name,
					website_name = iwebsite_name, comp_gst_no = icomp_gst_no, comp_pin = icomp_pin, state_code = istate_code,
					stylesheet_id  = istylesheet_id, bank_id = ibank_id, gst_applicable = igst_applicable,
					tcs_applicable = itcs_applicable, bill_greeting = ibill_greeting, comp_default = icomp_default,
					fssai_no = ifssai_no, pan_no = ipan_no, modified_on = NOW(), price_fixing = iprice_fixing,
					einvoice_applicable = ieinvoice_applicable, einvoice_date = ieinvoice_date,
					eway_applicable = ieway_applicable, eway_date = ieway_date, eway_inter_limit = ieway_inter_limit,
					einvoice_incl_eway = ieinvoice_incl_eway, eway_intra_apl = ieway_intra_apl,
					eway_intra_limit = ieway_intra_limit, negstk_apl = inegstk_apl, prefix_code = iprefix_code
				WHERE comp_id = icomp_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>24, ilog_keyno=>icomp_id, ilog_keyname=>icomp_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		OPEN icursor FOR
		SELECT icomp_id AS comp_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM public.companys WHERE comp_id = icomp_id;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete
	THEN		
		UPDATE public.companys SET is_active = false WHERE comp_id = icomp_id;			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;



--fusersettings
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
		SELECT COUNT(*) FROM public.price_levels WHERE level_status = true;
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


--add function foptical_prescription	
CREATE OR REPLACE FUNCTION public.foptical_prescription(
	iflag integer,
	ipresc_no integer DEFAULT NULL::integer,
	ipresc_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	icustomer_no integer DEFAULT NULL::integer,
	icustomer_name character varying DEFAULT NULL::character varying,
	icustomer_address character varying DEFAULT NULL::character varying,
	icustomer_phone character varying DEFAULT NULL::character varying,
	icustomer_age integer DEFAULT NULL::integer,
	icustomer_gender character varying DEFAULT NULL::character varying,
	ir_dv_sph character varying DEFAULT NULL::character varying,
	ir_dv_cyl character varying DEFAULT NULL::character varying,
	ir_dv_axis character varying DEFAULT NULL::character varying,
	ir_dv_va character varying DEFAULT NULL::character varying,
	ir_nv_sph character varying DEFAULT NULL::character varying,
	ir_nv_cyl character varying DEFAULT NULL::character varying,
	ir_nv_axis character varying DEFAULT NULL::character varying,
	ir_nv_va character varying DEFAULT NULL::character varying,
	il_dv_sph character varying DEFAULT NULL::character varying,
	il_dv_cyl character varying DEFAULT NULL::character varying,
	il_dv_axis character varying DEFAULT NULL::character varying,
	il_dv_va character varying DEFAULT NULL::character varying,
	il_nv_sph character varying DEFAULT NULL::character varying,
	il_nv_cyl character varying DEFAULT NULL::character varying,
	il_nv_axis character varying DEFAULT NULL::character varying,
	il_nv_va character varying DEFAULT NULL::character varying,
	ilens_type character varying DEFAULT NULL::character varying,
	ilens_coating character varying DEFAULT NULL::character varying,
	iframe_type character varying DEFAULT NULL::character varying,
	ilens_price numeric DEFAULT NULL::numeric,
	iframe_price numeric DEFAULT NULL::numeric,
	iextra_charge numeric DEFAULT NULL::numeric,
	itotal_amount numeric DEFAULT NULL::numeric,
	ipaid_amount numeric DEFAULT NULL::numeric,
	ipending_amount numeric DEFAULT NULL::numeric,
	iremarks character varying DEFAULT NULL::character varying,
	istatus boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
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
		IF NOT EXISTS (SELECT 1 FROM public.optical_prescription WHERE presc_no = ipresc_no)
		THEN
			INSERT INTO public.optical_prescription(
				presc_date, customer_no, customer_name, customer_address, customer_phone, customer_age, customer_gender, r_dv_sph, r_dv_cyl, r_dv_axis, r_dv_va, r_nv_sph, r_nv_cyl, r_nv_axis, r_nv_va, l_dv_sph, l_dv_cyl, l_dv_axis, l_dv_va, l_nv_sph, l_nv_cyl, l_nv_axis, l_nv_va, lens_type, lens_coating, frame_type, lens_price, frame_price, extra_charge, total_amount, paid_amount, pending_amount, remarks, status)
				VALUES (ipresc_date, icustomer_no, icustomer_name, icustomer_address, icustomer_phone, icustomer_age,
						icustomer_gender, ir_dv_sph, ir_dv_cyl, ir_dv_axis, ir_dv_va, ir_nv_sph, ir_nv_cyl, ir_nv_axis,
						ir_nv_va, il_dv_sph, il_dv_cyl, il_dv_axis, il_dv_va, il_nv_sph, il_nv_cyl, il_nv_axis,
						il_nv_va, ilens_type, ilens_coating, iframe_type, ilens_price, iframe_price, iextra_charge,
						itotal_amount, ipaid_amount, ipending_amount, iremarks, istatus);
		ELSE
			UPDATE public.optical_prescription
				SET presc_date=ipresc_date, customer_no=icustomer_no, customer_name=icustomer_name, customer_address=icustomer_address,
					customer_phone=icustomer_phone, customer_age=icustomer_age, customer_gender=icustomer_gender, r_dv_sph=ir_dv_sph,
					r_dv_cyl=ir_dv_cyl, r_dv_axis=ir_dv_axis, r_dv_va=ir_dv_va, r_nv_sph=ir_nv_sph, r_nv_cyl=ir_nv_cyl,
					r_nv_axis=ir_nv_axis, r_nv_va=ir_nv_va, l_dv_sph=il_dv_sph, l_dv_cyl=il_dv_cyl, l_dv_axis=il_dv_axis,
					l_dv_va=il_dv_va, l_nv_sph=il_nv_sph, l_nv_cyl=il_nv_cyl, l_nv_axis=il_nv_axis, l_nv_va=il_nv_va,
					lens_type=ilens_type, lens_coating=ilens_coating, frame_type=iframe_type, lens_price=ilens_price,
					frame_price=iframe_price, extra_charge=iextra_charge, total_amount=itotal_amount,
					paid_amount=ipaid_amount, pending_amount=ipending_amount, remarks=iremarks, status=istatus
				WHERE presc_no=ipresc_no;
		END IF;
		
		OPEN icursor FOR 
		SELECT ipresc_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT OP.*, CUST.cust_ename, CUST.cust_eadd1, CUST.cust_phone1, CUST.cust_landmark, 
			   DATE_PART('YEAR', AGE(OP.presc_date::date, CUST.birth_date)) AS customer_age
			FROM public.optical_prescription OP
				 INNER JOIN public.customers CUST ON CUST.cust_id = OP.customer_no
				 WHERE OP.presc_no=ipresc_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE public.optical_prescription SET status = false WHERE presc_no=ipresc_no;			
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--select customer
	THEN
		OPEN icursor FOR
		SELECT cust_id, cust_ename, cust_eadd1, cust_landmark AS landmark, DATE_PART('YEAR', AGE(current_date, birth_date)) AS age FROM public.customers WHERE cust_id = ipresc_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--complete payment
	THEN
		UPDATE public.optical_prescription SET pending_amount = 0, paid_amount = total_amount WHERE presc_no = ipresc_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;



INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1583, 500, 12, $$Font$$, 10, true, false, 0, false, 0, 0);
	
ALTER TABLE public.grid_columns
    ADD COLUMN column_font integer;
    
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2018, $$Line Receipt - Cust Receipt$$, $$Line Receipt - Cust Receipt$$, null, null, 'N', null);    
	
	
--alter grid sql 752
--alter grid sql 751
--fline receipt
--fgrid
--add grid 754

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
DECLARE rcddate    TIMESTAMP WITHOUT TIME ZONE;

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
			colln_counter, colln_status, colln_type, colln_count, colln_exp_xml, colln_sync_date, colln_sync_user)
			VALUES (icolln_date, icolln_beat, icolln_amt, string_to_array(icolln_emp,',')::int[], icolln_exp,
					icolln_cash, icolln_cheque, icolln_bank, icolln_user, icolln_counter, iregional, 'Manual',
					icolln_count, ifinpay_xml, CASE WHEN iregional = false THEN NOW() ELSE NULL END,
				    CASE WHEN iregional = false THEN icolln_user ELSE NULL END) RETURNING colln_no INTO icolln_no;
					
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
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_detail WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND status = true
    	LOOP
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
		
		UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		UPDATE public.line_colln_detail SET status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		PERFORM public.fline_receipt(iflag:=8, icolln_no:=icolln_no, iacc_year:=iacc_year, icompany_id:=icompany_id, icolln_user:=icolln_user, icolln_counter:=icolln_counter, icolln_emp:=icolln_emp);
		CLOSE icursor;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 6)	--select collection detail nos
	THEN
		OPEN icursor FOR
		SELECT array_to_string(array_agg(colln_det_no),',') AS colln_no FROM public.line_colln_detail WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--cancel pending approvals
	THEN
		UPDATE public.line_colln SET colln_status = false, colln_sync_date = NOW(), colln_sync_user = icolln_user, colln_remarks = 'Cancelled by user' WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		UPDATE public.line_colln_detail SET status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		UPDATE public.line_colln_denom SET denom_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		UPDATE public.line_colln_exp SET exp_status = false WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 8)	--approve financial payments
	THEN
		rcddate = current_timestamp;
		FOR temprow IN
			SELECT * FROM public.line_colln_exp WHERE colln_no = ANY(string_to_array(icolln_emp,',')::bigint[]) AND exp_status = true
    	LOOP
			SELECT colln_exp, colln_exp_xml INTO icolln_exp, ifinpay_xml FROM public.line_colln WHERE colln_no = temprow.colln_no;
			PERFORM public.ffinancial_entry(iflag:=1, iacc_year:=iacc_year, icompany_id:=icompany_id, 
											ivoucher_code:=35, ivoucher_date:=rcddate, 
											ivoucher_amount:=icolln_exp, iledger_code:=100164, 
											iopp_ledger_code:=100013, ivoucherxml:=ifinpay_xml,
											iuser_id:=icolln_user, icounter:=icolln_counter);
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
		SELECT SUM(colln_cash) AS colln_cash, SUM(colln_cheque) AS colln_cheque, SUM(colln_bank) AS colln_bank, SUM(colln_amt) AS colln_amt FROM public.line_colln WHERE colln_no = ANY(string_to_array(icolln_counter,',')::bigint[]);
		RETURN NEXT icursor;		
								
	END IF;
END;
$BODY$;




DROP FUNCTION public.fgrid;

CREATE OR REPLACE FUNCTION public.fgrid(
	iflag integer DEFAULT NULL::integer,
	igrid_id integer DEFAULT NULL::integer,
	igrid_name text DEFAULT NULL::text,
	igrid_desc character varying DEFAULT NULL::character varying,
	igrid_sql text DEFAULT NULL::text,
	iprint_method character varying DEFAULT NULL::character varying,
	iprint_xml text DEFAULT NULL::text,
	isort_column integer DEFAULT NULL::integer,
	isort_order character varying DEFAULT NULL::character varying,
	igrid_status boolean DEFAULT NULL::boolean,
	icolumns_xml text DEFAULT NULL::text,
	iui_xml text DEFAULT NULL::text)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml XML;

BEGIN

	IF (iflag = 1)	--Insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.grid_details WHERE grid_id = igrid_id)
		THEN
			igrid_id = (SELECT CASE WHEN igrid_id = 0 THEN COALESCE(max(grid_id),0)+1 ELSE igrid_id END FROM public.grid_details);
			
			INSERT INTO public.grid_details (
				grid_id, grid_name, grid_desc, grid_sql, print_method,	print_xml, sort_column, 
				sort_order, grid_status, ui_xml)
				VALUES (igrid_id, igrid_name, igrid_desc, igrid_sql, iprint_method, iprint_xml, isort_column,
						isort_order, igrid_status, iui_xml) RETURNING grid_id INTO igrid_id;
		ELSE		
			UPDATE public.grid_details
				SET grid_name=igrid_name, grid_desc=igrid_desc, grid_sql=igrid_sql, print_method=iprint_method,
					print_xml=iprint_xml, sort_column=isort_column, sort_order=isort_order, ui_xml=iui_xml
				WHERE grid_id=igrid_id;
			DELETE FROM grid_columns WHERE grid_id = igrid_id;			
		END IF;	
		
		FOREACH ixml in array xpath('//Detail', XMLPARSE(CONTENT icolumns_xml))
		LOOP
			INSERT INTO public.grid_columns(
				grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility,
				column_filter,	column_total, column_grouping, column_color, cell_condition, 
				condition_color, check_status, column_font)
				VALUES(igrid_id, ((xpath('//column_no/text()', ixml))[1]::text)::integer,
						(xpath('//data_type/text()', ixml))[1]::text,
						(xpath('//column_name/text()', ixml))[1]::text,
						((xpath('//column_width/text()', ixml))[1]::text)::numeric,
						(xpath('//column_alignment/text()', ixml))[1]::text,
						((xpath('//column_visibility/text()', ixml))[1]::text)::boolean,
						((xpath('//column_filter/text()', ixml))[1]::text)::boolean,
						((xpath('//column_total/text()', ixml))[1]::text)::boolean,
						((xpath('//column_grouping/text()', ixml))[1]::text)::boolean,
						(xpath('//column_color/text()', ixml))[1]::text,
						(xpath('//cell_condition/text()', ixml))[1]::text,
						(xpath('//condition_color/text()', ixml))[1]::text,
						(xpath('//check_status/text()', ixml))[1]::text,
					  	NULLIF(((xpath('//font_role/text()', ixml))[1]::text)::integer, 0)::integer);			
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--select grid details
	THEN
		OPEN icursor FOR
		SELECT * FROM public.grid_details WHERE grid_id = igrid_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select grid columns
	THEN
		OPEN icursor FOR
		SELECT * FROM public.grid_columns WHERE grid_id = igrid_id ORDER BY column_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)  --save width
	THEN		
		FOREACH ixml in array xpath('//LayoutList', XMLPARSE(CONTENT icolumns_xml))
		LOOP
			UPDATE public.grid_columns
				SET column_width = ((xpath('//column_width/text()', ixml))[1]::text)::numeric
				WHERE grid_id = igrid_id AND column_no = ((xpath('//column_no/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)  --enable filter columns
	THEN
		FOREACH ixml in array xpath('//LayoutList', XMLPARSE(CONTENT icolumns_xml))
		LOOP
			UPDATE public.grid_columns
				SET column_filter = ((xpath('//column_filter/text()', ixml))[1]::text)::boolean
				WHERE serial_id = ((xpath('//serial_id/text()', ixml))[1]::text)::integer;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)  --show/hide columns
	THEN		
		FOREACH ixml in array xpath('//LayoutList', XMLPARSE(CONTENT icolumns_xml))
		LOOP
			UPDATE public.grid_columns
				SET column_visibility = ((xpath('//column_visibility/text()', ixml))[1]::text)::boolean
				WHERE serial_id = ((xpath('//serial_id/text()', ixml))[1]::text)::integer;			
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;		

	ELSIF (iflag = 7) --print report
	THEN 		
		OPEN icursor FOR
		SELECT 
			GRID.grid_sql, GRID.sort_column, GRID.sort_order, GRID.grid_desc, GRID.grid_name,
			STRING_AGG(CASE WHEN GRIDCOL.column_filter = TRUE THEN GRIDCOL.column_no::text END, ',') AS filter_column,
			STRING_AGG(CASE WHEN GRIDCOL.column_grouping = TRUE THEN GRIDCOL.column_name END, ',') AS group_column--,
			--(SELECT GSTART.report_column FROM report_dialog_layouts GSTART WHERE GSTART.report_id = iGridID AND GSTART.show_hide = TRUE ORDER BY GSTART.report_column LIMIT 1) AS start_column
			FROM
				grid_details GRID
				INNER JOIN grid_columns GRIDCOL ON GRID.grid_id = GRIDCOL.grid_id
			WHERE 
				GRID.grid_id = igrid_id
			GROUP BY
				GRID.grid_sql, GRID.sort_column, GRID.sort_order, GRID.grid_desc, GRID.grid_name;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;



INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (754, $$Line receipt - Mainview$$, null, $$SELECT LC.colln_no, LC.colln_date,
	   (SELECT array_to_string(array_agg(EMP.emp_name), ',') FROM public.employee_master EMP WHERE EMP.emp_id = ANY(LC.colln_emp)) AS salesman,	   
	   LC.colln_amt, LC.colln_count, UE.user_name, CASE WHEN LC.colln_status = false THEN 'Approved' ELSE 'Approval Pending' END
	FROM public.line_colln LC
		 INNER JOIN public.users_list UE ON UE.user_id = LC.colln_user
	WHERE LC.colln_type = 'Manual' AND LC.colln_date::date BETWEEN 'ifrom_date' AND 'ito_date'
	ORDER BY LC.colln_date DESC;$$, $$QtRPT$$, null, 1, $$Descending$$, true, null);
	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	1,	$$DateTime$$,	$$Date$$,	17.01,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	2,	$$Text$$,	$$Salesman$$,	17.52,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	3,	$$NumericTS$$,	$$Amount$$,	17.62,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	4,	$$Text$$,	$$Count$$,	9.98,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	5,	$$Text$$,	$$User$$,	9.98,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	754,	6,	$$Text$$,	$$Status$$,	24.44,	$$Center$$,	true,	false,	false,	false,	$$#ffeeeeec$$,	NULL,	NULL,	$$None$$,	NULL);


update grid_details SET grid_sql = $$SELECT CD.colln_date, CUST.cust_ename, CUST.cust_eadd2, CD.receipt_amount, CD.payment_mode
	FROM public.line_colln_detail CD
		 INNER JOIN public.customers CUST ON CUST.cust_id = CD.customer_id
	WHERE CD.colln_no IN (icolln_no) --AND CD.status = true
	ORDER BY CD.colln_date;$$
	where grid_id = 752;
	
update grid_details SET grid_sql = $$SELECT string_agg(LC.colln_no::text,','), CASE WHEN LC.colln_status = false THEN USR.user_name ELSE '' END,
	   LC.colln_sync_date, SUM(LC.colln_amt) AS colln_amt,
	   (SELECT array_to_string(array_agg(EMP.emp_name), ',') FROM public.employee_master EMP WHERE EMP.emp_id = ANY(LC.colln_emp)) AS salesman,
	   LC.colln_date::date, SUM(LC.colln_count) AS colln_count, SUM(LC.colln_cash) AS colln_cash, SUM(LC.colln_cheque) AS colln_cheque,
	   SUM(LC.colln_bank) AS colln_bank, SUM(LC.colln_exp) AS colln_exp, SUM((LC.colln_cash - coalesce(LC.colln_exp,0))) AS net_cash,
	   LC.colln_counter, LC.colln_type, UE.user_name
	FROM public.line_colln LC
		 INNER JOIN public.users_list UE ON UE.user_id = LC.colln_user
         LEFT JOIN public.users_list USR ON USR.user_id = LC.colln_sync_user
	WHERE CASE WHEN iapproved = false THEN LC.colln_date::date BETWEEN 'ifrom_date' AND 'ito_date' ELSE LC.colln_status = true END
	GROUP BY LC.colln_status, USR.user_name, LC.colln_sync_date, LC.colln_emp, LC.colln_date::date, LC.colln_counter, LC.colln_type, UE.user_name
	ORDER BY LC.colln_date::date;$$
	where grid_id = 751;	
	
delete from grid_columns where grid_id in (751,752);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	0,	$$Text$$,	$$#$$,	4.05,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	1,	$$Text$$,	$$Approved By$$,	16.74,	$$Left$$,	true,	false,	false,	false,	$$#ffd3d7cf$$,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	2,	$$DateTime$$,	$$Approved On$$,	9.79,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	3,	$$NumericTS$$,	$$Collection$$,	9.10,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	4,	$$Text$$,	$$Salesman$$,	9.79,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	5,	$$DateTime$$,	$$Sent Date$$,	12.31,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	6,	$$Text$$,	$$Count$$,	5.50,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	7,	$$NumericTS$$,	$$Cash$$,	8.20,	$$Right$$,	false,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	8,	$$NumericTS$$,	$$Cheque$$,	7.64,	$$Right$$,	false,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	9,	$$NumericTS$$,	$$Bank$$,	6.91,	$$Right$$,	false,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	10,	$$NumericTS$$,	$$Expense$$,	8.72,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	11,	$$NumericTS$$,	$$Net Cash$$,	9.79,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$,	1);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	12,	$$Text$$,	$$Counter$$,	8.26,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	13,	$$Text$$,	$$Type$$,	7.64,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	751,	14,	$$Text$$,	$$Sent By$$,	5.20,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	0,	$$DateTime$$,	$$Time$$,	20.13,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	1,	$$Text$$,	$$Customer$$,	20.92,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	2,	$$Text$$,	$$Place$$,	24.88,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	3,	$$NumericTS$$,	$$Amount$$,	13.47,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	752,	4,	$$Text$$,	$$Payment Type$$,	17.75,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
		
		
delete from grid_columns WHERE grid_id = 737;
delete from grid_details WHERE grid_id = 737;
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (737, $$Suggested Item(s)$$, null, $$SELECT
	RATE.item_id, RATE.unit_id, ITEM.item_code, ITEM.item_ename, UNIT.unit_desc, RATE.sales_pricea, STK.stock, SOD.order_qty, RATE.max_price, PUR.pur_date, PUR.stock_age--, SAL.avgsale_qty
FROM
	public.item_master ITEM
	INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
	INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
	INNER JOIN LATERAL (SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = 'iacc_year' AND company_id = icompany_id AND item_id = RATE.item_id AND unit_id = RATE.unit_id
						) STK ON STK.stock > 0
	LEFT JOIN LATERAL (SELECT PUR.pur_date, (CURRENT_DATE - PUR.pur_date::date) AS stock_age
							FROM public.purchase_details PD
				 				 INNER JOIN public.purchases PUR ON PUR.pur_id = PD.pur_id
							WHERE PUR.company_id = icompany_id AND PD.item_id = RATE.item_id AND PD.unit_id = RATE.unit_id AND PUR.status = true
							ORDER BY PUR.pur_date DESC LIMIT 1
						) PUR ON TRUE
	/*LEFT JOIN LATERAL (SELECT SUM(SD.item_qty)/100 AS avgsale_qty
							FROM public.sales SAL
				 				 INNER JOIN public.sale_details SD ON SD.sale_id = SAL.sale_id
							WHERE SD.item_id = RATE.item_id AND SD.unit_id = RATE.unit_id AND SAL.status = true AND SAL.sale_date::date BETWEEN current_date-100 AND current_date
						) SAL ON TRUE*/
	LEFT JOIN LATERAL (SELECT SUM(item_qty - item_del_qty) AS order_qty
					   		FROM public.sales_order_details
					    	WHERE acc_year = 'iacc_year' AND so_completed = false AND so_canceled = false AND item_id = RATE.item_id AND unit_id = RATE.unit_id
					  		GROUP BY item_id) SOD ON TRUE
WHERE
	ITEM.item_status = true AND ITEM.item_comp_id IN (0, icompany_id) AND CASE WHEN 'igroup_type' = 'base group' THEN ITEM.item_group_id = igroup_id ELSE ITEM.item_category = igroup_id END AND
	CASE WHEN idaysG > 0 THEN PUR.stock_age >= idaysG
		 WHEN idaysL > 0 THEN PUR.stock_age <= idaysL
		 ELSE ITEM.item_status = true END
ORDER BY
	PUR.stock_age DESC;$$, $$QtRPT$$, $$print_xml$$, 10, $$Descending$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	2,	$$Text$$,	$$Code$$,	10.00,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	3,	$$Text$$,	$$Item Name$$,	30.57,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	4,	$$Text$$,	$$Pack$$,	11.72,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	5,	$$NumericTS$$,	$$Price$$,	11.15,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	6,	$$NumberTS$$,	$$Stock$$,	16.21,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	7,	$$NumericTS$$,	$$Order$$,	7.59,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	8,	$$NumberTS$$,	$$M.R.P$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	9,	$$Date$$,	$$Date$$,	10.00,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	10,	$$Number$$,	$$Age$$,	4.25,	$$Center$$,	true,	false,	false,	false,	$$#ffeeeeec$$,	NULL,	NULL,	$$None$$,	NULL);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status, column_font) VALUES (	737,	11,	$$NumericTS$$,	$$AVG.Sales$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$,	NULL);
	
