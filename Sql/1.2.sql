ALTER TABLE sales_tranlog ALTER COLUMN ewb_docno TYPE varchar(15);

ALTER TABLE public.companys
    ADD COLUMN eway_intra_apl boolean DEFAULT NULL;
    
ALTER TABLE public.companys
    ADD COLUMN eway_intra_limit numeric DEFAULT 0;
    
ALTER TABLE public.companys
	RENAME COLUMN eway_thershold TO eway_inter_limit;

ALTER TABLE public.companys
	RENAME COLUMN gen_einv_vou TO einvoice_incl_eway;
	
ALTER TABLE public.companys
	RENAME COLUMN comp_fax TO state_name;
	
UPDATE public.companys SET state_name = (SELECT state_name FROM state_codes WHERE state_code = companys.state_code);		
	
UPDATE state_codes SET state_name = RIGHT(state_name, length(state_name) - 3);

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
	ieway_intra_limit numeric DEFAULT NULL::numeric)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';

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
				einvoice_incl_eway, eway_intra_apl, eway_intra_limit)
				VALUES (icomp_name, icomp_address1, icomp_address2, icomp_address3, icomp_tname,
						icomp_taddress1, icomp_taddress2, icomp_taddress3, icomp_short, icomp_tel,
						icomp_phone, icomp_mail, istate_name, true, iwebsite_name, icomp_gst_no, icomp_pin,
						istate_code, istylesheet_id, ibank_id, igst_applicable, itcs_applicable,
						ibill_greeting, icomp_default, ifssai_no, ipan_no, iprice_fixing, ieinvoice_applicable, ' ',
					    ieinvoice_date, ieway_applicable, ieway_date, ieway_inter_limit, ieinvoice_incl_eway,
					   	ieway_intra_apl, ieway_intra_limit) RETURNING comp_id INTO icomp_id;
						
			SELECT style_id INTO ibank_id FROM print_styles WHERE voucher_code = 5 LIMIT 1;
			PERFORM public.fsales_categories(iflag:=1, icategory_name:='Default Sale Category', icategory_status:='Y',
											 icategory_group:=icomp_id, icategory_config:='N',
											 iinvoice_print_copies:=1, iinvoice_crprint_copies:=1,
											 iinvoice_no_type:='Continuous', istarting_billno:=-1,
											 iprint_style:=concat(ibank_id,',',ibank_id,',',ibank_id));
		ELSE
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
					einvoice_incl_eway = ieinvoice_incl_eway, eway_intra_apl = ieway_intra_apl, eway_intra_limit = ieway_intra_limit
				WHERE comp_id = icomp_id;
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

ALTER TABLE public.customers RENAME COLUMN remarks TO state_name;
UPDATE public.customers SET state_name = (SELECT state_name FROM state_codes WHERE state_code = customers.state_code);
ALTER TABLE public.customers ALTER COLUMN state_name SET NOT NULL; 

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
	istate_name character varying DEFAULT NULL::character varying)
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
				ledger_entry, state_name)
				VALUES (icompany, iareaid, ienglishname, ishortcode, ienglishadd1, ienglishadd2, ienglishadd3,
						ipincode, iregionalname, iregionaladd1, iregionaladd2, iregionaladd3, iemailid,
						itelephoneno, imobileno1, imobileno2, true, igstinno, igsttype, istatecode, true,
						true, false, istate_name) RETURNING ledger_code INTO iledgercode;
						
			INSERT INTO public.customers(
				cust_id, cust_company, area_id, cust_type, cust_ename, cust_short, cust_eadd1, cust_eadd2,
				cust_eadd3, cust_pin, cust_landmark, state_code, gst_type, gst_no, cust_tel, cust_phone1,
				cust_phone2, cust_email, cust_tname, cust_tadd1, cust_tadd2, cust_tadd3, debit_allowed,
				debit_limit, debit_days, overdue_billing, overdue_sms, bills_limit, freight_charge, cooly,
				sort_order, allow_promotion, allow_loyalty, cust_code, allow_discount, default_salesman,
				pan_no, aadhar_no, price_level, cust_disc_perc, active_status, status, tcs_applicable,
				distance_km, birth_date, state_name)
				VALUES (iledgercode, icompany, iareaid, icusttype, ienglishname, ishortcode,ienglishadd1,
						ienglishadd2, ienglishadd3, ipincode, ilandmark, istatecode, igsttype, igstinno,
						itelephoneno, imobileno1, imobileno2, iemailid, iregionalname, iregionaladd1,
						iregionaladd2, iregionaladd3, icreditallowed, icreditlimit, icreditdays, ioverduebilling,
						isms, ibillslimit, ifreight, iloading, isortorder, ipromotion, iloyalty, iloyaltycardno,
						idiscount, string_to_array(isalesman, ',')::int[], ipan_no, iaadhar_no,
						iprice_level, icust_disc_perc, true, true, itcs_applicable, idistance_km,
						ibirth_date, istate_name);
						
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
					active_status = istatus, state_code = istatecode, status = true, state_name = istate_name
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
					state_name = istate_name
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
				customers CUST
				INNER JOIN area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN cust_types CTYPE ON CTYPE.type_id = CUST.cust_type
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



