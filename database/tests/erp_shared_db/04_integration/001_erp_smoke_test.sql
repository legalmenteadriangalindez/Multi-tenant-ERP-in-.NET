-- ============================================================================
-- Prueba funcional transaccional del módulo 01.
--
-- Ejecutar conectado a erp_shared_db como usuario miembro de erp_runtime.
-- El script cambia temporalmente a erp_runtime y revierte todos los datos.
-- No ejecutarlo con un usuario superuser si se quiere comprobar RLS.
-- ============================================================================

BEGIN;
SET LOCAL ROLE erp_runtime;

SELECT pg_catalog.set_config(
    'app.tenant_id',
    '11111111-1111-4111-8111-111111111111',
    TRUE
);

DO $tests$
DECLARE
    v_tenant_id CONSTANT UUID := '11111111-1111-4111-8111-111111111111';
    v_other_tenant_id CONSTANT UUID := '99999999-9999-4999-8999-999999999999';
    v_forbidden_insert BOOLEAN := FALSE;
    v_company_id BIGINT;
    v_branch_id BIGINT;
    v_cost_center_id BIGINT;
    v_fiscal_period_id BIGINT;
    v_company_membership_id BIGINT;
    v_branch_assignment_id BIGINT;
    v_unit_each_id BIGINT;
    v_unit_box_id BIGINT;
    v_unit_kilogram_id BIGINT;
    v_conversion_id BIGINT;
    v_category_id BIGINT;
    v_service_category_id BIGINT;
    v_brand_id BIGINT;
    v_product_id BIGINT;
    v_variant_id BIGINT;
    v_product_barcode_id BIGINT;
    v_partner_customer_id BIGINT;
    v_partner_supplier_id BIGINT;
    v_partner_without_role_id BIGINT;
    v_partner_role_id BIGINT;
    v_customer_profile_id BIGINT;
    v_supplier_profile_id BIGINT;
    v_inserted BOOLEAN;
