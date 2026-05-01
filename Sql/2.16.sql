CREATE TABLE public.inv_hold_list
(
    hld_date timestamp without time zone NOT NULL,
    hld_id bigserial NOT NULL,
    hld_comp_id integer NOT NULL,
    hld_party_name character varying COLLATE pg_catalog."default",
    hld_refno character varying COLLATE pg_catalog."default",
    hld_lines integer,
    hld_user character varying COLLATE pg_catalog."default",
    hld_counter character varying COLLATE pg_catalog."default",
    hld_data json,
    hld_status boolean,
    hld_reason character varying COLLATE pg_catalog."default",
    hld_voucher integer,
    CONSTRAINT pkey_hldlist PRIMARY KEY (hld_id)
)

TABLESPACE pg_default;

ALTER TABLE public.inv_hold_list
    OWNER to postgres;
-- Index: idx_pkey_hldlist

-- DROP INDEX public.idx_pkey_hldlist;

CREATE INDEX idx_pkey_hldlist
    ON public.inv_hold_list USING btree
    (hld_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
-- Table: public.thirukural_list

-- DROP TABLE public.thirukural_list;

CREATE TABLE public.thirukural_list
(
    kural_no integer NOT NULL,
    kural_adhigaram character varying COLLATE pg_catalog."default",
    kural_txt character varying COLLATE pg_catalog."default",
    kural_mean character varying COLLATE pg_catalog."default",
    CONSTRAINT thirukural_pkey PRIMARY KEY (kural_no)
)

TABLESPACE pg_default;

ALTER TABLE public.thirukural_list
    OWNER to postgres;
-- Index: idx_kuralno

-- DROP INDEX public.idx_kuralno;

CREATE INDEX idx_kuralno
    ON public.thirukural_list USING btree
    (kural_no ASC NULLS LAST)
    TABLESPACE pg_default;    
    

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (742, $$Hold Invoices List$$, null, $$SELECT hld_id, hld_date, hld_party_name, hld_refno, hld_lines, hld_user, hld_counter
	FROM public.inv_hold_list
	WHERE hld_status = true AND hld_voucher = ivoucher_type AND CASE WHEN iinclude_other = false THEN hld_counter = 'icounter' ELSE hld_status = true END
	ORDER BY hld_date ASC;$$, $$QtRPT$$, $$print_xml$$, -1, $$Don't Sort$$, true, null);
	

INSERT INTO public.grid_details(
	grid_id, grid_name, grid_desc, grid_sql, print_method, print_xml, sort_column, sort_order, grid_status, ui_xml)
	VALUES (743, $$SO Management Tree Print out$$, null, null, $$QtRPT$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports email="aliks-os@ukr.net" lib="QtRPT" programmer="Aleksey Osipov">
  <Script><![CDATA[]]></Script>
  <Report marginsTop="0" orientation="0" pageNo="1" marginsLeft="0" watermarkPixmap="" pageHeight="700" watermark="0" marginsBottom="20" pageFormat="A4" pageWidth="840" border="0" borderColor="" borderStyle="solid" watermarkOpacity="0.5" borderWidth="1" marginsRight="0">
    <ReportBand startNewNumeration="0" startNewPage="0" height="24" width="840" dataSourceName="" type="MasterData" groupingField="[Grouping Column]" name="MasterDataBand1" bandNo="1">
      <TContainerField aligmentH="hRight" fontItalic="0" top="1" value="[Weight] " borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="24" fontStrikeout="0" printing="1" fontFamily="Arial" width="81" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="N#,###.##2" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="0" left="267" name="field21" borderTop="rgba(0,0,0,255)"/>
      <TContainerField aligmentH="hRight" fontItalic="0" top="1" value="[Count]" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="24" fontStrikeout="0" printing="1" fontFamily="Arial" width="59" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="0" left="209" name="field23" borderTop="rgba(0,0,0,255)"/>
      <TContainerField aligmentH="hLeft" fontItalic="0" top="1" value="[Particulars]" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="24" fontStrikeout="0" printing="1" fontFamily="Arial" width="209" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="0" left="1" name="field5" borderTop="rgba(0,0,0,255)"/>
    </ReportBand>
    <ReportBand height="47" width="840" type="ReportSummary" name="ReportSummaryBand1" bandNo="1">
      <TContainerField aligmentH="hCenter" fontItalic="0" top="21" value="[bill_greeting]" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="26" fontStrikeout="0" printing="1" fontFamily="Noto Sans Tamil ExtCond SemBd" width="413" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="9" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="1" left="1" name="field56" borderTop="rgba(0,0,0,255)"/>
    </ReportBand>
    <ReportBand height="67" width="840" type="PageHeader" name="PageHeaderBand1" bandNo="1">
      <TContainerField aligmentH="hCenter" fontItalic="0" top="7" value="SO Weight Detail" borderBottom="rgba(255,255,255,255)" fontBold="1" groupName="" highlighting="" ZValue="11" height="25" fontStrikeout="0" printing="1" fontFamily="Arial" width="312" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(255,255,255,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="12" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(255,255,255,255)" textWrap="1" left="21" name="field1" borderTop="rgba(255,255,255,255)"/>
      <TContainerField aligmentH="hCenter" fontItalic="0" top="44" value="Weight" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="23" fontStrikeout="0" printing="1" fontFamily="Arial" width="81" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="1" left="267" name="field16" borderTop="rgba(0,0,0,255)"/>
      <TContainerField aligmentH="hCenter" fontItalic="0" top="44" value="Area Name" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="23" fontStrikeout="0" printing="1" fontFamily="Arial" width="209" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="1" left="1" name="field7" borderTop="rgba(0,0,0,255)"/>
      <TContainerField aligmentH="hCenter" fontItalic="0" top="44" value="Count" borderBottom="rgba(0,0,0,255)" fontBold="0" groupName="" highlighting="" ZValue="11" height="23" fontStrikeout="0" printing="1" fontFamily="Arial" width="59" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(0,0,0,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="10" backgroundColor="rgba(255,255,255,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="0" left="209" name="field72" borderTop="rgba(0,0,0,255)"/>
    </ReportBand>
    <ReportBand height="25" width="840" type="DataGroupHeader" name="DataGroupHeaderBand1" bandNo="1">
      <TContainerField aligmentH="hLeft" fontItalic="0" top="1" value="[Grouping Column]" borderBottom="rgba(0,0,0,255)" fontBold="1" groupName="" highlighting="" ZValue="11" height="24" fontStrikeout="0" printing="1" fontFamily="Noto Sans Tamil SemCond ExtBd" width="348" autoHeight="0" input_format="" borderWidth="2px" borderLeft="rgba(0,0,0,255)" renderingMode="0" fontColor="rgba(255,255,255,255)" fontUnderline="0" rotate="0" format="" type="label" fontSize="9" backgroundColor="rgba(136,138,133,255)" aligmentV="vCenter" borderColor="rgba(0,0,0,255)" borderStyle="solid" borderRight="rgba(0,0,0,255)" textWrap="0" left="1" name="field2" borderTop="rgba(0,0,0,255)"/>
    </ReportBand>
  </Report>
</Reports>
$$, -1, null, true, null);

INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	0,	$$Text$$,	$$#$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	1,	$$DateTime$$,	$$Date$$,	17.287,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	2,	$$Text$$,	$$Party Name$$,	32.166,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	3,	$$Text$$,	$$Ref.No$$,	9.956,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	4,	$$Text$$,	$$Lines Count$$,	13.676,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	5,	$$Text$$,	$$User$$,	12.801,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	742,	6,	$$Text$$,	$$Counter$$,	12.144,	$$Left$$,	true,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	743,	0,	$$Text$$,	$$Grouping Column$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	743,	1,	$$Text$$,	$$Particulars$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	743,	2,	$$Text$$,	$$Count$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);
INSERT INTO public.grid_columns(grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	743,	3,	$$Text$$,	$$Weight$$,	10.00,	$$Left$$,	false,	false,	false,	false,	NULL,	NULL,	NULL,	$$None$$);


INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1534, 506, 70, $$PV$$, 10, false, false, 0, false, 0, 0);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1535, 510, 28, $$Curr.Cost$$, 10, false, false, 0, false, 0, 0);
	
INSERT INTO public.table_columns(
	serial_id, table_id, column_no, column_name, column_width, column_visibility, column_focus, column_position, necessity, next_column, previous_column)
	VALUES (1536, 543, 11, $$Recd.Date$$, 10, false, false, 0, false, 0, 0);	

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
				SET loyalty_pv = ((PD.sales_pricea - PD.cost_price) * loyaltypv) / 100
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
						min_price = temprow.min_price
					WHERE item_id = temprow.item_id AND unit_id = temprow.unit_id;
				PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>3, ilog_keyno=>temprow.serial_id, ilog_keyname=>temprow.item_ename, ioriginal_record=>originalrec, iuser_id=>iuser_id);
			END LOOP;
		ELSIF (/*iremarks = 'Open Change Selling when Purchase' OR*/ iremarks = 'Update Only Cost Price When Purchase')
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
			   PD.service_item, NULLIF(count(*), 1) AS item_rows, ITEM.loyalty_pv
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
			CASE WHEN ipo_voucher > 0 THEN POD.disc_perc ELSE PUR.disc_perc END AS disc_perc,
			CASE WHEN ipo_voucher > 0 THEN POD.sch_disc_perc ELSE PUR.sch_disc_perc END AS sch_disc_perc,
			POD.po_det_id, POD.order_qty, POD.free_qty, ITEM.item_code, ITEM.loyalty_pv,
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
		SELECT true FROM purchase_return WHERE pur_voucherno = ivoucher_no;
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
		
	END IF;
END;
$BODY$;


--fbalance sheet
DROP FUNCTION public.fbalance_sheet;

CREATE OR REPLACE FUNCTION public.fbalance_sheet(
	iflag integer,
	igroup_id character varying DEFAULT NULL::character varying,
	ifrom_date date DEFAULT NULL::date,
	ito_date date DEFAULT NULL::date,
	icompany_id integer DEFAULT NULL::integer,
	icrdr character varying DEFAULT NULL::character varying,
	iacc_year character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) --select trading account
	THEN
		OPEN icursor FOR
		SELECT AG.group_id, AG.group_name, SUM(CASE WHEN AV.voucher_crdr = 'Dr' THEN AV.amount ELSE -AV.amount END) AS balance
			FROM public.acc_groups AG
				 INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(string_to_array(AG.sub_group_codes, ',')::int[])
				 INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
			WHERE AV.acc_year = iacc_year AND AV.voucher_date::date BETWEEN ifrom_date AND ito_date AND --AV.status = true AND
				  AG.parent_group = igroup_id::integer AND
				  CASE WHEN icompany_id != 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
			GROUP BY AG.group_id, AG.group_name
			ORDER BY AG.group_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 2)	--closing stock
	THEN
		OPEN icursor FOR
		SELECT SUM(item_qty * pur_price_wot) AS stock_value
			FROM public.delivery
			WHERE acc_year = iacc_year AND del_date::date < ifrom_date AND CASE WHEN icompany_id != 0 THEN company_id = icompany_id ELSE item_id > 0 END;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--group & ledger detail
	THEN
		OPEN icursor FOR
		SELECT * FROM (
			SELECT AG.parent_group, AG.group_id, 'Group' AS detail, AG.group_name, SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
				FROM public.acc_groups AG
					 INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(string_to_array(AG.sub_group_codes, ',')::int[])
				 	 INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
				WHERE AV.acc_year = iacc_year AND AG.parent_group = ANY(string_to_array(igroup_id, ',')::int[]) AND --AV.status = true AND
				 	  AV.voucher_date::date BETWEEN ifrom_date AND ito_date AND
				  	  CASE WHEN icompany_id > 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
				GROUP BY AG.group_id, AG.group_name		
		UNION
			SELECT AL.acc_group, AL.ledger_code, 'Ledger', AL.ledger_ename, SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
				FROM public.acc_vouchers AV
					 INNER JOIN public.acc_ledgers AL ON AL.ledger_code = AV.ledger_code
				WHERE AV.acc_year = iacc_year AND AL.acc_group = ANY(string_to_array(igroup_id, ',')::int[]) AND
					  AV.voucher_date::date BETWEEN ifrom_date AND ito_date AND --AV.status = true AND
				  	  CASE WHEN icompany_id > 0 THEN AV.company_id = icompany_id ELSE AV.ledger_code > 0 END
				GROUP BY AL.ledger_code, AL.ledger_ename) ABST		
		WHERE balance != 0 
		ORDER BY 3, 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 4)	--balance sheet
	THEN
		OPEN icursor FOR
		SELECT AG.group_id, 'Group' AS detail, AG.group_name, SUM(CASE WHEN AV.voucher_crdr = icrdr THEN AV.amount ELSE -AV.amount END) AS balance
			FROM public.acc_groups AG
				 INNER JOIN public.acc_ledgers AL ON AL.acc_group = ANY(string_to_array(AG.sub_group_codes, ',')::int[])
				 INNER JOIN public.acc_vouchers AV ON AV.ledger_code = AL.ledger_code
			WHERE AV.acc_year = iacc_year AND AG.parent_group = igroup_id::int AND --AV.status = true AND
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
	END IF;
