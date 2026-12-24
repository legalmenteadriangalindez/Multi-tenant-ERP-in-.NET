-- ============================================================================
-- ERP_SHARED_DB | Procedimientos de terceros, clientes y proveedores
-- PostgreSQL 15+
-- ============================================================================

BEGIN;
SET LOCAL search_path = pg_catalog, public;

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
SECURITY INVOKER
SET search_path = pg_catalog, public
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

CREATE OR REPLACE PROCEDURE public.sp_assign_partner_role(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_role_code VARCHAR(20),
    IN p_valid_during DATERANGE DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_partner_role_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_partner_status VARCHAR(20);
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_create_customer_profile(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_customer_status VARCHAR(20) DEFAULT 'active',
    IN p_credit_limit NUMERIC(20, 6) DEFAULT NULL,
    IN p_credit_currency_code CHAR(3) DEFAULT NULL,
    IN p_credit_days SMALLINT DEFAULT NULL,
    IN p_default_price_list_id BIGINT DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_customer_profile_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_partner_company_id BIGINT;
    v_partner_status VARCHAR(20);
    v_price_list_company_id BIGINT;
    v_price_list_status VARCHAR(20);
    v_currency_code TEXT;
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_create_supplier_profile(
    IN p_tenant_id UUID,
    IN p_business_partner_id BIGINT,
    IN p_supplier_status VARCHAR(20) DEFAULT 'active',
    IN p_default_currency_code CHAR(3) DEFAULT NULL,
    IN p_default_lead_time_days INTEGER DEFAULT NULL,
    IN p_supplier_rating NUMERIC(5, 2) DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_supplier_profile_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_partner_status VARCHAR(20);
    v_currency_code TEXT;
BEGIN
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

COMMIT;
