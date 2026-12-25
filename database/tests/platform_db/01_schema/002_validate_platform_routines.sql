-- Valida las nueve rutinas de tenant y que su EXECUTE no sea público.
DO $validation$
DECLARE
    expected_names TEXT[] := ARRAY[
        'sp_register_tenant', 'sp_update_tenant_status',
        'sp_create_tenant_invitation', 'sp_revoke_tenant_invitation',
        'sp_expire_pending_tenant_invitations', 'sp_accept_tenant_invitation',
        'sp_assign_tenant_role', 'sp_revoke_tenant_role',
        'sp_revoke_tenant_membership'
    ];
    actual_count INTEGER;
    public_execute_count INTEGER;
    runtime_execute_missing INTEGER;
    invalid_definer_count INTEGER;
    invalid_search_path_count INTEGER;
    missing_names TEXT[];
BEGIN
    SELECT array_agg(expected_name ORDER BY expected_name)
      INTO missing_names
      FROM unnest(expected_names) expected(expected_name)
     WHERE NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc p
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = expected.expected_name
     );

    IF missing_names IS NOT NULL THEN
        RAISE EXCEPTION 'Faltan procedimientos PLATFORM_DB: %', array_to_string(missing_names, ', ');
    END IF;

    SELECT COUNT(*) INTO actual_count
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.prokind = 'p'
      AND p.proname = ANY(expected_names);

    IF actual_count <> cardinality(expected_names) THEN
        RAISE EXCEPTION 'Se esperaban % procedimientos, se encontraron %', cardinality(expected_names), actual_count;
    END IF;

    SELECT COUNT(*) INTO public_execute_count
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    CROSS JOIN LATERAL pg_catalog.aclexplode(
        COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
    ) acl
    WHERE n.nspname = 'public'
      AND p.prokind = 'p'
      AND p.proname = ANY(expected_names)
      AND acl.grantee = 0
      AND acl.privilege_type = 'EXECUTE';

    IF public_execute_count <> 0 THEN
        RAISE EXCEPTION 'Hay % procedimientos ejecutables por PUBLIC', public_execute_count;
    END IF;

    SELECT COUNT(*)
      INTO runtime_execute_missing
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(ARRAY[
           'sp_register_tenant',
           'sp_accept_tenant_invitation',
           'sp_create_tenant_invitation',
           'sp_revoke_tenant_invitation',
           'sp_assign_tenant_role',
           'sp_revoke_tenant_role',
           'sp_revoke_tenant_membership'
       ])
       AND NOT pg_catalog.has_function_privilege('platform_runtime', p.oid, 'EXECUTE');

    IF runtime_execute_missing <> 0 THEN
        RAISE EXCEPTION 'platform_runtime no tiene EXECUTE sobre % procedimientos', runtime_execute_missing;
    END IF;

    IF NOT pg_catalog.has_function_privilege(
        'platform_admin_runtime',
        'public.sp_update_tenant_status(uuid,character varying,uuid,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_admin_runtime no tiene EXECUTE sobre sp_update_tenant_status';
    END IF;

    IF pg_catalog.has_function_privilege(
        'platform_runtime',
        'public.sp_update_tenant_status(uuid,character varying,uuid,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_runtime no debe ejecutar sp_update_tenant_status';
    END IF;

    IF NOT pg_catalog.has_function_privilege(
        'platform_worker',
        'public.sp_expire_pending_tenant_invitations(integer,integer)',
        'EXECUTE'
    ) OR pg_catalog.has_function_privilege(
        'platform_runtime',
        'public.sp_expire_pending_tenant_invitations(integer,integer)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'Privilegios incorrectos sobre sp_expire_pending_tenant_invitations';
    END IF;

    SELECT COUNT(*)
      INTO invalid_definer_count
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
      JOIN pg_catalog.pg_roles AS owner_role ON owner_role.oid = p.proowner
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(ARRAY[
           'sp_accept_tenant_invitation',
           'sp_register_tenant',
           'sp_update_tenant_status',
           'sp_create_tenant_invitation',
           'sp_revoke_tenant_invitation',
           'sp_assign_tenant_role',
           'sp_revoke_tenant_role',
           'sp_revoke_tenant_membership'
       ])
       AND (NOT p.prosecdef OR owner_role.rolname <> 'platform_routine_owner');

    IF invalid_definer_count <> 0 THEN
        RAISE EXCEPTION '% procedimientos privilegiados tienen propietario o modo de seguridad incorrecto',
            invalid_definer_count;
    END IF;

    SELECT COUNT(*)
      INTO invalid_search_path_count
      FROM pg_catalog.pg_proc AS p
      JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
     WHERE n.nspname = 'public'
       AND p.prokind = 'p'
       AND p.proname = ANY(expected_names)
       AND NOT COALESCE(
           p.proconfig @> ARRAY['search_path=pg_catalog, public, pg_temp']::TEXT[],
           FALSE
       );

    IF invalid_search_path_count <> 0 THEN
        RAISE EXCEPTION '% procedimientos no tienen search_path seguro', invalid_search_path_count;
    END IF;

    IF pg_catalog.has_table_privilege('platform_runtime', 'public.tenants', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenants', 'UPDATE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_memberships', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_memberships', 'UPDATE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_role_assignments', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_role_assignments', 'DELETE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_invitations', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_invitations', 'UPDATE') THEN
        RAISE EXCEPTION 'platform_runtime conserva DML directo sobre tablas controladas por procedimientos';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_roles
        WHERE rolname = 'platform_runtime'
    ) THEN
        RAISE EXCEPTION 'No existe platform_runtime';
    END IF;

    IF pg_catalog.pg_has_role('platform_runtime', 'platform_admin_runtime', 'MEMBER')
       OR pg_catalog.pg_has_role('platform_runtime', 'platform_worker', 'MEMBER')
       OR pg_catalog.pg_has_role('platform_runtime', 'platform_routine_owner', 'MEMBER') THEN
        RAISE EXCEPTION 'platform_runtime no debe heredar privilegios administrativos, de worker o routine owner';
    END IF;

    IF NOT pg_catalog.pg_has_role('platform_admin_runtime', 'platform_runtime', 'MEMBER') THEN
        RAISE EXCEPTION 'platform_admin_runtime debe heredar platform_runtime';
    END IF;
END;
$validation$;

-- La matriz tenant_owner debe tener al menos los 20 permisos de línea base.
DO $rbac_validation$
DECLARE
    permission_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO permission_count
    FROM public.role_permissions rp
    JOIN public.roles r ON r.id = rp.role_id AND r.scope = rp.role_scope
    JOIN public.permissions p ON p.id = rp.permission_id AND p.scope = rp.permission_scope
    WHERE r.scope = 'tenant' AND r.role_code = 'tenant_owner'
      AND p.scope = 'tenant'
      AND p.permission_code LIKE 'tenant.%';

    IF permission_count < 20 THEN
        RAISE EXCEPTION 'tenant_owner tiene % permisos tenant; se esperaban al menos 20', permission_count;
    END IF;
END;
$rbac_validation$;
