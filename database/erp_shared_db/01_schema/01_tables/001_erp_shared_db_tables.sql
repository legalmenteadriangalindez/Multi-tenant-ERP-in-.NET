-- ============================================================================
-- ERP_SHARED_DB | Esquema base (atributos y claves primarias)
-- Fuente: Diccionario de datos propuesto — ERP_SHARED_DB.
-- PostgreSQL 15+.
--
-- EJECUCIÓN:
--   Conectarse a erp_shared_db y ejecutar este archivo antes de 02_relations.sql.
--
-- CONVENCIONES:
--   * Cada tabla operativa pertenece a un tenant y contiene tenant_id UUID NOT NULL.
--   * id es una PK BIGINT GENERATED ALWAYS AS IDENTITY, salvo product_categories,
--     que usa PK natural compuesta como tabla puente pura.
--   * created_at / updated_at y user IDs son metadatos transversales.
--   * Los UUID de PLATFORM_DB no tienen FK entre bases de datos.
--   * Las FKs multi-tenant se agregan en 02_relations.sql.
--
-- NO ES UNA MIGRACIÓN SOBRE TABLAS EXISTENTES. Ejecutar solo en una base nueva.
-- ============================================================================

BEGIN;
CREATE SCHEMA IF NOT EXISTS public;
SET search_path TO public;

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

CREATE TABLE companies (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_code VARCHAR(30) NOT NULL,
    legal_name VARCHAR(250) NOT NULL,
    trade_name VARCHAR(250),
    company_type VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    default_currency_code CHAR(3) NOT NULL,
    timezone VARCHAR(80) NOT NULL,
    language_code VARCHAR(10),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_companies PRIMARY KEY (id)
);

CREATE TABLE company_identifications (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    country_code CHAR(2) NOT NULL,
    identification_type VARCHAR(40) NOT NULL,
    identification_number VARCHAR(80) NOT NULL,
    check_digit VARCHAR(5),
    issuing_authority VARCHAR(120),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_company_identifications PRIMARY KEY (id)
);

CREATE TABLE company_addresses (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    address_type VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    administrative_area VARCHAR(120),
    city VARCHAR(120) NOT NULL,
    postal_code VARCHAR(20),
    address_line_1 VARCHAR(250) NOT NULL,
    address_line_2 VARCHAR(250),
    address_line_3 VARCHAR(250),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_company_addresses PRIMARY KEY (id)
);

CREATE TABLE branches (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_code VARCHAR(30) NOT NULL,
    name VARCHAR(160) NOT NULL,
    branch_type VARCHAR(30) NOT NULL,
    timezone VARCHAR(80),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_branches PRIMARY KEY (id)
);

CREATE TABLE branch_addresses (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    branch_id BIGINT NOT NULL,
    address_type VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    administrative_area VARCHAR(120),
    city VARCHAR(120) NOT NULL,
    postal_code VARCHAR(20),
    address_line_1 VARCHAR(250) NOT NULL,
    address_line_2 VARCHAR(250),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_branch_addresses PRIMARY KEY (id)
);

CREATE TABLE organizational_units (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    parent_unit_id BIGINT,
    unit_code VARCHAR(30) NOT NULL,
    name VARCHAR(160) NOT NULL,
    unit_type VARCHAR(40) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_organizational_units PRIMARY KEY (id)
);

CREATE TABLE cost_centers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    parent_cost_center_id BIGINT,
    cost_center_code VARCHAR(30) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    valid_during DATERANGE,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_cost_centers PRIMARY KEY (id)
);

CREATE TABLE company_contacts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    contact_name VARCHAR(160) NOT NULL,
    contact_role VARCHAR(80),
    email VARCHAR(254),
    phone_country_code VARCHAR(5),
    phone_number VARCHAR(30),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_company_contacts PRIMARY KEY (id)
);

CREATE TABLE fiscal_periods (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    fiscal_year SMALLINT NOT NULL,
    period_number SMALLINT NOT NULL,
    period_name VARCHAR(50) NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_fiscal_periods PRIMARY KEY (id)
);

CREATE TABLE company_memberships (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    tenant_membership_id UUID NOT NULL,
    membership_status VARCHAR(20) NOT NULL,
    valid_from TIMESTAMPTZ NOT NULL,
    valid_until TIMESTAMPTZ,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_company_memberships PRIMARY KEY (id)
);

CREATE TABLE branch_assignments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    company_membership_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    valid_from TIMESTAMPTZ NOT NULL,
    valid_until TIMESTAMPTZ,
    assignment_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_branch_assignments PRIMARY KEY (id)
);

CREATE TABLE warehouse_assignments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    company_membership_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    valid_from TIMESTAMPTZ NOT NULL,
    valid_until TIMESTAMPTZ,
    assignment_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_warehouse_assignments PRIMARY KEY (id)
);

CREATE TABLE operational_role_scopes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    platform_role_id UUID NOT NULL,
    company_id BIGINT,
    branch_id BIGINT,
    warehouse_id BIGINT,
    scope_type VARCHAR(30) NOT NULL,
    valid_from TIMESTAMPTZ NOT NULL,
    valid_until TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_operational_role_scopes PRIMARY KEY (id)
);

CREATE TABLE categories (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    parent_category_id BIGINT,
    category_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    category_type VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_categories PRIMARY KEY (id)
);

CREATE TABLE brands (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    brand_code VARCHAR(40),
    name VARCHAR(160) NOT NULL,
    description TEXT,
    website_url TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_brands PRIMARY KEY (id)
);

CREATE TABLE units_of_measure (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    unit_code VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    dimension VARCHAR(30) NOT NULL,
    decimal_precision SMALLINT NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_units_of_measure PRIMARY KEY (id)
);

CREATE TABLE unit_conversions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    from_unit_id BIGINT NOT NULL,
    to_unit_id BIGINT NOT NULL,
    conversion_factor NUMERIC(20, 10) NOT NULL,
    valid_during DATERANGE,
    is_exact BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_unit_conversions PRIMARY KEY (id)
);

CREATE TABLE products (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT,
    product_code VARCHAR(60) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    product_type VARCHAR(30) NOT NULL,
    brand_id BIGINT,
    base_unit_id BIGINT NOT NULL,
    sales_unit_id BIGINT,
    purchase_unit_id BIGINT,
    is_stockable BOOLEAN NOT NULL DEFAULT true,
    is_sellable BOOLEAN NOT NULL DEFAULT true,
    is_purchasable BOOLEAN NOT NULL DEFAULT true,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_products PRIMARY KEY (id)
);

CREATE TABLE product_variants (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    variant_code VARCHAR(60) NOT NULL,
    sku VARCHAR(80) NOT NULL,
    name VARCHAR(160) NOT NULL,
    barcode VARCHAR(100),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_variants PRIMARY KEY (id)
);

CREATE TABLE product_categories (
    tenant_id UUID NOT NULL,
    product_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_categories PRIMARY KEY (tenant_id, product_id, category_id)
);

CREATE TABLE product_barcodes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    barcode_type VARCHAR(30) NOT NULL,
    barcode_value VARCHAR(100) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_barcodes PRIMARY KEY (id)
);

