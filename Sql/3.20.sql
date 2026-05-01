INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (111, $$Auto Copy Sales - Sales Price (Options: Sold Price/Master Cost/Master Sales PriceA/Master Sales PriceB/Master Sales Pricec$$, $$$$);
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (112, $$Auto Copy Sales - Margin %$$, $$0$$);
	

ALTER TABLE public.sales_categories
    ADD COLUMN invoice_print_apl boolean;	
    

ALTER TABLE public.voucher_copies
    ADD COLUMN to_catno integer;    
	
	
--function fx_bulk_sales entry
DROP FUNCTION app_utils.fx_sale_entry_bulk;

CREATE OR REPLACE FUNCTION app_utils.fx_sale_entry_bulk(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	icomp_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	iitem_id bigint DEFAULT NULL::bigint,
	iunit_id integer DEFAULT NULL::integer,
	ijson_data json DEFAULT NULL::json,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE
	jobj JSONB;
	jdetail JSONB;
	jrctobj JSONB;
	jrctdetail JSONB;	
	icursor refcursor DEFAULT 'cursor';

BEGIN
	IF (iflag = 1) THEN			--select company
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys WHERE is_active = true ORDER BY comp_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) THEN		--select company bill series
		OPEN icursor FOR
		SELECT category_id, category_name
			FROM public.sales_categories
			WHERE category_group = ibranch_id AND category_status = 'Y'
			ORDER BY category_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 3) THEN			--select godown
		OPEN icursor FOR
		SELECT godown_id, godown_name FROM public.godowns WHERE status = true ORDER BY godown_id;
		RETURN NEXT icursor;		
		

	ELSIF (iflag = 4) THEN			--select customer
		OPEN icursor FOR
		SELECT CUS.cust_id, CUS.cust_ename, CUS.cust_eadd1, CUS.cust_eadd2, CUS.cust_eadd3, CUS.cust_pin, CUS.gst_no, CUS.state_code,
			   CUS.state_name, CUS.gst_type, CUS.debit_days, CUS.price_level, ACC.balance
			FROM public.customers CUS
				 LEFT JOIN LATERAL (
					 SELECT SUM(CASE WHEN trans_type = 'P' THEN -payable  ELSE (payable + volume_disc) END ) AS balance
						FROM public.acc_pendings
						WHERE --branch_id = ibranch_id AND
							company_id = icomp_id 
							AND acc_year = iuser_name
							AND ledger_code = CUS.cust_id) ACC ON TRUE
			WHERE CUS.cust_id = iitem_id;
		RETURN NEXT icursor;

	ELSIF (iflag = 5) THEN		--select item
		OPEN icursor FOR
		SELECT IUR.item_id, IUR.unit_id, IUR.max_price, IUR.sales_pricea, IUR.cost_price, IUR.cost_wot,
			   ITM.item_ename, UN.unit_desc, CR.csr_disc_perc, CR.csr_disc_qty,
			   TAX.gst_rate, TAX.cess_perc, TAX.cess_unit
			FROM
				public.item_unit_rates IUR
				INNER JOIN public.item_master ITM ON ITM.item_id = IUR.item_id
				INNER JOIN public.units UN ON UN.unit_id = IUR.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITM.tax_id
				LEFT JOIN public.cust_item_rates CR ON CR.csr_cust_id = ibranch_id
				 									AND CR.csr_item_id = IUR.item_id
													AND CR.csr_unit_id = IUR.unit_id
			WHERE IUR.serial_id = iitem_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 6) THEN		--Cash Tender Id
		OPEN icursor FOR
		SELECT tender_id, tender_name
			FROM public.tender_master
			WHERE active_status = true
			  	AND tender_type NOT IN (5, 6, 7, 8)	--Return(5), Loyalty(6), Temp Cr(7), Credit(8)
			ORDER BY display_position;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 7) THEN		--tender detail
		OPEN icursor FOR
		SELECT * FROM public.tender_master WHERE tender_id = ibranch_id;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 8) THEN		--save 
		jobj := ijson_data->'CustJSON';
		FOR jdetail IN SELECT * FROM jsonb_array_elements(jobj::JSONB)
		LOOP
			IF ((jdetail->>'ItemsCount')::int > 0) THEN
				--generate sales
				PERFORM public.fsales(
					iflag=>1,
					icompany_id=>(jdetail->>'CompId')::int,
					ibranch_id=>ibranch_id,
			  		itenant_id=>0,
					iacc_year=>iacc_year,
					ivoucher_no=>0,
					isale_date=>(jdetail->>'Date')::timestamp without time zone,
					isale_no=>0,
					isale_cust_id=>(jdetail->>'CustId')::int,
					icust_name=>(jdetail->>'CustName'),
					icust_address=>(jdetail->>'CustAdd1'),
					icust_place=>(jdetail->>'CustAdd2'),
					icust_phone=>''::varchar,
					icust_gstno=>(jdetail->>'CustGSTIN'),
					iso_id=>0,
					iso_no=>0,
					iso_date=>('2000/01/01'::date),
					isale_category=>(jdetail->>'SalCat')::int,
					iprice_level=>(jdetail->>'PriceLvl')::int,
					iuser_refno=>''::varchar,
					iuser_date=>('2000/01/01'::date),
					ibill_refno=>(jdetail->>'BillNo'),
					iorder_type=>'Direct',
					isale_type=>'Credit',
					idue_days=>(jdetail->>'CrDays')::int,
					isalesman_id=>''::varchar,
					iloadman_id=>''::varchar,
					idriver_id=>''::varchar,
					isupervisor_id=>''::varchar,
					ivehicle_id=>''::varchar,
					ivehicle_no=>''::varchar,
					ivehicle_tripno=>0,
					ienable_loading=>FALSE,
					ienable_unloading=>FALSE,
					ienable_freight=>FALSE,
					ienable_loyalty=>FALSE,
					ienable_promotion=>FALSE,
					ienable_commision=>FALSE,
					iitems_count=>(jdetail->>'ItemsCount')::int,
					ibags_count=>(jdetail->>'BagsCount')::numeric,
					igross_amt=>(jdetail->>'Gross')::numeric,
					iitem_disc_amt=>(jdetail->>'ItemDisc')::numeric,
					iitem_sch_disc=>0.00,
					ibill_sch_disc=>0.00,
					iitem_tax_amt=>(jdetail->>'TaxAmt')::numeric,
					icess_amt=>(jdetail->>'CessAmt')::numeric,
					iitem_cooly=>0.00,
					iitem_freight=>0.00,
					icash_disc_perc=>0.00,
					icash_disc_amt=>0.00,
					ifree_disc_amt=>0.00,
					ifreight_charge=>0.00,
					iloading_charge=>0.00,
					iother_charge=>0.00,
					iround_off=>(jdetail->>'RoundOff')::numeric,
					ibill_amt=>(jdetail->>'BillAmt')::numeric,
					icredit_amount=>(jdetail->>'BillAmt')::numeric,
					isale_profit=>(jdetail->>'ProfitAmt')::numeric,
					idisc_brands=>''::varchar,
					icash_amount=>0.00,
					ibank_amount=>0.00,				
					ibank_account=>0,
					--ibill_del=
					iuser_id=>(jdetail->>'UserId')::int,
					iuser_name=>iuser_name,
					icounter=>(jdetail->>'Counter'),
					iregional=>TRUE,
					iremarks=>(jdetail->>'Notes'),
					isurcharge_amt=>0.00,
					isession_id=>(jdetail->>'SessId')::bigint,
					itender_amt=>0.00,
					irefund_amt=>0.00,
					itcs_perc=>0.00,
					itcs_amt=>0.00,
					itotal_weight=>0.00,
					igst_type=>(jdetail->>'GstType'),
					istate_code=>(jdetail->>'StCode'),
					ipacked_by=>''::varchar,
					iedit_remarks=>''::varchar,
					idoc_type=>(jdetail->>'DocType'),
					itmpcredit_detail=>''::varchar,
					iagent_id=>0,
					iagent_comm_amt=>0.00,
					ijson_data=>(jdetail->>'SaleDataJson')::json,
					itotal_cgst_amt=>0.0,
					itotal_sgst_amt=>0.0,
					itotal_igst_amt=>0.0,
					isal_sup_type=>(jdetail->>'SupType'),
					iclose_cur=>TRUE);		
			END IF;
			
			jrctobj := jdetail->'ReceiptJson';
			FOR jrctdetail IN SELECT * FROM jsonb_array_elements(jrctobj::JSONB)
			LOOP
				--insert receipt
				PERFORM app_utils.fx_customer_receipt(
					iflag=>5,
					ibranch_id=>ibranch_id,
					itenant_id=>0,
					iacc_year=>iacc_year,
					icompany_id=>(jrctdetail->>'CompId')::int,
					ivoucher_no=>0,
					ivoucher_date=>(jrctdetail->>'Date')::timestamp without time zone,
					ibill_date=>(jrctdetail->>'Date')::timestamp without time zone,
					--ireceipt_type=>'',
					ivoucher_refno=>'',
					iuser_refno=>'',
					iemployee_id=>(jrctdetail->>'EmpId'),
					itender_id=>(jrctdetail->>'TndrId')::int,
					itender_type=>(jrctdetail->>'TndrType')::int,
					iledger_code=>(jrctdetail->>'CustId')::bigint,
					iopp_ledger_code=>(jrctdetail->>'PayAcc')::bigint,
					iadjust_mode=>'Auto',
					ivoucher_amount=>(jrctdetail->>'ReceiptAmt')::numeric,
					iadvance_amount=>0.00,
					itds_amount=>0.00,
					irefund_amt=>0.00,
					ipayment_mode=>(jrctdetail->>'Mode'),
					iremarks=>'',
					ijson_data=>(jrctdetail->>'JsonData')::JSON,
					iuser_id=>(jrctdetail->>'UserId')::int,
					icounter=>(jrctdetail->>'Counter'),
					iregional=>TRUE,
					isession_id=>(jrctdetail->>'SessId')::bigint,
					ilog_remarks=>'',
					iweb_rctid=>0,
					iuser_name=>(jrctdetail->>'UserName'),
					iauto_adjust=>TRUE);
					
				CLOSE icursor;
			END LOOP;
			
		END LOOP;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 9) THEN			--select salesman list
		OPEN icursor FOR
		SELECT emp_id, emp_name FROM public.employee_master WHERE status = true ORDER BY emp_name;
		RETURN NEXT icursor;
		
    END IF;