END;
$BODY$;


--change selling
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
		SELECT
			ITEM.item_id, ITEM.batch_config, RATE.profit_type, RATE.roundoff, TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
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
			ITEM.item_tname, ITEM.item_ename,
			TAX.gst_rate, TAX.cess_perc, TAX.cess_unit,
			PRODUCT.item_id, PRODUCT.unit_id, UNIT.unit_desc, ITEM.batch_config, RATE.profit_type,
			RATE.roundoff, RATE.sales_pricea, RATE.min_price, PUR.sales_profita, RATE.cost_price AS old_cost,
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


--web orders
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

DECLARE voucherxml TEXT;
DECLARE chqstatus  TEXT;
DECLARE oppledger  INTEGER;
DECLARE receipt    NUMERIC;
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
		FROM 
			web_orders ORD
			LEFT JOIN LATERAL (
				SELECT
					ITEM.item_comp_id, WO.order_id
				FROM
					web_orders WO
					INNER JOIN web_order_detail WOD ON WOD.order_id = WO.order_id				
					INNER JOIN item_master ITEM ON ITEM.item_id = WOD.item_id				 
				WHERE
					WO.order_id = ANY(string_to_array(idevice_id, ',')::int[]) AND ITEM.item_comp_id > 0
				GROUP BY
					ITEM.item_comp_id, WO.order_id
				ORDER BY
					WO.order_id, ITEM.item_comp_id
			) WO ON WO.order_id = ORD.order_id
			WHERE
				ORD.order_id = ANY(string_to_array(idevice_id, ',')::int[]);
		RETURN NEXT icursor;		
		
	ELSIF (iflag = 5)	--save receipt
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
		END LOOP;
		
	ELSIF (iflag = 6)	--insert web receipts
	THEN
		rcddate = current_timestamp;
		FOREACH orderXML in array xpath('//ReceiptList', XMLPARSE(CONTENT iorder_xml))
		LOOP
			INSERT INTO public.web_receipts(
				receipt_date, received_date, company_id, customer_id, bank_ledger, receipt_amount,
				advance_amount, payment_mode, cheque_no, cheque_date, remarks, salesman_id, status, bill_detail)
				VALUES (((xpath('//receipt_date/text()', orderXML))[1]::text)::timestamp without time zone,
						rcddate, ((xpath('//company_id/text()', orderXML))[1]::text)::integer,
						((xpath('//customer_id/text()', orderXML))[1]::text)::integer,
						((xpath('//bank_id/text()', orderXML))[1]::text)::integer,						
						((xpath('//receipt_amount/text()', orderXML))[1]::text)::numeric,
						((xpath('//advance_amount/text()', orderXML))[1]::text)::numeric,
						(xpath('//payment_mode/text()', orderXML))[1]::text,
						(xpath('//cheque_no/text()', orderXML))[1]::text,
						((xpath('//cheque_date/text()', orderXML))[1]::text)::date,
						(xpath('//remarks/text()', orderXML))[1]::text,
						string_to_array((xpath('//salesman_id/text()', orderXML))[1]::text,',')::integer[], true,
						CONCAT('<PaymentXML>'|| array_to_string((xpath('//InvoiceList', orderXML)),' ')::text ||'</PaymentXML>'));
						--xpath('//InvoiceList', XMLPARSE(CONTENT orderXML))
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
        	SELECT * FROM web_receipts WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]) AND status = true
    	LOOP
			chqstatus := (CASE WHEN temprow.payment_mode = 'Cheque' THEN 'false' ELSE 'true' END);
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
						   '</VoucherXML>');
			
		PERFORM public.fbillwise_receipt(iflag=>3, iregional=>true,
								  iacc_year=>iacc_year,
								  icompany_id=>temprow.company_id,
								  ivoucher_date=>rcddate,
								  ibill_date=>rcddate,
								  iemployee_id=>array_to_string(temprow.salesman_id,','),
								  iledger_code=>temprow.customer_id,
								  ivoucher_amount=>temprow.receipt_amount,
								  iadvance_amount=>temprow.advance_amount,
								  ipayment_mode=>temprow.payment_mode,
								  iopp_ledger_code=>oppledger,
								  icheque_no=>temprow.cheque_no::text,
								  icheque_date=>temprow.cheque_date::date,
								  iremarks=>temprow.remarks::text,
								  invoice_xml=>temprow.bill_detail,
								  ivoucher_xml=>voucherxml,
								  iuser_id=>iorder_id::integer,
								  icounter=>iorder_xml);
		END LOOP;
								  
		UPDATE web_receipts SET status = false, user_id = iorder_id::integer, user_date = rcddate  WHERE receipt_id = ANY(string_to_array(idevice_id, ',')::int[]);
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


--sales order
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
			CASE WHEN iprice_level = 0 THEN RATE.sales_pricea WHEN iprice_level = 1 THEN RATE.sales_priceb WHEN iprice_level = 2 THEN RATE.sales_pricec ELSE RATE.sales_priced END AS sales_price,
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
		
	ELSIF (iflag = 30)		--quick delivery status
	THEN
		UPDATE public.sales_orders
			SET quick_del = (CASE WHEN quick_del = true THEN false ELSE true END)
			WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