CREATE TABLE product_images (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    storage_provider VARCHAR(40) NOT NULL,
    storage_key TEXT NOT NULL,
    media_type VARCHAR(100) NOT NULL,
    file_name VARCHAR(255),
    file_size_bytes BIGINT,
    display_order INTEGER NOT NULL DEFAULT 0,
    alt_text VARCHAR(250),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_images PRIMARY KEY (id)
);

CREATE TABLE services (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    service_code VARCHAR(60) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    unit_of_measure_id BIGINT NOT NULL,
    default_duration_minutes INTEGER,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_services PRIMARY KEY (id)
);

CREATE TABLE product_prices (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    currency_code CHAR(3) NOT NULL,
    price_type VARCHAR(30) NOT NULL,
    unit_price NUMERIC(20, 6) NOT NULL,
    valid_during DATERANGE NOT NULL,
    minimum_quantity NUMERIC(20, 6),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_prices PRIMARY KEY (id)
);

CREATE TABLE price_lists (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT,
    price_list_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    valid_during DATERANGE,
    is_default BOOLEAN NOT NULL DEFAULT false,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_price_lists PRIMARY KEY (id)
);

CREATE TABLE price_list_items (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    price_list_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    unit_of_measure_id BIGINT,
    unit_price NUMERIC(20, 6) NOT NULL,
    minimum_quantity NUMERIC(20, 6) NOT NULL DEFAULT 1,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_price_list_items PRIMARY KEY (id)
);

CREATE TABLE product_attributes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    attribute_code VARCHAR(50) NOT NULL,
    name VARCHAR(120) NOT NULL,
    data_type VARCHAR(20) NOT NULL,
    unit_of_measure_id BIGINT,
    is_required BOOLEAN NOT NULL DEFAULT false,
    is_variant_defining BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_attributes PRIMARY KEY (id)
);

CREATE TABLE product_attribute_values (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    product_attribute_id BIGINT NOT NULL,
    value_text TEXT,
    value_numeric NUMERIC(20, 6),
    value_boolean BOOLEAN,
    value_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_product_attribute_values PRIMARY KEY (id)
);

CREATE TABLE business_partners (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT,
    partner_code VARCHAR(60) NOT NULL,
    party_type VARCHAR(20) NOT NULL,
    legal_name VARCHAR(250),
    given_name VARCHAR(100),
    middle_name VARCHAR(100),
    family_name VARCHAR(100),
    second_family_name VARCHAR(100),
    trade_name VARCHAR(250),
    country_code CHAR(2),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_business_partners PRIMARY KEY (id)
);

CREATE TABLE partner_roles (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    role_code VARCHAR(20) NOT NULL,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_roles PRIMARY KEY (id)
);

CREATE TABLE partner_identifications (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    country_code CHAR(2) NOT NULL,
    identification_type VARCHAR(40) NOT NULL,
    identification_number VARCHAR(80) NOT NULL,
    check_digit VARCHAR(5),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_identifications PRIMARY KEY (id)
);

CREATE TABLE partner_contacts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    contact_name VARCHAR(160) NOT NULL,
    job_title VARCHAR(100),
    email VARCHAR(254),
    phone_country_code VARCHAR(5),
    phone_number VARCHAR(30),
    contact_type VARCHAR(30),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_contacts PRIMARY KEY (id)
);

CREATE TABLE partner_addresses (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    address_type VARCHAR(30) NOT NULL,
    country_code CHAR(2) NOT NULL,
    administrative_area VARCHAR(120),
    city VARCHAR(120) NOT NULL,
    postal_code VARCHAR(20),
    address_line_1 VARCHAR(250) NOT NULL,
    address_line_2 VARCHAR(250),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_addresses PRIMARY KEY (id)
);

CREATE TABLE customer_profiles (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    credit_limit NUMERIC(20, 6),
    credit_currency_code CHAR(3),
    credit_days SMALLINT,
    default_price_list_id BIGINT,
    customer_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_customer_profiles PRIMARY KEY (id)
);

CREATE TABLE supplier_profiles (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    default_currency_code CHAR(3),
    default_lead_time_days INTEGER,
    supplier_rating NUMERIC(5, 2),
    supplier_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_supplier_profiles PRIMARY KEY (id)
);

CREATE TABLE partner_payment_terms (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    transaction_direction VARCHAR(20) NOT NULL,
    payment_method_code VARCHAR(30),
    due_days INTEGER NOT NULL DEFAULT 0,
    discount_days INTEGER,
    discount_percentage NUMERIC(7, 4),
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_payment_terms PRIMARY KEY (id)
);

CREATE TABLE partner_bank_accounts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT NOT NULL,
    country_code CHAR(2) NOT NULL,
    bank_name VARCHAR(160),
    bank_code VARCHAR(40),
    account_type VARCHAR(30) NOT NULL,
    account_number_encrypted BYTEA,
    currency_code CHAR(3),
    account_holder_name VARCHAR(200),
    is_primary BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_partner_bank_accounts PRIMARY KEY (id)
);

CREATE TABLE tax_categories (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    country_code CHAR(2) NOT NULL,
    category_code VARCHAR(40) NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_tax_categories PRIMARY KEY (id)
);

CREATE TABLE taxes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    tax_category_id BIGINT NOT NULL,
    tax_code VARCHAR(40) NOT NULL,
    name VARCHAR(120) NOT NULL,
    tax_type VARCHAR(30) NOT NULL,
    calculation_method VARCHAR(30) NOT NULL,
    is_inclusive BOOLEAN NOT NULL DEFAULT false,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_taxes PRIMARY KEY (id)
);

CREATE TABLE tax_rates (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    tax_id BIGINT NOT NULL,
    rate NUMERIC(12, 8) NOT NULL,
    valid_during DATERANGE NOT NULL,
    jurisdiction_id BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_tax_rates PRIMARY KEY (id)
);

CREATE TABLE tax_jurisdictions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    country_code CHAR(2) NOT NULL,
    jurisdiction_code VARCHAR(50) NOT NULL,
    name VARCHAR(160) NOT NULL,
    parent_jurisdiction_id BIGINT,
    jurisdiction_type VARCHAR(30) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_tax_jurisdictions PRIMARY KEY (id)
);

CREATE TABLE tax_exemptions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    business_partner_id BIGINT,
    tax_id BIGINT NOT NULL,
    exemption_code VARCHAR(60) NOT NULL,
    reference_number VARCHAR(100),
    valid_during DATERANGE NOT NULL,
    supporting_document_key TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_tax_exemptions PRIMARY KEY (id)
);

CREATE TABLE tax_document_rules (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    country_code CHAR(2) NOT NULL,
    document_type_code VARCHAR(40) NOT NULL,
    tax_id BIGINT NOT NULL,
    rule_code VARCHAR(50) NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT false,
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_tax_document_rules PRIMARY KEY (id)
);

CREATE TABLE withholding_types (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    country_code CHAR(2) NOT NULL,
    withholding_code VARCHAR(40) NOT NULL,
    name VARCHAR(120) NOT NULL,
    calculation_base VARCHAR(30) NOT NULL,
    default_rate NUMERIC(12, 8),
    valid_during DATERANGE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_withholding_types PRIMARY KEY (id)
);

CREATE TABLE sales_quotes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    quote_number VARCHAR(60) NOT NULL,
    series_code VARCHAR(30),
    issued_on DATE NOT NULL,
    expires_on DATE,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    subtotal NUMERIC(20, 6) NOT NULL,
    discount_total NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    notes TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_quotes PRIMARY KEY (id)
);

