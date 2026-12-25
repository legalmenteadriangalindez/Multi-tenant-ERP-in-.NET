CREATE OR REPLACE PROCEDURE public.pr_assign_product_category(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_category_id BIGINT,
    IN p_actor_user_id UUID,
    OUT p_was_inserted BOOLEAN
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_rows_inserted INTEGER;
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_product_category');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_product_id IS NULL OR p_category_id IS NULL THEN
        RAISE EXCEPTION 'product_id y category_id son obligatorios'
            USING ERRCODE = '22004';
    END IF;

    INSERT INTO public.product_categories (
        tenant_id, product_id, category_id,
        created_by_user_id, updated_by_user_id
    )
    VALUES (
        p_tenant_id, p_product_id, p_category_id,
        p_actor_user_id, p_actor_user_id
    )
    ON CONFLICT (tenant_id, product_id, category_id) DO NOTHING;

    GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;
    p_was_inserted := (v_rows_inserted = 1);
END;
$procedure$;

-- Código de barras: product_barcodes es la tabla normalizada y autoritativa.
