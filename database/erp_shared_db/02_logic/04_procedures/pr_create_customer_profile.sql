CREATE OR REPLACE PROCEDURE public.pr_create_customer_profile(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_customer_status VARCHAR(20),
    IN p_credit_limit NUMERIC(20, 6),
    IN p_credit_currency_code CHAR(3),
    IN p_credit_days SMALLINT,
    IN p_default_price_list_id BIGINT,
    IN p_actor_user_id UUID,
    OUT p_customer_profile_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_partner_company_id BIGINT;
    v_partner_status VARCHAR(20);
    v_price_list_company_id BIGINT;
    v_price_list_status VARCHAR(20);
    v_currency_code TEXT;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_customer_profile');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_business_partner_id IS NULL
       OR NULLIF(btrim(p_customer_status), '') IS NULL
       OR (p_credit_limit IS NOT NULL AND p_credit_limit < 0)
       OR (p_credit_days IS NOT NULL AND p_credit_days < 0) THEN
        RAISE EXCEPTION 'Los datos del perfil de cliente no son válidos'
            USING ERRCODE = '22023';
    END IF;

    v_currency_code := NULLIF(upper(btrim(p_credit_currency_code)), '');

    IF p_credit_limit IS NOT NULL AND v_currency_code IS NULL THEN
        RAISE EXCEPTION 'credit_currency_code es obligatorio cuando se define credit_limit'
            USING ERRCODE = '22023';
    END IF;

    IF v_currency_code IS NOT NULL AND v_currency_code !~ '^[A-Z]{3}$' THEN
        RAISE EXCEPTION 'credit_currency_code debe contener tres letras'
            USING ERRCODE = '22023';
    END IF;

    SELECT company_id, status
      INTO v_partner_company_id, v_partner_status
      FROM public.business_partners
     WHERE tenant_id = p_tenant_id
       AND id = p_business_partner_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El tercero no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_partner_status) <> 'active' THEN
        RAISE EXCEPTION 'El tercero debe estar activo para crear un perfil de cliente'
            USING ERRCODE = '23514';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.partner_roles
        WHERE tenant_id = p_tenant_id
          AND business_partner_id = p_business_partner_id
          AND role_code = 'CUSTOMER'
          AND (valid_during IS NULL OR valid_during @> CURRENT_DATE)
    ) THEN
        RAISE EXCEPTION 'El tercero debe tener el rol CUSTOMER vigente'
            USING ERRCODE = '23514';
    END IF;

    IF p_default_price_list_id IS NOT NULL THEN
        SELECT company_id, status
          INTO v_price_list_company_id, v_price_list_status
          FROM public.price_lists
         WHERE tenant_id = p_tenant_id
           AND id = p_default_price_list_id
         FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La lista de precios no existe en el tenant actual'
                USING ERRCODE = '23503';
        END IF;

        IF lower(v_price_list_status) <> 'active' THEN
            RAISE EXCEPTION 'La lista de precios debe estar activa'
                USING ERRCODE = '23514';
        END IF;

        IF v_price_list_company_id IS NOT NULL
           AND v_price_list_company_id IS DISTINCT FROM v_partner_company_id THEN
            RAISE EXCEPTION 'La lista de precios pertenece a una empresa diferente al tercero'
                USING ERRCODE = '23514';
        END IF;
    END IF;

    INSERT INTO public.customer_profiles (
        tenant_id, business_partner_id, credit_limit,
        credit_currency_code, credit_days, default_price_list_id,
        customer_status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_business_partner_id, p_credit_limit,
        v_currency_code, p_credit_days, p_default_price_list_id,
        lower(btrim(p_customer_status)), p_actor_user_id
    )
    RETURNING id INTO p_customer_profile_id;
END;
$procedure$;