CREATE TABLE sales_quote_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_quote_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    product_variant_id BIGINT,
    service_id BIGINT,
    item_code_snapshot VARCHAR(80),
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    unit_symbol_snapshot VARCHAR(20),
    unit_price NUMERIC(20, 6) NOT NULL,
    discount_amount NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_quote_lines PRIMARY KEY (id)
);

CREATE TABLE sales_orders (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    sales_quote_id BIGINT,
    order_number VARCHAR(60) NOT NULL,
    ordered_at TIMESTAMPTZ NOT NULL,
    requested_delivery_date DATE,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    subtotal NUMERIC(20, 6) NOT NULL,
    discount_total NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_orders PRIMARY KEY (id)
);

CREATE TABLE sales_order_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_order_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    product_variant_id BIGINT,
    service_id BIGINT,
    item_code_snapshot VARCHAR(80),
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    unit_symbol_snapshot VARCHAR(20),
    unit_price NUMERIC(20, 6) NOT NULL,
    discount_amount NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_order_lines PRIMARY KEY (id)
);

CREATE TABLE sales_deliveries (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    sales_order_id BIGINT,
    delivery_number VARCHAR(60) NOT NULL,
    delivered_at TIMESTAMPTZ,
    delivery_address_snapshot TEXT,
    carrier_name VARCHAR(120),
    tracking_reference VARCHAR(120),
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_deliveries PRIMARY KEY (id)
);

CREATE TABLE sales_delivery_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_delivery_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    sales_order_line_id BIGINT,
    product_id BIGINT,
    product_variant_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity_ordered NUMERIC(20, 6),
    quantity_delivered NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    warehouse_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_delivery_lines PRIMARY KEY (id)
);

CREATE TABLE sales_invoices (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    sales_order_id BIGINT,
    sales_delivery_id BIGINT,
    invoice_number VARCHAR(60) NOT NULL,
    series_code VARCHAR(30),
    issued_at TIMESTAMPTZ NOT NULL,
    due_on DATE,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    customer_name_snapshot VARCHAR(250) NOT NULL,
    customer_identification_snapshot VARCHAR(100),
    customer_address_snapshot TEXT,
    subtotal NUMERIC(20, 6) NOT NULL,
    discount_total NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_invoices PRIMARY KEY (id)
);

CREATE TABLE sales_invoice_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_invoice_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    product_variant_id BIGINT,
    service_id BIGINT,
    item_code_snapshot VARCHAR(80),
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    unit_symbol_snapshot VARCHAR(20),
    unit_price NUMERIC(20, 6) NOT NULL,
    discount_amount NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_invoice_lines PRIMARY KEY (id)
);

CREATE TABLE sales_credit_notes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    sales_invoice_id BIGINT NOT NULL,
    credit_note_number VARCHAR(60) NOT NULL,
    series_code VARCHAR(30),
    issued_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    subtotal NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    reason_description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_credit_notes PRIMARY KEY (id)
);

CREATE TABLE sales_credit_note_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_credit_note_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    sales_invoice_line_id BIGINT,
    product_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_price NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_credit_note_lines PRIMARY KEY (id)
);

CREATE TABLE sales_debit_notes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    sales_invoice_id BIGINT NOT NULL,
    debit_note_number VARCHAR(60) NOT NULL,
    series_code VARCHAR(30),
    issued_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    subtotal NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    reason_description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_debit_notes PRIMARY KEY (id)
);

CREATE TABLE sales_debit_note_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_debit_note_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    sales_invoice_line_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_price NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_debit_note_lines PRIMARY KEY (id)
);

CREATE TABLE sales_returns (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    customer_id BIGINT NOT NULL,
    sales_invoice_id BIGINT,
    return_number VARCHAR(60) NOT NULL,
    returned_at TIMESTAMPTZ NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    reason_description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_returns PRIMARY KEY (id)
);

CREATE TABLE sales_return_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_return_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    sales_invoice_line_id BIGINT,
    product_id BIGINT,
    product_variant_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    warehouse_id BIGINT,
    condition_code VARCHAR(30),
    disposition VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_return_lines PRIMARY KEY (id)
);

CREATE TABLE sales_document_status_history (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_type VARCHAR(30) NOT NULL,
    document_id BIGINT NOT NULL,
    previous_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    changed_by_user_id UUID,
    reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_document_status_history PRIMARY KEY (id)
);

CREATE TABLE purchase_requests (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    request_number VARCHAR(60) NOT NULL,
    requested_by_user_id UUID,
    requested_at TIMESTAMPTZ NOT NULL,
    required_on DATE,
    cost_center_id BIGINT,
    justification TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_requests PRIMARY KEY (id)
);

CREATE TABLE purchase_request_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_request_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    service_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    estimated_unit_price NUMERIC(20, 6),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_request_lines PRIMARY KEY (id)
);

CREATE TABLE purchase_orders (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    supplier_id BIGINT NOT NULL,
    purchase_request_id BIGINT,
    order_number VARCHAR(60) NOT NULL,
    ordered_at TIMESTAMPTZ NOT NULL,
    expected_delivery_on DATE,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    subtotal NUMERIC(20, 6) NOT NULL,
    discount_total NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_orders PRIMARY KEY (id)
);

CREATE TABLE purchase_order_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_order_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    product_variant_id BIGINT,
    service_id BIGINT,
    item_code_snapshot VARCHAR(80),
    description_snapshot TEXT NOT NULL,
    quantity_ordered NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    unit_price NUMERIC(20, 6) NOT NULL,
    discount_amount NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_order_lines PRIMARY KEY (id)
);

CREATE TABLE purchase_receipts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    supplier_id BIGINT NOT NULL,
    purchase_order_id BIGINT,
    receipt_number VARCHAR(60) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL,
    warehouse_id BIGINT NOT NULL,
    supplier_delivery_reference VARCHAR(100),
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_receipts PRIMARY KEY (id)
);

CREATE TABLE purchase_receipt_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_receipt_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    purchase_order_line_id BIGINT,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity_received NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_receipt_lines PRIMARY KEY (id)
);

CREATE TABLE purchase_invoices (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    supplier_id BIGINT NOT NULL,
    purchase_order_id BIGINT,
    purchase_receipt_id BIGINT,
    supplier_invoice_number VARCHAR(80) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL,
    issued_on DATE,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    supplier_name_snapshot VARCHAR(250) NOT NULL,
    supplier_identification_snapshot VARCHAR(100),
    subtotal NUMERIC(20, 6) NOT NULL,
    discount_total NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_invoices PRIMARY KEY (id)
);

CREATE TABLE purchase_invoice_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_invoice_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT,
    product_variant_id BIGINT,
    service_id BIGINT,
    item_code_snapshot VARCHAR(80),
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT,
    unit_price NUMERIC(20, 6) NOT NULL,
    discount_amount NUMERIC(20, 6) NOT NULL,
    line_subtotal NUMERIC(20, 6) NOT NULL,
    line_tax_total NUMERIC(20, 6) NOT NULL,
    line_total NUMERIC(20, 6) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_invoice_lines PRIMARY KEY (id)
);

