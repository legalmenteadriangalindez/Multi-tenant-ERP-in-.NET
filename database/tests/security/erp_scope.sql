-- Ejecutar como superusuario en una base desechable recién instalada.
-- Todas las fixtures y los roles de prueba se revierten al finalizar.
\set ON_ERROR_STOP on
BEGIN;
DO $check$ BEGIN
  IF EXISTS (SELECT FROM public.companies) THEN
    RAISE EXCEPTION 'La prueba requiere una base vacía de datos operativos';
  END IF;
END $check$;
CREATE ROLE test_sql_erp LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
GRANT erp_runtime TO test_sql_erp;
INSERT INTO authn.principals(login_name,actor_user_id,tenant_id,tenant_membership_id)
VALUES ('test_sql_erp','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','11111111-1111-4111-8111-111111111111','bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb');
INSERT INTO public.companies(tenant_id,id,company_code,legal_name,company_type,country_code,default_currency_code,timezone,status)
OVERRIDING SYSTEM VALUE VALUES
('11111111-1111-4111-8111-111111111111',81001,'A','A','company','CO','COP','UTC','active'),
('11111111-1111-4111-8111-111111111111',81002,'B','B','company','CO','COP','UTC','active'),
('22222222-2222-4222-8222-222222222222',81003,'C','C','company','CO','COP','UTC','active');
INSERT INTO public.branches(tenant_id,id,company_id,branch_code,name,branch_type,status)
OVERRIDING SYSTEM VALUE VALUES
('11111111-1111-4111-8111-111111111111',82001,81001,'A','A','office','active'),
('11111111-1111-4111-8111-111111111111',82002,81001,'B','B','office','active'),
('11111111-1111-4111-8111-111111111111',82003,81002,'C','C','office','active');
INSERT INTO public.company_memberships(tenant_id,id,company_id,tenant_membership_id,membership_status,valid_from)
OVERRIDING SYSTEM VALUE VALUES
('11111111-1111-4111-8111-111111111111',83001,81001,'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','active',now()-interval '1 day');
INSERT INTO public.branch_assignments(tenant_id,company_id,company_membership_id,branch_id,valid_from,assignment_status)
VALUES ('11111111-1111-4111-8111-111111111111',81001,83001,82001,now()-interval '1 day','active');
INSERT INTO public.warehouses(tenant_id,id,company_id,branch_id,warehouse_code,name,warehouse_type,status)
OVERRIDING SYSTEM VALUE VALUES
('11111111-1111-4111-8111-111111111111',84001,81001,82001,'A','A','main','active'),
('11111111-1111-4111-8111-111111111111',84002,81001,82002,'B','B','main','active');
INSERT INTO public.warehouse_assignments(tenant_id,company_id,company_membership_id,warehouse_id,valid_from,assignment_status)
VALUES ('11111111-1111-4111-8111-111111111111',81001,83001,84001,now()-interval '1 day','active');
INSERT INTO public.stock_movements(tenant_id,company_id,warehouse_id,movement_number,movement_type,occurred_at,status)
VALUES
('11111111-1111-4111-8111-111111111111',81001,84001,'A','entry',now(),'draft'),
('11111111-1111-4111-8111-111111111111',81001,84002,'B','entry',now(),'draft');
SET SESSION AUTHORIZATION test_sql_erp;
SELECT set_config('app.tenant_id','22222222-2222-4222-8222-222222222222',true);
DO $test$ BEGIN
  IF (SELECT array_agg(id ORDER BY id) FROM public.companies) IS DISTINCT FROM ARRAY[81001::bigint] THEN
    RAISE EXCEPTION 'Aislamiento de empresa o tenant incorrecto';
  END IF;
  IF (SELECT array_agg(id ORDER BY id) FROM public.branches) IS DISTINCT FROM ARRAY[82001::bigint] THEN
    RAISE EXCEPTION 'Aislamiento de sucursal incorrecto';
  END IF;
  IF (SELECT array_agg(warehouse_id ORDER BY warehouse_id) FROM public.stock_movements) IS DISTINCT FROM ARRAY[84001::bigint] THEN
    RAISE EXCEPTION 'Aislamiento de almacén incorrecto';
  END IF;
  BEGIN
    PERFORM public.assert_tenant_context('22222222-2222-4222-8222-222222222222');
    RAISE EXCEPTION 'Se aceptó tenant ajeno';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM authn.fn_assert_actor('cccccccc-cccc-4ccc-8ccc-cccccccccccc');
    RAISE EXCEPTION 'Se aceptó actor ajeno';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    UPDATE public.companies SET legal_name='x';
    RAISE EXCEPTION 'Se permitió escritura directa';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET SESSION AUTHORIZATION;
ROLLBACK;
