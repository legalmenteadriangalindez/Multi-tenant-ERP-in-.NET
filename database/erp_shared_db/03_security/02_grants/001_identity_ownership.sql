-- Propietario sin LOGIN para las funciones de verificación.
GRANT CREATE ON SCHEMA authn TO erp_scope_guard;
DO $own$
DECLARE r record;
BEGIN
  FOR r IN SELECT p.oid::regprocedure AS sig FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    WHERE n.nspname='authn' AND p.prokind='f'
  LOOP
    EXECUTE format('ALTER FUNCTION %s OWNER TO %I',r.sig,'erp_scope_guard');
    EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC',r.sig);
    EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO erp_runtime, erp_routine_owner, erp_admin_runtime',r.sig);
  END LOOP;
END $own$;
REVOKE CREATE ON SCHEMA authn FROM erp_scope_guard;
GRANT USAGE ON SCHEMA public TO erp_scope_guard;
GRANT SELECT ON public.companies,public.branches,public.company_memberships,public.branch_assignments,
  public.warehouses,public.warehouse_assignments TO erp_scope_guard;