CREATE TABLE purchase_debit_notes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    purchase_invoice_id BIGINT NOT NULL,
    debit_note_number VARCHAR(60) NOT NULL,
    issued_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    subtotal NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_debit_notes PRIMARY KEY (id)
);

CREATE TABLE purchase_credit_notes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    purchase_invoice_id BIGINT NOT NULL,
    credit_note_number VARCHAR(60) NOT NULL,
    issued_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    subtotal NUMERIC(20, 6) NOT NULL,
    tax_total NUMERIC(20, 6) NOT NULL,
    grand_total NUMERIC(20, 6) NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_credit_notes PRIMARY KEY (id)
);

CREATE TABLE purchase_returns (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    purchase_invoice_id BIGINT,
    return_number VARCHAR(60) NOT NULL,
    returned_at TIMESTAMPTZ NOT NULL,
    warehouse_id BIGINT NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_returns PRIMARY KEY (id)
);

CREATE TABLE purchase_return_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_return_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    purchase_invoice_line_id BIGINT,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    description_snapshot TEXT NOT NULL,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT NOT NULL,
    condition_code VARCHAR(30),
    disposition VARCHAR(30),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_return_lines PRIMARY KEY (id)
);

CREATE TABLE purchase_document_status_history (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_type VARCHAR(30) NOT NULL,
    document_id BIGINT NOT NULL,
    previous_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    changed_by_user_id UUID,
    reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_document_status_history PRIMARY KEY (id)
);

CREATE TABLE warehouses (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    warehouse_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    warehouse_type VARCHAR(30) NOT NULL,
    address_id BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_warehouses PRIMARY KEY (id)
);

CREATE TABLE warehouse_locations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    warehouse_id BIGINT NOT NULL,
    parent_location_id BIGINT,
    location_code VARCHAR(60) NOT NULL,
    name VARCHAR(120),
    location_type VARCHAR(30) NOT NULL,
    is_pickable BOOLEAN NOT NULL DEFAULT true,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_warehouse_locations PRIMARY KEY (id)
);

CREATE TABLE stock_movements (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    movement_number VARCHAR(60) NOT NULL,
    movement_type VARCHAR(30) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    source_document_type VARCHAR(40),
    source_document_id BIGINT,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_movements PRIMARY KEY (id)
);

CREATE TABLE stock_movement_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    stock_movement_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    quantity NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT NOT NULL,
    quantity_base NUMERIC(20, 6) NOT NULL,
    unit_cost NUMERIC(20, 6),
    total_cost NUMERIC(20, 6),
    source_location_id BIGINT,
    destination_location_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_movement_lines PRIMARY KEY (id)
);

CREATE TABLE stock_transfers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    transfer_number VARCHAR(60) NOT NULL,
    source_warehouse_id BIGINT NOT NULL,
    destination_warehouse_id BIGINT NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL,
    shipped_at TIMESTAMPTZ,
    received_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_transfers PRIMARY KEY (id)
);

CREATE TABLE stock_transfer_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    stock_transfer_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    quantity_requested NUMERIC(20, 6) NOT NULL,
    quantity_shipped NUMERIC(20, 6),
    quantity_received NUMERIC(20, 6),
    unit_of_measure_id BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_transfer_lines PRIMARY KEY (id)
);

CREATE TABLE stock_adjustments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    adjustment_number VARCHAR(60) NOT NULL,
    adjustment_type VARCHAR(30) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    status VARCHAR(20) NOT NULL,
    approved_by_user_id UUID,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_adjustments PRIMARY KEY (id)
);

CREATE TABLE stock_adjustment_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    stock_adjustment_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    quantity_delta NUMERIC(20, 6) NOT NULL,
    unit_of_measure_id BIGINT NOT NULL,
    unit_cost NUMERIC(20, 6),
    reason_detail TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_adjustment_lines PRIMARY KEY (id)
);

CREATE TABLE stock_reservations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    source_document_type VARCHAR(40) NOT NULL,
    source_document_id BIGINT NOT NULL,
    quantity_reserved NUMERIC(20, 6) NOT NULL,
    reserved_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_reservations PRIMARY KEY (id)
);

CREATE TABLE stock_lots (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    lot_number VARCHAR(100) NOT NULL,
    manufactured_on DATE,
    expires_on DATE,
    supplier_id BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_lots PRIMARY KEY (id)
);

CREATE TABLE stock_serial_numbers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    serial_number VARCHAR(120) NOT NULL,
    lot_id BIGINT,
    current_warehouse_id BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_serial_numbers PRIMARY KEY (id)
);

CREATE TABLE stock_counts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    count_number VARCHAR(60) NOT NULL,
    scheduled_at TIMESTAMPTZ,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    count_type VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_by_user_id UUID,
    approved_by_user_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_counts PRIMARY KEY (id)
);

CREATE TABLE stock_count_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    stock_count_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    system_quantity NUMERIC(20, 6) NOT NULL,
    counted_quantity NUMERIC(20, 6),
    unit_of_measure_id BIGINT NOT NULL,
    variance_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_count_lines PRIMARY KEY (id)
);

CREATE TABLE stock_cost_layers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    source_movement_line_id BIGINT NOT NULL,
    received_at TIMESTAMPTZ NOT NULL,
    quantity_in NUMERIC(20, 6) NOT NULL,
    quantity_remaining NUMERIC(20, 6) NOT NULL,
    unit_cost NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_cost_layers PRIMARY KEY (id)
);

CREATE TABLE stock_balances (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    warehouse_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    product_variant_id BIGINT,
    quantity_on_hand NUMERIC(20, 6) NOT NULL,
    quantity_reserved NUMERIC(20, 6) NOT NULL,
    quantity_available NUMERIC(20, 6) NOT NULL,
    calculated_at TIMESTAMPTZ NOT NULL,
    version BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_stock_balances PRIMARY KEY (id)
);

CREATE TABLE receivables (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    source_document_type VARCHAR(40) NOT NULL,
    source_document_id BIGINT NOT NULL,
    receivable_number VARCHAR(60) NOT NULL,
    issued_on DATE NOT NULL,
    due_on DATE NOT NULL,
    currency_code CHAR(3) NOT NULL,
    original_amount NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_receivables PRIMARY KEY (id)
);

CREATE TABLE receivable_installments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    receivable_id BIGINT NOT NULL,
    installment_number SMALLINT NOT NULL,
    due_on DATE NOT NULL,
    installment_amount NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_receivable_installments PRIMARY KEY (id)
);

CREATE TABLE customer_payments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    payment_number VARCHAR(60) NOT NULL,
    received_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    amount_received NUMERIC(20, 6) NOT NULL,
    financial_account_id BIGINT,
    reference_number VARCHAR(120),
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_customer_payments PRIMARY KEY (id)
);

CREATE TABLE customer_payment_allocations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    customer_payment_id BIGINT NOT NULL,
    receivable_id BIGINT NOT NULL,
    receivable_installment_id BIGINT,
    allocated_amount NUMERIC(20, 6) NOT NULL,
    allocated_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_customer_payment_allocations PRIMARY KEY (id)
);

CREATE TABLE customer_payment_methods (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    customer_payment_id BIGINT NOT NULL,
    payment_method_code VARCHAR(30) NOT NULL,
    amount NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    financial_account_id BIGINT,
    provider_reference VARCHAR(120),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_customer_payment_methods PRIMARY KEY (id)
);

