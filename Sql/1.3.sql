/*CREATE TABLE public.tcs_nature_goods
(
	tnog_id integer NOT NULL,
	tnog_date date DEFAULT NULL,
	tnog_name character varying NOT NULL,
	tnog_section_code character varying DEFAULT NULL,
	tnog_payment_code character varying DEFAULT NULL,
	tnog_tcs_wpan numeric DEFAULT NULL,
	tnog_tcs_wopan numeric DEFAULT NULL,
	tnog_narration character varying DEFAULT NULL,
	tnog_status boolean DEFAULT NULL,
    CONSTRAINT tnog_pkey PRIMARY KEY (tnog_id)
)

TABLESPACE pg_default;

ALTER TABLE public.tcs_nature_goods
    OWNER to postgres;
-- Index: idx_acc_group_group_id

-- DROP INDEX public.idx_acc_group_group_id;

CREATE INDEX idx_pkey_tnog_id
    ON public.tcs_nature_goods USING btree
    (tnog_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
INSERT INTO public.tcs_nature_goods(
	tnog_id, tnog_date, tnog_name, tnog_section_code, tnog_payment_code, tnog_tcs_wpan, tnog_tcs_wopan, tnog_narration, tnog_status)
	VALUES (1, '2021/07/01', 'Sale of any Goods', '206C (1H)', '6CR', 0.1, 1, NULL, true);    */
	
delete from bank_list;
	
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	1	,	$$Bank of Baroda$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	2	,	$$Bank of India$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	3	,	$$Bank of Maharashtra$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	4	,	$$Canara Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	5	,	$$Central Bank of India$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	6	,	$$Indian Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	7	,	$$Indian Overseas Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	8	,	$$Punjab & Sind Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	9	,	$$Punjab National Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	10	,	$$State Bank of India$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	11	,	$$UCO Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	12	,	$$Union Bank of India$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	13	,	$$Axis Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	14	,	$$Bandhan Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	15	,	$$CSB Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	16	,	$$City Union Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	17	,	$$DCB Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	18	,	$$Dhanlaxmi Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	19	,	$$Federal Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	20	,	$$HDFC Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	21	,	$$ICICI Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	22	,	$$Induslnd Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	23	,	$$IDFC First Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	24	,	$$Jammu & Kashmir Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	25	,	$$Karnataka Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	26	,	$$Karur Vysya Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	27	,	$$Kotak Mahindra Bank Ltd$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	28	,	$$Nainital Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	29	,	$$RBL Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	30	,	$$South Indian Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	31	,	$$Tamilnad Mercantile Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	32	,	$$YES Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	33	,	$$IDBI Bank Ltd.$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
INSERT INTO public.bank_list(bank_id, bank_name, status, created_by, created_on, modified_by, modified_on) VALUES (	34	,	$$Other Bank$$	,	True	,	$$VKPOS$$	,	'2022-10-06 19:57:11.56634'	,	NULL	,	NULL	);
	
    
delete from public.pos_payment_type;

INSERT INTO public.pos_payment_type(payment_code, payment_desc, tran_type, created_by, created_on, modified_by, modified_on) VALUES (	$$EXPN$$	,	$$Expenses$$	,	$$Payments$$	,	$$VKPOS$$	,	'2022-09-28 10:36:59.621981'	,	NULL	,	'2022-09-28 10:36:59.621981'	);
INSERT INTO public.pos_payment_type(payment_code, payment_desc, tran_type, created_by, created_on, modified_by, modified_on) VALUES (	$$GRNP$$	,	$$Supplier Payment$$	,	$$Payments$$	,	$$VKPOS$$	,	'2022-09-28 10:36:59.621981'	,	NULL	,	'2022-09-28 10:36:59.621981'	);
INSERT INTO public.pos_payment_type(payment_code, payment_desc, tran_type, created_by, created_on, modified_by, modified_on) VALUES (	$$RECP$$	,	$$OTHER RECEIPTS$$	,	$$Receipts$$	,	$$VKPOS$$	,	'2022-09-28 10:36:59.621981'	,	NULL	,	'2022-09-28 10:36:59.621981'	);
INSERT INTO public.pos_payment_type(payment_code, payment_desc, tran_type, created_by, created_on, modified_by, modified_on) VALUES (	$$RECPOP$$	,	$$Opening Balance$$	,	$$Receipts$$	,	$$VKPOS$$	,	'2022-09-28 10:36:59.621981'	,	NULL	,	'2022-09-28 10:36:59.621981'	);

ALTER TABLE tcs_master ALTER COLUMN remarks TYPE varchar;

ALTER TABLE public.customers
    ADD COLUMN itcoll_exempted boolean DEFAULT NULL;
ALTER TABLE public.customers
    ADD COLUMN itcoll_type character varying DEFAULT NULL;    
UPDATE public.customers SET tcs_applicable = true, itcoll_exempted = false, itcoll_type = 'TCS';

ALTER TABLE public.acc_ledgers
    ADD COLUMN itcoll_type character varying DEFAULT NULL;
ALTER TABLE public.acc_ledgers
    ADD COLUMN itcoll_exempted boolean DEFAULT NULL;    
UPDATE public.acc_ledgers SET tcs_applicable = true, itcoll_exempted = false, itcoll_type = 'TCS';

UPDATE menu_widgets SET widget_name='chkBoxTCSExempted',gui_name='TCS Collection Exempted' WHERE widget_no=475;
INSERT INTO public.menu_widgets(
	widget_group, widget_no, widget_name, widget_position, widget_visibility, gui_name, secondary_text)
	VALUES (5, 530, 'lblTCSType', null, false, 'TCS/TDS on Sales', null);

UPDATE public.audit_screens
	SET audit_sql=$$SELECT
	json_build_object(
		'Customer Name', CUST.cust_ename ,
		'Address', CUST.cust_eadd1,
		'Place', CUST.cust_eadd2,
		'District', CUST.cust_eadd3,
		'Short Code', CUST.cust_short,
		'Mobile No1', CUST.cust_phone1,
		'Mobile No2', CUST.cust_phone2,
		'Price Level', PRICE.level_name,				
		'Credit Days', CUST.debit_days,
		'Max Credit Amount', CUST.debit_limit,
		'Credit Bills', CUST.bills_limit,
		'Area', AREA.area_name,
		'Cust Type', CTYPE.type_name,
		'GST Type', CUST.gst_type,
		'GST No', CUST.gst_no,
		'Active', CUST.active_status,
		'Allow Credit', case when CUST.debit_allowed then 'Yes' else 'No' end,				
		'Freight', case when CUST.freight_charge then 'Yes' else 'No' end,
		'Cooly', case when CUST.cooly then 'Yes' else 'No' end,
		'Promotion', case when CUST.allow_promotion then 'Yes' else 'No' end,
		'Loyalty', case when CUST.allow_loyalty then 'Yes' else 'No' end,
		'Auto Discount', case when CUST.allow_discount then 'Yes' else 'No' end,
		'Overdue Bill' , case when CUST.overdue_billing then 'Yes' else 'No' end,
		'TCS/TDS on Sales' , CUST.itcoll_type,
		'TCS Exempted' , case when CUST.itcoll_exempted then 'Yes' else 'No' end)
FROM customers CUST
	 INNER JOIN area_master AREA ON AREA.area_id = CUST.area_id
	 INNER JOIN cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
	 INNER JOIN price_levels PRICE ON PRICE.level_id = CUST.price_level
