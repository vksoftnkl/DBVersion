--acc pendings branch id
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'acc_pendings'
          AND column_name = 'branch_id'
    ) THEN
        ALTER TABLE public.acc_pendings
        ADD COLUMN branch_id integer DEFAULT 1;
    END IF;
END
$$;

UPDATE public.acc_pendings SET branch_id = 1;
ALTER TABLE public.acc_pendings ALTER COLUMN branch_id SET NOT NULL;
ALTER TABLE public.acc_pendings ALTER COLUMN branch_id SET DEFAULT 1;


--acc vouchers branch id
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'acc_vouchers'
          AND column_name = 'branch_id'
    ) THEN
        ALTER TABLE public.acc_vouchers
        ADD COLUMN branch_id integer DEFAULT 1;
    END IF;
END
$$;

UPDATE public.acc_vouchers SET branch_id = 1;
ALTER TABLE public.acc_vouchers ALTER COLUMN branch_id SET NOT NULL;
ALTER TABLE public.acc_vouchers ALTER COLUMN branch_id SET DEFAULT 1;



--acc voucher header branch id
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'acc_voucher_header'
          AND column_name = 'branch_id'
    ) THEN
        ALTER TABLE public.acc_voucher_header
        ADD COLUMN branch_id integer DEFAULT 1;
    END IF;
END
$$;

UPDATE public.acc_voucher_header SET branch_id = 1;
ALTER TABLE public.acc_voucher_header ALTER COLUMN branch_id SET NOT NULL;
ALTER TABLE public.acc_voucher_header ALTER COLUMN branch_id SET DEFAULT 1;


--delivery
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'delivery'
          AND column_name = 'branch_id'
    ) THEN
        ALTER TABLE public.delivery
        ADD COLUMN branch_id integer DEFAULT 1;
    END IF;
END
$$;

UPDATE public.delivery SET branch_id = 1;
ALTER TABLE public.delivery ALTER COLUMN branch_id SET NOT NULL;
ALTER TABLE public.delivery ALTER COLUMN branch_id SET DEFAULT 1;


--stocks
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'stocks'
          AND column_name = 'branch_id'
    ) THEN
        ALTER TABLE public.stocks
        ADD COLUMN branch_id integer DEFAULT 1;
    END IF;
END
$$;

UPDATE public.stocks SET branch_id = 1;
ALTER TABLE public.stocks ALTER COLUMN branch_id SET NOT NULL;
ALTER TABLE public.stocks ALTER COLUMN branch_id SET DEFAULT 1;


--add audit screen 29 if not exists
DELETE FROM public.audit_screens WHERE screen_id = 29;

INSERT INTO public.audit_screens(
	screen_id, screen_name, is_master, audit_sql)
	VALUES (29, $$Promotion Schemes$$, false, $$SELECT json_build_object(
	'Scheme Name', ps_name,
	'Start Date', to_char(ps_start, 'dd/MM/yyyy hh:mi AM'),
	'End Date', to_char(ps_end, 'dd/MM/yyyy hh:mi AM'),
	'Bill Type', ps_bill_type,
	'Scheme Type', ps_type,
	'Customer', ps_cust_settings,
	'Item', ps_item_settings,
	'Active', CASE WHEN ps_active THEN 'Yes' ELSE 'No' END)
FROM public.promotion_schemes
WHERE ps_id = ivoucher_no;$$);
