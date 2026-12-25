-- Bootstrap de roles. Los roles existentes se comprueban sin modificarlos.
DO $roles$ DECLARE
  names text[]:=ARRAY['database_migrator','platform_db_owner','erp_shared_db_owner',
    'platform_runtime','platform_admin_runtime','platform_worker','platform_routine_owner',
    'platform_scope_guard','erp_runtime','erp_admin_runtime','erp_routine_owner','erp_scope_guard'];
  n text; existing integer;
BEGIN
  SELECT count(*) INTO existing FROM pg_roles WHERE rolname=ANY(names);
  IF existing NOT IN (0,cardinality(names)) THEN
    RAISE EXCEPTION 'Hay roles del paquete ya existentes de forma parcial. Revise el clúster.' USING ERRCODE='55000';
  END IF;
  IF existing=0 THEN
    FOREACH n IN ARRAY names LOOP
      EXECUTE format('CREATE ROLE %I NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS %s',
        n,CASE WHEN n IN ('database_migrator','platform_routine_owner','platform_scope_guard','erp_routine_owner','erp_scope_guard') THEN 'NOINHERIT' ELSE 'INHERIT' END);
    END LOOP;
    GRANT platform_runtime TO platform_admin_runtime;
    GRANT erp_runtime TO erp_admin_runtime;
    GRANT platform_db_owner,erp_shared_db_owner TO database_migrator;
    GRANT platform_routine_owner,platform_scope_guard TO platform_db_owner;
    GRANT erp_routine_owner,erp_scope_guard TO erp_shared_db_owner;
  ELSE
    IF EXISTS (SELECT FROM pg_roles WHERE rolname=ANY(names)
      AND (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)) THEN
      RAISE EXCEPTION 'Un rol existente tiene atributos privilegiados' USING ERRCODE='55000';
    END IF;
    IF NOT pg_has_role('platform_admin_runtime','platform_runtime','MEMBER')
       OR NOT pg_has_role('erp_admin_runtime','erp_runtime','MEMBER')
       OR NOT pg_has_role('platform_db_owner','platform_routine_owner','MEMBER')
       OR NOT pg_has_role('erp_shared_db_owner','erp_routine_owner','MEMBER')
       OR NOT pg_has_role('platform_db_owner','platform_scope_guard','MEMBER')
       OR NOT pg_has_role('erp_shared_db_owner','erp_scope_guard','MEMBER')
       OR NOT pg_has_role('database_migrator','platform_db_owner','MEMBER')
       OR NOT pg_has_role('database_migrator','erp_shared_db_owner','MEMBER') THEN
      RAISE EXCEPTION 'Las membresías de roles existentes requieren revisión' USING ERRCODE='55000';
    END IF;
  END IF;
  IF pg_has_role('platform_runtime','platform_routine_owner','MEMBER')
     OR pg_has_role('platform_runtime','platform_admin_runtime','MEMBER')
     OR pg_has_role('platform_runtime','platform_scope_guard','MEMBER')
     OR pg_has_role('erp_runtime','erp_routine_owner','MEMBER')
     OR pg_has_role('erp_runtime','erp_admin_runtime','MEMBER')
     OR pg_has_role('erp_runtime','erp_scope_guard','MEMBER') THEN
    RAISE EXCEPTION 'Un rol runtime hereda privilegios administrativos' USING ERRCODE='55000';
  END IF;
END $roles$;
