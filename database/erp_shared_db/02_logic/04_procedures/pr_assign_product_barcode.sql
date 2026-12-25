CREATE OR REPLACE PROCEDURE public.pr_assign_product_barcode(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_barcode_type VARCHAR(30),
    IN p_barcode_value VARCHAR(100),
    IN p_product_variant_id BIGINT,
    IN p_is_primary BOOLEAN,
    IN p_actor_user_id UUID,
    OUT p_product_barcode_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_product_barcode');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_product_id IS NULL
       OR NULLIF(btrim(p_barcode_type), '') IS NULL
       OR NULLIF(btrim(p_barcode_value), '') IS NULL THEN
        RAISE EXCEPTION 'Producto, tipo y valor del código de barras son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    IF p_product_variant_id IS NOT NULL AND NOT EXISTS (
        SELECT 1
        FROM public.product_variants
        WHERE tenant_id = p_tenant_id
          AND product_id = p_product_id
          AND id = p_product_variant_id
    ) THEN
        RAISE EXCEPTION 'La variante no pertenece al producto indicado'
            USING ERRCODE = '23503';
    END IF;

    INSERT INTO public.product_barcodes (
        tenant_id, product_id, product_variant_id, barcode_type,
        barcode_value, is_primary, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_product_id, p_product_variant_id,
        upper(btrim(p_barcode_type)), btrim(p_barcode_value),
        COALESCE(p_is_primary, FALSE), p_actor_user_id
    )
    RETURNING id INTO p_product_barcode_id;
END;
$procedure$;