ALTER TABLE public.acc_ledgers
    ADD COLUMN state_name character varying COLLATE pg_catalog."default";
UPDATE public.acc_ledgers SET state_name = (SELECT state_name FROM state_codes WHERE state_code = acc_ledgers.state_code);		
ALTER TABLE public.acc_ledgers ALTER COLUMN state_name SET NOT NULL; 

 DROP FUNCTION public.facc_ledger;

CREATE OR REPLACE FUNCTION public.facc_ledger(
	iflag integer DEFAULT NULL::integer,
	icompany_id integer DEFAULT 0,
	iledger_code bigint DEFAULT NULL::bigint,
	iacc_group integer DEFAULT NULL::integer,
	iledger_short character varying DEFAULT NULL::character varying,
	iledger_ename character varying DEFAULT NULL::character varying,
	iledger_tname character varying DEFAULT NULL::character varying,
	iledger_eadd1 character varying DEFAULT NULL::character varying,
	iledger_eadd2 character varying DEFAULT NULL::character varying,
	iledger_eadd3 character varying DEFAULT NULL::character varying,
	iledger_pincode character varying DEFAULT NULL::character varying,
	iledger_email character varying DEFAULT NULL::character varying,
	iledger_phone character varying DEFAULT NULL::character varying,
	iledger_phone1 character varying DEFAULT NULL::character varying,
	istate_code character varying DEFAULT NULL::character varying,
	igst_type character varying DEFAULT NULL::character varying,
	igst_no character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	iaadhar_no character varying DEFAULT NULL::character varying,
	istatus boolean DEFAULT NULL::boolean,
	iuser_id integer DEFAULT NULL::integer,
	istate_name character varying DEFAULT NULL::character varying)
    RETURNS SETOF refcursor 
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    ROWS 1000
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code = iledger_code)
		THEN
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_short, ledger_ename, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				ledger_pincode, ledger_email, ledger_phone, ledger_phone1, state_code, gst_type, gst_no,
				pan_no, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, bill_balance, status,
				aadhar_no, ledger_entry, active_status, state_name)
				VALUES (icompany_id, iacc_group, iledger_short, iledger_ename, iledger_eadd1, iledger_eadd2, iledger_eadd3,
						iledger_pincode, iledger_email, iledger_phone, iledger_phone1, istate_code, igst_type,
						igst_no, ipan_no, iledger_tname, iledger_eadd1, iledger_eadd2, iledger_eadd3,
						false, true, iaadhar_no, true, istatus, istate_name)
						RETURNING ledger_code INTO iledger_code;
						
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>17, ilog_keyno=>iledger_code, ilog_keyname=>iledger_ename, iuser_id=>iuser_id);						
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>17, ilog_keyno=>iledger_code) INTO source_json;
			
			UPDATE public.acc_ledgers
				SET company_id = icompany_id, acc_group = iacc_group, ledger_short = iledger_short,
					ledger_ename = iledger_ename, ledger_eadd1 = iledger_eadd1, ledger_eadd2 = iledger_eadd2,
					ledger_eadd3 = iledger_eadd3, ledger_pincode = iledger_pincode, ledger_email = iledger_email,
					ledger_phone = iledger_phone, ledger_phone1 = iledger_phone1, state_code = istate_code,
					gst_type = igst_type, gst_no = igst_no, pan_no = ipan_no, ledger_tname = iledger_tname,
					ledger_tadd1 = iledger_eadd1, ledger_tadd2 = iledger_eadd2, ledger_tadd3 = iledger_eadd3,
					status = true, active_status = istatus, aadhar_no = iaadhar_no, state_name = istate_name
				WHERE ledger_code = iledger_code;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>17, ilog_keyno=>iledger_code, ilog_keyname=>iledger_ename, ioriginal_record=>source_json, iuser_id=>iuser_id);
		END IF;
		
		OPEN icursor FOR 
		SELECT iledger_code;
		RETURN NEXT icursor;
		
	ELSIF (iflag = 2) --select
	THEN
		OPEN icursor FOR
		SELECT
			LEDGER.*, AG.group_name
			FROM
				acc_ledgers LEDGER
				INNER JOIN acc_groups AG ON AG.group_id = LEDGER.acc_group
			WHERE
				LEDGER.ledger_code = iledger_code;
		RETURN NEXT icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers
			SET active_status = false
			WHERE ledger_code = iledger_code AND ledger_entry = true
			RETURNING ledger_ename INTO iledger_ename;
			
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>17, ilog_keyno=>iledger_code, ilog_keyname=>iledger_ename, iuser_id=>iuser_id);
			
		OPEN icursor FOR 
		SELECT 1;
		RETURN NEXT icursor;

	ELSIF (iflag = 4)	--duplicate 
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(iledger_ename) AND ledger_code != iledger_code AND status = true;
		RETURN NEXT icursor;
		
	END IF;
