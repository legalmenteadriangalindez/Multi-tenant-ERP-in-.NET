-- Roles grupales globales del paquete. Ejecutar como administrador PostgreSQL.
-- Las cuentas LOGIN y secretos se crean fuera del repositorio.
DO $roles$
DECLARE
    v_role RECORD;
    v_exists BOOLEAN;
BEGIN
    FOR v_role IN
        SELECT role_name, role_options
        FROM (VALUES
            ('database_migrator', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS NOINHERIT'),
            ('platform_db_owner', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('erp_shared_db_owner', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('platform_runtime', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('platform_admin_runtime', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('platform_worker', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('platform_routine_owner', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS NOINHERIT'),
            ('erp_runtime', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS INHERIT'),
            ('erp_routine_owner', 'NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS NOINHERIT')
        ) AS roles(role_name, role_options)
    LOOP
        SELECT EXISTS (
            SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = v_role.role_name
        ) INTO v_exists;
        IF v_exists THEN
            EXECUTE format('ALTER ROLE %I %s', v_role.role_name, v_role.role_options);
        ELSE
            EXECUTE format('CREATE ROLE %I %s', v_role.role_name, v_role.role_options);
        END IF;
    END LOOP;
END;
$roles$;

-- Herencia restringida para el administrador de tenants.
GRANT platform_runtime TO platform_admin_runtime;

-- El migrador controlado puede asumir ownership solo durante instalaciones.
GRANT platform_db_owner TO database_migrator;
GRANT erp_shared_db_owner TO database_migrator;
GRANT platform_routine_owner TO platform_db_owner;
GRANT erp_routine_owner TO erp_shared_db_owner;

COMMENT ON ROLE database_migrator IS
    'Rol grupal NOLOGIN para migraciones controladas; las cuentas LOGIN se gestionan fuera del paquete.';
COMMENT ON ROLE platform_db_owner IS
    'Propietario NOLOGIN de PLATFORM_DB y sus objetos.';
COMMENT ON ROLE erp_shared_db_owner IS
    'Propietario NOLOGIN de ERP_SHARED_DB y sus objetos.';
