INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (181, 137, $$Day Book Detail$$, null, true, 7, null, null, false, null);


ALTER TABLE public.stocks
    ADD COLUMN stock_recd numeric DEFAULT 0;

UPDATE public.grid_details SET grid_sql = $$SELECT
	bill_voucher_no, bill_date, bill_item_qty, bill_item_rate, bill_item_disc_perc
FROM
	public.sale_bill_items
WHERE
	bill_comp_id = icomp_id AND bill_cust_id = isale_cust_id AND bill_item_id = iitem_id AND bill_unit_id = iunit_id
ORDER BY
	bill_date DESC
LIMIT 10;$$
WHERE grid_id = 607;

delete from public.grid_columns where grid_id = 607;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	607,	0,	$$Text$$,	$$Voucher No$$,	21.52,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	607,	1,	$$Date$$,	$$Date$$,	31.250,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	607,	2,	$$Number$$,	$$Qty$$,	20.486,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	607,	3,	$$NumericTS$$,	$$Rate$$,	25.347,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	607,	4,	$$NumericTS$$,	$$Dis %$$,	18.750,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


update public.stocks set stock = stock::decimal(15,3);

CREATE TABLE public.sale_bill_items
(
    bill_seq_id bigserial NOT NULL,
    bill_seq_date timestamp without time zone NOT NULL,
    bill_voucher_no bigint NOT NULL,
    bill_refno character varying COLLATE pg_catalog."default" NOT NULL,
    bill_date timestamp without time zone NOT NULL,
    bill_cust_id integer NOT NULL,
    bill_item_id integer NOT NULL,
    bill_unit_id integer NOT NULL,
    bill_item_qty numeric NOT NULL,
    bill_item_rate numeric,
    bill_item_disc_perc numeric,
    bill_item_disc_amt numeric,
    bill_sold_rate numeric,
    bill_item_mrp numeric,
    bill_item_cost numeric,
    bill_comp_id integer
)

TABLESPACE pg_default;

ALTER TABLE public.sale_bill_items
    OWNER to postgres;
-- Index: idx_cust_item_unit

-- DROP INDEX public.idx_cust_item_unit;

CREATE INDEX idx_cust_item_unit
    ON public.sale_bill_items USING btree
    (bill_cust_id ASC NULLS LAST, bill_item_id ASC NULLS LAST, bill_unit_id ASC NULLS LAST)
    TABLESPACE pg_default;
-- Index: idx_voucher_no

-- DROP INDEX public.idx_voucher_no;

CREATE INDEX idx_voucher_no
    ON public.sale_bill_items USING btree
    (bill_voucher_no ASC NULLS LAST)
    TABLESPACE pg_default;
    
/*INSERT INTO public.sale_bill_items(
	bill_seq_date, bill_voucher_no, bill_refno, bill_date, bill_cust_id, bill_item_id, bill_unit_id, bill_item_qty,
	bill_item_rate, bill_item_disc_perc, bill_item_disc_amt, bill_sold_rate, bill_item_mrp, bill_item_cost, bill_comp_id)
	(SELECT
		NOW(), sal.voucher_no, sal.bill_refno, sal.sale_date, sal.sale_cust_id, sd.item_id, sd.unit_id, sum(sd.item_qty),
		sd.item_rate, sd.item_disc_perc, sd.item_discount, sd.sold_price, sd.max_price, AVG(sd.cost_price), sal.company_id
	FROM public.sale_details sd
	 	 inner join public.sales sal on sal.voucher_no = sd.voucher_no
	 WHERE sal.status = true
	 GROUP BY sal.voucher_no, sal.bill_refno, sal.sale_date, sal.sale_cust_id, sd.item_id, sd.unit_id,
		sd.item_rate, sd.item_disc_perc, sd.item_discount, sd.sold_price, sd.max_price, sal.company_id
	);    */

update public.customers set billed_date = (select max(sale_date) from public.sales where sale_cust_id = customers.cust_id and status = true);


ALTER TABLE public.purchase_return_details
    ADD COLUMN pur_price_wot numeric;

INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (341, 550, $$tVLastRates$$, 5, false, $$Last Sold Rate Table$$, null);
	
ALTER TABLE public.units ALTER COLUMN unit_code TYPE CHARACTER VARYING;


INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (736, $$Customer Billed Items$$, null, $$SELECT
	SD.voucher_no, SAL.sale_date, SAL.bill_refno, ITEM.item_code, ITEM.item_ename, SUM(SD.item_qty), UNIT.unit_desc, SD.item_rate
FROM
	public.sale_details SD
	INNER JOIN public.sales SAL ON SAL.acc_year = SD.acc_year AND SAL.sale_id = SD.sale_id
	INNER JOIN public.item_master ITEM ON ITEM.item_id = SD.item_id
	INNER JOIN public.units UNIT ON UNIT.unit_id = SD.unit_id
WHERE
	SAL.sale_cust_id = icust_id AND SAL.company_id = icompany_id AND SAL.status = true
GROUP BY
	SD.voucher_no, SD.item_slno, SD.item_id, SAL.bill_refno, SAL.sale_date, ITEM.item_code, ITEM.item_ename, UNIT.unit_desc, SD.item_rate
ORDER BY
	SAL.sale_date DESC
LIMIT 100;$$, $$QtRPT$$, null, 1, $$Descending$$, true, null);

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (737, $$Suggested Item(s)$$, null, $$SELECT
	RATE.item_id, RATE.unit_id, ITEM.item_code, ITEM.item_ename, UNIT.unit_desc, SUM(STK.stock), RATE.sales_pricea, RATE.max_price
FROM
	public.item_master ITEM
	INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
	INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
	LEFT JOIN public.stocks STK ON STK.acc_year = 'iacc_year' AND STK.company_id = icompany_id AND STK.item_id = RATE.item_id AND STK.unit_id = RATE.unit_id
WHERE
	ITEM.item_status = TRUE AND ITEM.item_comp_id IN (0, icompany_id) AND CASE WHEN 'igroup_type' = 'base group' THEN ITEM.item_group_id = igroup_id ELSE ITEM.item_category = igroup_id END
GROUP BY
	RATE.item_id, RATE.unit_id, ITEM.item_code, ITEM.item_ename, UNIT.unit_desc, RATE.sales_pricea, RATE.max_price
ORDER BY
	ITEM.item_ename;$$, $$QtRPT$$, null, 3, $$Ascending$$, true, null);
	
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	1,	$$Date$$,	$$Date$$,	15.094,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	2,	$$Text$$,	$$Bill No$$,	17.707,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	3,	$$Text$$,	$$Code$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	4,	$$Text$$,	$$Item Name$$,	28.737,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	5,	$$Text$$,	$$Qty$$,	10.595,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	6,	$$Text$$,	$$Packing$$,	10.305,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	736,	7,	$$NumericDecimal$$,	$$Rate$$,	14.949,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	1,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	2,	$$Text$$,	$$Code$$,	10.00,	$$Left$$,	false,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	3,	$$Text$$,	$$Item Name$$,	38.246,	$$Left$$,	true,	true,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	4,	$$Text$$,	$$Packing$$,	11.754,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	5,	$$Number$$,	$$Stock$$,	15.112,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	6,	$$NumericTS$$,	$$Price$$,	16.231,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	737,	7,	$$NumericTS$$,	$$M.R.P$$,	18.657,	$$Right$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.tables(
	table_id, table_name, is_editable)
	VALUES (569, $$Quick Stock Correction$$, false);
	
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1443,	569,	0,	$$Godown$$,	35.96,	$$t$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1444,	569,	1,	$$System Stock$$,	33.27,	$$t$$,	$$f$$,	0,	$$f$$,	2,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1445,	569,	2,	$$Physical Stock$$,	30.38,	$$t$$,	$$t$$,	0,	$$f$$,	0,	-1);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1446,	569,	3,	$$M.R.P$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1447,	569,	4,	$$Price$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	2);
INSERT INTO public.table_columns(serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column) VALUES (	1448,	569,	5,	$$GodownID$$,	10,	$$f$$,	$$f$$,	0,	$$f$$,	0,	2);

update public.grid_details set grid_sql = $$SELECT
	SO.so_no, SO.so_date, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, SOD.item_qty, (SOD.item_qty-SOD.item_del_qty)
FROM
	public.sales_order_details SOD
	INNER JOIN public.sales_orders SO ON SO.so_id = SOD.so_id
	INNER JOIN public.customers CUST ON CUST.cust_id = SO.so_cust_id
WHERE
	SOD.acc_year = 'iacc_year' AND SO.acc_year = 'iacc_year' AND SOD.item_id = iitem_id AND SOD.unit_id = iunit_id AND SOD.so_completed = false AND SOD.so_canceled = false
ORDER BY
	CUST.cust_ename;$$ where grid_id = 602;
	
delete from public.grid_columns where grid_id = 602;
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	0,	$$Text$$,	$$SO#$$,	9.97,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	1,	$$Date$$,	$$Date$$,	16.243,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	2,	$$Text$$,	$$Customer$$,	31.703,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	3,	$$Text$$,	$$Place$$,	23.875,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	4,	$$Text$$,	$$Mobile$$,	18.41,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	5,	$$Number$$,	$$Order$$,	16.047,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	602,	6,	$$Number$$,	$$Pending$$,	8.611,	$$Center$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
	
update public.grid_details set grid_sql = $$SELECT
	SAL.voucher_no, SAL.so_no, SAL.so_id, SAL.order_status, SAL.so_date, SAL.cust_ename, SAL.cust_eadd2, SAL.cust_phone1, SAL.items_count, SAL.item_weight, SAL.item_value,
	SAL.packing, SAL.print_count, MAX(RB.days) filter (WHERE RB.balance > 0) AS max_days,
	CONCAT(CASE WHEN (SAL.debit_limit > 0 AND (SAL.debit_limit - SUM(RB.balance) - SAL.item_value) < 0) THEN 'Credit Limit Reached ' END,
		   CASE WHEN (SAL.bills_limit > 0 AND (SAL.bills_limit - COUNT(RB.*) filter (where RB.balance > 0) - 1) < 0) THEN 'Bill Limit Reached' END) AS cust_log,
	       SAL.quick_del, SAL.so_cust_id, SAL.rate_count, SAL.delivery_status
	FROM (
		SELECT SO.voucher_no, SO.so_id, SO.so_date, SO.billed_date, SO.so_no, SO.so_cust_id, SO.remarks, SO.print_count, SO.quick_del,
			   CUST.cust_ename, CUST.cust_eadd2, CUST.cust_tname, CUST.cust_tadd2, CUST.cust_phone1, CUST.debit_limit, CUST.bills_limit,			   		  				
			   SOD.items_count, SOD.item_weight, SOD.item_value, SOD.rate_count,
			   CASE WHEN SOD.big_count = SOD.items_count THEN 'Packed' WHEN SO.packed_by != null THEN 'Packed' ELSE 'Pending' END AS packing,
			   CASE WHEN SO.billed_date IS NULL THEN 'Fresh' ELSE 'Pending' END AS order_status, SO.delivery_status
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
						WHERE SOD.acc_year = 'iacc_year' AND SOD.so_completed = false AND
					 	 	  CASE WHEN iitem_id > 0 THEN SOD.item_id = iitem_id ELSE SOD.status = true END
						GROUP BY SOD.voucher_no
					) SOD ON SOD.voucher_no = SO.voucher_no
			WHERE SO.acc_year = 'iacc_year' AND SO.status = true AND SO.so_completed = false AND SO.so_canceled = false AND				  		  
				  CASE WHEN 'iquick_del' = 'true' THEN SO.quick_del = true ELSE SO.status = true END AND				  
				  CASE WHEN 'istatus' = 'Pending' THEN SO.billed_date IS NOT NULL ELSE SO.status = true END AND
				  CASE WHEN 'iarea_id' != '' THEN CUST.area_id = ANY(string_to_array('iarea_id',',')::integer[]) ELSE SO.status = true END AND
				  CASE WHEN 'iduplicate_id' != '' THEN SO.so_cust_id = ANY(string_to_array('iduplicate_id',',')::bigint[]) ELSE SO.status = true END
			ORDER BY SO.so_date DESC) SAL
		LEFT JOIN LATERAL (
			SELECT origin_voucher, (current_date - bill_date) AS days, SUM(CASE WHEN trans_type = 'P' THEN -payable ELSE (payable + volume_disc) END) AS balance
				FROM public.acc_pendings
				WHERE acc_year = 'iacc_year' AND ledger_code = SAL.so_cust_id
				GROUP BY origin_voucher, bill_date
		) RB ON true
	GROUP BY SAL.voucher_no, SAL.so_id, SAL.so_date, SAL.billed_date, SAL.so_no, SAL.so_cust_id, SAL.quick_del, SAL.delivery_status,
			 SAL.cust_ename, SAL.cust_eadd2, SAL.cust_tname, SAL.cust_tadd2, SAL.cust_phone1, SAL.debit_limit, SAL.bills_limit,
	   		 SAL.order_status, SAL.items_count, SAL.item_weight, SAL.item_value, SAL.packing, SAL.remarks, SAL.print_count, SAL.rate_count
	ORDER BY (CASE WHEN 'iduplicate_id' = '' THEN SAL.billed_date ELSE '2000/01/01'::date END) DESC,
			(CASE WHEN 'iduplicate_id' = '' THEN SAL.so_no ELSE SAL.so_cust_id END) DESC;$$ where grid_id = 733;	
			
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (91, $$SKIP DUPLICATE ITEM$$, $$No$$);	
	
update dropdown_list set dropdown_sql = $$SELECT DISTINCT ITM.item_id, ITM.item_ename, ITM.item_code
	FROM public.sales_order_details SD
		 inner join public.item_master ITM ON ITM.item_id = SD.item_id
	WHERE SD.acc_year = 'iacc_year' AND SD.status = true AND SD.so_completed = false AND
		  CASE WHEN ivoucher_no = 0 THEN SD.status = true ELSE SD.voucher_no = ivoucher_no END
	ORDER BY ITM.item_ename;$$ where dropdown_id = 5060;	
	
	DROP FUNCTION public.fopening_stock;