END;
$BODY$;


ALTER TABLE public.suppliers
    ADD COLUMN state_name character varying COLLATE pg_catalog."default";
UPDATE public.suppliers SET state_name = (SELECT state_name FROM state_codes WHERE state_code = suppliers.state_code);		
ALTER TABLE public.suppliers ALTER COLUMN state_name SET NOT NULL; 


DROP FUNCTION public.fsupplier_master;
CREATE OR REPLACE FUNCTION public.fsupplier_master(
	iflag integer,
	isup_company integer DEFAULT NULL::integer,
	isup_group integer DEFAULT NULL::integer,
	isup_id integer DEFAULT NULL::integer,
	isup_name text DEFAULT NULL::text,
	isup_address1 text DEFAULT NULL::text,
	isup_address2 text DEFAULT NULL::text,
	isup_address3 text DEFAULT NULL::text,
	istate_code character varying DEFAULT NULL::character varying,
	ipincode text DEFAULT NULL::text,
	isup_short text DEFAULT NULL::text,
	isup_tel text DEFAULT NULL::text,
	isup_phone text DEFAULT NULL::text,
	imail_id text DEFAULT NULL::text,
	iwebsite_address character varying DEFAULT NULL::character varying,
	icheque_pre_name text DEFAULT NULL::text,
	icredit_days integer DEFAULT NULL::integer,
	ipurchase_type integer DEFAULT NULL::integer,
	isup_status boolean DEFAULT NULL::boolean,
	igst_type character varying DEFAULT NULL::character varying,
	igst_no character varying DEFAULT NULL::character varying,
	ipan_no character varying DEFAULT NULL::character varying,
	icash_disc_perc numeric DEFAULT NULL::numeric,
	iis_customer boolean DEFAULT NULL::boolean,
	icollection_days character varying DEFAULT NULL::character varying,
	iregional_name character varying DEFAULT NULL::character varying,
	iregional_address1 character varying DEFAULT NULL::character varying,
	iregional_address2 character varying DEFAULT NULL::character varying,
	iregional_address3 character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iis_godown boolean DEFAULT NULL::boolean,
	istate_name character varying DEFAULT NULL::character varying)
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
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code = isup_id)
		THEN
			INSERT INTO public.acc_ledgers
				(company_id, acc_group, ledger_ename, ledger_short, ledger_eadd1, ledger_eadd2, ledger_eadd3,
				 ledger_pincode, ledger_tname, ledger_tadd1, ledger_tadd2, ledger_tadd3, ledger_email,
				 ledger_tel, ledger_phone, bill_balance, gst_no, pan_no, gst_type, state_code, active_status,
				 status, ledger_entry, is_godown, state_name)
				VALUES (isup_company, 49, isup_name, isup_short, isup_address1, isup_address2, isup_address3,
						ipincode, iregional_name, iregional_address1, iregional_address2, iregional_address3,
						imail_id, isup_tel, isup_phone, true, igst_no, ipan_no, igst_type, istate_code,
						isup_status, true, false, iis_godown, istate_name) RETURNING ledger_code INTO isup_id;

			INSERT INTO public.suppliers
				(sup_id, sup_name, sup_address1, sup_address2, sup_address3, pincode, state_code, sup_short,
				 sup_tel, sup_phone, mail_id, credit_days, purchase_type, active_status, sup_group, sup_company,
				 website_address, cash_disc_perc, is_customer, collection_days, gst_no, pan_no, gst_type,
				 regional_name, regional_address1, regional_address2, regional_address3, status,
				 is_godown, state_name)
				VALUES (isup_id, isup_name, isup_address1, isup_address2, isup_address3, ipincode, istate_code,
				 		isup_short, isup_tel, isup_phone, imail_id, icredit_days, ipurchase_type, isup_status,
				 		isup_group, isup_company, iwebsite_address, icash_disc_perc, iis_customer, icollection_days,
				 		igst_no, ipan_no, igst_type, iregional_name, iregional_address1, iregional_address2,
				 		iregional_address3, true, iis_godown, istate_name);
						
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);						
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>10, ilog_keyno=>isup_id) INTO source_json;
			
			UPDATE acc_ledgers
				SET company_id = isup_company, ledger_ename = isup_name, ledger_short = isup_short,
					ledger_eadd1 = isup_address1, ledger_eadd2 = isup_address2, ledger_eadd3 = isup_address3,
					ledger_pincode = ipincode, state_code = istate_code, ledger_tname = iregional_name,
					ledger_tadd1 = iregional_address1, ledger_tadd2 = iregional_address2,
					ledger_tadd3 = iregional_address3, ledger_email = imail_id, ledger_tel = isup_tel,
					ledger_phone = isup_phone, gst_no = igst_no,  pan_no = ipan_no,  gst_type = igst_type,
					is_godown = iis_godown, active_status = isup_status, state_name = istate_name
				WHERE ledger_code  = isup_id;

			UPDATE suppliers
				SET sup_name = isup_name, sup_address1 = isup_address1,  sup_address2 = isup_address2, 
					sup_address3 = isup_address3, pincode = ipincode, state_code = istate_code,
					sup_short = isup_short, sup_tel = isup_tel, sup_phone = isup_phone, mail_id = imail_id,
					credit_days = icredit_days, purchase_type = ipurchase_type, active_status = isup_status, 
					sup_group = isup_group, sup_company = isup_company, website_address = iwebsite_address, 
					cash_disc_perc = icash_disc_perc, is_customer = iis_customer, collection_days = icollection_days,
					gst_no = igst_no, pan_no = ipan_no, gst_type = igst_type, regional_name = iregional_name, 
					regional_address1 = iregional_address1, regional_address2 = iregional_address2, 
					regional_address3 = iregional_address3, is_godown = iis_godown, state_name = istate_name
				WHERE sup_id = isup_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
		
		OPEN icursor FOR 
		SELECT isup_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT * FROM suppliers WHERE sup_id = isup_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers SET active_status = false WHERE ledger_code = isup_id;
		UPDATE suppliers SET active_status = false WHERE sup_id = isup_id RETURNING sup_name INTO isup_name;		
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>10, ilog_keyno=>isup_id, ilog_keyname=>isup_name, iuser_id=>iuser_id);		
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;

	ELSIF (iflag = 4)	--duplicate supplier name
	THEN
		OPEN icursor FOR
		SELECT 1 FROM acc_ledgers WHERE lower(ledger_ename) = lower(isup_name) AND ledger_code != isup_id AND status = true;
		RETURN icursor;
	END IF;
