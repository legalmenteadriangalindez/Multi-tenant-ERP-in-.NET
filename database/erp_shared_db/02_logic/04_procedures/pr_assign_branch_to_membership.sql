CREATE OR REPLACE PROCEDURE public.pr_assign_branch_to_membership(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_company_membership_id BIGINT,
    IN p_branch_id BIGINT,
    IN p_valid_from TIMESTAMPTZ,
    IN p_assignment_status VARCHAR(20),
    IN p_valid_until TIMESTAMPTZ,
    IN p_actor_user_id UUID,
    OUT p_branch_assignment_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_membership_status VARCHAR(20);
    v_membership_valid_from TIMESTAMPTZ;
    v_membership_valid_until TIMESTAMPTZ;
    v_branch_status VARCHAR(20);
    v_assignment_range TSTZRANGE;
    v_membership_range TSTZRANGE;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_branch_to_membership');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL OR p_company_membership_id IS NULL
       OR p_branch_id IS NULL OR p_valid_from IS NULL
       OR (p_valid_until IS NOT NULL AND p_valid_until <= p_valid_from)
       OR NULLIF(btrim(p_assignment_status), '') IS NULL THEN
        RAISE EXCEPTION 'Los datos de la asignación de sucursal no son válidos'
            USING ERRCODE = '22023';
    END IF;

    SELECT membership_status, valid_from, valid_until
      INTO v_membership_status, v_membership_valid_from, v_membership_valid_until
      FROM public.company_memberships
     WHERE tenant_id = p_tenant_id
       AND id = p_company_membership_id
       AND company_id = p_company_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía no pertenece a la empresa y tenant indicados'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_membership_status) <> 'active' THEN
        RAISE EXCEPTION 'La membresía empresarial no está activa'
            USING ERRCODE = '23514';
    END IF;

    SELECT status
      INTO v_branch_status
      FROM public.branches
     WHERE tenant_id = p_tenant_id
       AND id = p_branch_id
       AND company_id = p_company_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La sucursal no pertenece a la empresa y tenant indicados'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_branch_status) <> 'active' THEN
        RAISE EXCEPTION 'La sucursal no está activa'
            USING ERRCODE = '23514';
    END IF;

    v_assignment_range := tstzrange(p_valid_from, p_valid_until, '[)');
    v_membership_range := tstzrange(
        v_membership_valid_from,
        v_membership_valid_until,
        '[)'
    );

    IF NOT (v_assignment_range <@ v_membership_range) THEN
        RAISE EXCEPTION 'La vigencia de la sucursal debe estar contenida en la membresía empresarial'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.branch_assignments (
        tenant_id, company_id, company_membership_id, branch_id,
        valid_from, valid_until, assignment_status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, p_company_membership_id, p_branch_id,
        p_valid_from, p_valid_until, lower(btrim(p_assignment_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_branch_assignment_id;
END;
$procedure$;