WHERE CUST.cust_id = ivoucher_no;$$
	WHERE screen_id=1;
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (156, 6, 'Statutory Reports', null, true, 10, null, null, false, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (157, 156, 'TCS Party wise Report', null, true, 1, null, 'myreport.h', false, 692);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (158, 156, 'TCS Bill wise Report', null, true, 2, null, 'myreport.h', false, 691);
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (691, $$TCS Billwise Report$$, null, $$SELECT
	SAL.voucher_no, SAL.sale_cust_id, SAL.sale_date, SAL.bill_refno, CUST.cust_ename, CUST.pan_no, CUST.aadhar_no, SAL.cust_gstno, SAL.bill_amt, SAL.tcs_amt
FROM
	public.sales SAL
	INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
WHERE
	SAL.acc_year = 'iacc_year' AND SAL.status = true AND SAL.company_id = icompany_id AND
	SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
	CASE WHEN icustomer_id != 0 THEN SAL.sale_cust_id = icustomer_id ELSE SAL.status = true END AND
	SAL.tcs_amt > 0
ORDER BY
	SAL.sale_cust_id, SAL.sale_date;$$, $$QtRPT$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports programmer="Aleksey Osipov" email="aliks-os@ukr.net" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageWidth="840" borderColor="" watermark="0" marginsLeft="20" marginsBottom="60" borderStyle="solid" borderWidth="1" marginsRight="20" watermarkOpacity="0.5" pageFormat="A4" marginsTop="20" watermarkPixmap="" orientation="0" pageNo="1" pageHeight="1426" border="0">
    <ReportBand name="PageHeaderBand" type="PageHeader" height="60" width="800" bandNo="1">
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="460" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="189" value="TCS Billwise Report" fontBold="1" borderTop="rgba(255,255,255,255)" fontSize="11" name="field1" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="25" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="35" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="799" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="1" ZValue="11" left="1" value="[iconditions]" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="report_condition" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="152" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="648" value="Login : &lt;UserName>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="10" name="field9" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="189" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value=" Time : &lt;DateTime> " fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="10" name="field15" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="MasterHeaderBand" type="MasterHeader" height="25" showInGroup="0" width="800" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="38" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="1" value="S.No" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field10" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="89" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="38" value="Date" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field12" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="89" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="126" value="Voucher No" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field13" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="214" value="Bill Value" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field14" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="340" value="TCS" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field16" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="MasterDataBand" type="MasterData" height="25" startNewNumeration="1" dataSourceName="" startNewPage="0" width="800" groupingField="[Customer Id]" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="340" value="[TCS]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field8" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="214" value="[Bill Value]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field7" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="89" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="126" value="[Voucher No]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field4" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="89" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="38" value="[Date]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field3" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="38" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value="&lt;LineNo>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field2" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="PageFooterBand" type="PageFooter" height="26" width="800" bandNo="1">
      <TContainerField height="25" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="799" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value="Page No : &lt;Page> of &lt;TotalPages>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field11" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="DataGroupHeaderBand1" type="DataGroupHeader" height="25" width="800" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="198" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="95" value="[Party Name]" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field5" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="139" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="292" value="[GSTIN]" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field6" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="95" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="1" value="Party Name : " fontBold="1" borderTop="rgba(0,0,0,255)" fontSize="9" name="field17" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="DataGroupFooterBand1_0" type="DataGroupFooter" height="25" showInGroup="1" width="800" groupLevel="0" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="214" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="1" value="Total : " fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field20" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="340" value="&lt;Sum([TCS])>" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field19" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="214" value="&lt;Sum([Bill Value])>" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field18" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
    </ReportBand>
  </Report>
</Reports>
$$, -1, $$Dont Sort$$, true, $$<?xml version="1.0" encoding="UTF-8"?>
<ui version="4.0">
 <class>SalesDetail</class>
 <widget class="QFrame" name="SalesDetail">
  <property name="windowModality">
   <enum>Qt::NonModal</enum>
  </property>
  <property name="geometry">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1141</width>
    <height>389</height>
   </rect>
  </property>
  <property name="windowTitle">
   <string>Frame</string>
  </property>
  <property name="styleSheet">
   <string notr="true"/>
  </property>
  <property name="frameShape">
   <enum>QFrame::NoFrame</enum>
  </property>
  <property name="frameShadow">
   <enum>QFrame::Raised</enum>
  </property>
  <property name="MyReport" stdset="0">
   <bool>true</bool>
  </property>
  <widget class="QWidget" name="gridLayoutWidget">
   <property name="geometry">
    <rect>
     <x>30</x>
     <y>20</y>
     <width>575</width>
     <height>162</height>
    </rect>
   </property>
   <layout class="QGridLayout" name="MainLayout">
    <property name="verticalSpacing">
     <number>0</number>
    </property>
    <item row="2" column="0">
     <widget class="QTableWidget" name="tableTotal">
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>25</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>25</height>
       </size>
      </property>
      <property name="focusPolicy">
       <enum>Qt::NoFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true">background:transparent;
font-weight:bold;</string>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="frameShadow">
       <enum>QFrame::Plain</enum>
      </property>
      <property name="lineWidth">
       <number>0</number>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="editTriggers">
       <set>QAbstractItemView::NoEditTriggers</set>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::NoSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectItems</enum>
      </property>
      <property name="textElideMode">
       <enum>Qt::ElideNone</enum>
      </property>
      <property name="showGrid">
       <bool>false</bool>
      </property>
      <property name="gridStyle">
       <enum>Qt::NoPen</enum>
      </property>
      <property name="cornerButtonEnabled">
       <bool>true</bool>
      </property>
      <property name="rowCount">
       <number>1</number>
      </property>
      <attribute name="horizontalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>true</bool>
      </attribute>
      <attribute name="horizontalHeaderMinimumSectionSize">
       <number>24</number>
      </attribute>
      <attribute name="horizontalHeaderShowSortIndicator" stdset="0">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderDefaultSectionSize">
       <number>21</number>
      </attribute>
      <attribute name="verticalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderMinimumSectionSize">
       <number>20</number>
      </attribute>
      <row>
       <property name="text">
        <string/>
       </property>
      </row>
      <column>
       <property name="text">
        <string/>
       </property>
      </column>
      <item row="0" column="0">
       <property name="text">
        <string/>
       </property>
      </item>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="MyTableView" name="tableView">
      <property name="focusPolicy">
       <enum>Qt::StrongFocus</enum>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOn</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAsNeeded</enum>
      </property>
      <property name="alternatingRowColors">
       <bool>true</bool>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::SingleSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectRows</enum>
      </property>
      <property name="sortingEnabled">
       <bool>true</bool>
      </property>
      <property name="activated" stdset="0">
       <string>voucher</string>
      </property>
      <property name="grid_id" stdset="0">
       <string>691</string>
      </property>
      <property name="total_table" stdset="0">
       <string>tableTotal</string>
      </property>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>true</bool>
      </attribute>
     </widget>
    </item>
    <item row="3" column="0">
     <widget class="QLabel" name="lblSpacer2">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Preferred" vsizetype="Ignored">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="text">
       <string/>
      </property>
     </widget>
    </item>
    <item row="0" column="0">
     <layout class="QGridLayout" name="gridLayout_2">
      <property name="topMargin">
       <number>0</number>
      </property>
      <property name="rightMargin">
       <number>5</number>
      </property>
      <property name="bottomMargin">
       <number>5</number>
      </property>
      <property name="verticalSpacing">
       <number>5</number>
      </property>
      <item row="0" column="2">
       <widget class="QPushButton" name="pBtnChange">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Condition (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filter.png</normaloff>:/new/main/images/filter.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
       </widget>
      </item>
      <item row="0" column="0" colspan="2">
       <widget class="QLabel" name="lblReportTitle">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Report Title : Tcs Billwise Report</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignVCenter</set>
        </property>
       </widget>
      </item>
      <item row="0" column="3">
       <widget class="QPushButton" name="pBtnPrint">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Print (F6)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportprint.png</normaloff>:/new/main/images/reportprint.png</iconset>
        </property>
        <property name="shortcut">
         <string>F6</string>
        </property>
       </widget>
      </item>
      <item row="0" column="4">
       <widget class="QPushButton" name="pBtnExport">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Export (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportexcel.png</normaloff>:/new/main/images/reportexcel.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
      <item row="1" column="0" colspan="5">
       <widget class="QLabel" name="lblCondition">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>50</weight>
          <italic>false</italic>
          <bold>false</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Filter Conditions</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignTop</set>
        </property>
        <property name="wordWrap">
         <bool>false</bool>
        </property>
       </widget>
      </item>
     </layout>
    </item>
   </layout>
  </widget>
  <widget class="MyFrame" name="FCondition">
   <property name="geometry">
    <rect>
     <x>630</x>
     <y>20</y>
     <width>425</width>
     <height>176</height>
    </rect>
   </property>
   <property name="frameShape">
    <enum>QFrame::NoFrame</enum>
   </property>
   <property name="frameShadow">
    <enum>QFrame::Raised</enum>
   </property>
   <property name="width_perc" stdset="0">
    <number>35</number>
   </property>
   <layout class="QGridLayout" name="gridLayout">
    <property name="leftMargin">
     <number>10</number>
    </property>
    <property name="topMargin">
     <number>10</number>
    </property>
    <property name="rightMargin">
     <number>10</number>
    </property>
    <property name="bottomMargin">
     <number>5</number>
    </property>
    <property name="horizontalSpacing">
     <number>2</number>
    </property>
    <property name="verticalSpacing">
     <number>10</number>
    </property>
    <item row="2" column="1">
     <widget class="MyComboBox" name="cmbItem">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>false</bool>
      </property>
      <property name="clearText" stdset="0">
       <bool>true</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>icustomer_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Customer: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5027</number>
      </property>
     </widget>
    </item>
    <item row="0" column="0">
     <widget class="QLabel" name="lblFrom">
      <property name="text">
       <string>&amp;From Date : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>dEFrom</cstring>
      </property>
     </widget>
    </item>
    <item row="0" column="1">
     <layout class="QHBoxLayout" name="horizontalLayout_4">
      <property name="spacing">
       <number>2</number>
      </property>
      <item>
       <widget class="MyDateTimeEdit" name="dEFrom">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ifrom_date</string>
        </property>
        <property name="init_widget" stdset="0">
         <bool>true</bool>
        </property>
        <property name="condition_name" stdset="0">
         <string>From: </string>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QLabel" name="lblTo">
        <property name="text">
         <string>  To Date : </string>
        </property>
        <property name="alignment">
         <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
        </property>
        <property name="buddy">
         <cstring>dETo</cstring>
        </property>
       </widget>
      </item>
      <item>
       <widget class="MyDateTimeEdit" name="dETo">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ito_date</string>
        </property>
        <property name="condition_name" stdset="0">
         <string>To: </string>
        </property>
       </widget>
      </item>
      <item>
       <spacer name="horizontalSpacer_3">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
     </layout>
    </item>
    <item row="2" column="0">
     <widget class="QLabel" name="lblCustomer">
      <property name="text">
       <string>Customer : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbItem</cstring>
      </property>
     </widget>
    </item>
    <item row="4" column="0" colspan="2">
     <layout class="QHBoxLayout" name="horizontalLayout_2">
      <property name="spacing">
       <number>10</number>
      </property>
      <item>
       <spacer name="horizontalSpacer_2">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnSearch">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Search (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filterreport.png</normaloff>:/new/main/images/filterreport.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnReset">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Reset (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportreset.png</normaloff>:/new/main/images/reportreset.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
     </layout>
    </item>
    <item row="1" column="1">
     <widget class="MyComboBox" name="cmbCompany">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>false</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>icompany_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Company: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5000</number>
      </property>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="QLabel" name="lblCompany">
      <property name="text">
       <string>Company : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbCompany</cstring>
      </property>
     </widget>
    </item>
    <item row="3" column="1">
     <spacer name="verticalSpacer_2">
      <property name="orientation">
       <enum>Qt::Vertical</enum>
      </property>
      <property name="sizeType">
       <enum>QSizePolicy::Fixed</enum>
      </property>
      <property name="sizeHint" stdset="0">
       <size>
        <width>20</width>
        <height>20</height>
       </size>
      </property>
     </spacer>
    </item>
   </layout>
  </widget>
 </widget>
 <customwidgets>
  <customwidget>
   <class>MyComboBox</class>
   <extends>QComboBox</extends>
   <header location="global">mycombobox.h</header>
  </customwidget>
  <customwidget>
   <class>MyDateTimeEdit</class>
   <extends>QDateTimeEdit</extends>
   <header>mydatetimeedit.h</header>
  </customwidget>
  <customwidget>
   <class>MyTableView</class>
   <extends>QTableView</extends>
   <header>mytableview.h</header>
  </customwidget>
  <customwidget>
   <class>MyFrame</class>
   <extends>QFrame</extends>
   <header location="global">myframe.h</header>
   <container>1</container>
  </customwidget>
 </customwidgets>
 <tabstops>
  <tabstop>dEFrom</tabstop>
  <tabstop>dETo</tabstop>
  <tabstop>cmbCompany</tabstop>
  <tabstop>cmbItem</tabstop>
  <tabstop>pBtnSearch</tabstop>
  <tabstop>tableView</tabstop>
 </tabstops>
 <resources>
  <include location="Projects/Future/pos/images.qrc"/>
 </resources>
 <connections/>
</ui>
$$);		
	
INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (692, $$TCS Party wise Report$$, null, $$SELECT
	SAL.sale_cust_id, CUST.cust_ename, CUST.pan_no, SAL.cust_gstno, SUM(SAL.bill_amt), SUM(SAL.tcs_amt)
FROM
	public.sales SAL
	INNER JOIN public.customers CUST ON CUST.cust_id = SAL.sale_cust_id
WHERE
	SAL.acc_year = 'iacc_year' AND SAL.status = true AND SAL.company_id = icompany_id AND
	SAL.sale_date::date BETWEEN 'ifrom_date' AND 'ito_date' AND
	SAL.tcs_amt > 0
GROUP BY
	SAL.sale_cust_id, CUST.cust_ename, CUST.pan_no, SAL.cust_gstno
ORDER BY
	SAL.sale_cust_id;$$, $$QtRPT$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports programmer="Aleksey Osipov" email="aliks-os@ukr.net" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report pageWidth="840" borderColor="" watermark="0" marginsLeft="20" marginsBottom="60" borderStyle="solid" borderWidth="1" marginsRight="20" watermarkOpacity="0.5" pageFormat="A4" marginsTop="20" watermarkPixmap="" orientation="0" pageNo="1" pageHeight="1426" border="0">
    <ReportBand name="PageHeaderBand" type="PageHeader" height="60" width="800" bandNo="1">
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="460" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="189" value="TCS Party wise Report" fontBold="1" borderTop="rgba(255,255,255,255)" fontSize="11" name="field1" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="25" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="35" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="799" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="1" ZValue="11" left="1" value="[iconditions]" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="report_condition" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="152" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="648" value="Login : &lt;UserName>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="10" name="field9" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="30" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="189" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value=" Time : &lt;DateTime> " fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="10" name="field15" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="MasterHeaderBand" type="MasterHeader" height="25" showInGroup="0" width="800" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="38" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="1" value="S.No" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field10" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="377" value="Bill Value" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field14" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="503" value="TCS" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field16" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="192" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="38" value="Party Name" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field5" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="149" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="229" value="GSTIN" fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field6" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="MasterDataBand" type="MasterData" height="25" startNewNumeration="0" dataSourceName="" startNewPage="0" width="800" groupingField="" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="38" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value="&lt;LineNo>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field2" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="149" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="229" value="[GSTIN]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field3" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="192" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="38" value="[Party Name]" fontBold="1" borderTop="rgba(255,255,255,255)" fontSize="9" name="field4" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="503" value="[TCS]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field7" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="377" value="[Bill Value]" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field8" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="PageFooterBand" type="PageFooter" height="26" width="800" bandNo="1">
      <TContainerField height="25" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="799" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" textWrap="0" ZValue="11" left="1" value="Page No : &lt;Page> of &lt;TotalPages>" fontBold="0" borderTop="rgba(255,255,255,255)" fontSize="9" name="field11" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
    <ReportBand name="ReportSummaryBand1" type="ReportSummary" height="25" width="800" bandNo="1">
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="377" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="1" value="Total : " fontBold="0" borderTop="rgba(0,0,0,255)" fontSize="9" name="field20" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(255,255,255,255)" width="127" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="377" value="[Total_Bill Value]" fontBold="1" borderTop="rgba(0,0,0,255)" fontSize="9" name="field12" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(0,0,0,255)" renderingMode="0" groupName=""/>
      <TContainerField height="24" rotate="0" highlighting="" borderStyle="solid" autoHeight="0" top="1" backgroundColor="rgba(255,255,255,255)" borderRight="rgba(0,0,0,255)" width="91" fontFamily="Arial" borderColor="rgba(0,0,0,255)" format="N#,###.##2" printing="1" borderWidth="2px" fontColor="rgba(0,0,0,255)" type="label" aligmentH="hRight" borderBottom="rgba(0,0,0,255)" textWrap="0" ZValue="11" left="503" value="[Total_TCS]" fontBold="1" borderTop="rgba(0,0,0,255)" fontSize="9" name="field13" aligmentV="vCenter" fontItalic="0" fontStrikeout="0" input_format="" fontUnderline="0" borderLeft="rgba(255,255,255,255)" renderingMode="0" groupName=""/>
    </ReportBand>
  </Report>
</Reports>
$$, -1, $$Dont Sort$$, true, $$<?xml version="1.0" encoding="UTF-8"?>
<ui version="4.0">
 <class>SalesDetail</class>
 <widget class="QFrame" name="SalesDetail">
  <property name="windowModality">
   <enum>Qt::NonModal</enum>
  </property>
  <property name="geometry">
   <rect>
    <x>0</x>
    <y>0</y>
    <width>1141</width>
    <height>389</height>
   </rect>
  </property>
  <property name="windowTitle">
   <string>Frame</string>
  </property>
  <property name="styleSheet">
   <string notr="true"/>
  </property>
  <property name="frameShape">
   <enum>QFrame::NoFrame</enum>
  </property>
  <property name="frameShadow">
   <enum>QFrame::Raised</enum>
  </property>
  <property name="MyReport" stdset="0">
   <bool>true</bool>
  </property>
  <widget class="QWidget" name="gridLayoutWidget">
   <property name="geometry">
    <rect>
     <x>30</x>
     <y>20</y>
     <width>597</width>
     <height>162</height>
    </rect>
   </property>
   <layout class="QGridLayout" name="MainLayout">
    <property name="verticalSpacing">
     <number>0</number>
    </property>
    <item row="2" column="0">
     <widget class="QTableWidget" name="tableTotal">
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>25</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>25</height>
       </size>
      </property>
      <property name="focusPolicy">
       <enum>Qt::NoFocus</enum>
      </property>
      <property name="styleSheet">
       <string notr="true">background:transparent;
font-weight:bold;</string>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="frameShadow">
       <enum>QFrame::Plain</enum>
      </property>
      <property name="lineWidth">
       <number>0</number>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOff</enum>
      </property>
      <property name="editTriggers">
       <set>QAbstractItemView::NoEditTriggers</set>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::NoSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectItems</enum>
      </property>
      <property name="textElideMode">
       <enum>Qt::ElideNone</enum>
      </property>
      <property name="showGrid">
       <bool>false</bool>
      </property>
      <property name="gridStyle">
       <enum>Qt::NoPen</enum>
      </property>
      <property name="cornerButtonEnabled">
       <bool>true</bool>
      </property>
      <property name="rowCount">
       <number>1</number>
      </property>
      <attribute name="horizontalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>true</bool>
      </attribute>
      <attribute name="horizontalHeaderMinimumSectionSize">
       <number>24</number>
      </attribute>
      <attribute name="horizontalHeaderShowSortIndicator" stdset="0">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderVisible">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderDefaultSectionSize">
       <number>21</number>
      </attribute>
      <attribute name="verticalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="verticalHeaderMinimumSectionSize">
       <number>20</number>
      </attribute>
      <row>
       <property name="text">
        <string/>
       </property>
      </row>
      <column>
       <property name="text">
        <string/>
       </property>
      </column>
      <item row="0" column="0">
       <property name="text">
        <string/>
       </property>
      </item>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="MyTableView" name="tableView">
      <property name="focusPolicy">
       <enum>Qt::StrongFocus</enum>
      </property>
      <property name="frameShape">
       <enum>QFrame::NoFrame</enum>
      </property>
      <property name="verticalScrollBarPolicy">
       <enum>Qt::ScrollBarAlwaysOn</enum>
      </property>
      <property name="horizontalScrollBarPolicy">
       <enum>Qt::ScrollBarAsNeeded</enum>
      </property>
      <property name="alternatingRowColors">
       <bool>true</bool>
      </property>
      <property name="selectionMode">
       <enum>QAbstractItemView::SingleSelection</enum>
      </property>
      <property name="selectionBehavior">
       <enum>QAbstractItemView::SelectRows</enum>
      </property>
      <property name="sortingEnabled">
       <bool>true</bool>
      </property>
      <property name="activated" stdset="0">
       <string/>
      </property>
      <property name="grid_id" stdset="0">
       <string>692</string>
      </property>
      <property name="total_table" stdset="0">
       <string>tableTotal</string>
      </property>
      <attribute name="horizontalHeaderHighlightSections">
       <bool>false</bool>
      </attribute>
      <attribute name="horizontalHeaderStretchLastSection">
       <bool>true</bool>
      </attribute>
     </widget>
    </item>
    <item row="3" column="0">
     <widget class="QLabel" name="lblSpacer2">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Preferred" vsizetype="Ignored">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="text">
       <string/>
      </property>
     </widget>
    </item>
    <item row="0" column="0">
     <layout class="QGridLayout" name="gridLayout_2">
      <property name="topMargin">
       <number>0</number>
      </property>
      <property name="rightMargin">
       <number>5</number>
      </property>
      <property name="bottomMargin">
       <number>5</number>
      </property>
      <property name="verticalSpacing">
       <number>5</number>
      </property>
      <item row="0" column="2">
       <widget class="QPushButton" name="pBtnChange">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Condition (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filter.png</normaloff>:/new/main/images/filter.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
       </widget>
      </item>
      <item row="0" column="0" colspan="2">
       <widget class="QLabel" name="lblReportTitle">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Report Title : TCS Party wise Report</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignVCenter</set>
        </property>
       </widget>
      </item>
      <item row="0" column="3">
       <widget class="QPushButton" name="pBtnPrint">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Print (F6)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportprint.png</normaloff>:/new/main/images/reportprint.png</iconset>
        </property>
        <property name="shortcut">
         <string>F6</string>
        </property>
       </widget>
      </item>
      <item row="0" column="4">
       <widget class="QPushButton" name="pBtnExport">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>75</weight>
          <bold>true</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Export (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportexcel.png</normaloff>:/new/main/images/reportexcel.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
      <item row="1" column="0" colspan="5">
       <widget class="QLabel" name="lblCondition">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="font">
         <font>
          <weight>50</weight>
          <italic>false</italic>
          <bold>false</bold>
         </font>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Filter Conditions</string>
        </property>
        <property name="alignment">
         <set>Qt::AlignLeading|Qt::AlignLeft|Qt::AlignTop</set>
        </property>
        <property name="wordWrap">
         <bool>false</bool>
        </property>
       </widget>
      </item>
     </layout>
    </item>
   </layout>
  </widget>
  <widget class="MyFrame" name="FCondition">
   <property name="geometry">
    <rect>
     <x>630</x>
     <y>20</y>
     <width>425</width>
     <height>176</height>
    </rect>
   </property>
   <property name="frameShape">
    <enum>QFrame::NoFrame</enum>
   </property>
   <property name="frameShadow">
    <enum>QFrame::Raised</enum>
   </property>
   <property name="width_perc" stdset="0">
    <number>35</number>
   </property>
   <layout class="QGridLayout" name="gridLayout">
    <property name="leftMargin">
     <number>10</number>
    </property>
    <property name="topMargin">
     <number>10</number>
    </property>
    <property name="rightMargin">
     <number>10</number>
    </property>
    <property name="bottomMargin">
     <number>5</number>
    </property>
    <property name="horizontalSpacing">
     <number>2</number>
    </property>
    <property name="verticalSpacing">
     <number>10</number>
    </property>
    <item row="2" column="1">
     <widget class="MyComboBox" name="cmbItem">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>false</bool>
      </property>
      <property name="clearText" stdset="0">
       <bool>true</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>icustomer_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Customer: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5027</number>
      </property>
     </widget>
    </item>
    <item row="0" column="0">
     <widget class="QLabel" name="lblFrom">
      <property name="text">
       <string>&amp;From Date : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>dEFrom</cstring>
      </property>
     </widget>
    </item>
    <item row="0" column="1">
     <layout class="QHBoxLayout" name="horizontalLayout_4">
      <property name="spacing">
       <number>2</number>
      </property>
      <item>
       <widget class="MyDateTimeEdit" name="dEFrom">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ifrom_date</string>
        </property>
        <property name="init_widget" stdset="0">
         <bool>true</bool>
        </property>
        <property name="condition_name" stdset="0">
         <string>From: </string>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QLabel" name="lblTo">
        <property name="text">
         <string>  To Date : </string>
        </property>
        <property name="alignment">
         <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
        </property>
        <property name="buddy">
         <cstring>dETo</cstring>
        </property>
       </widget>
      </item>
      <item>
       <widget class="MyDateTimeEdit" name="dETo">
        <property name="sizePolicy">
         <sizepolicy hsizetype="Fixed" vsizetype="Fixed">
          <horstretch>0</horstretch>
          <verstretch>0</verstretch>
         </sizepolicy>
        </property>
        <property name="displayFormat">
         <string>dd/MM/yyyy</string>
        </property>
        <property name="calendarPopup">
         <bool>true</bool>
        </property>
        <property name="parameter_name" stdset="0">
         <string>ito_date</string>
        </property>
        <property name="condition_name" stdset="0">
         <string>To: </string>
        </property>
       </widget>
      </item>
      <item>
       <spacer name="horizontalSpacer_3">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
     </layout>
    </item>
    <item row="2" column="0">
     <widget class="QLabel" name="lblCustomer">
      <property name="text">
       <string>Customer : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbItem</cstring>
      </property>
     </widget>
    </item>
    <item row="4" column="0" colspan="2">
     <layout class="QHBoxLayout" name="horizontalLayout_2">
      <property name="spacing">
       <number>10</number>
      </property>
      <item>
       <spacer name="horizontalSpacer_2">
        <property name="orientation">
         <enum>Qt::Horizontal</enum>
        </property>
        <property name="sizeHint" stdset="0">
         <size>
          <width>40</width>
          <height>20</height>
         </size>
        </property>
       </spacer>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnSearch">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Search (F5)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/filterreport.png</normaloff>:/new/main/images/filterreport.png</iconset>
        </property>
        <property name="shortcut">
         <string>F5</string>
        </property>
       </widget>
      </item>
      <item>
       <widget class="QPushButton" name="pBtnReset">
        <property name="font">
         <font>
          <weight>50</weight>
          <bold>false</bold>
         </font>
        </property>
        <property name="focusPolicy">
         <enum>Qt::NoFocus</enum>
        </property>
        <property name="styleSheet">
         <string notr="true"/>
        </property>
        <property name="text">
         <string>Reset (F7)</string>
        </property>
        <property name="icon">
         <iconset resource="Projects/Future/pos/images.qrc">
          <normaloff>:/new/main/images/reportreset.png</normaloff>:/new/main/images/reportreset.png</iconset>
        </property>
        <property name="shortcut">
         <string>F7</string>
        </property>
       </widget>
      </item>
     </layout>
    </item>
    <item row="1" column="1">
     <widget class="MyComboBox" name="cmbCompany">
      <property name="sizePolicy">
       <sizepolicy hsizetype="Expanding" vsizetype="Fixed">
        <horstretch>0</horstretch>
        <verstretch>0</verstretch>
       </sizepolicy>
      </property>
      <property name="minimumSize">
       <size>
        <width>0</width>
        <height>0</height>
       </size>
      </property>
      <property name="maximumSize">
       <size>
        <width>16777215</width>
        <height>16777215</height>
       </size>
      </property>
      <property name="styleSheet">
       <string notr="true"/>
      </property>
      <property name="editable">
       <bool>true</bool>
      </property>
      <property name="currentText">
       <string/>
      </property>
      <property name="sizeAdjustPolicy">
       <enum>QComboBox::AdjustToContents</enum>
      </property>
      <property name="allowMultiple" stdset="0">
       <bool>false</bool>
      </property>
      <property name="parameter_name" stdset="0">
       <string>icompany_id</string>
      </property>
      <property name="condition_name" stdset="0">
       <string>Company: </string>
      </property>
      <property name="list_no" stdset="0">
       <number>5000</number>
      </property>
     </widget>
    </item>
    <item row="1" column="0">
     <widget class="QLabel" name="lblCompany">
      <property name="text">
       <string>Company : </string>
      </property>
      <property name="alignment">
       <set>Qt::AlignRight|Qt::AlignTrailing|Qt::AlignVCenter</set>
      </property>
      <property name="buddy">
       <cstring>cmbCompany</cstring>
      </property>
     </widget>
    </item>
    <item row="3" column="1">
     <spacer name="verticalSpacer_2">
      <property name="orientation">
       <enum>Qt::Vertical</enum>
      </property>
      <property name="sizeType">
       <enum>QSizePolicy::Fixed</enum>
      </property>
      <property name="sizeHint" stdset="0">
       <size>
        <width>20</width>
        <height>20</height>
       </size>
      </property>
     </spacer>
    </item>
   </layout>
  </widget>
 </widget>
 <customwidgets>
  <customwidget>
   <class>MyComboBox</class>
   <extends>QComboBox</extends>
   <header location="global">mycombobox.h</header>
  </customwidget>
  <customwidget>
   <class>MyDateTimeEdit</class>
   <extends>QDateTimeEdit</extends>
   <header>mydatetimeedit.h</header>
  </customwidget>
  <customwidget>
   <class>MyTableView</class>
   <extends>QTableView</extends>
   <header>mytableview.h</header>
  </customwidget>
  <customwidget>
   <class>MyFrame</class>
   <extends>QFrame</extends>
   <header location="global">myframe.h</header>
   <container>1</container>
  </customwidget>
 </customwidgets>
 <tabstops>
  <tabstop>dEFrom</tabstop>
  <tabstop>dETo</tabstop>
  <tabstop>cmbCompany</tabstop>
  <tabstop>cmbItem</tabstop>
  <tabstop>pBtnSearch</tabstop>
  <tabstop>tableView</tabstop>
 </tabstops>
 <resources>
  <include location="Projects/Future/pos/images.qrc"/>
 </resources>
 <connections/>
</ui>
$$);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	1,	$$Text$$,	$$Customer Id$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	2,	$$Date$$,	$$Date$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	3,	$$Text$$,	$$Voucher No$$,	9.94,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	4,	$$Text$$,	$$Party Name$$,	22.86,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	5,	$$Text$$,	$$PAN$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	6,	$$Text$$,	$$AADHAR$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	7,	$$Text$$,	$$GSTIN$$,	20.57,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	8,	$$NumericTS$$,	$$Bill Value$$,	19.73,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	691,	9,	$$NumericTS$$,	$$TCS$$,	17.13,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	0,	$$Text$$,	$$Customer Id$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	1,	$$Text$$,	$$Party Name$$,	36.31,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	2,	$$Text$$,	$$PAN$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	3,	$$Text$$,	$$GSTIN$$,	25.08,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	4,	$$NumericTS$$,	$$Bill Value$$,	17.13,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	692,	5,	$$NumericTS$$,	$$TCS$$,	21.64,	$$Right$$,	true,	false,	true,	false,	NULL,	NULL,	NULL,	$$None$$);
	



--add customer function
DROP FUNCTION public.fcustomer;
CREATE OR REPLACE FUNCTION public.fcustomer(
	iflag integer DEFAULT NULL::integer,
	iledgercode integer DEFAULT NULL::integer,
	icompany integer DEFAULT NULL::integer,
	iareaid integer DEFAULT NULL::integer,
	icusttype integer DEFAULT NULL::integer,
	ienglishname character varying DEFAULT NULL::character varying,
	ishortcode character varying DEFAULT NULL::character varying,
	ienglishadd1 character varying DEFAULT NULL::character varying,
	ienglishadd2 character varying DEFAULT NULL::character varying,
	ienglishadd3 character varying DEFAULT NULL::character varying,
	ipincode character varying DEFAULT NULL::character varying,
	ilandmark character varying DEFAULT NULL::character varying,
	istatecode character varying DEFAULT NULL::character varying,
	igsttype character varying DEFAULT NULL::character varying,
	igstinno character varying DEFAULT NULL::character varying,
	imobileno1 character varying DEFAULT NULL::character varying,
	imobileno2 character varying DEFAULT NULL::character varying,
	itelephoneno character varying DEFAULT NULL::character varying,
	iemailid character varying DEFAULT NULL::character varying,
	iregionalname character varying DEFAULT NULL::character varying,
	iregionaladd1 character varying DEFAULT NULL::character varying,
	iregionaladd2 character varying DEFAULT NULL::character varying,
	iregionaladd3 character varying DEFAULT NULL::character varying,
	icreditallowed boolean DEFAULT NULL::boolean,
	icreditdays integer DEFAULT NULL::integer,
	icreditlimit numeric DEFAULT NULL::numeric,
	ibillslimit integer DEFAULT NULL::integer,
	isortorder integer DEFAULT NULL::integer,
	isms boolean DEFAULT NULL::boolean,
	ioverduebilling boolean DEFAULT NULL::boolean,
	ifreight boolean DEFAULT NULL::boolean,
	iloading boolean DEFAULT NULL::boolean,
	iunloading boolean DEFAULT NULL::boolean,
	idiscount boolean DEFAULT NULL::boolean,
	ipromotion boolean DEFAULT NULL::boolean,
	iloyalty boolean DEFAULT NULL::boolean,
	istatus boolean DEFAULT NULL::boolean,
	iloyaltycardno character varying DEFAULT NULL::character varying,
	isalesman character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	iaadhar_no character varying DEFAULT NULL::character varying,
	icust_disc_perc numeric DEFAULT NULL::numeric,
	iprice_level integer DEFAULT NULL::integer,
	itcs_applicable boolean DEFAULT NULL::boolean,
	iuserid integer DEFAULT NULL::integer,
	idistance_km integer DEFAULT NULL::integer,
	ibirth_date date DEFAULT NULL::date,
	istate_name character varying DEFAULT NULL::character varying,
	iitcoll_exempted boolean DEFAULT NULL::boolean,
	iitcoll_type character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

--Customer Master *** Customer QuickView

DECLARE icursor     refcursor DEFAULT 'cursor';
DECLARE originalrec JSON;
DECLARE temprow     RECORD;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code=iledgercode)
		THEN			
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email, ledger_tel,
				ledger_phone, ledger_phone1, bill_balance, gst_no, gst_type, state_code, active_status, status,
				ledger_entry, state_name, itcoll_exempted, itcoll_type)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name, iitcoll_exempted, iitcoll_type) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name, itcoll_type, itcoll_exempted)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name, iitcoll_type, iitcoll_exempted);
						
			PERFORM faudit_log(iflag=>1, ilog_type=> 'New', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		ELSE
			SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		
			UPDATE public.acc_ledgers
				SET company_id = icompany, acc_group = iareaid, ledger_ename = ienglishname,
					ledger_short = ishortcode, ledger_eadd1 = ienglishadd1, ledger_eadd2 = ienglishadd2,
					ledger_eadd3 = ienglishadd3, ledger_pincode = ipincode, ledger_tname = iregionalname,
					ledger_tadd1 = iregionaladd1, ledger_tadd2 = iregionaladd2, ledger_tadd3 = iregionaladd3,
					ledger_email = iemailid, ledger_tel = itelephoneno, ledger_phone = imobileno1,
					ledger_phone1 = imobileno2, gst_no = igstinno, gst_type = igsttype,
					active_status = istatus, state_code = istatecode, status = true,
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type
				WHERE ledger_code = iledgercode;

			UPDATE public.customers
				SET cust_company = icompany, area_id = iareaid, cust_type = icusttype, cust_ename = ienglishname,
					cust_short = ishortcode, cust_eadd1 = ienglishadd1, cust_eadd2 = ienglishadd2,
					cust_eadd3 = ienglishadd3, cust_pin = ipincode, cust_landmark = ilandmark,
					state_code = istatecode, gst_type = igsttype, gst_no = igstinno, cust_tel = itelephoneno,
					cust_phone1 = imobileno1, cust_phone2 = imobileno2, cust_email = iemailid,
					cust_tname = iregionalname, cust_tadd1 = iregionaladd1, cust_tadd2 = iregionaladd2,
					cust_tadd3 = iregionaladd3, debit_allowed = icreditallowed, debit_limit = icreditlimit,
					debit_days = icreditdays, overdue_billing = ioverduebilling, overdue_sms = isms,
					bills_limit = ibillslimit, freight_charge = ifreight, cooly = iloading,
					sort_order = isortorder, allow_promotion = ipromotion, allow_loyalty = iloyalty,
					cust_code = iloyaltycardno, allow_discount = idiscount, active_status = istatus,
					default_salesman = string_to_array(isalesman, ',')::int[], distance_km = idistance_km,
					pan_no = ipan_no, aadhar_no = iaadhar_no, price_level = iprice_level, status = true,
					cust_disc_perc = icust_disc_perc, tcs_applicable = itcs_applicable, modified_on = NOW(),
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type
				WHERE cust_id = iledgercode;
				
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledgercode;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT 
			CUST.*, AREA.area_name, CTYPE.type_name,
			(SELECT emp_name FROM employee_master WHERE emp_id = CUST.default_salesman[1]) AS salesman_name
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
			WHERE
				CUST.cust_id = iledgercode;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE customers SET active_status = false WHERE cust_id = iledgercode;
		UPDATE acc_ledgers SET active_status = false WHERE ledger_code = iledgercode;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 4)	--duplicate Mobile No
	THEN		
		OPEN icursor FOR
		SELECT 1 FROM customers WHERE cust_phone1 = imobileno1 AND cust_id != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 6)	--duplicate Customer Name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(ienglishname) AND ledger_code != iledgercode AND status = true;
		RETURN icursor;

	ELSIF (iflag = 7)	--customer bulk upload
	THEN
		IF NOT EXISTS (SELECT 1 FROM area_master WHERE area_name = ilandmark)
		THEN
			SELECT city_id INTO isortorder FROM city_master LIMIT 1;
			PERFORM farea(iflag:=1, iareaname:=ilandmark, icityid:=isortorder, iuserid:=iuserid);
			CLOSE icursor;
		END IF;
		SELECT area_id INTO iareaid FROM area_master WHERE area_name = ilandmark;
		SELECT type_id INTO icusttype FROM cust_types LIMIT 1;

		PERFORM fcustomer(iflag:=1, iledgercode:=iledgercode, icompany:=icompany, ienglishname:=ienglishname,
						  ishortcode:=ishortcode, ienglishadd1:=ienglishadd1, ienglishadd2:=ienglishadd2,
						  ienglishadd3:=ienglishadd3, ipincode:=ipincode, istatecode:=istatecode,
						  igsttype:=igsttype, igstinno:=igstinno, imobileno1:=imobileno1, imobileno2:=imobileno2,
						  itelephoneno:=itelephoneno, iregionalname:=iregionalname, iregionaladd1:=iregionaladd1,
						  iregionaladd2:=iregionaladd2, iregionaladd3:=iregionaladd3, icreditallowed:=icreditallowed,
						  icreditdays:=icreditdays, icreditlimit:=icreditlimit, ibillslimit:=ibillslimit,
						  isms:=isms, ioverduebilling:=ioverduebilling, ifreight:=ifreight, iloading:=iloading,
						  idiscount:=idiscount, ipromotion:=ipromotion, iloyalty:=iloyalty, istatus:=istatus,
						  iprice_level:=iprice_level, iuserid:=iuserid, icusttype:=icusttype, iareaid:=iareaid);
		CLOSE icursor;
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 8)	--cash discount entry
	THEN
		UPDATE customers SET allow_discount = (CASE WHEN allow_discount = true THEN false ELSE true END) WHERE cust_id = iledgercode;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 9)	--update customer detail from cell phone
	THEN
		SELECT faudit_log(iflag=>2, ilog_screen=>1, ilog_keyno=>iledgercode) INTO originalrec;
		UPDATE customers
			SET cust_phone1 = imobileno1, cust_phone2 = imobileno2, pan_no = ipan_no, aadhar_no = iaadhar_no
			WHERE cust_id = iledgercode RETURNING cust_ename INTO ienglishname;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;		
	END IF;