CREATE TABLE receivable_adjustments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    receivable_id BIGINT NOT NULL,
    adjustment_number VARCHAR(60) NOT NULL,
    adjustment_type VARCHAR(30) NOT NULL,
    adjustment_amount NUMERIC(20, 6) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_receivable_adjustments PRIMARY KEY (id)
);

CREATE TABLE customer_credit_limits (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    credit_limit NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    valid_during DATERANGE NOT NULL,
    approved_by_user_id UUID,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_customer_credit_limits PRIMARY KEY (id)
);

CREATE TABLE payables (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    source_document_type VARCHAR(40) NOT NULL,
    source_document_id BIGINT NOT NULL,
    payable_number VARCHAR(60) NOT NULL,
    issued_on DATE NOT NULL,
    due_on DATE NOT NULL,
    currency_code CHAR(3) NOT NULL,
    original_amount NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_payables PRIMARY KEY (id)
);

CREATE TABLE payable_installments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    payable_id BIGINT NOT NULL,
    installment_number SMALLINT NOT NULL,
    due_on DATE NOT NULL,
    installment_amount NUMERIC(20, 6) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_payable_installments PRIMARY KEY (id)
);

CREATE TABLE supplier_payments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    payment_number VARCHAR(60) NOT NULL,
    paid_at TIMESTAMPTZ NOT NULL,
    currency_code CHAR(3) NOT NULL,
    amount_paid NUMERIC(20, 6) NOT NULL,
    financial_account_id BIGINT,
    reference_number VARCHAR(120),
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_supplier_payments PRIMARY KEY (id)
);

CREATE TABLE supplier_payment_allocations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    supplier_payment_id BIGINT NOT NULL,
    payable_id BIGINT NOT NULL,
    payable_installment_id BIGINT,
    allocated_amount NUMERIC(20, 6) NOT NULL,
    allocated_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_supplier_payment_allocations PRIMARY KEY (id)
);

CREATE TABLE payable_adjustments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    payable_id BIGINT NOT NULL,
    adjustment_number VARCHAR(60) NOT NULL,
    adjustment_type VARCHAR(30) NOT NULL,
    adjustment_amount NUMERIC(20, 6) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    reason_code VARCHAR(40) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_payable_adjustments PRIMARY KEY (id)
);

CREATE TABLE financial_accounts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    account_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    account_type VARCHAR(30) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_financial_accounts PRIMARY KEY (id)
);

CREATE TABLE bank_accounts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    financial_account_id BIGINT NOT NULL,
    bank_name VARCHAR(160) NOT NULL,
    bank_code VARCHAR(40),
    account_type VARCHAR(30) NOT NULL,
    account_number_encrypted BYTEA,
    account_holder_name VARCHAR(200),
    branch_name VARCHAR(120),
    iban VARCHAR(34),
    swift_bic VARCHAR(11),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_bank_accounts PRIMARY KEY (id)
);

CREATE TABLE cash_registers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT NOT NULL,
    financial_account_id BIGINT,
    register_code VARCHAR(40) NOT NULL,
    name VARCHAR(120) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_cash_registers PRIMARY KEY (id)
);

CREATE TABLE cash_sessions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    cash_register_id BIGINT NOT NULL,
    opened_by_user_id UUID NOT NULL,
    opened_at TIMESTAMPTZ NOT NULL,
    opening_amount NUMERIC(20, 6) NOT NULL,
    closed_by_user_id UUID,
    closed_at TIMESTAMPTZ,
    counted_amount NUMERIC(20, 6),
    expected_amount NUMERIC(20, 6),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_cash_sessions PRIMARY KEY (id)
);

CREATE TABLE cash_transactions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    cash_register_id BIGINT NOT NULL,
    cash_session_id BIGINT,
    transaction_number VARCHAR(60) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    amount NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    source_document_type VARCHAR(40),
    source_document_id BIGINT,
    description TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_cash_transactions PRIMARY KEY (id)
);

CREATE TABLE bank_transactions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    bank_account_id BIGINT NOT NULL,
    external_reference VARCHAR(120),
    transaction_date DATE NOT NULL,
    value_date DATE,
    description TEXT,
    amount NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    balance_after NUMERIC(20, 6),
    reconciliation_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_bank_transactions PRIMARY KEY (id)
);

CREATE TABLE bank_reconciliations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    bank_account_id BIGINT NOT NULL,
    reconciliation_number VARCHAR(60) NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    statement_opening_balance NUMERIC(20, 6) NOT NULL,
    statement_closing_balance NUMERIC(20, 6) NOT NULL,
    completed_at TIMESTAMPTZ,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_bank_reconciliations PRIMARY KEY (id)
);

CREATE TABLE bank_reconciliation_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    bank_reconciliation_id BIGINT NOT NULL,
    bank_transaction_id BIGINT,
    cash_transaction_id BIGINT,
    line_type VARCHAR(30) NOT NULL,
    amount NUMERIC(20, 6) NOT NULL,
    matched_at TIMESTAMPTZ,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_bank_reconciliation_lines PRIMARY KEY (id)
);

CREATE TABLE payment_transactions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    payment_direction VARCHAR(20) NOT NULL,
    payment_method_code VARCHAR(30) NOT NULL,
    provider_code VARCHAR(50),
    provider_transaction_id VARCHAR(150),
    amount NUMERIC(20, 6) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL,
    processed_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL,
    failure_code VARCHAR(80),
    failure_message TEXT,
    source_reference_type VARCHAR(40),
    source_reference_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_payment_transactions PRIMARY KEY (id)
);

CREATE TABLE financial_transfers (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    transfer_number VARCHAR(60) NOT NULL,
    source_financial_account_id BIGINT NOT NULL,
    destination_financial_account_id BIGINT NOT NULL,
    currency_code CHAR(3) NOT NULL,
    amount NUMERIC(20, 6) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    transferred_at TIMESTAMPTZ NOT NULL,
    reference_number VARCHAR(120),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_financial_transfers PRIMARY KEY (id)
);

CREATE TABLE chart_of_accounts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    chart_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    country_code CHAR(2),
    accounting_standard VARCHAR(40),
    valid_during DATERANGE,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_chart_of_accounts PRIMARY KEY (id)
);

CREATE TABLE accounts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    chart_of_accounts_id BIGINT NOT NULL,
    parent_account_id BIGINT,
    account_code VARCHAR(40) NOT NULL,
    name VARCHAR(160) NOT NULL,
    account_nature VARCHAR(20) NOT NULL,
    account_type VARCHAR(30) NOT NULL,
    level SMALLINT NOT NULL,
    allows_posting BOOLEAN NOT NULL DEFAULT true,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounts PRIMARY KEY (id)
);

CREATE TABLE accounting_periods (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    fiscal_year SMALLINT NOT NULL,
    period_number SMALLINT NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_periods PRIMARY KEY (id)
);

CREATE TABLE accounting_journals (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    journal_code VARCHAR(30) NOT NULL,
    name VARCHAR(120) NOT NULL,
    journal_type VARCHAR(30) NOT NULL,
    default_numbering_sequence_id BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_journals PRIMARY KEY (id)
);