END;
$BODY$;


DROP FUNCTION public.femployee_master;

CREATE OR REPLACE FUNCTION public.femployee_master(
	iflag integer,
	iemp_id integer DEFAULT NULL::integer,
	iemp_name character varying DEFAULT NULL::character varying,
	iemp_address character varying DEFAULT NULL::character varying,
	iemp_code character varying DEFAULT NULL::character varying,
	imobile_no character varying DEFAULT NULL::character varying,
	iemail_id character varying DEFAULT NULL::character varying,
	iprofile_photo text DEFAULT NULL::text,
	idepartment_id integer DEFAULT NULL::integer,
	idesignation_id integer DEFAULT NULL::integer,
	isales_commision boolean DEFAULT NULL::boolean,
	icommision_type character varying DEFAULT NULL::character varying,
	icommision_perc numeric DEFAULT NULL::numeric,
	iemp_sex character varying DEFAULT NULL::character varying,
	imarital_status character varying DEFAULT NULL::character varying,
	iblood_group character varying DEFAULT NULL::character varying,
	iemp_dob date DEFAULT NULL::date,
	ijoined_date date DEFAULT NULL::date,
	iresigned_date date DEFAULT NULL::date,
	isalary_type character varying DEFAULT NULL::character varying,
	isalary_amount numeric DEFAULT NULL::numeric,
	iemp_bata numeric DEFAULT NULL::numeric,
	iemp_kmbata numeric DEFAULT NULL::numeric,
	iatt_shift integer DEFAULT NULL::integer,
	iatt_constraint integer DEFAULT NULL::integer,
	iatt_holiday_group integer DEFAULT NULL::integer,
	iactive_status boolean DEFAULT NULL::boolean,
	iremarks character varying DEFAULT NULL::character varying,
	iuser_id integer DEFAULT NULL::integer,
	iemp_photo bytea DEFAULT NULL::bytea)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$

DECLARE icursor refcursor DEFAULT 'cursor';
DECLARE source_json JSON;
DECLARE loan_id INTEGER;

