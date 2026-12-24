-- Crea el rol grupal sin login usado por los GRANT del paquete.
-- La cuenta LOGIN de la aplicación se crea por separado y recibe membresía en este rol.
DO $role$
DECLARE
    v_role pg_catalog.pg_roles%ROWTYPE;
BEGIN
    SELECT * INTO v_role
    FROM pg_catalog.pg_roles
    WHERE rolname = 'erp_runtime';

    IF NOT FOUND THEN
        EXECUTE 'CREATE ROLE erp_runtime NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS';
    ELSIF v_role.rolcanlogin OR v_role.rolsuper OR v_role.rolcreatedb
       OR v_role.rolcreaterole OR v_role.rolreplication OR v_role.rolbypassrls THEN
        RAISE EXCEPTION 'El rol erp_runtime existe con privilegios incompatibles. Revíselo manualmente antes de continuar.';
    END IF;
END;
$role$;
