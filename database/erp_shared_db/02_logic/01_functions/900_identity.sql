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
CREATE FUNCTION authn.fn_scope(p_tenant uuid, p_company bigint, p_branch bigint)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$
DECLARE v_membership uuid; v_company bigint;
BEGIN
  SELECT tenant_membership_id INTO v_membership FROM authn.principals
    WHERE login_name=session_user AND enabled AND tenant_id=p_tenant;
  IF NOT FOUND THEN RETURN false; END IF;
  v_company := p_company;
  IF p_branch IS NOT NULL THEN
    SELECT company_id INTO v_company FROM public.branches
      WHERE tenant_id=p_tenant AND id=p_branch AND status='active';
    IF NOT FOUND OR (p_company IS NOT NULL AND v_company<>p_company) THEN RETURN false; END IF;
  END IF;
  IF v_company IS NULL THEN RETURN true; END IF;
  IF pg_catalog.pg_has_role(session_user,'erp_admin_runtime','MEMBER') THEN RETURN true; END IF;
  RETURN EXISTS (
    SELECT FROM public.company_memberships m
    JOIN public.companies c ON c.tenant_id=m.tenant_id AND c.id=m.company_id
    WHERE m.tenant_id=p_tenant AND m.company_id=v_company
      AND m.tenant_membership_id=v_membership AND m.membership_status='active'
      AND c.status='active' AND m.valid_from<=statement_timestamp()
      AND (m.valid_until IS NULL OR m.valid_until>statement_timestamp())
      AND (p_branch IS NULL OR EXISTS (
        SELECT FROM public.branch_assignments b
        WHERE b.tenant_id=p_tenant AND b.company_id=v_company
          AND b.company_membership_id=m.id AND b.branch_id=p_branch
          AND b.assignment_status='active' AND b.valid_from<=statement_timestamp()
          AND (b.valid_until IS NULL OR b.valid_until>statement_timestamp())
      ))
  );
END $f$;
CREATE FUNCTION authn.fn_warehouse_scope(p_tenant uuid,p_company bigint,p_warehouse bigint)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog
AS $f$ DECLARE v_branch bigint; v_membership uuid;
BEGIN
  SELECT branch_id INTO v_branch FROM public.warehouses
    WHERE tenant_id=p_tenant AND company_id=p_company AND id=p_warehouse AND status='active';
  IF NOT FOUND OR NOT authn.fn_scope(p_tenant,p_company,v_branch) THEN RETURN false; END IF;
  IF pg_catalog.pg_has_role(session_user,'erp_admin_runtime','MEMBER') THEN RETURN true; END IF;
  SELECT tenant_membership_id INTO v_membership FROM authn.principals
    WHERE login_name=session_user AND enabled AND tenant_id=p_tenant;
  RETURN EXISTS (
    SELECT FROM public.warehouse_assignments a JOIN public.company_memberships m
      ON m.tenant_id=a.tenant_id AND m.id=a.company_membership_id AND m.company_id=a.company_id
    WHERE a.tenant_id=p_tenant AND a.company_id=p_company AND a.warehouse_id=p_warehouse
      AND m.tenant_membership_id=v_membership AND a.assignment_status='active'
      AND a.valid_from<=statement_timestamp() AND (a.valid_until IS NULL OR a.valid_until>statement_timestamp())
  );
END $f$;
CREATE OR REPLACE FUNCTION public.current_tenant_id() RETURNS uuid
LANGUAGE sql STABLE SET search_path=pg_catalog AS $f$ SELECT authn.fn_tenant_id() $f$;
CREATE OR REPLACE FUNCTION public.assert_tenant_context(p_tenant_id uuid) RETURNS void
LANGUAGE plpgsql STABLE SET search_path=pg_catalog AS $f$ BEGIN
  IF p_tenant_id IS NULL OR p_tenant_id IS DISTINCT FROM authn.fn_tenant_id() THEN
    RAISE EXCEPTION 'Tenant no autorizado' USING ERRCODE='42501';
  END IF;
END $f$;
CREATE OR REPLACE FUNCTION public.assert_company_scope(p_tenant_id uuid,p_company_id bigint) RETURNS void
LANGUAGE plpgsql STABLE SET search_path=pg_catalog AS $f$ BEGIN
  IF NOT authn.fn_scope(p_tenant_id,p_company_id,NULL) THEN
    RAISE EXCEPTION 'Empresa no autorizada' USING ERRCODE='42501';
  END IF;
END $f$;