CREATE TABLE journal_entries (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    accounting_period_id BIGINT NOT NULL,
    accounting_journal_id BIGINT NOT NULL,
    entry_number VARCHAR(60) NOT NULL,
    entry_date DATE NOT NULL,
    posted_at TIMESTAMPTZ,
    description TEXT NOT NULL,
    source_type VARCHAR(40),
    source_id BIGINT,
    entry_status VARCHAR(20) NOT NULL,
    reversal_of_entry_id BIGINT,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_journal_entries PRIMARY KEY (id)
);

CREATE TABLE journal_entry_lines (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    journal_entry_id BIGINT NOT NULL,
    line_number INTEGER NOT NULL,
    account_id BIGINT NOT NULL,
    description TEXT,
    debit_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    credit_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    currency_code CHAR(3) NOT NULL,
    exchange_rate NUMERIC(20, 10),
    debit_base_amount NUMERIC(20, 6),
    credit_base_amount NUMERIC(20, 6),
    cost_center_id BIGINT,
    business_partner_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_journal_entry_lines PRIMARY KEY (id)
);

CREATE TABLE accounting_document_links (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    journal_entry_id BIGINT NOT NULL,
    document_type VARCHAR(40) NOT NULL,
    document_id BIGINT NOT NULL,
    link_role VARCHAR(30) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_document_links PRIMARY KEY (id)
);

CREATE TABLE accounting_closures (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    accounting_period_id BIGINT NOT NULL,
    closure_type VARCHAR(30) NOT NULL,
    started_at TIMESTAMPTZ NOT NULL,
    completed_at TIMESTAMPTZ,
    closed_by_user_id UUID,
    status VARCHAR(20) NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_closures PRIMARY KEY (id)
);

CREATE TABLE accounting_opening_balances (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    accounting_period_id BIGINT NOT NULL,
    account_id BIGINT NOT NULL,
    currency_code CHAR(3) NOT NULL,
    debit_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    credit_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    cost_center_id BIGINT,
    business_partner_id BIGINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_opening_balances PRIMARY KEY (id)
);

CREATE TABLE accounting_cost_allocations (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    journal_entry_line_id BIGINT NOT NULL,
    cost_center_id BIGINT NOT NULL,
    allocation_percentage NUMERIC(7, 4),
    allocated_amount NUMERIC(20, 6),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_cost_allocations PRIMARY KEY (id)
);

CREATE TABLE accounting_period_locks (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    accounting_period_id BIGINT NOT NULL,
    locked_at TIMESTAMPTZ NOT NULL,
    locked_by_user_id UUID NOT NULL,
    unlocked_at TIMESTAMPTZ,
    unlocked_by_user_id UUID,
    reason TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_accounting_period_locks PRIMARY KEY (id)
);

CREATE TABLE document_types (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT,
    document_type_code VARCHAR(40) NOT NULL,
    name VARCHAR(120) NOT NULL,
    document_domain VARCHAR(40) NOT NULL,
    requires_approval BOOLEAN NOT NULL DEFAULT false,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_document_types PRIMARY KEY (id)
);

CREATE TABLE document_sequences (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    branch_id BIGINT,
    document_type_id BIGINT NOT NULL,
    series_code VARCHAR(30) NOT NULL,
    next_value BIGINT NOT NULL,
    padding_length SMALLINT NOT NULL,
    prefix VARCHAR(30),
    suffix VARCHAR(30),
    valid_during DATERANGE,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_document_sequences PRIMARY KEY (id)
);

CREATE TABLE document_attachments (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_type VARCHAR(40) NOT NULL,
    document_id BIGINT NOT NULL,
    storage_provider VARCHAR(40) NOT NULL,
    storage_key TEXT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    media_type VARCHAR(100) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    checksum_sha256 CHAR(64),
    uploaded_at TIMESTAMPTZ NOT NULL,
    uploaded_by_user_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_document_attachments PRIMARY KEY (id)
);

CREATE TABLE document_versions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_attachment_id BIGINT NOT NULL,
    version_number INTEGER NOT NULL,
    storage_key TEXT NOT NULL,
    checksum_sha256 CHAR(64),
    file_size_bytes BIGINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    change_summary TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by_user_id UUID,
    CONSTRAINT pk_document_versions PRIMARY KEY (id)
);

CREATE TABLE document_approvals (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_type VARCHAR(40) NOT NULL,
    document_id BIGINT NOT NULL,
    approval_workflow_code VARCHAR(50),
    status VARCHAR(20) NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_document_approvals PRIMARY KEY (id)
);

CREATE TABLE document_approval_steps (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    document_approval_id BIGINT NOT NULL,
    step_number SMALLINT NOT NULL,
    approver_user_id UUID,
    approver_role_id UUID,
    decision VARCHAR(20),
    decided_at TIMESTAMPTZ,
    comments TEXT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_document_approval_steps PRIMARY KEY (id)
);

CREATE TABLE electronic_documents (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    company_id BIGINT NOT NULL,
    source_document_type VARCHAR(40) NOT NULL,
    source_document_id BIGINT NOT NULL,
    document_type_code VARCHAR(40) NOT NULL,
    electronic_document_number VARCHAR(100),
    country_code CHAR(2) NOT NULL,
    authority_code VARCHAR(60),
    provider_code VARCHAR(50),
    provider_document_id VARCHAR(150),
    issued_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL,
    last_submitted_at TIMESTAMPTZ,
    accepted_at TIMESTAMPTZ,
    rejected_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_electronic_documents PRIMARY KEY (id)
);

CREATE TABLE electronic_document_events (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    electronic_document_id BIGINT NOT NULL,
    event_code VARCHAR(60) NOT NULL,
    event_description TEXT,
    occurred_at TIMESTAMPTZ NOT NULL,
    source VARCHAR(40) NOT NULL,
    payload JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_electronic_document_events PRIMARY KEY (id)
);

CREATE TABLE electronic_document_transmissions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    electronic_document_id BIGINT NOT NULL,
    attempt_number INTEGER NOT NULL,
    provider_code VARCHAR(50) NOT NULL,
    requested_at TIMESTAMPTZ NOT NULL,
    completed_at TIMESTAMPTZ,
    http_status SMALLINT,
    provider_reference VARCHAR(150),
    status VARCHAR(30) NOT NULL,
    error_code VARCHAR(80),
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_electronic_document_transmissions PRIMARY KEY (id)
);

CREATE TABLE electronic_document_responses (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    electronic_document_transmission_id BIGINT NOT NULL,
    response_code VARCHAR(80),
    response_message TEXT,
    received_at TIMESTAMPTZ NOT NULL,
    accepted BOOLEAN,
    response_payload JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_electronic_document_responses PRIMARY KEY (id)
);

CREATE TABLE electronic_document_artifacts (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    electronic_document_id BIGINT NOT NULL,
    artifact_type VARCHAR(30) NOT NULL,
    storage_provider VARCHAR(40) NOT NULL,
    storage_key TEXT NOT NULL,
    media_type VARCHAR(100) NOT NULL,
    checksum_sha256 CHAR(64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_electronic_document_artifacts PRIMARY KEY (id)
);

CREATE TABLE report_definitions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    report_code VARCHAR(60) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    module_code VARCHAR(50) NOT NULL,
    query_key VARCHAR(120) NOT NULL,
    required_permission_code VARCHAR(100),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_report_definitions PRIMARY KEY (id)
);