END;
$BODY$;


--add godown function
DROP FUNCTION public.fgodown_master;
CREATE OR REPLACE FUNCTION public.fgodown_master(
	iflag integer DEFAULT NULL::integer,
	igodown_id integer DEFAULT NULL::integer,
	igodown_name character varying DEFAULT NULL::character varying,
	igodown_short character varying DEFAULT NULL::character varying,
	igodown_sort integer DEFAULT NULL::integer,
	igodown_volume integer DEFAULT NULL::integer,
	idel_sheet boolean DEFAULT NULL::boolean,
	isplit_stock boolean DEFAULT NULL::boolean,
	igodown_active character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM godowns WHERE godown_id = igodown_id) 
		THEN	
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_ename, ledger_short, ledger_tname, active_status,
				status, ledger_entry, is_godown, state_code, gst_type, state_name)
				VALUES (0, 4, concat(igodown_name, '(Godown)'), igodown_short, igodown_name, true, true, false, true, '33', 'UnRegistered', 'Tamil Nadu')
						RETURNING ledger_code INTO igodown_id;

			INSERT INTO public.godowns
				(godown_id, godown_name, godown_short, del_sheet, split_stock, godown_volume, godown_sort,
				 godown_active, status)
				VALUES (igodown_id, igodown_name, igodown_short, idel_sheet, isplit_stock, igodown_volume,
						igodown_sort, igodown_active, true);
						
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, iuser_id=>iuser_id);
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>8, ilog_keyno=>igodown_id) INTO source_json;
			
			UPDATE public.acc_ledgers
				SET ledger_ename = igodown_name, ledger_short = igodown_short, ledger_tname = igodown_name,
					active_status = (CASE WHEN igodown_active = 'Y' THEN true ELSE false END)
				WHERE ledger_code = igodown_id;
					
			UPDATE public.godowns
				SET godown_name = igodown_name, godown_short = igodown_short, del_sheet = idel_sheet,
					split_stock = isplit_stock, godown_volume = igodown_volume, godown_sort = igodown_sort,
					godown_active = igodown_active
				WHERE godown_id = igodown_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;

		OPEN icursor FOR 
		SELECT igodown_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM godowns WHERE godown_id = igodown_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers SET status = false WHERE ledger_code = igodown_id;
		UPDATE godowns SET status = false WHERE godown_id = igodown_id RETURNING godown_name INTO igodown_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>8, ilog_keyno=>igodown_id, ilog_keyname=>igodown_name, iuser_id=>iuser_id);
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM godowns WHERE lower(godown_name) = lower(igodown_name) AND godown_id != igodown_id AND status = true;
		RETURN icursor;		
	END IF;
