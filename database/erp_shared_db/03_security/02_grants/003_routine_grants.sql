-- ERP_SHARED_DB | ACL de funciones y procedimientos.
-- Los comandos se ejecutan después de instalar todas las rutinas.
BEGIN;
SET LOCAL search_path = pg_catalog, public, pg_temp;

DO $revoke_public_routines$
DECLARE
    v_routine RECORD;
BEGIN
    FOR v_routine IN
        SELECT p.oid::regprocedure AS signature, p.prokind
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind IN ('f', 'p')
          AND NOT EXISTS (
              SELECT 1
              FROM pg_catalog.pg_depend AS d
              WHERE d.classid = 'pg_catalog.pg_proc'::regclass
                AND d.objid = p.oid
                AND d.deptype = 'e'
          )
    LOOP
        IF v_routine.prokind = 'p' THEN
            EXECUTE format('REVOKE ALL ON PROCEDURE %s FROM PUBLIC', v_routine.signature);
        ELSE
            EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC', v_routine.signature);
        END IF;
    END LOOP;
END;
$revoke_public_routines$;

-- Cambiar la propiedad de las 18 operaciones de escritura existentes.
-- El rol owner es NOLOGIN, no es propietario de tablas y no tiene BYPASSRLS.
GRANT CREATE ON SCHEMA public TO erp_routine_owner;
DO $procedure_owners$
DECLARE
    v_procedure RECORD;
    v_expected TEXT[] := ARRAY[
        'pr_create_company', 'pr_create_branch', 'pr_create_cost_center',
        'pr_create_fiscal_period', 'pr_assign_company_membership',
        'pr_assign_branch_to_membership', 'pr_create_unit_of_measure',
        'pr_create_unit_conversion', 'pr_create_category', 'pr_create_brand',
        'pr_create_product', 'pr_create_product_variant',
        'pr_assign_product_category', 'pr_assign_product_barcode',
        'pr_create_business_partner', 'pr_assign_partner_role',
        'pr_create_customer_profile', 'pr_create_supplier_profile'
    ];
BEGIN
    FOR v_procedure IN
        SELECT p.oid::regprocedure AS signature
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = ANY(v_expected)
    LOOP
        EXECUTE format('ALTER PROCEDURE %s OWNER TO erp_routine_owner', v_procedure.signature);
        EXECUTE format('REVOKE ALL ON PROCEDURE %s FROM PUBLIC', v_procedure.signature);
        EXECUTE format('GRANT EXECUTE ON PROCEDURE %s TO erp_runtime', v_procedure.signature);
    END LOOP;
END;
$procedure_owners$;

ALTER FUNCTION public.maintain_payment_allocation_totals()
    OWNER TO erp_routine_owner;
REVOKE ALL ON FUNCTION public.maintain_payment_allocation_totals() FROM PUBLIC, erp_runtime;

REVOKE CREATE ON SCHEMA public FROM erp_routine_owner;

-- El runtime puede invocar consultas y helpers, pero no trigger functions.
DO $function_permissions$
DECLARE
    v_function RECORD;
    v_expected TEXT[] := ARRAY[
        'assert_company_scope', 'assert_tenant_context', 'current_tenant_id',
        'fn_read_company_by_id', 'fn_list_companies', 'fn_search_companies',
        'fn_read_branch_by_id', 'fn_list_branches', 'fn_search_branches',
        'fn_read_product_by_id', 'fn_list_products', 'fn_search_products',
        'fn_read_category_by_id', 'fn_list_categories', 'fn_search_categories',
        'fn_read_brand_by_id', 'fn_list_brands', 'fn_search_brands',
        'fn_read_unit_of_measure_by_id', 'fn_list_units_of_measure', 'fn_search_units_of_measure',
        'fn_read_business_partner_by_id', 'fn_list_business_partners', 'fn_search_business_partners'
    ];
BEGIN
    FOR v_function IN
        SELECT p.oid::regprocedure AS signature
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'f'
          AND p.proname = ANY(v_expected)
    LOOP
        EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC', v_function.signature);
        EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO erp_runtime', v_function.signature);
    END LOOP;
END;
$function_permissions$;

-- Los helpers llamados por SECURITY DEFINER se ejecutan con la identidad del
-- propietario de la rutina; se concede EXECUTE explícitamente a dicho rol.
GRANT EXECUTE ON FUNCTION public.assert_tenant_context(UUID) TO erp_routine_owner;
GRANT EXECUTE ON FUNCTION public.assert_company_scope(UUID, BIGINT) TO erp_routine_owner;

-- Las funciones trigger no se exponen como API. PostgreSQL las ejecuta a través
-- de los triggers sin conceder EXECUTE al rol de aplicación.
DO $trigger_functions$
DECLARE
    v_function RECORD;
BEGIN
    FOR v_function IN
        SELECT p.oid::regprocedure AS signature
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        JOIN pg_catalog.pg_type AS t ON t.oid = p.prorettype
        WHERE n.nspname = 'public'
          AND p.prokind = 'f'
          AND t.typname = 'trigger'
    LOOP
        EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC', v_function.signature);
        EXECUTE format('REVOKE ALL ON FUNCTION %s FROM erp_runtime', v_function.signature);
    END LOOP;
END;
$trigger_functions$;

COMMIT;

-- La administración de empresas y asignaciones requiere el rol administrativo.
DO $restrict$ DECLARE r record; BEGIN
  FOR r IN SELECT p.oid::regprocedure AS sig FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    WHERE n.nspname='public' AND p.prokind='p'
      AND p.proname IN ('pr_create_company','pr_assign_company_membership','pr_assign_branch_to_membership')
  LOOP
    EXECUTE format('REVOKE EXECUTE ON PROCEDURE %s FROM erp_runtime',r.sig);
    EXECUTE format('GRANT EXECUTE ON PROCEDURE %s TO erp_admin_runtime',r.sig);
  END LOOP;
END $restrict$;
