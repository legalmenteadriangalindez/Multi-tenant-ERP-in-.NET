-- ============================================================================
-- ERP_SHARED_DB | Procedimientos de unidades, categorías y productos
-- PostgreSQL 15+
-- ============================================================================

BEGIN;
SET LOCAL search_path = pg_catalog, public;

CREATE OR REPLACE PROCEDURE public.sp_create_unit_of_measure(
    IN p_tenant_id UUID,
    IN p_unit_code VARCHAR(20),
    IN p_name VARCHAR(100),
    IN p_symbol VARCHAR(20),
    IN p_dimension VARCHAR(30),
    IN p_decimal_precision SMALLINT,
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_unit_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_unit_code), '') IS NULL
       OR NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_symbol), '') IS NULL
       OR NULLIF(btrim(p_dimension), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL
       OR p_decimal_precision IS NULL
       OR p_decimal_precision < 0 THEN
        RAISE EXCEPTION 'Los datos de la unidad de medida no son válidos'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.units_of_measure (
        tenant_id, unit_code, name, symbol, dimension,
        decimal_precision, status, created_by_user_id
    )
    VALUES (
        p_tenant_id,
        upper(btrim(p_unit_code)),
        btrim(p_name),
        btrim(p_symbol),
        upper(btrim(p_dimension)),
        p_decimal_precision,
        lower(btrim(p_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_unit_id;
END;
$procedure$;

CREATE OR REPLACE PROCEDURE public.sp_create_unit_conversion(
    IN p_tenant_id UUID,
    IN p_from_unit_id BIGINT,
    IN p_to_unit_id BIGINT,
    IN p_conversion_factor NUMERIC(20, 10),
    IN p_valid_during DATERANGE DEFAULT NULL,
    IN p_is_exact BOOLEAN DEFAULT TRUE,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_conversion_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_from_dimension VARCHAR(30);
    v_to_dimension VARCHAR(30);
    v_from_status VARCHAR(20);
    v_to_status VARCHAR(20);
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF p_from_unit_id IS NULL OR p_to_unit_id IS NULL
       OR p_conversion_factor IS NULL OR p_conversion_factor <= 0
       OR p_from_unit_id = p_to_unit_id THEN
        RAISE EXCEPTION 'Las unidades deben ser distintas y el factor debe ser mayor que cero'
            USING ERRCODE = '22023';
    END IF;

    IF p_valid_during IS NOT NULL AND isempty(p_valid_during) THEN
        RAISE EXCEPTION 'El rango de vigencia no puede estar vacío'
            USING ERRCODE = '22023';
    END IF;

    SELECT dimension, status
      INTO v_from_dimension, v_from_status
      FROM public.units_of_measure
     WHERE tenant_id = p_tenant_id
       AND id = p_from_unit_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La unidad de origen no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    SELECT dimension, status
      INTO v_to_dimension, v_to_status
      FROM public.units_of_measure
     WHERE tenant_id = p_tenant_id
       AND id = p_to_unit_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La unidad de destino no existe en el tenant actual'
            USING ERRCODE = '23503';
    END IF;

    IF lower(v_from_status) <> 'active' OR lower(v_to_status) <> 'active' THEN
        RAISE EXCEPTION 'Solo se pueden crear conversiones entre unidades activas'
            USING ERRCODE = '23514';
    END IF;

    IF upper(btrim(v_from_dimension)) <> upper(btrim(v_to_dimension)) THEN
        RAISE EXCEPTION 'Las unidades de origen y destino deben compartir dimensión física'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.unit_conversions (
        tenant_id, from_unit_id, to_unit_id, conversion_factor,
        valid_during, is_exact, created_by_user_id
    )
    VALUES (
        p_tenant_id, p_from_unit_id, p_to_unit_id, p_conversion_factor,
        p_valid_during, COALESCE(p_is_exact, TRUE), p_actor_user_id
    )
    RETURNING id INTO p_conversion_id;
END;
$procedure$;

CREATE OR REPLACE PROCEDURE public.sp_create_category(
    IN p_tenant_id UUID,
    IN p_category_code VARCHAR(40),
    IN p_name VARCHAR(160),
    IN p_category_type VARCHAR(30),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_parent_category_id BIGINT DEFAULT NULL,
    IN p_description TEXT DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_category_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_parent_type VARCHAR(30);
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_create_brand(
    IN p_tenant_id UUID,
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_brand_code VARCHAR(40) DEFAULT NULL,
    IN p_description TEXT DEFAULT NULL,
    IN p_website_url TEXT DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_brand_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_website_url TEXT;
BEGIN
    PERFORM public.assert_tenant_context(p_tenant_id);

    IF NULLIF(btrim(p_name), '') IS NULL
       OR NULLIF(btrim(p_status), '') IS NULL THEN
        RAISE EXCEPTION 'Nombre y estado de marca son obligatorios'
            USING ERRCODE = '22023';
    END IF;

    v_website_url := NULLIF(btrim(p_website_url), '');

    IF v_website_url IS NOT NULL
       AND v_website_url !~* '^https?://[^[:space:]]+$' THEN
        RAISE EXCEPTION 'website_url debe ser una URL HTTP o HTTPS válida en formato básico'
            USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.brands (
        tenant_id, brand_code, name, description, website_url,
        status, created_by_user_id
    )
    VALUES (
        p_tenant_id,
        NULLIF(upper(btrim(p_brand_code)), ''),
        btrim(p_name),
        NULLIF(btrim(p_description), ''),
        v_website_url,
        lower(btrim(p_status)),
        p_actor_user_id
    )
    RETURNING id INTO p_brand_id;
END;
$procedure$;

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
SECURITY INVOKER
SET search_path = pg_catalog, public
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

CREATE OR REPLACE PROCEDURE public.sp_create_product_variant(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_variant_code VARCHAR(60),
    IN p_sku VARCHAR(80),
    IN p_name VARCHAR(160),
    IN p_status VARCHAR(20) DEFAULT 'active',
    IN p_barcode VARCHAR(100) DEFAULT NULL,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_product_variant_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_product_status VARCHAR(20);
BEGIN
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

CREATE OR REPLACE PROCEDURE public.sp_assign_product_category(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_category_id BIGINT,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_was_inserted BOOLEAN
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_rows_inserted INTEGER;
BEGIN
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
CREATE OR REPLACE PROCEDURE public.sp_assign_product_barcode(
    IN p_tenant_id UUID,
    IN p_product_id BIGINT,
    IN p_barcode_type VARCHAR(30),
    IN p_barcode_value VARCHAR(100),
    IN p_product_variant_id BIGINT DEFAULT NULL,
    IN p_is_primary BOOLEAN DEFAULT FALSE,
    IN p_actor_user_id UUID DEFAULT NULL,
    OUT p_product_barcode_id BIGINT
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
BEGIN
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

COMMIT;
