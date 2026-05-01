-- FUNCTION: public.fbackup_logs(integer, text, text, text)

-- DROP FUNCTION public.fbackup_logs(integer, text, text, text);

CREATE OR REPLACE FUNCTION public.fbackup_logs(
	iflag integer,
	ihost_name text DEFAULT NULL::text,
	idb_name text DEFAULT NULL::text,
	ibackup_location text DEFAULT NULL::text)
    RETURNS refcursor
    LANGUAGE 'plpgsql'

    COST 100
    VOLATILE 
    
AS $BODY$
DECLARE icursor refcursor DEFAULT 'cursor';
BEGIN
	IF (iflag = 1) --insert
	THEN
		INSERT INTO public.backup_logs(
			host_name, db_name, backup_time, backup_location)
			VALUES (ihost_name, idb_name, NOW(), ibackup_location);
				
		OPEN icursor
		FOR SELECT 1;
		RETURN icursor;
		
	ELSIF (iflag = 2) --select backup logs
	THEN 
		OPEN icursor FOR
		SELECT backup_time, host_name, backup_location
		 FROM  backup_logs
		 ORDER BY serial_no DESC LIMIT 5;
		RETURN icursor;
		
	ELSIF (iflag = 3)	--delete sales data
	THEN
		DELETE FROM acc_pendings;
		DELETE FROM sale_details;
		DELETE FROM sales_tranlog;
		DELETE FROM sales;
		DELETE FROM acc_vouchers;
		DELETE FROM acc_tender_detail;
		DELETE FROM delivery;
		
		OPEN icursor FOR
		SELECT 1;
		RETURN icursor;
	END IF;
END;
$BODY$;

ALTER FUNCTION public.fbackup_logs(integer, text, text, text)
    OWNER TO postgres;
    
    
CREATE TABLE public.version_update
(
    version_no character varying COLLATE pg_catalog."default" NOT NULL,
    version_date date NOT NULL,
    version_desc character varying COLLATE pg_catalog."default",
    update_date date NOT NULL,
    update_time time without time zone NOT NULL,
    update_user character varying COLLATE pg_catalog."default",
    update_status character(1) COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT pkey_version_updates PRIMARY KEY (version_no, version_date)
)

TABLESPACE pg_default;

INSERT INTO public.version_update(
	version_no, version_date, version_desc, update_date, update_time, update_user, update_status)
	VALUES ('1', '2022/10/08', 'Last release', current_date, current_time, NULL, 'Y');
	
INSERT INTO public.configs(
	conf_id, conf_name, conf_value)
	VALUES (71, 'Data Filtering Method', 0);