END;
$BODY$;

DROP FUNCTION public.feinvoice_system;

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
    VOLATILE 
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
		SELECT SAL.*, COMP.comp_gst_no, COMP.comp_name, COMP.comp_address1, COMP.comp_address2, COMP.comp_address3, COMP.comp_pin
			FROM public.sales_tranlog SAL
				 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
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
						'TransMode', SAL.ewb_transmode::text,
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
		
	ELSIF (iflag = 14)	--generate e-Invoice JSON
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
      									'Discount', 0,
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
                        				'HsnCd', left(ITEM.item_com_code,4),
					 					'Qty', ROUND(SUM(SD.item_qty),3),
										'FreeQty', 0,
					 					'Unit', split_part(UNIT.unit_code,'-',1),
					 					'UnitPrice', ROUND(SD.rate_btax,3),
					 					--'TotAmt', ROUND(SUM(SD.item_qty) * SD.rate_btax,2),
					 					--'Discount', ROUND(SD.item_discount+SD.sch_disc_amt+SD.bill_schm_amt+SD.cash_disc_amt, 2),										
					 					'TotAmt', ROUND(SD.item_gross_amt,2),
					 					'Discount', ROUND(SD.cash_disc_amt,2),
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
										SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true
									GROUP BY
										SD.item_slno, ITEM.item_ename, ITEM.item_com_code, UNIT.unit_desc, SD.item_gross_amt, SD.item_tax_perc,
										SD.item_gross_amt, SD.sgst_perc, SD.cgst_perc, SD.igst_perc, SD.cess_perc, SD.rate_btax,
								 		SD.item_discount, SD.sch_disc_amt, SD.bill_schm_amt, SD.cash_disc_amt, SD.net_amount,
								 		SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, UNIT.unit_code, SD.service_item
									ORDER BY SD.item_slno) item),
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
		
	ELSIF (iflag = 16)	--eway bill generation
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
					'fromGstin', COMP.comp_gst_no,
					'fromTrdName', COMP.comp_name,
					'fromAddr1', COMP.comp_address1,
					'fromAddr2', COMP.comp_address2,
					'fromPlace', COMP.comp_address3,
					'fromPincode', CASE WHEN COMP.comp_pin = '' THEN null ELSE COMP.comp_pin::int END,
					'fromStateCode', COMP.state_code::int,
					'actFromStateCode', CASE WHEN SAL.dispatch_stcd is null THEN COMP.state_code::int ELSE SAL.dispatch_stcd::int END,
				
					'toGstin', CASE WHEN SAL.cust_gsttype = 'UnRegistered' THEN 'URP' ELSE SAL.cust_gstin END,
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
					--'TotNonAdvolVal', 0,
					--'OthValue', 0,
					'otherValue', 0,
					'totInvValue', SAL.bill_value,
				
					'transactionType', SAL.ewb_tratype,
					'dispatchFromGSTIN', SAL.dispatch_gstin,
					'dispatchFromTradeName', SAL.dispatch_trdnm,
					'shipToGSTIN', SAL.ship_gstin,
					'shipToTradeName', SAL.ship_trdnm,
				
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
                        				'hsnCode', left(ITEM.item_com_code,4),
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
										SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true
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
	END IF;