BEGIN
    CALL public.sp_create_company(
        v_tenant_id, 'TEST-CO', 'Empresa de pruebas', 'CORPORATION',
        'CO', 'COP', 'America/Bogota', NULL, 'es-CO', 'active', NULL,
        v_company_id
    );

    -- La API puede leer solo el tenant de la transacción.
    PERFORM pg_catalog.set_config('app.tenant_id', v_other_tenant_id::TEXT, TRUE);
    IF EXISTS (
        SELECT 1
        FROM public.companies
        WHERE id = v_company_id
    ) THEN
        RAISE EXCEPTION 'RLS permitió leer una empresa de otro tenant';
    END IF;
    PERFORM pg_catalog.set_config('app.tenant_id', v_tenant_id::TEXT, TRUE);

    -- El runtime no debe saltarse los procedimientos con DML directo.
    BEGIN
        INSERT INTO public.companies (
            tenant_id, company_code, legal_name, company_type,
            country_code, default_currency_code, timezone,
            language_code, status
        ) VALUES (
            v_tenant_id, 'DIRECT-INSERT', 'No permitido', 'CORPORATION',
            'CO', 'COP', 'America/Bogota', 'es-CO', 'active'
        );
    EXCEPTION WHEN insufficient_privilege THEN
        v_forbidden_insert := TRUE;
    END;

    IF NOT v_forbidden_insert THEN
        RAISE EXCEPTION 'erp_runtime pudo insertar directamente en companies';
    END IF;

    CALL public.sp_create_branch(
        v_tenant_id, v_company_id, 'MAIN', 'Sucursal principal',
        'HEADQUARTERS', 'active', 'America/Bogota', NULL, v_branch_id
    );

    CALL public.sp_create_cost_center(
        v_tenant_id, v_company_id, 'ADMIN', 'Administración', 'active',
        NULL, 'Centro de costos de pruebas', daterange('2026-01-01', '2027-01-01', '[)'),
        NULL, v_cost_center_id
    );

    CALL public.sp_create_fiscal_period(
        v_tenant_id, v_company_id, 2026, 1, 'Año fiscal 2026',
        DATE '2026-01-01', DATE '2026-12-31', 'open', NULL,
        v_fiscal_period_id
    );

    CALL public.sp_assign_company_membership(
        v_tenant_id, v_company_id,
        '22222222-2222-4222-8222-222222222222',
        TIMESTAMPTZ '2026-01-01 00:00:00+00', 'active',
        TIMESTAMPTZ '2027-01-01 00:00:00+00', NULL,
        v_company_membership_id
    );

    CALL public.sp_assign_branch_to_membership(
        v_tenant_id, v_company_id, v_company_membership_id, v_branch_id,
        TIMESTAMPTZ '2026-02-01 00:00:00+00', 'active',
        TIMESTAMPTZ '2026-06-30 00:00:00+00', NULL,
        v_branch_assignment_id
    );

    CALL public.sp_create_unit_of_measure(
        v_tenant_id, 'EA', 'Unidad', 'und', 'COUNT', 0,
        'active', NULL, v_unit_each_id
    );

    CALL public.sp_create_unit_of_measure(
        v_tenant_id, 'BOX', 'Caja', 'caja', 'COUNT', 0,
        'active', NULL, v_unit_box_id
    );

    CALL public.sp_create_unit_of_measure(
        v_tenant_id, 'KG', 'Kilogramo', 'kg', 'MASS', 3,
        'active', NULL, v_unit_kilogram_id
    );

    CALL public.sp_create_unit_conversion(
        v_tenant_id, v_unit_box_id, v_unit_each_id, 12,
        daterange('2026-01-01', '2027-01-01', '[)'), TRUE,
        NULL, v_conversion_id
    );

    CALL public.sp_create_category(
        v_tenant_id, 'GENERAL', 'General', 'PRODUCT', 'active',
        NULL, NULL, NULL, v_category_id
    );

    CALL public.sp_create_category(
        v_tenant_id, 'SERVICES', 'Servicios', 'SERVICE', 'active',
        NULL, NULL, NULL, v_service_category_id
    );

    BEGIN
        CALL public.sp_create_category(
            v_tenant_id, 'INVALID-CHILD', 'Categoría incompatible', 'PRODUCT',
            'active', v_service_category_id, NULL, NULL, v_category_id
        );
        RAISE EXCEPTION 'Debió rechazarse una categoría padre de tipo diferente';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    CALL public.sp_create_brand(
        v_tenant_id, 'Marca de pruebas', 'active', 'TEST-BRAND',
        NULL, 'https://example.com', NULL, v_brand_id
    );

    CALL public.sp_create_product(
        v_tenant_id, 'TEST-PRODUCT', 'Producto de pruebas', 'PHYSICAL',
        v_unit_each_id, 'active', v_company_id, v_brand_id,
        v_unit_each_id, v_unit_box_id, NULL, TRUE, TRUE, TRUE,
        NULL, v_product_id
    );

    CALL public.sp_create_product_variant(
        v_tenant_id, v_product_id, 'DEFAULT', 'TEST-SKU-001',
        'Presentación estándar', 'active', NULL, NULL, v_variant_id
    );

    CALL public.sp_assign_product_category(
        v_tenant_id, v_product_id, v_category_id, NULL, v_inserted
    );

    IF NOT v_inserted THEN
        RAISE EXCEPTION 'La categoría del producto debió insertarse en la primera llamada';
    END IF;

    CALL public.sp_assign_product_category(
        v_tenant_id, v_product_id, v_category_id, NULL, v_inserted
    );

    IF v_inserted THEN
        RAISE EXCEPTION 'La asignación de categoría debe ser idempotente';
    END IF;

    CALL public.sp_assign_product_barcode(
        v_tenant_id, v_product_id, 'INTERNAL', 'TEST-BARCODE-0001',
        v_variant_id, TRUE, NULL, v_product_barcode_id
    );

    CALL public.sp_create_business_partner(
        v_tenant_id, 'CUSTOMER-001', 'ORGANIZATION', 'active',
        v_company_id, 'Cliente de pruebas', NULL, NULL, NULL, NULL,
        NULL, 'CO', NULL, v_partner_customer_id
    );

    CALL public.sp_assign_partner_role(
        v_tenant_id, v_partner_customer_id, 'CUSTOMER', NULL,
        NULL, v_partner_role_id
    );

    CALL public.sp_create_customer_profile(
        v_tenant_id, v_partner_customer_id, 'active', 100000,
        'COP', 30, NULL, NULL, v_customer_profile_id
    );

    BEGIN
        CALL public.sp_assign_partner_role(
            v_tenant_id, v_partner_customer_id, 'CUSTOMER', NULL,
            NULL, v_partner_role_id
        );
        RAISE EXCEPTION 'Debió rechazarse un segundo rol CUSTOMER sin fin de vigencia';
    EXCEPTION
        WHEN exclusion_violation THEN NULL;
    END;

    CALL public.sp_create_business_partner(
        v_tenant_id, 'SUPPLIER-001', 'ORGANIZATION', 'active',
        v_company_id, 'Proveedor de pruebas', NULL, NULL, NULL, NULL,
        NULL, 'CO', NULL, v_partner_supplier_id
    );

    CALL public.sp_assign_partner_role(
        v_tenant_id, v_partner_supplier_id, 'SUPPLIER', NULL,
        NULL, v_partner_role_id
    );

    CALL public.sp_create_supplier_profile(
        v_tenant_id, v_partner_supplier_id, 'active', 'COP',
        5, NULL, NULL, v_supplier_profile_id
    );

    CALL public.sp_create_business_partner(
        v_tenant_id, 'NO-ROLE-001', 'ORGANIZATION', 'active',
        v_company_id, 'Tercero sin rol', NULL, NULL, NULL, NULL,
        NULL, 'CO', NULL, v_partner_without_role_id
    );

    BEGIN
        CALL public.sp_create_customer_profile(
            v_tenant_id, v_partner_without_role_id, 'active', NULL,
            NULL, NULL, NULL, NULL, v_customer_profile_id
        );
        RAISE EXCEPTION 'Debió rechazarse el perfil sin rol CUSTOMER';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        CALL public.sp_create_unit_conversion(
            v_tenant_id, v_unit_each_id, v_unit_kilogram_id, 1,
            NULL, TRUE, NULL, v_conversion_id
        );
        RAISE EXCEPTION 'Debió rechazarse la conversión entre dimensiones distintas';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        CALL public.sp_assign_branch_to_membership(
            v_tenant_id, v_company_id, v_company_membership_id, v_branch_id,
            TIMESTAMPTZ '2027-02-01 00:00:00+00', 'active',
            TIMESTAMPTZ '2027-03-01 00:00:00+00', NULL,
            v_branch_assignment_id
        );
        RAISE EXCEPTION 'Debió rechazarse la asignación fuera de la vigencia de membresía';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        CALL public.sp_create_company(
            '99999999-9999-4999-8999-999999999999',
            'OTHER-TENANT', 'Empresa de otro tenant', 'CORPORATION',
            'CO', 'COP', 'America/Bogota', NULL, NULL, 'active', NULL,
            v_company_id
        );
        RAISE EXCEPTION 'Debió rechazarse una llamada con tenant diferente al contexto';
    EXCEPTION
        WHEN insufficient_privilege THEN NULL;
    END;

    RAISE NOTICE 'Smoke test correcto: organización, catálogos y terceros.';
END;
$tests$;

ROLLBACK;
