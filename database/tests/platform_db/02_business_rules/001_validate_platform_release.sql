DO $validation$
DECLARE
    v_table_count BIGINT;
    v_fk_count BIGINT;
    v_runtime_exists BOOLEAN;
    v_runtime_login BOOLEAN;
    v_runtime_superuser BOOLEAN;
    v_runtime_bypass_rls BOOLEAN;
    v_missing_procedures TEXT[];
    v_worker_exists BOOLEAN;
    v_admin_exists BOOLEAN;
BEGIN
    SELECT COUNT(*) INTO v_table_count
    FROM pg_catalog.pg_class c
    JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relkind = 'r';

    SELECT COUNT(*) INTO v_fk_count
    FROM pg_catalog.pg_constraint
    WHERE connamespace = 'public'::regnamespace AND contype = 'f';

    IF v_table_count <> 63 THEN
        RAISE EXCEPTION 'PLATFORM_DB: se esperaban 63 tablas y se encontraron %', v_table_count;
    END IF;
    IF v_fk_count <> 94 THEN
        RAISE EXCEPTION 'PLATFORM_DB: se esperaban 94 FK y se encontraron %', v_fk_count;
    END IF;

    SELECT TRUE, rolcanlogin, rolsuper, rolbypassrls
      INTO v_runtime_exists, v_runtime_login, v_runtime_superuser, v_runtime_bypass_rls
      FROM pg_catalog.pg_roles
     WHERE rolname = 'platform_runtime';

    IF NOT COALESCE(v_runtime_exists, FALSE) THEN
        RAISE EXCEPTION 'Falta platform_runtime';
    END IF;
    IF v_runtime_login OR v_runtime_superuser OR v_runtime_bypass_rls THEN
        RAISE EXCEPTION 'platform_runtime debe ser NOLOGIN, NOSUPERUSER y NOBYPASSRLS';
    END IF;

    IF NOT pg_catalog.has_database_privilege('platform_runtime', 'platform_db', 'CONNECT') THEN
        RAISE EXCEPTION 'platform_runtime carece de CONNECT en platform_db';
    END IF;
    IF NOT pg_catalog.has_schema_privilege('platform_runtime', 'public', 'USAGE') THEN
        RAISE EXCEPTION 'platform_runtime carece de USAGE en public';
    END IF;
    IF pg_catalog.has_schema_privilege('platform_runtime', 'public', 'CREATE') THEN
        RAISE EXCEPTION 'platform_runtime no debe tener CREATE en public';
    END IF;
    IF NOT pg_catalog.has_table_privilege('platform_runtime', 'public.tenants', 'SELECT') THEN
        RAISE EXCEPTION 'platform_runtime carece de SELECT en tenants';
    END IF;
    IF pg_catalog.has_table_privilege('platform_runtime', 'public.tenants', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenants', 'UPDATE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_memberships', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_memberships', 'UPDATE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_role_assignments', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_role_assignments', 'DELETE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_invitations', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.tenant_invitations', 'UPDATE') THEN
        RAISE EXCEPTION 'platform_runtime conserva DML directo que debe ejecutarse por procedimientos auditados';
    END IF;

    SELECT array_agg(expected_name ORDER BY expected_name)
      INTO v_missing_procedures
      FROM unnest(ARRAY[
        'sp_register_tenant', 'sp_update_tenant_status',
        'sp_create_tenant_invitation', 'sp_revoke_tenant_invitation',
        'sp_expire_pending_tenant_invitations', 'sp_accept_tenant_invitation',
        'sp_assign_tenant_role', 'sp_revoke_tenant_role',
        'sp_revoke_tenant_membership'
      ]) AS expected(expected_name)
     WHERE NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc p
        JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = expected.expected_name
     );

    IF v_missing_procedures IS NOT NULL THEN
        RAISE EXCEPTION 'Faltan procedimientos: %', array_to_string(v_missing_procedures, ', ');
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_roles
        WHERE rolname = 'platform_routine_owner'
          AND rolcanlogin = FALSE
          AND rolsuper = FALSE
          AND rolbypassrls = FALSE
    ) THEN
        RAISE EXCEPTION 'Falta platform_routine_owner o tiene privilegios inseguros';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.role_permissions rp
        JOIN public.roles r ON r.id = rp.role_id AND r.scope = rp.role_scope
        WHERE r.scope = 'tenant' AND r.role_code = 'tenant_owner'
    ) THEN
        RAISE EXCEPTION 'tenant_owner no tiene permisos asignados';
    END IF;

    SELECT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'platform_worker')
      INTO v_worker_exists;
    SELECT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'platform_admin_runtime')
      INTO v_admin_exists;
    IF NOT v_worker_exists OR NOT v_admin_exists THEN
        RAISE EXCEPTION 'Falta platform_worker o platform_admin_runtime';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_roles
        WHERE rolname IN ('platform_admin_runtime', 'platform_worker', 'platform_routine_owner')
          AND (rolcanlogin OR rolsuper OR rolbypassrls)
    ) THEN
        RAISE EXCEPTION 'Los roles privilegiados de PLATFORM_DB deben ser NOLOGIN, NOSUPERUSER y NOBYPASSRLS';
    END IF;
    IF pg_catalog.has_schema_privilege('platform_routine_owner', 'public', 'CREATE') THEN
        RAISE EXCEPTION 'platform_routine_owner no debe conservar CREATE en public';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_auth_members AS membership
        JOIN pg_catalog.pg_roles AS owner_role ON owner_role.oid = membership.roleid
        WHERE owner_role.rolname = 'platform_routine_owner'
    ) THEN
        RAISE EXCEPTION 'No se deben conceder membresías de platform_routine_owner a otras cuentas o roles';
    END IF;
    IF pg_catalog.has_table_privilege('platform_runtime', 'public.audit_events', 'INSERT')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.audit_events', 'UPDATE')
       OR pg_catalog.has_table_privilege('platform_runtime', 'public.audit_events', 'DELETE') THEN
        RAISE EXCEPTION 'platform_runtime no debe modificar directamente audit_events';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_class AS table_record
        JOIN pg_catalog.pg_namespace AS schema_record
          ON schema_record.oid = table_record.relnamespace
        WHERE schema_record.nspname = 'public'
          AND table_record.relkind IN ('r', 'p')
          AND (
              pg_catalog.has_table_privilege('platform_runtime', table_record.oid, 'INSERT')
              OR pg_catalog.has_table_privilege('platform_runtime', table_record.oid, 'UPDATE')
              OR pg_catalog.has_table_privilege('platform_runtime', table_record.oid, 'DELETE')
              OR pg_catalog.has_table_privilege('platform_runtime', table_record.oid, 'TRUNCATE')
          )
    ) THEN
        RAISE EXCEPTION 'platform_runtime tiene DML directo sobre al menos una tabla pública';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_auth_members AS membership
        JOIN pg_catalog.pg_roles AS owner_role ON owner_role.oid = membership.roleid
        WHERE owner_role.rolname = 'platform_routine_owner'
    ) THEN
        RAISE EXCEPTION 'platform_routine_owner no debe tener miembros';
    END IF;
    IF NOT pg_catalog.has_function_privilege(
        'platform_worker',
        'public.sp_expire_pending_tenant_invitations(integer,integer)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_worker carece de EXECUTE en expiración de invitaciones';
    END IF;
    IF pg_catalog.has_function_privilege(
        'platform_runtime',
        'public.sp_expire_pending_tenant_invitations(integer,integer)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_runtime no debe ejecutar la rutina de mantenimiento';
    END IF;
    IF NOT pg_catalog.has_function_privilege(
        'platform_admin_runtime',
        'public.sp_update_tenant_status(uuid,character varying,uuid,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_admin_runtime carece de EXECUTE en cambio de estado';
    END IF;
    IF pg_catalog.has_function_privilege(
        'platform_runtime',
        'public.sp_update_tenant_status(uuid,character varying,uuid,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'platform_runtime no debe ejecutar cambio global de estado';
    END IF;
END;
$validation$;