BEGIN
	IF (iflag = 1) --insert
	THEN
		IF NOT EXISTS (SELECT 1 FROM acc_ledgers WHERE ledger_code = iemp_id)
		THEN
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_short, ledger_ename, ledger_email, ledger_phone, ledger_tname,
				bill_balance, status, active_status, ledger_entry, state_code, gst_type, state_name)
				VALUES (0, idepartment_id, iemp_code, concat(iemp_name, '(Emp)'), iemail_id, imobile_no,
						concat(iemp_name, '(Emp)'), false, true, true, false, '33', 'UnRegistered', 'Tamil Nadu')
						RETURNING ledger_code INTO iemp_id;
						
			INSERT INTO public.acc_ledgers(
				company_id, acc_group, ledger_short, ledger_ename, ledger_email, ledger_phone, ledger_tname,
				bill_balance, status, active_status, ledger_entry, state_code, gst_type, state_name)
				VALUES (0, 15, iemp_code, concat(iemp_name, ' (Loan & Advance)'), iemail_id, imobile_no,
						concat(iemp_name, ' (Loan & Advance)'), false, true, true, false, '33',
						'UnRegistered', 'Tamil Nadu') RETURNING ledger_code INTO loan_id;						
						
			INSERT INTO public.employee_master(
				emp_id, emp_name, emp_address, emp_code, mobile_no, email_id, profile_photo, department_id,
				designation_id, sales_commision, commision_type, commision_perc, emp_sex, marital_status,
				blood_group, emp_dob, joined_date, resigned_date, salary_type, salary_amount, emp_bata,
				emp_kmbata, att_shift, att_constraint, att_holiday_group, active_status, status, remarks,
				loan_ledger, emp_photo)
				VALUES (iemp_id, iemp_name, iemp_address, iemp_code, imobile_no, iemail_id, iprofile_photo,
						idepartment_id, idesignation_id, isales_commision, icommision_type, icommision_perc,
						iemp_sex, imarital_status, iblood_group, iemp_dob, ijoined_date, iresigned_date,
						isalary_type, isalary_amount, iemp_bata, iemp_kmbata, iatt_shift, iatt_constraint,
						iatt_holiday_group, iactive_status, true, iremarks, loan_id, iemp_photo);
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'New', ilog_screen=>11, ilog_keyno=>iemp_id, ilog_keyname=>iemp_name, iuser_id=>iuser_id);						
		ELSE
			--data log history
			SELECT faudit_log(iflag=>2, ilog_screen=>11, ilog_keyno=>iemp_id) INTO source_json;
			
			UPDATE
				public.acc_ledgers
				SET acc_group = idepartment_id, ledger_ename = concat(iemp_name, '(Emp)'), 
					ledger_short = iemp_code, ledger_tname = concat(iemp_name, '(Emp)'),
					ledger_phone = imobile_no, active_status = iactive_status
				WHERE ledger_code = iemp_id;
				
			UPDATE public.employee_master
				SET emp_name = iemp_name, emp_address = iemp_address, emp_code = iemp_code, mobile_no = imobile_no,
					email_id = iemail_id, profile_photo = iprofile_photo, department_id = idepartment_id,
					designation_id = idesignation_id, sales_commision = isales_commision,
					commision_type = icommision_type, commision_perc = icommision_perc, emp_sex = iemp_sex,
					marital_status = imarital_status, blood_group=iblood_group, emp_dob = iemp_dob,
					joined_date = ijoined_date, resigned_date = iresigned_date, salary_type = isalary_type,
					salary_amount = isalary_amount, emp_bata = iemp_bata, emp_kmbata = iemp_kmbata,
					att_shift = iatt_shift, att_constraint = iatt_constraint,
					att_holiday_group = iatt_holiday_group, active_status = iactive_status, remarks = iremarks,
					emp_photo = iemp_photo
				WHERE emp_id = iemp_id
				RETURNING loan_ledger INTO loan_id;
				
			UPDATE
				public.acc_ledgers
				SET ledger_ename = concat(iemp_name, ' (Loan & Advance)'), 
					ledger_short = iemp_code, ledger_tname = concat(iemp_name, ' (Loan & Advance)'),
					ledger_phone = imobile_no, active_status = iactive_status
				WHERE ledger_code = loan_id;
				
			--data log history
			PERFORM faudit_log(iflag=>1, ilog_type=>'Edit', ilog_screen=>11, ilog_keyno=>iemp_id, ilog_keyname=>iemp_name, ioriginal_record=>source_json, iuser_id=>iuser_id);				
		END IF;
			
		OPEN icursor FOR 
		SELECT iemp_id AS employee_id;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select
	THEN 
		OPEN icursor FOR
		SELECT
			EMP.*, AG.group_name, DESIG.designation_name, SHIFT.shift_name, CONST.constraint_name
			FROM
				public.employee_master EMP
				INNER JOIN public.acc_groups AG ON AG.group_id=EMP.department_id
				LEFT JOIN public.employee_designations DESIG ON DESIG.designation_id=EMP.designation_id
				LEFT JOIN attendance.employee_shifts SHIFT ON SHIFT.shift_id=EMP.att_shift
				LEFT JOIN attendance.employee_constraints CONST ON CONST.constraint_id=EMP.att_constraint
			WHERE
				EMP.emp_id = iemp_id;
		RETURN icursor;

	ELSIF (iflag = 3)	--delete
	THEN
		UPDATE acc_ledgers SET status = false WHERE ledger_code = iemp_id;
		UPDATE employee_master SET status = false WHERE emp_id = iemp_id RETURNING emp_name INTO iemp_name;
		--data log history
		PERFORM faudit_log(iflag=>1, ilog_type=>'Delete', ilog_screen=>11, ilog_keyno=>iemp_id, ilog_keyname=>iemp_name, iuser_id=>iuser_id);
			
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 4)	--duplicate
	THEN				
		OPEN icursor FOR
		SELECT 1 FROM employee_master WHERE lower(emp_name) = lower(iemp_name) AND emp_id != iemp_id;
		RETURN icursor;
	END IF;
END;
$BODY$;

ALTER TABLE public.sales_tranlog
    ADD COLUMN ship_stnam character varying DEFAULT NULL;

