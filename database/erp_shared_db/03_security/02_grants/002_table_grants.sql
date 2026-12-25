-- Los roles se crean en 00_cluster/01_roles.sql; aquí se comprueba el preflight.
DO $role_preflight$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'erp_runtime' AND NOT rolsuper AND NOT rolcreatedb AND NOT rolcreaterole AND NOT rolbypassrls AND NOT rolcanlogin)
       OR NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'erp_routine_owner' AND NOT rolsuper AND NOT rolcreatedb AND NOT rolcreaterole AND NOT rolbypassrls AND NOT rolcanlogin) THEN
        RAISE EXCEPTION 'Faltan roles grupales seguros de ERP_SHARED_DB. Ejecute 00_cluster/01_roles.sql.'
            USING ERRCODE = '55000';
    END IF;
END;
$role_preflight$;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM erp_runtime, erp_routine_owner;

REVOKE CONNECT, TEMPORARY ON DATABASE erp_shared_db FROM PUBLIC;
GRANT CONNECT ON DATABASE erp_shared_db TO erp_runtime;
GRANT USAGE ON SCHEMA public TO erp_runtime, erp_routine_owner;

-- El runtime solo consulta tablas. Las escrituras se ejecutan mediante
-- procedimientos SECURITY DEFINER propiedad de erp_routine_owner.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM erp_runtime;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO erp_runtime;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM erp_runtime;

-- El propietario de rutinas tampoco es propietario de las tablas ni BYPASSRLS.
-- SELECT en el modelo para aplicar validaciones de referencias y reglas.
GRANT SELECT ON ALL TABLES IN SCHEMA public TO erp_routine_owner;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO erp_routine_owner;

-- INSERT solo en las entidades cubiertas por los 18 procedimientos actuales.
GRANT INSERT ON
    public.companies,
    public.branches,
    public.cost_centers,
    public.fiscal_periods,
    public.company_memberships,
    public.branch_assignments,
    public.units_of_measure,
    public.unit_conversions,
    public.categories,
    public.brands,
    public.products,
    public.product_variants,
    public.product_categories,
    public.product_barcodes,
    public.business_partners,
    public.partner_roles,
    public.customer_profiles,
    public.supplier_profiles
TO erp_routine_owner;

-- SELECT ... FOR KEY SHARE requiere UPDATE en al menos una columna de cada
-- relación bloqueada. Se concede solo UPDATE(updated_at), no actualización de negocio.
GRANT UPDATE (updated_at) ON
    public.companies,
    public.branches,
    public.company_memberships,
    public.business_partners,
    public.price_lists,
    public.categories,
    public.units_of_measure,
    public.brands,
    public.products
TO erp_routine_owner;

-- El trigger de asignaciones actualiza únicamente acumulados protegidos.
GRANT UPDATE (allocated_amount) ON
    public.customer_payments,
    public.receivables,
    public.receivable_installments,
    public.supplier_payments,
    public.payables,
    public.payable_installments
TO erp_routine_owner;

-- La función de contexto se utiliza en las políticas RLS y en las rutinas.
GRANT EXECUTE ON FUNCTION public.current_tenant_id() TO erp_runtime, erp_routine_owner;
GRANT EXECUTE ON FUNCTION public.assert_tenant_context(UUID) TO erp_runtime, erp_routine_owner;
GRANT EXECUTE ON FUNCTION public.assert_company_scope(UUID, BIGINT) TO erp_runtime, erp_routine_owner;

-- No se conceden privilegios DML directos al runtime. No utilizar erp_runtime
-- como propietario de tablas, superusuario ni miembro de erp_routine_owner.

-- Default privileges para futuras tablas creadas por el mismo migrador.
-- Si se usan varios roles migradores, repetir FOR ROLE para cada uno.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO erp_runtime;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT ON TABLES TO erp_routine_owner;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT USAGE, SELECT ON SEQUENCES TO erp_routine_owner;
ALTER DEFAULT PRIVILEGES
    REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- Crear una cuenta LOGIN por un canal seguro y asociarla:
-- CREATE ROLE erp_app_login LOGIN;
-- GRANT erp_runtime TO erp_app_login;
-- No asignar erp_routine_owner a ninguna cuenta LOGIN.

