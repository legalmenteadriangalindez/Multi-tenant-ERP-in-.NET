-- session_user conserva la identidad autenticada incluso en SECURITY DEFINER.
CREATE FUNCTION authn.fn_actor_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$ SELECT actor_user_id FROM authn.principals WHERE login_name=session_user AND enabled $f$;
CREATE FUNCTION authn.fn_tenant_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$ SELECT tenant_id FROM authn.principals WHERE login_name=session_user AND enabled $f$;
CREATE FUNCTION authn.fn_assert_actor(p_actor uuid) RETURNS void
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$ BEGIN
  IF p_actor IS NULL OR p_actor IS DISTINCT FROM authn.fn_actor_id() THEN
    RAISE EXCEPTION 'Identidad de actor no autorizada' USING ERRCODE='42501';
  END IF;
END $f$;
CREATE FUNCTION authn.fn_assert_permission(p_code text) RETURNS void
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$ BEGIN
  IF NOT EXISTS (SELECT FROM authn.principals p JOIN authn.permissions a USING(login_name)
      WHERE p.login_name=session_user AND p.enabled AND a.permission_code=p_code) THEN
    RAISE EXCEPTION 'Operación no autorizada' USING ERRCODE='42501';
  END IF;
END $f$;