CREATE OR REPLACE FUNCTION public.fopening_stock(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icompany_id integer DEFAULT NULL::integer,
	istock_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	istock_refno character varying DEFAULT NULL::character varying,
	istock_amt numeric DEFAULT NULL::numeric,
	idetail xml DEFAULT NULL::xml,
	iuser_id integer DEFAULT NULL::integer,
	iuser_name character varying DEFAULT NULL::character varying,
	icounter_code character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE voucherslno INTEGER DEFAULT 0;
DECLARE ixml        XML;
DECLARE tmp_purqty  NUMERIC;
DECLARE tmp_stkqty  NUMERIC;
DECLARE tmp_delqty  NUMERIC;

BEGIN

	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_tname, ITEM.item_ename,
			   RATE.profit_type, RATE.roundoff, ITEM.item_id, RATE.unit_id, ITEM.batch_config,
			   UNIT.unit_desc, RATE.cost_price, RATE.cost_wot, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec,
			   RATE.sales_profita, RATE.sales_profitb, RATE.sales_profitc,
			   RATE.max_price, GDN.godown_id, GDN.godown_name, STOCK.stock, BARCODE.ean_code
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iuser_id = 0 THEN RATE.unit_slno = 0 ELSE RATE.unit_id = iuser_id END)
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				 INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN istock_amt = 0 THEN RATE.godown_id ELSE istock_amt END)
				 LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = ITEM.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND company_id = icompany_id
				 ) STOCK ON true
				 LEFT JOIN LATERAL (
					SELECT ean_code
						FROM public.ean_codes
						WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
				 ) BARCODE ON true
			WHERE ITEM.item_id = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 2) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 20);
			istock_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 20), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 20, voucherslno, istock_date, istock_refno,
						istock_date, istock_refno, istock_amt, 100136, true, true, iuser_id,
						icounter_code) RETURNING trans_id INTO ivoucher_no;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = istock_date, bill_date = istock_date, bill_amount = istock_amt,
					user_id = iuser_id, counter = icounter_code
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
					
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.opening_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetail))
		LOOP
			INSERT INTO public.opening_stock(
				acc_year, voucher_no, company_id, stock_date, stock_refno, stock_eancode, item_slno,
				item_id, unit_id, godown_id, batch_no, serial_no, batch_date, expiry_date, curr_stock,
				stock_qty, cost_price, cost_wot, sales_profita, sales_pricea, sales_profitb, sales_priceb,
				sales_profitc, sales_pricec, max_price, remarks, status, user_id, counter_code,
				created_on, created_by, modified_on, modified_by)
				VALUES (iacc_year, ivoucher_no, icompany_id, istock_date, istock_refno,
						(xpath('//stock_eancode/text()', ixml))[1],
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//godown_id/text()', ixml))[1]::text)::integer,
						(xpath('//batch_no/text()', ixml))[1],
						(xpath('//serial_no/text()', ixml))[1],
						((xpath('//batch_date/text()', ixml))[1]::text)::date,
						((xpath('//expiry_date/text()', ixml))[1]::text)::date,
						((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
						((xpath('//stock_qty/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_wot/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfita/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfitb/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_prfitc/text()', ixml))[1]::text)::numeric,
						((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric,
						(xpath('//remarks/text()', ixml))[1], true, iuser_id, icounter_code,
						NOW(), iuser_name, NOW(), iuser_name);
		END LOOP;						
		
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)			
			(SELECT
				ivoucher_no, iacc_year, istock_date, icompany_id, PD.opstock_seq, PD.stock_refno, PD.stock_eancode,
			 	PD.godown_id, PD.item_id, PD.unit_id, PD.stock_qty, PD.cost_price, PD.sales_pricea,
			 	PD.sales_priceb, PD.sales_pricec, PD.max_price, 0,
			 	round((PD.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PD.batch_date, PD.batch_no, PD.serial_no, PD.expiry_date, PD.remarks, PD.stock_qty
				FROM
					public.opening_stock PD
					INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE
					PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND ITEM.service_item = false);
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, istock_date, istock_date, icompany_id, 20, istock_refno, istock_refno,
			 	STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, PD.stock_qty, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM
			 		public.opening_stock PD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
			 		INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PD.opstock_seq AND STK.voucher_no = PD.voucher_no
			 	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND ITEM.service_item = false);
				
		--STOCK DATA VERIFICATION
		SELECT SUM(DTL.stock_qty) INTo tmp_purqty
			FROM public.opening_stock DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
		SELECT SUM(DEL.item_qty) INTO tmp_delqty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		--IF (tmp_purqty != tmp_stkqty OR tmp_stkqty != tmp_delqty OR tmp_purqty != tmp_delqty)
		IF (tmp_purqty != tmp_delqty)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Stock: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO icounter_code
				FROM (SELECT ITEM.item_ename, SUM(DTL.stock_qty) AS return_qty, DEL.del_qty
						FROM public.opening_stock DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.stock_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', icounter_code;
			RETURN;
		END IF;				
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, istock_refno AS stock_refno;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) --select
	THEN
		OPEN icursor FOR
		SELECT
			PSU.*, ITEM.item_tname, ITEM.item_ename,
			ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, RATE.profit_type, RATE.roundoff
			FROM
				public.opening_stock PSU
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PSU.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = PSU.godown_id
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PSU.item_id AND RATE.unit_id = PSU.unit_id
			WHERE
				PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no
			ORDER BY
				PSU.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --delete
	THEN
		UPDATE public.stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.physical_stock SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;		
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND ITEM.service_item = false AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--find any existing mrp
	THEN
		OPEN icursor FOR
		SELECT 1 FROM public.stocks WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ivoucher_no AND unit_id = istock_amt AND godown_id = iuser_id AND max_price = istock_refno::numeric;
		RETURN NEXT icursor;		
	END IF;
END;
$BODY$;
		
DROP FUNCTION public.fphysical_stock;

CREATE OR REPLACE FUNCTION public.fphysical_stock(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icompany_id integer DEFAULT NULL::integer,
	iphysical_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iphysical_refno character varying DEFAULT NULL::character varying,
	iphysical_amt numeric DEFAULT NULL::numeric,
	idetail xml DEFAULT NULL::xml,
	iuser_id integer DEFAULT NULL::integer,
	iemployee_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE voucherslno 	  INTEGER DEFAULT 0;
DECLARE ixml              XML;

DECLARE temprow           RECORD;
DECLARE stkarray          BIGINT[];
DECLARE physicalqty       NUMERIC DEFAULT 0;
DECLARE balanceqty        NUMERIC DEFAULT 0;

BEGIN

	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename, ITEM.item_id, RATE.unit_id, ITEM.batch_config,
			UNIT.unit_desc, RATE.cost_price, RATE.sales_pricea, RATE.sales_priceb, RATE.sales_pricec, RATE.max_price,
			GDN.godown_id, GDN.godown_name, STOCK.stock, BARCODE.ean_code
			FROM
				public.item_master ITEM
				INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN iuser_id = 0 THEN RATE.unit_slno = 0 ELSE RATE.unit_id = iuser_id END)
				INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = (CASE WHEN iphysical_amt = 0 THEN RATE.godown_id ELSE iphysical_amt END)
				LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock FROM public.stocks
						WHERE acc_year = iacc_year AND item_id = ITEM.item_id AND unit_id = RATE.unit_id AND godown_id = GDN.godown_id AND company_id = icompany_id
				) STOCK ON true
				LEFT JOIN LATERAL (
					SELECT ean_code FROM public.ean_codes
						WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
				) BARCODE ON true
			WHERE
				ITEM.item_id = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 3) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 15);
			iphysical_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 15), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 15, voucherslno, iphysical_date, iphysical_refno,
						iphysical_date, iphysical_refno, iphysical_amt, 100136, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
					
			UPDATE public.acc_voucher_header
				SET	voucher_date = iphysical_date, bill_date = iphysical_date, bill_amount = iphysical_amt,
					user_id = iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
					
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.physical_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetail))
		LOOP
			IF (((xpath('//diff_qty/text()', ixml))[1]::text)::numeric < 0)
			THEN
				physicalqty = ((xpath('//diff_qty/text()', ixml))[1]::text)::numeric * -1;
				balanceqty = 0;
				stkarray = (SELECT CASE WHEN array_to_string(STOCK.stock_id,',') = '' THEN ARRAY[max_stockid] ELSE stock_id END
							 	FROM (SELECT ARRAY_AGG(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date) AS stock_id,
											 MAX(stock_id ORDER BY stock_date) AS max_stockid
											FROM public.stocks
											WHERE acc_year = iacc_year AND company_id = icompany_id AND
									 			  godown_id = ((xpath('//godown_id/text()', ixml))[1]::text)::integer AND
									 			  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
									 			  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
									 			  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END
									) STOCK);
				FOR temprow IN
        			SELECT * FROM public.stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (physicalqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = physicalqty;
						physicalqty = 0;
					ELSE
						balanceqty = temprow.stock;
						physicalqty = physicalqty - temprow.stock;
					END IF;
					
					INSERT INTO public.physical_stock(
						acc_year, voucher_no, company_id, physical_date, physical_refno, item_slno, item_id, unit_id,
						godown_id, stock_id, stock_type, batch_no, serial_no, batch_date, expiry_date, curr_stock,
						physical_qty, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, status,
						user_id, counter, diff_qty, item_eancode, employee_id, remarks)
						VALUES (iacc_year, ivoucher_no, icompany_id, iphysical_date, iphysical_refno,
							   	((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	   		((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
					       		temprow.stock_id, (xpath('//stock_type/text()', ixml))[1], (xpath('//batch_no/text()', ixml))[1],
					       		(xpath('//serial_no/text()', ixml))[1], ((xpath('//batch_date/text()', ixml))[1]::text)::date,
					       		((xpath('//expiry_date/text()', ixml))[1]::text)::date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					       		balanceqty, ((xpath('//cost_price/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					       		((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					       		((xpath('//max_price/text()', ixml))[1]::text)::numeric, true, iuser_id, icounter,
						   		((xpath('//diff_qty/text()', ixml))[1]::text)::numeric,
								(xpath('//item_eancode/text()', ixml))[1], iemployee_id, (xpath('//remarks/text()', ixml))[1]);
					EXIT WHEN physicalqty = 0;
				END LOOP;
			ELSE
				INSERT INTO public.physical_stock(
					acc_year, voucher_no, company_id, physical_date, physical_refno, item_slno, item_id, unit_id,
					godown_id, stock_type, batch_no, serial_no, batch_date, expiry_date, curr_stock,
					physical_qty, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, status,
					user_id, counter, diff_qty, item_eancode, employee_id, remarks)
					VALUES (iacc_year, ivoucher_no, icompany_id, iphysical_date, iphysical_refno,
						   ((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//item_id/text()', ixml))[1]::text)::integer,
					   	   ((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//godown_id/text()', ixml))[1]::text)::integer,
					       (xpath('//stock_type/text()', ixml))[1], (xpath('//batch_no/text()', ixml))[1],
					       (xpath('//serial_no/text()', ixml))[1], ((xpath('//batch_date/text()', ixml))[1]::text)::date,
					       ((xpath('//expiry_date/text()', ixml))[1]::text)::date, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
					       ((xpath('//physical_qty/text()', ixml))[1]::text)::numeric, ((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
						   ((xpath('//sales_pricea/text()', ixml))[1]::text)::numeric,
					       ((xpath('//sales_priceb/text()', ixml))[1]::text)::numeric, ((xpath('//sales_pricec/text()', ixml))[1]::text)::numeric,
					       ((xpath('//max_price/text()', ixml))[1]::text)::numeric, true, iuser_id, icounter,
						   ((xpath('//diff_qty/text()', ixml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', ixml))[1], iemployee_id, (xpath('//remarks/text()', ixml))[1]);
			END IF;
		END LOOP;
		
		--diff qty < 0
		UPDATE public.stocks
			SET stock = (stock - PSU.physical_qty)
			FROM (SELECT stock_id, SUM(physical_qty) AS physical_qty FROM public.physical_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND diff_qty < 0 GROUP BY stock_id) PSU
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = PSU.stock_id;
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
		 		ivoucher_no, iacc_year, iphysical_date, iphysical_date, icompany_id, 15, iphysical_refno,
		 		iphysical_refno, PSU.stock_id, PSU.godown_id, PSU.item_id, PSU.unit_id, -PSU.physical_qty,
		 		STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM public.physical_stock PSU
					 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PSU.stock_id
				WHERE PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty < 0);
					
		--diff qty > 0
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price,
			min_price, pur_price_wot, batch_date, batch_no, serial_no, expiry_date, stock_recd)
			(SELECT
				ivoucher_no, iacc_year, iphysical_date, icompany_id, PSU.physical_det_id,
				iphysical_refno, PSU.godown_id, PSU.item_id, PSU.unit_id, PSU.diff_qty,
				PSU.cost_price, PSU.sales_pricea, PSU.sales_priceb, PSU.sales_pricec, PSU.max_price, 0,
			 	round((PSU.cost_price - TAX.cess_unit)/(1 + ((TAX.gst_rate + TAX.cess_perc) / 100 )),2),
			 	PSU.batch_date, PSU.batch_no, PSU.serial_no, PSU.expiry_date, PSU.diff_qty
				FROM
					public.physical_stock PSU
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
			 		INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				WHERE
					PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty > 0);
					
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, iphysical_date, iphysical_date, icompany_id, 15, iphysical_refno, iphysical_refno,
				STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
				STK.sales_pricea, STK.pur_price_wot, STK.batch_no
				FROM public.physical_stock PSU
					 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = PSU.physical_det_id AND STK.voucher_no = PSU.voucher_no
				WHERE PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no AND PSU.diff_qty > 0);
				
		SELECT SUM(PHY.diff_qty) INTO physicalqty FROM (SELECT DISTINCT DTL.item_slno, DTL.diff_qty
			FROM public.physical_stock DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no)PHY;				
				
		SELECT SUM(DEL.item_qty) INTO balanceqty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
		IF (physicalqty != balanceqty)
		THEN
			SELECT string_agg(CONCAT(MDL.item_ename, ' --> Stock: ', MDL.return_qty, ' Del: ', MDL.del_qty), E'\n') INTO icounter
				FROM (SELECT ITEM.item_ename, SUM(DTL.diff_qty) AS return_qty, DEL.del_qty
						FROM public.physical_stock DTL
		 					 INNER JOIN public.item_master ITEM ON ITEM.item_id = DTL.item_id
		 					 LEFT JOIN LATERAL (
			 					SELECT item_id, unit_id, SUM(item_qty) AS del_qty
									FROM public.delivery
									WHERE acc_year = iacc_year AND voucher_no = ivoucher_no
			 						GROUP BY item_id, unit_id
		 					 ) DEL ON DEL.item_id = DTL.item_id AND DEL.unit_id = DTL.unit_id
						WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no
						GROUP BY ITEM.item_ename, DTL.item_id, DTL.unit_id, DEL.del_qty
					  	HAVING DEL.del_qty != SUM(DTL.diff_qty)
		  			) MDL;
		  
			RAISE EXCEPTION  '%', icounter;
			RETURN;
		END IF;
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, iphysical_refno AS physical_refno;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --select
	THEN
		OPEN icursor FOR
		SELECT
			PSU.item_eancode, PSU.item_id, PSU.stock_type, PSU.batch_no, PSU.serial_no, PSU.batch_date, PSU.expiry_date,
			PSU.curr_stock, SUM(PSU.physical_qty) AS physical_qty, PSU.cost_price, PSU.sales_pricea,
			PSU.sales_priceb, PSU.sales_pricec, PSU.max_price, PSU.godown_id, PSU.unit_id,
			ITEM.item_tname, ITEM.item_ename,
			ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, PSU.physical_date, PSU.physical_refno,
			PSU.voucher_no, PSU.diff_qty, PSU.employee_id, EMP.emp_name, PSU.remarks
			FROM
				public.physical_stock PSU
				INNER JOIN public.item_master ITEM ON ITEM.item_id = PSU.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = PSU.unit_id
				INNER JOIN public.godowns GDN ON GDN.godown_id = PSU.godown_id
				LEFT JOIN public.employee_master EMP ON EMP.emp_id = PSU.employee_id
			WHERE
				PSU.acc_year = iacc_year AND PSU.voucher_no = ivoucher_no
			GROUP BY
				PSU.item_id, PSU.stock_type, PSU.batch_no, PSU.serial_no, PSU.batch_date, PSU.expiry_date,
				PSU.curr_stock, PSU.cost_price, PSU.sales_pricea, PSU.sales_priceb, PSU.sales_pricec,
				PSU.max_price, PSU.godown_id, PSU.unit_id, PSU.item_slno, ITEM.item_tname, ITEM.item_ename,
				ITEM.batch_config, UNIT.unit_desc, GDN.godown_name, PSU.physical_date, PSU.physical_refno,
				PSU.voucher_no, PSU.item_eancode, PSU.diff_qty, PSU.employee_id, EMP.emp_name, PSU.remarks
			ORDER BY
				PSU.item_slno;
		RETURN NEXT icursor;

	ELSIF (iflag = 6) --delete
	THEN
		UPDATE stocks
			SET stock = (stock - post.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = post.stock_id;
				
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.physical_stock SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;		
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN public.item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--select mrp & price detail
	THEN
		OPEN icursor FOR
		SELECT cost_price, sales_pricea, sales_priceb, sales_pricec, max_price
			FROM public.stocks
			WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = ivoucher_no AND
				  unit_id = iuser_id AND max_price = iphysical_amt
			ORDER BY stock_date DESC LIMIT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--bulk select
	THEN
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, SUM(STK.stock) AS stock
			FROM public.item_master ITEM
		 		 INNER JOIN public.item_unit_rates IUR ON IUR.item_id = ITEM.item_id
		 		 INNER JOIN public.stocks STK ON STK.item_id = IUR.item_id AND STK.unit_id = IUR.unit_id
			WHERE ITEM.status = true AND ITEM.item_status = true AND
				  STK.acc_year = iacc_year AND STK.company_id = icompany_id AND STK.godown_id = ivoucher_no AND 
				  CASE WHEN iphysical_refno::int != 0 THEN ITEM.item_group_id = iphysical_refno::int ELSE ITEM.status = true END AND
				  CASE WHEN iphysical_amt != 0 THEN ITEM.item_category = iphysical_amt ELSE ITEM.status = true END AND
				  CASE WHEN iuser_id != 0 THEN ITEM.item_section = iuser_id ELSE ITEM.status = true END AND
				  CASE WHEN iemployee_id != 0 THEN ITEM.supplier_id = iemployee_id ELSE ITEM.status = true END
			GROUP BY IUR.item_id, IUR.unit_id, ITEM.item_ename
			HAVING CASE WHEN icounter = 'Show Only Negative Stock' THEN SUM(STK.stock) < 0
						WHEN icounter = 'Show Only ZERO Stock' THEN SUM(STK.stock) = 0
					ELSE IUR.item_id != 0 END
			ORDER BY ITEM.item_ename;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--select max date of item
	THEN
		OPEN icursor FOR
		SELECT max(physical_date) AS physical_date FROM public.physical_stock WHERE acc_year = iacc_year AND item_id = ivoucher_no AND unit_id = icompany_id AND status = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--select non batch stock detail
	THEN
		IF (ivoucher_no = 0)
		THEN
			OPEN icursor FOR
			SELECT GDN.godown_name, SUM(STOCK.stock) as stock, '' AS max_price, '' AS sale_price, STOCK.godown_id	
				FROM public.stocks STOCK
	 	 			 INNER JOIN public.godowns GDN ON GDN.godown_id = STOCK.godown_id
				WHERE STOCK.acc_year = iacc_year AND STOCK.company_id = icompany_id AND STOCK.item_id = iuser_id AND STOCK.unit_id = iemployee_id
				GROUP BY STOCK.item_id, STOCK.godown_id, GDN.godown_name
				HAVING SUM(STOCK.stock) != 0
				ORDER BY STOCK.godown_id;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT GDN.godown_name, STOCK.max_price, SUM(STOCK.stock) AS stock, STOCK.sales_pricea, STOCK.godown_id
				FROM public.stocks STOCK
		 			 INNER JOIN public.godowns GDN ON GDN.godown_id = STOCK.godown_id
				WHERE STOCK.acc_year = iacc_year AND STOCK.company_id = icompany_id AND STOCK.item_id = iuser_id AND STOCK.unit_id = iemployee_id
				GROUP BY STOCK.godown_id, GDN.godown_name, STOCK.max_price, STOCK.sales_pricea
				--HAVING CASE WHEN izerostock = false THEN SUM(STOCK.stock) != 0 ELSE STOCK.item_id > 0 END
				ORDER BY STOCK.godown_id, STOCK.max_price;
			RETURN NEXT icursor;
		END IF;
	END IF;
END;
$BODY$;

-- FUNCTION: public.fsalesorder(integer, bigint, character, integer, timestamp without time zone, timestamp without time zone, bigint, character varying, integer, text, text, character varying, bigint, date, integer, character varying, character varying, boolean, boolean, boolean, boolean, boolean, boolean, integer, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, numeric, integer, character varying, boolean, character varying, boolean, integer, character varying, numeric, character varying, boolean, character varying)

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
			CUST.cust_id, CUST.area_id, CON.contract_id, CUST.cust_type, CUST.freight_charge, CUST.cooly, CUST.overdue_billing,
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
						WHERE acc_year = iacc_year AND ledger_code = iso_cust_id AND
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
				CUST.area_id, CUST.cust_type, CON.contract_id, CUST.freight_charge, CUST.cooly,
				CUST.allow_promotion, CUST.allow_loyalty, CUST.overdue_billing, CUST.price_level,
				CUST.debit_allowed, CUST.allow_discount, CUST.debit_limit, CUST.bills_limit, CUST.billed_date;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item details
	THEN
		OPEN icursor FOR
		SELECT
			ITEM.item_tname, ITEM.item_ename,
			ITEM.item_id, ITEM.allow_promo, ITEM.add_freight, ITEM.item_group_id, ITEM.item_category,
			RATE.max_price, RATE.unit_id, RATE.cost_price, RATE.min_price, GDN.godown_id, GDN.godown_name,
			RATE.disc_perc, RATE.disc_qty, UNIT.unit_desc, UNIT.unit_weight, TAX.gst_rate, TAX.cess_perc,
			TAX.cess_unit, ITEM.allow_negative_so, UNIT.decimal_count,
			CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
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
										   							json_build_object('price_level', 4, 'start_qty', 0, 'sales_price', sales_priced)))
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
				
			iso_refno = concat('SO/', iso_no);
			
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
			salesman_id, enable_loading, enable_freight, enable_loyalty, enable_promotion, items_count,
			bags_count, gross_amt, item_disc_amt, sch_disc_amt, bill_sch_disc, item_tax_amt, cess_amt,
			item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge, round_off,
			payable_amt, print_count, so_completed, so_canceled, status, user_id, counter, remarks, total_weight,
			packed_by, quick_del, delivery_status)
			VALUES (ivoucher_no, iacc_year, icompany_id, iso_no, iso_refno, iso_date, idelivery_date,
					iso_cust_id, icust_name, icust_place, icust_phone, iorder_id, iorder_date, iprice_level,
					string_to_array(isalesman_id,',')::int[], ienable_loading, ienable_freight, ienable_loyalty,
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
		SELECT ITEM.item_tname, ITEM.item_ename, UNIT.unit_desc, SUM(STK.stock) as stock
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RAT ON RAT.item_id = ITEM.item_id AND CASE WHEN iso_cust_id > 0 THEN RAT.unit_id = iso_cust_id ELSE RAT.unit_slno = 0 END
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RAT.unit_id
				 LEFT JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.company_id = icompany_id AND STK.item_id = ITEM.item_id AND STK.unit_id = RAT.unit_id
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
		SELECT CITY.city_id, CITY.city_name, AREA.area_id, AREA.area_name, COUNT(SO.*) AS so_count, (SUM(SOD.item_weight)/1000)::DECIMAL(15,2) AS so_weight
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
		ORDER BY CITY.city_name, AREA.area_sort;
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
		
	END IF;
END;
$BODY$;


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
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'dd-MM-yy'), '/') END),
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
											    ito_unit:=((xpath('//unit_id/text()', ixml))[1]::text)::integer, isplit_qty:=splitQty, ioutput_qty:=(splitQty*convFactor), iconversion_factor:=convFactor, iuser_id:=iuser_id);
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
	SELECT SUM(DTL.item_qty) INTO ibags_count
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (ibags_count != -igross_amt)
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
			CUST.debit_allowed, AREA.distance_km, CUST.cust_phone1, CUST.cooly, CUST.allow_promotion,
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
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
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
			SO.so_id, SO.so_no, SO.voucher_no, SO.so_date, SO.price_level, SO.so_cust_id, SO.enable_loading, SO.delivery_status, SO.delivery_notes,
			SO.enable_freight, SO.items_count, SO.enable_loyalty, SO.enable_promotion, SO.salesman_id, SO.cash_disc_perc,
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by, SO.remarks,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.salesman_id) ) AS salesman_name,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') is null THEN '' ELSE CONCAT(array_to_string(array_agg(emp_name), ','), ',') END FROM employee_master WHERE emp_id = ANY(SO.packed_by) ) AS packed_name,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place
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
	
		OPEN icursor FOR
		SELECT
			CASE WHEN SOD.sch_disc_qty > 0 THEN (SOD.sch_disc_amt/SOD.item_qty) ELSE 0 END AS sch_disc_qty,
			CASE WHEN SOD.sch_disc_perc > 0 THEN (SOD.sch_disc_amt*100/((SOD.item_qty * SOD.rate_btax)-SOD.item_disc_amt))::DECIMAL(15,3) ELSE 0 END AS sch_disc_perc,				 
			IUR.cost_price, SOD.*, IUR.cost_wot AS cost_without_tax,
			CASE WHEN (closeorder = true AND coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) >= STOCK.stock) THEN STOCK.stock ELSE coalesce(SOD.supply_qty, (SOD.item_qty - SOD.item_del_qty)) END AS order_qty,
			/*CASE WHEN SOD.supply_qty > 0 THEN SOD.supply_qty
				 WHEN (closeorder = true AND (SOD.item_qty - SOD.item_del_qty) >= STOCK.stock) THEN STOCK.stock
				 ELSE (SOD.item_qty - SOD.item_del_qty) END AS order_qty,*/
			ITEM.add_freight, ITEM.item_group_id, ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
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

DROP FUNCTION public.fpurchase;

CREATE OR REPLACE FUNCTION public.fpurchase(
	iflag integer,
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
	ilog_remarks character varying DEFAULT NULL::character varying,
	ipurchase_type character varying DEFAULT NULL::character varying)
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
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ipurchase_type = 'Inward') THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);		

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
			
			UPDATE public.stocks
				SET stock = (stock - post.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) post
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
					calc_avg_cost, disc_qty, inward_no, inward_qty)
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
						    ((xpath('//bag_amt/text()', ixml))[1]::text)::numeric, ((xpath('//stk_avg_cost/text()', ixml))[1]::text)::numeric,
						    ((xpath('//calc_avg_cost/text()', ixml))[1]::text)::numeric, ((xpath('//disc_qty/text()', ixml))[1]::text)::numeric,
						  	((xpath('//inward_no/text()', ixml))[1]::text)::bigint, ((xpath('//inward_qty/text()', ixml))[1]::text)::numeric);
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
						(xpath('//service_item/text()', ixml))[1]::text, true);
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
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
				FROM public.purchase_details PD
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND
				      item_master.item_id = PD.item_id;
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
		SELECT SUM(DTL.recd_qty+DTL.free_qty) INTo ibags_count
			FROM public.purchase_details DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
		SELECT SUM(DEL.item_qty) INTO itotal_weight
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
		IF (ipurchase_type = 'Direct' AND (ibags_count != itotal_weight))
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
		SELECT
			PD.item_id, PD.item_eancode, PD.item_weight, PD.curr_stock, PD.po_detail_id, PD.po_qty, PD.po_rate,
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

DROP FUNCTION public.fsales_return;

CREATE OR REPLACE FUNCTION public.fsales_return(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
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
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iprint_count integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ivoucher_xml character varying DEFAULT NULL::character varying,
	iitem_xml character varying DEFAULT NULL::character varying,
	isession_id bigint DEFAULT NULL::bigint,
	igst_type character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	ilog_remarks character varying DEFAULT NULL::character varying,
	iagent_id bigint DEFAULT NULL::bigint,
	ireturn_type character varying DEFAULT NULL::character varying)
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
		var_cgst = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT coalesce(max(voucher_slno), 0)+1 INTO var_serialno
				FROM acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 6;
				
			SELECT CONCAT(voucher_short, '/', var_serialno) INTO ireturn_refno
				FROM acc_voucher_types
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
			SELECT faudit_log(iflag=>2, ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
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
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			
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
					   (xpath('//remarks/text()', var_xml))[1], true, isession_id);
		END LOOP;
		
		INSERT INTO public.sales_return(
			voucher_no, acc_year, company_id, sr_date, sr_cust_id, return_refno, price_level,
			adjustment_type, salesman_id, loadman_id, driver_id, vehicle_id, supervisor_id, enable_freight,
			enable_loading, sales_voucherno, sale_date, sale_refno, items_count, bags_count, gross_amt,
			item_disc_amt, item_tax_amt, cess_amt, item_cooly, item_freight, other_charge, round_off,
			sr_amount, print_count, status, user_id, counter, remarks, session_id, gst_type, state_code,
			agent_id, cgst_val, sgst_val, igst_val, return_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, isr_date, isr_cust_id, ireturn_refno, iprice_level, 
					iadjustment_type, string_to_array(isalesman_id,',')::int[], string_to_array(iloadman_id,',')::int[],
					idriver_id, ivehicle_id, isupervisor_id, ienable_freight, ienable_loading, isales_voucherno,
					isale_date, isale_refno, iitems_count, ibags_count, igross_amt, iitem_disc_amt,
					iitem_tax_amt, icess_amt, iitem_cooly, iitem_freight, iother_charge, iround_off, isr_amount,
					0, true, iuser_id, icounter, iremarks, isession_id, igst_type, istate_code, iagent_id,
				    CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					CASE WHEN var_cgst = true THEN (iitem_tax_amt)::decimal(15,2) ELSE 0 END,
				    ireturn_type) RETURNING sr_id INTO var_returnid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>15, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ireturn_refno, ioriginal_record=>source_json, iuser_id=>iuser_id, ilog_remarks=>ilog_remarks);
		END IF;
					
		IF (iadjustment_type = 'Return Cash')
		THEN
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id)
				(SELECT iacc_year, 6, icompany_id, ivoucher_no, isr_date, ireturn_refno, isr_cust_id,
					    tender_type, tender_id, tender_ledger, isr_amount, 0, 0, iuser_id, true, isession_id
					FROM tender_master
					WHERE tender_type = 1 LIMIT 1);
		ELSE
			var_amount = isr_amount;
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
					 	bill_amount, -var_adjamount, 0, true, iremarks, true, iuser_id, ireturn_refno
					 	FROM acc_pendings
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
						iremarks, true, iuser_id, ireturn_refno);
		END IF;
		
		FOREACH var_xml in array xpath('//ItemList', XMLPARSE(CONTENT iitem_xml))
		LOOP
			var_salesarray = (string_to_array((xpath('//sales_data/text()', var_xml))[1]::text, '#')::bigint[]);
			var_returnqty = ((xpath('//item_qty/text()', var_xml))[1]::text)::numeric;
			var_adjustqty = 0;
			
			IF ((xpath('//sales_data/text()', var_xml))[1] is null)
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
							
				SELECT 0 AS sale_det_id, var_stockid AS stock_id, 0 AS godown_id, 0 AS sale_qty,
					   '2000/01/01'::date AS batch_date, '' AS batch_no, '' AS serial_no,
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
					SELECT sale_det_id, godown_id, stock_id, (item_qty-return_qty) AS sale_qty,
						   batch_date, batch_no, serial_no, expiry_date, cost_price
						FROM sale_details INTO var_temprow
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
					IF (var_temprow.godown_id != ((xpath('//godown_id/text()', var_xml))[1]::text)::integer)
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
				
				INSERT INTO public.sale_return_details(
					voucher_no, acc_year, sr_id, item_slno, stock_id, batch_date, batch_no, serial_no,
					expiry_date, curr_stock, item_eancode, item_id, unit_id, godown_id, item_weight, sale_qty,
					item_qty, item_rate, rate_btax, item_disc_perc, item_disc_qty, item_disc_amt, item_gross_amt,
					item_tax_perc, item_tax_amt, cgst_perc, cgst_amt, sgst_perc, sgst_amt, igst_perc, igst_amt,
					cess_perc, cess_unit, cess_amt, item_freight, item_freight_amt, item_cooly, item_cooly_amt,
					net_amount, sold_rate, return_rate, max_price, cost_price, status, remarks,
					sale_det_id, sales_data)
					VALUES (ivoucher_no, iacc_year, var_returnid, ((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
							var_stockid, var_temprow.batch_date, var_temprow.batch_no, var_temprow.serial_no, var_temprow.expiry_date,
							((xpath('//curr_stock/text()', var_xml))[1]::text)::numeric,
							(xpath('//item_eancode/text()', var_xml))[1]::text, ((xpath('//item_id/text()', var_xml))[1]::text)::integer,
							((xpath('//unit_id/text()', var_xml))[1]::text)::integer, ((xpath('//godown_id/text()', var_xml))[1]::text)::integer,
							((xpath('//item_weight/text()', var_xml))[1]::text)::numeric, ((xpath('//sale_qty/text()', var_xml))[1]::text)::numeric,				
							var_adjustqty, ((xpath('//item_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//rate_btax/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_disc_qty/text()', var_xml))[1]::text)::numeric, ((xpath('//item_disc_amt/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric, 
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric)/2)::numeric,3) END,
							CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,3) END,
							CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
							((xpath('//cess_perc/text()', var_xml))[1]::text)::numeric, ((xpath('//cess_unit/text()', var_xml))[1]::text)::numeric,
							((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_freight/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_freight_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//item_cooly/text()', var_xml))[1]::text)::numeric,
							((xpath('//item_cooly_amt/text()', var_xml))[1]::text)::numeric, ((xpath('//net_amount/text()', var_xml))[1]::text)::numeric,
							((xpath('//sold_rate/text()', var_xml))[1]::text)::numeric, ((xpath('//return_rate/text()', var_xml))[1]::text)::numeric,
							((xpath('//max_price/text()', var_xml))[1]::text)::numeric,
							var_temprow.cost_price, true, (xpath('//remarks/text()', var_xml))[1]::text, 
							var_temprow.sale_det_id, var_salesarray);
					EXIT WHEN var_returnqty = 0;
			END LOOP;
			
			--insert tax log
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, tax_note_date, tax_note_reason, tax_rev_chrg,
				tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val,
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 6, ivoucher_no, icompany_id, isr_cust_id,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						1, --tax_inv_type, tax_doc_type,
						isale_refno, isale_date, isr_date, ireturn_refno, ireturn_refno, isr_date, null, 'N',
						((xpath('//item_gross_amt/text()', var_xml))[1]::text)::numeric,
						((xpath('//item_tax_perc/text()', var_xml))[1]::text)::numeric,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = true THEN 0 ELSE ROUND(((((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN var_cgst = false THEN 0 ELSE ROUND(((xpath('//item_tax_amt/text()', var_xml))[1]::text)::numeric,12) END,
						((xpath('//cess_amt/text()', var_xml))[1]::text)::numeric, isr_amount,
						((xpath('//item_slno/text()', var_xml))[1]::text)::integer,
						((xpath('//item_id/text()', var_xml))[1]::text)::integer,
						((xpath('//unit_id/text()', var_xml))[1]::text)::integer,
						((xpath('//item_qty/text()', var_xml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', var_xml))[1]::text,
						(xpath('//service_item/text()', var_xml))[1]::text, true);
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

		--loyalty
		var_loyalty = (SELECT enable_loyalty FROM public.sales WHERE voucher_no = isales_voucherno);
		IF (var_loyalty = true OR var_loyalty is null)
		THEN
			FOR var_temprow IN
        		SELECT ls_id, ls_type, ls_item_type, ls_bal_apl
					FROM public.loyaltysch_list SCHEME
						 INNER JOIN customers CUST ON CUST.cust_id = isr_cust_id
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
		IF (igross_amt != iitem_disc_amt)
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
		  
			RAISE EXCEPTION  '%', iremarks;
			RETURN;
		END IF;			
			
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no;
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
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SR.agent_id) AS agent_name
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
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
				ITEM.service_item, ITEM.item_com_code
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
			CUST.cust_id, CUST.area_id, CUST.freight_charge, CUST.cooly, CUST.price_level, CUST.default_salesman,
			CASE WHEN iregional = true THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name,
			CASE WHEN iregional = true THEN CUST.cust_tadd1 ELSE CUST.cust_eadd1 END AS cust_address,
			CASE WHEN iregional = true THEN CUST.cust_tadd2 ELSE CUST.cust_eadd2 END AS cust_place,
			RB.balance AS current_balance, AREA.distance_km, CUST.gst_type, CUST.state_code
		FROM
			public.customers CUST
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
				UNIT.unit_desc, UNIT.decimal_count, UNIT.unit_weight, TAX.cess_perc, TAX.cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				ITEM.batch_config, RATE.cost_price, '' AS sale_qty, '' AS sales_data, '' AS ps_remarks,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				CASE WHEN iprice_level = 1 THEN RATE.sales_pricea WHEN iprice_level = 2 THEN RATE.sales_priceb ELSE RATE.sales_pricec END AS sales_price,
				CASE WHEN iprice_level = 1 THEN IGROUP.pricea_discount WHEN iprice_level = 2 THEN IGROUP.priceb_discount ELSE IGROUP.pricec_discount END AS sch_discount,
				STOCK.stock, EAN.ean_code, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item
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
			SELECT EAN.item_id, EAN.item_unit, ITEM.allow_sales_return, ITEM.item_ename
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id			
				WHERE EAN.status = true AND ITEM.item_status = true AND lower(EAN.ean_code) = lower(ireturn_refno);
		ELSE
			OPEN icursor FOR
			SELECT SD.item_slno AS item_id, '' AS item_unit, ITEM.allow_sales_return, ITEM.item_ename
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
			SAL.voucher_no, SAL.bill_refno, SAL.sale_date, SAL.sale_cust_id, SAL.enable_loading,
			SAL.enable_freight, SAL.bill_amt, SAL.salesman_id, SAL.supervisor_id, SAL.agent_id,
			(SELECT CASE WHEN array_to_string(array_agg(emp_name), ',') IS NULL THEN '' ELSE CONCAT(ARRAY_TO_STRING(ARRAY_AGG(emp_name), ','), ',') END FROM public.employee_master WHERE emp_id = ANY(SAL.salesman_id) ) AS salesman_name,
			(SELECT emp_name FROM public.employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name,
			(SELECT agent_name FROM public.sales_agents WHERE agent_id = SAL.agent_id) AS agent_name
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
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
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
		
	END IF;
END;
$BODY$;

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
			   SAL.sale_date, SAL.bill_amt, '' AS eway_no, '' AS eway_date, '' AS eway_valid, SAL.total_weight,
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
					 SELECT SUM(SDP.unit_count) AS small_bags, SUM(SDP.freight_chrg) AS small_freight --, SUM(SDP.unit_count*2*UNIT.unit_loading) AS small_cooly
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
	
	END IF;
END;
$BODY$;

DROP FUNCTION public.fpurchase_return;

CREATE OR REPLACE FUNCTION public.fpurchase_return(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ipr_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ipr_refno character varying DEFAULT NULL::character varying,
	ipr_supplier integer DEFAULT NULL::integer,
	icash_type character varying DEFAULT NULL::character varying,
	ipur_voucherno bigint DEFAULT NULL::bigint,
	iinvoice_no character varying DEFAULT NULL::character varying,
	iinvoice_date date DEFAULT NULL::date,
	ishipped_by character varying DEFAULT NULL::character varying,
	ivehicle_no character varying DEFAULT NULL::character varying,
	iemployee_id character varying DEFAULT NULL::character varying,
	isupervisor_id integer DEFAULT NULL::integer,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	igross_amt numeric DEFAULT NULL::numeric,
	iitem_disc_amt numeric DEFAULT NULL::numeric,
	itax_amount numeric DEFAULT NULL::numeric,
	icess_amount numeric DEFAULT NULL::numeric,
	iless_perc numeric DEFAULT NULL::numeric,
	iless_amount numeric DEFAULT NULL::numeric,
	icdaffect_tax boolean DEFAULT NULL::boolean,
	ifreight_amount numeric DEFAULT NULL::numeric,
	iloading_amount numeric DEFAULT NULL::numeric,
	ipr_others numeric DEFAULT NULL::numeric,
	ipr_roundoff numeric DEFAULT NULL::numeric,
	ipr_payable numeric DEFAULT NULL::numeric,
	iremarks text DEFAULT NULL::text,
	icounter character varying DEFAULT NULL::character varying,
	idetailxml character varying DEFAULT NULL::character varying,
	ivoucherxml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	ireturn_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE source_json   JSON;
DECLARE otherstate    BOOLEAN;
DECLARE icursor       refcursor DEFAULT 'cursor';
DECLARE returnid      INTEGER;
DECLARE voucherslno   INTEGER DEFAULT 0;
DECLARE ixml          XML;
DECLARE batchxml      XML;

DECLARE temprow       RECORD;
DECLARE tempstkrec    RECORD;
DECLARE adjamount     NUMERIC DEFAULT 0;
DECLARE amount        NUMERIC;

DECLARE stkarray       BIGINT[];
DECLARE returnqty      NUMERIC DEFAULT 0;
DECLARE balanceqty     NUMERIC DEFAULT 0;
DECLARE godownid       INTEGER;
DECLARE var_purarray   BIGINT[];

BEGIN
	IF (iflag = 1) --select Supplier Details
	THEN
		OPEN icursor FOR
		SELECT SUP.sup_id,
			   CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS sup_name,
			   CASE WHEN iregional = true THEN SUP.regional_address1 ELSE SUP.sup_address1 END AS sup_address,
			   CASE WHEN iregional = true THEN SUP.regional_address2 ELSE SUP.sup_address2 END AS sup_place,
			   CASE WHEN iregional = true THEN SUP.regional_address3 ELSE SUP.sup_address3 END AS sup_city,
			   PB.balance AS current_balance, SUP.gst_type, SUP.state_code
			FROM public.suppliers SUP
				 LEFT JOIN LATERAL (
					SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc) END) AS balance
						FROM public.acc_pendings
						WHERE acc_year = iacc_year AND company_id = icompany_id AND ledger_code = ipr_supplier
				) PB ON true
		WHERE SUP.sup_id = ipr_supplier;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--item detail
	THEN		
		IF EXISTS (SELECT 1 FROM public.purchase_details WHERE voucher_no = ipur_voucherno AND item_slno = iitems_count)
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				   PD.item_id, PD.unit_id, ITEM.batch_config, PD.item_eancode, ITEM.allow_negative_stock,
				   UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit,
				   SUM(PD.recd_qty)-SUM(PD.return_qty) AS recd_qty, STOCK.stock,
				   PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
				   array_to_string(ARRAY_AGG(PD.pur_det_id ORDER BY PD.pur_det_id), '#') AS purchase_data,
				   CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					 public.purchase_details PD
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
					 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = PD.item_id AND RATE.unit_id = PD.unit_id
					 INNER JOIN public.units UNIT ON UNIT.unit_id = PD.unit_id
					 LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = PD.item_id AND unit_id = PD.unit_id AND godown_id = RATE.godown_id
					 ) STOCK ON true
				WHERE PD.voucher_no = ipur_voucherno AND PD.item_slno = iitems_count
				GROUP BY PD.item_id, PD.unit_id, ITEM.batch_config, ITEM.item_ename, ITEM.item_tname, ITEM.allow_negative_stock,
						 UNIT.unit_desc, UNIT.unit_weight, PD.tax_perc, PD.cess_perc, PD.cess_unit, STOCK.stock,
						 PD.item_eancode, PD.item_rate, PD.disc_perc, PD.sch_disc_perc, PD.cost_price, PD.max_price,
						 ITEM.service_item, ITEM.item_com_code;
		ELSE
			OPEN icursor FOR
			SELECT ITEM.item_id, ITEM.batch_config, CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				   UNIT.unit_desc, UNIT.unit_weight, RATE.unit_id, TAX.gst_rate AS tax_perc, TAX.cess_perc, TAX.cess_unit,
				   '' AS recd_qty, EAN.ean_code AS item_eancode, RATE.max_price, ITEM.allow_negative_stock,
				   CAST((RATE.cost_price - TAX.cess_unit) / (1+((TAX.gst_rate+TAX.cess_perc)/100)) AS DECIMAL(15, 2)) AS item_rate,
				   STOCK.stock, '' AS disc_perc, '' AS sch_disc_perc, '' AS cost_price, '' AS purchase_data,
				   CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code
				FROM
					public.item_master ITEM
					INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND (CASE WHEN ibags_count != 0 THEN RATE.unit_id = ibags_count ELSE RATE.unit_slno = 0 END)
					INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
					INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
					LEFT JOIN LATERAL (
						SELECT SUM(stock) AS stock
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = RATE.item_id AND unit_id = RATE.unit_id --AND godown_id = RATE.godown_id
					) STOCK ON true
					LEFT JOIN LATERAL (
						SELECT ean_code FROM public.ean_codes WHERE item_id = RATE.item_id AND item_unit = RATE.unit_id LIMIT 1
					) EAN ON true
				WHERE ITEM.item_id = iitems_count;
		END IF;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--select barcode
	THEN
		IF (ipur_voucherno = 0)
		THEN
			OPEN icursor FOR
			SELECT EAN.item_id, EAN.item_unit, ITEM.status, ITEM.item_status
				FROM ean_codes EAN
					 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
				WHERE EAN.status = true AND lower(EAN.ean_code) = lower(icash_type) AND ITEM.item_comp_id IN (0, icompany_id);
		ELSE
			OPEN icursor FOR
			SELECT PD.item_slno AS item_id, '' AS item_unit
				FROM sale_details PD
					 INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE PD.voucher_no = ipur_voucherno AND PD.status = true AND lower(PD.item_eancode) = lower(icash_type);
		END IF;
		RETURN NEXT icursor;

	ELSIF (iflag = 4) --insert
	THEN
		otherstate = (SELECT CASE WHEN SUP.state_code = COMP.state_code THEN false ELSE true END FROM companys COMP, suppliers SUP WHERE COMP.comp_id = icompany_id AND SUP.sup_id = ipr_supplier);		
		godownid = (SELECT CASE WHEN (conf_value = 'No' OR ireturn_type = 'Outward') THEN MIN(godown_id) END FROM godowns, configs WHERE conf_id = 14 AND default_godown = true GROUP BY conf_value);
		
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 4);
			ipr_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 4), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 4, ivoucher_no, voucherslno, ipr_date::date,						
						ipr_refno, iinvoice_date, iinvoice_no, ipr_payable, ipr_supplier, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			--data log history
			SELECT public.faudit_log(iflag=>2, ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no) INTO source_json;
			
			UPDATE public.purchase_details
				SET return_qty = (purchase_details.return_qty - PRD.return_qty)
				FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
				WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
			UPDATE public.stocks
				SET stock = (stock - DLVRY.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;
				
			UPDATE public.gate_inward_dtl
				SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
				FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
				WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
			UPDATE public.gate_inward
				SET gatinv_completed = false
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT outward_no FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);
					
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.purchase_return WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = ipr_date, bill_date = iinvoice_date, bill_refno = ipr_refno,
					bill_amount = ipr_payable, ledger_code = ipr_supplier, user_id = iuser_id,
					counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		FOREACH ixml in array xpath('//VoucherList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			INSERT INTO public.acc_vouchers(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, bill_date,
				bill_refno, voucher_slno, voucher_crdr, ledger_code, opp_ledger_code, amount, voucher_scr,
				remarks, status, session_id)
				VALUES (ivoucher_no, iacc_year, icompany_id, 4, ipr_date, ipr_refno, ipr_date,
					   ipr_refno, null, (xpath('//voucher_crdr/text()', ixml))[1],
					   ((xpath('//ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//opp_ledger_code/text()', ixml))[1]::text)::integer,
					   ((xpath('//amount/text()', ixml))[1]::text)::numeric, 'Y',
					   (xpath('//remarks/text()', ixml))[1], true, null);
		END LOOP;
		
		IF (icash_type != 'Return Cash')
		THEN
			amount = ipr_payable;
		END IF;

		IF (icash_type = 'Adjust Balance' AND amount > 0)
		THEN
			FOR temprow IN
				SELECT
					origin_voucher, sum(case when trans_type = 'R' then -payable else (payable + volume_disc) end) AS balance
					FROM public.acc_pendings
					WHERE acc_year = iacc_year AND ledger_code = ipr_supplier AND company_id = icompany_id
					GROUP BY origin_voucher
					HAVING sum(case when trans_type = 'R' then -payable else (payable + volume_disc) end) > 0
					ORDER BY (origin_voucher = ipur_voucherno) DESC
			LOOP
				IF (amount <= temprow.balance)
				THEN
					adjamount = amount;
					amount = 0;
				ELSE
					adjamount = temprow.balance;
					amount = (amount - temprow.balance);
				END IF;
				
				INSERT INTO public.acc_pendings(
					voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
					trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
					bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
					remarks, status, user_id, acc_refno)
					(SELECT
					 	ivoucher_no, acc_year, company_id, 4, ipr_date, voucher_refno, user_refno, 'P', 0, 'P', 'Dr',
					 	'Purchase Return', origin_voucher, ledger_code, 100055, bill_date, bill_refno, due_date,
					 	bill_amount, -adjamount, 0, true, iremarks, true, iuser_id, ipr_refno
					 	FROM public.acc_pendings
					 	WHERE acc_year = iacc_year AND origin_voucher = temprow.origin_voucher AND cr_dr = 'Cr');
				EXIT WHEN amount = 0;
			END LOOP;
		END IF;
		
		IF (amount > 0)
		THEN
			INSERT INTO public.acc_pendings(
				voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				trans_type, on_acc_no, paid_flag, cr_dr, pay_mode, origin_voucher, ledger_code, opp_ledger_code,
				bill_date, bill_refno, due_date, bill_amount, payable, volume_disc, is_voucher_entry,
				remarks, status, user_id, acc_refno)
				VALUES (ivoucher_no, iacc_year, icompany_id, 4, ipr_date, ipr_refno, '',
						'R', 1, 'P', 'Cr', 'Purchase Return', ivoucher_no, ipr_supplier, 100055,
						ipr_date, ipr_refno, ipr_date, amount, amount, 0, true,
						iremarks, true, iuser_id, ipr_refno);
		END IF;
		
		INSERT INTO public.purchase_return(
			voucher_no, acc_year, company_id, pr_date, pr_refno, pr_supplier, cash_type, pur_voucherno,
			invoice_no, invoice_date, shipped_by, vehicle_no, employee_id, supervisor_id, items_count,
			bags_count, item_disc_amt, gross_amt, tax_amount, cess_amount, freight_amount, loading_amount,
			less_perc, less_amount, cdaffect_tax, pr_others, pr_roundoff, pr_payable, remarks, status, user_id,
			counter, session_id, return_type)
			VALUES (ivoucher_no, iacc_year, icompany_id, ipr_date, ipr_refno, ipr_supplier, icash_type,
					ipur_voucherno, iinvoice_no, iinvoice_date, ishipped_by, ivehicle_no, string_to_array(iemployee_id, ',')::int[],
					isupervisor_id, iitems_count, ibags_count, iitem_disc_amt, igross_amt, itax_amount,
					icess_amount, ifreight_amount, iloading_amount, iless_perc, iless_amount, icdaffect_tax,
					ipr_others, ipr_roundoff, ipr_payable, iremarks, true, iuser_id, icounter, null, ireturn_type)
					RETURNING pr_id INTO returnid;
					
		--data log history
		IF (source_json is not null) THEN
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ipr_refno, ioriginal_record=>source_json, iuser_id=>iuser_id);					
		END IF;
					
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				returnqty = ((xpath('//item_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				SELECT case when STOCK.stock_id = '' then array[max_stockid] else string_to_array(STOCK.stock_id, ',')::int[] END
					INTO stkarray
					FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id, max(stock_id order by stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  godown_id = (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END) AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END) STOCK;
				
				IF (ireturn_type = 'Outward') THEN
					SELECT array[max(stock_id)] INTO stkarray FROM public.stocks WHERE acc_year = iacc_year;
				END IF;
				
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						VALUES (ivoucher_no, iacc_year, ipr_date, icompany_id, 'Purchase return',
								(xpath('//item_eancode/text()', ixml))[1],
								(CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END),
								((xpath('//item_id/text()', ixml))[1]::text)::integer,
								((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
								((xpath('//return_price/text()', ixml))[1]::text)::numeric, 
								((xpath('//return_price/text()', ixml))[1]::text)::numeric,
								((xpath('//max_price/text()', ixml))[1]::text)::numeric, 
							    (SELECT cost_wot FROM public.item_unit_rates WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer), 0)
								RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;
				
				FOR temprow IN
        			SELECT CASE WHEN ireturn_type = 'Outward' THEN 999999.99 ELSE stock END AS stock,
						   CASE WHEN ireturn_type = 'Outward' THEN 0 ELSE stock_id END AS stock_id,
						   CASE WHEN ireturn_type = 'Outward' THEN '' ELSE batch_no END AS batch_no,
						   CASE WHEN ireturn_type = 'Outward' THEN '' ELSE serial_no END AS serial_no,
						   CASE WHEN ireturn_type = 'Outward' THEN '2000/01/01' ELSE batch_date END AS batch_date,
						   CASE WHEN ireturn_type = 'Outward' THEN '2000/01/01' ELSE expiry_date END AS expiry_date,
						   CASE WHEN ireturn_type = 'Outward' THEN 0 ELSE pur_price_wot END AS pur_price_wot
						FROM public.stocks
						WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (returnqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = returnqty;
						returnqty = 0;
					ELSE
						balanceqty = temprow.stock;
						returnqty = returnqty - temprow.stock;
					END IF;
							
					INSERT INTO public.purchase_return_details(
						voucher_no, acc_year, pr_id, pur_det_id, item_slno, item_eancode, item_id, unit_id,
						item_weight, godown_id, stock_id, stock_qty, batch_no, serial_no, batch_date, expiry_date,
						pur_qty, pr_qty, pr_rate, disc_perc, disc_amt, gross_amt, tax_perc, tax_amt, cgst_perc,
						cgst_amount, sgst_perc, sgst_amount, igst_perc, igst_amount, cess_perc, cess_unit,
						cess_amount, net_amount, less_perc, less_amount, return_price, pur_price, max_price,
						remarks, status, sch_perc, sch_amt, free_qty, outward_no, outward_qty, pur_price_wot)
						VALUES (ivoucher_no, iacc_year, returnid, ((xpath('//pur_det_id/text()', ixml))[1]::text)::integer,
							   ((xpath('//item_slno/text()', ixml))[1]::text)::integer, (xpath('//item_eancode/text()', ixml))[1],
							   ((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
							   ((xpath('//item_weight/text()', ixml))[1]::text)::numeric, (CASE WHEN godownid > 0 THEN godownid ELSE ((xpath('//godown_id/text()', batchxml))[1]::text)::integer END),
							   temprow.stock_id, ((xpath('//stock_qty/text()', ixml))[1]::text)::numeric,
							   temprow.batch_no, temprow.serial_no, temprow.batch_date, temprow.expiry_date,
							   ((xpath('//pur_qty/text()', ixml))[1]::text)::numeric,
							   balanceqty, ((xpath('//pr_rate/text()', ixml))[1]::text)::numeric,
							   ((xpath('//disc_perc/text()', ixml))[1]::text)::numeric, ((xpath('//disc_amt/text()', ixml))[1]::text)::numeric,
						       ((xpath('//gross_amt/text()', ixml))[1]::text)::numeric,
							   ((xpath('//tax_perc/text()', ixml))[1]::text)::numeric, ((xpath('//tax_amt/text()', ixml))[1]::text)::numeric,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_perc/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,2) END,
							   CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//tax_perc/text()', ixml))[1]::text)::numeric END,
							   CASE WHEN otherstate = false THEN 0 ELSE ((xpath('//tax_amt/text()', ixml))[1]::text)::numeric END,
							   ((xpath('//cess_perc/text()', ixml))[1]::text)::numeric, ((xpath('//cess_unit/text()', ixml))[1]::text)::numeric,
							   ((xpath('//cess_amount/text()', ixml))[1]::text)::numeric, ((xpath('//net_amount/text()', ixml))[1]::text)::numeric,
							   ((xpath('//less_perc/text()', ixml))[1]::text)::numeric,((xpath('//less_amount/text()', ixml))[1]::text)::numeric,
							   ((xpath('//return_price/text()', ixml))[1]::text)::numeric, ((xpath('//pur_price/text()', ixml))[1]::text)::numeric,
							   ((xpath('//max_price/text()', ixml))[1]::text)::numeric, (xpath('//remarks/text()', ixml))[1], true,
							   ((xpath('//sch_perc/text()', ixml))[1]::text)::numeric, ((xpath('//sch_amt/text()', ixml))[1]::text)::numeric,
							   ((xpath('//free_qty/text()', ixml))[1]::text)::numeric, ((xpath('//outward_no/text()', ixml))[1]::text)::bigint,
							   ((xpath('//outward_qty/text()', ixml))[1]::text)::numeric, temprow.pur_price_wot);
					EXIT WHEN returnqty = 0;
				END LOOP;
			END LOOP;
			
			INSERT INTO public.voucher_taxlog(
				tax_tra_date, tax_acc_year, tax_vch_code, tax_vch_no, tax_company_id, tax_ldgr_code,
				--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
				tax_cerdit_type, --tax_inv_type, tax_doc_type,
				tax_inv_no, tax_inv_date, tax_vch_date, tax_vch_refno, tax_note_no, tax_note_date, tax_note_reason, tax_rev_chrg,
				tax_taxable_val, tax_rate, tax_cgst_val, tax_sgst_val, tax_igst_val, tax_cess_val, tax_inv_val,
				tax_row_slno, tax_item_id, tax_unit_id, tax_item_qty, tax_hsnno, tax_service_item, tax_status)
				VALUES (NOW(), iacc_year, 4, ivoucher_no, icompany_id, ipr_supplier,
						--tax_ldgr_name, tax_ldgr_gstin, tax_ldgr_ecomm_gstin, tax_gst_type, tax_stcd,
						-1, --tax_inv_type, tax_doc_type,
						iinvoice_no, iinvoice_date, ipr_date, ipr_refno, ipr_refno, ipr_date, null, 'N',
						((xpath('//gross_amt/text()', ixml))[1]::text)::numeric,
						((xpath('//tax_perc/text()', ixml))[1]::text)::numeric,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = true THEN 0 ELSE ROUND(((((xpath('//tax_amt/text()', ixml))[1]::text)::numeric)/2)::numeric,12) END,
						CASE WHEN otherstate = false THEN 0 ELSE ROUND(((xpath('//tax_amt/text()', ixml))[1]::text)::numeric,12) END,
						((xpath('//cess_amount/text()', ixml))[1]::text)::numeric, ipr_payable,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//tax_item_qty/text()', ixml))[1]::text)::numeric,
						(xpath('//item_hsnno/text()', ixml))[1]::text,
						(xpath('//service_item/text()', ixml))[1]::text, true);
		END LOOP;				
			
		UPDATE public.purchase_details
			SET return_qty = (purchase_details.return_qty + PRD.return_qty)
			FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
			WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
		UPDATE public.stocks
			SET stock = (stock - PRD.return_qty)
			FROM (SELECT PR.stock_id, SUM(PR.pr_qty) AS return_qty
				  	FROM public.purchase_return_details PR
				  		 INNER JOIN public.item_master ITM ON ITM.item_id = PR.item_id
				  	WHERE PR.acc_year = iacc_year AND PR.voucher_no = ivoucher_no AND ITM.service_item = false
				  	GROUP BY PR.stock_id) PRD
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = PRD.stock_id;
			
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, ipr_date, ipr_date, icompany_id, 4, ipr_refno, iinvoice_no,
			 	PRD.stock_id, PRD.godown_id, PRD.item_id, PRD.unit_id, -PRD.pr_qty, STK.cost_price,
			 	STK.cost_price, STK.pur_price_wot, PRD.batch_no
				FROM
			 		public.purchase_return_details PRD
			 		INNER JOIN public.item_master ITEM ON ITEM.item_id = PRD.item_id
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PRD.stock_id
				WHERE
					PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no AND ITEM.service_item = false);
					
		FOR temprow IN
			SELECT PD.pr_det_id, PD.outward_no, PD.item_id, PD.unit_id, PD.pr_qty, ITEM.item_ename
				FROM public.purchase_return_details PD
					 INNER JOIN public.item_master ITEM ON ITEM.item_id = PD.item_id
				WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND PD.status = true AND PD.outward_no > 0
		LOOP
			returnqty = temprow.pr_qty;
			balanceqty = 0;
			
			FOR tempstkrec IN
        		SELECT inwdtl_det_id, inwdtl_godown_id, SUM(inwdtl_qty+inwdtl_adj_qty) AS stock FROM public.gate_inward_dtl WHERE inwdtl_acc_year = iacc_year AND inwdtl_voucher_no = temprow.outward_no AND inwdtl_item_id = temprow.item_id AND inwdtl_unit_id = temprow.unit_id GROUP BY inwdtl_det_id, inwdtl_godown_id HAVING SUM(inwdtl_qty+inwdtl_adj_qty) > 0
			LOOP
				IF (returnqty <= tempstkrec.stock)
				THEN
					balanceqty = returnqty;
					returnqty = 0;
				ELSE
					balanceqty = tempstkrec.stock;
					returnqty = returnqty - tempstkrec.stock;
				END IF;
					
				UPDATE public.gate_inward_dtl
					SET inwdtl_adj_qty = (inwdtl_adj_qty - balanceqty),
						inwdtl_completed = CASE WHEN (inwdtl_qty + inwdtl_adj_qty - balanceqty) = 0 THEN true ELSE false END
					WHERE inwdtl_acc_year = iacc_year AND inwdtl_det_id = tempstkrec.inwdtl_det_id;
						
				INSERT INTO public.gate_inward_postings(
					post_date, post_acc_year, post_company_id, post_pur_voucher_no, post_pur_det_id, post_pur_godown_id, post_inw_voucher_no, post_inw_det_id, post_inw_qty)
					VALUES (NOW(), iacc_year, icompany_id, ivoucher_no, temprow.pr_det_id, tempstkrec.inwdtl_godown_id,
							temprow.outward_no, tempstkrec.inwdtl_det_id, -balanceqty);
				EXIT WHEN returnqty = 0;
			END LOOP;
				
			IF (returnqty > 0)
			THEN
				RAISE EXCEPTION  '% ==> outward qty is not sufficient to make purchase return', returnqty;
				RETURN;
			END IF;		
		END LOOP;
		
		UPDATE public.gate_inward
			SET gatinv_completed = CASE WHEN AA.status = 0 THEN true ELSE false END
			FROM (SELECT INW.inwdtl_voucher_no, count(*) filter (where INW.inwdtl_completed = false) AS status
				  	FROM public.purchase_return_details PD
				  		 INNER JOIN public.gate_inward_dtl INW ON INW.inwdtl_voucher_no = PD.outward_no
				  	WHERE PD.acc_year = iacc_year AND PD.voucher_no = ivoucher_no AND INW.inwdtl_acc_year = iacc_year
				 	GROUP BY INW.inwdtl_voucher_no) AA
				WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no = AA.inwdtl_voucher_no;
				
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
		
	--ACCOUNT PENDING VERIFICATION
	/*IF NOT EXISTS (SELECT 1 FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND payable = ipayable_amt AND ibill_type = 'Credit')
	THEN
		RAISE EXCEPTION  'ACCOUNT PENDING INSERT NOT FOUND';
		RETURN;
	END IF;*/
		
	--STOCK DATA VERIFICATION
	SELECT SUM(DTL.pr_qty) INTo ibags_count
		FROM public.purchase_return_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
		
	SELECT SUM(-DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;		
		
	IF (ibags_count != igross_amt)
	THEN
		RAISE EXCEPTION  'Return Qty: %, Delivery Qty: %', ibags_count, igross_amt;
		RETURN;
	END IF;				
					
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, ipr_refno AS pr_refno;
	RETURN NEXT icursor;

	ELSIF (iflag = 5)	--select purchase return
	THEN
		OPEN icursor FOR
		SELECT
			PR.*, CASE WHEN iregional = true THEN SUP.regional_name ELSE SUP.sup_name END AS sup_name,
			(SELECT ARRAY_TO_STRING(ARRAY_AGG(emp_name), ',') FROM employee_master WHERE emp_id = ANY(PR.employee_id)) AS employee_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = PR.supervisor_id) AS supervisor_name
			FROM public.purchase_return PR
				 INNER JOIN public.suppliers SUP ON SUP.sup_id = PR.pr_supplier
			WHERE PR.acc_year = iacc_year AND PR.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 6)	--Select Return Details
	THEN
		OPEN icursor FOR
		SELECT
			PRD.item_eancode, PRD.item_id, PRD.unit_id, PRD.item_weight,
			PRD.stock_qty, PRD.pur_qty, SUM(PRD.pr_qty) AS pr_qty, SUM(PRD.free_qty) AS free_qty,
			PRD.pr_rate, PRD.disc_perc, PRD.disc_amt, PRD.sch_perc, PRD.sch_amt,
			PRD.gross_amt, PRD.tax_perc, PRD.tax_amt, PRD.cess_perc, PRD.cess_unit, PRD.cess_amount,
			PRD.net_amount, PRD.return_price, PRD.pur_det_id, PRD.pur_price, PRD.remarks, PRD.max_price,
			PRD.less_perc, PRD.less_amount, UNIT.unit_desc, ITEM.batch_config, ITEM.allow_negative_stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item, ITEM.item_com_code,
			PRD.outward_no, PRD.outward_qty
			FROM
				purchase_return_details PRD
				INNER JOIN item_master ITEM ON ITEM.item_id = PRD.item_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRD.unit_id
				INNER JOIN godowns GDN ON GDN.godown_id = PRD.godown_id
			WHERE
				PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no
			GROUP BY
				PRD.item_eancode, PRD.item_id, PRD.unit_id, PRD.item_weight, PRD.sch_perc, PRD.sch_amt,
				PRD.stock_qty, PRD.pur_qty, PRD.pr_rate, PRD.disc_perc, PRD.disc_amt, PRD.item_slno,
				PRD.gross_amt, PRD.tax_perc, PRD.tax_amt, PRD.cess_perc, PRD.cess_unit, PRD.cess_amount,
				PRD.net_amount, PRD.return_price, PRD.pur_det_id, PRD.pur_price, PRD.remarks, PRD.max_price,
				ITEM.batch_config, ITEM.item_tname,ITEM.item_ename, UNIT.unit_desc, ITEM.allow_negative_stock,
				PRD.less_perc, PRD.less_amount, ITEM.service_item, ITEM.item_com_code, PRD.outward_no, PRD.outward_qty
			ORDER BY
				PRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--select batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, PRD.batch_no, PRD.serial_no, PRD.batch_date, PRD.expiry_date,
			PRD.godown_id, PRD.unit_id, UNIT.unit_desc, SUM(PRD.pr_qty) AS pr_qty, SUM(PRD.free_qty) AS free_qty,
			PRD.item_slno, SUM(STK.stock+PRD.pr_qty) AS stock
			FROM
				purchase_return_details PRD
				INNER JOIN godowns GDN ON GDN.godown_id = PRD.godown_id
				INNER JOIN units UNIT ON UNIT.unit_id = PRD.unit_id
				INNER JOIN stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = PRD.stock_id
			WHERE
				PRD.acc_year = iacc_year AND PRD.voucher_no = ivoucher_no
			GROUP BY
				GDN.godown_name, PRD.batch_no, PRD.serial_no, PRD.batch_date, PRD.expiry_date,
				PRD.godown_id, PRD.unit_id, UNIT.unit_desc, PRD.item_slno
			ORDER BY
				PRD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--delete return
	THEN
		UPDATE public.stocks
			SET stock = (stock - DLVRY.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;
			
		UPDATE public.purchase_details
			SET return_qty = (purchase_details.return_qty - PRD.return_qty)
			FROM (SELECT pur_det_id, SUM(pr_qty) AS return_qty FROM purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY pur_det_id) PRD
			WHERE purchase_details.pur_det_id = PRD.pur_det_id;
			
		UPDATE public.gate_inward_dtl
			SET inwdtl_adj_qty = (inwdtl_adj_qty - post.qty), inwdtl_completed = false
			FROM (SELECT post_inw_det_id, sum(post_inw_qty) AS qty FROM public.gate_inward_postings WHERE post_acc_year = iacc_year AND post_pur_voucher_no = ivoucher_no GROUP BY post_inw_det_id) post
			WHERE gate_inward_dtl.inwdtl_acc_year = iacc_year AND gate_inward_dtl.inwdtl_det_id = post.post_inw_det_id;
				
		UPDATE public.gate_inward
			SET gatinv_completed = false
			WHERE gatinv_acc_year = iacc_year AND gatinv_voucher_no IN (SELECT outward_no FROM public.purchase_return_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND status = true);			
				
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.voucher_taxlog WHERE tax_acc_year = iacc_year AND tax_vch_no = ivoucher_no;
		
		INSERT INTO public.deleted_transactions(
			acc_year, voucher_no, voucher_type, voucher_date, voucher_refno, voucher_amount, ledger_code, deleted_date, deleted_remarks, created_user, deleted_user)
			(SELECT acc_year, voucher_no, 4, pr_date, pr_refno, pr_payable, pr_supplier, current_date, iremarks, user_id, iuser_id
				FROM purchase_return
			 	WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		
		UPDATE purchase_return_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE purchase_return SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING pr_refno INTO ipr_refno;
		UPDATE acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>19, iacc_year=>iacc_year, ilog_keyno=>ivoucher_no, ilog_keyname=>ipr_refno, iuser_id=>iuser_id);

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 9)	--select invoice detail
	THEN
		OPEN icursor FOR
		SELECT
			PUR.pur_supplier, PUR.company_id, PUR.invoice_no, PUR.invoice_date, PUR.payable_amt, PUR.cash_disc_perc
			FROM purchases PUR
			WHERE PUR.voucher_no = ipur_voucherno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)	--select purchased items
	THEN
		OPEN icursor FOR		
		SELECT
			ITEM.item_id, ITEM.batch_config, CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			UOM.unit_desc, UOM.unit_weight, PD.unit_id, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PD.pur_price_wot, SUM(PD.recd_qty) AS recd_qty, SUM(PD.free_qty) AS free_qty,
			PD.item_rate, PD.disc_perc, PD.sch_disc_perc, ITEM.allow_negative_stock,
			PD.item_eancode, PD.max_price, PD.cost_price, PD.item_slno, SUM(STK.stock) AS stock,
			array_to_string(ARRAY_AGG(PD.pur_det_id ORDER BY PD.pur_det_id), '#') AS purchase_data
			FROM
				purchase_details PD
				INNER JOIN item_master ITEM ON ITEM.item_id = PD.item_id
				INNER JOIN units UOM ON UOM.unit_id = PD.unit_id
				INNER JOIN item_tax_master TAX ON TAX.tax_id = ITEM.tax_id
				INNER JOIN stocks STK ON STK.pur_data = PD.pur_det_id
			WHERE
				PD.voucher_no = ipur_voucherno AND PD.status = true AND
				CASE WHEN ipr_refno != '' THEN PD.item_id = ANY(string_to_array(ipr_refno, ',')::int[]) ELSE PD.status = true END
			GROUP BY
				ITEM.item_id, ITEM.batch_config, ITEM.item_ename, ITEM.item_tname, UOM.unit_desc,
				UOM.unit_weight, PD.unit_id, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, PD.pur_price_wot, PD.cost_price,
				PD.item_eancode, PD.max_price, PD.item_slno, PD.item_rate, PD.disc_perc, PD.sch_disc_perc,
				PD.freight_chrg, PD.loading_chrg, ITEM.allow_negative_stock
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;
				
	ELSIF (iflag = 11)	--select purchased batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, PD.batch_no, PD.serial_no, PD.batch_date, PD.expiry_date,
			PD.godown_id, PD.unit_id, UNIT.unit_desc, PD.recd_qty, PD.free_qty, PD.item_slno,
			STK.stock_id, STK.stock
			FROM
				purchase_details PD
				INNER JOIN godowns GDN ON GDN.godown_id = PD.godown_id
				INNER JOIN units UNIT ON UNIT.unit_id = PD.unit_id
				INNER JOIN stocks STK ON STK.pur_data = PD.pur_det_id
			WHERE
				PD.voucher_no = ipur_voucherno AND PD.status = true AND CASE WHEN ipr_refno != '' THEN PD.item_id = ANY(string_to_array(ipr_refno, ',')::int[])  ELSE PD.status = true END
			ORDER BY
				PD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	----Existence of Adjustment
	THEN
		OPEN icursor FOR
		SELECT acc_refno, -payable AS payable, voucher_date FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no != ivoucher_no AND origin_voucher = ivoucher_no AND cr_dr = 'Dr' LIMIT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;
	

DROP FUNCTION public.fsplit_stock;

CREATE OR REPLACE FUNCTION public.fsplit_stock(
	iflag integer,
	ivoucher_no bigint DEFAULT NULL::bigint,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	isplit_refno character varying DEFAULT NULL::character varying,
	isplit_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	igodown_id integer DEFAULT NULL::integer,
	iitem_id integer DEFAULT NULL::integer,
	ifrom_unit integer DEFAULT NULL::integer,
	ito_unit integer DEFAULT NULL::integer,
	isplit_qty numeric DEFAULT NULL::numeric,
	ioutput_qty numeric DEFAULT NULL::numeric,
	iconversion_factor numeric DEFAULT NULL::numeric,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor      REFCURSOR DEFAULT 'cursor';
DECLARE voucherslno  BIGINT;
DECLARE inputunit    INT;
DECLARE outputunit   INT;

DECLARE stkarray     BIGINT[];
DECLARE saleqty      NUMERIC DEFAULT 0;
DECLARE balanceqty   NUMERIC DEFAULT 0;
DECLARE temprow      RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
--		IF NOT EXISTS(SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no) 
--		THEN
			voucherslno = (SELECT COALESCE(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = 16);
			isplit_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 16), '-', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, 16, ivoucher_no, voucherslno, isplit_date::date,
						isplit_refno, isplit_date, isplit_refno, 0, 100134, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
						
			SELECT CASE WHEN STOCK.stock_id = '' THEN array[max_stockid] ELSE string_to_array(STOCK.stock_id, ',')::int[] END
				INTO stkarray
				FROM (SELECT array_to_string(array_agg(case when stock > 0 then stock_id end order by stock_date), ',') AS stock_id,
					  		 MAX(stock_id ORDER BY stock_date) AS max_stockid
						FROM public.stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND godown_id = igodown_id AND item_id = iitem_id AND unit_id = ifrom_unit) STOCK;
								  
			IF (stkarray is null)
			THEN
				INSERT INTO public.stocks
					(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
					godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
					(SELECT ivoucher_no, iacc_year, isplit_date, icompany_id, 'Opn', null,
							igodown_id, iitem_id, ifrom_unit, 0, cost_price,  sales_pricea, max_price, cost_wot, 0
					 	FROM public.item_unit_rates WHERE item_id = iitem_id AND unit_id = ifrom_unit)
						RETURNING ARRAY[stock_id] INTO stkarray;
			END IF;
							
			saleqty = isplit_qty;
			balanceqty = 0;						
						
			FOR temprow IN
        		SELECT * FROM public.stocks WHERE acc_year = iacc_year AND stock_id = ANY(stkarray) ORDER BY stock_date
    		LOOP
				IF (saleqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
				THEN
					balanceqty = saleqty;
					saleqty = 0;
				ELSE
					balanceqty = temprow.stock;
					saleqty = saleqty - temprow.stock;
				END IF;
					
				INSERT INTO public.split_stock(
					acc_year, voucher_no, company_id, split_date, split_refno, godown_id, item_id,
					from_unit, split_qty, conversion_factor, to_unit, output_qty, stock_id, cost_price, cost_wot,
					max_price, user_id, status)
					VALUES (iacc_year, ivoucher_no, icompany_id, isplit_date, isplit_refno, igodown_id,
							iitem_id, ifrom_unit, balanceqty, iconversion_factor, ito_unit, ioutput_qty,
							temprow.stock_id, temprow.cost_price, temprow.pur_price_wot, temprow.max_price, iuser_id, true);
				EXIT WHEN saleqty = 0;
			END LOOP;
			
			UPDATE public.stocks
				SET stock = (stock - SAL.item_qty)
				FROM (SELECT stock_id, SUM(split_qty) AS item_qty FROM public.split_stock WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
			
			INSERT INTO public.delivery
				(voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			 	stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)			
				(SELECT
				 	ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, isplit_refno,
			 		STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, -SD.split_qty, STK.cost_price,
				 	STK.cost_price, STK.pur_price_wot, STK.batch_no
			 		FROM public.split_stock SD
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SD.stock_id
			 		WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no);
					
			INSERT INTO public.stocks(
				voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
				item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
				pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)
				(SELECT
			 		ivoucher_no, iacc_year, isplit_date, icompany_id, SPLT.split_id, isplit_refno,
			 		null, SPLT.godown_id, SPLT.item_id, SPLT.to_unit, (SPLT.split_qty*SPLT.conversion_factor), (SPLT.cost_price/SPLT.conversion_factor)::DECIMAL(15,2),
			 		0, 0, 0, SPLT.max_price, 0, (SPLT.cost_wot/SPLT.conversion_factor)::DECIMAL(15,2), STK.batch_date,
				 	STK.batch_no, STK.serial_no, STK.expiry_date, null, (SPLT.split_qty*SPLT.conversion_factor)
			 		FROM public.split_stock SPLT
				 		 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = SPLT.stock_id
					WHERE SPLT.acc_year = iacc_year AND SPLT.voucher_no = ivoucher_no);

			INSERT INTO public.delivery(
				voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
				stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
				(SELECT
					ivoucher_no, iacc_year, isplit_date, isplit_date, icompany_id, 16, isplit_refno, 
			 		isplit_refno, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 		STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 		FROM public.split_stock STD
			 			 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = STD.split_id AND STK.voucher_no = STD.voucher_no
			 		WHERE STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no);													   
		--END IF;
		
		--STOCK DATA VERIFICATION
		SELECT SUM(-DTL.split_qty + (DTL.split_qty*DTL.conversion_factor)) INTO isplit_qty -- DTL.output_qty
			FROM public.split_stock DTL
			WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
		SELECT SUM(DEL.item_qty) INTO ioutput_qty
			FROM public.delivery DEL
			WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;	
			
		IF (isplit_qty != ioutput_qty)
		THEN
			RAISE EXCEPTION  'Split Qty: %, Delivery Qty: %', isplit_qty, ioutput_qty;
			RETURN;
		END IF;
													   
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
		IF (iregional)
		THEN
			CLOSE icursor;
		END IF;
			
														
	ELSIF (iflag = 4) --select unit of measure
	THEN 
		OPEN icursor FOR
		SELECT RATE.unit_id, UNIT.unit_desc
			FROM public.item_unit_rates RATE
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
			WHERE RATE.item_id = ivoucher_no
			ORDER BY RATE.unit_slno DESC;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5)	--godowns
	THEN
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE godown_active = 'Y' AND split_stock = true;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--factor
	THEN		
		SELECT unit_slno INTO inputUnit  FROM public.item_unit_rates WHERE item_id = ivoucher_no AND unit_id = iuser_id;
		SELECT unit_slno INTO outputUnit FROM public.item_unit_rates WHERE item_id = ivoucher_no AND unit_id = icompany_id;
		isplit_qty := 1;

		IF (outputUnit > inputUnit)
		THEN
			FOR temprow IN
				SELECT child_conversion, 0 AS calc_method FROM public.item_unit_rates WHERE item_id = ivoucher_no AND unit_slno BETWEEN inputUnit+1 AND outputUnit ORDER BY unit_slno ASC
			LOOP
				isplit_qty = isplit_qty * temprow.child_conversion;
			END LOOP;
			
			OPEN icursor FOR	
			SELECT isplit_qty AS split_qty;
			RETURN NEXT icursor;
		ELSE
			FOR temprow IN
				SELECT child_conversion, 1 AS calc_method FROM public.item_unit_rates WHERE item_id = ivoucher_no AND unit_slno BETWEEN outputUnit+1 AND inputUnit ORDER BY unit_slno DESC
			LOOP
				isplit_qty = isplit_qty / temprow.child_conversion;
			END LOOP;
			
			OPEN icursor FOR
			SELECT isplit_qty AS split_qty;
			RETURN NEXT icursor;
		END IF;		

	ELSIF (iflag = 7)	--stock detail
	THEN
		OPEN icursor FOR
		SELECT SUM(stock) AS total_stock
			FROM public.stocks
			WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = iitem_id AND unit_id = ifrom_unit AND godown_id = igodown_id;
		RETURN NEXT icursor;
	END IF;

END;
$BODY$;


DROP FUNCTION public.fstock_transfer;

CREATE OR REPLACE FUNCTION public.fstock_transfer(
	iflag integer,
	iacc_year character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	ivoucher_code integer DEFAULT NULL::integer,
	itransfer_no character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	itransfer_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iitems_count integer DEFAULT NULL::integer,
	ibags_count numeric DEFAULT NULL::numeric,
	itotal_weight numeric DEFAULT NULL::numeric,
	itotal_value numeric DEFAULT NULL::numeric,
	ienable_loading boolean DEFAULT NULL::boolean,
	iload_loadmanid character varying DEFAULT NULL::character varying,
	iload_driverid character varying DEFAULT NULL::character varying,
	iload_vehicleid character varying DEFAULT NULL::character varying,
	iload_supervisorid character varying DEFAULT NULL::character varying,
	iloading_charge numeric DEFAULT NULL::numeric,
	iunload_date timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ienable_unloading boolean DEFAULT NULL::boolean,
	iunload_loadmanid character varying DEFAULT NULL::character varying,
	iunload_supervisorid character varying DEFAULT NULL::character varying,
	iunloading_charge numeric DEFAULT NULL::numeric,
	iregional boolean DEFAULT NULL::boolean,
	iremarks text DEFAULT NULL::text,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	idetailxml character varying DEFAULT NULL::character varying,
	iledger_code integer DEFAULT NULL::integer)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor     REFCURSOR DEFAULT 'cursor';
DECLARE transferid  BIGINT;
DECLARE voucherslno BIGINT;
DECLARE ixml        XML;
DECLARE batchxml    XML;

DECLARE temprow     RECORD;
DECLARE stkarray    BIGINT[];
DECLARE transferqty NUMERIC DEFAULT 0;
DECLARE balanceqty  NUMERIC DEFAULT 0;

BEGIN
	IF (iflag = 1)	--item detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_id, ITEM.batch_config, RATE.max_price, UNIT.unit_weight, ITEM.item_tname, ITEM.item_ename,
			CASE WHEN ITEM.add_cooly THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
			RATE.unit_id, RATE.cost_price, RATE.sales_pricea, UNIT.unit_desc, ITEM.allow_negative_stock,
			STK.stock, STK.godown_id, STK.godown_name
			FROM public.item_master ITEM
				 INNER JOIN public.item_unit_rates RATE ON RATE.item_id = ITEM.item_id
				 INNER JOIN public.units UNIT ON UNIT.unit_id = RATE.unit_id
				 LEFT JOIN LATERAL (
					SELECT SUM(STK.stock) AS stock, GDN.godown_id, GDN.godown_name
						FROM public.stocks STK
							 INNER JOIN public.godowns GDN ON GDN.godown_id = STK.godown_id
						WHERE STK.acc_year = iacc_year AND STK.company_id = icompany_id AND
							  STK.item_id = RATE.item_id AND STK.unit_id = RATE.unit_id AND
							  STK.godown_id = CASE WHEN ivoucher_code > 0 THEN ivoucher_code ELSE RATE.godown_id END
						GROUP BY GDN.godown_id, GDN.godown_name
				) STK ON true
			WHERE
				ITEM.item_id = ivoucher_no AND CASE WHEN iuser_id > 0 THEN RATE.unit_id = iuser_id ELSE RATE.unit_slno = 0 END;
	RETURN NEXT icursor;

	ELSIF (iflag = 3) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			voucherslno = (SELECT coalesce(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code);
			itransfer_no = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '/', voucherslno);
			
			INSERT INTO public.acc_voucher_header(
				acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
				voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
				user_id, counter)
				VALUES (iacc_year, icompany_id, ivoucher_code, ivoucher_no, voucherslno, itransfer_date::date,						
						itransfer_no, itransfer_date, itransfer_no, 0, iledger_code, true, true, iuser_id,
						icounter) RETURNING trans_id INTO ivoucher_no;
		ELSE
			IF NOT EXISTS (SELECT 1 FROM public.stock_transfer WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND voucher_code = ivoucher_code)
			THEN
				voucherslno = (SELECT coalesce(max(voucher_slno), 0)+1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code);
				itransfer_no = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '/', voucherslno);
			END IF;
			
			UPDATE public.stocks
				SET stock = (stock - DLVRY.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;

			DELETE FROM public.stock_transfer_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.stock_transfer WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET voucher_date = itransfer_date, bill_date = itransfer_date, ledger_code = iledger_code,
					user_id	= iuser_id, counter = icounter
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		INSERT INTO public.stock_transfer(
			voucher_no, acc_year, voucher_code, company_id, transfer_date, transfer_no, items_count, bags_count,
			total_weight, enable_loading, load_loadmanid, load_driverid, load_vehicleid, load_supervisorid,
			loading_charge, enable_unloading, unload_date, unload_loadmanid, unload_supervisorid,
			unloading_charge, remarks, completed, status, user_id, counter, total_value)
			VALUES (ivoucher_no, iacc_year, ivoucher_code, icompany_id, itransfer_date, itransfer_no,
					iitems_count, ibags_count, itotal_weight, ienable_loading, string_to_array(iload_loadmanid, ',')::int[],
					string_to_array(iload_driverid, ',')::int[], string_to_array(iload_vehicleid, ',')::int[],
					string_to_array(iload_supervisorid, ',')::int[], iloading_charge, ienable_unloading,
					iunload_date, string_to_array(iunload_loadmanid, ',')::int[], string_to_array(iunload_supervisorid, ',')::int[],
					iunloading_charge, iremarks, true, true, iuser_id, icounter, itotal_value) RETURNING transfer_id INTO transferid;
		
		FOREACH ixml in array xpath('//ItemList', XMLPARSE(CONTENT idetailxml))
		LOOP
			FOREACH batchxml in array xpath('//BatchList', ixml)
			LOOP
				transferqty = ((xpath('//item_qty/text()', batchxml))[1]::text)::numeric;
				balanceqty = 0;
				
				SELECT
					CASE WHEN array_to_string(STOCK.stock_id,',') = '' THEN ARRAY[max_stockid] ELSE stock_id END
					INTO stkarray
					FROM (SELECT
							array_agg(CASE WHEN stock > 0 THEN stock_id END ORDER BY stock_date) AS stock_id,
							max(stock_id ORDER BY stock_date) AS max_stockid
							FROM public.stocks
							WHERE acc_year = iacc_year AND company_id = icompany_id AND
								  godown_id = ((xpath('//from_godown/text()', ixml))[1]::text)::integer AND
								  item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND
								  unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer AND
								  CASE WHEN ((xpath('//batch_config/text()', ixml))[1]::text)::integer = 1 THEN max_price = ((xpath('//max_price/text()', ixml))[1]::text)::numeric ELSE unit_id > 0 END
							) STOCK;
							
				IF (stkarray is null)
				THEN
					INSERT INTO public.stocks
						(voucher_no, acc_year, stock_date, company_id, voucher_refno, ean_code,
						godown_id, item_id, unit_id, stock, cost_price, sales_pricea, max_price, pur_price_wot, stock_recd)
						(SELECT
						 	ivoucher_no, iacc_year, itransfer_date, icompany_id, 'Opn',
						 	(xpath('//item_eancode/text()', ixml))[1],
							((xpath('//from_godown/text()', ixml))[1]::text)::integer,
						 	((xpath('//item_id/text()', ixml))[1]::text)::integer,
							((xpath('//unit_id/text()', ixml))[1]::text)::integer, 0,
						 	cost_price, sales_pricea,
						 	((xpath('//max_price/text()', ixml))[1]::text)::numeric, cost_wot, 0
							FROM public.item_unit_rates
							WHERE item_id = ((xpath('//item_id/text()', ixml))[1]::text)::integer AND unit_id = ((xpath('//unit_id/text()', ixml))[1]::text)::integer)
							RETURNING ARRAY[stock_id] INTO stkarray;
				END IF;					
						
				FOR temprow IN
        			SELECT * FROM stocks WHERE stock_id = ANY(stkarray) ORDER BY stock_date
    			LOOP
					IF (transferqty <= temprow.stock OR stkarray[array_length(stkarray, 1)] = temprow.stock_id)
					THEN
						balanceqty = transferqty;
						transferqty = 0;
					ELSE
						balanceqty = temprow.stock;
						transferqty = transferqty - temprow.stock;
					END IF;
					
					INSERT INTO public.stock_transfer_details(
						voucher_no, transfer_id, acc_year, item_slno, item_eancode, item_id, unit_id,
						item_weight, from_godown, to_godown, item_qty, curr_stock, max_price, stock_id,
						batch_date, batch_no, serial_no, expiry_date, cooly, cooly_amt, status,
						cost_price, sales_price)
						VALUES (ivoucher_no, transferid, iacc_year, ((xpath('//item_slno/text()', ixml))[1]::text)::integer,
							  	(xpath('//item_eancode/text()', ixml))[1], ((xpath('//item_id/text()', ixml))[1]::text)::integer,
							  	((xpath('//unit_id/text()', ixml))[1]::text)::integer, ((xpath('//item_weight/text()', ixml))[1]::text)::numeric,
							  	((xpath('//from_godown/text()', ixml))[1]::text)::integer, ((xpath('//to_godown/text()', ixml))[1]::text)::integer,
							   	balanceqty, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric, ((xpath('//max_price/text()', ixml))[1]::text)::numeric,
							   	temprow.stock_id, temprow.batch_date,temprow.batch_no, temprow.serial_no,
							   	temprow.expiry_date, ((xpath('//cooly/text()', ixml))[1]::text)::numeric,
							   	((xpath('//cooly_amt/text()', ixml))[1]::text)::numeric, true,
							   	((xpath('//cost_price/text()', ixml))[1]::text)::numeric,
							   	((xpath('//sales_price/text()', ixml))[1]::text)::numeric);
				EXIT WHEN transferqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
					
		--source godown stock updates
		UPDATE public.stocks
			SET stock = (stock - TRANSFER.item_qty)
			FROM (SELECT stock_id, SUM(item_qty) AS item_qty FROM public.stock_transfer_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) TRANSFER
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = TRANSFER.stock_id;
				
		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
			 	ivoucher_no, iacc_year, itransfer_date, itransfer_date, icompany_id, ivoucher_code, itransfer_no,
			 	itransfer_no, ST.stock_id, ST.from_godown, ST.item_id, ST.unit_id, -ST.item_qty,
			 	STK.cost_price, STK.cost_price, STK.pur_price_wot, STK.batch_no
				FROM
			 		public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id
				WHERE
					ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);
		--source godown stock updates
		
		--desitination godown stock (sinivasan maligai)
		/*		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks)
			(SELECT 
			 	ivoucher_no, iacc_year, itransfer_date, icompany_id, ST.transfer_detail_id, itransfer_no,
			 	ST.item_eancode, ST.to_godown, STK.item_id, IUR.split_unit_id, (ST.item_qty*IUR.child_conversion)::DECIMAL(15,2),
			 	(STK.cost_price/coalesce(IUR.child_conversion,1))::DECIMAL(15,2),
			 	STK.sales_pricea, STK.sales_priceb, STK.sales_pricec, STK.max_price, STK.min_price,
			 	(STK.pur_price_wot/coalesce(IUR.child_conversion,1))::DECIMAL(15,2), STK.batch_date, STK.batch_no, STK.serial_no, STK.expiry_date, STK.remarks
			 	FROM
					public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id
			 		LEFT JOIN LATERAL (
						SELECT CASE WHEN GDN.split_stock = true THEN child_conversion ELSE 1 END AS child_conversion,
							   CASE WHEN GDN.split_stock = true THEN IUR.unit_id ELSE ST.unit_id END AS split_unit_id
							FROM public.item_unit_rates IUR
							     INNER JOIN public.godowns GDN ON GDN.godown_id = ST.to_godown
							WHERE item_id = STK.item_id
							ORDER BY IUR.unit_slno DESC LIMIT 1
					) IUR ON TRUE
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);		*/	
				
		INSERT INTO public.stocks(
			voucher_no, acc_year, stock_date, company_id, pur_data, voucher_refno, ean_code, godown_id,
			item_id, unit_id, stock, cost_price, sales_pricea, sales_priceb, sales_pricec, max_price, min_price,
			pur_price_wot, batch_date, batch_no, serial_no, expiry_date, remarks, stock_recd)
			(SELECT 
			 	ivoucher_no, iacc_year, itransfer_date, icompany_id, ST.transfer_detail_id, itransfer_no,
			 	ST.item_eancode, ST.to_godown, STK.item_id, STK.unit_id, ST.item_qty, STK.cost_price,
			 	STK.sales_pricea, STK.sales_priceb, STK.sales_pricec, STK.max_price, STK.min_price,
			 	STK.pur_price_wot, STK.batch_date, STK.batch_no, STK.serial_no, STK.expiry_date, STK.remarks, ST.item_qty
			 	FROM
					public.stock_transfer_details ST
					INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = ST.stock_id			 		
				WHERE ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no);

		INSERT INTO public.delivery(
			voucher_no, acc_year, del_date, bill_date, company_id, voucher_code, voucher_refno, bill_refno,
			stock_id, godown_id, item_id, unit_id, item_qty, cost_price, sales_price, pur_price_wot, batch_no)
			(SELECT
				ivoucher_no, iacc_year, itransfer_date, itransfer_date, icompany_id, ivoucher_code, itransfer_no, 
			 	itransfer_no, STK.stock_id, STK.godown_id, STK.item_id, STK.unit_id, STK.stock, STK.cost_price,
			 	STK.sales_pricea, STK.pur_price_wot, STK.batch_no
			 	FROM public.stock_transfer_details STD
			 		 INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.pur_data = STD.transfer_detail_id AND STK.voucher_no = STD.voucher_no
			 	WHERE STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no);
				
	--STOCK DATA VERIFICATION
	SELECT SUM(DTL.item_qty) INTO ibags_count
		FROM public.stock_transfer_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no;
			
	SELECT SUM(CASE WHEN DEL.item_qty < 0 THEN -DEL.item_qty ELSE DEL.item_qty END) INTO itotal_weight
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (ibags_count*2 != itotal_weight)
	THEN
		RAISE EXCEPTION  'Transfer Qty: %, Delivery Qty: %', ibags_count, itotal_weight;
		RETURN;
	END IF;	
				
	OPEN icursor FOR
	SELECT itransfer_no AS transfer_no, ivoucher_no AS voucher_no;
	RETURN NEXT icursor;

	ELSIF (iflag = 4)	--Select Stock Transfer
	THEN
		OPEN icursor FOR
		SELECT
			ST.*,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(ST.load_loadmanid)) AS loadman_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.load_driverid[1]) AS driver_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.load_supervisorid[1]) AS supervisor_name,
			(SELECT vehicle_no FROM vehicle_list WHERE vehicle_id = ST.load_vehicleid[1]) AS vehicle_no,
			(SELECT array_to_string(array_agg(emp_name), ',') FROM employee_master WHERE emp_id = ANY(ST.unload_loadmanid)) AS unloadman_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = ST.unload_supervisorid[1]) AS unloadsupervisor_name
			FROM
				public.stock_transfer ST
			WHERE
				ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no;
		RETURN NEXT icursor;

	ELSIF (iflag = 5)	--transfer detail
	THEN
		OPEN icursor FOR
		SELECT ITEM.item_tname, ITEM.item_ename, ST.item_eancode, ST.item_id, ST.unit_id, ST.item_weight,
			   ST.from_godown, ST.to_godown, SUM(ST.item_qty) AS item_qty, ST.curr_stock, ST.max_price,
			   ST.cooly, ST.cooly_amt, ITEM.batch_config,  UNIT.unit_desc, ITEM.allow_negative_stock,
			   FGDN.ledger_ename AS fgodown_name, TGDN.ledger_ename AS tgodown_name, ST.cost_price, ST.sales_price
			FROM
				public.stock_transfer_details ST
				INNER JOIN public.item_master ITEM ON ITEM.item_id = ST.item_id
				INNER JOIN public.units UNIT ON UNIT.unit_id = ST.unit_id
				INNER JOIN public.acc_ledgers FGDN ON FGDN.ledger_code = ST.from_godown
				INNER JOIN public.acc_ledgers TGDN ON TGDN.ledger_code = ST.to_godown
			WHERE
				ST.acc_year = iacc_year AND ST.voucher_no = ivoucher_no
			GROUP BY
				ST.item_eancode, ST.item_id, ST.unit_id, ST.item_weight, ST.from_godown, ST.to_godown,
				ST.curr_stock, ST.max_price, ST.cooly, ST.cooly_amt, ITEM.batch_config, ITEM.item_tname,
				ITEM.item_ename, UNIT.unit_desc, FGDN.ledger_ename, TGDN.ledger_ename, ST.item_slno,
				ITEM.allow_negative_stock, ST.cost_price, ST.sales_price
			ORDER BY
				ST.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6)	--Select batch
	THEN
		OPEN icursor FOR
		SELECT
			GDN.godown_name, STD.batch_no, STD.serial_no, STD.batch_date, STD.expiry_date,
			STD.from_godown, STD.unit_id, UNIT.unit_desc, SUM(STD.item_qty) AS item_qty, STD.item_slno,
			array_to_string(array_agg(STD.stock_id), '#') AS stock_data, SUM(STK.stock+STD.item_qty) AS stock
			FROM
				public.stock_transfer_details STD
				INNER JOIN public.godowns GDN ON GDN.godown_id = STD.from_godown
				INNER JOIN public.units UNIT ON UNIT.unit_id = STD.unit_id
				INNER JOIN public.stocks STK ON STK.acc_year = iacc_year AND STK.stock_id = STD.stock_id
			WHERE
				STD.acc_year = iacc_year AND STD.voucher_no = ivoucher_no
			GROUP BY
				GDN.godown_name, STD.batch_no, STD.serial_no, STD.batch_date, STD.expiry_date,
				STD.from_godown, STD.unit_id, UNIT.unit_desc, STD.item_slno
			ORDER BY
				STD.item_slno;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--delete transfer
	THEN
		UPDATE public.stocks
			SET stock = (stock - DLVRY.qty)
			FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) DLVRY
			WHERE stocks.acc_year = iacc_year AND stocks.stock_id = DLVRY.stock_id;

		UPDATE public.stock_transfer_details SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.stock_transfer SET status = false WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		UPDATE public.acc_voucher_header SET status = false WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;

		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8)	--godown name
	THEN
		OPEN icursor FOR
		SELECT
			LEDGER.ledger_code, LEDGER.ledger_ename, STK.stock
			FROM acc_ledgers LEDGER
				 LEFT JOIN LATERAL (
					SELECT SUM(stock) AS stock
						FROM stocks
						WHERE acc_year = iacc_year AND company_id = icompany_id AND item_id = iitems_count AND
					 		  unit_id = ibags_count AND godown_id = ivoucher_no
				) STK ON true
			WHERE LEDGER.ledger_code = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9)	--select barcode
	THEN
		OPEN icursor FOR
		SELECT EAN.item_id, EAN.item_unit
			FROM public.ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
			WHERE EAN.status = true AND ITEM.item_status = true AND
				  lower(EAN.ean_code) = lower(iacc_year) AND ITEM.item_comp_id IN (0, icompany_id);
		RETURN NEXT icursor;
		
	ELSIF (iflag = 10)		--select ledger detail
	THEN
		OPEN icursor FOR
		SELECT ledger_tname, ledger_ename, ledger_tadd1, ledger_eadd1, ledger_tadd2,ledger_eadd2
			FROM public.acc_ledgers
			WHERE ledger_code = icompany_id;
		RETURN NEXT icursor;
	END IF;
END;
$BODY$;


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
DECLARE itraflag    CHARACTER(1);
DECLARE ibillpen    NUMERIC;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS(SELECT 1 FROM public.acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			slno_method := (SELECT conf_value FROM public.configs WHERE conf_id = 61);
			itraflag := (SELECT CASE WHEN ivoucher_code = 1 THEN 'R' ELSE 'P' END);
		
			 SELECT coalesce(max(voucher_slno), 0)+1 INTO voucherslno
			 	FROM public.acc_voucher_header
				WHERE acc_year = iacc_year AND company_id = icompany_id AND voucher_code = ivoucher_code AND
				      CASE WHEN slno_method = 'Daily' THEN voucher_date::date = ivoucher_date::date
					  	   WHEN slno_method = 'Monthly' THEN to_char(voucher_date, 'yyyy/MM') = to_char(ivoucher_date, 'yyyy/MM')
						   WHEN slno_method = 'Yearly' THEN company_id = icompany_id END;
					  
			ivoucher_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = ivoucher_code), '-', voucherslno);
	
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
		
		FOREACH ixml in array xpath('//CheckList', XMLPARSE(CONTENT ivoucherxml))
		LOOP
			SELECT SUM(CASE WHEN trans_type = 'R' THEN -payable ELSE (payable + volume_disc)END)::DECIMAL(15,2) AS bill_amount INTO ibillpen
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
		
		OPEN icursor FOR
		SELECT ivoucher_no AS voucher_no, ivoucher_refno AS voucher_refno;
		RETURN NEXT icursor;			
		
	ELSIF (iflag = 2) --select header
	THEN
		OPEN icursor FOR
		SELECT * FROM acc_voucher_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3)	--select transactions
	THEN
		OPEN icursor FOR
		SELECT
			AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, AV.remarks, AV.amount,
			SUM(CASE WHEN OPN.voucher_crdr = 'Dr' THEN OPN.amount ELSE -OPN.amount END) AS balance
			FROM
				acc_vouchers AV
				INNER JOIN acc_ledgers ALS ON ALS.ledger_code = AV.ledger_code
				INNER JOIN acc_voucher_types AVT ON AVT.voucher_id = AV.voucher_code
				LEFT JOIN acc_vouchers OPN ON OPN.acc_year = iacc_year AND OPN.ledger_code = AV.ledger_code AND
					      OPN.company_id = AV.company_id AND OPN.bill_date < AV.voucher_date::date
			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no AND AV.voucher_crdr = AVT.voucher_crdr
			GROUP BY AV.ledger_code, AV.voucher_crdr, ALS.ledger_ename, ALS.bill_balance, AV.remarks, AV.amount, AV.tra_no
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
		SELECT CASE WHEN iregional = true THEN ALS.ledger_tname ELSE ALS.ledger_ename END AS ledger_name,
			   ALS.bill_balance, AG.group_type,
			   SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE -AV.amount END) AS balance
			FROM
				public.acc_ledgers ALS
				INNER JOIN public.acc_groups AG ON AG.group_id = ALS.acc_group
				LEFT JOIN public.acc_vouchers AV ON AV.acc_year = iacc_year AND AV.ledger_code = ALS.ledger_code AND AV.company_id = icompany_id AND AV.bill_date <= ivoucher_date
			WHERE ALS.ledger_code = iledger_code
			GROUP BY ALS.ledger_tname, ALS.ledger_ename, ALS.bill_balance, AG.group_type;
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
					SUM(CASE WHEN ACC.trans_type = ivoucher_refno THEN -(ACC.payable+ACC.volume_disc) ELSE (ACC.payable + ACC.volume_disc) END) AS balance,
					SUM(CASE WHEN ACC.status = false AND ACC.cr_dr = 'Dr' THEN -ACC.payable WHEN ACC.status = false AND ACC.cr_dr = 'Cr' THEN ACC.payable ELSE 0 END) AS cheque_amount,
					SUM(-ACC.volume_disc) AS total_disc
				FROM public.acc_pendings ACC
				WHERE ACC.acc_year = iacc_year AND ACC.ledger_code = iledger_code AND ACC.voucher_no != ivoucher_no AND ACC.company_id = icompany_id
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
		SELECT voucher_id, voucher_desc, voucher_crdr FROM public.acc_voucher_types WHERE voucher_id = icompany_id;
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
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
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
				gatinv_remarks, gatinv_supervisor)
				VALUES (igatinv_refno, igatinv_acc_year, igatinv_voucher_no, igatinv_company_id, igatinv_date, igatinv_type, igatinv_vchtype,
						igatinv_vehicle, igatinv_driver, igatinv_area_id, igatinv_vehtype, NOW(), igatinv_user_id,
						igatinv_counter, true, false, false, igatinv_transporter, igatinv_party_code, igatinv_remarks, igatinv_supervisor) RETURNING gatinv_id INTO igatinv_id;
		ELSE
			UPDATE public.gate_inward
				SET gatinv_vehicle = igatinv_vehicle, gatinv_transporter = igatinv_transporter, gatinv_party_code = igatinv_party_code,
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
		SELECT GATINV.*, AREA.area_name, TRN.ledger_ename AS tranport_name, EMP.emp_name AS svs_name, DRV.emp_name AS driver_name, VEH.vehicle_no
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
	iemployee_id character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	icounter character varying DEFAULT NULL::character varying,
	iremarks character varying DEFAULT NULL::character varying,
	iproductxml character varying DEFAULT NULL::character varying,
	iregional boolean DEFAULT NULL::boolean)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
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
	bomqty          NUMERIC DEFAULT 0;
	balanceqty      NUMERIC DEFAULT 0;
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
			TO_CHAR(CURRENT_DATE + (interval '1 Day') * 30, 'dd/MM/yyyy') AS expiry_date,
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
			iproduction_refno = CONCAT((SELECT voucher_short FROM public.acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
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
				sales_price, max_price)
				VALUES (ivoucher_no, iacc_year, icompany_id, iproduction_date, iproduction_refno, igodown_id,
						string_to_array(iemployee_id, ',')::int[], iproduction_type,
						((xpath('//item_slno/text()', ixml))[1]::text)::integer, ((xpath('//product_id/text()', ixml))[1]::text)::integer,
						((xpath('//item_id/text()', ixml))[1]::text)::integer, ((xpath('//unit_id/text()', ixml))[1]::text)::integer,
						((xpath('//production_qty/text()', ixml))[1]::text)::numeric, ((xpath('//curr_stock/text()', ixml))[1]::text)::numeric,
						((xpath('//bom_cost/text()', ixml))[1]::text)::numeric, ((xpath('//packing_charge/text()', ixml))[1]::text)::numeric,
						((xpath('//labour_charge/text()', ixml))[1]::text)::numeric, ((xpath('//other_charge/text()', ixml))[1]::text)::numeric,
						((xpath('//cost_price/text()', ixml))[1]::text)::numeric, (xpath('//batch_no/text()', ixml))[1],
						((xpath('//batch_date/text()', ixml))[1]::text)::date, ((xpath('//expiry_date/text()', ixml))[1]::text)::date,
						true, iuser_id, icounter, iremarks, ((xpath('//sales_price/text()', ixml))[1]::text)::numeric,
						((xpath('//max_price/text()', ixml))[1]::text)::numeric) RETURNING production_id INTO productionid;
						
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
					
					INSERT INTO public.production_consumption
						(acc_year, production_id, voucher_no, mat_lineno, cons_mat_id, cons_mat_unit,
						 mat_norm_qty, mat_cons_qty, mat_cons_cost, mat_stock_bal, mat_stock_data, status)
						VALUES (iacc_year, productionid, ivoucher_no, ((xpath('//mat_bom_id/text()', ixml))[1]::text)::integer, 
								((xpath('//cons_mat_id/text()', bomxml))[1]::text)::integer,
								((xpath('//cons_mat_unit/text()', bomxml))[1]::text)::integer,
								((xpath('//mat_norm_qty/text()', bomxml))[1]::text)::numeric,
								balanceqty, temprow.cost_price, ((xpath('//mat_stock_bal/text()', bomxml))[1]::text)::numeric,
								temprow.stock_id, true);
					EXIT WHEN bomqty = 0;
				END LOOP;
			END LOOP;
		END LOOP;
		
		UPDATE public.stocks
			SET stock = (stock - CONS.mat_cons_qty)
			FROM (SELECT mat_stock_data, SUM(mat_cons_qty) AS mat_cons_qty FROM public.production_consumption WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY mat_stock_data) CONS
			WHERE stocks.stock_id = CONS.mat_stock_data;
			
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
			 	PD.production_godown, PD.item_id, PD.unit_id, PD.production_qty, PD.cost_price, PD.cost_price,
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
					
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, iproduction_refno AS production_refno, (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 27) AS print_sticker;
	RETURN NEXT icursor;
	
	ELSIF (iflag = 4) --select production items
	THEN
		OPEN icursor FOR
		SELECT
			PRDN.item_id, PRDN.unit_id, SUM(PRDN.production_qty) AS production_qty, PRDN.batch_no,
			PRDN.batch_date, PRDN.expiry_date, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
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
				PRDN.expiry_date, PRDN.cost_price, PRDN.packing_charge, PRDN.other_charge, 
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
			PRODN.voucher_no, PRODN.production_refno, PRODN.production_date, PRODN.production_godown,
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
			iproduction_refno = CONCAT((SELECT voucher_short FROM acc_voucher_types WHERE voucher_id = 17), '/', voucherslno);
			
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

update public.style_sheets set style_css = $$/*WIDGET CSS*/
QDialog {
	background:white;
}
QComboBox QAbstractItemView {
	selection-background-color: &&STYLE_COLOR&&;
	selection-color: white;
}
QToolButton {
	qproperty-iconSize: &&STYLE_ICON_SIZE&&px;
}
QPushButton {
	font-weight:bold;
}
QFrame[voucher_entry="true"] QFrame::disabled{
	background:none;color:black;
}
QGroupBox[voucher_entry="true"] QGroupBox::disabled{
	background:none;color:black;
}
QLineEdit::disabled, QComboBox::disabled, QDateTimeEdit::disabled, QTextEdit::disabled {
	background:white;color:black;
}
QLabel[mainWindow="true"] {
	font-weight:bold;
	padding:5 0 5 5px;
	background:#4682B4;
	color:white;
}
#lblEntryFormTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	background:&&STYLE_TITLE_BGCOLOR&&;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
	font-weight:bold;
	padding:2px; 
}

