DO $validation$
DECLARE
    v_oid OID;
    v_superuser BOOLEAN;
    v_bypass_rls BOOLEAN;
    v_login BOOLEAN;
    v_owned_tables BIGINT;
    v_routine_owner_oid OID;
    v_routine_owner_login BOOLEAN;
    v_routine_owner_superuser BOOLEAN;
    v_routine_owner_bypass BOOLEAN;
BEGIN
    SELECT oid, rolsuper, rolbypassrls, rolcanlogin
      INTO v_oid, v_superuser, v_bypass_rls, v_login
      FROM pg_catalog.pg_roles
     WHERE rolname = 'erp_runtime';

    IF v_oid IS NULL THEN
        RAISE EXCEPTION 'Falta el rol erp_runtime';
    END IF;
    IF v_superuser OR v_bypass_rls OR v_login THEN
        RAISE EXCEPTION 'erp_runtime debe ser NOLOGIN, NOSUPERUSER y NOBYPASSRLS';
    END IF;

    SELECT COUNT(*) INTO v_owned_tables
    FROM pg_catalog.pg_class
    WHERE relnamespace = 'public'::regnamespace
      AND relkind IN ('r', 'p')
      AND relowner = v_oid;

    IF v_owned_tables <> 0 THEN
        RAISE EXCEPTION 'erp_runtime no debe ser propietario de tablas (actual: %)', v_owned_tables;
    END IF;

    IF NOT pg_catalog.has_schema_privilege('erp_runtime', 'public', 'USAGE') THEN
        RAISE EXCEPTION 'erp_runtime carece de USAGE en public';
    END IF;
    IF pg_catalog.has_schema_privilege('erp_runtime', 'public', 'CREATE') THEN
        RAISE EXCEPTION 'erp_runtime no debe tener CREATE en public';
    END IF;

    IF NOT pg_catalog.has_database_privilege('erp_runtime', 'erp_shared_db', 'CONNECT') THEN
        RAISE EXCEPTION 'erp_runtime carece de CONNECT en erp_shared_db';
    END IF;
    IF NOT pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'SELECT') THEN
        RAISE EXCEPTION 'erp_runtime carece de SELECT en companies';
    END IF;
    IF pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'INSERT')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'UPDATE')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.companies', 'DELETE') THEN
        RAISE EXCEPTION 'erp_runtime no debe tener DML directo en companies';
    END IF;

    SELECT oid, rolcanlogin, rolsuper, rolbypassrls
      INTO v_routine_owner_oid, v_routine_owner_login, v_routine_owner_superuser, v_routine_owner_bypass
      FROM pg_catalog.pg_roles
     WHERE rolname = 'erp_routine_owner';

    IF v_routine_owner_oid IS NULL OR v_routine_owner_login OR v_routine_owner_superuser OR v_routine_owner_bypass THEN
        RAISE EXCEPTION 'erp_routine_owner debe ser NOLOGIN, NOSUPERUSER y NOBYPASSRLS';
    END IF;
    IF pg_catalog.has_schema_privilege('erp_routine_owner', 'public', 'CREATE') THEN
        RAISE EXCEPTION 'erp_routine_owner no debe conservar CREATE en public';
    END IF;
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_auth_members AS membership
        JOIN pg_catalog.pg_roles AS owner_role ON owner_role.oid = membership.roleid
        WHERE owner_role.rolname = 'erp_routine_owner'
    ) THEN
        RAISE EXCEPTION 'No se deben conceder membresías de erp_routine_owner a cuentas o roles LOGIN';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_class AS table_record
        JOIN pg_catalog.pg_namespace AS schema_record
          ON schema_record.oid = table_record.relnamespace
        WHERE schema_record.nspname = 'public'
          AND table_record.relkind IN ('r', 'p')
          AND (
              pg_catalog.has_table_privilege('erp_runtime', table_record.oid, 'INSERT')
              OR pg_catalog.has_table_privilege('erp_runtime', table_record.oid, 'UPDATE')
              OR pg_catalog.has_table_privilege('erp_runtime', table_record.oid, 'DELETE')
              OR pg_catalog.has_table_privilege('erp_runtime', table_record.oid, 'TRUNCATE')
          )
    ) THEN
        RAISE EXCEPTION 'erp_runtime tiene DML directo sobre al menos una tabla pública';
    END IF;

    SELECT COUNT(*)
      INTO v_owned_tables
      FROM pg_catalog.pg_class
     WHERE relnamespace = 'public'::regnamespace
       AND relkind IN ('r', 'p')
       AND relowner = v_routine_owner_oid;
    IF v_owned_tables <> 0 THEN
        RAISE EXCEPTION 'erp_routine_owner no debe ser propietario de tablas';
    END IF;

    IF pg_catalog.has_table_privilege('erp_runtime', 'public.customer_payments', 'INSERT')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.customer_payments', 'UPDATE')
       OR pg_catalog.has_table_privilege('erp_runtime', 'public.customer_payments', 'DELETE') THEN
        RAISE EXCEPTION 'erp_runtime no debe modificar directamente tablas de pagos';
    END IF;

    IF NOT pg_catalog.has_column_privilege(
           'erp_routine_owner', 'public.customer_payments', 'allocated_amount', 'UPDATE'
       ) OR pg_catalog.has_column_privilege(
           'erp_runtime', 'public.customer_payments', 'allocated_amount', 'UPDATE'
       ) THEN
        RAISE EXCEPTION 'Privilegios incorrectos sobre acumulados de pagos';
    END IF;
    IF NOT pg_catalog.has_function_privilege('erp_routine_owner', 'public.current_tenant_id()', 'EXECUTE') THEN
        RAISE EXCEPTION 'erp_routine_owner necesita EXECUTE en current_tenant_id para RLS';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        JOIN pg_catalog.pg_roles AS r ON r.oid = p.proowner
        WHERE n.nspname = 'public'
          AND p.proname = 'maintain_payment_allocation_totals'
          AND p.prosecdef
          AND r.rolname = 'erp_routine_owner'
    ) THEN
        RAISE EXCEPTION 'El trigger de acumulados no pertenece a erp_routine_owner';
    END IF;
    IF NOT pg_catalog.has_function_privilege('erp_runtime', 'public.current_tenant_id()', 'EXECUTE') THEN
        RAISE EXCEPTION 'erp_runtime carece de EXECUTE en current_tenant_id';
    END IF;
END;
$validation$;

-- Todas las tablas del modelo deben mantener RLS y FORCE RLS.
DO $rls_validation$
DECLARE
    v_total BIGINT;
    v_rls BIGINT;
    v_force BIGINT;
BEGIN
    SELECT COUNT(*), COUNT(*) FILTER (WHERE c.relrowsecurity),
           COUNT(*) FILTER (WHERE c.relforcerowsecurity)
      INTO v_total, v_rls, v_force
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = 'public' AND c.relkind = 'r';

    IF v_total <> 139 OR v_rls <> v_total OR v_force <> v_total THEN
        RAISE EXCEPTION 'RLS incompleto: total %, RLS %, FORCE RLS %', v_total, v_rls, v_force;
    END IF;
END;
$rls_validation$;
