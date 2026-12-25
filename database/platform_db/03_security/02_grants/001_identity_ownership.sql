-- Propietario sin LOGIN para las funciones de verificación.
GRANT CREATE ON SCHEMA authn TO platform_scope_guard;
DO $own$
DECLARE r record;
BEGIN
  FOR r IN SELECT p.oid::regprocedure AS sig FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    WHERE n.nspname='authn' AND p.prokind='f'
  LOOP
    EXECUTE format('ALTER FUNCTION %s OWNER TO %I',r.sig,'platform_scope_guard');
    EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC',r.sig);
    EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO platform_runtime, platform_routine_owner, platform_admin_runtime, platform_worker',r.sig);
  END LOOP;
END $own$;
REVOKE CREATE ON SCHEMA authn FROM platform_scope_guard;