END;
$BODY$;


--add function app_utils.fx_auto_copy_voucher
CREATE OR REPLACE FUNCTION app_utils.fx_auto_copy_voucher(
	iflag integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT NULL::integer,
	iacc_year character varying DEFAULT NULL::character varying,
	ivoucher_no bigint DEFAULT NULL::bigint,
	icategory_no bigint DEFAULT NULL::bigint,
	iuser_id integer DEFAULT NULL::integer,
	idata_xml1 character varying DEFAULT NULL::character varying,
	idata_xml2 character varying DEFAULT NULL::character varying,
	idata_xml3 character varying DEFAULT NULL::character varying,
	idata_xml4 character varying DEFAULT NULL::character varying,
	idata_xml5 character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$
DECLARE
	icursor refcursor DEFAULT 'cursor';
	tmp_vch_no BIGINT;
	tmp_vch_ref VARCHAR;
	tmp_cat_no INT;

BEGIN
	IF (iflag = 1) THEN			--sales item detail
		tmp_vch_ref := (SELECT conf_value FROM public.configs WHERE conf_id = 111);
		tmp_vch_no := (SELECT conf_value::integer FROM public.configs WHERE conf_id = 112);
	
		OPEN icursor FOR
		SELECT
			SD.item_id, SD.unit_id, SD.godown_id, SUM(SD.item_qty) AS item_qty, ITM.item_ename, ITM.item_com_code,
			SD.free_tag, SD.inclusive_tax, SD.is_free, ITM.batch_config, SD.price_level, SD.service_item, SD.batch_no,
			CASE
				WHEN tmp_vch_ref = 'Sold Price' THEN SD.sold_price
				WHEN tmp_vch_ref = 'Master Cost' THEN (RAT.cost_price + ((RAT.cost_price * tmp_vch_no) / 100))::decimal(15, 2)
				WHEN tmp_vch_ref = 'Master PriceA' THEN RAT.sales_pricea
				WHEN tmp_vch_ref = 'Master PriceB' THEN RAT.sales_priceb
				WHEN tmp_vch_ref = 'Master PriceC' THEN RAT.sales_pricec
			END AS copy_price,
			RAT.cost_price, RAT.max_price, RAT.min_price,
			TAX.gst_rate,
			TAX.cess_perc,
			TAX.cess_unit,
			TAX.sgst_perc,
			TAX.cgst_perc,
			TAX.igst_perc,
			TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
			FROM
				public.sale_details SD
				INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
				INNER JOIN public.item_unit_rates RAT ON RAT.item_id = SD.item_id AND RAT.unit_id = SD.unit_id
				INNER JOIN public.item_tax_master TAX ON TAX.tax_id = ITM.tax_id
			WHERE
				SD.acc_year = iacc_year AND SD.voucher_no = ivoucher_no AND ITM.stk_comp_id = icategory_no AND SD.status = true
			GROUP BY
				SD.item_slno, SD.item_id, SD.unit_id, SD.godown_id, ITM.item_ename, ITM.item_com_code,
				SD.free_tag, SD.inclusive_tax, SD.selling_price, SD.is_free, ITM.batch_config, SD.price_level, SD.service_item, SD.batch_no,
				SD.sold_price, RAT.cost_price, RAT.max_price, RAT.min_price, RAT.cost_price, RAT.sales_pricea, RAT.sales_priceb, RAT.sales_pricec,
				TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, TAX.sgst_perc, TAX.cgst_perc, TAX.igst_perc,
				TAX.sgst_sal_lgr, TAX.sgst_saltax_lgr, TAX.cgst_saltax_lgr, TAX.igst_sal_lgr, TAX.igst_saltax_lgr, TAX.cess_saltax_lgr
			ORDER BY
				SD.item_slno;
		RETURN icursor;		
		
	ELSIF (iflag = 2) THEN  		--select sales
		OPEN icursor FOR
		SELECT SAL.*
			FROM public.sales SAL
			WHERE SAL.acc_year = iacc_year AND SAL.voucher_no = ivoucher_no;
		RETURN icursor;
		
	ELSIF (iflag = 3) THEN			--sales trans log detail
		OPEN icursor FOR
		SELECT * FROM public.sales_tranlog WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
		RETURN icursor;		
		
	/*ELSIF (iflag = 4) THEN			--select category id
		OPEN icursor FOR
		SELECT CAT.category_id
			FROM public.sales_categories CAT WHERE CAT.category_group = icompany_id AND CAT.category_status = 'Y' LIMIT 1;
		RETURN icursor;*/
		
	ELSIF (iflag = 5) THEN			--select company list having items
    	-- Fetch destination voucher details
    	SELECT to_vchno, to_vchref, to_catno
    		INTO tmp_vch_no, tmp_vch_ref, tmp_cat_no
    		FROM public.voucher_copies
    		WHERE frm_vchno = ivoucher_no
				AND to_comp = icompany_id
      			AND to_catno = icategory_no;

    	-- Check config condition
    	IF EXISTS (
        	SELECT 1
        	FROM public.configs
        	WHERE conf_id = 81
          		AND conf_value = 'No'
          		AND tmp_vch_no IS NOT NULL
    	) THEN
        	iuser_id    := 0;
        	icompany_id := 0;

    	ELSE
        	-- Check sale details match
        	SELECT 1
        		INTO iuser_id
        	FROM public.sale_details SD
        		 JOIN public.item_master ITM ON ITM.item_id = SD.item_id
        	WHERE SD.acc_year   = iacc_year
          		AND SD.voucher_no = ivoucher_no
          		AND ITM.stk_comp_id = icategory_no
          		AND SD.status = true
        	LIMIT 1;

        	-- Remove old mapping
			DELETE FROM public.voucher_copies
        		WHERE frm_vchno = ivoucher_no
          			AND to_comp = icompany_id
          			AND to_catno = icategory_no;
    	END IF;

    	-- Return final result
    	OPEN icursor FOR
    	SELECT tmp_vch_no AS dest_vchno,
        	   tmp_vch_ref AS dest_vchref,
           	   tmp_cat_no AS dest_cat_no,
           	   iuser_id   AS dest_flag;

    	RETURN icursor;
		
	ELSIF (iflag = 6) THEN				--mapping entry
		INSERT INTO public.voucher_copies(
			acc_year, vch_type, frm_vchref, frm_comp, frm_vchno, to_vchref, to_comp, to_vchno, user_id, counter, to_catno)
			VALUES (iacc_year, 5, idata_xml1, null, ivoucher_no, idata_xml2, icompany_id, idata_xml3::bigint, iuser_id, null, icategory_no);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 7) THEN				--select company list having products billed
		OPEN icursor FOR
		SELECT CAT.category_id, CAT.category_group AS comp_id, CAT.invoice_print_apl
			FROM public.sales_categories CAT
				INNER JOIN public.companys CMP ON CMP.comp_id = CAT.category_group
			WHERE CAT.category_status = 'Y'
				AND CAT.category_group != icompany_id
				AND CAT.invoice_print_apl is not null
			ORDER BY CAT.category_group, CAT.category_id;
		RETURN icursor;

	END IF;