END;
$BODY$;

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
		SELECT
			SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.igst_amt)::DECIMAL(15,2) AS igst,
			SUM(SD.cgst_amt)::DECIMAL(15,2) AS cgst, SUM(SD.sgst_amt)::DECIMAL(15,2) AS sgst,
			SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
		FROM			
			sales SAL
			INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
			INNER JOIN LATERAL (
				SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
					FROM sale_details SD
					WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND (SD.item_tax_perc > 0 OR SD.cess_amt > 0)
			) SD ON SD.voucher_no = SAL.voucher_no
		WHERE
			SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND
			SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND
			(SAL.state_code = COMP.state_code OR (SAL.state_code != COMP.state_code AND SAL.gst_type = 'Regular'));
		RETURN icursor;
		
	ELSIF (iflag = 2) --outward taxable supplies (zero rated)
	THEN 
		OPEN icursor FOR
		SELECT
			SUM(SD.item_gross_amt)::DECIMAL(15,2) AS taxable, SUM(SD.cess_amt)::DECIMAL(15,2) AS cess
		FROM			
			sales SAL
			INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
			INNER JOIN LATERAL (
				SELECT DISTINCT SD.item_slno, SD.voucher_no, SD.item_gross_amt, SD.cgst_amt, SD.sgst_amt, SD.igst_amt, SD.cess_amt
					FROM sale_details SD
					WHERE SD.acc_year = iacc_year AND SD.voucher_no = SAL.voucher_no AND SD.status = true AND SD.item_tax_perc = 0
			) SD ON SD.voucher_no = SAL.voucher_no
		WHERE
			SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND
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
		SELECT json_strip_nulls(json_build_object('gstin', igstn_no, 'fp', to_char(ifrom_date,'MMyyyy'), 'version', 'GST3.1.4', 'hash', 'hash',
			 	'b2b', (
					SELECT json_agg(json_build_object('ctin', SAL.gst_no, 'inv', SAL.sub_task))
						FROM (
							SELECT CUST.gst_no, json_agg(json_build_object('inum', SAL.bill_refno, 'idt', to_char(SAL.sale_date, 'dd-MM-yyyy'), 'val', SAL.bill_amt, 'pos', SAL.state_code, 'rchrg', 'N', 'inv_type', 'R', 'itms', SD.inv_items)) AS sub_task
								FROM sales SAL											
									 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
							 		 INNER JOIN LATERAL (
						 				SELECT json_agg(json_build_object('num', (SALDET.item_tax_perc*100)+1, 'itm_det', SALDET.item_det)) AS inv_items
					 						FROM (
												SELECT SALITEM.item_tax_perc, json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'camt', SUM(SALITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SALITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SALITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2)) AS item_det
													FROM (SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
											  				FROM sale_details
															WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND item_tax_perc != 0) SALITEM
					 										GROUP BY SALITEM.item_tax_perc) SALDET
				 		 				) SD ON true
								WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.gst_type = 'Regular' AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true
								GROUP BY CUST.gst_no
								ORDER BY CUST.gst_no) SAL),
			'b2cs', (
				SELECT json_agg(SAL.json_obj)
					FROM (
						SELECT json_build_object('sply_ty', CASE WHEN COMP.state_code = SAL.state_code THEN 'INTRA' ELSE 'INTER' END, 'rt', SD.item_tax_perc, 'typ', 'OE', 'pos', SAL.state_code, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SD.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)) AS json_obj
							FROM sales SAL
						 		 INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id	
						 		 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
						 		 INNER JOIN LATERAL (
									SELECT DISTINCT item_slno, voucher_no, item_gross_amt, item_tax_perc, cgst_amt, sgst_amt, igst_amt, cess_amt
										FROM sale_details
										WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND status = true AND item_tax_perc != 0
						 		 ) SD ON SD.voucher_no = SAL.voucher_no
							WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.gst_type != 'Regular' AND ((COMP.state_code != SAL.state_code AND SAL.bill_amt <= 250000) OR (COMP.state_code = SAL.state_code))
							GROUP BY SD.item_tax_perc, SAL.state_code, COMP.state_code)SAL),
			'b2cl', (
				SELECT json_agg(json_build_object('pos', SAL.state_code, 'inv', SAL.sub_task))
					FROM (
						SELECT SAL.state_code, json_agg(json_build_object('inum', SAL.bill_refno, 'idt', to_char(SAL.sale_date, 'dd-MM-yyyy'), 'val', SAL.bill_amt, 'itms', SD.inv_items)) AS sub_task
							FROM sales SAL
				 				 INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('num', (SALDET.item_tax_perc*100)+1, 'itm_det', SALDET.item_det)) AS inv_items
					 					FROM (
											SELECT SALITEM.item_tax_perc, json_build_object('txval', SUM(SALITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SALITEM.item_tax_perc, 'iamt', SUM(SALITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SALITEM.cess_amt)::DECIMAL(15,2)) AS item_det
												FROM (
													SELECT item_slno, item_tax_perc, item_gross_amt, igst_amt, cess_amt
									  					FROM sale_details
					 									WHERE acc_year = iacc_year AND voucher_no = SAL.voucher_no AND item_tax_perc != 0) SALITEM
												GROUP BY SALITEM.item_tax_perc) SALDET
				 				  ) SD ON true
					WHERE SAL.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND COMP.state_code != SAL.state_code AND SAL.bill_amt > 250000 AND SAL.gst_type != 'Regular' AND SAL.status = true		
					GROUP BY SAL.state_code
					ORDER BY SAL.state_code) SAL),
			'cdnr', (
				SELECT json_agg(json_build_object('ctin', SR.gst_no, 'nt', SR.sub_task))
					FROM (
						SELECT CUST.gst_no, json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'pos', SR.state_code, 'rchrg', 'N', 'itms', SRD.inv_items, 'inv_type', 'R')) AS sub_task
							FROM sales_return SR
				 				 INNER JOIN customers CUST ON CUST.cust_id = SR.sr_cust_id
				 				 INNER JOIN LATERAL (
					 				SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 					FROM (
											SELECT SRITEM.item_tax_perc, json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'camt', SUM(SRITEM.cgst_amt)::DECIMAL(15,2), 'samt', SUM(SRITEM.sgst_amt)::DECIMAL(15,2), 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2)) AS item_det
												FROM (
													SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
									  					FROM sale_return_details
					 									WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 					GROUP BY SRITEM.item_tax_perc) SRDET
				 				  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type = 'Regular' AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true					
					GROUP BY CUST.gst_no
					ORDER BY CUST.gst_no) SR),
			'cdnur', (
				SELECT json_agg(json_build_object('nt_num', SR.return_refno, 'nt_dt', to_char(SR.sr_date, 'dd-MM-yyyy'), 'ntty', 'C', 'val', SR.sr_amount, 'typ', 'B2CL', 'itms', SRD.inv_items, 'pos', SR.state_code)) AS sub_task
					FROM sales_return SR
				 		 INNER JOIN companys COMP ON COMP.comp_id = SR.company_id
				 		 INNER JOIN LATERAL (
					 		SELECT json_agg(json_build_object('itm_det', SRDET.item_det, 'num', (SRDET.item_tax_perc*100)+1)) AS inv_items
					 			FROM (
									SELECT SRITEM.item_tax_perc, json_build_object('txval', SUM(SRITEM.item_gross_amt)::DECIMAL(15,2), 'rt', SRITEM.item_tax_perc, 'iamt', SUM(SRITEM.igst_amt)::DECIMAL(15,2), 'csamt', SUM(SRITEM.cess_amt)::DECIMAL(15,2)) AS item_det
										FROM (
											SELECT item_slno, item_tax_perc, item_gross_amt, cgst_amt, sgst_amt, igst_amt, cess_amt
									  			FROM sale_return_details
					 							WHERE acc_year = iacc_year AND voucher_no = SR.voucher_no AND item_tax_perc != 0) SRITEM
					 				GROUP BY SRITEM.item_tax_perc) SRDET
				 		  ) SRD ON true
					WHERE SR.acc_year = iacc_year AND SR.company_id = icompany_id AND SR.gst_type != 'Regular' AND COMP.state_code != SR.state_code AND SR.sr_date::date BETWEEN ifrom_date AND ito_date AND SR.status = true),
			'nil', (
				SELECT json_build_object('inv', json_build_object('0', NILR.INTRB2B, '1', NILR.INTRAB2B, '2', NILR.INTRB2C, '3', NILR.INTRAB2C))
					FROM (
						SELECT
							json_build_object('sply_ty', 'INTRB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code != SD.comp_state_code THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2B, 
							json_build_object('sply_ty', 'INTRAB2B', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type = 'Regular' AND SD.state_code = SD.comp_state_code THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2B,
							json_build_object('sply_ty', 'INTRB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code != SD.comp_state_code THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRB2C,
    						json_build_object('sply_ty', 'INTRAB2C', 'expt_amt', 0, 'nil_amt', SUM(CASE WHEN SD.gst_type != 'Regular' AND SD.state_code = SD.comp_state_code THEN SD.net_amount ELSE 0 END)::DECIMAL(15,2), 'ngsup_amt', 0) AS INTRAB2C
						FROM (
							SELECT DISTINCT SD.item_slno, SD.net_amount, SAL.gst_type, SAL.state_code, COMP.state_code AS comp_state_code
								FROM sale_details SD
			 						 INNER JOIN sales SAL ON SAL.voucher_no = SD.voucher_no
			 					 	INNER JOIN companys COMP ON COMP.comp_id = SAL.company_id
								WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date AND SAL.status = true AND SD.item_tax_perc = 0
						) SD)NILR),
			'hsn', (
				SELECT json_build_object('data', json_agg(DAT.param))
					FROM (
						SELECT json_build_object('num', row_number() over(), 'hsn_sc', SD.item_com_code, 'uqc', split_part(SD.unit_code,'-',1), 'qty', SUM(SD.item_qty)::DECIMAL(15,2), 'rt', SD.item_tax_perc, 'txval', SUM(SD.item_gross_amt)::DECIMAL(15,2), 'iamt', SUM(SD.igst_amt)::DECIMAL(15,2), 'samt', SUM(SD.sgst_amt)::DECIMAL(15,2), 'camt', SUM(SD.cgst_amt)::DECIMAL(15,2), 'csamt', SUM(SD.cess_amt)::DECIMAL(15,2)) AS param
							FROM (
								SELECT SD.voucher_no, SD.item_slno, ITEM.item_com_code, SUM(SD.item_qty)::DECIMAL(15,2) AS item_qty, SD.item_tax_perc,
							   			SD.net_amount, SD.item_gross_amt, SD.igst_amt, SD.cgst_amt, SD.sgst_amt, SD.cess_amt, UNIT.unit_code
									FROM sale_details SD
							 			INNER JOIN sales SAL ON SAL.voucher_no = SD.voucher_no
										INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
							 			INNER JOIN units UNIT ON UNIT.unit_id = SD.unit_id
									WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND SAL.company_id = icompany_id AND SAL.status = true AND SAL.sale_date::date BETWEEN ifrom_date AND ito_date
									GROUP BY SD.voucher_no, SD.item_slno, ITEM.item_com_code, SD.net_amount, SD.item_gross_amt, SD.igst_amt,  SD.cgst_amt, SD.sgst_amt, SD.cess_amt, SD.item_tax_perc, UNIT.unit_code) SD
						GROUP BY SD.item_com_code, SD.item_tax_perc, SD.unit_code
						ORDER BY SD.item_com_code) DAT)));
		RETURN icursor;
		
	ELSIF (iflag = 9)
	THEN
		OPEN icursor FOR
		SELECT comp_name, comp_gst_no FROM companys WHERE comp_id = icompany_id;
		RETURN icursor;
	END IF;
END;
$BODY$;


--add sales function
DROP FUNCTION public.floyalty_schemes;

CREATE OR REPLACE FUNCTION public.floyalty_schemes(
	iflag integer DEFAULT NULL::integer,
	ils_id integer DEFAULT NULL::integer,
	ils_name character varying DEFAULT NULL::character varying,
	ils_start timestamp without time zone DEFAULT NULL::timestamp without time zone,
	ils_end timestamp without time zone DEFAULT NULL::timestamp without time zone,
	iactive_status boolean DEFAULT NULL::boolean,
	ils_type character varying DEFAULT NULL::character varying,
	ibill_type character varying DEFAULT NULL::character varying,
	icust_type character varying DEFAULT NULL::character varying,
	icustomer_array character varying DEFAULT NULL::character varying,
	icompany_id integer DEFAULT NULL::integer,
	iitem_type character varying DEFAULT NULL::character varying,
	irecurring_pv boolean DEFAULT NULL::boolean,
	iaccumulate_pv boolean DEFAULT NULL::boolean,
	iitemxml character varying DEFAULT NULL::character varying,
	iprizexml character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iregional boolean DEFAULT NULL::boolean,
	iamount_eachpv numeric DEFAULT NULL::numeric)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml   	  XML;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM loyalty_schemes WHERE ls_id = ils_id)
		THEN
			INSERT INTO public.loyalty_schemes(
				company_id, ls_name, ls_start, ls_end, ls_type, recurring_pv, accumulate_pv, bill_type,
				cust_type, item_type, customer_array, active_status, status, amount_eachpv)
				VALUES (icompany_id, ils_name, ils_start, ils_end, ils_type, irecurring_pv, iaccumulate_pv,
						ibill_type, icust_type, iitem_type, string_to_array(icustomer_array, ',')::int[],
						iactive_status, true, iamount_eachpv) RETURNING ls_id INTO ils_id;
		ELSE
			DELETE FROM loyalty_pv WHERE ls_id = ils_id;
			DELETE FROM loyalty_prize WHERE ls_id = ils_id;
		
			UPDATE public.loyalty_schemes
				SET	company_id = icompany_id, ls_name = ils_name, ls_start = ils_start, ls_end = ils_end,
					ls_type = ils_type, recurring_pv = irecurring_pv, accumulate_pv = iaccumulate_pv,
					bill_type = ibill_type, cust_type = icust_type, item_type = iitem_type,
					customer_array = string_to_array(icustomer_array, ',')::int[],
					active_status = iactive_status, amount_eachpv = iamount_eachpv
				WHERE ls_id = ils_id;
		END IF;	
		
		FOREACH ixml in array xpath('//PVList', XMLPARSE(CONTENT iitemxml))
		LOOP
			INSERT INTO public.loyalty_pv
				(ls_id, item_group_id, unit_id, invoice_range, foreach_range, pv, pv_factor)
				VALUES (ils_id, ((xpath('//item_group_id/text()', ixml))[1]::text)::integer,
						((xpath('//unit_id/text()', ixml))[1]::text)::integer,
					   	((xpath('//invoice_range/text()', ixml))[1]::text)::numeric,
						((xpath('//foreach_range/text()', ixml))[1]::text)::numeric,
					   	((xpath('//pv/text()', ixml))[1]::text)::numeric,
					   	(((xpath('//pv/text()', ixml))[1]::text)::numeric / ((xpath('//foreach_range/text()', ixml))[1]::text)::numeric)::DECIMAL(15,4));
		END LOOP;
		
		FOREACH ixml in array xpath('//PrizeList', XMLPARSE(CONTENT iprizexml))
		LOOP
			INSERT INTO public.loyalty_prize
				(ls_id, pv_exceeds, prize_item, prize_uom, is_repeated)
				VALUES (ils_id, ((xpath('//pv_exceeds/text()', ixml))[1]::text)::numeric,
					   	((xpath('//prize_item/text()', ixml))[1]::text)::integer, 
						((xpath('//prize_uom/text()', ixml))[1]::text)::integer,
				       	((xpath('//is_repeated/text()', ixml))[1]::text)::boolean);
		END LOOP;
		
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) --select scheme
	THEN
		OPEN icursor FOR
		SELECT * FROM loyalty_schemes WHERE ls_id = ils_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4) --select customers
	THEN
		OPEN icursor FOR
		SELECT TMP.*
			FROM
				loyalty_schemes SCHEME
				LEFT JOIN LATERAL (
					SELECT type_id AS group_id, type_name AS group_name FROM cust_types WHERE type_id = ANY(SCHEME.customer_array) AND SCHEME.cust_type = 'Selected Types'
					UNION ALL
					SELECT area_id, area_name FROM area_master WHERE area_id = ANY(SCHEME.customer_array) AND SCHEME.cust_type = 'Selected Areas'
					UNION ALL
					SELECT cust_id, CASE WHEN iregional THEN cust_tname ELSE cust_ename END FROM customers WHERE cust_id = ANY(SCHEME.customer_array) AND SCHEME.cust_type = 'Selected Customers'
				) TMP ON true
			WHERE
				SCHEME.ls_id = ils_id -- AND TMP.group_id > 0
			ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 5) --select pv detail
	THEN
		OPEN icursor FOR
		SELECT
			TMP.*, PV.item_group_id, PV.unit_id, PV.invoice_range, PV.foreach_range, PV.pv
			FROM
				loyalty_pv PV
				INNER JOIN loyalty_schemes SCHEME ON SCHEME.ls_id = PV.ls_id
				LEFT JOIN LATERAL (
					SELECT category_name AS group_name, '' AS unit_desc FROM item_categories WHERE category_id = PV.item_group_id AND SCHEME.item_type = 'Selected Brands'
					UNION ALL
					SELECT item_group_name, '' FROM item_group_master WHERE item_group_id = PV.item_group_id AND SCHEME.item_type = 'Selected Groups'
					UNION ALL
					SELECT CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END, UNIT.unit_desc FROM item_master ITEM LEFT JOIN units UNIT ON UNIT.unit_id = PV.unit_id WHERE ITEM.item_id = PV.item_group_id AND SCHEME.item_type = 'Selected Items'
				)TMP ON true
			WHERE
				PV.ls_id = ils_id
			ORDER BY
				PV.serial_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) --select prize
	THEN
		OPEN icursor FOR
		SELECT
			PRIZE.pv_exceeds, PRIZE.prize_item, PRIZE.prize_uom, UNIT.unit_desc,
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN is_repeated THEN 'Yes' ELSE 'No' END AS repeated
			FROM
				loyalty_prize PRIZE
				INNER JOIN item_master ITEM ON ITEM.item_id = PRIZE.prize_item
				INNER JOIN units UNIT ON UNIT.unit_id = PRIZE.prize_uom
			WHERE
				PRIZE.ls_id = ils_id
			ORDER BY
				PRIZE.serial_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7)	--prize for current pv
	THEN
		OPEN icursor FOR
		SELECT
			CUST.cust_id, SUM(bill_pv) AS balancepv, GIFT.item_ename, GIFT.pv_exceeds, SCHEME.recurring_pv,
			CASE WHEN iregional THEN CUST.cust_tname ELSE CUST.cust_ename END AS cust_name, CUST.cust_phone1,
			CASE
				WHEN GIFT.is_repeated THEN trunc(SUM(SAL.bill_pv) / GIFT.pv_exceeds, 0)::numeric
				WHEN GIFT.pv_exceeds is not null THEN 1
			END AS prize_qty
			FROM
				loyalty_sales SAL
				INNER JOIN customers CUST ON CUST.cust_id = SAL.customer_id
				INNER JOIN loyalty_schemes SCHEME ON SCHEME.ls_id = SAL.ls_id
				LEFT JOIN LATERAL (
					SELECT ITEM.item_ename, PRIZE.is_repeated, PRIZE.pv_exceeds
						FROM loyalty_prize PRIZE
							 INNER JOIN item_master ITEM ON ITEM.item_id = PRIZE.prize_item
						WHERE PRIZE.ls_id = SAL.ls_id AND
							  PRIZE.pv_exceeds <= (SELECT sum(bill_pv) FROM loyalty_sales WHERE ls_id = ils_id AND customer_id = icompany_id AND status = true)
						ORDER BY PRIZE.serial_id DESC LIMIT 1
				) GIFT ON true
			WHERE
				SAL.ls_id = ils_id AND SAL.customer_id = icompany_id AND SAL.status = true
			GROUP BY
				CUST.cust_id, CUST.cust_ename, GIFT.item_ename, GIFT.is_repeated, GIFT.pv_exceeds,
				SCHEME.recurring_pv, CUST.cust_phone1;
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 8)	--insert redeem
	THEN
		INSERT INTO public.loyalty_sales(
			voucher_no, ls_id, customer_id, bill_pv, sale_date, crdr, remarks, status)
			VALUES (-1, ils_id, icompany_id, -ibill_type::numeric, NOW(), 'Dr', 'Redeem', true);
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 11)	--select item group
	THEN
		IF (iitem_type = 'Selected Items')
		THEN
			OPEN icursor FOR
			SELECT
				CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				RATE.unit_id, UOM.unit_desc
				FROM
					item_master ITEM
					INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
					INNER JOIN units UOM ON UOM.unit_id = RATE.unit_id
				WHERE
					ITEM.item_id = ils_id;
		ELSIF (iitem_type = 'Selected Groups')
		THEN
			OPEN icursor FOR
			SELECT item_group_name AS item_name, '' AS unit_id, '' AS unit_desc FROM item_group_master WHERE item_group_id = ils_id;
		ELSIF (iitem_type = 'Selected Brands')
		THEN
			OPEN icursor FOR
			SELECT category_name AS item_name, '' AS unit_id, '' AS unit_desc FROM item_categories WHERE category_id = ils_id;
		END IF;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 12)	--select customer group
	THEN
		IF (icust_type = 'Selected Customers')
		THEN
			OPEN icursor FOR
			SELECT CASE WHEN iregional THEN cust_tname ELSE cust_ename END AS cust_name FROM customers WHERE cust_id = ils_id;
			RETURN NEXT icursor;
		ELSIF (icust_type = 'Selected Types')
		THEN
			OPEN icursor FOR
			SELECT type_name AS cust_name FROM cust_types WHERE type_id = ils_id;
			RETURN NEXT icursor;
		ELSIF (icust_type = 'Selected Areas')
		THEN
			OPEN icursor FOR
			SELECT area_name AS cust_name FROM area_master WHERE area_id = ils_id;
			RETURN NEXT icursor;
		END IF;
		
	ELSIF (iflag = 13)	--prize product
	THEN
		OPEN icursor FOR
		SELECT
			CASE WHEN iregional THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name, RATE.unit_id, UOM.unit_desc
			FROM
				item_master ITEM
				INNER JOIN item_unit_rates RATE ON RATE.item_id = ITEM.item_id AND RATE.unit_slno = 0
				INNER JOIN units UOM ON UOM.unit_id = RATE.unit_id
			WHERE
				ITEM.item_id = ils_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 14)	--delete
	THEN
		UPDATE loyalty_schemes SET status = false WHERE ls_id = ils_id;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 15) --loyalty programs
	THEN 		
		OPEN icursor FOR
		SELECT ls_id, ls_name FROM loyalty_schemes WHERE active_status = true AND status = true ORDER BY ls_id;
		RETURN NEXT icursor;	
		
	ELSIF (iflag = 16)	--select customer using mobile no
	THEN
		OPEN icursor FOR
		SELECT cust_id FROM customers WHERE REPLACE(cust_phone1,' ','') = REPLACE(ils_name,' ','') LIMIT 1;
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
	idoc_type character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE ixml              XML;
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
DECLARE pvfactor          NUMERIC DEFAULT 0;
DECLARE pvqty             NUMERIC DEFAULT 0;
DECLARE balancepv         NUMERIC DEFAULT 0;

