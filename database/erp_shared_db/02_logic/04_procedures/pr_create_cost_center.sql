CREATE OR REPLACE PROCEDURE public.pr_create_cost_center(
    IN p_tenant_id UUID,
    IN p_company_id BIGINT,
    IN p_cost_center_code VARCHAR(30),
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20),
    IN p_parent_cost_center_id BIGINT,
    IN p_description TEXT,
    IN p_valid_during DATERANGE,
    IN p_actor_user_id UUID,
    OUT p_cost_center_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_company_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_cost_center');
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