END;
$BODY$;




--fsales function	
DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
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
    VOLATILE 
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
		audit_userid := iuser_id;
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
			ibill_refno = '';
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

	--RAISE EXCEPTION 'Bill No: %', ibill_refno;

			IF (ibill_refno = '' OR ibill_refno IS NULL) THEN
				ibill_refno = CONCAT(prefix, isale_no::text);				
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id, user_id, so_id, sal_del_status
					INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id, inputSlno, tmp_bill_status
				FROM public.sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1, sal_del_status, sal_sup_type)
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
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address, iagent_id, iagent_comm_amt,
					itotal_cgst_amt,	--			    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst_amt, 	--				CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst_amt,	--				CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END,
					iaddl_disc1, tmp_bill_status, isal_sup_type) RETURNING sale_id INTO saleid;
	
			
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
    		HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) != 0.00 --> 0.01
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
	SELECT SUM(DTL.item_qty) INTO itender_amt
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (coalesce(itender_amt, 0) != -coalesce(igross_amt, 0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', itender_amt, igross_amt;
		RETURN;
	END IF;
	
	IF (coalesce(ibags_count, 0) != coalesce(itender_amt, 0))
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
		DELETE FROM public.loyaltysch_tran_dtl WHERE ls_tran_no = ivoucher_no AND ls_tran_type = 5;
		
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
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan,
			CASE WHEN CUST.state_code = COMP.state_code THEN true ELSE false END AS local_sales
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
		-- important notize
		-- if you change any values in the flag, you have to keep the change also in flag 55, 56
		-- bcoz the price level changes query is there only 9944660434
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
		
	END IF;
END;
$BODY$;


--fitem function
DROP FUNCTION public.fitem;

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
    VOLATILE 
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

	ELSIF (iflag = 13)	--delete unit
	THEN		
		IF NOT EXISTS (SELECT 1 FROM stocks WHERE item_id = iitem_id AND unit_id = iitem_comp_id)
		THEN
			DELETE FROM public.item_unit_rates WHERE item_id = iitem_id AND unit_id = iitem_comp_id;
			UPDATE public.item_unit_rates SET unit_slno = unit_slno - 1, modified_on = NOW() WHERE item_id = iitem_id AND unit_slno > isupplier_id;
			OPEN icursor FOR
			SELECT 1;
			RETURN NEXT icursor;
		ELSE
			OPEN icursor FOR
			SELECT 2;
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
		
	ELSIF (iflag = 18)	--get current stock
	THEN
		OPEN icursor FOR
		SELECT UNIT.unit_desc, SUM(coalesce(STK.stock,0)) AS stock
			FROM public.stocks STK
				 INNER JOIN public.units UNIT ON UNIT.unit_id = STK.unit_id
			WHERE STK.acc_year = iitem_code AND STK.item_id = iitem_id
			GROUP BY UNIT.unit_desc
			HAVING SUM(coalesce(STK.stock,0)) != 0			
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
		
	ELSIF (iflag = 20)	--company list
	THEN
		OPEN icursor FOR
		SELECT comp_id, comp_name FROM public.companys	WHERE is_active = true
		UNION ALL
		SELECT 0, 'All Company' FROM public.configs WHERE conf_id = 65 AND conf_value = 'No'
		ORDER BY 1;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 21) --tax list
	THEN 		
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
		
	ELSIF (iflag = 24)	--select unit detail
	THEN
		OPEN icursor FOR
		SELECT unit_id, concat(unit_desc, case when unit_weight > 0 then concat('-',unit_weight) end) AS unit_desc FROM public.units WHERE unit_id = iitem_id;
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
			WHERE CAT.category_status = 'Y' AND CAT.invoice_print_apl is not null
		UNION ALL
		SELECT 0, 'Do Not Copy';
		RETURN NEXT icursor;
		
	END IF;
		
END;
$BODY$;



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
					calc_avg_cost, disc_qty, inward_no, inward_qty, service_item,
					lgr_loc_pur, lgr_igst_pur, lgr_cgst_tax, lgr_sgst_tax, lgr_igst_tax, lgr_cess_tax)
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
						    (xpath('//service_item/text()', ixml))[1]::text,
						   ((xpath('//lgr_loc_pur/text()', ixml))[1]::text)::bigint,
						   ((xpath('//lgr_igst_pur/text()', ixml))[1]::text)::bigint,
						   ((xpath('//lgr_cgst_tax/text()', ixml))[1]::text)::bigint,
						   ((xpath('//lgr_sgst_tax/text()', ixml))[1]::text)::bigint,
						   ((xpath('//lgr_igst_tax/text()', ixml))[1]::text)::bigint,
						   ((xpath('//lgr_cess_tax/text()', ixml))[1]::text)::bigint);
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



