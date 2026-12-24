-- ============================================================================
-- ERP_SHARED_DB | Procedimientos de organización empresarial
-- PostgreSQL 15+
-- ============================================================================

BEGIN;
SET LOCAL search_path = pg_catalog, public;

CREATE OR REPLACE PROCEDURE public.sp_create_company(
    IN p_tenant_id UUID,
    IN p_company_code VARCHAR(30),
    IN p_legal_name VARCHAR(250),
    IN p_company_type VARCHAR(30),
    IN p_country_code CHAR(2),
    IN p_default_currency_code CHAR(3),
    IN p_timezone VARCHAR(80),
    IN p_trade_name VARCHAR(250) DEFAULT NULL,
    IN p_language_code VARCHAR(10) DEFAULT NULL,
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_company_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_country_code TEXT;
    v_currency_code TEXT;
    v_timezone TEXT;
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_create_branch(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_branch_code VARCHAR(30),
    IN p_name VARCHAR(160),
    IN p_branch_type VARCHAR(30),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_timezone VARCHAR(80) DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_branch_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_timezone TEXT;
    v_company_status VARCHAR(20);
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL
       OR NULLIF(btrim(p_branch_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_branch_type), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Empresa, código, nombre, tipo y estado son obligatorios'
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
        RAISE EXCEPTION 'No se pueden crear sucursales en una empresa inactiva'
            USING ERRCODE = '23514';
    END IF;

    v_timezone := NULLIF(btrim(p_timezone), '');

    IF v_timezone IS NOT NULL AND NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_timezone_names
        WHERE name = v_timezone
    ) THEN
        RAISE EXCEPTION 'Zona horaria no reconocida: %', p_timezone
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.branches (
        tenant_id, company_id, branch_code, name, branch_type,
        timezone, status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, upper(btrim(p_branch_code)),
        btrim(p_name), upper(btrim(p_branch_type)), v_timezone,
        lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_branch_id;
END;
$procedure$;

CREATE OR REPLACE PROCEDURE public.sp_create_cost_center(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_cost_center_code VARCHAR(30),
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_parent_cost_center_id BIGINT DEFAULT NULL,
    IN p_description TEXT DEFAULT NULL,
    IN p_valid_during DATERANGE DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_cost_center_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_company_status VARCHAR(20);
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL
       OR NULLIF(btrim(p_cost_center_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Empresa, código, nombre y estado son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    IF p_valid_during IS NOT NULL AND isempty(p_valid_during) THEN
        RAISE EXCEPTION 'El rango de vigencia no puede estar vacío'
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

    IF p_parent_cost_center_id IS NOT NULL AND NOT EXISTS (
        SELECT 1
        FROM public.cost_centers
        WHERE tenant_id = p_tenant_id
          AND company_id = p_company_id
          AND id = p_parent_cost_center_id
    ) THEN
        RAISE EXCEPTION 'El centro de costos padre no pertenece a la misma empresa'
            USING ERRCODE = '23503';
    END IF;

    INSERT INTO public.cost_centers (
        tenant_id, company_id, parent_cost_center_id,
        cost_center_code, name, description, valid_during,
        status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, p_parent_cost_center_id,
        upper(btrim(p_cost_center_code)), btrim(p_name),
        NULLIF(btrim(p_description), ''), p_valid_during,
        lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_cost_center_id;
END;
$procedure$;

CREATE OR REPLACE PROCEDURE public.sp_create_fiscal_period(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_fiscal_year SMALLINT,
    IN p_period_number SMALLINT,
    IN p_period_name VARCHAR(50),
    IN p_starts_on DATE,
    IN p_ends_on DATE,
    IN p_status VARCHAR(20) DEFAULT 'open',
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_fiscal_period_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_company_id IS NULL
       OR p_fiscal_year IS NULL OR p_fiscal_year < 1
       OR p_period_number IS NULL OR p_period_number < 1
       OR NULLIF(btrim(p_period_name), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL
       OR p_starts_on IS NULL OR p_ends_on IS NULL
       OR p_starts_on > p_ends_on THEN
        RAISE EXCEPTION 'Los datos del período fiscal no son válidos'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.fiscal_periods (
        tenant_id, company_id, fiscal_year, period_number,
        period_name, starts_on, ends_on, status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, p_fiscal_year, p_period_number,
        btrim(p_period_name), p_starts_on, p_ends_on,
        lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_fiscal_period_id;
END;
$procedure$;

CREATE OR REPLACE PROCEDURE public.sp_assign_company_membership(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_tenant_membership_id UUID,
    IN p_valid_from TIMESTAMPTZ,
    IN p_membership_status VARCHAR(20) DEFAULT 'active',
    IN p_valid_until TIMESTAMPTZ DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_company_membership_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_company_status VARCHAR(20);
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_assign_branch_to_membership(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_company_membership_id BIGINT,
    IN p_branch_id BIGINT,
    IN p_valid_from TIMESTAMPTZ,
    IN p_assignment_status VARCHAR(20) DEFAULT 'active',
    IN p_valid_until TIMESTAMPTZ DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_branch_assignment_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_membership_status VARCHAR(20);
    v_membership_valid_from TIMESTAMPTZ;
    v_membership_valid_until TIMESTAMPTZ;
    v_branch_status VARCHAR(20);
    v_assignment_range TSTZRANGE;
    v_membership_range TSTZRANGE;
BEGIN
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

COMMIT;
