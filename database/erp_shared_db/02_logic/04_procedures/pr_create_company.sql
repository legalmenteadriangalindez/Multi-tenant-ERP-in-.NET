CREATE OR REPLACE PROCEDURE public.pr_create_company(
    IN p_tenant_id UUID,
    IN p_company_code VARCHAR(30),
    IN p_legal_name VARCHAR(250),
    IN p_company_type VARCHAR(30),
    IN p_country_code CHAR(2),
    IN p_default_currency_code CHAR(3),
    IN p_timezone VARCHAR(80),
    IN p_trade_name VARCHAR(250),
    IN p_language_code VARCHAR(10),
    IN p_status VARCHAR(20),
    IN p_actor_user_id UUID,
    OUT p_company_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_country_code TEXT;
    v_currency_code TEXT;
    v_timezone TEXT;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_company');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_company_code), '') IS NULL
       OR NULLIF(btrim(p_legal_name), '') IS NULL
       OR NULLIF(btrim(p_company_type), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Código, razón social, tipo y estado son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    v_country_code := upper(btrim(p_country_code));
    v_currency_code := upper(btrim(p_default_currency_code));
    v_timezone := NULLIF(btrim(p_timezone), '');

    IF v_country_code IS NULL OR v_country_code !~ '^[A-Z]{2}$' THEN
        RAISE EXCEPTION 'country_code debe ser ISO 3166-1 alpha-2'
            USING ERRCODE = '22023';
    END IF;

    IF v_currency_code IS NULL OR v_currency_code !~ '^[A-Z]{3}$' THEN
        RAISE EXCEPTION 'default_currency_code debe contener tres letras'
            USING ERRCODE = '22023';
    END IF;

    IF v_timezone IS NULL OR NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_timezone_names
        WHERE name = v_timezone
    ) THEN
        RAISE EXCEPTION 'Zona horaria no reconocida: %', p_timezone
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.companies (
        tenant_id,
        company_code,
        legal_name,
        trade_name,
        company_type,
        country_code,
        default_currency_code,
        timezone,
        language_code,
        status,
        created_by_user_id
    )
    VALUES (
        p_tenant_id,
        upper(btrim(p_company_code)),
        btrim(p_legal_name),
        NULLIF(btrim(p_trade_name), ''),
        upper(btrim(p_company_type)),
        v_country_code,
        v_currency_code,
        v_timezone,
        NULLIF(btrim(p_language_code), ''),
        lower(btrim(p_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_company_id;
END;
$procedure$;