CREATE TABLE report_parameters (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    report_definition_id BIGINT NOT NULL,
    parameter_code VARCHAR(60) NOT NULL,
    label VARCHAR(120) NOT NULL,
    data_type VARCHAR(20) NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT false,
    default_value TEXT,
    validation_rules JSONB,
    display_order SMALLINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_report_parameters PRIMARY KEY (id)
);

CREATE TABLE saved_reports (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    report_definition_id BIGINT NOT NULL,
    owner_user_id UUID NOT NULL,
    report_name VARCHAR(160) NOT NULL,
    parameters JSONB NOT NULL,
    sharing_scope VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_saved_reports PRIMARY KEY (id)
);

CREATE TABLE dashboard_definitions (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    dashboard_code VARCHAR(60) NOT NULL,
    name VARCHAR(160) NOT NULL,
    description TEXT,
    owner_user_id UUID,
    sharing_scope VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_dashboard_definitions PRIMARY KEY (id)
);

CREATE TABLE dashboard_widgets (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    dashboard_definition_id BIGINT NOT NULL,
    widget_code VARCHAR(60) NOT NULL,
    widget_type VARCHAR(40) NOT NULL,
    title VARCHAR(160),
    data_source_key VARCHAR(120) NOT NULL,
    layout_configuration JSONB NOT NULL,
    query_parameters JSONB,
    display_order SMALLINT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_dashboard_widgets PRIMARY KEY (id)
);

CREATE TABLE report_execution_history (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    report_definition_id BIGINT NOT NULL,
    saved_report_id BIGINT,
    executed_by_user_id UUID,
    started_at TIMESTAMPTZ NOT NULL,
    completed_at TIMESTAMPTZ,
    execution_status VARCHAR(20) NOT NULL,
    row_count BIGINT,
    duration_ms BIGINT,
    error_code VARCHAR(80),
    error_message TEXT,
    output_storage_key TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_report_execution_history PRIMARY KEY (id)
);

CREATE TABLE sales_invoice_line_taxes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    sales_invoice_line_id BIGINT NOT NULL,
    line_number SMALLINT NOT NULL,
    tax_id BIGINT,
    tax_code_snapshot VARCHAR(40) NOT NULL,
    tax_name_snapshot VARCHAR(120) NOT NULL,
    tax_rate_snapshot NUMERIC(12, 8) NOT NULL,
    taxable_base NUMERIC(20, 6) NOT NULL,
    tax_amount NUMERIC(20, 6) NOT NULL,
    jurisdiction_code_snapshot VARCHAR(50),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_sales_invoice_line_taxes PRIMARY KEY (id)
);

CREATE TABLE purchase_invoice_line_taxes (
    tenant_id UUID NOT NULL,
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    purchase_invoice_line_id BIGINT NOT NULL,
    line_number SMALLINT NOT NULL,
    tax_id BIGINT,
    tax_code_snapshot VARCHAR(40) NOT NULL,
    tax_name_snapshot VARCHAR(120) NOT NULL,
    tax_rate_snapshot NUMERIC(12, 8) NOT NULL,
    taxable_base NUMERIC(20, 6) NOT NULL,
    tax_amount NUMERIC(20, 6) NOT NULL,
    jurisdiction_code_snapshot VARCHAR(50),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by_user_id UUID,
    updated_by_user_id UUID,
    CONSTRAINT pk_purchase_invoice_line_taxes PRIMARY KEY (id)
);

