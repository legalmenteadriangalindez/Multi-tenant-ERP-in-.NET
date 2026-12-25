CREATE OR REPLACE PROCEDURE public.pr_create_product_variant(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_variant_code VARCHAR(60),
    IN p_sku VARCHAR(80),
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20),
    IN p_barcode VARCHAR(100),
    IN p_actor_user_id UUID,
    OUT p_product_variant_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_product_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_actor_user_id);
    PERFORM authn.fn_assert_permission('pr_create_product_variant');
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_product_id IS NULL
       OR NULLIF(btrim(p_variant_code), '') IS NULL
       OR NULLIF(btrim(p_sku), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Producto, código de variante, SKU, nombre y estado son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    SELECT status
      INTO v_product_status
      FROM public.products
     WHERE tenant_id = p_tenant_id
       AND id = p_product_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_product_status) <> 'active' THEN
        RAISE EXCEPTION 'No se pueden crear variantes para un producto inactivo'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.product_variants (
        tenant_id, product_id, variant_code, sku, name,
        barcode, status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_product_id, upper(btrim(p_variant_code)),
        upper(btrim(p_sku)), btrim(p_name),
        NULLIF(btrim(p_barcode), ''), lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_product_variant_id;
END;
$procedure$;
