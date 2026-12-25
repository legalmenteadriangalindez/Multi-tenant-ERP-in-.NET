DO $validation$
DECLARE
    v_expected TEXT[] := ARRAY[
      'fn_read_company_by_id','fn_list_companies','fn_search_companies',
      'fn_read_branch_by_id','fn_list_branches','fn_search_branches',
      'fn_read_product_by_id','fn_list_products','fn_search_products',
      'fn_read_category_by_id','fn_list_categories','fn_search_categories',
      'fn_read_brand_by_id','fn_list_brands','fn_search_brands',
      'fn_read_unit_of_measure_by_id','fn_list_units_of_measure','fn_search_units_of_measure',
      'fn_read_business_partner_by_id','fn_list_business_partners','fn_search_business_partners'
    ];
    v_missing TEXT[];
    v_public_count INTEGER;
    v_ungranted_count INTEGER;
    v_unsafe_functions INTEGER;
BEGIN
    SELECT array_agg(expected_name ORDER BY expected_name)
      INTO v_missing
      FROM unnest(v_expected) expected(expected_name)
     WHERE NOT EXISTS (
       SELECT 1 FROM pg_catalog.pg_proc p
       JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
       WHERE n.nspname = 'public' AND p.prokind = 'f'
         AND p.proname = expected.expected_name
     );

    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'Faltan funciones de consulta: %', array_to_string(v_missing, ', ');
    END IF;

    SELECT COUNT(*) INTO v_public_count
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    CROSS JOIN LATERAL pg_catalog.aclexplode(
      COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
    ) acl
    WHERE n.nspname = 'public' AND p.proname = ANY(v_expected)
      AND acl.grantee = 0 AND acl.privilege_type = 'EXECUTE';

    IF v_public_count > 0 THEN
        RAISE EXCEPTION '% funciones de consulta siguen siendo ejecutables por PUBLIC', v_public_count;
    END IF;

    SELECT COUNT(*) INTO v_ungranted_count
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.proname = ANY(v_expected)
      AND NOT pg_catalog.has_function_privilege('erp_runtime', p.oid, 'EXECUTE');

    IF v_ungranted_count > 0 THEN
        RAISE EXCEPTION '% funciones de consulta no son ejecutables por erp_runtime', v_ungranted_count;
    END IF;

    SELECT COUNT(*)
      INTO v_unsafe_functions
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.prokind = 'f'
       AND p.proname = ANY(v_expected)
       AND (
           p.prosecdef
           OR NOT COALESCE(
               p.proconfig @> ARRAY['search_path=pg_catalog, public, pg_temp']::TEXT[],
               FALSE
           )
       );

    IF v_unsafe_functions > 0 THEN
        RAISE EXCEPTION '% funciones de consulta deben ser SECURITY INVOKER con search_path fijo',
            v_unsafe_functions;
    END IF;
END;
$validation$;
