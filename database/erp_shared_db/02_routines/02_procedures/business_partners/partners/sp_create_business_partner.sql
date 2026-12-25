CREATE OR REPLACE PROCEDURE public.sp_create_business_partner(
    IN p_tenant_id UUID,
    IN p_partner_code VARCHAR(60),
    IN p_party_type VARCHAR(20),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_company_id BIGINT DEFAULT NULL,
    IN p_legal_name VARCHAR(250) DEFAULT NULL,
    IN p_given_name VARCHAR(100) DEFAULT NULL,
    IN p_middle_name VARCHAR(100) DEFAULT NULL,
    IN p_family_name VARCHAR(100) DEFAULT NULL,
    IN p_second_family_name VARCHAR(100) DEFAULT NULL,
    IN p_trade_name VARCHAR(250) DEFAULT NULL,
    IN p_country_code CHAR(2) DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_business_partner_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_company_status VARCHAR(20);
    v_country_code TEXT;
    v_has_name BOOLEAN;
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_partner_code), '') IS NULL
       OR NULLIF(btrim(p_party_type), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Código, tipo de persona y estado del tercero son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    v_has_name :=
        NULLIF(btrim(p_legal_name), '') IS NOT NULL
        OR NULLIF(btrim(p_trade_name), '') IS NOT NULL
        OR NULLIF(btrim(p_given_name), '') IS NOT NULL
        OR NULLIF(btrim(p_family_name), '') IS NOT NULL;

    IF NOT v_has_name THEN
        RAISE EXCEPTION 'El tercero debe tener al menos un nombre legal, comercial o personal'
            USING ERRCODE = '22023';
    END IF;

    v_country_code := NULLIF(upper(btrim(p_country_code)), '');

    IF v_country_code IS NOT NULL AND v_country_code !~ '^[A-Z]{2}$' THEN
        RAISE EXCEPTION 'country_code debe contener dos letras ISO 3166-1 alpha-2'
            USING ERRCODE = '22023';
    END IF;

    IF p_company_id IS NOT NULL THEN
        SELECT status
          INTO v_company_status
          FROM public.companies
         WHERE tenant_id = p_tenant_id
           AND id = p_company_id
         FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La empresa asociada no existe en el tenant actual'
                USING ERRCODE = '23503';
        END IF;

        IF lower(v_company_status) <> 'active' THEN
            RAISE EXCEPTION 'No se pueden crear terceros asociados a una empresa inactiva'
                USING ERRCODE = '23514';
        END IF;
    END IF;

    INSERT INTO public.business_partners (
        tenant_id, company_id, partner_code, party_type,
        legal_name, given_name, middle_name, family_name,
        second_family_name, trade_name, country_code,
        status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, upper(btrim(p_partner_code)),
        upper(btrim(p_party_type)), NULLIF(btrim(p_legal_name), ''),
        NULLIF(btrim(p_given_name), ''), NULLIF(btrim(p_middle_name), ''),
        NULLIF(btrim(p_family_name), ''), NULLIF(btrim(p_second_family_name), ''),
        NULLIF(btrim(p_trade_name), ''), v_country_code,
        lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_business_partner_id;
END;
$procedure$;
