CREATE OR REPLACE PROCEDURE public.sp_create_product(
    IN p_tenant_id UUID,
    IN p_product_code VARCHAR(60),
    IN p_name VARCHAR(200),
    IN p_product_type VARCHAR(30),
    IN p_base_unit_id BIGINT,
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_company_id BIGINT DEFAULT NULL,
    IN p_brand_id BIGINT DEFAULT NULL,
    IN p_sales_unit_id BIGINT DEFAULT NULL,
    IN p_purchase_unit_id BIGINT DEFAULT NULL,
    IN p_description TEXT DEFAULT NULL,
    IN p_is_stockable BOOLEAN DEFAULT TRUE,
    IN p_is_sellable BOOLEAN DEFAULT TRUE,
    IN p_is_purchasable BOOLEAN DEFAULT TRUE,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_product_id BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_base_dimension VARCHAR(30);
    v_unit_dimension VARCHAR(30);
    v_unit_status VARCHAR(20);
    v_company_status VARCHAR(20);
    v_brand_status VARCHAR(20);
    v_unit_id BIGINT;
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_product_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_product_type), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL
       OR p_base_unit_id IS NULL THEN
        RAISE EXCEPTION 'Código, nombre, tipo, estado y unidad base son obligatorios'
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
            RAISE EXCEPTION 'La empresa del producto no existe en el tenant actual'
                USING ERRCODE = '23503';
        END IF;

        IF lower(v_company_status) <> 'active' THEN
            RAISE EXCEPTION 'No se pueden crear productos en una empresa inactiva'
                USING ERRCODE = '23514';
        END IF;
    END IF;

    SELECT dimension, status
      INTO v_base_dimension, v_unit_status
      FROM public.units_of_measure
     WHERE tenant_id = p_tenant_id
       AND id = p_base_unit_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La unidad base no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_unit_status) <> 'active' THEN
        RAISE EXCEPTION 'La unidad base debe estar activa'
            USING ERRCODE = '23514';
    END IF;

    IF p_brand_id IS NOT NULL THEN
        SELECT status
          INTO v_brand_status
          FROM public.brands
         WHERE tenant_id = p_tenant_id
           AND id = p_brand_id
         FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La marca no existe en el tenant actual'
                USING ERRCODE = '23503';
        END IF;

        IF lower(v_brand_status) <> 'active' THEN
            RAISE EXCEPTION 'La marca debe estar activa para asignarla a un producto nuevo'
                USING ERRCODE = '23514';
        END IF;
    END IF;

    FOR v_unit_id IN
        SELECT unit_id
        FROM unnest(ARRAY[p_sales_unit_id, p_purchase_unit_id]) AS units(unit_id)
        WHERE unit_id IS NOT NULL
    LOOP
        SELECT dimension, status
          INTO v_unit_dimension, v_unit_status
          FROM public.units_of_measure
         WHERE tenant_id = p_tenant_id
           AND id = v_unit_id
         FOR KEY SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La unidad de venta/compra % no existe en el tenant actual', v_unit_id
                USING ERRCODE = '23503';
        END IF;

        IF lower(v_unit_status) <> 'active' THEN
            RAISE EXCEPTION 'La unidad de venta/compra % debe estar activa', v_unit_id
                USING ERRCODE = '23514';
        END IF;

        IF upper(btrim(v_unit_dimension)) <> upper(btrim(v_base_dimension)) THEN
            RAISE EXCEPTION 'Las unidades de venta y compra deben tener la misma dimensión que la unidad base'
                USING ERRCODE = '23514';
        END IF;
    END LOOP;

    INSERT INTO public.products (
        tenant_id, company_id, product_code, name, description,
        product_type, brand_id, base_unit_id, sales_unit_id,
        purchase_unit_id, is_stockable, is_sellable, is_purchasable,
        status, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_company_id, upper(btrim(p_product_code)),
        btrim(p_name), NULLIF(btrim(p_description), ''),
        upper(btrim(p_product_type)), p_brand_id, p_base_unit_id,
        p_sales_unit_id, p_purchase_unit_id,
        COALESCE(p_is_stockable, TRUE),
        COALESCE(p_is_sellable, TRUE),
        COALESCE(p_is_purchasable, TRUE),
        lower(btrim(p_status)), p_actor_user_id
    )
    RETURNING id INTO p_product_id;
END;
$procedure$;
