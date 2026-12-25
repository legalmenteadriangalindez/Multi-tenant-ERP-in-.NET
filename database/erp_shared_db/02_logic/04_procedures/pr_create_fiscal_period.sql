CREATE OR REPLACE PROCEDURE public.pr_create_fiscal_period(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_fiscal_year SMALLINT,
    IN p_period_number SMALLINT,
    IN p_period_name VARCHAR(50),
    IN p_starts_on DATE,
    IN p_ends_on DATE,
    IN p_status VARCHAR(20),
    IN p_actor_user_id UUID,
    OUT p_fiscal_period_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_fiscal_period');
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
