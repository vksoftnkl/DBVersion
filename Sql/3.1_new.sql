delete & insert table columns above > 1603

delete from table_columns where table_id = 506;
delete from table_columns where table_id = 510;


update item_master set batch_based = true;

ALTER TABLE voucher_taxlog ALTER COLUMN tax_unit_id DROP NOT NULL;




ALTER TABLE public.purchases
    ADD COLUMN pur_loc_type character varying COLLATE pg_catalog."default";

ALTER TABLE public.purchases
    ADD COLUMN pur_sgst_val numeric;
	
ALTER TABLE public.purchases
    ADD COLUMN pur_cgst_val numeric;	
	
ALTER TABLE public.purchases
    ADD COLUMN pur_igst_val numeric;
    
ALTER TABLE public.purchases
    ADD COLUMN pur_ts_date timestamp without time zone;    
    

--add tax master tables cgst_perc n sgst n igst per values based on original value
--add function tax master

--add tax ledgers in item_tax_master table
--update corresponding ledgers


--delete and insert report grid 513

    ALTER TABLE public.acc_ledgers
    ADD COLUMN duty_type character varying COLLATE pg_catalog."default";
    
    ALTER TABLE public.acc_ledgers
    ADD COLUMN duty_tax_type character varying COLLATE pg_catalog."default";    
    
    ALTER TABLE public.acc_ledgers
    ADD COLUMN duty_tax_code integer;    
    
    ALTER TABLE public.acc_ledgers
    ADD COLUMN duty_tax_hsn character varying COLLATE pg_catalog."default";            

    
    ALTER TABLE public.acc_ledgers
    ADD COLUMN location_type character varying COLLATE pg_catalog."default";
    
	ALTER TABLE public.acc_ledgers
    ADD COLUMN duty_tax_enable boolean;    
    
      
ALTER TABLE public.bank_details
    ADD COLUMN upi_id character varying COLLATE pg_catalog."default"; 
    

--add sales addl disc perc    
ALTER TABLE public.sale_details
    ADD COLUMN item_adis1_perc numeric;
	
ALTER TABLE public.sale_details
    ADD COLUMN item_adis1_amt numeric;
	
ALTER TABLE public.sale_details
    ADD COLUMN item_adis2_perc numeric;
	
ALTER TABLE public.sale_details
    ADD COLUMN item_adis2_amt numeric;
    
ALTER TABLE public.sales
    ADD COLUMN addl_disc1 numeric;
    
ALTER TABLE public.sales
    ADD COLUMN addl_disc2 numeric;        
    

--add sales_orders addl disc perc    
ALTER TABLE public.sales_order_details
    ADD COLUMN item_adis1_perc numeric;
	
ALTER TABLE public.sales_order_details
    ADD COLUMN item_adis1_amt numeric;
	
ALTER TABLE public.sales_order_details
    ADD COLUMN item_adis2_perc numeric;
	
ALTER TABLE public.sales_order_details
    ADD COLUMN item_adis2_amt numeric;   
    
ALTER TABLE public.sales_orders
    ADD COLUMN addl_disc1 numeric;
    
ALTER TABLE public.sales_orders
    ADD COLUMN addl_disc2 numeric;     
    
ALTER TABLE public.purchases
    ADD COLUMN created_on timestamp without time zone;
ALTER TABLE public.purchases
    ADD COLUMN created_by character varying COLLATE pg_catalog."default";
ALTER TABLE public.purchases
    ADD COLUMN modified_on timestamp without time zone;
ALTER TABLE public.purchases
    ADD COLUMN modified_by character varying COLLATE pg_catalog."default";                
    
update sales_categories set print_style = ARRAY_APPEND(print_style, print_style[1]);
update sales_categories set print_style = ARRAY_APPEND(print_style, print_style[1]);
update sales_categories set print_style = ARRAY_APPEND(print_style, print_style[1]);    
       


TDS Decductee types
-------------------
Artificial Juridical Person
Association of Persons
Body of Individuals
Company - Non Resident
Company - Resident
Co-Operative Society - Non Resident
Co-Operative Society - Resident
Government
Individual/HUF - Non Resident
Individual/HUF - Resident
Local Authority
Partnership Firm




--UPI PAYMENT ENTRY
upi://pay?pa=anything%40payu&pn=Foody&tn=Order&am=100.34&cu=INR
upi://pay?pa=&pn=&am=&cu=&tn=

where:
pa = Payee address or business virtual payment address (VPA).
pn = Payee name or business name.
am = Transaction amount.
cu = Currency Code.
tn = Transaction note.


--change stylesheet
--fsticker printing
--fprint style
--fpurchase
--fcustomer
--ftax_master
--fpurchase
--facc_ledgers
--fsales
--fitem
--fscheme program
--fbillwise payment
--fsync_data
--fgstr1 function for 0% sales return in registered & UNCDR

--insert ledger suspense purchase a/c
--add audit screen 29 for promotion schemes
--add table calc master
--add report 761
--add dropdown >=5063
--add table 576
--add table purchase expenses
--delete forign key voucher tax log item & unit

--update purchase bill_qty to zero
--add table 
--add voucher type 36 for purchase shortage receipt
--add table 578

--add branch data in branch table
--update branch_id in altered table and make it not null and fkey to branch table
--alter table acc_voucher_header drop constraint ukey_acc_voucher_header;
--update acc_voucher_header set branch_id = 1;
--alter table acc_voucher_header alter column branch_id set not null;
--drop acc voucher header company_id checking


--update production output_godown to production godown and set not null
--update item tax id using tax values created newly to tax master table
--calculate price_wot columns in item unit rates based on tax values
--drop n insert report table 527
--drop n insert grid 673
--drop n insert grid 674
--drop n insert grid 676
--drop n insert grid 523
--change print xml of 660



--ue at last
update acc_groups set sub_group_codes = NULL;
alter table acc_groups alter column sub_group_codes SET DATA TYPE integer[] USING sub_group_codes::integer[];

update acc_groups set sub_group_codes = ARRAY[group_id];
select * from facc_groups(iflag:=6);

-- check acc_groups, state, city, area by saving new & editing
-- change trial balance print in grid 660
-- change balance sheet print in grid 685
-- change profit loss print in grid 686
--change grid sql 598
--change grid sql 622

--change dropdown sql 5031
--change dropdown sql 5032
--change dropdown sql 5033
--change dropdown sql 5063
--change dropdown sql 5064
--change dropdown sql 5065

--check acc_voucher_types for missing entries