/*FOCUS
QComboBox::focus{
	border:2px solid red;
	border-style:outset
}
QLineEdit::focus{
	border:2px solid red;
	border-style:outset
}*/

/*SALES SCREEN CSS*/
#lESalePV {
	font:25pt;
	font-weight:bold;
	color:#00aa00;
}
QLineEdit[invoiceamount="true"] {
	background:transparent;
	font: 40pt;
	font-weight:bold
}
QLineEdit[bill_total="true"] {
	background:transparent;
	font: 60pt;
	font-weight:bold
}

/*SALES RETURN CSS*/
QLineEdit[returnamount="true"] {
	background:transparent;
	font: 75 45pt "Univers Condensed";
	font-weight:bold
}

/*MESSAGEBOX CSS*/
QMessageBox {background-color: &&STYLE_COLOR&&;}
QMessageBox QLabel {font-weight:bold;color:white}
QMessageBox QAbstractButton {font-weight:bold;padding:5px;}
QMessageBox QAbstractButton::focus {background-color: black;color:white}

/*MENU CSS*/
QMenuBar {background-color: &&STYLE_MENU_COLOR&&; color: white;}
QMenuBar::item:selected {border: 1px solid white;}
QMenuBar::item:pressed {border: 1px solid white; color: white;}
QMenu {background-color: &&STYLE_MENU_COLOR&&;}
QMenu::icon {margin: 5px;}
QMenu::item {padding: 5px 15px 5px 10px; background:white;border-left:25px solid #dfdfdf;}
QMenu::item:selected {color: white; padding: 4px 14px 4px 32px; background-color: &&STYLE_MENU_COLOR&&; border: 1px solid white;}
QMenu::separator {height: 1px; border-left:25px solid #dfdfdf;border-right:5px solid white;}
QMenu::indicator {width: 18px;height: 18px;}

/*TABLE CSS*/
QHeaderView::section:horizontal {
	height: &&STYLE_TABLE_HEADER_HEIGHT&&px;
	background: &&STYLE_TABLE_HEADER_COLOR&&;
	color:black;
	font-weight:bold;
	border: 2px solid #A9A9A9;
	border-left:none;
}
	
QHeaderView::section:vertical {
	width: 40px;
}

QHeaderView {
	background:&&STYLE_TABLE_BGCOLOR&&;
}

QTableView {
	background:&&STYLE_TABLE_BGCOLOR&&;
	alternate-background-color: &&STYLE_TABLE_ALT_BGCOLOR&&;
	gridline-color: #b6b6b6;
	border: 1px solid #A9A9A9;
	border-top:none
}

QTableView::item:selected {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

QTableWidget QLineEdit{
	border:none;
}

/*QTableView::item:focus {background-color: &&STYLE_FOCUS_BGCOLOR&&; color:white;}*/

/*TRANSACTION TABLE CSS*/
QTableView::item:selected[transaction=true] {
	background-color: &&STYLE_TRA_TABLE_SELECT_COLOR&&;
	color:black;
}
QTableView::item:focus[transaction=true] {
	background-color: &&STYLE_TABLE_SELECT_COLOR&&;
	color:white;
}

/*REPORT CSS*/
#fReportSearch {
	background:#efebe7;
	border:1px solid silver;
	border-right:0px;
}
QFrame[MyReport = true] QPushButton {
	font-weight:bold;
}
QFrame[MyReport = true], QDialog[MyReport = true] {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}
#lblReportTitle {
	font:12pt;
	font-weight:bold;
	padding:5px;
	padding-top:10px;
	padding-bottom:10px;
}
#lblCondition {
	padding:8px;
}
#FCondition {
	background-color: &&STYLE_REPORT_BGCOLOR&&;
}

/*MAINVIEW CSS*/
QFrame#fMainviewButtons {
	border:2px solid #E8E8E8;
	border-left:transparent;
	border-right:transparent;
	border-top:transparent;
}
QLabel#labelMainViewTitle {
	font:&&STYLE_TITLE_FONT_SIZE&&pt;
	font-weight: bold;
	color:&&STYLE_TITLE_TEXT_COLOR&&;
}$$;

update public.sales_orders set delivery_status = true;