-- Mantiene updated_at de forma uniforme en las tablas operativas.
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_companies_updated_at
BEFORE UPDATE ON companies
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_company_identifications_updated_at
BEFORE UPDATE ON company_identifications
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_company_addresses_updated_at
BEFORE UPDATE ON company_addresses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_branches_updated_at
BEFORE UPDATE ON branches
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_branch_addresses_updated_at
BEFORE UPDATE ON branch_addresses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_organizational_units_updated_at
BEFORE UPDATE ON organizational_units
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_cost_centers_updated_at
BEFORE UPDATE ON cost_centers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_company_contacts_updated_at
BEFORE UPDATE ON company_contacts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_fiscal_periods_updated_at
BEFORE UPDATE ON fiscal_periods
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_company_memberships_updated_at
BEFORE UPDATE ON company_memberships
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_branch_assignments_updated_at
BEFORE UPDATE ON branch_assignments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_warehouse_assignments_updated_at
BEFORE UPDATE ON warehouse_assignments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_operational_role_scopes_updated_at
BEFORE UPDATE ON operational_role_scopes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_categories_updated_at
BEFORE UPDATE ON categories
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_brands_updated_at
BEFORE UPDATE ON brands
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_units_of_measure_updated_at
BEFORE UPDATE ON units_of_measure
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_unit_conversions_updated_at
BEFORE UPDATE ON unit_conversions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_products_updated_at
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_variants_updated_at
BEFORE UPDATE ON product_variants
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_categories_updated_at
BEFORE UPDATE ON product_categories
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_barcodes_updated_at
BEFORE UPDATE ON product_barcodes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_images_updated_at
BEFORE UPDATE ON product_images
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_services_updated_at
BEFORE UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_prices_updated_at
BEFORE UPDATE ON product_prices
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_price_lists_updated_at
BEFORE UPDATE ON price_lists
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_price_list_items_updated_at
BEFORE UPDATE ON price_list_items
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_attributes_updated_at
BEFORE UPDATE ON product_attributes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_product_attribute_values_updated_at
BEFORE UPDATE ON product_attribute_values
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_business_partners_updated_at
BEFORE UPDATE ON business_partners
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_roles_updated_at
BEFORE UPDATE ON partner_roles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_identifications_updated_at
BEFORE UPDATE ON partner_identifications
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_contacts_updated_at
BEFORE UPDATE ON partner_contacts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_addresses_updated_at
BEFORE UPDATE ON partner_addresses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_customer_profiles_updated_at
BEFORE UPDATE ON customer_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_supplier_profiles_updated_at
BEFORE UPDATE ON supplier_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_payment_terms_updated_at
BEFORE UPDATE ON partner_payment_terms
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_partner_bank_accounts_updated_at
BEFORE UPDATE ON partner_bank_accounts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tax_categories_updated_at
BEFORE UPDATE ON tax_categories
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_taxes_updated_at
BEFORE UPDATE ON taxes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tax_rates_updated_at
BEFORE UPDATE ON tax_rates
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tax_jurisdictions_updated_at
BEFORE UPDATE ON tax_jurisdictions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tax_exemptions_updated_at
BEFORE UPDATE ON tax_exemptions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tax_document_rules_updated_at
BEFORE UPDATE ON tax_document_rules
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_withholding_types_updated_at
BEFORE UPDATE ON withholding_types
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_quotes_updated_at
BEFORE UPDATE ON sales_quotes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_quote_lines_updated_at
BEFORE UPDATE ON sales_quote_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_orders_updated_at
BEFORE UPDATE ON sales_orders
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_order_lines_updated_at
BEFORE UPDATE ON sales_order_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_deliveries_updated_at
BEFORE UPDATE ON sales_deliveries
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_delivery_lines_updated_at
BEFORE UPDATE ON sales_delivery_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_invoices_updated_at
BEFORE UPDATE ON sales_invoices
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_invoice_lines_updated_at
BEFORE UPDATE ON sales_invoice_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_credit_notes_updated_at
BEFORE UPDATE ON sales_credit_notes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_credit_note_lines_updated_at
BEFORE UPDATE ON sales_credit_note_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_debit_notes_updated_at
BEFORE UPDATE ON sales_debit_notes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_debit_note_lines_updated_at
BEFORE UPDATE ON sales_debit_note_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_returns_updated_at
BEFORE UPDATE ON sales_returns
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_return_lines_updated_at
BEFORE UPDATE ON sales_return_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_document_status_history_updated_at
BEFORE UPDATE ON sales_document_status_history
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_requests_updated_at
BEFORE UPDATE ON purchase_requests
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_request_lines_updated_at
BEFORE UPDATE ON purchase_request_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_orders_updated_at
BEFORE UPDATE ON purchase_orders
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_order_lines_updated_at
BEFORE UPDATE ON purchase_order_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_receipts_updated_at
BEFORE UPDATE ON purchase_receipts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_receipt_lines_updated_at
BEFORE UPDATE ON purchase_receipt_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_invoices_updated_at
BEFORE UPDATE ON purchase_invoices
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_invoice_lines_updated_at
BEFORE UPDATE ON purchase_invoice_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_debit_notes_updated_at
BEFORE UPDATE ON purchase_debit_notes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_credit_notes_updated_at
BEFORE UPDATE ON purchase_credit_notes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_returns_updated_at
BEFORE UPDATE ON purchase_returns
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_return_lines_updated_at
BEFORE UPDATE ON purchase_return_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_document_status_history_updated_at
BEFORE UPDATE ON purchase_document_status_history
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_warehouses_updated_at
BEFORE UPDATE ON warehouses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_warehouse_locations_updated_at
BEFORE UPDATE ON warehouse_locations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_movements_updated_at
BEFORE UPDATE ON stock_movements
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_movement_lines_updated_at
BEFORE UPDATE ON stock_movement_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_transfers_updated_at
BEFORE UPDATE ON stock_transfers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_transfer_lines_updated_at
BEFORE UPDATE ON stock_transfer_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_adjustments_updated_at
BEFORE UPDATE ON stock_adjustments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_adjustment_lines_updated_at
BEFORE UPDATE ON stock_adjustment_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_reservations_updated_at
BEFORE UPDATE ON stock_reservations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_lots_updated_at
BEFORE UPDATE ON stock_lots
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_serial_numbers_updated_at
BEFORE UPDATE ON stock_serial_numbers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_counts_updated_at
BEFORE UPDATE ON stock_counts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_count_lines_updated_at
BEFORE UPDATE ON stock_count_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_cost_layers_updated_at
BEFORE UPDATE ON stock_cost_layers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_stock_balances_updated_at
BEFORE UPDATE ON stock_balances
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_receivables_updated_at
BEFORE UPDATE ON receivables
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_receivable_installments_updated_at
BEFORE UPDATE ON receivable_installments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_customer_payments_updated_at
BEFORE UPDATE ON customer_payments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_customer_payment_allocations_updated_at
BEFORE UPDATE ON customer_payment_allocations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_customer_payment_methods_updated_at
BEFORE UPDATE ON customer_payment_methods
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_receivable_adjustments_updated_at
BEFORE UPDATE ON receivable_adjustments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_customer_credit_limits_updated_at
BEFORE UPDATE ON customer_credit_limits
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_payables_updated_at
BEFORE UPDATE ON payables
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_payable_installments_updated_at
BEFORE UPDATE ON payable_installments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_supplier_payments_updated_at
BEFORE UPDATE ON supplier_payments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_supplier_payment_allocations_updated_at
BEFORE UPDATE ON supplier_payment_allocations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_payable_adjustments_updated_at
BEFORE UPDATE ON payable_adjustments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_financial_accounts_updated_at
BEFORE UPDATE ON financial_accounts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bank_accounts_updated_at
BEFORE UPDATE ON bank_accounts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_cash_registers_updated_at
BEFORE UPDATE ON cash_registers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_cash_sessions_updated_at
BEFORE UPDATE ON cash_sessions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_cash_transactions_updated_at
BEFORE UPDATE ON cash_transactions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bank_transactions_updated_at
BEFORE UPDATE ON bank_transactions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bank_reconciliations_updated_at
BEFORE UPDATE ON bank_reconciliations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bank_reconciliation_lines_updated_at
BEFORE UPDATE ON bank_reconciliation_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_payment_transactions_updated_at
BEFORE UPDATE ON payment_transactions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_financial_transfers_updated_at
BEFORE UPDATE ON financial_transfers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_chart_of_accounts_updated_at
BEFORE UPDATE ON chart_of_accounts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounts_updated_at
BEFORE UPDATE ON accounts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_periods_updated_at
BEFORE UPDATE ON accounting_periods
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_journals_updated_at
BEFORE UPDATE ON accounting_journals
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_journal_entries_updated_at
BEFORE UPDATE ON journal_entries
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_journal_entry_lines_updated_at
BEFORE UPDATE ON journal_entry_lines
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_document_links_updated_at
BEFORE UPDATE ON accounting_document_links
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_closures_updated_at
BEFORE UPDATE ON accounting_closures
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_opening_balances_updated_at
BEFORE UPDATE ON accounting_opening_balances
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_cost_allocations_updated_at
BEFORE UPDATE ON accounting_cost_allocations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_accounting_period_locks_updated_at
BEFORE UPDATE ON accounting_period_locks
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_types_updated_at
BEFORE UPDATE ON document_types
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_sequences_updated_at
BEFORE UPDATE ON document_sequences
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_attachments_updated_at
BEFORE UPDATE ON document_attachments
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_versions_updated_at
BEFORE UPDATE ON document_versions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_approvals_updated_at
BEFORE UPDATE ON document_approvals
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_document_approval_steps_updated_at
BEFORE UPDATE ON document_approval_steps
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_electronic_documents_updated_at
BEFORE UPDATE ON electronic_documents
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_electronic_document_events_updated_at
BEFORE UPDATE ON electronic_document_events
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_electronic_document_transmissions_updated_at
BEFORE UPDATE ON electronic_document_transmissions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_electronic_document_responses_updated_at
BEFORE UPDATE ON electronic_document_responses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_electronic_document_artifacts_updated_at
BEFORE UPDATE ON electronic_document_artifacts
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_report_definitions_updated_at
BEFORE UPDATE ON report_definitions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_report_parameters_updated_at
BEFORE UPDATE ON report_parameters
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_saved_reports_updated_at
BEFORE UPDATE ON saved_reports
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_dashboard_definitions_updated_at
BEFORE UPDATE ON dashboard_definitions
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_dashboard_widgets_updated_at
BEFORE UPDATE ON dashboard_widgets
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_report_execution_history_updated_at
BEFORE UPDATE ON report_execution_history
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_sales_invoice_line_taxes_updated_at
BEFORE UPDATE ON sales_invoice_line_taxes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchase_invoice_line_taxes_updated_at
BEFORE UPDATE ON purchase_invoice_line_taxes
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Claves naturales y validaciones locales de bajo riesgo.
-- Las claves dependientes del alcance (tenant/company/serie) se documentan en README.
COMMIT;