DECLARE auditjson JSON;

BEGIN
	IF (iflag = 1)	-- insert
	THEN
		deltaken = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 20);
		closeorder = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 19);
		mastercost = (SELECT CASE WHEN conf_value = 'Yes' THEN true ELSE false END FROM configs WHERE conf_id = 32);
		otherstate = (SELECT CASE WHEN istate_code = COMP.state_code THEN false ELSE true END FROM companys COMP WHERE COMP.comp_id = icompany_id);

		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		IF NOT EXISTS (SELECT 1 FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no)
		THEN
			SELECT CONCAT(CASE WHEN invoice_no_type = 'User Wise' THEN (SELECT CONCAT(invoice_prefix, '/') FROM users_list WHERE user_id = iuser_id) END ,
						  CASE WHEN category_short  = '' THEN ''::text ELSE CONCAT(category_short, '/') END,
						  CASE WHEN category_config = 'N' THEN ''::text ELSE CONCAT(SUBSTRING(iacc_year,3,2),'-',SUBSTRING(iacc_year,8,2), '/') END,
						  CASE WHEN invoice_no_type = 'Reset Monthly' THEN CONCAT(to_char(isale_date, 'MM-yy'),'/') END,
						  CASE WHEN invoice_no_type = 'Reset Daily' THEN CONCAT(to_char(isale_date, 'Mon-dd'), '/') END),
					invoice_no_type INTO prefix, billnotype
				FROM sales_categories
				WHERE category_id = isale_category;
			
			SELECT COALESCE(max(sale_no),0)+1 INTO isale_no
				FROM sales
				WHERE acc_year = iacc_year AND company_id = icompany_id AND sale_category = isale_category AND
					  CASE WHEN billnotype = 'Reset Daily' THEN sale_date::date = isale_date::date
					  	   WHEN billnotype = 'Reset Monthly' THEN to_char(sale_date, 'yyyy/MM') = to_char(isale_date, 'yyyy/MM')
				    	   WHEN billnotype = 'User Wise' THEN user_id = iuser_id ELSE sale_no > 0 END;

			ibill_refno = CONCAT(prefix, isale_no::text);
			SELECT COALESCE(max(voucher_slno), 0)+1 INTO voucherslno
				FROM acc_voucher_header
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, dispatch_id
				INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, idispatch_id
				FROM sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
			IF (tempstring = 'Mobile Order')
			THEN
				UPDATE web_order_detail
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

			UPDATE stocks
				SET stock = (stock - SAL.qty)
				FROM (SELECT stock_id, sum(item_qty) AS qty FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no GROUP BY stock_id) SAL
				WHERE stocks.acc_year = iacc_year AND stocks.stock_id = SAL.stock_id;
				
			DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.loyalty_sales WHERE voucher_no = ivoucher_no;
			DELETE FROM public.salesman_commision WHERE voucher_no = ivoucher_no;
			DELETE FROM public.sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;			
			DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM public.deleted_transactions WHERE voucher_no = ivoucher_no;
			
			UPDATE public.acc_voucher_header
				SET	voucher_date = isale_date, bill_date = isale_date, bill_amount = ibill_amt,
					ledger_code = isale_cust_id, user_id = iuser_id, counter = icounter, status = true
				WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
		END IF;
		
		IF (icredit_amount > 0)
		THEN
			INSERT INTO public.acc_pendings
				(voucher_no, acc_year, company_id, voucher_code, voucher_date, voucher_refno, user_refno,
				 trans_type, on_acc_no, cr_dr, origin_voucher, ledger_code, bill_date, bill_refno, due_date,
				 bill_amount, payable, status, acc_refno, session_id, user_id, remarks)
				VALUES (ivoucher_no, iacc_year, icompany_id, 5, isale_date::date, ibill_refno, '', 'R', 0, 'Cr',
						ivoucher_no, isale_cust_id, isale_date::date, ibill_refno, isale_date::date + (interval '1 day' * idue_days),
				 		ibill_amt, icredit_amount, true, ibill_refno, isession_id, iuser_id, iremarks);
		END IF;
		
		--tender list
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				INSERT INTO public.loyalty_sales(
					voucher_no, ls_id, customer_id, bill_pv, sale_date, crdr, remarks, status)
					(SELECT
						ivoucher_no, ls_id, isale_cust_id, -(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/amount_eachpv)::numeric(7,2),
						isale_date, 'Dr', 'Redeem from Sales', true
						FROM loyalty_schemes
						WHERE ls_id = 1);
						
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
		
		ixml = XMLPARSE(CONTENT iewb_detail);
		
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
			total_weight, dispatch_id, gst_type, state_code, packed_by, bill_del, doc_type)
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
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type) RETURNING sale_id INTO saleid;
					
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
					iremarks, isale_cust_id, (xpath('//cust_name/text()', ixml))[1]::text,
					(xpath('//cust_addr1/text()', ixml))[1]::text, (xpath('//cust_addr2/text()', ixml))[1]::text,
					(xpath('//cust_addr3/text()', ixml))[1]::text, (xpath('//cust_loc/text()', ixml))[1]::text,
					((xpath('//cust_pin/text()', ixml))[1]::text)::integer, (xpath('//cust_stdcd/text()', ixml))[1]::text,
					igst_type, (xpath('//cust_gstin/text()', ixml))[1]::text,
					(xpath('//cust_ecom_gstin/text()', ixml))[1]::text, 'N', 'N',
					(xpath('//supply_type/text()', ixml))[1]::text, ((xpath('//subsupply_type/text()', ixml))[1]::text)::integer,
					CASE WHEN idoc_type = 'Tax Invoice' THEN 'INV' ELSE 'BIL' END, (xpath('//ewb_vehno/text()', ixml))[1]::text,
					((xpath('//ewb_transmode/text()', ixml))[1]::text)::integer, (xpath('//ewb_transid/text()', ixml))[1]::text,
					(xpath('//ewb_transnam/text()', ixml))[1]::text, ((xpath('//ewb_distance/text()', ixml))[1]::text)::integer,
					(xpath('//ewb_docno/text()', ixml))[1]::text, ((xpath('//ewb_docdate/text()', ixml))[1]::text)::date,
					(xpath('//ewb_vehtype/text()', ixml))[1]::text, ((xpath('//ewb_tratype/text()', ixml))[1]::text)::integer,
					(xpath('//ship_trdnm/text()', ixml))[1]::text, (xpath('//ship_addr1/text()', ixml))[1]::text,
					(xpath('//ship_addr2/text()', ixml))[1]::text, (xpath('//ship_addr3/text()', ixml))[1]::text,
					(xpath('//ship_loc/text()', ixml))[1]::text, ((xpath('//ship_pin/text()', ixml))[1]::text)::integer,
					(xpath('//ship_stcd/text()', ixml))[1]::text, (xpath('//ship_gstin/text()', ixml))[1]::text,
					(xpath('//dispatch_trdnm/text()', ixml))[1]::text, (xpath('//dispatch_addr1/text()', ixml))[1]::text,
					(xpath('//dispatch_addr2/text()', ixml))[1]::text, (xpath('//dispatch_addr3/text()', ixml))[1]::text,
					(xpath('//dispatch_loc/text()', ixml))[1]::text, ((xpath('//dispatch_pin/text()', ixml))[1]::text)::integer,
					(xpath('//dispatch_stcd/text()', ixml))[1]::text, true, iuser_id, 5,
				    (xpath('//ship_stnam/text()', ixml))[1]::text, (xpath('//dispatch_stnam/text()', ixml))[1]::text,
				    (xpath('//cust_stnam/text()', ixml))[1]::text);
					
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
								((xpath('//max_price/text()', ixml))[1]::text)::numeric, 0)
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
					 	salesman_id, remarks, status, price_level, service_item)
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
							   	(xpath('//service_item/text()', ixml))[1]);
								
						UPDATE public.stocks
							SET stock = (stock - balanceqty)
							WHERE acc_year = iacc_year AND stock_id = temprow.stock_id AND ((xpath('//service_item/text()', ixml))[1])::text = 'N';
			
						EXIT WHEN saleqty = 0;
				END LOOP;
			END LOOP;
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
        		SELECT ls_id, ls_type, item_type, accumulate_pv
					FROM
						loyalty_schemes SCHEME
						INNER JOIN customers CUST ON CUST.cust_id = isale_cust_id
					WHERE
						((CASE WHEN SCHEME.cust_type = 'Selected Areas' THEN SCHEME.customer_array @> ARRAY[CUST.area_id] END)
						 OR (CASE WHEN SCHEME.cust_type = 'Selected Types' THEN SCHEME.customer_array @> ARRAY[CUST.cust_type] END)
						 OR (CASE WHEN SCHEME.cust_type = 'Selected Customers' THEN SCHEME.customer_array @> ARRAY[isale_cust_id] END)
						 OR (SCHEME.cust_type = 'All Customers'))
						 AND isale_date::date BETWEEN SCHEME.ls_start::date AND SCHEME.ls_end::date
						 AND SCHEME.bill_type IN ('All', isale_type)
						 AND SCHEME.company_id IN (0, icompany_id) AND SCHEME.active_status = true
						 AND SCHEME.status = true
    		LOOP
				loyaltypv = 0;
				
				IF (temprow.ls_type = 'Item Master PV')
				THEN
					SELECT SUM(ITEM.loyalty_pv * SD.item_qty) INTO loyaltypv
						FROM sale_details SD
							 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
						WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true;
							
				ELSIF (temprow.ls_type = 'Invoice Amount')
				THEN
					SELECT SUM(INV.net_amount) INTO pvqty
					FROM (
						SELECT SD.net_amount
							FROM sale_details SD
								 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true
							GROUP BY SD.item_id, SD.unit_id, SD.net_amount
						) INV;
				
					SELECT pv_factor * pvqty INTO loyaltypv
						FROM loyalty_pv
						WHERE invoice_range <= pvqty AND ls_id = temprow.ls_id
						ORDER BY serial_id DESC LIMIT 1;
						
				ELSIF (temprow.ls_type = 'Invoice Item Amount')
				THEN
					FOR tempitemrow IN
						SELECT item_group_id, unit_id FROM loyalty_pv WHERE ls_id = temprow.ls_id
					LOOP
						SELECT SUM(INV.net_amount) INTO pvqty
						FROM (
							SELECT SD.net_amount
								FROM sale_details SD
									 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
								WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
									  CASE
								  		WHEN (temprow.item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.item_group_id
						    			WHEN (temprow.item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.item_group_id
								 		WHEN (temprow.item_type = 'Selected Items') THEN SD.item_id = tempitemrow.item_group_id AND SD.unit_id = tempitemrow.unit_id
								  	END
								GROUP BY SD.item_id, SD.unit_id, SD.net_amount
							)INV;

						SELECT (pv_factor * pvqty) INTO balancepv
							FROM loyalty_pv
							WHERE invoice_range <= pvqty AND item_group_id = tempitemrow.item_group_id AND
								  unit_id = tempitemrow.unit_id AND ls_id = temprow.ls_id
							ORDER BY serial_id DESC LIMIT 1;
							
						loyaltypv := loyaltypv + coalesce(balancepv, 0);
					END LOOP;						
					
				ELSIF (temprow.ls_type = 'Invoice Item Qty')
				THEN
					FOR tempitemrow IN
						SELECT item_group_id, unit_id FROM loyalty_pv WHERE ls_id = temprow.ls_id
					LOOP
						SELECT SUM(SD.item_qty) INTO pvqty
							FROM sale_details SD
								 INNER JOIN item_master ITEM ON ITEM.item_id = SD.item_id
							WHERE SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITEM.allow_loyalty = true AND
								  CASE
								  	WHEN (temprow.item_type = 'Selected Brands') THEN ITEM.item_category = tempitemrow.item_group_id
						    		WHEN (temprow.item_type = 'Selected Groups') THEN ITEM.item_group_id = tempitemrow.item_group_id
								 	WHEN (temprow.item_type = 'Selected Items') THEN SD.item_id = tempitemrow.item_group_id AND SD.unit_id = tempitemrow.unit_id
								  END;

						SELECT (pv_factor * pvqty) INTO balancepv
							FROM loyalty_pv
							WHERE invoice_range <= pvqty AND item_group_id = tempitemrow.item_group_id AND
								  unit_id = tempitemrow.unit_id AND ls_id = temprow.ls_id
							ORDER BY serial_id DESC LIMIT 1;
							
						loyaltypv := loyaltypv + coalesce(balancepv, 0);
					END LOOP;
				END IF;
				
				IF (loyaltypv > 0)
				THEN
					INSERT INTO public.loyalty_sales(
						ls_id, voucher_no, sale_date, customer_id, bill_qty, bill_pv, crdr, remarks, status)
						VALUES (temprow.ls_id, ivoucher_no, isale_date, isale_cust_id, ibill_amt,
							   loyaltypv::DECIMAL(15,2), 'Cr', concat('Bill No : ', ibill_refno), true);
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
				THEN true ELSE false END, sms_applicable
			INTO ienable_loyalty, ienable_freight, ienable_promotion
	FROM public.companys COMP WHERE COMP.comp_id = icompany_id;
	
	--sms sending
	SELECT CASE WHEN (auto_sms AND active_status AND ienable_promotion) THEN true ELSE false END INTO ienable_promotion
		FROM sms_settings WHERE sms_id = 2;		
	
	OPEN icursor FOR
	SELECT ivoucher_no AS voucher_no, ibill_refno AS bill_refno, iso_id AS so_no,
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
			(SELECT emp_name FROM employee_master WHERE emp_id = ANY(SAL.supervisor_id)) AS supervisor_name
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
			CASE WHEN SD.service_item = 'Y' THEN 'Y' ELSE 'N' END AS service_item,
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
				ITEM.allow_negative_stock, ITEM.batch_config, ITEM.allow_loyalty, ITEM.item_tname,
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
			UPDATE quotations
				SET quote_completed = false
				FROM sales SAL
				WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no AND
						quotations.acc_year = iacc_year AND quotations.voucher_no = SAL.so_id;
		END IF;
				
		DELETE FROM acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM delivery WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM loyalty_sales WHERE voucher_no = ivoucher_no;
		DELETE FROM salesman_commision WHERE voucher_no = ivoucher_no;
		--DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		--DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;		
		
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
		SELECT 1;
		RETURN NEXT icursor;
			
	ELSIF (iflag = 6)	--hold sales
	THEN
		IF (SELECT 1 FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND sales_held = true)
		THEN
			DELETE FROM sale_details WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			DELETE FROM sales WHERE acc_year = iacc_year AND voucher_no = ivoucher_no RETURNING sale_date INTO isale_date;
			DELETE FROM acc_voucher_header WHERE acc_year = iacc_year AND trans_id = ivoucher_no;
			ivoucher_no = 0;
		END IF;
		
		ibill_refno := (SELECT coalesce(max(sale_no)+1, 0) FROM sales WHERE sales_held = true);
		
		INSERT INTO public.acc_voucher_header(
			acc_year, company_id, voucher_code, voucher_no, voucher_slno, voucher_date,
			voucher_refno, bill_date, bill_refno, bill_amount, ledger_code, voucher_status, status,
			user_id, counter)
			VALUES (iacc_year, icompany_id, 5, ivoucher_no, voucherslno, isale_date::date,						
					ibill_refno, isale_date, ibill_refno, ibill_amt, isale_cust_id, true, false, iuser_id,
					icounter) RETURNING trans_id INTO ivoucher_no;
					
		INSERT INTO public.sales
			(voucher_no, acc_year, company_id, sale_date, sale_no, sale_cust_id, cust_name, cust_place,
			 cust_phone, so_id, so_no, so_date, sale_category, price_level, user_refno, bill_refno, order_type,
			 sale_type, due_days, salesman_id, loadman_id, driver_id, supervisor_id, vehicle_id, vehicle_no,
			 vehicle_tripno, enable_loading, enable_freight, enable_loyalty, enable_promotion, enable_commision,
			 items_count, bags_count, gross_amt, item_disc_amt, item_sch_disc, bill_sch_disc, item_tax_amt,
			 cess_amt, item_cooly, item_freight, cash_disc_perc, cash_disc_amt, free_disc_amt, other_charge,
			 round_off, bill_amt, sale_profit, disc_brands, cash_amount, bank_amount, credit_amount,
			 bank_account, print_count, del_chit_no, del_taken, sales_held, sales_valid, status,
			 user_id, counter, remarks, gst_type, state_code)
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
					SELECT SUM(bill_pv) AS cust_points
						FROM public.loyalty_sales
						WHERE customer_id = isale_cust_id AND ls_id = 1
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
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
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
			FROM ean_codes EAN
				 INNER JOIN item_master ITEM ON ITEM.item_id = EAN.item_id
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
			(SO.other_charge - SAL.other_charge) AS other_charge, SO.so_completed, SO.so_canceled, SO.packed_by,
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
			IUR.cost_price, SOD.*, (SOD.item_qty - SOD.item_del_qty) AS order_qty, ITEM.add_freight,
			ITEM.item_group_id, ITEM.item_category, ITEM.allow_negative_stock, ITEM.batch_config,
			UNIT.unit_desc, UNIT.decimal_count, GDN.godown_name, STOCK.stock,
			CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
			CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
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
		DELETE FROM sale_details WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM sales WHERE acc_year=iacc_year AND voucher_no=ivoucher_no;
		DELETE FROM acc_voucher_header WHERE acc_year=iacc_year AND trans_id=ivoucher_no;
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
			SUM(SAL.bill_pv) AS totalpv, PRIZE.pv_exceeds, SCHEME.amount_eachpv, SCHEME.ls_id
			FROM loyalty_sales SAL
				 INNER JOIN loyalty_schemes SCHEME ON SCHEME.ls_id = SAL.ls_id
				 INNER JOIN loyalty_prize PRIZE ON PRIZE.ls_id = SAL.ls_id
			WHERE SAL.customer_id = isale_cust_id AND SAL.voucher_no != ivoucher_no AND SAL.status = true AND SAL.ls_id = 1
			GROUP BY PRIZE.pv_exceeds, SCHEME.amount_eachpv, SCHEME.ls_id
			ORDER BY PRIZE.pv_exceeds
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
				sales SAL
				INNER JOIN customers CUST ON CUST.cust_id = SAL.sale_cust_id
				INNER JOIN users_list USR ON USR.user_id = SAL.user_id
				LEFT JOIN employee_master EMP ON EMP.emp_id = ANY(SAL.salesman_id)
				LEFT JOIN LATERAL (
					SELECT acc_refno, -payable AS payable
						FROM acc_pendings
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
		SELECT CASE WHEN SAL.sale_date is null THEN GIFT.gift_item ELSE 0 END AS gift_item, SAL.sale_date, SAL.bill_refno
			FROM public.compliment_schemes GIFT
				 LEFT JOIN LATERAL (
					 SELECT SAL.sale_date, SAL.bill_refno
					 	FROM sales SAL
					 	     INNER JOIN sale_details SD ON SD.voucher_no = SAL.voucher_no
					 	WHERE SAL.acc_year = iacc_year AND SD.acc_year = iacc_year AND
					 		  SAL.sale_cust_id = isale_cust_id AND SAL.status = true AND SD.item_id = GIFT.gift_item
				 ) SAL ON true
			WHERE iso_date BETWEEN GIFT.start_date AND GIFT.end_date AND GIFT.status = true;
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
	
		DELETE FROM public.acc_pendings WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (100013, temprow.sale_cust_id);
		DELETE FROM public.acc_vouchers WHERE acc_year = iacc_year AND voucher_no = ivoucher_no AND ledger_code IN (SELECT tender_ledger FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no);
		DELETE FROM public.acc_tender_detail WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		DELETE FROM public.loyalty_sales WHERE voucher_no = ivoucher_no;
		
		UPDATE public.sales
			SET credit_amount = icredit_amount, surcharge_amt = isurcharge_amt,
				tender_amt = itender_amt, refund_amt = irefund_amt, sales_valid = true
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
						temprow.session_id, temprow.user_id, temprow.remarks);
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
				   	   (xpath('//remarks/text()', voucherXML))[1], true, temprow.session_id);
		END LOOP;
			
		FOREACH ixml in array xpath('//TenderList', XMLPARSE(CONTENT itenderxml))
		LOOP
			IF (((xpath('//tender_type/text()', ixml))[1]::text)::integer = 6)	--loyalty redemption
			THEN
				INSERT INTO public.loyalty_sales(
					voucher_no, ls_id, customer_id, bill_pv, sale_date, crdr, remarks, status)
					(SELECT ivoucher_no, ls_id, isale_cust_id, -(((xpath('//tender_amount/text()', ixml))[1]::text)::numeric/amount_eachpv)::numeric(7,2),
							isale_date, 'Dr', 'Redeem from Sales', true
						FROM loyalty_schemes
						WHERE ls_id = 1);
						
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
					 	0, true, remarks, true, temprow.user_id, temprow.session_id, temprow.bill_refno
				 		FROM acc_pendings
				 		WHERE acc_year = iacc_year AND origin_voucher = ((xpath('//voucher_no/text()', batchxml))[1]::text)::bigint AND cr_dr = 'Cr');
				END LOOP;
			END IF;
			
			INSERT INTO public.acc_tender_detail(
				acc_year, voucher_code, company_id, voucher_no, voucher_date, voucher_refno, voucher_ledger,
				tender_type, tender_id, tender_ledger, tender_amount, surcharge_perc, surcharge_amount,
				user_id, status, session_id, counter)
				VALUES (iacc_year, 5, temprow.company_id, temprow.voucher_no, temprow.sale_date,
						temprow.bill_refno, temprow.sale_cust_id,
					   ((xpath('//tender_type/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_id/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_ledger/text()', ixml))[1]::text)::integer,
					   ((xpath('//tender_amount/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_perc/text()', ixml))[1]::text)::numeric,
					   ((xpath('//surcharge_amount/text()', ixml))[1]::text)::numeric,
						temprow.user_id, true, temprow.session_id, temprow.counter);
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
	END IF;
END;
$BODY$;

