-- Valida existencia, seguridad, propiedad y ACL de los 18 procedimientos actuales.
DO $validation$
DECLARE
    v_expected TEXT[] := ARRAY[
        'sp_create_company', 'sp_create_branch', 'sp_create_cost_center',
        'sp_create_fiscal_period', 'sp_assign_company_membership',
        'sp_assign_branch_to_membership', 'sp_create_unit_of_measure',
        'sp_create_unit_conversion', 'sp_create_category', 'sp_create_brand',
        'sp_create_product', 'sp_create_product_variant',
        'sp_assign_product_category', 'sp_assign_product_barcode',
        'sp_create_business_partner', 'sp_assign_partner_role',
        'sp_create_customer_profile', 'sp_create_supplier_profile'
    ];
    v_missing TEXT[];
    v_invalid_security INTEGER;
    v_missing_runtime_grant INTEGER;
    v_public_execute INTEGER;
BEGIN
    SELECT array_agg(expected_name ORDER BY expected_name)
      INTO v_missing
      FROM unnest(v_expected) AS expected(expected_name)
     WHERE NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = expected.expected_name
     );

    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'Faltan procedimientos ERP_SHARED_DB: %', array_to_string(v_missing, ', ');
    END IF;

    SELECT COUNT(*)
      INTO v_invalid_security
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
      JOIN pg_catalog.pg_roles AS owner_role ON owner_role.oid = p.proowner
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(v_expected)
       AND (
           NOT p.prosecdef
           OR owner_role.rolname <> 'erp_routine_owner'
           OR NOT COALESCE(p.proconfig::TEXT LIKE '%search_path=pg_catalog, public, pg_temp%', FALSE)
       );

    IF v_invalid_security > 0 THEN
        RAISE EXCEPTION '% procedimientos no son SECURITY DEFINER, owner o search_path esperado', v_invalid_security;
    END IF;

    SELECT COUNT(*)
      INTO v_missing_runtime_grant
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(v_expected)
       AND NOT pg_catalog.has_function_privilege('erp_runtime', p.oid, 'EXECUTE');

    IF v_missing_runtime_grant > 0 THEN
        RAISE EXCEPTION 'erp_runtime no tiene EXECUTE sobre % procedimientos', v_missing_runtime_grant;
    END IF;

    SELECT COUNT(*)
      INTO v_public_execute
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
      CROSS JOIN LATERAL pg_catalog.aclexplode(
          COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
      ) AS acl
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(v_expected)
       AND acl.grantee = 0
       AND acl.privilege_type = 'EXECUTE';

    IF v_public_execute > 0 THEN
        RAISE EXCEPTION '% procedimientos siguen siendo ejecutables por PUBLIC', v_public_execute;
    END IF;

    IF pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'INSERT')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'UPDATE')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'DELETE') THEN
        RAISE EXCEPTION 'erp_runtime no debe tener DML directo sobre companies';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_catalog.pg_roles
        WHERE rolname = 'erp_routine_owner'
          AND NOT rolcanlogin AND NOT rolsuper AND NOT rolbypassrls
    ) THEN
        RAISE EXCEPTION 'erp_routine_owner no existe o tiene atributos inseguros';
    END IF;

    RAISE NOTICE 'ERP_SHARED_DB: % procedimientos validados correctamente.', cardinality(v_expected);
END;
$validation$;
