CREATE OR REPLACE PROCEDURE public.pr_create_supplier_profile(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_supplier_status VARCHAR(20),
    IN p_default_currency_code CHAR(3),
    IN p_default_lead_time_days INTEGER,
    IN p_supplier_rating NUMERIC(5, 2),
    IN p_actor_user_id UUID,
    OUT p_supplier_profile_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_partner_status VARCHAR(20);
    v_currency_code TEXT;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_supplier_profile');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_business_partner_id IS NULL
       OR NULLIF(btrim(p_supplier_status), '') IS NULL
       OR (p_default_lead_time_days IS NOT NULL AND p_default_lead_time_days < 0) THEN
        RAISE EXCEPTION 'Los datos del perfil de proveedor no son válidos'
            USING ERRCODE = '22023';
    END IF;

    v_currency_code := NULLIF(upper(btrim(p_default_currency_code)), '');

    IF v_currency_code IS NOT NULL AND v_currency_code !~ '^[A-Z]{3}$' THEN
        RAISE EXCEPTION 'default_currency_code debe contener tres letras'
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
        RAISE EXCEPTION 'El tercero debe estar activo para crear un perfil de proveedor'
            USING ERRCODE = '23514';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.partner_roles
        WHERE tenant_id = p_tenant_id
          AND business_partner_id = p_business_partner_id
          AND role_code = 'SUPPLIER'
          AND (valid_during IS NULL OR valid_during @> CURRENT_DATE)
    ) THEN
        RAISE EXCEPTION 'El tercero debe tener el rol SUPPLIER vigente'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.supplier_profiles (
        tenant_id, business_partner_id, default_currency_code,
        default_lead_time_days, supplier_rating, supplier_status,
        created_by_user_id
    )
    VALUES (
        p_tenant_id, p_business_partner_id, v_currency_code,
        p_default_lead_time_days, p_supplier_rating,
        lower(btrim(p_supplier_status)), p_actor_user_id
    )
    RETURNING id INTO p_supplier_profile_id;
END;
$procedure$;
