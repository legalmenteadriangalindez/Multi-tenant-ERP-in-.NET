CREATE OR REPLACE PROCEDURE public.pr_assign_company_membership(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_tenant_membership_id UUID,
    IN p_valid_from TIMESTAMPTZ,
    IN p_membership_status VARCHAR(20),
    IN p_valid_until TIMESTAMPTZ,
    IN p_actor_user_id UUID,
    OUT p_company_membership_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_company_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_company_membership');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL OR p_tenant_membership_id IS NULL
       OR p_valid_from IS NULL
       OR (p_valid_until IS NOT NULL AND p_valid_until <= p_valid_from)
       OR NULLIF(btrim(p_membership_status), '') IS NULL THEN
        RAISE EXCEPTION 'Los datos de la membresía empresarial no son válidos'
            USING ERRCODE = '22023';
    END IF;

    SELECT status
      INTO v_company_status
      FROM public.companies
     WHERE tenant_id = p_tenant_id
       AND id = p_company_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La empresa no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_company_status) <> 'active' THEN
        RAISE EXCEPTION 'No se pueden asignar membresías a una empresa inactiva'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.company_memberships (
        tenant_id, company_id, tenant_membership_id,
        membership_status, valid_from, valid_until, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, p_tenant_membership_id,
        lower(btrim(p_membership_status)), p_valid_from, p_valid_until,
        p_actor_user_id
    )
    RETURNING id INTO p_company_membership_id;
END;
$procedure$;
