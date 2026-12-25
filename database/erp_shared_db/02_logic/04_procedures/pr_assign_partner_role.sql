CREATE OR REPLACE PROCEDURE public.pr_assign_partner_role(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_role_code VARCHAR(20),
    IN p_valid_during DATERANGE,
    IN p_actor_user_id UUID,
    OUT p_partner_role_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_partner_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_partner_role');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_business_partner_id IS NULL
       OR NULLIF(btrim(p_role_code), '') IS NULL THEN
        RAISE EXCEPTION 'Tercero y código de rol son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    IF p_valid_during IS NOT NULL AND isempty(p_valid_during) THEN
        RAISE EXCEPTION 'El rango de vigencia del rol no puede estar vacío'
            USING ERRCODE = '22023';
    END IF;

    SELECT status
      INTO v_partner_status
      FROM public.business_partners
     WHERE tenant_id = p_tenant_id
       AND id = p_business_partner_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El tercero no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_partner_status) <> 'active' THEN
        RAISE EXCEPTION 'No se pueden asignar roles a un tercero inactivo'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.partner_roles (
        tenant_id, business_partner_id, role_code,
        valid_during, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_business_partner_id, upper(btrim(p_role_code)),
        p_valid_during, p_actor_user_id
    )
    RETURNING id INTO p_partner_role_id;
END;
$procedure$;