ALTER TABLE public.sales_tranlog
    ADD COLUMN dispatch_stnam character varying DEFAULT NULL;
    
ALTER TABLE public.sales_tranlog
    ADD COLUMN cust_stnam character varying;    
    
UPDATE public.sales_tranlog SET dispatch_stnam = (SELECT state_name FROM state_codes WHERE state_code = sales_tranlog.dispatch_stcd);
UPDATE public.sales_tranlog SET ship_stnam = (SELECT state_name FROM state_codes WHERE state_code = sales_tranlog.ship_stcd);
UPDATE public.sales_tranlog SET cust_stnam = (SELECT state_name FROM state_codes WHERE state_code = sales_tranlog.cust_stcd);

ALTER TABLE public.sales_tranlog ALTER COLUMN cust_stnam SET NOT NULL; 


INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (72, 'Generate e-Way Bill after saving voucher', 'No');
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (73, 'Generate e-Invoice after saving voucher', 'No');
	
CREATE INDEX idx_pkey_acc_voucher_types
    ON public.acc_voucher_types USING btree
    (voucher_id ASC NULLS LAST)
    TABLESPACE pg_default;
    
INSERT INTO public.acc_voucher_types(
	voucher_id, voucher_short, voucher_desc, voucher_crdr, acc_type, print_flag, print_style)
	VALUES (2013, 'e-Way Bill', 'e-Way Bill', null, null, 'N', 0);
	
