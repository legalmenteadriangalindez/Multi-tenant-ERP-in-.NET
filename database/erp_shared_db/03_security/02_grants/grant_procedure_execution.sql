-- ============================================================================
-- ERP_SHARED_DB | Permisos de ejecución de procedimientos
-- Ejecutar después de 05_runtime_role_template.sql.
-- El rol erp_runtime debe existir y ser NOLOGIN / NOBYPASSRLS.
-- ============================================================================

BEGIN;
SET LOCAL search_path = pg_catalog, public;

DO $permissions$
DECLARE
    v_routine RECORD;
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_roles
        WHERE rolname = 'erp_runtime'
    ) THEN
        RAISE EXCEPTION 'No existe el rol erp_runtime. Ejecute primero 05_runtime_role_template.sql.';
    END IF;

    FOR v_routine IN
        SELECT p.oid::regprocedure AS routine_signature
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n
          ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = ANY (ARRAY[
              'sp_create_company',
              'sp_create_branch',
              'sp_create_cost_center',
              'sp_create_fiscal_period',
              'sp_assign_company_membership',
              'sp_assign_branch_to_membership',
              'sp_create_unit_of_measure',
              'sp_create_unit_conversion',
              'sp_create_category',
              'sp_create_brand',
              'sp_create_product',
              'sp_create_product_variant',
              'sp_assign_product_category',
              'sp_assign_product_barcode',
              'sp_create_business_partner',
              'sp_assign_partner_role',
              'sp_create_customer_profile',
              'sp_create_supplier_profile'
          ])
    LOOP
        EXECUTE format(
            'REVOKE ALL ON PROCEDURE %s FROM PUBLIC',
            v_routine.routine_signature
        );

        EXECUTE format(
            'GRANT EXECUTE ON PROCEDURE %s TO erp_runtime',
            v_routine.routine_signature
        );
    END LOOP;
END;
$permissions$;

REVOKE ALL ON FUNCTION public.assert_tenant_context(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.assert_tenant_context(UUID) TO erp_runtime;

COMMIT;