--fustomer function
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
	iitcoll_type character varying DEFAULT NULL::character varying,
	iwhatsapp_no character varying DEFAULT NULL::character varying,
	icust_notes character varying DEFAULT NULL::character varying,
	ijson_data json DEFAULT NULL::json,
	iuser_name character varying DEFAULT NULL::character varying)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

--Customer Master *** Customer QuickView
DECLARE
	jobj JSONB;
	jdetail JSONB;
	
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
				ledger_entry, state_name, itcoll_exempted, itcoll_type, whatsapp_no)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name, iitcoll_exempted, iitcoll_type, iwhatsapp_no) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name, itcoll_type, itcoll_exempted, whatsapp_no, cust_notes, unloading_charge)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name, iitcoll_type, iitcoll_exempted, iwhatsapp_no, icust_notes, iunloading);
						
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
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no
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
					bills_limit = ibillslimit, freight_charge = ifreight, cooly = iloading, unloading_charge = iunloading,
					sort_order = isortorder, allow_promotion = ipromotion, allow_loyalty = iloyalty,
					cust_code = iloyaltycardno, allow_discount = idiscount, active_status = istatus,
					default_salesman = string_to_array(isalesman, ',')::int[], distance_km = idistance_km,
					pan_no = ipan_no, aadhar_no = iaadhar_no, price_level = iprice_level, status = true,
					cust_disc_perc = icust_disc_perc, tcs_applicable = itcs_applicable, modified_on = NOW(),
					state_name = istate_name, itcoll_exempted = iitcoll_exempted, itcoll_type = iitcoll_type,
					whatsapp_no = iwhatsapp_no, cust_notes = icust_notes
				WHERE cust_id = iledgercode;
				
			UPDATE public.sales_tranlog
				SET cust_name = ienglishname, cust_addr1 = ienglishadd1, cust_addr2 = ienglishadd2, cust_loc = ienglishadd3, cust_pin = NULLIF(ipincode, '')::integer
				WHERE cust_id = iledgercode;
				
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, ioriginal_record=>originalrec, iuser_id=>iuserid);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledgercode AS customer_id;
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
		UPDATE public.customers SET active_status = false WHERE cust_id = iledgercode;
		UPDATE public.acc_ledgers SET active_status = false WHERE ledger_code = iledgercode;
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>1, ilog_keyno=>iledgercode, ilog_keyname=>ienglishname, iuser_id=>iuserid);
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN icursor;	
		
	ELSIF (iflag = 4)	--duplicate Mobile No
	THEN
		OPEN icursor FOR
		SELECT cust_ename, (SELECT conf_value FROM public.configs WHERE conf_id = 104) AS allow_dup
			FROM public.customers
			WHERE cust_phone1 = imobileno1
				  --AND LOWER(cust_ename) = LOWER(ienglishname)
				  AND cust_id != iledgercode
				  AND status = true;
		RETURN icursor;
		

	ELSIF (iflag = 6)	--duplicate Customer Name
	THEN
		OPEN icursor FOR
		SELECT 1
			FROM public.acc_ledgers
			WHERE lower(ledger_ename) = lower(ienglishname)
				   AND ledger_phone =  imobileno1
				   AND ledger_code != iledgercode
				   AND status = true;
		RETURN icursor;

	ELSIF (iflag = 7)	--customer bulk upload
	THEN
		IF NOT EXISTS (SELECT 1 FROM public.area_master WHERE area_name = ilandmark)
		THEN
			SELECT city_id INTO isortorder FROM public.city_master LIMIT 1;
			PERFORM public.farea_master(iflag:=1, iarea_name:=ilandmark, icity_id:=isortorder, iuser_id:=iuserid);
			CLOSE icursor;
		END IF;
		
		SELECT area_id INTO iareaid FROM public.area_master WHERE area_name = ilandmark;
		SELECT type_id INTO icusttype FROM public.cust_types LIMIT 1;
		SELECT state_name INTO istate_name FROM public.state_codes WHERE state_code = istatecode LIMIT 1;

		PERFORM public.fcustomer(iflag:=1, iledgercode:=iledgercode, icompany:=icompany, iareaid:=iareaid,
								 icusttype:=icusttype, ienglishname:=ienglishname, ishortcode:=ishortcode,
								 ienglishadd1:=ienglishadd1, ienglishadd2:=ienglishadd2, ienglishadd3:=ienglishadd3,
								 ipincode:=ipincode, istatecode:=istatecode, igsttype:=igsttype, igstinno:=igstinno,
								 imobileno1:=imobileno1, imobileno2:=imobileno2, itelephoneno:=itelephoneno,
								 iregionalname:=iregionalname, iregionaladd1:=iregionaladd1, iregionaladd2:=iregionaladd2,
								 iregionaladd3:=iregionaladd3, icreditallowed:=icreditallowed,
						  		 icreditdays:=icreditdays, icreditlimit:=icreditlimit, ibillslimit:=ibillslimit,
						  		 isms:=isms, ioverduebilling:=ioverduebilling, ifreight:=ifreight, iloading:=iloading,
						  		 iunloading:=iunloading, idiscount:=idiscount, ipromotion:=ipromotion, iloyalty:=iloyalty,
								 istatus:=istatus,  iprice_level:=iprice_level, iuserid:=iuserid, 
						  		 istate_name:=istate_name, iitcoll_exempted:=iitcoll_exempted, iitcoll_type:=iitcoll_type);
		FETCH icursor INTO temprow;
		iledgercode := temprow.customer_id;
		CLOSE icursor;
		
		IF (icust_notes::numeric > 0) THEN
			INSERT INTO public.loyaltysch_tran_hdr(
				ls_id, ls_cust_id, ls_amount, ls_points, ls_start_date, ls_end_date, ls_redeem_date, ls_redeem_no, ls_redeem_points, ts_status, ts_date)
				VALUES (1, iledgercode, icust_notes::decimal(15,2), icust_notes::decimal(15,2), NOW(), NOW(), NOW(), 0, 0, true, NOW());
				
			INSERT INTO public.loyaltysch_tran_dtl(
				ls_id, ls_cust_id, ls_tran_type, ls_tran_date, ls_tran_no, ls_tran_refno,
				ls_item_id, ls_unit_id, ls_amt, ls_points, ls_balamt, ts_date, ts_status)
				VALUES (1, iledgercode, 5, NOW(), 0, 'Opn',
						0, 0, 0, icust_notes::decimal(15,2), 0, NOW(), true);
		END IF;
			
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
		
	ELSIF (iflag = 10)	--save template
	THEN
		UPDATE public.configs SET conf_value = ienglishname WHERE conf_id = 77;
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 11)		--select template
	THEN
		OPEN icursor FOR
		SELECT conf_value FROM public.configs WHERE conf_id = 77;
		RETURN icursor;
		
	END IF;
