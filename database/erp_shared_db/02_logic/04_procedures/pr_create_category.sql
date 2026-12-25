CREATE OR REPLACE PROCEDURE public.pr_create_category(
    IN p_tenant_id UUID,
    IN p_category_code VARCHAR(40),
    IN p_name VARCHAR(160),
    IN p_category_type VARCHAR(30),
    IN p_status VARCHAR(20),
    IN p_parent_category_id BIGINT,
    IN p_description TEXT,
    IN p_actor_user_id UUID,
    OUT p_category_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_parent_type VARCHAR(30);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_category');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_category_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_category_type), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Código, nombre, tipo y estado de categoría son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    IF p_parent_category_id IS NOT NULL THEN
        SELECT category_type
          INTO v_parent_type
          FROM public.categories
         WHERE tenant_id = p_tenant_id
           AND id = p_parent_category_id
         FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La categoría padre no existe en el tenant actual'
                USING ERRCODE = '23503';
        END IF;

        IF upper(btrim(v_parent_type)) <> upper(btrim(p_category_type)) THEN
            RAISE EXCEPTION 'La categoría padre debe tener el mismo tipo de categoría'
                USING ERRCODE = '23514';
        END IF;
    END IF;

    INSERT INTO public.categories (
        tenant_id, parent_category_id, category_code, name,
        description, category_type, status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_parent_category_id, upper(btrim(p_category_code)),
        btrim(p_name), NULLIF(btrim(p_description), ''),
        upper(btrim(p_category_type)), lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_category_id;
END;
$procedure$;