INSERT INTO public.print_styles(
	style_name, voucher_type, query1, query2, query3, query4, query5, style_id, active_status, print_method, xml_text, data_band_height, report_band_height, printer_name, preview, voucher_code, status, media_type, crosstab_query)
	VALUES ($$NIC Format$$, $$e-Way Bill$$, $$SELECT
	COMP.comp_name, COMP.comp_gst_no,
	
	coalesce(SAL.dispatch_gstin, COMP.comp_gst_no) as sup_gstin,
	coalesce(SAL.dispatch_trdnm, COMP.comp_name) as sup_name,
	coalesce(SAL.dispatch_loc, COMP.comp_address3) as sup_loc,
	coalesce(SAL.dispatch_stnam, COMP.state_name) as sup_stnam,
	coalesce(SAL.dispatch_pin::text, COMP.comp_pin) as sup_pin,
	
	coalesce(SAL.ship_gstin, SAL.cust_gstin) as cust_gstin,
	coalesce(SAL.ship_trdnm, SAL.cust_name) as cust_name,
	coalesce(SAL.ship_loc, SAL.cust_loc) as cust_loc,
	coalesce(SAL.ship_stnam, SAL.cust_stnam) as cust_stnam,
	coalesce(SAL.ship_pin, SAL.cust_pin) as cust_pin,
	
	SAL.bill_refno, to_char(SAL.sale_date, 'dd/MM/yyyy') AS sale_date, SAL.bill_value, SAL.ewb_transnam,
		
	SAL.ewb_no, to_char(SAL.ewb_date,'dd/MM/yyyy hh:mm AM') AS ewb_date, to_char(SAL.ewb_valid,'dd/MM/yyyy hh:mm AM') AS ewb_valid,
	SAL.ewb_vehno, SAL.ewb_transnam, SAL.ewb_distance,
	
	SD.item_com_code, SD.item_ename
FROM
	public.sales_tranlog SAL
	INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
	INNER JOIN LATERAL (
		SELECT ITM.item_com_code, ITM.item_ename
			FROM public.sale_details SD
				 INNER JOIN public.item_master ITM ON ITM.item_id = SD.item_id
			WHERE SD.acc_year = '%1' AND SD.voucher_no = %2 AND SD.item_slno = 1
			LIMIT 1
	) SD ON TRUE
WHERE
	SAL.acc_year = '%1' AND SAL.voucher_no = %2;$$, $$SELECT '';$$, null, null, null, (SELECT max(style_id)+1 from print_styles), true, $$Graphics$$, $$<?xml version="1.0" encoding="UTF-8"?>
<Reports programmer="Aleksey Osipov" email="aliks-os@ukr.net" lib="QtRPT">
  <Script><![CDATA[]]></Script>
  <Report marginsLeft="40" marginsBottom="40" orientation="0" marginsTop="40" pageHeight="1188" borderWidth="1" pageFormat="A4" pageNo="1" border="0" watermarkOpacity="0" marginsRight="40" borderColor="" borderStyle="solid" pageWidth="840" watermark="0" watermarkPixmap="">
    <ReportBand name="RepTitleBand1" bandNo="1" type="ReportTitle" height="1012" width="760">
      <TContainerLine lineStartX="41" arrowStart="0" name="line1" lineEndX="721" borderWidth="2px" type="line" lineStartY="992" groupName="" arrowEnd="0" printing="1" borderColor="rgba(0,0,0,255)" ZValue="2" lineEndY="992" borderStyle="solid"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Arial" height="24" top="1" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="760" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="12" name="field1" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="0" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="1" value="E-WAY BILL SYSTEM" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Arial" height="24" top="25" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hCenter" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="760" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="11" name="field2" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="0" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="1" value="e-Way Bill" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField autoHeight="0" borderRight="rgba(0,0,0,255)" fontFamily="Arial" height="100" top="57" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hCenter" borderBottom="rgba(0,0,0,255)" barcodeHeight="50" printing="1" renderingMode="0" width="200" barcodeFrameType="0" fontItalic="0" aligmentV="vCenter" fontSize="12" name="barcode1" borderColor="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" ZValue="11" fontUnderline="0" borderWidth="1px" groupName="" backgroundColor="rgba(255,255,255,255)" barcodeType="58" borderStyle="solid" left="284" value="[ewb_no]" type="barcode" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="178" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field3" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="e-Way Bill No:" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="210" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field4" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="e-Way Bill Date:" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="242" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field5" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Generated By:" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="274" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field6" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Valid From:" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="306" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field7" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Valid Until:" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="178" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="11" name="field8" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[ewb_no]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="210" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field9" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[ewb_date]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="242" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field10" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[comp_gst_no] - [comp_name]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="274" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field11" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[ewb_date] - [ewb_distance] Kms" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="306" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field12" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[ewb_valid]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="35" top="338" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field13" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Part - A" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="373" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field14" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="GSTIN of Supplier" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="405" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field15" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Place of Dispatch" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="437" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field16" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="GSTIN of Recipient" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="469" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field17" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Place of Delivery" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="501" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field18" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Document No" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="533" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field19" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Document Date" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="565" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field20" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Transaction Type" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="597" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field21" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Value of Goods" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="629" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field22" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="HSN Code" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="661" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field23" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Reason for Transportation" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="693" rotate="0" fontBold="0" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field24" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Transporter" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="26" top="725" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="200" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field25" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Part - B" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="69" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field26" borderColor="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Mode" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="102" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field27" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="110" value="Vehicle/&#xa;Trans&#xa;Doc No &amp; Date" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="102" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field28" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="211" value="From" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="133" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field29" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="312" value="Entered Date" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="133" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field30" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="444" value="Entered By" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="73" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field31" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="576" value="CEWB&#xa;No.&#xa;(if any)" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(0,0,0,255)" fontFamily="Ubuntu" height="46" top="774" rotate="0" fontBold="1" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="73" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field32" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="648" value="Multi&#xa;Veh.Info&#xa;(if any)" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(0,0,0,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="73" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field33" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="648" value="-" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="73" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field34" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="576" value="-" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="133" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field35" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="444" value="[comp_gst_no]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="133" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field36" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="312" value="[ewb_date]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="102" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field37" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="211" value="[sup_loc]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="102" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field38" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="110" value="[ewb_vehno]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="46" top="820" rotate="0" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="69" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="9" name="field39" borderColor="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="42" value="Road" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField autoHeight="0" borderRight="rgba(0,0,0,255)" fontFamily="Arial" height="66" top="925" fontBold="0" borderTop="rgba(0,0,0,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" barcodeHeight="50" printing="1" renderingMode="0" width="200" barcodeFrameType="0" fontItalic="0" aligmentV="vCenter" fontSize="12" name="barcode2" borderColor="rgba(0,0,0,255)" borderLeft="rgba(0,0,0,255)" ZValue="11" fontUnderline="0" borderWidth="1px" groupName="" backgroundColor="rgba(255,255,255,255)" barcodeType="20" borderStyle="solid" left="261" value="[ewb_no]" type="barcode" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="373" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field40" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[sup_gstin], [sup_name]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="405" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field41" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[sup_loc], [sup_stnam] - [sup_pin]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="437" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field42" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[cust_gstin], [cust_name]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="469" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field43" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[cust_loc], [cust_stnam] - [cust_pin]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="501" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field44" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[bill_refno]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="533" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field45" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[sale_date]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="565" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field46" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="- NA -" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="597" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field47" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[bill_value]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="629" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field48" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[item_com_code] - [item_ename]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="661" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(255,255,255,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field49" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="Outward - Supply" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
      <TContainerField format="" autoHeight="0" borderRight="rgba(255,255,255,255)" fontFamily="Ubuntu" height="32" top="693" rotate="0" fontBold="1" borderTop="rgba(255,255,255,255)" aligmentH="hLeft" borderBottom="rgba(0,0,0,255)" printing="1" renderingMode="0" width="479" input_format="" fontItalic="0" aligmentV="vCenter" fontSize="10" name="field50" borderColor="rgba(0,0,0,255)" borderLeft="rgba(255,255,255,255)" ZValue="11" fontUnderline="0" borderWidth="2px" groupName="" textWrap="1" backgroundColor="rgba(255,255,255,255)" borderStyle="solid" highlighting="" left="241" value="[ewb_transnam]" type="label" fontStrikeout="0" fontColor="rgba(0,0,0,255)"/>
    </ReportBand>
    <ReportBand name="MasterHeaderBand1" bandNo="1" type="MasterHeader" height="6" showInGroup="0" width="760"/>
    <ReportBand startNewNumeration="0" name="MasterDataBand1" groupingField="" bandNo="1" startNewPage="0" type="MasterData" dataSourceName="" height="11" width="760"/>
  </Report>
</Reports>
$$, 0, 0, null, false, 2013, true, 'Fixed Size Paper', null);	


UPDATE public.grid_details
SET grid_sql = $$SELECT voucher_no,
	CASE WHEN ewb_status = 1 then 'Pending'
		 WHEN ewb_status = 2 then 'Cancelled'
		 WHEN ewb_status = 3 then 'Generated' END AS ewb_status,		 
	sale_date, cust_name, cust_gstin, voucher_desc, bill_refno, bill_value, ewb_vehno, ewb_distance
FROM (
	SELECT SAL.voucher_no,
		CASE WHEN SAL.status = true AND SAL.ewb_no is null then 1
			 WHEN SAL.ewb_canceled = 1 then 2
			 WHEN SAL.status = true AND SAL.ewb_no is not null then 3 END AS ewb_status,
		SAL.sale_date, SAL.cust_name, SAL.cust_gstin, AVT.voucher_desc, SAL.bill_refno, SAL.bill_value, SAL.ewb_vehno, SAL.ewb_distance
	FROM public.sales_tranlog SAL
		 INNER JOIN public.acc_voucher_types AVT ON AVT.voucher_id = SAL.voucher_type		 
		 INNER JOIN public.companys COMP ON COMP.comp_id = SAL.company_id
	WHERE SAL.acc_year = 'iacc_year' AND SAL.company_id = icompany_id AND SAL.status = true AND
		  COMP.eway_applicable = true AND SAL.sale_date::date >= COMP.eway_date AND
		  CASE WHEN (COMP.state_code = SAL.cust_stcd AND COMP.eway_intra_apl = true) THEN SAL.bill_value > COMP.eway_intra_limit ELSE SAL.status = true END AND
		  CASE WHEN COMP.state_code != SAL.cust_stcd THEN SAL.bill_value > COMP.eway_inter_limit ELSE SAL.status = true END
) SAL
WHERE CASE WHEN ionly_pending = false THEN sale_date::date BETWEEN 'ifrom_date' AND 'ito_date' ELSE ewb_status = 1 END
ORDER BY ewb_status, sale_date;$$
WHERE grid_id = 689;

delete from grid_columns where grid_id = 689;
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	0	,	$$Text$$	,	$$#$$	,	10	,	$$Left$$	,	False	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	1	,	$$Text$$	,	$$Status$$	,	10	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	2	,	$$Date$$	,	$$Date$$	,	10	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	3	,	$$Text$$	,	$$Customer$$	,	15.89	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	4	,	$$Text$$	,	$$GSTIN/UIN$$	,	13.88	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	5	,	$$Text$$	,	$$Voucher Type$$	,	10	,	$$Left$$	,	False	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	6	,	$$Text$$	,	$$Voucher No$$	,	10	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	7	,	$$NumericTS$$	,	$$Value$$	,	13.88	,	$$Right$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	8	,	$$Text$$	,	$$Vehicle No$$	,	10	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
INSERT INTO public.grid_columns( grid_id, column_no, data_type, column_name, column_width, column_alignment, column_visibility, column_filter, column_total, column_grouping, column_color, cell_condition, condition_color, check_status) VALUES (	689	,	9	,	$$Number$$	,	$$Distance(Km)$$	,	11.94	,	$$Left$$	,	True	,	False	,	False	,	False	,	NULL	,	NULL	,	NULL	,	$$None$$	);
	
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
		SELECT SAL.company_id, COMP.comp_gst_no, SAL.sale_date, SAL.bill_refno, SAL.doc_type, SAL.einv_irn, SAL.ewb_vehno, SAL.ewb_distance, SAL.ewb_transid, SAL.ewb_transnam, SAL.ewb_no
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
			COMP.tcs_applicable AS tcs_company, CUST.tcs_applicable AS tcs_customer, CUST.gst_type, CUST.state_code,
			CASE WHEN CUST.pan_no = '' THEN false ELSE true END AS cust_pan, CON.contract_id,
			SAL.total_sales, LOYCRD.cust_points, CUST.state_name
			FROM
				public.customers CUST
				INNER JOIN public.area_master AREA ON AREA.area_id = CUST.area_id
				INNER JOIN public.companys COMP ON COMP.comp_id = icompany_id
				LEFT JOIN LATERAL (
					SELECT SUM(CASE WHEN crdr = 'Cr' THEN bill_pv ELSE -bill_pv END) AS cust_points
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
						WHERE COMP.tcs_applicable = true AND acc_year = iacc_year AND company_id = icompany_id AND sale_cust_id = isale_cust_id AND status = true AND voucher_no != ivoucher_no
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

