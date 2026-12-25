-- Ejecutar como superusuario en una base desechable.
\set ON_ERROR_STOP on
BEGIN;
CREATE ROLE test_sql_platform LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS;
GRANT platform_runtime TO test_sql_platform;
INSERT INTO authn.principals(login_name,actor_user_id)
VALUES ('test_sql_platform','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
SET SESSION AUTHORIZATION test_sql_platform;
DO $test$ BEGIN
  IF authn.fn_actor_id() IS DISTINCT FROM 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'::uuid THEN
    RAISE EXCEPTION 'Identidad incorrecta';
  END IF;
  BEGIN
    PERFORM 1 FROM public.users;
    RAISE EXCEPTION 'Se permitió lectura directa';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM authn.fn_assert_actor('cccccccc-cccc-4ccc-8ccc-cccccccccccc');
    RAISE EXCEPTION 'Se aceptó actor ajeno';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM authn.fn_assert_permission('pr_create_tenant_invitation');
    RAISE EXCEPTION 'Se aceptó permiso ausente';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $test$;
RESET SESSION AUTHORIZATION;
ROLLBACK;
