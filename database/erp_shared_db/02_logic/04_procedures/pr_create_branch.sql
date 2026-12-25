CREATE OR REPLACE PROCEDURE public.pr_create_branch(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_branch_code VARCHAR(30),
    IN p_name VARCHAR(160),
    IN p_branch_type VARCHAR(30),
    IN p_status VARCHAR(20),
    IN p_timezone VARCHAR(80),
    IN p_actor_user_id UUID,
    OUT p_branch_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_timezone TEXT;
    v_company_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_branch');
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
