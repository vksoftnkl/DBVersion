INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1545, 540, 8, $$Flag$$, 10, false, false, 8, false, 0, 0);
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (96, $$Auto Adjust - Bill Balance$$, false);	
	
ALTER TABLE public.tmp_sal_hdr_del
    ADD COLUMN bill_delcod integer;
   
--insert menu daily sales report under addl report 
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (186, 183, $$Daily Sales$$, null, true, 2, null, null, null, null);    
   

--add grid 744    
--add grid 745
--add grid 746
--add grid 747
--add grid 748
--add grid 749
--add grid 750
--add grid 751

--add table 572
--add table 573
--add table 574

--add line_colln tables (3)
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (744, $$Hourly Sales Report$$, null, $$SELECT concat(to_char(serial_date::timestamp, 'HH:mi AM'), ' - ', to_char(serial_date::timestamp, 'HH:59 AM')), bills, dbills, guests, voids, salamt, retamt, sales, round(100 * sales / coalesce(NULLIF(sum(sales) OVER (),0),1),0) AS percent
FROM (
	SELECT SERIAL_DATE.serial_date, SUM(SAL.bills) AS bills, SUM(SAL.dbills) AS dbills, COUNT(SAL.*) AS guests, COUNT(VOID.*) AS voids, SUM(SAL.bill_amt) AS salamt, SUM(SR.sr_amount) AS retamt, coalesce(SUM(SAL.bill_amt), 0) - coalesce(SUM(SR.sr_amount),0) AS sales
		FROM generate_series(timestamp '2024-02-10 05:00:00', timestamp '2024-02-10 21:00:00', interval  '1 hour') AS SERIAL_DATE
		 	 LEFT JOIN LATERAL (
			 	SELECT DISTINCT ON (sale_cust_id) sale_cust_id, to_char(sale_date, 'HH') AS sale_date, COUNT(*) filter (WHERE status = true) AS bills,
			 			COUNT(*) filter (WHERE status = false) AS dbills, SUM(bill_amt) filter (WHERE status = true) AS bill_amt
					FROM public.sales
			 		WHERE acc_year = 'iacc_year' AND sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
					GROUP BY sale_cust_id, to_char(sale_date, 'HH')
					ORDER BY sale_cust_id, to_char(sale_date, 'HH')
		 	) SAL ON SAL.sale_date = to_char(SERIAL_DATE.serial_date, 'HH')
		 	LEFT JOIN LATERAL (
				 SELECT to_char(sr_date, 'HH') AS sr_date, COUNT(*) AS sr_bills, SUM(sr_amount) AS sr_amount
					FROM public.sales_return
					WHERE acc_year = 'iacc_year' AND sr_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND status = true
					GROUP BY to_char(sr_date, 'HH')
					ORDER BY to_char(sr_date, 'HH')
		 	) SR ON SR.sr_date = to_char(SERIAL_DATE.serial_date, 'HH')
		 	LEFT JOIN public.tmp_sal_hdr_del VOID ON to_char(VOID.ts_date, 'HH') = to_char(SERIAL_DATE.serial_date, 'HH') AND bill_delcod = 0
		 
		GROUP BY SERIAL_DATE.serial_date
		ORDER BY SERIAL_DATE.serial_date) SAL$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (745, $$Datewise Sales Report$$, null, $$SELECT serial_date, bills, dbills, guests, voids, salamt, retamt, sales, round(100 * sales / coalesce(NULLIF(sum(sales) OVER (),0),1),1) AS percent
FROM (
	SELECT SERIAL_DATE.serial_date::date, SUM(SAL.bills) AS bills, SUM(SAL.dbills) AS dbills, COUNT(SAL.*) AS guests, COUNT(VOID.*) AS voids, SUM(SAL.bill_amt) AS salamt, SUM(SR.sr_amount) AS retamt, coalesce(SUM(SAL.bill_amt), 0) - coalesce(SUM(SR.sr_amount),0) AS sales
		FROM generate_series('ifrom_date', 'ito_date', interval '1 day') AS SERIAL_DATE
		 	 LEFT JOIN LATERAL (
			 	SELECT DISTINCT ON (sale_cust_id) sale_cust_id, sale_date::date, COUNT(*) filter (WHERE status = true) AS bills,
			 			COUNT(*) filter (WHERE status = false) AS dbills, SUM(bill_amt) filter (WHERE status = true) AS bill_amt
					FROM public.sales
			 		WHERE acc_year = 'iacc_year' AND sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
					GROUP BY sale_cust_id, sale_date::date
					ORDER BY sale_cust_id, sale_date::date
		 	) SAL ON SAL.sale_date::date = SERIAL_DATE.serial_date::date
		 	LEFT JOIN LATERAL (
				 SELECT sr_date::date, COUNT(*) AS sr_bills, SUM(sr_amount) AS sr_amount
					FROM public.sales_return
					WHERE acc_year = 'iacc_year' AND sr_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND status = true
					GROUP BY sr_date::date
					ORDER BY sr_date
		 	) SR ON SR.sr_date::date = SERIAL_DATE.serial_date::date
		 	LEFT JOIN public.tmp_sal_hdr_del VOID ON VOID.ts_date::date = SERIAL_DATE.serial_date::date AND bill_delcod = 0
		 
		GROUP BY SERIAL_DATE.serial_date
		ORDER BY SERIAL_DATE.serial_date) SAL;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
		
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (746, $$Month wise Sales Report$$, null, $$SELECT to_char(serial_date::timestamp, 'Month'), bills, dbills, guests, voids, salamt, retamt, sales, round(100 * sales / coalesce(NULLIF(sum(sales) OVER (),0),1),1) AS percent
FROM (
	SELECT SERIAL_DATE.serial_date, SUM(SAL.bills) AS bills, SUM(SAL.dbills) AS dbills, COUNT(SAL.*) AS guests, COUNT(VOID.*) AS voids, SUM(SAL.bill_amt) as salamt, SUM(SR.sr_amount) AS retamt, coalesce(SUM(SAL.bill_amt), 0) - coalesce(SUM(SR.sr_amount),0) AS sales
		FROM generate_series('2023/04/01', '2024/03/31', interval '1 month') AS SERIAL_DATE
		 	 LEFT JOIN LATERAL (
			 	SELECT DISTINCT ON (sale_cust_id) sale_cust_id, to_char(sale_date, 'Month') AS sale_date, COUNT(*) filter (WHERE status = true) AS bills,
			 			COUNT(*) filter (WHERE status = false) AS dbills, SUM(bill_amt) filter (WHERE status = true) AS bill_amt
					FROM public.sales
			 		WHERE acc_year = 'iacc_year' AND sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
					GROUP BY sale_cust_id, to_char(sale_date, 'Month')
					ORDER BY sale_cust_id, to_char(sale_date, 'Month')
		 	) SAL ON SAL.sale_date = to_char(SERIAL_DATE.serial_date, 'Month')
		 	LEFT JOIN LATERAL (
				 SELECT to_char(sr_date, 'Month') AS sr_date, COUNT(*) AS sr_bills, SUM(sr_amount) AS sr_amount
					FROM public.sales_return
					WHERE acc_year = 'iacc_year' AND sr_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND status = true
					GROUP BY to_char(sr_date, 'Month')
					ORDER BY to_char(sr_date, 'Month')
		 	) SR ON SR.sr_date = to_char(SERIAL_DATE.serial_date, 'Month')
		 	LEFT JOIN public.tmp_sal_hdr_del VOID ON to_char(VOID.ts_date, 'Month') = to_char(SERIAL_DATE.serial_date, 'Month') AND bill_delcod = 0
		 
		GROUP BY SERIAL_DATE.serial_date
		ORDER BY SERIAL_DATE.serial_date) SAL$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (747, $$Day wise Sales Report$$, null, $$SELECT to_char(serial_date::timestamp, 'Day'), bills, dbills, guests, voids, salamt, retamt, sales, round(100 * sales / coalesce(NULLIF(sum(sales) OVER (),0),1),1) AS percent
FROM (
	SELECT SERIAL_DATE.serial_date, SUM(SAL.bills) AS bills, SUM(SAL.dbills) AS dbills, COUNT(SAL.*) AS guests, COUNT(VOID.*) AS voids, SUM(SAL.bill_amt) AS salamt, SUM(SR.sr_amount) AS retamt, coalesce(SUM(SAL.bill_amt), 0) - coalesce(SUM(SR.sr_amount),0) AS sales
		FROM generate_series('2024/02/11', '2024/02/17', interval '1 Day') AS SERIAL_DATE
		 	 LEFT JOIN LATERAL (
			 	SELECT DISTINCT ON (sale_cust_id) sale_cust_id, to_char(sale_date, 'Day') AS sale_date, COUNT(*) filter (WHERE status = true) AS bills,
			 			COUNT(*) filter (WHERE status = false) AS dbills, SUM(bill_amt) filter (WHERE status = true) AS bill_amt
					FROM public.sales
			 		WHERE acc_year = 'iacc_year' AND sale_date::date BETWEEN 'ifrom_date' AND 'ito_date'
					GROUP BY sale_cust_id, to_char(sale_date, 'Day')
					ORDER BY sale_cust_id, to_char(sale_date, 'Day')
		 	) SAL ON SAL.sale_date = to_char(SERIAL_DATE.serial_date, 'Day')
		 	LEFT JOIN LATERAL (
				 SELECT to_char(sr_date, 'Day') AS sr_date, COUNT(*) AS sr_bills, SUM(sr_amount) AS sr_amount
					FROM public.sales_return
					WHERE acc_year = 'iacc_year' AND sr_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND status = true
					GROUP BY to_char(sr_date, 'Day')
					ORDER BY to_char(sr_date, 'Day')
		 	) SR ON SR.sr_date = to_char(SERIAL_DATE.serial_date, 'Day')
		 	LEFT JOIN public.tmp_sal_hdr_del VOID ON to_char(VOID.ts_date, 'Day') = to_char(SERIAL_DATE.serial_date, 'Day') AND bill_delcod = 0
		 
		GROUP BY SERIAL_DATE.serial_date
		ORDER BY SERIAL_DATE.serial_date) SAL	$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
		
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (748, $$Line Receipt Customer Selection$$, null, $$SELECT cust_id, cust_ename, cust_eadd2, cust_short
	FROM public.customers
	WHERE status = true AND active_status = true AND
		  CASE WHEN ibeat_id = 0 THEN status = true ELSE area_id = ibeat_id END
	ORDER BY cust_ename;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	


INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (749, $$Line receipt Customer Balance$$, null, $$SELECT
	CUST.cust_id, CASE WHEN iregional_gui THEN CUST.cust_tname ELSE CUST.cust_ename END, CASE WHEN iregional_gui THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END, CUST.cust_phone1, CUST.cust_phone2,
	SUM(INV.balance) filter (where current_date > INV.due_date) AS due_balance,
	COUNT(INV.*) filter (where current_date > INV.due_date AND INV.balance > 0) AS due_bills,
	SUM(INV.balance) AS total_balance, COUNT(INV.*) filter (where INV.balance != 0) AS total_bills,
	max(current_date - INV.bill_date) filter (where INV.balance > 0) AS days
FROM (
	SELECT ACC.origin_voucher, ACC.ledger_code, ACC.bill_date, ACC.due_date,
		   SUM(CASE WHEN ACC.trans_type = 'P' THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance
		FROM public.acc_pendings ACC
			 INNER JOIN public.customers CUST ON CUST.cust_id = ACC.ledger_code
		WHERE ACC.acc_year = 'iacc_year' AND CUST.area_id = iarea_id AND
			  CASE WHEN icompany_id = 0 THEN ACC.company_id > 0 ELSE ACC.company_id = company_id END AND ACC.ledger_code NOT IN (iskip_ledgers)
		GROUP BY ACC.origin_voucher, ACC.ledger_code, ACC.bill_date, ACC.due_date
	)INV
	INNER JOIN public.customers CUST ON CUST.cust_id = INV.ledger_code
GROUP BY
	CUST.cust_id, CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.cust_phone2
ORDER BY
	CUST.cust_ename$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (750, $$Expense List$$, $$Bill Balance  = false$$, $$SELECT
	ACC.ledger_code, ACC.ledger_ename, AG.group_name, ACC.ledger_short
FROM
	public.acc_ledgers ACC
	INNER JOIN public.acc_groups AG ON AG.group_id = ACC.acc_group
WHERE
	ACC.status = true AND ACC.active_status = true AND ACC.bill_balance = false
ORDER BY
	ACC.ledger_ename;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (751, $$Collection Approval$$, null, $$SELECT LC.colln_no, CASE WHEN LC.colln_status = false THEN USR.user_name ELSE '' END,
	   CASE WHEN LC.colln_status = false THEN USR.user_name ELSE '' END,
	   LC.colln_sync_date, LC.colln_amt,
	   (SELECT array_to_string(array_agg(EMP.emp_name), ',') FROM public.employee_master EMP WHERE EMP.emp_id = ANY(LC.colln_emp)) AS salesman,
	   LC.colln_date, LC.colln_count, LC.colln_cash, LC.colln_cheque, LC.colln_bank, LC.colln_exp, (LC.colln_cash - coalesce(LC.colln_exp,0)) AS net_cash, LC.colln_counter, LC.colln_type
	FROM public.line_colln LC
         LEFT JOIN public.users_list USR ON USR.user_id = LC.colln_sync_user
	WHERE CASE WHEN iapproved = false THEN LC.colln_date::date BETWEEN 'ifrom_date' AND 'ito_date' ELSE LC.colln_status = true END
	ORDER BY LC.colln_date;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (752, $$Collection Detail$$, null, $$SELECT CUST.cust_ename, CUST.cust_eadd2, CD.receipt_amount, CD.payment_mode
	FROM public.line_colln_detail CD
		 INNER JOIN public.customers CUST ON CUST.cust_id = CD.customer_id
	WHERE CD.colln_no = icolln_no AND CD.status = true
	ORDER BY CD.cust_rowno;$$, $$QtRPT$$, null, -1, $$Ascending$$, true, null);
	
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	0,	$$Text$$,	$$Time Range$$,	14.30,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	1,	$$NumberTS$$,	$$Bills Count$$,	11.50,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	2,	$$NumberTS$$,	$$Guest Count$$,	9.61,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	3,	$$NumberTS$$,	$$Deleted$$,	10.44,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	4,	$$NumberTS$$,	$$Canceled$$,	7.72,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	5,	$$NumericTS$$,	$$Sales$$,	10.67,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	6,	$$NumericTS$$,	$$Return$$,	12.18,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	7,	$$NumericTS$$,	$$Total Sales$$,	12.94,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	744,	8,	$$NumberTS$$,	$$%$$,	9.30,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	0,	$$Date$$,	$$Date$$,	9.98,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	1,	$$NumberTS$$,	$$Bills Count$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	2,	$$NumberTS$$,	$$Guest Count$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	3,	$$NumberTS$$,	$$Deleted$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	4,	$$NumberTS$$,	$$Canceled$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	5,	$$NumericTS$$,	$$Sales$$,	9.98,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	6,	$$NumericTS$$,	$$Return$$,	9.98,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	7,	$$NumericTS$$,	$$Total Sales$$,	13.09,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	745,	8,	$$NumberTS$$,	$$%$$,	15.66,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	0,	$$Text$$,	$$Month$$,	14.902,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	1,	$$NumberTS$$,	$$Bills Count$$,	9.985,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	2,	$$NumberTS$$,	$$Guest Count$$,	9.985,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	3,	$$NumberTS$$,	$$Del.Bills$$,	9.985,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	4,	$$NumberTS$$,	$$Void.Bills$$,	9.985,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	5,	$$NumericTS$$,	$$Sales$$,	12.330,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	6,	$$NumericTS$$,	$$Return$$,	11.800,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	7,	$$NumericTS$$,	$$Total Sales$$,	10.968,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	746,	8,	$$NumberTS$$,	$$%$$,	8.699,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	0,	$$Text$$,	$$Day$$,	14.30,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	1,	$$NumberTS$$,	$$Bills Count$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	2,	$$NumberTS$$,	$$Guest Count$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	3,	$$NumberTS$$,	$$Deleted$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	4,	$$NumberTS$$,	$$Canceled$$,	9.98,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	5,	$$NumericTS$$,	$$Sales$$,	12.10,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	6,	$$NumericTS$$,	$$Return$$,	9.98,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	7,	$$NumericTS$$,	$$Total Sales$$,	12.03,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	747,	8,	$$NumberTS$$,	$$%$$,	10.29,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	748,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	748,	1,	$$Text$$,	$$Name$$,	64.600,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	748,	2,	$$Text$$,	$$Place$$,	35.400,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	748,	3,	$$Text$$,	$$Code$$,	56.400,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	1,	$$Text$$,	$$Customer$$,	26.87,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	2,	$$Text$$,	$$Place$$,	22.69,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	3,	$$Text$$,	$$Mobile#1$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	4,	$$Text$$,	$$Mobile#2$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	5,	$$NumericTS$$,	$$Due Bal$$,	10.00,	$$Right$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	6,	$$NumberTS$$,	$$Due Bills$$,	10.00,	$$Center$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	7,	$$NumericTS$$,	$$Balance$$,	20.45,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	8,	$$NumberTS$$,	$$Bills$$,	15.37,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	749,	9,	$$NumberTS$$,	$$Days$$,	12.54,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	750,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	750,	1,	$$Text$$,	$$Expense Name$$,	57.22,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	750,	2,	$$Text$$,	$$Group$$,	42.78,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	750,	3,	$$Text$$,	$$Code$$,	59.51,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	1,	$$Text$$,	$$Approved By$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	2,	$$Text$$,	$$Approved By$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	3,	$$DateTime$$,	$$Approved On$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	4,	$$NumericTS$$,	$$Collection$$,	8.33,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	5,	$$Text$$,	$$Salesman$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	6,	$$DateTime$$,	$$Sent Date$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	7,	$$Text$$,	$$Count$$,	5.43,	$$Center$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	8,	$$NumericTS$$,	$$Cash$$,	8.26,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	9,	$$NumericTS$$,	$$Cheque$$,	7.64,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	10,	$$NumericTS$$,	$$Bank$$,	6.96,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	11,	$$NumericTS$$,	$$Expense$$,	6.88,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	12,	$$NumericTS$$,	$$Net Cash$$,	9.94,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	13,	$$Text$$,	$$Counter$$,	8.26,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	751,	14,	$$Text$$,	$$Type$$,	5.43,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	752,	0,	$$Text$$,	$$Customer$$,	31.46,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	752,	1,	$$Text$$,	$$Place$$,	28.57,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	752,	2,	$$NumericTS$$,	$$Amount$$,	17.66,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	752,	3,	$$Text$$,	$$Payment Type$$,	19.42,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
													
													
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (572, $$Line Receipt$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (573, $$Fin Entry Bill Adjustment$$, true);
	
INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (574, $$Line Receipt Expense$$, true);
	
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1546,	572,	0,	$$voucher_no$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1547,	572,	1,	$$cust_id$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1548,	572,	2,	$$opp_lgr$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	3,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1549,	572,	3,	$$Customer$$,	25.82,	$$t$$,	$$t$$,	0,	$$f$$,	6,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1550,	572,	4,	$$Place$$,	21.34,	$$t$$,	$$f$$,	0,	$$f$$,	6,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1551,	572,	5,	$$Balance$$,	18.36,	$$t$$,	$$f$$,	0,	$$f$$,	6,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1552,	572,	6,	$$Receipt$$,	14.78,	$$t$$,	$$t$$,	0,	$$f$$,	8,	3);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1553,	572,	7,	$$Discount$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	8,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1554,	572,	8,	$$PayMode$$,	13.43,	$$t$$,	$$t$$,	0,	$$f$$,	0,	6);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1555,	572,	9,	$$Cheque No$$,	9.96,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1556,	572,	10,	$$Cheque Date$$,	8.99,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1557,	572,	11,	$$Remarks$$,	14.93,	$$f$$,	$$f$$,	0,	$$f$$,	0,	8);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1558,	573,	1,	$$Company ID$$,	4.08,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1559,	573,	2,	$$Comp$$,	6,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1560,	573,	3,	$$VchRef#$$,	7.08,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1561,	573,	4,	$$Bill No$$,	15.36,	$$t$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1562,	573,	5,	$$UserRef#$$,	6,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1563,	573,	6,	$$Bill Date$$,	11.60,	$$t$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1564,	573,	7,	$$Due Date$$,	7.47,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1565,	573,	8,	$$Days$$,	4.32,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1566,	573,	9,	$$Total$$,	6.81,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1567,	573,	10,	$$Paid$$,	4.32,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1568,	573,	11,	$$Cheque Amt$$,	7.17,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1569,	573,	12,	$$Balance$$,	17.71,	$$t$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1570,	573,	13,	$$Adjust$$,	8.31,	$$t$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1571,	573,	14,	$$Receipt$$,	15.05,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1572,	573,	15,	$$Dis$$,	8.46,	$$t$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1573,	573,	16,	$$Total Disc$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1574,	573,	17,	$$Net Balance$$,	16.93,	$$t$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1575,	573,	18,	$$Remarks$$,	8,	$$f$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1576,	573,	19,	$$Bill Profit$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1577,	573,	0,	$$Voucher No$$,	6.52,	$$f$$,	$$f$$,	0,	$$f$$,	14,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1578,	573,	20,	$$Net Profit$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	14);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1579,	574,	0,	$$#$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	1,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1580,	574,	1,	$$Expense Name$$,	37.43,	$$t$$,	$$t$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1581,	574,	2,	$$Amount$$,	26.54,	$$t$$,	$$t$$,	0,	$$f$$,	0,	1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1582,	574,	3,	$$Detail$$,	28.65,	$$t$$,	$$f$$,	0,	$$f$$,	0,	2);



-- Table: public.line_colln

-- DROP TABLE public.line_colln;

CREATE TABLE public.line_colln
(
    colln_no bigserial NOT NULL,
    colln_date timestamp without time zone,
    colln_type character varying COLLATE pg_catalog."default",
    colln_beat integer,
    colln_count integer,
    colln_amt numeric,
    colln_emp integer[],
    colln_exp numeric,
    colln_cash numeric,
    colln_cheque numeric,
    colln_bank numeric,
    colln_user integer,
    colln_counter character varying COLLATE pg_catalog."default",
    colln_status boolean,
    colln_sync_date timestamp without time zone,
    colln_sync_user integer,
    colln_remarks character varying COLLATE pg_catalog."default",
    colln_exp_xml character varying COLLATE pg_catalog."default",
    CONSTRAINT line_colln_pkey PRIMARY KEY (colln_no)
)

TABLESPACE pg_default;

ALTER TABLE public.line_colln
    OWNER to postgres;
-- Index: idx_line_colln_no

-- DROP INDEX public.idx_line_colln_no;

CREATE INDEX idx_line_colln_no
    ON public.line_colln USING btree
    (colln_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
    
-- Table: public.line_colln_denom

-- DROP TABLE public.line_colln_denom;

CREATE TABLE public.line_colln_denom
(
    colln_no bigint NOT NULL,
    denom_name character varying COLLATE pg_catalog."default",
    denom_count numeric,
    denom_amount numeric,
    denom_status boolean,
    CONSTRAINT fkey_line_denom_collnno FOREIGN KEY (colln_no)
        REFERENCES public.line_colln (colln_no) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.line_colln_denom
    OWNER to postgres;
-- Index: idx_line_denom_collnno

-- DROP INDEX public.idx_line_denom_collnno;

CREATE INDEX idx_line_denom_collnno
    ON public.line_colln_denom USING btree
    (colln_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
    
-- Table: public.line_colln_detail

-- DROP TABLE public.line_colln_detail;

CREATE TABLE public.line_colln_detail
(
	colln_det_no bigserial,
    colln_no bigint NOT NULL,
    colln_date timestamp without time zone NOT NULL,
    colln_emp integer[] NOT NULL,
    company_id integer NOT NULL,
    cust_rowno integer NOT NULL,
    customer_id integer NOT NULL,
    opp_ledger integer NOT NULL,
    receipt_amount numeric NOT NULL,
    disc_amount numeric,
    payment_mode character varying COLLATE pg_catalog."default" NOT NULL,
    cheque_no character varying COLLATE pg_catalog."default",
    cheque_date date,
    remarks character varying COLLATE pg_catalog."default",
    bill_detail character varying COLLATE pg_catalog."default",
    vch_detail character varying COLLATE pg_catalog."default",
    status boolean NOT NULL,    
    CONSTRAINT line_colln_detail_collnno FOREIGN KEY (colln_no)
        REFERENCES public.line_colln (colln_no) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.line_colln_detail
    OWNER to postgres;
-- Index: idx_colln_det_no

-- DROP INDEX public.idx_colln_det_no;

CREATE UNIQUE INDEX idx_colln_det_no
    ON public.line_colln_detail USING btree
    (colln_det_no ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_line_colln_detail_collnno

-- DROP INDEX public.idx_line_colln_detail_collnno;

CREATE INDEX idx_line_colln_detail_collnno
    ON public.line_colln_detail USING btree
    (colln_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
    
-- Table: public.line_colln_exp

-- DROP TABLE public.line_colln_exp;

CREATE TABLE public.line_colln_exp
(
    colln_no bigint NOT NULL,
    exp_lgrcod integer NOT NULL,
    exp_amount numeric,
    exp_detail character varying COLLATE pg_catalog."default",
    exp_status boolean,
    CONSTRAINT fkey_line_colln_exp_collnno FOREIGN KEY (colln_no)
        REFERENCES public.line_colln (colln_no) MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
)

TABLESPACE pg_default;

ALTER TABLE public.line_colln_exp
    OWNER to postgres;
-- Index: idx_fkey_line_colln_exp_collnno

-- DROP INDEX public.idx_fkey_line_colln_exp_collnno;

CREATE INDEX idx_fkey_line_colln_exp_collnno
    ON public.line_colln_exp USING btree
    (colln_no ASC NULLS LAST)
    TABLESPACE pg_default;            														

INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2015, $$Line Collection$$, $$Line Collection$$, null, null, $$N$$, null);

ALTER TABLE public.web_receipts
    ADD COLUMN vch_detail character varying COLLATE pg_catalog."default";
    
ALTER TABLE public.web_receipts
    ADD COLUMN colln_no bigint;    
    
ALTER TABLE public.menu_master ALTER COLUMN menu_position TYPE NUMERIC;

INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (187, 5, $$Collection Entry$$, false, false, 12.1, null, null, false, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (188, 5, $$Collection Approval$$, false, false, 12.2, null, null, true, null);	

INSERT INTO public.acc_ledgers(
	ledger_code, company_id, acc_group, ledger_short, ledger_ename, ledger_eadd1, ledger_eadd2, ledger_eadd3, ledger_pincode, ledger_email, ledger_tel, ledger_phone, ledger_phone1, state_code, gst_type, gst_no, pan_no, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, bill_balance, enable_sms, ob_amount, ob_type, status, remarks, aadhar_no, active_status, ledger_entry, tcs_applicable, cheque_name, tds_id, is_godown, state_name, itcoll_type, itcoll_exempted, ecommerce_gstin, whatsapp_no)
	VALUES (100164, 0, 33, $$COLLECTION EXPENSE$$, $$COLLECTION EXPENSE$$, null, null, null, null, null, null, null, null,
			$$33$$, $$UnRegistered$$, null, null, $$COLLECTION EXPENSE$$, null, null, null, false, false, null, null,
			true, null, null, true, true, null, null, null, null, $$Tamil Nadu$$, null, null, null, null);


    
 --update max ts_code from tmp_sal_itm_del	

DROP FUNCTION public.ffinancial_entry;

CREATE OR REPLACE FUNCTION public.ffinancial_entry(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_code integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	ivoucher_date timestamp without time zone DEFAULT NULL::date,
	ivoucher_refno character varying DEFAULT NULL::character varying,
	iuser_refno character varying DEFAULT NULL::character varying,
	ivoucher_amount numeric DEFAULT NULL::numeric,
	iledger_code bigint DEFAULT NULL::bigint,
	iopp_ledger_code bigint DEFAULT NULL::bigint,
	ipayment_mode character varying DEFAULT NULL::character varying,
	ibank_refno character varying DEFAULT NULL::character varying,
	icheque_no character varying DEFAULT NULL::character varying,
	icheque_date date DEFAULT NULL::date,
	iparty_bank character varying DEFAULT NULL::character varying,
	iparty_accno character varying DEFAULT NULL::character varying,
	iparty_bankifsc character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	invoicexml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean,
	isession_id bigint DEFAULT NULL::bigint)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE voucherslno BIGINT;
DECLARE ixml        XML;
DECLARE vouchercrdr CHARACTER VARYING;
DECLARE slno_method CHARACTER VARYING;
DECLARE ibillpen    NUMERIC;
DECLARE temprow     RECORD;

DECLARE var_temprow   RECORD;
DECLARE var_amount    NUMERIC;
DECLARE var_adjamount NUMERIC;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			slno_method := (SELECT conf_value FROM public.configs WHERE conf_id = 61);
		
			 SELECT coalesce(max(voucher_slno), 0)+1 INTO voucherslno
			 	FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code AND
				      CASE WHEN slno_method = 'Daily' THEN voucher_date::date = ivoucher_date::date
					  	   WHEN slno_method = 'Monthly' THEN to_char(voucher_date, 'yyyy/MM') = to_char(ivoucher_date, 'yyyy/MM')
						   WHEN slno_method = 'Yearly' THEN company_id = icompany_id END;
					  
			ivoucher_refno = CONCAT((SELECT CONCAT(prefix_code, '/') FROM public.companys WHERE comp_id = icompany_id AND prefix_code != ''),
									(SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '-', voucherslno);
	
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date, voucher_refno, bill_date,
				bill_refno, user_refno, ledger_code, opp_ledger_code, bill_amount, voucher_status,
				remarks, status, user_id, counter, session_id)
				VALUES (iacc_year, icompany_id, ivoucher_code, voucherslno, ivoucher_date::date,
						ivoucher_refno, ivoucher_date, ivoucher_refno, iuser_refno, iledger_code, iopp_ledger_code,
						ivoucher_amount, true, iremarks, true, iuser_id, icounter, isession_id)
						RETURNING trans_id INTO ivoucher_no;
		ELSE
			DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ivoucher_date, bill_date = ivoucher_date, bill_amount = ivoucher_amount,
					ledger_code = iledger_code, opp_ledger_code = iopp_ledger_code,
					remarks = iremarks, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.acc_voucher_detail(
			acc_year, company_id, voucher_no, voucher_date, voucher_refno, payment_mode, voucher_amount,
			cheque_no, cheque_date, remarks, user_id, status, user_refno, voucher_code,
			session_id, bank_refno, party_bank, party_accno, party_bankifsc)
			VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, ipayment_mode,
					ivoucher_amount, icheque_no, icheque_date, iremarks, iuser_id, true, iuser_refno,
					ivoucher_code, isession_id, ibank_refno, iparty_bank, iparty_accno, iparty_bankifsc);
		
		/*IF (ipayment_mode = 'Cheque')
		THEN
			vouchercrdr := (SELECT voucher_crdr FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code);
			INSERT INTO public.acc_cheque_details(
				acc_year, company_id, voucher_no, voucher_date, voucher_refno, ledger_code, opp_ledger_code,
				cheque_no, cheque_date, cheque_amount, cheque_status, cheque_printed,
				remarks, status, voucher_code)
				VALUES (iacc_year, icompany_id, ivoucher_no, ivoucher_date, ivoucher_refno, iledger_code,
						iopp_ledger_code, icheque_no, icheque_date, ivoucher_amount,
					   	case when vouchercrdr = 'Dr' then 'Issued' else 'Received' end, 'N',
						concat('Cheque No ', icheque_no, case when vouchercrdr = 'Dr' then 'Issued On ' else 'Received on' end, to_char(ivoucher_date, 'dd/MM/yy')),
						true, ivoucher_code);
		END IF;*/
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id, user_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, ivoucher_code, ivoucher_date, ivoucher_refno,
						ivoucher_date, iuser_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, isession_id, iuser_id);
		END LOOP;
		
		IF (iregional = false)
		THEN
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			IF (((xpath('//onacc/text()', ixml))[1]::text)::int = 0)
			THEN
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
					user_refno, trans_type, on_acc_no, paid_flag, cr_dr, origin_voucher,
					ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
					volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno)
					(SELECT
				 		ivoucher_no, acc_year, company_id, ivoucher_code, ivoucher_date, voucher_refno,
				 		user_refno, trans_type, 0, paid_flag, 'Dr', origin_voucher, ledger_code,
					 	((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
				 		bill_date, bill_refno, due_date, bill_amount, ((xpath('//payable/text()', ixml))[1]::text)::numeric,
				 		0, true, iremarks, true, iuser_id, ivoucher_refno
				 		FROM public.acc_pendings
				 		WHERE acc_year = iacc_year AND ledger_code = ((xpath('//ledger_code/text()', ixml))[1]::text)::integer AND origin_voucher = ((xpath('//voucherno/text()', ixml))[1]::text)::bigint AND cr_dr = 'Cr');
			ELSE
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno,
					user_refno, trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher,
					ledger_code, opp_ledger_code, bill_date, bill_refno, due_date, bill_amount, payable,
					volume_disc, is_voucher_entry, remarks, status, user_id, acc_refno)
					VALUES (ivoucher_no, iacc_year, icompany_id, ivoucher_code, ivoucher_date, ivoucher_refno,
							ivoucher_refno, (xpath('//trans_type/text()', ixml))[1]::text, 1, 'P', 'Cr', ipayment_mode, ivoucher_no,
							((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
							((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
							ivoucher_date, ivoucher_refno, ivoucher_date,
							((xpath('//payable/text()', ixml))[1]::text)::numeric,
							((xpath('//payable/text()', ixml))[1]::text)::numeric, 0, true, iremarks,
							CASE WHEN ipayment_mode = 'Cheque' THEN false ELSE true END, iuser_id, ivoucher_refno);
			END IF;
		END LOOP;
		END IF;
		
		FOREACH ixml in array xpath('//CheckList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			IF (iregional = true)
			THEN
				/*var_amount = (SELECT SUM(BAL.balance) FROM (SELECT SUM(CASE WHEN trans_type = 'P' THEN payable ELSE (payable + volume_disc) END) AS balance
																FROM public.acc_pendings
																WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id
																GROUP BY origin_voucher, bill_date
																HAVING SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) < 0) BAL);*/
				var_amount = ((xpath('//chk_amount/text()', ixml))[1]::text)::numeric;
						
				FOR var_temprow IN
					SELECT origin_voucher, SUM(CASE WHEN trans_type = (xpath('//chk_lgrtype/text()', ixml))[1]::text THEN -payable ELSE (payable + volume_disc) END) AS balance
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id
						GROUP BY origin_voucher, bill_date
						HAVING SUM(CASE WHEN trans_type = (xpath('//chk_lgrtype/text()', ixml))[1]::text THEN -payable ELSE (payable + volume_disc) END) != 0
						ORDER BY bill_date, origin_voucher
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
					 		ivoucher_no, acc_year, company_id, 2, ivoucher_date, voucher_refno, user_refno, trans_type, 0, paid_flag,
					 		'Dr', ipayment_mode, origin_voucher, ledger_code, ((xpath('//chk_opp_lgrcode/text()', ixml))[1]::text)::integer, bill_date, bill_refno, due_date,
					 		bill_amount, case when var_adjamount < 0 then var_adjamount else -var_adjamount end, 0, true, (xpath('//chk_remarks/text()', ixml))[1], true, iuser_id, ivoucher_refno
					 		FROM public.acc_pendings
					 		WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND origin_voucher = var_temprow.origin_voucher AND cr_dr = 'Cr');
					EXIT WHEN var_amount = 0;
				END LOOP;
			
				IF (var_amount > 0)
				THEN
					INSERT INTO public.acc_pendings(
						voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
						trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
						bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
						remarks, status, user_id, acc_refno)
						VALUES (ivoucher_no, iacc_year, icompany_id, 2, ivoucher_date, ivoucher_refno, iuser_refno,
								(xpath('//chk_lgrtype/text()', ixml))[1]::text, 1, 'P', 'Cr', ipayment_mode, ivoucher_no,
								((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer, ((xpath('//chk_opp_lgrcode/text()', ixml))[1]::text)::integer,
								ivoucher_date, ivoucher_refno, ivoucher_date, var_amount, var_amount, 0, true,
								(xpath('//chk_remarks/text()', ixml))[1], true, iuser_id, ivoucher_refno);
				END IF;
			END IF;
			
			SELECT SUM(CASE WHEN trans_type = 'R' THEN (-payable -volume_disc) ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ibillpen
				FROM public.acc_pendings
				WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id;
			SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO ivoucher_amount
				FROM public.acc_vouchers
				WHERE acc_year = iacc_year AND ledger_code = ((xpath('//chk_lgrcode/text()', ixml))[1]::text)::integer AND company_id = icompany_id;
			IF (ivoucher_amount != ibillpen) THEN
				RAISE EXCEPTION  'Difference in Ledger Balance(%) vs Bill Balance(%)', ivoucher_amount, ibillpen;
				RETURN;
			END IF;
		END LOOP;
		
		--CREDIT AND DEBIT VERIFICATION
		IF EXISTS (SELECT 1 FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no HAVING SUM(CASE WHEN voucher_crdr = 'Cr' THEN acc_vouchers.amount ELSE -acc_vouchers.amount END) != 0)
		THEN
			SELECT string_agg(CONCAT(LGR.ledger_ename, ' --> ', AV.amount, AV.voucher_crdr), E'\n') INTO iremarks
				FROM public.acc_vouchers AV
	 				 INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
				WHERE AV.voucher_no = ivoucher_no;
	
			RAISE EXCEPTION  '%', iremarks;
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
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 2) --select header
	THEN
		OPEN icursor FOR
		SELECT * FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select transactions
	THEN
		OPEN icursor FOR
		SELECT AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, AV.remarks, AV.amount, BAL.balance,
			   	CASE WHEN AG.group_type = 'Cr' AND AV.voucher_crdr = 'Dr' THEN 'R'
				     WHEN AG.group_type = 'Cr' AND AV.voucher_crdr = 'Cr' THEN 'P'
					 WHEN AG.group_type = 'Dr' AND AV.voucher_crdr = 'Dr' THEN 'R'
					 WHEN AG.group_type = 'Dr' AND AV.voucher_crdr = 'Cr' THEN 'P' END AS ledger_flag
			FROM public.acc_vouchers AV
				 INNER JOIN public.acc_ledgers ALS ON ALS.ledger_code = AV.ledger_code
				 INNER JOIN public.acc_groups AG ON AG.group_id = ALS.acc_group
				 INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				 LEFT JOIN LATERAL (SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
						   				FROM public.acc_vouchers
								  		WHERE acc_year = iacc_year AND ledger_code = AV.ledger_code AND company_id = AV.company_id AND bill_date < AV.voucher_date) BAL ON TRUE
				WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no AND AV.voucher_crdr = AVT.voucher_crdr
				ORDER BY AV.tra_no;
		RETURN NEXT icursor;
	
		
	ELSIF (iflag = 4)	--select bill adjustments
	THEN
		OPEN icursor FOR
		SELECT ledger_code, origin_voucher, payable, volume_disc, on_acc_no
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--account detail
	THEN
		OPEN icursor FOR
		SELECT ALS.ledger_tname, ALS.ledger_ename, ALS.bill_balance, BAL.balance,
			   CASE WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Dr' THEN 'R'
				    WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Cr' THEN 'P'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Dr' THEN 'R'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Cr' THEN 'P' END AS ledger_flag
			FROM public.acc_ledgers ALS
				 INNER JOIN public.acc_groups AG ON AG.group_id = ALS.acc_group
				 LEFT JOIN LATERAL (SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
								   		FROM public.acc_vouchers
								  		WHERE acc_year = iacc_year AND ledger_code = iledger_code AND company_id = icompany_id AND bill_date <= ivoucher_date) BAL ON TRUE
			WHERE ALS.ledger_code = iledger_code;
		RETURN NEXT icursor;
		
	ELSIF(iflag = 6)	--balance detail
	THEN
		OPEN icursor FOR
		SELECT
			INV.company_id, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			(current_date - INV.bill_date) AS days, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance, INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc)  ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = ivoucher_refno THEN -(ACC.payable + ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,
					SUM(-ACC.volume_disc) AS total_disc
				FROM public.acc_pendings ACC
				WHERE ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code AND ACC.voucher_no != ivoucher_no AND
					  CASE WHEN iregional = false THEN ACC.company_id = icompany_id ELSE ACC.company_id > 0 END --ACC.company_id = icompany_id
				GROUP BY ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date, ACC.due_date, ACC.bill_amount, ACC.origin_voucher
				) AS INV
			WHERE
				INV.balance != 0 OR INV.cheque_amount != 0
			ORDER BY
				INV.bill_date, INV.origin_voucher;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 7)	--voucher detail
	THEN
		OPEN icursor FOR
		SELECT voucher_id, voucher_desc, voucher_crdr, (select conf_value from public.configs where conf_id = 96) as auto_adjust
			FROM public.acc_voucher_types WHERE voucher_id = icompany_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--select oppsite ledger transaction
	THEN
		OPEN icursor FOR
		SELECT
			AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, SUM(AV.amount) AS amount,
			OPN.balance
			FROM
				public.acc_vouchers AV
				INNER JOIN public.acc_ledgers ALS ON ALS.ledger_code = AV.ledger_code
				INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				LEFT JOIN LATERAL (
					SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN amount ELSE -amount END) AS balance
						FROM public.acc_vouchers
						WHERE acc_year = iacc_year AND ledger_code = AV.ledger_code AND company_id = AV.company_id AND bill_date < AV.voucher_date::date
				) OPN ON true
			WHERE
				AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no AND AV.voucher_crdr != AVT.voucher_crdr
			GROUP BY
				AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, OPN.balance;		
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--delete
	THEN
		DELETE FROM public.acc_cheque_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--ledger group type
	THEN
		OPEN icursor FOR
		SELECT CASE WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Dr' THEN 'R'
				    WHEN AG.group_type = 'Cr' AND ivoucher_refno = 'Cr' THEN 'P'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Dr' THEN 'R'
					WHEN AG.group_type = 'Dr' AND ivoucher_refno = 'Cr' THEN 'P' END AS group_type
			FROM public.acc_ledgers ACC
				 INNER JOIN public.acc_groups AG ON AG.group_id = ACC.acc_group
			WHERE ACC.ledger_code = icompany_id;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


--fthird_party_bills
DROP FUNCTION public.fthird_party_bills;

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
    VOLATILE 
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
		--swathi agency
		/*SELECT DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, DSR.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, '' AS second_id, '' AS second_name, '' AS second_add1, '' AS second_add2, '' AS sman_id, '' AS sman_name
		 	FROM public.customers CUST
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN LATERAL (
					 SELECT sale_cust_id, sale_date, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
			WHERE CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END --AND
				  --CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;*/
			
		SELECT DSR.voucher_no, DSR.bill_refno, DSR.bill_amt, DSR.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
			   CUST.cust_eadd2, SECCUST.cust_id AS second_id, SECCUST.cust_ename AS second_name,
			   SECCUST.cust_eadd1 AS second_add1, SECCUST.cust_eadd2 AS second_add2, '' AS sman_id, '' AS sman_name
		 	FROM public.sales SAL
		    	 INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
				 INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				 LEFT JOIN LATERAL (
					 SELECT sale_cust_id, sale_date, voucher_no, bill_refno, bill_amt, session_id
					 	FROM public.sales
					 	WHERE acc_year = iacc_year AND company_id = icompany_id AND status = true AND sale_date::date = ito_date AND order_type = 'Third Party'
				 ) DSR ON DSR.sale_cust_id = CUST.cust_id
				 LEFT JOIN public.customers SECCUST ON SECCUST.cust_id = DSR.session_id
			WHERE SAL.acc_year = iacc_year AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
				  CASE WHEN icity_id != '0' THEN AREA.city_id = ANY(string_to_array(icity_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN iarea_id != '0' THEN CUST.area_id = ANY(string_to_array(iarea_id, ',')::int[]) ELSE CUST.status = true END AND
				  CASE WHEN icustomer_id != 0 THEN CUST.cust_id = icustomer_id ELSE CUST.status = true END AND
				  CASE WHEN isalesman_id != '0' THEN SAL.salesman_id && string_to_array(isalesman_id, ',')::int[] ELSE CUST.status = true END
		 	GROUP BY DSR.voucher_no, DSR.bill_refno, DSR.sale_date, DSR.bill_amt, CUST.cust_id, CUST.cust_ename,
					 CUST.cust_eadd1, CUST.cust_eadd2, AREA.area_sort, CUST.sort_order,
					 SECCUST.cust_id, SECCUST.cust_ename, SECCUST.cust_eadd1, SECCUST.cust_eadd2
			ORDER BY AREA.area_sort, CUST.sort_order, DSR.voucher_no;
			
		--NEIVELI ITC
		/*SELECT SAL.voucher_no, SAL.bill_refno, SAL.bill_amt, SAL.sale_date, CUST.cust_id, CUST.cust_ename, CUST.cust_eadd1,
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
			ORDER BY SAL.voucher_no;*/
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
			 tcs_amt, salesman_id, session_id, gst_type, state_code)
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
				   ((xpath('//session_id/text()', ixml))[1]::text)::integer, 'UnRegistered', '33');
						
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



--fbillwise_adjust
DROP FUNCTION public.fbillwise_adjust;

CREATE OR REPLACE FUNCTION public.fbillwise_adjust(
	iflag integer,
	iacc_year character DEFAULT NULL::bpchar,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iledger_code integer DEFAULT NULL::integer,
	ivoucher_code integer DEFAULT NULL::integer,
	iuser_id integer DEFAULT NULL::integer,
	iamount numeric DEFAULT NULL::numeric,
	invoicexml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor   refcursor DEFAULT 'cursor';
DECLARE ixml   	  XML;
DECLARE tmprecord RECORD;
DECLARE ftraflag  CHARACTER(1);

BEGIN
	IF (iflag = 1)  --balance
	THEN
		SELECT CASE WHEN ivoucher_code = 1 THEN 'R' ELSE 'P' END INTO ftraflag;
		OPEN icursor FOR
		SELECT
			COMP.comp_short, INV.company_id, INV.voucher_refno, INV.bill_refno, INV.user_refno, INV.bill_date, INV.due_date,
			current_date - INV.bill_date AS days, INV.bill_amount, INV.origin_voucher, INV.paid, INV.balance,
			INV.cheque_amount, INV.total_disc
			FROM (
				SELECT
					ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
					ACC.due_date, ACC.bill_amount, ACC.origin_voucher,
					SUM(CASE WHEN ACC.status = true AND ACC.cr_dr = 'Dr' THEN -(ACC.payable + ACC.volume_disc) ELSE 0 END) AS paid,
					SUM(CASE WHEN ACC.trans_type = ftraflag THEN -ACC.payable ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,
					SUM(-ACC.volume_disc) AS total_disc
					FROM
						acc_pendings ACC
					WHERE
						ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code AND CASE WHEN icompany_id > 0 THEN ACC.company_id = icompany_id ELSE ACC.company_id > 0 END
					GROUP BY
						ACC.company_id, ACC.voucher_refno, ACC.bill_refno, ACC.user_refno, ACC.bill_date,
						ACC.due_date, ACC.bill_amount, ACC.origin_voucher
				) AS INV
				INNER JOIN public.companys COMP ON COMP.comp_id = INV.company_id
			WHERE
				INV.balance > 0
			ORDER BY
				INV.bill_date, INV.origin_voucher;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)  --insert
	THEN
		SELECT CASE WHEN ivoucher_code = 1 THEN 'P' ELSE 'R' END INTO ftraflag;		
		
		/*Adjust Advance Bill*/
		INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				
				(SELECT
				 	voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, 'Dr', pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, -iamount, 0, false, --is_voucher_entry,
					remarks, status, user_id, acc_refno
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = iledger_code AND voucher_no = ivoucher_no AND cr_dr = 'Cr');					
		SELECT
			opp_ledger_code, voucher_date, pay_mode, remarks, acc_refno INTO tmprecord
			FROM public.acc_pendings
			WHERE acc_year = iacc_year AND ledger_code = iledger_code AND voucher_no = ivoucher_no AND cr_dr = 'Cr';
			
		/*Adjust Invoice Bills*/
		FOREACH ixml in array xpath('//InvoiceList', XMLPARSE(CONTENT invoicexml))
		LOOP
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, ((xpath('//company_id/text()', ixml))[1]::text)::integer,
					    ivoucher_code, tmprecord.voucher_date, (xpath('//voucher_refno/text()', ixml))[1],
					    CASE WHEN (xpath('//user_refno/text()', ixml))[1] is null THEN '' ELSE (xpath('//user_refno/text()', ixml))[1] END,
						ftraflag, 0, 'P', 'Dr', tmprecord.pay_mode,
					    ((xpath('//origin_voucher/text()', ixml))[1]::text)::bigint,
					    iledger_code, tmprecord.opp_ledger_code, ((xpath('//bill_date/text()', ixml))[1]::text)::date,
					    (xpath('//bill_refno/text()', ixml))[1], ((xpath('//due_date/text()', ixml))[1]::text)::date,
					    ((xpath('//bill_amount/text()', ixml))[1]::text)::numeric, ((xpath('//payable/text()', ixml))[1]::text)::numeric,
					    0, false, tmprecord.remarks, true,
					    iuser_id, tmprecord.acc_refno);
		END LOOP;
		
		FOR tmprecord IN
			select bill_refno, origin_voucher, bill_amount, sum(payable) as payable
				from public.acc_pendings
				where acc_year = iacc_year and origin_voucher in (select origin_voucher from public.acc_pendings where acc_year = iacc_year and voucher_no = ivoucher_no)
				group by bill_refno, origin_voucher, bill_amount
		LOOP
			IF (tmprecord.payable < 0) THEN
				RAISE EXCEPTION  'Mismatched Amount in Bill No: % Adj Amount:%', tmprecord.bill_refno, tmprecord.payable;
				RETURN;
			END IF;
		END LOOP;		
		
	OPEN icursor FOR
	SELECT 1;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 3)
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND voucher_code NOT IN (5, 3) AND cr_dr = 'Cr';
		--SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND cr_dr = 'Cr';
		RETURN NEXT icursor;

	END IF;
END;
$BODY$;


--fchange_selling
DROP FUNCTION public.fchange_selling;

CREATE OR REPLACE FUNCTION public.fchange_selling(
	iflag integer,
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
DECLARE icost_price NUMERIC;
DECLARE tempXML     XML;
DECLARE originalrec JSON;
DECLARE item_serial BIGINT;
DECLARE item_name   CHARACTER VARYING;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_id, ITEM.batch_config, RATE.profit_type, RATE.roundoff, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			   ITEM.item_tname, ITEM.item_ename, RATE.cost_price, RATE.sales_profita, RATE.sales_profitb, RATE.sales_profitc,
			   RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.min_price, RATE.max_price, RATE.unit_id, UNIT.unit_desc,
			   STK.stock AS curr_stock, EAN.ean_code AS barcode, RATE.child_conversion
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iunit_id != 0 THEN RATE.unit_id = iunit_id ELSE ITEM.item_status = true END)
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				LEFT JOIN LATERAL (
					SELECT unit_id, SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = iuser_id AND item_id = ITEM.item_id
						GROUP BY unit_id
				) AS STK ON STK.unit_id = RATE.unit_id
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes WHERE item_id = iitem_id LIMIT 1
				) EAN ON true
			WHERE
				ITEM.item_id = iitem_id
			ORDER BY
				ITEM.item_id, RATE.unit_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit, ITEM.item_status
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
			PD.sales_pricec, PD.min_price, PD.max_price, RATE.profit_type, RATE.roundoff, ITEM.item_ename, ITEM.item_tname,
			RATE.cost_price AS old_cost, RATE.unit_slno, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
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
			RATE.max_price, RATE.child_conversion, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, RATE.cost_price AS old_cost,
			CASE
				WHEN ipricexml::integer < RATE.unit_slno THEN CAST((ieancode::numeric / CTE.factor) AS DECIMAL(15,2))
				WHEN ipricexml::integer > RATE.unit_slno THEN CAST((ieancode::numeric * CTE.factor) AS DECIMAL(15,2))
			END AS cost_price
			FROM
				public.item_unit_rates RATE
				INNER JOIN public.item_master ITEM ON ITEM.item_id = RATE.item_id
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
			ITEM.item_tname, ITEM.item_ename, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PRODUCT.item_id, PRODUCT.unit_id, UNIT.unit_desc, ITEM.batch_config, RATE.profit_type,
			RATE.roundoff, RATE.sales_pricea, PUR.sales_profita, RATE.sales_priceb, PUR.sales_profitb, RATE.sales_pricec, PUR.sales_profitc,
			RATE.min_price, RATE.cost_price AS old_cost,
			((PUR.max_price * BOM.bom_qty) / PRODUCT.output_qty)::DECIMAL(15,2) AS max_price,
			((SUM(RAWUNIT.cost_price * RAW.bom_qty) / PRODUCT.output_qty) + PRODUCT.packing_cost + PRODUCT.other_charge)::DECIMAL(15,2) AS cost_price
		FROM
			public.purchase_details PUR
			INNER JOIN public.item_product_boms BOM ON BOM.bom_item_id = PUR.item_id AND BOM.bom_unit_id = PUR.unit_id
			INNER JOIN public.item_products PRODUCT ON PRODUCT.product_id = BOM.product_id
			INNER JOIN public.item_master ITEM ON ITEM.item_id = PRODUCT.item_id
			INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
			INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PRODUCT.item_id AND RATE.unit_id = PRODUCT.unit_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = PRODUCT.unit_id
			 
			INNER JOIN public.item_product_boms RAW ON RAW.product_id = BOM.product_id
			INNER JOIN public.item_unit_rates RAWUNIT ON RAWUNIT.item_id = RAW.bom_item_id AND RAWUNIT.unit_id = RAW.bom_unit_id AND RAW.product_id = BOM.product_id
		WHERE
			PRODUCT.is_active = true AND PUR.acc_year = iacc_year AND PUR.voucher_no = iitem_id AND PUR.status = true
		GROUP BY
			PRODUCT.item_id, PRODUCT.unit_id, ITEM.item_ename, ITEM.item_tname, UNIT.unit_desc, PRODUCT.output_qty,
			BOM.bom_item_id, BOM.bom_qty, PRODUCT.packing_cost, PRODUCT.other_charge,
			RATE.sales_pricea, PUR.sales_profita, RATE.sales_priceb, PUR.sales_profitb, RATE.sales_pricec, PUR.sales_profitc,
			RATE.min_price, RATE.max_price, RATE.profit_type, RATE.roundoff, RATE.cost_price,
			PRODUCT.product_id, PUR.max_price,  ITEM.batch_config, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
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
				  CASE WHEN iregional THEN ITEM.price_list = true ELSE ITEM.item_status = true END AND
				  CASE WHEN ipricexml::integer = 1 THEN RATE.unit_slno = 0 ELSE ITEM.item_status = true END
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
		
	ELSIF (iflag = 10)	--update bulk price level price
	THEN
		FOREACH tempXML in array xpath('//ItemList', XMLPARSE(CONTENT ipricexml))
		LOOP
			WITH RECURSIVE CTE AS (
				SELECT  t1.item_id, t2.unit_id AS unit_to,
       					CAST(t2.child_conversion AS DECIMAL(15, 2)) AS factor,
            			t1.child_conversion AS nextlevelfactor, t1.unit_slno
    				FROM public.item_unit_rates t1
						 INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno - 1 = t1.unit_slno
 					WHERE t1.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer

    			UNION ALL
				
    			SELECT  t1.item_id, t1.unit_to AS unit_to,
            			CAST(t1.Factor * t1.nextlevelfactor AS DECIMAL(15, 2)) AS factor,
            			t2.child_conversion as nextlevelfactor, t2.unit_slno
    				FROM CTE t1
            			 INNER JOIN public.item_unit_rates t2 ON t2.item_id = t1.item_id AND t2.unit_slno = t1.unit_slno - 1
 					WHERE t2.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer
			)
			
			UPDATE public.item_unit_rates SET cost_price = (((xpath('//cost_price/text()', tempXML))[1]::text)::numeric/factor)::DECIMAL(15,2)
				FROM CTE
				WHERE CTE.unit_slno = 0 AND item_unit_rates.item_id = CTE.item_id AND item_unit_rates.unit_id = CTE.unit_to;
				
			UPDATE public.item_unit_rates SET cost_price = ((xpath('//cost_price/text()', tempXML))[1]::text)::numeric
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', tempXML))[1]::text)::integer;
		
			UPDATE public.item_unit_rates
				SET sales_pricea = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profita)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profita) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_pricea END,
					sales_priceb = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitb)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitb) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_priceb END,
					sales_pricec = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitc)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitc) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_pricec END,
					sales_priced = CASE WHEN profit_type = 'By %' THEN (ceil((cost_price + ((cost_price * sales_profitd)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN profit_type = 'By Rs' THEN (ceil((cost_price + sales_profitd) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_priced END
				WHERE item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer;
				
			UPDATE public.master_qtywise_rates
				SET sales_price = CASE WHEN IUR.profit_type = 'By %' THEN (ceil((IUR.cost_price + ((IUR.cost_price * profit_rate)/100)) / roundoff) * roundoff)::decimal(15,2)
									    WHEN IUR.profit_type = 'By Rs' THEN (ceil((IUR.cost_price + profit_rate) / roundoff) * roundoff)::decimal(15,2)
										ELSE sales_price END
				FROM public.item_unit_rates IUR
				WHERE master_qtywise_rates.item_id = ((xpath('//item_id/text()', tempXML))[1]::text)::integer AND IUR.item_id = master_qtywise_rates.item_id AND IUR.unit_id = master_qtywise_rates.unit_id;
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--fgstr report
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
				SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.gst_type = 'Regular';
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
		SELECT json_strip_nulls(json_build_object('gstin', igstn_no, 'fp', to_char(ifrom_date,'MMyyyy'), 'version', 'GST3.1.7', 'hash', 'hash',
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
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type = 'Regular' AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true					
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
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type != 'Regular' AND COMP.state_code != SR.state_code AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true),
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
			'hsn', (
				SELECT json_build_object('data', json_agg(DAT.param))
					FROM (
						SELECT json_build_object('num', row_number() over(), 'hsn_sc', SD.item_com_code, 'uqc', split_part(SD.unit_code,'-',1), 'qty', SUM(SD.item_qty)::DECIMAL(15,2), 'rt', SD.item_tax_perc, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'iamt', SUM(SD.igst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)) AS param
							FROM (
								SELECT SD.voucher_no, SD.item_slno, ITEM.item_com_code, SUM(CASE WHEN ITEM.service_item = true THEN 0 ELSE SD.item_qty END)::DECIMAL(15,2) AS item_qty, SD.item_tax_perc,
							   		   SD.net_amount, SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, CASE WHEN ITEM.service_item = true THEN 'NA-NA' ELSE UNIT.unit_code END AS unit_code
									FROM public.sale_details SD
							 			INNER JOIN public.sales SAL ON SAL.voucher_no = SD.voucher_no
										INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
							 			INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date --AND SD.item_tax_perc > 0
									GROUP BY SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount, SD.item_gross_amt, SD.igst_amt,  SD.cgst_amt, SD.sgst_amt, SD.cess_amt, SD.item_tax_perc, UNIT.unit_code, ITEM.service_item) SD
						GROUP BY SD.item_com_code, SD.item_tax_perc, SD.unit_code
						ORDER BY SD.item_com_code) DAT)));
		RETURN icursor;
		
	ELSIF (iflag = 9)	--select gstno
	THEN
		OPEN icursor FOR
		SELECT comp_name, comp_gst_no FROM companys WHERE comp_id = icompany_id;
		RETURN icursor;
		
	END IF;
END;
$BODY$;


--ftmp_sal_itm_del
DROP FUNCTION public.ftmp_sal_del;

CREATE OR REPLACE FUNCTION public.ftmp_sal_del(
	iflag integer,
	ibill_custnam character varying DEFAULT NULL::character varying,
	ibill_refno character varying DEFAULT NULL::character varying,
	ibill_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ibill_type character varying DEFAULT NULL::character varying,
	ibill_usrcod bigint DEFAULT NULL::bigint,
	ibill_cntrcod character varying DEFAULT NULL::character varying,
	ibill_value numeric DEFAULT NULL::numeric,
	ibill_shiftcod bigint DEFAULT NULL::bigint,
	iitem_del_code integer DEFAULT NULL::integer,
	idata_xml character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml    XML;
DECLARE its_cod BIGINT;

BEGIN
	IF (iflag = 1) --insert OR update
	THEN
		INSERT INTO public.tmp_sal_hdr_del(
			ts_date, bill_custnam, bill_refno, bill_date, bill_type, bill_usrcod, bill_cntrcod,
			bill_value, bill_shiftcod, bill_delcod)
			VALUES (NOW(), ibill_custnam, ibill_refno, ibill_date, ibill_type, ibill_usrcod, ibill_cntrcod,
					ibill_value, ibill_shiftcod, iitem_del_code) RETURNING ts_code INTO its_cod;
					
		--SELECT COALESCE(max(ts_code),0)+1 INTO its_cod FROM public.tmp_sal_itm_del;
		
			
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idata_xml))
		LOOP
			INSERT INTO public.tmp_sal_itm_del(
				ts_code, ts_date, bill_custnam, bill_refno, bill_date, bill_type, bill_usrcod, bill_cntrcod,
				bill_shiftcod, item_del_code, item_slno, item_id, item_barcode, item_stk, item_qty,
				item_rate, item_mrp, item_total)
				VALUES (its_cod, NOW(), ibill_custnam, ibill_refno, ibill_date, ibill_type, ibill_usrcod,ibill_cntrcod,
						ibill_shiftcod, iitem_del_code,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	(xpath('//item_barcode/text()', ixml))[1]::text,
					   	((xpath('//item_stk/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_qty/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_rate/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_mrp/text()', ixml))[1]::text)::numeric,
					   	((xpath('//item_total/text()', ixml))[1]::text)::numeric);
		END LOOP;			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;


--fbillwise receipt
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
		SELECT RCT.*, (SELECT array_to_string(array_agg(emp_name), ',') FROM public.employee_master WHERE emp_id = ANY(RCT.colln_emp)) AS salesman_name	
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
		UPDATE web_order_detail SET canceled = true WHERE order_id = iorder_id;
		UPDATE web_orders SET canceled = true WHERE order_id = iorder_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--pending orders
	THEN
		OPEN icursor FOR
		SELECT
			WO.order_id, WO.order_date, WO.remarks, WO.received_date,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			(SELECT CASE WHEN WO.salesman_id is null THEN '' ELSE array_to_string(array_agg(emp_name), ',') END FROM employee_master WHERE emp_id = ANY(WO.salesman_id) ) AS salesman_name
			FROM
				web_orders WO
			     INNER JOIN customers CUST ON CUST.cust_id = WO.customer_id
			WHERE
				WO.status = true AND WO.completed = false AND WO.canceled = false AND WO.order_type != 'Checkin'
			ORDER BY
				WO.order_id;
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
					WHERE WO.order_id = ANY(string_to_array(idevice_id, ',')::int[]) AND ITEM.item_comp_id > 0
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


--fline receipt
--DROP FUNCTION public.fline_receipt;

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
		SELECT 1;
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
								
	END IF;
END;
$BODY$;


--fmenu master
DROP FUNCTION public.fmenumaster;

CREATE OR REPLACE FUNCTION public.fmenumaster(
	iflag integer DEFAULT NULL::integer,
	iuserid integer DEFAULT NULL::integer,
	imenu_id integer DEFAULT NULL::integer,
	imenu_group integer DEFAULT NULL::integer,
	imenu_name character varying DEFAULT NULL::character varying,
	igrid_id integer DEFAULT NULL::integer,
	imodulexml character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml     XML;

BEGIN
	IF (iflag = 1) --Select
	THEN		
		OPEN icursor FOR 
		SELECT MO.menu_id AS module_id, MO.menu_name AS module_name, MO.menu_visibility AS module_visibility, MO.add_seperator AS module_sep, MO.menu_position AS module_position,
				ME.menu_id, ME.menu_name, ME.menu_visibility, ME.add_seperator AS menu_sep, ME.menu_position,
				SME.menu_id AS submenu_id, SME.menu_name AS submenu_name, SME.menu_visibility AS submenu_visibility, SME.add_seperator AS submenu_sep, SME.menu_position AS submenu_position
			FROM menu_master MO
				LEFT JOIN menu_master ME ON ME.menu_group = MO.menu_id
				LEFT JOIN menu_master SME ON SME.menu_group = ME.menu_id
			WHERE MO.menu_group = 0
			ORDER BY MO.menu_position, MO.menu_name, ME.menu_position, ME.menu_name, SME.menu_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2)	--Update
	THEN
		FOREACH ixml in array xpath('//Detail', XMLPARSE(CONTENT imodulexml))
		LOOP
			UPDATE menu_master
				SET menu_visibility = ((xpath('//menu_visibility/text()', ixml))[1]::text)::boolean,
					menu_position   = ((xpath('//menu_position/text()', ixml))[1]::text)::numeric,
					add_seperator   = ((xpath('//add_seperator/text()', ixml))[1]::text)::boolean
				WHERE
					menu_id         = ((xpath('//menu_id/text()', ixml))[1]::text)::integer;		
		END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--Insert / Update Menu
	THEN
		IF NOT EXISTS(SELECT 1 FROM menu_master WHERE menu_id = imenu_id)
		THEN
			INSERT INTO menu_master(
				menu_group, menu_name, menu_visibility, dialog_name, add_seperator, grid_id)
				VALUES (imenu_group, imenu_name, true, 'myreport.h', false, igrid_id);
		ELSE
			UPDATE menu_master
				SET menu_group = imenu_group,
					menu_name  = imenu_name,
					grid_id    = igrid_id
				WHERE
					menu_id    = imenu_id;
		END IF;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--Select menu details
	THEN
		OPEN icursor FOR
		SELECT
			MM.*, MG.menu_name AS group_name, GRID.grid_name
			FROM
				menu_master MM
				INNER JOIN menu_master MG ON MG.menu_id = MM.menu_group
				LEFT JOIN grid_details GRID ON GRID.grid_id = MM.grid_id
			WHERE
				MM.menu_id = imenu_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


--fasles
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id, user_id
				INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id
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
				SET completed = CASE WHEN closeorder = true THEN true ELSE (SELECT CASE WHEN count(*) > 0 THEN true ELSE false END FROM web_order_detail WHERE completed = true AND order_id = web_orders.order_id) END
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
		SELECT
			SD.batch_no, SD.serial_no, SD.batch_date, SD.expiry_date, GDN.godown_name, SD.godown_id,
			SD.unit_id, UNIT.unit_desc, SUM(SD.item_qty) AS item_qty, SD.item_slno,
			'' AS stock_id, SUM(SD.curr_stock+SD.item_qty) AS stock
		FROM
			public.sale_details SD
			INNER JOIN public.godowns GDN ON GDN.godown_id = SD.godown_id
			INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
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
		UPDATE public.stocks
			SET stock = (stock - SAL.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year=iacc_year AND voucher_no=ivoucher_no GROUP BY stock_id) SAL
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
		SELECT order_type INTO tempstring FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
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