END;
$BODY$;


--fx supplier payment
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
			
		SELECT SUM(CASE WHEN voucher_crdr = 'Dr' THEN -amount ELSE (amount) END)::DECIMAL(15,2) AS ledger_amount INTO iadvance_amount
			FROM public.acc_vouchers
			WHERE branch_id = ibranch_id
				AND company_id = icompany_id
				AND acc_year = iacc_year
				AND ledger_code = iledger_code;
			
		IF (COALESCE(ivoucher_amount, 0) != COALESCE(iadvance_amount, 0)) THEN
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



--fsales 
DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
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
    VOLATILE 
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
		audit_userid := iuser_id;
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
			ibill_refno = '';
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

	--RAISE EXCEPTION 'Bill No: %', ibill_refno;

			IF (ibill_refno = '' OR ibill_refno IS NULL) THEN
				ibill_refno = CONCAT(prefix, isale_no::text);				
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id, user_id, so_id, sal_del_status
					INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id, inputSlno, tmp_bill_status
				FROM public.sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1, sal_del_status, sal_sup_type)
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
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address, iagent_id, iagent_comm_amt,
					itotal_cgst_amt,	--			    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst_amt, 	--				CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst_amt,	--				CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END,
					iaddl_disc1, tmp_bill_status, isal_sup_type) RETURNING sale_id INTO saleid;
	
			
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
    		HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) != 0.00 --> 0.01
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
	SELECT SUM(DTL.item_qty) INTO itender_amt
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (coalesce(itender_amt, 0) != -coalesce(igross_amt, 0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', itender_amt, igross_amt;
		RETURN;
	END IF;
	
	IF (coalesce(ibags_count, 0) != coalesce(itender_amt, 0))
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
			CASE WHEN CUST.itcoll_type = 'TCS' AND CUST.itcoll_exempted = false THEN true ELSE false END AS tcs_customer, true AS cust_pan,
			CASE WHEN CUST.state_code = COMP.state_code THEN true ELSE false END AS local_sales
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
		-- important notize
		-- if you change any values in the flag, you have to keep the change also in flag 55, 56
		-- bcoz the price level changes query is there only 9944660434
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
		
	END IF;
END;
$BODY$;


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
    			INTO iremarks, isr_amount
    			FROM public.acc_vouchers AV
    				INNER JOIN public.acc_ledgers LGR ON LGR.ledger_code = AV.ledger_code
    			WHERE AV.acc_year = iacc_year AND AV.voucher_no = ivoucher_no;

    		--RAISE EXCEPTION 'Diff Amount % \n %', ibill_amt, iremarks;
			RAISE EXCEPTION 'Account entry blocked due to amount difference.'
        	USING DETAIL = format('Difference Amount: %s', isr_amount),
              	HINT = format('Remarks: %s', iremarks),
              	ERRCODE = 'P0001';
			  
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
				TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SUM(SD.item_qty - SD.return_qty) AS sale_qty,
				SD.sold_price AS sales_price, AVG(SD.cost_price) AS cost_price,
				CASE WHEN ITEM.add_cooly = true THEN UNIT.unit_loading ELSE 0 END AS unit_loading,
				CASE WHEN iregional = true THEN ITEM.item_tname ELSE ITEM.item_ename END AS item_name,
				array_to_string(ARRAY_AGG(sale_det_id ORDER BY sale_det_id), '#') AS sales_data,
				STOCK.stock, 0 AS sch_discount, ITEM.item_com_code, CASE WHEN ITEM.service_item = true THEN 'Y' ELSE 'N' END AS service_item,
				
				CASE WHEN COMP.gst_applicable = true THEN TAX.gst_rate ELSE 0 END AS gst_rate,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cess_perc ELSE 0 END AS cess_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cess_unit ELSE 0 END AS cess_unit,
				CASE WHEN COMP.gst_applicable = true THEN TAX.cgst_perc ELSE 0 END AS cgst_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.sgst_perc ELSE 0 END AS sgst_perc,
				CASE WHEN COMP.gst_applicable = true THEN TAX.igst_perc ELSE 0 END AS igst_perc,
				TAX.sgst_retsal_lgr, TAX.sgst_retsaltax_lgr, TAX.cgst_retsaltax_lgr, TAX.igst_retsal_lgr, TAX.igst_retsaltax_lgr, TAX.cess_retsaltax_lgr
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
					RATE.godown_id, GDN.godown_name, UNIT.unit_desc, UNIT.unit_weight,
					TAX.cess_unit, UNIT.decimal_count, ITEM.batch_config, SD.sold_price, ITEM.add_cooly,
					UNIT.unit_loading, ITEM.item_tname, ITEM.item_ename, STOCK.stock, COMP.gst_applicable,
					ITEM.item_com_code, ITEM.service_item,
					TAX.gst_rate, TAX.cess_perc, TAX.cess_unit, TAX.cgst_perc, TAX.sgst_perc, TAX.igst_perc,
					TAX.sgst_retsal_lgr, TAX.sgst_retsaltax_lgr, TAX.cgst_retsaltax_lgr, TAX.igst_retsal_lgr, TAX.igst_retsaltax_lgr, TAX.cess_retsaltax_lgr;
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


DROP FUNCTION public.fsales;

CREATE OR REPLACE FUNCTION public.fsales(
	iflag integer,
	icompany_id integer DEFAULT NULL::integer,
	ibranch_id integer DEFAULT NULL::integer,
	itenant_id integer DEFAULT NULL::integer,
	iacc_year character DEFAULT NULL::bpchar,
	ivoucher_no bigint DEFAULT NULL::bigint,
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
    VOLATILE 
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
		audit_userid := iuser_id;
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
			ibill_refno = '';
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

	--RAISE EXCEPTION 'Bill No: %', ibill_refno;

			IF (ibill_refno = '' OR ibill_refno IS NULL) THEN
				ibill_refno = CONCAT(prefix, isale_no::text);				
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
				   CASE WHEN status = true THEN order_type ELSE 'Deleted Sale' END, sale_category, sale_no, dispatch_id, user_id, so_id, sal_del_status
					INTO isession_id, chitno, deltaken, printcount, tempstring, isale_category, isale_no, idispatch_id, iuser_id, inputSlno, tmp_bill_status
				FROM public.sales
				WHERE acc_year = iacc_year AND voucher_no = ivoucher_no;
			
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
			agent_id, agent_comm_amt, cgst_val, sgst_val, igst_val, addl_disc1, sal_del_status, sal_sup_type)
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
					string_to_array(ipacked_by,',')::int[], deltaken, idoc_type, icust_address, iagent_id, iagent_comm_amt,
					itotal_cgst_amt,	--			    CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_sgst_amt, 	--				CASE WHEN otherstate = true THEN 0 ELSE (iitem_tax_amt/2)::decimal(15,2) END,
					itotal_igst_amt,	--				CASE WHEN otherstate = true THEN iitem_tax_amt::decimal(15,2) ELSE 0 END,
					iaddl_disc1, tmp_bill_status, isal_sup_type) RETURNING sale_id INTO saleid;
	
			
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
    		HAVING ABS(SUM(CASE WHEN voucher_crdr = 'Cr' THEN amount ELSE -amount END)) != 0.00 --> 0.01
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
	SELECT SUM(DTL.item_qty) INTO itender_amt
		FROM public.sale_details DTL
		WHERE DTL.acc_year = iacc_year AND DTL.voucher_no = ivoucher_no AND DTL.service_item = 'N';
			
	SELECT SUM(DEL.item_qty) INTO igross_amt
		FROM public.delivery DEL
		WHERE DEL.acc_year = iacc_year AND DEL.voucher_no = ivoucher_no;
		
	IF (coalesce(itender_amt, 0) != -coalesce(igross_amt, 0))
	THEN
		RAISE EXCEPTION  'Sale Qty: %, Delivery Qty: %', itender_amt, igross_amt;
		RETURN;
	END IF;
	
	IF (coalesce(ibags_count, 0) != coalesce(itender_amt, 0))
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
		-- important notize
		-- if you change any values in the flag, you have to keep the change also in flag 55, 56
		-- bcoz the price level changes query is there only 9944660434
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
		
	END IF;
END;
$BODY$;


