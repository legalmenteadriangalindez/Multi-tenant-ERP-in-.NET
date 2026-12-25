-- ============================================================================
-- ERP_SHARED_DB | Relaciones, claves candidatas e integridad adicional
-- PostgreSQL 15+ | Requiere 01_erp_shared_db_schema.sql previamente ejecutado.
--
-- Política conservadora de borrado: ON DELETE RESTRICT / ON UPDATE RESTRICT.
-- tenant_id y user_id son UUID originados en PLATFORM_DB; no existen FKs
-- convencionales entre bases de datos PostgreSQL independientes.
-- ============================================================================

BEGIN;
SET search_path TO public;

-- ERP_SHARED_DB
-- Migration 001: relaciones del dominio de organización empresarial.
-- PRECONDICIÓN: las tablas y columnas del diccionario ya existen.
-- ON DELETE/ON UPDATE RESTRICT son decisiones provisionales conservadoras;
-- deben revisarse antes de producción según la política de retención.

-- 1. Claves candidatas compuestas necesarias para FKs multi-tenant.
ALTER TABLE companies
    ADD CONSTRAINT uq_companies_tenant_id UNIQUE (tenant_id, id);

ALTER TABLE branches
    ADD CONSTRAINT uq_branches_tenant_id UNIQUE (tenant_id, id),
    ADD CONSTRAINT uq_branches_tenant_company_id UNIQUE (tenant_id, id, company_id);

ALTER TABLE organizational_units
    ADD CONSTRAINT uq_org_units_tenant_company_id
        UNIQUE (tenant_id, company_id, id);

ALTER TABLE cost_centers
    ADD CONSTRAINT uq_cost_centers_tenant_company_id
        UNIQUE (tenant_id, company_id, id);

ALTER TABLE company_memberships
    ADD CONSTRAINT uq_company_memberships_tenant_company_id
        UNIQUE (tenant_id, id, company_id);

-- 2. Relaciones de empresa.
ALTER TABLE company_identifications
    ADD CONSTRAINT fk_company_identifications_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE company_addresses
    ADD CONSTRAINT fk_company_addresses_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE branches
    ADD CONSTRAINT fk_branches_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE branch_addresses
    ADD CONSTRAINT fk_branch_addresses_branch
    FOREIGN KEY (tenant_id, branch_id)
    REFERENCES branches (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE organizational_units
    ADD CONSTRAINT fk_org_units_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_org_units_parent
    FOREIGN KEY (tenant_id, company_id, parent_unit_id)
    REFERENCES organizational_units (tenant_id, company_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cost_centers
    ADD CONSTRAINT fk_cost_centers_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_cost_centers_parent
    FOREIGN KEY (tenant_id, company_id, parent_cost_center_id)
    REFERENCES cost_centers (tenant_id, company_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE company_contacts
    ADD CONSTRAINT fk_company_contacts_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE fiscal_periods
    ADD CONSTRAINT fk_fiscal_periods_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT uq_fiscal_periods_company_year_number
    UNIQUE (tenant_id, company_id, fiscal_year, period_number),
    ADD CONSTRAINT ck_fiscal_periods_date_order
    CHECK (starts_on <= ends_on);

-- 3. Membresías de empresa.
ALTER TABLE company_memberships
    ADD CONSTRAINT fk_company_memberships_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT uq_company_memberships_company_external_membership
    UNIQUE (tenant_id, company_id, tenant_membership_id),
    ADD CONSTRAINT ck_company_memberships_validity
    CHECK (valid_until IS NULL OR valid_until > valid_from);

-- tenant_membership_id es un UUID administrado por PLATFORM_DB.
-- No se crea FK hacia PLATFORM_DB porque es otra base de datos.

-- 4. La asignación debe acreditar que la membresía y la sucursal
--    pertenecen a la misma empresa y al mismo tenant.
-- company_id ya existe como NOT NULL en el CREATE TABLE inicial.
ALTER TABLE branch_assignments
    ADD CONSTRAINT fk_branch_assignments_membership_company
    FOREIGN KEY (tenant_id, company_membership_id, company_id)
    REFERENCES company_memberships (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_branch_assignments_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT ck_branch_assignments_validity
    CHECK (valid_until IS NULL OR valid_until > valid_from);

-- 5. Índices para todas las FK creadas en esta migración.
CREATE INDEX idx_company_identifications_company
    ON company_identifications (tenant_id, company_id);

CREATE INDEX idx_company_addresses_company
    ON company_addresses (tenant_id, company_id);

CREATE INDEX idx_branches_company
    ON branches (tenant_id, company_id);

CREATE INDEX idx_branch_addresses_branch
    ON branch_addresses (tenant_id, branch_id);

CREATE INDEX idx_org_units_company
    ON organizational_units (tenant_id, company_id);

CREATE INDEX idx_org_units_parent
    ON organizational_units (tenant_id, company_id, parent_unit_id);

CREATE INDEX idx_cost_centers_company
    ON cost_centers (tenant_id, company_id);

CREATE INDEX idx_cost_centers_parent
    ON cost_centers (tenant_id, company_id, parent_cost_center_id);

CREATE INDEX idx_company_contacts_company
    ON company_contacts (tenant_id, company_id);

CREATE INDEX idx_fiscal_periods_company
    ON fiscal_periods (tenant_id, company_id);

CREATE INDEX idx_company_memberships_company
    ON company_memberships (tenant_id, company_id);

CREATE INDEX idx_branch_assignments_membership
    ON branch_assignments (tenant_id, company_membership_id, company_id);

CREATE INDEX idx_branch_assignments_branch
    ON branch_assignments (tenant_id, branch_id, company_id);
-- NOTAS PARA LA SIGUIENTE MIGRACIÓN:
-- * warehouse_assignments necesitará company_id para garantizar que
--   membresía y almacén pertenecen a la misma empresa; se formalizará
--   junto con warehouses en el dominio de inventario.
-- * operational_role_scopes queda pendiente de decidir si los roles
--   viven en PLATFORM_DB o si se replican como referencias operativas.
-- * No se definió aún si fiscal_periods y accounting_periods deben unificarse.


-- ERP_SHARED_DB
-- Migration 002: relaciones de los dominios restantes.
-- PRECONDICIÓN: las tablas/columnas del diccionario y la migración 001 existen.
-- IMPORTANTE: ON DELETE/ON UPDATE RESTRICT es provisional y debe validarse con retención/auditoría.
-- Esta migración no crea FKs para referencias polimórficas ni para UUID externos de PLATFORM_DB.

ALTER TABLE categories ADD CONSTRAINT uq_categories_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE brands ADD CONSTRAINT uq_brands_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE units_of_measure ADD CONSTRAINT uq_units_of_measure_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE products ADD CONSTRAINT uq_products_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE product_variants ADD CONSTRAINT uq_product_variants_tenant_product_id_id UNIQUE (tenant_id, product_id, id);
ALTER TABLE services ADD CONSTRAINT uq_services_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE product_attributes ADD CONSTRAINT uq_product_attributes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE price_lists ADD CONSTRAINT uq_price_lists_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE business_partners ADD CONSTRAINT uq_business_partners_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE tax_categories ADD CONSTRAINT uq_tax_categories_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE taxes ADD CONSTRAINT uq_taxes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE tax_jurisdictions ADD CONSTRAINT uq_tax_jurisdictions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_quotes ADD CONSTRAINT uq_sales_quotes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_orders ADD CONSTRAINT uq_sales_orders_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_order_lines ADD CONSTRAINT uq_sales_order_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_deliveries ADD CONSTRAINT uq_sales_deliveries_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_invoices ADD CONSTRAINT uq_sales_invoices_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_invoice_lines ADD CONSTRAINT uq_sales_invoice_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_credit_notes ADD CONSTRAINT uq_sales_credit_notes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_debit_notes ADD CONSTRAINT uq_sales_debit_notes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE sales_returns ADD CONSTRAINT uq_sales_returns_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_requests ADD CONSTRAINT uq_purchase_requests_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_orders ADD CONSTRAINT uq_purchase_orders_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_order_lines ADD CONSTRAINT uq_purchase_order_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_receipts ADD CONSTRAINT uq_purchase_receipts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_invoices ADD CONSTRAINT uq_purchase_invoices_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_invoice_lines ADD CONSTRAINT uq_purchase_invoice_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_debit_notes ADD CONSTRAINT uq_purchase_debit_notes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_credit_notes ADD CONSTRAINT uq_purchase_credit_notes_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE purchase_returns ADD CONSTRAINT uq_purchase_returns_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE warehouses ADD CONSTRAINT uq_warehouses_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE warehouse_locations ADD CONSTRAINT uq_warehouse_locations_tenant_warehouse_id_id UNIQUE (tenant_id, warehouse_id, id);
ALTER TABLE stock_movements ADD CONSTRAINT uq_stock_movements_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_transfers ADD CONSTRAINT uq_stock_transfers_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_adjustments ADD CONSTRAINT uq_stock_adjustments_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_lots ADD CONSTRAINT uq_stock_lots_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_serial_numbers ADD CONSTRAINT uq_stock_serial_numbers_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_counts ADD CONSTRAINT uq_stock_counts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_movement_lines ADD CONSTRAINT uq_stock_movement_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE stock_cost_layers ADD CONSTRAINT uq_stock_cost_layers_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE receivables ADD CONSTRAINT uq_receivables_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE receivable_installments ADD CONSTRAINT uq_receivable_installments_tenant_receivable_id_id UNIQUE (tenant_id, receivable_id, id);
ALTER TABLE customer_payments ADD CONSTRAINT uq_customer_payments_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE payables ADD CONSTRAINT uq_payables_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE payable_installments ADD CONSTRAINT uq_payable_installments_tenant_payable_id_id UNIQUE (tenant_id, payable_id, id);
ALTER TABLE supplier_payments ADD CONSTRAINT uq_supplier_payments_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE financial_accounts ADD CONSTRAINT uq_financial_accounts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE bank_accounts ADD CONSTRAINT uq_bank_accounts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE cash_registers ADD CONSTRAINT uq_cash_registers_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE cash_sessions ADD CONSTRAINT uq_cash_sessions_tenant_cash_register_id_id UNIQUE (tenant_id, cash_register_id, id);
ALTER TABLE cash_transactions ADD CONSTRAINT uq_cash_transactions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE bank_transactions ADD CONSTRAINT uq_bank_transactions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE bank_reconciliations ADD CONSTRAINT uq_bank_reconciliations_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE payment_transactions ADD CONSTRAINT uq_payment_transactions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE chart_of_accounts ADD CONSTRAINT uq_chart_of_accounts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE accounts ADD CONSTRAINT uq_accounts_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE accounting_periods ADD CONSTRAINT uq_accounting_periods_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE accounting_journals ADD CONSTRAINT uq_accounting_journals_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE journal_entries ADD CONSTRAINT uq_journal_entries_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE journal_entry_lines ADD CONSTRAINT uq_journal_entry_lines_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE document_types ADD CONSTRAINT uq_document_types_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE document_sequences ADD CONSTRAINT uq_document_sequences_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE document_attachments ADD CONSTRAINT uq_document_attachments_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE document_approvals ADD CONSTRAINT uq_document_approvals_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE electronic_documents ADD CONSTRAINT uq_electronic_documents_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE electronic_document_transmissions ADD CONSTRAINT uq_electronic_document_transmissions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE report_definitions ADD CONSTRAINT uq_report_definitions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE saved_reports ADD CONSTRAINT uq_saved_reports_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE dashboard_definitions ADD CONSTRAINT uq_dashboard_definitions_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE dashboard_widgets ADD CONSTRAINT uq_dashboard_widgets_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE products ADD CONSTRAINT uq_products_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE warehouses ADD CONSTRAINT uq_warehouses_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE financial_accounts ADD CONSTRAINT uq_financial_accounts_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE accounts ADD CONSTRAINT uq_accounts_tenant_chart_of_accounts_id_id UNIQUE (tenant_id, chart_of_accounts_id, id);
ALTER TABLE accounting_periods ADD CONSTRAINT uq_accounting_periods_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE accounting_journals ADD CONSTRAINT uq_accounting_journals_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE customer_profiles ADD CONSTRAINT uq_customer_profiles_tenant_business_partner_id UNIQUE (tenant_id, business_partner_id);
ALTER TABLE supplier_profiles ADD CONSTRAINT uq_supplier_profiles_tenant_business_partner_id UNIQUE (tenant_id, business_partner_id);
ALTER TABLE sales_quotes ADD CONSTRAINT uq_sales_quotes_tenant_id_company_id_customer_id UNIQUE (tenant_id, id, company_id, customer_id);
ALTER TABLE sales_orders ADD CONSTRAINT uq_sales_orders_tenant_id_company_id_customer_id UNIQUE (tenant_id, id, company_id, customer_id);
ALTER TABLE sales_deliveries ADD CONSTRAINT uq_sales_deliveries_tenant_id_company_id_customer_id UNIQUE (tenant_id, id, company_id, customer_id);
ALTER TABLE sales_invoices ADD CONSTRAINT uq_sales_invoices_tenant_id_company_id_customer_id UNIQUE (tenant_id, id, company_id, customer_id);
ALTER TABLE purchase_requests ADD CONSTRAINT uq_purchase_requests_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE purchase_orders ADD CONSTRAINT uq_purchase_orders_tenant_id_company_id_supplier_id UNIQUE (tenant_id, id, company_id, supplier_id);
ALTER TABLE purchase_receipts ADD CONSTRAINT uq_purchase_receipts_tenant_id_company_id_supplier_id UNIQUE (tenant_id, id, company_id, supplier_id);
ALTER TABLE purchase_invoices ADD CONSTRAINT uq_purchase_invoices_tenant_id_company_id_supplier_id UNIQUE (tenant_id, id, company_id, supplier_id);
ALTER TABLE receivables ADD CONSTRAINT uq_receivables_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE payables ADD CONSTRAINT uq_payables_tenant_id_company_id UNIQUE (tenant_id, id, company_id);
ALTER TABLE customer_payments ADD CONSTRAINT uq_customer_payments_tenant_id_company_id_customer_id UNIQUE (tenant_id, id, company_id, customer_id);
ALTER TABLE supplier_payments ADD CONSTRAINT uq_supplier_payments_tenant_id_company_id_supplier_id UNIQUE (tenant_id, id, company_id, supplier_id);

ALTER TABLE cost_centers
    ADD CONSTRAINT uq_cost_centers_tenant_id UNIQUE (tenant_id, id);
ALTER TABLE warehouse_locations
    ADD CONSTRAINT uq_warehouse_locations_tenant_id UNIQUE (tenant_id, id);

-- Relaciones mediante claves foráneas compuestas por tenant_id.
-- Se usa RESTRICT para proteger documentos e historial; ajustar por política de retención.

ALTER TABLE categories ADD CONSTRAINT fk_categories_parent
    FOREIGN KEY (tenant_id, parent_category_id)
    REFERENCES categories (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE unit_conversions ADD CONSTRAINT fk_unit_conversions_from_unit
    FOREIGN KEY (tenant_id, from_unit_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE unit_conversions ADD CONSTRAINT fk_unit_conversions_to_unit
    FOREIGN KEY (tenant_id, to_unit_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE products ADD CONSTRAINT fk_products_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE products ADD CONSTRAINT fk_products_brand
    FOREIGN KEY (tenant_id, brand_id)
    REFERENCES brands (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE products ADD CONSTRAINT fk_products_base_unit
    FOREIGN KEY (tenant_id, base_unit_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE products ADD CONSTRAINT fk_products_sales_unit
    FOREIGN KEY (tenant_id, sales_unit_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE products ADD CONSTRAINT fk_products_purchase_unit
    FOREIGN KEY (tenant_id, purchase_unit_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_variants ADD CONSTRAINT fk_product_variants_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_categories ADD CONSTRAINT fk_product_categories_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_categories ADD CONSTRAINT fk_product_categories_category
    FOREIGN KEY (tenant_id, category_id)
    REFERENCES categories (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_barcodes ADD CONSTRAINT fk_product_barcodes_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_barcodes ADD CONSTRAINT fk_product_barcodes_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_images ADD CONSTRAINT fk_product_images_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_images ADD CONSTRAINT fk_product_images_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE services ADD CONSTRAINT fk_services_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_prices ADD CONSTRAINT fk_product_prices_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_prices ADD CONSTRAINT fk_product_prices_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE price_list_items ADD CONSTRAINT fk_price_list_items_price_list
    FOREIGN KEY (tenant_id, price_list_id)
    REFERENCES price_lists (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE price_list_items ADD CONSTRAINT fk_price_list_items_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE price_list_items ADD CONSTRAINT fk_price_list_items_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE price_list_items ADD CONSTRAINT fk_price_list_items_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_attributes ADD CONSTRAINT fk_product_attributes_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_attribute_values ADD CONSTRAINT fk_product_attribute_values_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_attribute_values ADD CONSTRAINT fk_product_attribute_values_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE product_attribute_values ADD CONSTRAINT fk_product_attribute_values_attribute
    FOREIGN KEY (tenant_id, product_attribute_id)
    REFERENCES product_attributes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE business_partners ADD CONSTRAINT fk_business_partners_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_roles ADD CONSTRAINT fk_partner_roles_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_identifications ADD CONSTRAINT fk_partner_identifications_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_contacts ADD CONSTRAINT fk_partner_contacts_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_addresses ADD CONSTRAINT fk_partner_addresses_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_payment_terms ADD CONSTRAINT fk_partner_payment_terms_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE partner_bank_accounts ADD CONSTRAINT fk_partner_bank_accounts_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_profiles ADD CONSTRAINT fk_customer_profiles_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_profiles ADD CONSTRAINT fk_customer_profiles_price_list
    FOREIGN KEY (tenant_id, default_price_list_id)
    REFERENCES price_lists (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_profiles ADD CONSTRAINT fk_supplier_profiles_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE taxes ADD CONSTRAINT fk_taxes_category
    FOREIGN KEY (tenant_id, tax_category_id)
    REFERENCES tax_categories (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_rates ADD CONSTRAINT fk_tax_rates_tax
    FOREIGN KEY (tenant_id, tax_id)
    REFERENCES taxes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_rates ADD CONSTRAINT fk_tax_rates_jurisdiction
    FOREIGN KEY (tenant_id, jurisdiction_id)
    REFERENCES tax_jurisdictions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_jurisdictions ADD CONSTRAINT fk_tax_jurisdictions_parent
    FOREIGN KEY (tenant_id, parent_jurisdiction_id)
    REFERENCES tax_jurisdictions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_exemptions ADD CONSTRAINT fk_tax_exemptions_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_exemptions ADD CONSTRAINT fk_tax_exemptions_tax
    FOREIGN KEY (tenant_id, tax_id)
    REFERENCES taxes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE tax_document_rules ADD CONSTRAINT fk_tax_document_rules_tax
    FOREIGN KEY (tenant_id, tax_id)
    REFERENCES taxes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quotes ADD CONSTRAINT fk_sales_quotes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_orders ADD CONSTRAINT fk_sales_orders_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_deliveries ADD CONSTRAINT fk_sales_deliveries_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoices ADD CONSTRAINT fk_sales_invoices_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_notes ADD CONSTRAINT fk_sales_credit_notes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_debit_notes ADD CONSTRAINT fk_sales_debit_notes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_returns ADD CONSTRAINT fk_sales_returns_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quotes ADD CONSTRAINT fk_sales_quotes_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_orders ADD CONSTRAINT fk_sales_orders_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_deliveries ADD CONSTRAINT fk_sales_deliveries_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoices ADD CONSTRAINT fk_sales_invoices_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_notes ADD CONSTRAINT fk_sales_credit_notes_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_returns ADD CONSTRAINT fk_sales_returns_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quotes ADD CONSTRAINT fk_sales_quotes_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_orders ADD CONSTRAINT fk_sales_orders_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_deliveries ADD CONSTRAINT fk_sales_deliveries_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoices ADD CONSTRAINT fk_sales_invoices_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_notes ADD CONSTRAINT fk_sales_credit_notes_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_debit_notes ADD CONSTRAINT fk_sales_debit_notes_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_returns ADD CONSTRAINT fk_sales_returns_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_orders ADD CONSTRAINT fk_sales_orders_quote_same_customer_company
    FOREIGN KEY (tenant_id, sales_quote_id, company_id, customer_id)
    REFERENCES sales_quotes (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_deliveries ADD CONSTRAINT fk_sales_deliveries_order_same_customer_company
    FOREIGN KEY (tenant_id, sales_order_id, company_id, customer_id)
    REFERENCES sales_orders (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoices ADD CONSTRAINT fk_sales_invoices_order_same_customer_company
    FOREIGN KEY (tenant_id, sales_order_id, company_id, customer_id)
    REFERENCES sales_orders (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoices ADD CONSTRAINT fk_sales_invoices_delivery_same_customer_company
    FOREIGN KEY (tenant_id, sales_delivery_id, company_id, customer_id)
    REFERENCES sales_deliveries (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_notes ADD CONSTRAINT fk_sales_credit_notes_invoice_same_customer_company
    FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id)
    REFERENCES sales_invoices (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_debit_notes ADD CONSTRAINT fk_sales_debit_notes_invoice_same_customer_company
    FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id)
    REFERENCES sales_invoices (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_returns ADD CONSTRAINT fk_sales_returns_invoice_same_customer_company
    FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id)
    REFERENCES sales_invoices (tenant_id, id, company_id, customer_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quote_lines ADD CONSTRAINT fk_sales_quote_lines_header
    FOREIGN KEY (tenant_id, sales_quote_id)
    REFERENCES sales_quotes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_order_lines ADD CONSTRAINT fk_sales_order_lines_header
    FOREIGN KEY (tenant_id, sales_order_id)
    REFERENCES sales_orders (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_header
    FOREIGN KEY (tenant_id, sales_delivery_id)
    REFERENCES sales_deliveries (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoice_lines ADD CONSTRAINT fk_sales_invoice_lines_header
    FOREIGN KEY (tenant_id, sales_invoice_id)
    REFERENCES sales_invoices (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_note_lines ADD CONSTRAINT fk_sales_credit_note_lines_header
    FOREIGN KEY (tenant_id, sales_credit_note_id)
    REFERENCES sales_credit_notes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_debit_note_lines ADD CONSTRAINT fk_sales_debit_note_lines_header
    FOREIGN KEY (tenant_id, sales_debit_note_id)
    REFERENCES sales_debit_notes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_header
    FOREIGN KEY (tenant_id, sales_return_id)
    REFERENCES sales_returns (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quote_lines ADD CONSTRAINT fk_sales_quote_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quote_lines ADD CONSTRAINT fk_sales_quote_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quote_lines ADD CONSTRAINT fk_sales_quote_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_quote_lines ADD CONSTRAINT fk_sales_quote_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_order_lines ADD CONSTRAINT fk_sales_order_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_order_lines ADD CONSTRAINT fk_sales_order_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_order_lines ADD CONSTRAINT fk_sales_order_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_order_lines ADD CONSTRAINT fk_sales_order_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoice_lines ADD CONSTRAINT fk_sales_invoice_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoice_lines ADD CONSTRAINT fk_sales_invoice_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoice_lines ADD CONSTRAINT fk_sales_invoice_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_invoice_lines ADD CONSTRAINT fk_sales_invoice_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_order_line
    FOREIGN KEY (tenant_id, sales_order_line_id)
    REFERENCES sales_order_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_delivery_lines ADD CONSTRAINT fk_sales_delivery_lines_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_credit_note_lines ADD CONSTRAINT fk_sales_credit_note_lines_invoice_line
    FOREIGN KEY (tenant_id, sales_invoice_line_id)
    REFERENCES sales_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_debit_note_lines ADD CONSTRAINT fk_sales_debit_note_lines_invoice_line
    FOREIGN KEY (tenant_id, sales_invoice_line_id)
    REFERENCES sales_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_invoice_line
    FOREIGN KEY (tenant_id, sales_invoice_line_id)
    REFERENCES sales_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE sales_return_lines ADD CONSTRAINT fk_sales_return_lines_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_requests ADD CONSTRAINT fk_purchase_requests_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_orders ADD CONSTRAINT fk_purchase_orders_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipts ADD CONSTRAINT fk_purchase_receipts_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoices ADD CONSTRAINT fk_purchase_invoices_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_debit_notes ADD CONSTRAINT fk_purchase_debit_notes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_credit_notes ADD CONSTRAINT fk_purchase_credit_notes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_returns ADD CONSTRAINT fk_purchase_returns_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_requests ADD CONSTRAINT fk_purchase_requests_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_orders ADD CONSTRAINT fk_purchase_orders_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipts ADD CONSTRAINT fk_purchase_receipts_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoices ADD CONSTRAINT fk_purchase_invoices_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_orders ADD CONSTRAINT fk_purchase_orders_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipts ADD CONSTRAINT fk_purchase_receipts_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoices ADD CONSTRAINT fk_purchase_invoices_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_debit_notes ADD CONSTRAINT fk_purchase_debit_notes_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_credit_notes ADD CONSTRAINT fk_purchase_credit_notes_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_returns ADD CONSTRAINT fk_purchase_returns_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_orders ADD CONSTRAINT fk_purchase_orders_request_company
    FOREIGN KEY (tenant_id, purchase_request_id, company_id)
    REFERENCES purchase_requests (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipts ADD CONSTRAINT fk_purchase_receipts_order_company_supplier
    FOREIGN KEY (tenant_id, purchase_order_id, company_id, supplier_id)
    REFERENCES purchase_orders (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoices ADD CONSTRAINT fk_purchase_invoices_order_company_supplier
    FOREIGN KEY (tenant_id, purchase_order_id, company_id, supplier_id)
    REFERENCES purchase_orders (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoices ADD CONSTRAINT fk_purchase_invoices_receipt_company_supplier
    FOREIGN KEY (tenant_id, purchase_receipt_id, company_id, supplier_id)
    REFERENCES purchase_receipts (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_debit_notes ADD CONSTRAINT fk_purchase_debit_notes_invoice_company_supplier
    FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id)
    REFERENCES purchase_invoices (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_credit_notes ADD CONSTRAINT fk_purchase_credit_notes_invoice_company_supplier
    FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id)
    REFERENCES purchase_invoices (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_returns ADD CONSTRAINT fk_purchase_returns_invoice_company_supplier
    FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id)
    REFERENCES purchase_invoices (tenant_id, id, company_id, supplier_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_requests ADD CONSTRAINT fk_purchase_requests_cost_center
    FOREIGN KEY (tenant_id, company_id, cost_center_id)
    REFERENCES cost_centers (tenant_id, company_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipts ADD CONSTRAINT fk_purchase_receipts_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_returns ADD CONSTRAINT fk_purchase_returns_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_request_lines ADD CONSTRAINT fk_purchase_request_lines_header
    FOREIGN KEY (tenant_id, purchase_request_id)
    REFERENCES purchase_requests (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_order_lines ADD CONSTRAINT fk_purchase_order_lines_header
    FOREIGN KEY (tenant_id, purchase_order_id)
    REFERENCES purchase_orders (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_header
    FOREIGN KEY (tenant_id, purchase_receipt_id)
    REFERENCES purchase_receipts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoice_lines ADD CONSTRAINT fk_purchase_invoice_lines_header
    FOREIGN KEY (tenant_id, purchase_invoice_id)
    REFERENCES purchase_invoices (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_return_lines ADD CONSTRAINT fk_purchase_return_lines_header
    FOREIGN KEY (tenant_id, purchase_return_id)
    REFERENCES purchase_returns (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_request_lines ADD CONSTRAINT fk_purchase_request_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_request_lines ADD CONSTRAINT fk_purchase_request_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_request_lines ADD CONSTRAINT fk_purchase_request_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_order_lines ADD CONSTRAINT fk_purchase_order_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_order_lines ADD CONSTRAINT fk_purchase_order_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_order_lines ADD CONSTRAINT fk_purchase_order_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoice_lines ADD CONSTRAINT fk_purchase_invoice_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoice_lines ADD CONSTRAINT fk_purchase_invoice_lines_service
    FOREIGN KEY (tenant_id, service_id)
    REFERENCES services (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoice_lines ADD CONSTRAINT fk_purchase_invoice_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_order_lines ADD CONSTRAINT fk_purchase_order_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_invoice_lines ADD CONSTRAINT fk_purchase_invoice_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_return_lines ADD CONSTRAINT fk_purchase_return_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_return_lines ADD CONSTRAINT fk_purchase_return_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_return_lines ADD CONSTRAINT fk_purchase_return_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_order_line
    FOREIGN KEY (tenant_id, purchase_order_line_id)
    REFERENCES purchase_order_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_receipt_lines ADD CONSTRAINT fk_purchase_receipt_lines_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE purchase_return_lines ADD CONSTRAINT fk_purchase_return_lines_invoice_line
    FOREIGN KEY (tenant_id, purchase_invoice_line_id)
    REFERENCES purchase_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE warehouses ADD CONSTRAINT fk_warehouses_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE warehouses ADD CONSTRAINT fk_warehouses_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE warehouse_locations ADD CONSTRAINT fk_warehouse_locations_warehouse
    FOREIGN KEY (tenant_id, warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE warehouse_locations ADD CONSTRAINT fk_warehouse_locations_parent_same_warehouse
    FOREIGN KEY (tenant_id, warehouse_id, parent_location_id)
    REFERENCES warehouse_locations (tenant_id, warehouse_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movements ADD CONSTRAINT fk_stock_movements_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movements ADD CONSTRAINT fk_stock_movements_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_movement
    FOREIGN KEY (tenant_id, stock_movement_id)
    REFERENCES stock_movements (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_source_location
    FOREIGN KEY (tenant_id, source_location_id)
    REFERENCES warehouse_locations (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_movement_lines ADD CONSTRAINT fk_stock_movement_lines_destination_location
    FOREIGN KEY (tenant_id, destination_location_id)
    REFERENCES warehouse_locations (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfers ADD CONSTRAINT fk_stock_transfers_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfers ADD CONSTRAINT fk_stock_transfers_source_warehouse_company
    FOREIGN KEY (tenant_id, source_warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfers ADD CONSTRAINT fk_stock_transfers_destination_warehouse_company
    FOREIGN KEY (tenant_id, destination_warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfer_lines ADD CONSTRAINT fk_stock_transfer_lines_transfer
    FOREIGN KEY (tenant_id, stock_transfer_id)
    REFERENCES stock_transfers (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfer_lines ADD CONSTRAINT fk_stock_transfer_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfer_lines ADD CONSTRAINT fk_stock_transfer_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_transfer_lines ADD CONSTRAINT fk_stock_transfer_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustments ADD CONSTRAINT fk_stock_adjustments_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustments ADD CONSTRAINT fk_stock_adjustments_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustment_lines ADD CONSTRAINT fk_stock_adjustment_lines_adjustment
    FOREIGN KEY (tenant_id, stock_adjustment_id)
    REFERENCES stock_adjustments (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustment_lines ADD CONSTRAINT fk_stock_adjustment_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustment_lines ADD CONSTRAINT fk_stock_adjustment_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_adjustment_lines ADD CONSTRAINT fk_stock_adjustment_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_reservations ADD CONSTRAINT fk_stock_reservations_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_reservations ADD CONSTRAINT fk_stock_reservations_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_reservations ADD CONSTRAINT fk_stock_reservations_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_reservations ADD CONSTRAINT fk_stock_reservations_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_lots ADD CONSTRAINT fk_stock_lots_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_lots ADD CONSTRAINT fk_stock_lots_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_lots ADD CONSTRAINT fk_stock_lots_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_serial_numbers ADD CONSTRAINT fk_stock_serial_numbers_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_serial_numbers ADD CONSTRAINT fk_stock_serial_numbers_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_serial_numbers ADD CONSTRAINT fk_stock_serial_numbers_lot
    FOREIGN KEY (tenant_id, lot_id)
    REFERENCES stock_lots (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_serial_numbers ADD CONSTRAINT fk_stock_serial_numbers_warehouse
    FOREIGN KEY (tenant_id, current_warehouse_id)
    REFERENCES warehouses (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_counts ADD CONSTRAINT fk_stock_counts_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_counts ADD CONSTRAINT fk_stock_counts_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_count_lines ADD CONSTRAINT fk_stock_count_lines_count
    FOREIGN KEY (tenant_id, stock_count_id)
    REFERENCES stock_counts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_count_lines ADD CONSTRAINT fk_stock_count_lines_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_count_lines ADD CONSTRAINT fk_stock_count_lines_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_count_lines ADD CONSTRAINT fk_stock_count_lines_unit
    FOREIGN KEY (tenant_id, unit_of_measure_id)
    REFERENCES units_of_measure (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_cost_layers ADD CONSTRAINT fk_stock_cost_layers_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_cost_layers ADD CONSTRAINT fk_stock_cost_layers_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_cost_layers ADD CONSTRAINT fk_stock_cost_layers_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_cost_layers ADD CONSTRAINT fk_stock_cost_layers_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_cost_layers ADD CONSTRAINT fk_stock_cost_layers_source_movement_line
    FOREIGN KEY (tenant_id, source_movement_line_id)
    REFERENCES stock_movement_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_balances ADD CONSTRAINT fk_stock_balances_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_balances ADD CONSTRAINT fk_stock_balances_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_balances ADD CONSTRAINT fk_stock_balances_product
    FOREIGN KEY (tenant_id, product_id)
    REFERENCES products (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE stock_balances ADD CONSTRAINT fk_stock_balances_variant_product
    FOREIGN KEY (tenant_id, product_id, product_variant_id)
    REFERENCES product_variants (tenant_id, product_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE receivables ADD CONSTRAINT fk_receivables_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE receivables ADD CONSTRAINT fk_receivables_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE receivable_installments ADD CONSTRAINT fk_receivable_installments_receivable
    FOREIGN KEY (tenant_id, receivable_id)
    REFERENCES receivables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payments ADD CONSTRAINT fk_customer_payments_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payments ADD CONSTRAINT fk_customer_payments_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payments ADD CONSTRAINT fk_customer_payments_financial_account_company
    FOREIGN KEY (tenant_id, financial_account_id, company_id)
    REFERENCES financial_accounts (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payment_allocations ADD CONSTRAINT fk_customer_payment_allocations_payment
    FOREIGN KEY (tenant_id, customer_payment_id)
    REFERENCES customer_payments (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payment_allocations ADD CONSTRAINT fk_customer_payment_allocations_receivable
    FOREIGN KEY (tenant_id, receivable_id)
    REFERENCES receivables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payment_allocations ADD CONSTRAINT fk_customer_payment_allocations_installment_parent
    FOREIGN KEY (tenant_id, receivable_id, receivable_installment_id)
    REFERENCES receivable_installments (tenant_id, receivable_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payment_methods ADD CONSTRAINT fk_customer_payment_methods_payment
    FOREIGN KEY (tenant_id, customer_payment_id)
    REFERENCES customer_payments (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_payment_methods ADD CONSTRAINT fk_customer_payment_methods_financial_account
    FOREIGN KEY (tenant_id, financial_account_id)
    REFERENCES financial_accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE receivable_adjustments ADD CONSTRAINT fk_receivable_adjustments_receivable
    FOREIGN KEY (tenant_id, receivable_id)
    REFERENCES receivables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_credit_limits ADD CONSTRAINT fk_customer_credit_limits_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE customer_credit_limits ADD CONSTRAINT fk_customer_credit_limits_customer
    FOREIGN KEY (tenant_id, customer_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE payables ADD CONSTRAINT fk_payables_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE payables ADD CONSTRAINT fk_payables_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE payable_installments ADD CONSTRAINT fk_payable_installments_payable
    FOREIGN KEY (tenant_id, payable_id)
    REFERENCES payables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payments ADD CONSTRAINT fk_supplier_payments_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payments ADD CONSTRAINT fk_supplier_payments_supplier
    FOREIGN KEY (tenant_id, supplier_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payments ADD CONSTRAINT fk_supplier_payments_financial_account_company
    FOREIGN KEY (tenant_id, financial_account_id, company_id)
    REFERENCES financial_accounts (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payment_allocations ADD CONSTRAINT fk_supplier_payment_allocations_payment
    FOREIGN KEY (tenant_id, supplier_payment_id)
    REFERENCES supplier_payments (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payment_allocations ADD CONSTRAINT fk_supplier_payment_allocations_payable
    FOREIGN KEY (tenant_id, payable_id)
    REFERENCES payables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE supplier_payment_allocations ADD CONSTRAINT fk_supplier_payment_allocations_installment_belongs_to_payable
    FOREIGN KEY (tenant_id, payable_id, payable_installment_id)
    REFERENCES payable_installments (tenant_id, payable_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE payable_adjustments ADD CONSTRAINT fk_payable_adjustments_payable
    FOREIGN KEY (tenant_id, payable_id)
    REFERENCES payables (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE financial_accounts ADD CONSTRAINT fk_financial_accounts_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_accounts ADD CONSTRAINT fk_bank_accounts_financial_account
    FOREIGN KEY (tenant_id, financial_account_id)
    REFERENCES financial_accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_registers ADD CONSTRAINT fk_cash_registers_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_registers ADD CONSTRAINT fk_cash_registers_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_registers ADD CONSTRAINT fk_cash_registers_financial_account_company
    FOREIGN KEY (tenant_id, financial_account_id, company_id)
    REFERENCES financial_accounts (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_sessions ADD CONSTRAINT fk_cash_sessions_register
    FOREIGN KEY (tenant_id, cash_register_id)
    REFERENCES cash_registers (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_transactions ADD CONSTRAINT fk_cash_transactions_register
    FOREIGN KEY (tenant_id, cash_register_id)
    REFERENCES cash_registers (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE cash_transactions ADD CONSTRAINT fk_cash_transactions_session_same_register
    FOREIGN KEY (tenant_id, cash_register_id, cash_session_id)
    REFERENCES cash_sessions (tenant_id, cash_register_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_transactions ADD CONSTRAINT fk_bank_transactions_bank_account
    FOREIGN KEY (tenant_id, bank_account_id)
    REFERENCES bank_accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_reconciliations ADD CONSTRAINT fk_bank_reconciliations_bank_account
    FOREIGN KEY (tenant_id, bank_account_id)
    REFERENCES bank_accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_reconciliation_lines ADD CONSTRAINT fk_bank_reconciliation_lines_reconciliation
    FOREIGN KEY (tenant_id, bank_reconciliation_id)
    REFERENCES bank_reconciliations (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_reconciliation_lines ADD CONSTRAINT fk_bank_reconciliation_lines_bank_transaction
    FOREIGN KEY (tenant_id, bank_transaction_id)
    REFERENCES bank_transactions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE bank_reconciliation_lines ADD CONSTRAINT fk_bank_reconciliation_lines_cash_transaction
    FOREIGN KEY (tenant_id, cash_transaction_id)
    REFERENCES cash_transactions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE payment_transactions ADD CONSTRAINT fk_payment_transactions_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE financial_transfers ADD CONSTRAINT fk_financial_transfers_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE financial_transfers ADD CONSTRAINT fk_financial_transfers_source_account_company
    FOREIGN KEY (tenant_id, source_financial_account_id, company_id)
    REFERENCES financial_accounts (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE financial_transfers ADD CONSTRAINT fk_financial_transfers_destination_account_company
    FOREIGN KEY (tenant_id, destination_financial_account_id, company_id)
    REFERENCES financial_accounts (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE chart_of_accounts ADD CONSTRAINT fk_chart_of_accounts_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounts ADD CONSTRAINT fk_accounts_chart
    FOREIGN KEY (tenant_id, chart_of_accounts_id)
    REFERENCES chart_of_accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounts ADD CONSTRAINT fk_accounts_parent_same_chart
    FOREIGN KEY (tenant_id, chart_of_accounts_id, parent_account_id)
    REFERENCES accounts (tenant_id, chart_of_accounts_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_periods ADD CONSTRAINT fk_accounting_periods_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_journals ADD CONSTRAINT fk_accounting_journals_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_journals ADD CONSTRAINT fk_accounting_journals_sequence
    FOREIGN KEY (tenant_id, default_numbering_sequence_id)
    REFERENCES document_sequences (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_period_company
    FOREIGN KEY (tenant_id, accounting_period_id, company_id)
    REFERENCES accounting_periods (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_journal_company
    FOREIGN KEY (tenant_id, accounting_journal_id, company_id)
    REFERENCES accounting_journals (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entries ADD CONSTRAINT fk_journal_entries_reversal
    FOREIGN KEY (tenant_id, reversal_of_entry_id)
    REFERENCES journal_entries (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entry_lines ADD CONSTRAINT fk_journal_entry_lines_entry
    FOREIGN KEY (tenant_id, journal_entry_id)
    REFERENCES journal_entries (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entry_lines ADD CONSTRAINT fk_journal_entry_lines_account
    FOREIGN KEY (tenant_id, account_id)
    REFERENCES accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entry_lines ADD CONSTRAINT fk_journal_entry_lines_cost_center
    FOREIGN KEY (tenant_id, cost_center_id)
    REFERENCES cost_centers (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE journal_entry_lines ADD CONSTRAINT fk_journal_entry_lines_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_document_links ADD CONSTRAINT fk_accounting_document_links_entry
    FOREIGN KEY (tenant_id, journal_entry_id)
    REFERENCES journal_entries (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_closures ADD CONSTRAINT fk_accounting_closures_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_closures ADD CONSTRAINT fk_accounting_closures_period_company
    FOREIGN KEY (tenant_id, accounting_period_id, company_id)
    REFERENCES accounting_periods (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_opening_balances ADD CONSTRAINT fk_accounting_opening_balances_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_opening_balances ADD CONSTRAINT fk_accounting_opening_balances_period_company
    FOREIGN KEY (tenant_id, accounting_period_id, company_id)
    REFERENCES accounting_periods (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_opening_balances ADD CONSTRAINT fk_accounting_opening_balances_account
    FOREIGN KEY (tenant_id, account_id)
    REFERENCES accounts (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_opening_balances ADD CONSTRAINT fk_accounting_opening_balances_cost_center
    FOREIGN KEY (tenant_id, company_id, cost_center_id)
    REFERENCES cost_centers (tenant_id, company_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_opening_balances ADD CONSTRAINT fk_accounting_opening_balances_partner
    FOREIGN KEY (tenant_id, business_partner_id)
    REFERENCES business_partners (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_cost_allocations ADD CONSTRAINT fk_accounting_cost_allocations_line
    FOREIGN KEY (tenant_id, journal_entry_line_id)
    REFERENCES journal_entry_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_cost_allocations ADD CONSTRAINT fk_accounting_cost_allocations_cost_center
    FOREIGN KEY (tenant_id, cost_center_id)
    REFERENCES cost_centers (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_period_locks ADD CONSTRAINT fk_accounting_period_locks_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE accounting_period_locks ADD CONSTRAINT fk_accounting_period_locks_period_company
    FOREIGN KEY (tenant_id, accounting_period_id, company_id)
    REFERENCES accounting_periods (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_types ADD CONSTRAINT fk_document_types_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_sequences ADD CONSTRAINT fk_document_sequences_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_sequences ADD CONSTRAINT fk_document_sequences_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_sequences ADD CONSTRAINT fk_document_sequences_type
    FOREIGN KEY (tenant_id, document_type_id)
    REFERENCES document_types (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_versions ADD CONSTRAINT fk_document_versions_attachment
    FOREIGN KEY (tenant_id, document_attachment_id)
    REFERENCES document_attachments (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE document_approval_steps ADD CONSTRAINT fk_document_approval_steps_approval
    FOREIGN KEY (tenant_id, document_approval_id)
    REFERENCES document_approvals (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE electronic_documents ADD CONSTRAINT fk_electronic_documents_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE electronic_document_events ADD CONSTRAINT fk_electronic_document_events_document
    FOREIGN KEY (tenant_id, electronic_document_id)
    REFERENCES electronic_documents (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE electronic_document_transmissions ADD CONSTRAINT fk_electronic_document_transmissions_document
    FOREIGN KEY (tenant_id, electronic_document_id)
    REFERENCES electronic_documents (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE electronic_document_responses ADD CONSTRAINT fk_electronic_document_responses_transmission
    FOREIGN KEY (tenant_id, electronic_document_transmission_id)
    REFERENCES electronic_document_transmissions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE electronic_document_artifacts ADD CONSTRAINT fk_electronic_document_artifacts_document
    FOREIGN KEY (tenant_id, electronic_document_id)
    REFERENCES electronic_documents (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE report_parameters ADD CONSTRAINT fk_report_parameters_definition
    FOREIGN KEY (tenant_id, report_definition_id)
    REFERENCES report_definitions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE saved_reports ADD CONSTRAINT fk_saved_reports_definition
    FOREIGN KEY (tenant_id, report_definition_id)
    REFERENCES report_definitions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE dashboard_widgets ADD CONSTRAINT fk_dashboard_widgets_dashboard
    FOREIGN KEY (tenant_id, dashboard_definition_id)
    REFERENCES dashboard_definitions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE report_execution_history ADD CONSTRAINT fk_report_execution_history_definition
    FOREIGN KEY (tenant_id, report_definition_id)
    REFERENCES report_definitions (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE report_execution_history ADD CONSTRAINT fk_report_execution_history_saved_report
    FOREIGN KEY (tenant_id, saved_report_id)
    REFERENCES saved_reports (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT;

-- Índices de soporte para las claves foráneas.

CREATE INDEX idx_categories_tenant_id_parent_category_id ON categories (tenant_id, parent_category_id);
CREATE INDEX idx_unit_conversions_tenant_id_from_unit_id ON unit_conversions (tenant_id, from_unit_id);
CREATE INDEX idx_unit_conversions_tenant_id_to_unit_id ON unit_conversions (tenant_id, to_unit_id);
CREATE INDEX idx_products_tenant_id_company_id ON products (tenant_id, company_id);
CREATE INDEX idx_products_tenant_id_brand_id ON products (tenant_id, brand_id);
CREATE INDEX idx_products_tenant_id_base_unit_id ON products (tenant_id, base_unit_id);
CREATE INDEX idx_products_tenant_id_sales_unit_id ON products (tenant_id, sales_unit_id);
CREATE INDEX idx_products_tenant_id_purchase_unit_id ON products (tenant_id, purchase_unit_id);
CREATE INDEX idx_product_variants_tenant_id_product_id ON product_variants (tenant_id, product_id);
CREATE INDEX idx_product_categories_tenant_id_product_id ON product_categories (tenant_id, product_id);
CREATE INDEX idx_product_categories_tenant_id_category_id ON product_categories (tenant_id, category_id);
CREATE INDEX idx_product_barcodes_tenant_id_product_id ON product_barcodes (tenant_id, product_id);
CREATE INDEX idx_product_barcodes_tenant_id_product_id_product_variant_id ON product_barcodes (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_product_images_tenant_id_product_id ON product_images (tenant_id, product_id);
CREATE INDEX idx_product_images_tenant_id_product_id_product_variant_id ON product_images (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_services_tenant_id_unit_of_measure_id ON services (tenant_id, unit_of_measure_id);
CREATE INDEX idx_product_prices_tenant_id_product_id ON product_prices (tenant_id, product_id);
CREATE INDEX idx_product_prices_tenant_id_product_id_product_variant_id ON product_prices (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_price_list_items_tenant_id_price_list_id ON price_list_items (tenant_id, price_list_id);
CREATE INDEX idx_price_list_items_tenant_id_product_id ON price_list_items (tenant_id, product_id);
CREATE INDEX idx_price_list_items_tenant_id_product_id_product_variant_id ON price_list_items (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_price_list_items_tenant_id_unit_of_measure_id ON price_list_items (tenant_id, unit_of_measure_id);
CREATE INDEX idx_product_attributes_tenant_id_unit_of_measure_id ON product_attributes (tenant_id, unit_of_measure_id);
CREATE INDEX idx_product_attribute_values_tenant_id_product_id ON product_attribute_values (tenant_id, product_id);
CREATE INDEX idx_product_attribute_values_tenant_id_product_id__25 ON product_attribute_values (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_product_attribute_values_tenant_id_product_attribute_id ON product_attribute_values (tenant_id, product_attribute_id);
CREATE INDEX idx_business_partners_tenant_id_company_id ON business_partners (tenant_id, company_id);
CREATE INDEX idx_partner_roles_tenant_id_business_partner_id ON partner_roles (tenant_id, business_partner_id);
CREATE INDEX idx_partner_identifications_tenant_id_business_partner_id ON partner_identifications (tenant_id, business_partner_id);
CREATE INDEX idx_partner_contacts_tenant_id_business_partner_id ON partner_contacts (tenant_id, business_partner_id);
CREATE INDEX idx_partner_addresses_tenant_id_business_partner_id ON partner_addresses (tenant_id, business_partner_id);
CREATE INDEX idx_partner_payment_terms_tenant_id_business_partner_id ON partner_payment_terms (tenant_id, business_partner_id);
CREATE INDEX idx_partner_bank_accounts_tenant_id_business_partner_id ON partner_bank_accounts (tenant_id, business_partner_id);
CREATE INDEX idx_customer_profiles_tenant_id_business_partner_id ON customer_profiles (tenant_id, business_partner_id);
CREATE INDEX idx_customer_profiles_tenant_id_default_price_list_id ON customer_profiles (tenant_id, default_price_list_id);
CREATE INDEX idx_supplier_profiles_tenant_id_business_partner_id ON supplier_profiles (tenant_id, business_partner_id);
CREATE INDEX idx_taxes_tenant_id_tax_category_id ON taxes (tenant_id, tax_category_id);
CREATE INDEX idx_tax_rates_tenant_id_tax_id ON tax_rates (tenant_id, tax_id);
CREATE INDEX idx_tax_rates_tenant_id_jurisdiction_id ON tax_rates (tenant_id, jurisdiction_id);
CREATE INDEX idx_tax_jurisdictions_tenant_id_parent_jurisdiction_id ON tax_jurisdictions (tenant_id, parent_jurisdiction_id);
CREATE INDEX idx_tax_exemptions_tenant_id_business_partner_id ON tax_exemptions (tenant_id, business_partner_id);
CREATE INDEX idx_tax_exemptions_tenant_id_tax_id ON tax_exemptions (tenant_id, tax_id);
CREATE INDEX idx_tax_document_rules_tenant_id_tax_id ON tax_document_rules (tenant_id, tax_id);
CREATE INDEX idx_sales_quotes_tenant_id_company_id ON sales_quotes (tenant_id, company_id);
CREATE INDEX idx_sales_orders_tenant_id_company_id ON sales_orders (tenant_id, company_id);
CREATE INDEX idx_sales_deliveries_tenant_id_company_id ON sales_deliveries (tenant_id, company_id);
CREATE INDEX idx_sales_invoices_tenant_id_company_id ON sales_invoices (tenant_id, company_id);
CREATE INDEX idx_sales_credit_notes_tenant_id_company_id ON sales_credit_notes (tenant_id, company_id);
CREATE INDEX idx_sales_debit_notes_tenant_id_company_id ON sales_debit_notes (tenant_id, company_id);
CREATE INDEX idx_sales_returns_tenant_id_company_id ON sales_returns (tenant_id, company_id);
CREATE INDEX idx_sales_quotes_tenant_id_branch_id_company_id ON sales_quotes (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_orders_tenant_id_branch_id_company_id ON sales_orders (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_deliveries_tenant_id_branch_id_company_id ON sales_deliveries (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_invoices_tenant_id_branch_id_company_id ON sales_invoices (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_credit_notes_tenant_id_branch_id_company_id ON sales_credit_notes (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_returns_tenant_id_branch_id_company_id ON sales_returns (tenant_id, branch_id, company_id);
CREATE INDEX idx_sales_quotes_tenant_id_customer_id ON sales_quotes (tenant_id, customer_id);
CREATE INDEX idx_sales_orders_tenant_id_customer_id ON sales_orders (tenant_id, customer_id);
CREATE INDEX idx_sales_deliveries_tenant_id_customer_id ON sales_deliveries (tenant_id, customer_id);
CREATE INDEX idx_sales_invoices_tenant_id_customer_id ON sales_invoices (tenant_id, customer_id);
CREATE INDEX idx_sales_credit_notes_tenant_id_customer_id ON sales_credit_notes (tenant_id, customer_id);
CREATE INDEX idx_sales_debit_notes_tenant_id_customer_id ON sales_debit_notes (tenant_id, customer_id);
CREATE INDEX idx_sales_returns_tenant_id_customer_id ON sales_returns (tenant_id, customer_id);
CREATE INDEX idx_sales_orders_tenant_id_sales_quote_id_company__64 ON sales_orders (tenant_id, sales_quote_id, company_id, customer_id);
CREATE INDEX idx_sales_deliveries_tenant_id_sales_order_id_comp_65 ON sales_deliveries (tenant_id, sales_order_id, company_id, customer_id);
CREATE INDEX idx_sales_invoices_tenant_id_sales_order_id_compan_66 ON sales_invoices (tenant_id, sales_order_id, company_id, customer_id);
CREATE INDEX idx_sales_invoices_tenant_id_sales_delivery_id_com_67 ON sales_invoices (tenant_id, sales_delivery_id, company_id, customer_id);
CREATE INDEX idx_sales_credit_notes_tenant_id_sales_invoice_id__68 ON sales_credit_notes (tenant_id, sales_invoice_id, company_id, customer_id);
CREATE INDEX idx_sales_debit_notes_tenant_id_sales_invoice_id_c_69 ON sales_debit_notes (tenant_id, sales_invoice_id, company_id, customer_id);
CREATE INDEX idx_sales_returns_tenant_id_sales_invoice_id_compa_70 ON sales_returns (tenant_id, sales_invoice_id, company_id, customer_id);
CREATE INDEX idx_sales_quote_lines_tenant_id_sales_quote_id ON sales_quote_lines (tenant_id, sales_quote_id);
CREATE INDEX idx_sales_order_lines_tenant_id_sales_order_id ON sales_order_lines (tenant_id, sales_order_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_sales_delivery_id ON sales_delivery_lines (tenant_id, sales_delivery_id);
CREATE INDEX idx_sales_invoice_lines_tenant_id_sales_invoice_id ON sales_invoice_lines (tenant_id, sales_invoice_id);
CREATE INDEX idx_sales_credit_note_lines_tenant_id_sales_credit_note_id ON sales_credit_note_lines (tenant_id, sales_credit_note_id);
CREATE INDEX idx_sales_debit_note_lines_tenant_id_sales_debit_note_id ON sales_debit_note_lines (tenant_id, sales_debit_note_id);
CREATE INDEX idx_sales_return_lines_tenant_id_sales_return_id ON sales_return_lines (tenant_id, sales_return_id);
CREATE INDEX idx_sales_quote_lines_tenant_id_product_id ON sales_quote_lines (tenant_id, product_id);
CREATE INDEX idx_sales_quote_lines_tenant_id_product_id_product_79 ON sales_quote_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_sales_quote_lines_tenant_id_service_id ON sales_quote_lines (tenant_id, service_id);
CREATE INDEX idx_sales_quote_lines_tenant_id_unit_of_measure_id ON sales_quote_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_sales_order_lines_tenant_id_product_id ON sales_order_lines (tenant_id, product_id);
CREATE INDEX idx_sales_order_lines_tenant_id_product_id_product_83 ON sales_order_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_sales_order_lines_tenant_id_service_id ON sales_order_lines (tenant_id, service_id);
CREATE INDEX idx_sales_order_lines_tenant_id_unit_of_measure_id ON sales_order_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_sales_invoice_lines_tenant_id_product_id ON sales_invoice_lines (tenant_id, product_id);
CREATE INDEX idx_sales_invoice_lines_tenant_id_product_id_produ_87 ON sales_invoice_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_sales_invoice_lines_tenant_id_service_id ON sales_invoice_lines (tenant_id, service_id);
CREATE INDEX idx_sales_invoice_lines_tenant_id_unit_of_measure_id ON sales_invoice_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_product_id ON sales_delivery_lines (tenant_id, product_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_product_id_prod_91 ON sales_delivery_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_unit_of_measure_id ON sales_delivery_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_sales_return_lines_tenant_id_product_id ON sales_return_lines (tenant_id, product_id);
CREATE INDEX idx_sales_return_lines_tenant_id_product_id_produc_94 ON sales_return_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_sales_return_lines_tenant_id_unit_of_measure_id ON sales_return_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_sales_order_line_id ON sales_delivery_lines (tenant_id, sales_order_line_id);
CREATE INDEX idx_sales_delivery_lines_tenant_id_warehouse_id ON sales_delivery_lines (tenant_id, warehouse_id);
CREATE INDEX idx_sales_credit_note_lines_tenant_id_sales_invoice_line_id ON sales_credit_note_lines (tenant_id, sales_invoice_line_id);
CREATE INDEX idx_sales_debit_note_lines_tenant_id_sales_invoice_line_id ON sales_debit_note_lines (tenant_id, sales_invoice_line_id);
CREATE INDEX idx_sales_return_lines_tenant_id_sales_invoice_line_id ON sales_return_lines (tenant_id, sales_invoice_line_id);
CREATE INDEX idx_sales_return_lines_tenant_id_warehouse_id ON sales_return_lines (tenant_id, warehouse_id);
CREATE INDEX idx_purchase_requests_tenant_id_company_id ON purchase_requests (tenant_id, company_id);
CREATE INDEX idx_purchase_orders_tenant_id_company_id ON purchase_orders (tenant_id, company_id);
CREATE INDEX idx_purchase_receipts_tenant_id_company_id ON purchase_receipts (tenant_id, company_id);
CREATE INDEX idx_purchase_invoices_tenant_id_company_id ON purchase_invoices (tenant_id, company_id);
CREATE INDEX idx_purchase_debit_notes_tenant_id_company_id ON purchase_debit_notes (tenant_id, company_id);
CREATE INDEX idx_purchase_credit_notes_tenant_id_company_id ON purchase_credit_notes (tenant_id, company_id);
CREATE INDEX idx_purchase_returns_tenant_id_company_id ON purchase_returns (tenant_id, company_id);
CREATE INDEX idx_purchase_requests_tenant_id_branch_id_company_id ON purchase_requests (tenant_id, branch_id, company_id);
CREATE INDEX idx_purchase_orders_tenant_id_branch_id_company_id ON purchase_orders (tenant_id, branch_id, company_id);
CREATE INDEX idx_purchase_receipts_tenant_id_branch_id_company_id ON purchase_receipts (tenant_id, branch_id, company_id);
CREATE INDEX idx_purchase_invoices_tenant_id_branch_id_company_id ON purchase_invoices (tenant_id, branch_id, company_id);
CREATE INDEX idx_purchase_orders_tenant_id_supplier_id ON purchase_orders (tenant_id, supplier_id);
CREATE INDEX idx_purchase_receipts_tenant_id_supplier_id ON purchase_receipts (tenant_id, supplier_id);
CREATE INDEX idx_purchase_invoices_tenant_id_supplier_id ON purchase_invoices (tenant_id, supplier_id);
CREATE INDEX idx_purchase_debit_notes_tenant_id_supplier_id ON purchase_debit_notes (tenant_id, supplier_id);
CREATE INDEX idx_purchase_credit_notes_tenant_id_supplier_id ON purchase_credit_notes (tenant_id, supplier_id);
CREATE INDEX idx_purchase_returns_tenant_id_supplier_id ON purchase_returns (tenant_id, supplier_id);
CREATE INDEX idx_purchase_orders_tenant_id_purchase_request_id_company_id ON purchase_orders (tenant_id, purchase_request_id, company_id);
CREATE INDEX idx_purchase_receipts_tenant_id_purchase_order_id__120 ON purchase_receipts (tenant_id, purchase_order_id, company_id, supplier_id);
CREATE INDEX idx_purchase_invoices_tenant_id_purchase_order_id__121 ON purchase_invoices (tenant_id, purchase_order_id, company_id, supplier_id);
CREATE INDEX idx_purchase_invoices_tenant_id_purchase_receipt_i_122 ON purchase_invoices (tenant_id, purchase_receipt_id, company_id, supplier_id);
CREATE INDEX idx_purchase_debit_notes_tenant_id_purchase_invoic_123 ON purchase_debit_notes (tenant_id, purchase_invoice_id, company_id, supplier_id);
CREATE INDEX idx_purchase_credit_notes_tenant_id_purchase_invoi_124 ON purchase_credit_notes (tenant_id, purchase_invoice_id, company_id, supplier_id);
CREATE INDEX idx_purchase_returns_tenant_id_purchase_invoice_id_125 ON purchase_returns (tenant_id, purchase_invoice_id, company_id, supplier_id);
CREATE INDEX idx_purchase_requests_tenant_id_cost_center_id ON purchase_requests (tenant_id, cost_center_id);
CREATE INDEX idx_purchase_receipts_tenant_id_warehouse_id ON purchase_receipts (tenant_id, warehouse_id);
CREATE INDEX idx_purchase_returns_tenant_id_warehouse_id ON purchase_returns (tenant_id, warehouse_id);
CREATE INDEX idx_purchase_request_lines_tenant_id_purchase_request_id ON purchase_request_lines (tenant_id, purchase_request_id);
CREATE INDEX idx_purchase_order_lines_tenant_id_purchase_order_id ON purchase_order_lines (tenant_id, purchase_order_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_purchase_receipt_id ON purchase_receipt_lines (tenant_id, purchase_receipt_id);
CREATE INDEX idx_purchase_invoice_lines_tenant_id_purchase_invoice_id ON purchase_invoice_lines (tenant_id, purchase_invoice_id);
CREATE INDEX idx_purchase_return_lines_tenant_id_purchase_return_id ON purchase_return_lines (tenant_id, purchase_return_id);
CREATE INDEX idx_purchase_request_lines_tenant_id_product_id ON purchase_request_lines (tenant_id, product_id);
CREATE INDEX idx_purchase_request_lines_tenant_id_service_id ON purchase_request_lines (tenant_id, service_id);
CREATE INDEX idx_purchase_request_lines_tenant_id_unit_of_measure_id ON purchase_request_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_purchase_order_lines_tenant_id_product_id ON purchase_order_lines (tenant_id, product_id);
CREATE INDEX idx_purchase_order_lines_tenant_id_service_id ON purchase_order_lines (tenant_id, service_id);
CREATE INDEX idx_purchase_order_lines_tenant_id_unit_of_measure_id ON purchase_order_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_purchase_invoice_lines_tenant_id_product_id ON purchase_invoice_lines (tenant_id, product_id);
CREATE INDEX idx_purchase_invoice_lines_tenant_id_service_id ON purchase_invoice_lines (tenant_id, service_id);
CREATE INDEX idx_purchase_invoice_lines_tenant_id_unit_of_measure_id ON purchase_invoice_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_purchase_order_lines_tenant_id_product_id_prod_143 ON purchase_order_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_purchase_invoice_lines_tenant_id_product_id_pr_144 ON purchase_invoice_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_product_id ON purchase_receipt_lines (tenant_id, product_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_product_id_pr_146 ON purchase_receipt_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_unit_of_measure_id ON purchase_receipt_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_purchase_return_lines_tenant_id_product_id ON purchase_return_lines (tenant_id, product_id);
CREATE INDEX idx_purchase_return_lines_tenant_id_product_id_pro_149 ON purchase_return_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_purchase_return_lines_tenant_id_unit_of_measure_id ON purchase_return_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_purchase_order_line_id ON purchase_receipt_lines (tenant_id, purchase_order_line_id);
CREATE INDEX idx_purchase_receipt_lines_tenant_id_warehouse_id ON purchase_receipt_lines (tenant_id, warehouse_id);
CREATE INDEX idx_purchase_return_lines_tenant_id_purchase_invoice_line_id ON purchase_return_lines (tenant_id, purchase_invoice_line_id);
CREATE INDEX idx_warehouses_tenant_id_company_id ON warehouses (tenant_id, company_id);
CREATE INDEX idx_warehouses_tenant_id_branch_id_company_id ON warehouses (tenant_id, branch_id, company_id);
CREATE INDEX idx_warehouse_locations_tenant_id_warehouse_id ON warehouse_locations (tenant_id, warehouse_id);
CREATE INDEX idx_warehouse_locations_tenant_id_warehouse_id_par_157 ON warehouse_locations (tenant_id, warehouse_id, parent_location_id);
CREATE INDEX idx_stock_movements_tenant_id_company_id ON stock_movements (tenant_id, company_id);
CREATE INDEX idx_stock_movements_tenant_id_warehouse_id_company_id ON stock_movements (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_stock_movement_id ON stock_movement_lines (tenant_id, stock_movement_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_product_id ON stock_movement_lines (tenant_id, product_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_product_id_prod_162 ON stock_movement_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_unit_of_measure_id ON stock_movement_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_source_location_id ON stock_movement_lines (tenant_id, source_location_id);
CREATE INDEX idx_stock_movement_lines_tenant_id_destination_location_id ON stock_movement_lines (tenant_id, destination_location_id);
CREATE INDEX idx_stock_transfers_tenant_id_company_id ON stock_transfers (tenant_id, company_id);
CREATE INDEX idx_stock_transfers_tenant_id_source_warehouse_id_company_id ON stock_transfers (tenant_id, source_warehouse_id, company_id);
CREATE INDEX idx_stock_transfers_tenant_id_destination_warehous_168 ON stock_transfers (tenant_id, destination_warehouse_id, company_id);
CREATE INDEX idx_stock_transfer_lines_tenant_id_stock_transfer_id ON stock_transfer_lines (tenant_id, stock_transfer_id);
CREATE INDEX idx_stock_transfer_lines_tenant_id_product_id ON stock_transfer_lines (tenant_id, product_id);
CREATE INDEX idx_stock_transfer_lines_tenant_id_product_id_prod_171 ON stock_transfer_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_transfer_lines_tenant_id_unit_of_measure_id ON stock_transfer_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_stock_adjustments_tenant_id_company_id ON stock_adjustments (tenant_id, company_id);
CREATE INDEX idx_stock_adjustments_tenant_id_warehouse_id_company_id ON stock_adjustments (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_adjustment_lines_tenant_id_stock_adjustment_id ON stock_adjustment_lines (tenant_id, stock_adjustment_id);
CREATE INDEX idx_stock_adjustment_lines_tenant_id_product_id ON stock_adjustment_lines (tenant_id, product_id);
CREATE INDEX idx_stock_adjustment_lines_tenant_id_product_id_pr_177 ON stock_adjustment_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_adjustment_lines_tenant_id_unit_of_measure_id ON stock_adjustment_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_stock_reservations_tenant_id_company_id ON stock_reservations (tenant_id, company_id);
CREATE INDEX idx_stock_reservations_tenant_id_warehouse_id_company_id ON stock_reservations (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_reservations_tenant_id_product_id ON stock_reservations (tenant_id, product_id);
CREATE INDEX idx_stock_reservations_tenant_id_product_id_produc_182 ON stock_reservations (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_lots_tenant_id_product_id ON stock_lots (tenant_id, product_id);
CREATE INDEX idx_stock_lots_tenant_id_product_id_product_variant_id ON stock_lots (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_lots_tenant_id_supplier_id ON stock_lots (tenant_id, supplier_id);
CREATE INDEX idx_stock_serial_numbers_tenant_id_product_id ON stock_serial_numbers (tenant_id, product_id);
CREATE INDEX idx_stock_serial_numbers_tenant_id_product_id_prod_187 ON stock_serial_numbers (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_serial_numbers_tenant_id_lot_id ON stock_serial_numbers (tenant_id, lot_id);
CREATE INDEX idx_stock_serial_numbers_tenant_id_current_warehouse_id ON stock_serial_numbers (tenant_id, current_warehouse_id);
CREATE INDEX idx_stock_counts_tenant_id_company_id ON stock_counts (tenant_id, company_id);
CREATE INDEX idx_stock_counts_tenant_id_warehouse_id_company_id ON stock_counts (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_count_lines_tenant_id_stock_count_id ON stock_count_lines (tenant_id, stock_count_id);
CREATE INDEX idx_stock_count_lines_tenant_id_product_id ON stock_count_lines (tenant_id, product_id);
CREATE INDEX idx_stock_count_lines_tenant_id_product_id_product_194 ON stock_count_lines (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_count_lines_tenant_id_unit_of_measure_id ON stock_count_lines (tenant_id, unit_of_measure_id);
CREATE INDEX idx_stock_cost_layers_tenant_id_company_id ON stock_cost_layers (tenant_id, company_id);
CREATE INDEX idx_stock_cost_layers_tenant_id_warehouse_id_company_id ON stock_cost_layers (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_cost_layers_tenant_id_product_id ON stock_cost_layers (tenant_id, product_id);
CREATE INDEX idx_stock_cost_layers_tenant_id_product_id_product_199 ON stock_cost_layers (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_stock_cost_layers_tenant_id_source_movement_line_id ON stock_cost_layers (tenant_id, source_movement_line_id);
CREATE INDEX idx_stock_balances_tenant_id_company_id ON stock_balances (tenant_id, company_id);
CREATE INDEX idx_stock_balances_tenant_id_warehouse_id_company_id ON stock_balances (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_stock_balances_tenant_id_product_id ON stock_balances (tenant_id, product_id);
CREATE INDEX idx_stock_balances_tenant_id_product_id_product_variant_id ON stock_balances (tenant_id, product_id, product_variant_id);
CREATE INDEX idx_receivables_tenant_id_company_id ON receivables (tenant_id, company_id);
CREATE INDEX idx_receivables_tenant_id_customer_id ON receivables (tenant_id, customer_id);
CREATE INDEX idx_receivable_installments_tenant_id_receivable_id ON receivable_installments (tenant_id, receivable_id);
CREATE INDEX idx_customer_payments_tenant_id_company_id ON customer_payments (tenant_id, company_id);
CREATE INDEX idx_customer_payments_tenant_id_customer_id ON customer_payments (tenant_id, customer_id);
CREATE INDEX idx_customer_payments_tenant_id_financial_account__210 ON customer_payments (tenant_id, financial_account_id, company_id);
CREATE INDEX idx_customer_payment_allocations_tenant_id_custome_211 ON customer_payment_allocations (tenant_id, customer_payment_id);
CREATE INDEX idx_customer_payment_allocations_tenant_id_receivable_id ON customer_payment_allocations (tenant_id, receivable_id);
CREATE INDEX idx_customer_payment_allocations_tenant_id_receiva_213 ON customer_payment_allocations (tenant_id, receivable_id, receivable_installment_id);
CREATE INDEX idx_customer_payment_methods_tenant_id_customer_payment_id ON customer_payment_methods (tenant_id, customer_payment_id);
CREATE INDEX idx_customer_payment_methods_tenant_id_financial_account_id ON customer_payment_methods (tenant_id, financial_account_id);
CREATE INDEX idx_receivable_adjustments_tenant_id_receivable_id ON receivable_adjustments (tenant_id, receivable_id);
CREATE INDEX idx_customer_credit_limits_tenant_id_company_id ON customer_credit_limits (tenant_id, company_id);
CREATE INDEX idx_customer_credit_limits_tenant_id_customer_id ON customer_credit_limits (tenant_id, customer_id);
CREATE INDEX idx_payables_tenant_id_company_id ON payables (tenant_id, company_id);
CREATE INDEX idx_payables_tenant_id_supplier_id ON payables (tenant_id, supplier_id);
CREATE INDEX idx_payable_installments_tenant_id_payable_id ON payable_installments (tenant_id, payable_id);
CREATE INDEX idx_supplier_payments_tenant_id_company_id ON supplier_payments (tenant_id, company_id);
CREATE INDEX idx_supplier_payments_tenant_id_supplier_id ON supplier_payments (tenant_id, supplier_id);
CREATE INDEX idx_supplier_payments_tenant_id_financial_account__224 ON supplier_payments (tenant_id, financial_account_id, company_id);
CREATE INDEX idx_supplier_payment_allocations_tenant_id_supplie_225 ON supplier_payment_allocations (tenant_id, supplier_payment_id);
CREATE INDEX idx_supplier_payment_allocations_tenant_id_payable_id ON supplier_payment_allocations (tenant_id, payable_id);
CREATE INDEX idx_supplier_payment_allocations_tenant_id_payable_227 ON supplier_payment_allocations (tenant_id, payable_id, payable_installment_id);
CREATE INDEX idx_payable_adjustments_tenant_id_payable_id ON payable_adjustments (tenant_id, payable_id);
CREATE INDEX idx_financial_accounts_tenant_id_company_id ON financial_accounts (tenant_id, company_id);
CREATE INDEX idx_bank_accounts_tenant_id_financial_account_id ON bank_accounts (tenant_id, financial_account_id);
CREATE INDEX idx_cash_registers_tenant_id_company_id ON cash_registers (tenant_id, company_id);
CREATE INDEX idx_cash_registers_tenant_id_branch_id_company_id ON cash_registers (tenant_id, branch_id, company_id);
CREATE INDEX idx_cash_registers_tenant_id_financial_account_id_company_id ON cash_registers (tenant_id, financial_account_id, company_id);
CREATE INDEX idx_cash_sessions_tenant_id_cash_register_id ON cash_sessions (tenant_id, cash_register_id);
CREATE INDEX idx_cash_transactions_tenant_id_cash_register_id ON cash_transactions (tenant_id, cash_register_id);
CREATE INDEX idx_cash_transactions_tenant_id_cash_register_id_c_236 ON cash_transactions (tenant_id, cash_register_id, cash_session_id);
CREATE INDEX idx_bank_transactions_tenant_id_bank_account_id ON bank_transactions (tenant_id, bank_account_id);
CREATE INDEX idx_bank_reconciliations_tenant_id_bank_account_id ON bank_reconciliations (tenant_id, bank_account_id);
CREATE INDEX idx_bank_reconciliation_lines_tenant_id_bank_recon_239 ON bank_reconciliation_lines (tenant_id, bank_reconciliation_id);
CREATE INDEX idx_bank_reconciliation_lines_tenant_id_bank_transaction_id ON bank_reconciliation_lines (tenant_id, bank_transaction_id);
CREATE INDEX idx_bank_reconciliation_lines_tenant_id_cash_transaction_id ON bank_reconciliation_lines (tenant_id, cash_transaction_id);
CREATE INDEX idx_payment_transactions_tenant_id_company_id ON payment_transactions (tenant_id, company_id);
CREATE INDEX idx_financial_transfers_tenant_id_company_id ON financial_transfers (tenant_id, company_id);
CREATE INDEX idx_financial_transfers_tenant_id_source_financial_244 ON financial_transfers (tenant_id, source_financial_account_id, company_id);
CREATE INDEX idx_financial_transfers_tenant_id_destination_fina_245 ON financial_transfers (tenant_id, destination_financial_account_id, company_id);
CREATE INDEX idx_chart_of_accounts_tenant_id_company_id ON chart_of_accounts (tenant_id, company_id);
CREATE INDEX idx_accounts_tenant_id_chart_of_accounts_id ON accounts (tenant_id, chart_of_accounts_id);
CREATE INDEX idx_accounts_tenant_id_chart_of_accounts_id_parent_248 ON accounts (tenant_id, chart_of_accounts_id, parent_account_id);
CREATE INDEX idx_accounting_periods_tenant_id_company_id ON accounting_periods (tenant_id, company_id);
CREATE INDEX idx_accounting_journals_tenant_id_company_id ON accounting_journals (tenant_id, company_id);
CREATE INDEX idx_accounting_journals_tenant_id_default_numberin_251 ON accounting_journals (tenant_id, default_numbering_sequence_id);
CREATE INDEX idx_journal_entries_tenant_id_company_id ON journal_entries (tenant_id, company_id);
CREATE INDEX idx_journal_entries_tenant_id_accounting_period_id_253 ON journal_entries (tenant_id, accounting_period_id, company_id);
CREATE INDEX idx_journal_entries_tenant_id_accounting_journal_i_254 ON journal_entries (tenant_id, accounting_journal_id, company_id);
CREATE INDEX idx_journal_entries_tenant_id_reversal_of_entry_id ON journal_entries (tenant_id, reversal_of_entry_id);
CREATE INDEX idx_journal_entry_lines_tenant_id_journal_entry_id ON journal_entry_lines (tenant_id, journal_entry_id);
CREATE INDEX idx_journal_entry_lines_tenant_id_account_id ON journal_entry_lines (tenant_id, account_id);
CREATE INDEX idx_journal_entry_lines_tenant_id_cost_center_id ON journal_entry_lines (tenant_id, cost_center_id);
CREATE INDEX idx_journal_entry_lines_tenant_id_business_partner_id ON journal_entry_lines (tenant_id, business_partner_id);
CREATE INDEX idx_accounting_document_links_tenant_id_journal_entry_id ON accounting_document_links (tenant_id, journal_entry_id);
CREATE INDEX idx_accounting_closures_tenant_id_company_id ON accounting_closures (tenant_id, company_id);
CREATE INDEX idx_accounting_closures_tenant_id_accounting_perio_262 ON accounting_closures (tenant_id, accounting_period_id, company_id);
CREATE INDEX idx_accounting_opening_balances_tenant_id_company_id ON accounting_opening_balances (tenant_id, company_id);
CREATE INDEX idx_accounting_opening_balances_tenant_id_accounti_264 ON accounting_opening_balances (tenant_id, accounting_period_id, company_id);
CREATE INDEX idx_accounting_opening_balances_tenant_id_account_id ON accounting_opening_balances (tenant_id, account_id);
CREATE INDEX idx_accounting_opening_balances_tenant_id_cost_center_id ON accounting_opening_balances (tenant_id, cost_center_id);
CREATE INDEX idx_accounting_opening_balances_tenant_id_business_267 ON accounting_opening_balances (tenant_id, business_partner_id);
CREATE INDEX idx_accounting_cost_allocations_tenant_id_journal__268 ON accounting_cost_allocations (tenant_id, journal_entry_line_id);
CREATE INDEX idx_accounting_cost_allocations_tenant_id_cost_center_id ON accounting_cost_allocations (tenant_id, cost_center_id);
CREATE INDEX idx_accounting_period_locks_tenant_id_company_id ON accounting_period_locks (tenant_id, company_id);
CREATE INDEX idx_accounting_period_locks_tenant_id_accounting_p_271 ON accounting_period_locks (tenant_id, accounting_period_id, company_id);
CREATE INDEX idx_document_types_tenant_id_company_id ON document_types (tenant_id, company_id);
CREATE INDEX idx_document_sequences_tenant_id_company_id ON document_sequences (tenant_id, company_id);
CREATE INDEX idx_document_sequences_tenant_id_branch_id_company_id ON document_sequences (tenant_id, branch_id, company_id);
CREATE INDEX idx_document_sequences_tenant_id_document_type_id ON document_sequences (tenant_id, document_type_id);
CREATE INDEX idx_document_versions_tenant_id_document_attachment_id ON document_versions (tenant_id, document_attachment_id);
CREATE INDEX idx_document_approval_steps_tenant_id_document_approval_id ON document_approval_steps (tenant_id, document_approval_id);
CREATE INDEX idx_electronic_documents_tenant_id_company_id ON electronic_documents (tenant_id, company_id);
CREATE INDEX idx_electronic_document_events_tenant_id_electroni_279 ON electronic_document_events (tenant_id, electronic_document_id);
CREATE INDEX idx_electronic_document_transmissions_tenant_id_el_280 ON electronic_document_transmissions (tenant_id, electronic_document_id);
CREATE INDEX idx_electronic_document_responses_tenant_id_electr_281 ON electronic_document_responses (tenant_id, electronic_document_transmission_id);
CREATE INDEX idx_electronic_document_artifacts_tenant_id_electr_282 ON electronic_document_artifacts (tenant_id, electronic_document_id);
CREATE INDEX idx_report_parameters_tenant_id_report_definition_id ON report_parameters (tenant_id, report_definition_id);
CREATE INDEX idx_saved_reports_tenant_id_report_definition_id ON saved_reports (tenant_id, report_definition_id);
CREATE INDEX idx_dashboard_widgets_tenant_id_dashboard_definition_id ON dashboard_widgets (tenant_id, dashboard_definition_id);
CREATE INDEX idx_report_execution_history_tenant_id_report_definition_id ON report_execution_history (tenant_id, report_definition_id);
CREATE INDEX idx_report_execution_history_tenant_id_saved_report_id ON report_execution_history (tenant_id, saved_report_id);

-- CHECKs locales que complementan las relaciones entre tablas.
ALTER TABLE bank_reconciliation_lines ADD CONSTRAINT ck_bank_reconciliation_lines_exactly_one_source CHECK (
    (bank_transaction_id IS NOT NULL AND cash_transaction_id IS NULL) OR
    (bank_transaction_id IS NULL AND cash_transaction_id IS NOT NULL)
);
ALTER TABLE unit_conversions ADD CONSTRAINT ck_unit_conversions_positive_factor CHECK (conversion_factor > 0);
ALTER TABLE product_attribute_values ADD CONSTRAINT ck_product_attribute_values_exactly_one_value CHECK (num_nonnulls(value_text, value_numeric, value_boolean, value_date) = 1);
ALTER TABLE journal_entry_lines ADD CONSTRAINT ck_journal_entry_lines_amounts CHECK (debit_amount >= 0 AND credit_amount >= 0 AND NOT (debit_amount > 0 AND credit_amount > 0));
ALTER TABLE stock_transfers ADD CONSTRAINT ck_stock_transfers_different_warehouses CHECK (source_warehouse_id <> destination_warehouse_id);
ALTER TABLE financial_transfers ADD CONSTRAINT ck_financial_transfers_different_accounts CHECK (source_financial_account_id <> destination_financial_account_id);
-- RELACIONES QUE SIGUEN PENDIENTES DE UNA DECISIÓN O VALIDACIÓN DE NEGOCIO:
-- 1. document_id/source_document_id/source_reference_id son referencias polimórficas; no tienen FK real.
-- 2. Debe definirse el ámbito tenant-wide/company-wide de products, business_partners,
--    categorías, marcas y listas de precios.
-- 3. platform_role_id y user_id son UUID externos de PLATFORM_DB; requieren validación en la capa de aplicación.
-- 4. La asignación de roles CUSTOMER/SUPPLIER se comprueba al crear perfiles; las operaciones históricas
--    de vigencia de roles deben coordinarse con el ciclo de vida de esos perfiles.
-- 5. stock_balances usa (tenant, company, warehouse, product, variant) como granularidad inicial;
--    si se activan ubicaciones/lotes/series deberá ampliarse su clave única.
-- 6. fiscal_periods y accounting_periods permanecen separados hasta confirmar si representan conceptos distintos.
-- 7. Los límites de asignación de pagos, balance débito/crédito, totales de documentos y conciliaciones
--    que dependen de varias filas requieren operaciones transaccionales y validación de dominio.
-- 8. Los estados y numeraciones legales dependen del país, serie, autoridad fiscal y política de retención.
-- 9. RLS no se activa aquí: requiere definir roles de conexión y contexto de tenant del runtime.
-- 10. ON DELETE/ON UPDATE RESTRICT se mantiene como política conservadora pendiente de aprobación.


-- ---------------------------------------------------------------------------
-- Relaciones de almacenes asignados a membresías.
-- company_id permite verificar que la membresía y el almacén pertenecen
-- a la misma empresa y al mismo tenant.
-- ---------------------------------------------------------------------------
ALTER TABLE warehouse_assignments
    ADD CONSTRAINT fk_warehouse_assignments_membership_company
    FOREIGN KEY (tenant_id, company_membership_id, company_id)
    REFERENCES company_memberships (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_warehouse_assignments_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT ck_warehouse_assignments_validity
    CHECK (valid_until IS NULL OR valid_until > valid_from);

CREATE INDEX idx_warehouse_assignments_membership
    ON warehouse_assignments (tenant_id, company_membership_id, company_id);
CREATE INDEX idx_warehouse_assignments_warehouse
    ON warehouse_assignments (tenant_id, warehouse_id, company_id);
CREATE INDEX idx_purchase_requests_cost_center
    ON purchase_requests (tenant_id, company_id, cost_center_id);
CREATE INDEX idx_accounting_opening_balances_cost_center_company
    ON accounting_opening_balances (tenant_id, company_id, cost_center_id);

-- ---------------------------------------------------------------------------
-- operational_role_scopes: platform_role_id es una referencia externa.
-- Las referencias a empresa/sucursal/almacén sí se validan localmente.
-- ---------------------------------------------------------------------------
ALTER TABLE operational_role_scopes
    ADD CONSTRAINT fk_operational_role_scopes_company
    FOREIGN KEY (tenant_id, company_id)
    REFERENCES companies (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_operational_role_scopes_branch_company
    FOREIGN KEY (tenant_id, branch_id, company_id)
    REFERENCES branches (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_operational_role_scopes_warehouse_company
    FOREIGN KEY (tenant_id, warehouse_id, company_id)
    REFERENCES warehouses (tenant_id, id, company_id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT ck_operational_role_scopes_company_required
    CHECK ((branch_id IS NULL AND warehouse_id IS NULL) OR company_id IS NOT NULL);

CREATE INDEX idx_operational_role_scopes_company
    ON operational_role_scopes (tenant_id, company_id);
CREATE INDEX idx_operational_role_scopes_branch
    ON operational_role_scopes (tenant_id, branch_id, company_id);
CREATE INDEX idx_operational_role_scopes_warehouse
    ON operational_role_scopes (tenant_id, warehouse_id, company_id);

-- ---------------------------------------------------------------------------
-- Impuestos por línea: relaciones normalizadas recomendadas en el diccionario.
-- ---------------------------------------------------------------------------
ALTER TABLE sales_invoice_line_taxes
    ADD CONSTRAINT fk_sales_invoice_line_taxes_invoice_line
    FOREIGN KEY (tenant_id, sales_invoice_line_id)
    REFERENCES sales_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_sales_invoice_line_taxes_tax
    FOREIGN KEY (tenant_id, tax_id)
    REFERENCES taxes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT uq_sales_invoice_line_taxes_line_number
    UNIQUE (tenant_id, sales_invoice_line_id, line_number),
    ADD CONSTRAINT ck_sales_invoice_line_taxes_values
    CHECK (tax_rate_snapshot >= 0 AND taxable_base >= 0 AND tax_amount >= 0);

ALTER TABLE purchase_invoice_line_taxes
    ADD CONSTRAINT fk_purchase_invoice_line_taxes_invoice_line
    FOREIGN KEY (tenant_id, purchase_invoice_line_id)
    REFERENCES purchase_invoice_lines (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT fk_purchase_invoice_line_taxes_tax
    FOREIGN KEY (tenant_id, tax_id)
    REFERENCES taxes (tenant_id, id)
    ON DELETE RESTRICT ON UPDATE RESTRICT,
    ADD CONSTRAINT uq_purchase_invoice_line_taxes_line_number
    UNIQUE (tenant_id, purchase_invoice_line_id, line_number),
    ADD CONSTRAINT ck_purchase_invoice_line_taxes_values
    CHECK (tax_rate_snapshot >= 0 AND taxable_base >= 0 AND tax_amount >= 0);

CREATE INDEX idx_sales_invoice_line_taxes_tax
    ON sales_invoice_line_taxes (tenant_id, tax_id);
CREATE INDEX idx_purchase_invoice_line_taxes_tax
    ON purchase_invoice_line_taxes (tenant_id, tax_id);

-- ---------------------------------------------------------------------------
-- Claves naturales expresamente declaradas en el diccionario.
-- ---------------------------------------------------------------------------
ALTER TABLE companies
    ADD CONSTRAINT uq_companies_tenant_company_code UNIQUE (tenant_id, company_code);
ALTER TABLE branches
    ADD CONSTRAINT uq_branches_tenant_company_branch_code UNIQUE (tenant_id, company_id, branch_code);
ALTER TABLE organizational_units
    ADD CONSTRAINT uq_org_units_tenant_company_unit_code UNIQUE (tenant_id, company_id, unit_code);
ALTER TABLE cost_centers
    ADD CONSTRAINT uq_cost_centers_tenant_company_code UNIQUE (tenant_id, company_id, cost_center_code);
ALTER TABLE accounts
    ADD CONSTRAINT uq_accounts_tenant_chart_account_code UNIQUE (tenant_id, chart_of_accounts_id, account_code);

-- ---------------------------------------------------------------------------
-- Restricciones locales de dominio.
-- ---------------------------------------------------------------------------
ALTER TABLE product_prices
    ADD CONSTRAINT ck_product_prices_nonnegative CHECK (unit_price >= 0),
    ADD CONSTRAINT ck_product_prices_minimum_quantity CHECK (minimum_quantity IS NULL OR minimum_quantity > 0),
    ADD CONSTRAINT ck_product_prices_valid_range CHECK (NOT isempty(valid_during));

ALTER TABLE price_list_items
    ADD CONSTRAINT ck_price_list_items_nonnegative CHECK (unit_price >= 0),
    ADD CONSTRAINT ck_price_list_items_minimum_quantity CHECK (minimum_quantity > 0),
    ADD CONSTRAINT ck_price_list_items_valid_range CHECK (valid_during IS NULL OR NOT isempty(valid_during));

ALTER TABLE customer_profiles
    ADD CONSTRAINT ck_customer_profiles_credit_limit CHECK (credit_limit IS NULL OR credit_limit >= 0),
    ADD CONSTRAINT ck_customer_profiles_credit_days CHECK (credit_days IS NULL OR credit_days >= 0);

ALTER TABLE supplier_profiles
    ADD CONSTRAINT ck_supplier_profiles_lead_time CHECK (default_lead_time_days IS NULL OR default_lead_time_days >= 0);

ALTER TABLE partner_payment_terms
    ADD CONSTRAINT ck_partner_payment_terms_due_days CHECK (due_days >= 0),
    ADD CONSTRAINT ck_partner_payment_terms_discount_days CHECK (discount_days IS NULL OR discount_days >= 0),
    ADD CONSTRAINT ck_partner_payment_terms_discount_pct CHECK (discount_percentage IS NULL OR discount_percentage BETWEEN 0 AND 100),
    ADD CONSTRAINT ck_partner_payment_terms_direction CHECK (transaction_direction IN ('receivable', 'payable'));

ALTER TABLE tax_rates
    ADD CONSTRAINT ck_tax_rates_nonnegative CHECK (rate >= 0),
    ADD CONSTRAINT ck_tax_rates_valid_range CHECK (NOT isempty(valid_during));

ALTER TABLE sales_quotes
    ADD CONSTRAINT ck_sales_quotes_date_order CHECK (expires_on IS NULL OR expires_on >= issued_on),
    ADD CONSTRAINT ck_sales_quotes_totals CHECK (subtotal >= 0 AND discount_total >= 0 AND tax_total >= 0 AND grand_total >= 0);
ALTER TABLE sales_orders
    ADD CONSTRAINT ck_sales_orders_totals CHECK (subtotal >= 0 AND discount_total >= 0 AND tax_total >= 0 AND grand_total >= 0);
ALTER TABLE sales_invoices
    ADD CONSTRAINT ck_sales_invoices_totals CHECK (subtotal >= 0 AND discount_total >= 0 AND tax_total >= 0 AND grand_total >= 0);
ALTER TABLE purchase_orders
    ADD CONSTRAINT ck_purchase_orders_totals CHECK (subtotal >= 0 AND discount_total >= 0 AND tax_total >= 0 AND grand_total >= 0);
ALTER TABLE purchase_invoices
    ADD CONSTRAINT ck_purchase_invoices_totals CHECK (subtotal >= 0 AND discount_total >= 0 AND tax_total >= 0 AND grand_total >= 0);

ALTER TABLE sales_quote_lines
    ADD CONSTRAINT uq_sales_quote_lines_number UNIQUE (tenant_id, sales_quote_id, line_number),
    ADD CONSTRAINT ck_sales_quote_lines_amounts CHECK (quantity > 0 AND unit_price >= 0 AND discount_amount >= 0 AND line_subtotal >= 0 AND line_tax_total >= 0 AND line_total >= 0);
ALTER TABLE sales_order_lines
    ADD CONSTRAINT uq_sales_order_lines_number UNIQUE (tenant_id, sales_order_id, line_number),
    ADD CONSTRAINT ck_sales_order_lines_amounts CHECK (quantity > 0 AND unit_price >= 0 AND discount_amount >= 0 AND line_subtotal >= 0 AND line_tax_total >= 0 AND line_total >= 0);
ALTER TABLE sales_invoice_lines
    ADD CONSTRAINT uq_sales_invoice_lines_number UNIQUE (tenant_id, sales_invoice_id, line_number),
    ADD CONSTRAINT ck_sales_invoice_lines_amounts CHECK (quantity > 0 AND unit_price >= 0 AND discount_amount >= 0 AND line_subtotal >= 0 AND line_tax_total >= 0 AND line_total >= 0);
ALTER TABLE purchase_request_lines
    ADD CONSTRAINT uq_purchase_request_lines_number UNIQUE (tenant_id, purchase_request_id, line_number),
    ADD CONSTRAINT ck_purchase_request_lines_quantity CHECK (quantity > 0 AND (estimated_unit_price IS NULL OR estimated_unit_price >= 0));
ALTER TABLE purchase_order_lines
    ADD CONSTRAINT uq_purchase_order_lines_number UNIQUE (tenant_id, purchase_order_id, line_number),
    ADD CONSTRAINT ck_purchase_order_lines_amounts CHECK (quantity_ordered > 0 AND unit_price >= 0 AND discount_amount >= 0 AND line_subtotal >= 0 AND line_tax_total >= 0 AND line_total >= 0);
ALTER TABLE purchase_invoice_lines
    ADD CONSTRAINT uq_purchase_invoice_lines_number UNIQUE (tenant_id, purchase_invoice_id, line_number),
    ADD CONSTRAINT ck_purchase_invoice_lines_amounts CHECK (quantity > 0 AND unit_price >= 0 AND discount_amount >= 0 AND line_subtotal >= 0 AND line_tax_total >= 0 AND line_total >= 0);

ALTER TABLE stock_transfer_lines
    ADD CONSTRAINT uq_stock_transfer_lines_number UNIQUE (tenant_id, stock_transfer_id, line_number),
    ADD CONSTRAINT ck_stock_transfer_lines_quantities CHECK (quantity_requested > 0 AND (quantity_shipped IS NULL OR quantity_shipped >= 0) AND (quantity_received IS NULL OR quantity_received >= 0));
ALTER TABLE stock_movement_lines
    ADD CONSTRAINT uq_stock_movement_lines_number UNIQUE (tenant_id, stock_movement_id, line_number),
    ADD CONSTRAINT ck_stock_movement_lines_quantity CHECK (quantity > 0 AND quantity_base > 0 AND (unit_cost IS NULL OR unit_cost >= 0) AND (total_cost IS NULL OR total_cost >= 0));
ALTER TABLE stock_adjustment_lines
    ADD CONSTRAINT uq_stock_adjustment_lines_number UNIQUE (tenant_id, stock_adjustment_id, line_number),
    ADD CONSTRAINT ck_stock_adjustment_lines_cost CHECK (unit_cost IS NULL OR unit_cost >= 0);
ALTER TABLE stock_count_lines
    ADD CONSTRAINT uq_stock_count_lines_number UNIQUE (tenant_id, stock_count_id, line_number),
    ADD CONSTRAINT ck_stock_count_lines_quantities CHECK (system_quantity >= 0 AND (counted_quantity IS NULL OR counted_quantity >= 0));
ALTER TABLE stock_balances
    ADD CONSTRAINT ck_stock_balances_consistency
    CHECK (quantity_available = quantity_on_hand - quantity_reserved AND version >= 0);

-- NULL de product_variant_id se trata como un valor de dimensión real (PostgreSQL 15+).
CREATE UNIQUE INDEX uq_stock_balances_dimension
    ON stock_balances (tenant_id, company_id, warehouse_id, product_id, product_variant_id) NULLS NOT DISTINCT;

ALTER TABLE receivables
    ADD CONSTRAINT ck_receivables_amount CHECK (original_amount >= 0 AND due_on >= issued_on);
ALTER TABLE receivable_installments
    ADD CONSTRAINT uq_receivable_installments_number UNIQUE (tenant_id, receivable_id, installment_number),
    ADD CONSTRAINT ck_receivable_installments_amount CHECK (installment_amount > 0);
ALTER TABLE customer_payments
    ADD CONSTRAINT ck_customer_payments_amount CHECK (amount_received > 0);
ALTER TABLE customer_payment_allocations
    ADD CONSTRAINT ck_customer_payment_allocations_amount CHECK (allocated_amount > 0);
ALTER TABLE customer_payment_methods
    ADD CONSTRAINT ck_customer_payment_methods_amount CHECK (amount > 0);
ALTER TABLE customer_credit_limits
    ADD CONSTRAINT ck_customer_credit_limits_amount CHECK (credit_limit >= 0 AND NOT isempty(valid_during));
ALTER TABLE payables
    ADD CONSTRAINT ck_payables_amount CHECK (original_amount >= 0 AND due_on >= issued_on);
ALTER TABLE payable_installments
    ADD CONSTRAINT uq_payable_installments_number UNIQUE (tenant_id, payable_id, installment_number),
    ADD CONSTRAINT ck_payable_installments_amount CHECK (installment_amount > 0);
ALTER TABLE supplier_payments
    ADD CONSTRAINT ck_supplier_payments_amount CHECK (amount_paid > 0);
ALTER TABLE supplier_payment_allocations
    ADD CONSTRAINT ck_supplier_payment_allocations_amount CHECK (allocated_amount > 0);

ALTER TABLE financial_accounts
    ADD CONSTRAINT uq_financial_accounts_company_code UNIQUE (tenant_id, company_id, account_code);
ALTER TABLE cash_registers
    ADD CONSTRAINT uq_cash_registers_branch_code UNIQUE (tenant_id, company_id, branch_id, register_code);
ALTER TABLE cash_sessions
    ADD CONSTRAINT ck_cash_sessions_amounts CHECK (opening_amount >= 0 AND (counted_amount IS NULL OR counted_amount >= 0) AND (expected_amount IS NULL OR expected_amount >= 0));
ALTER TABLE cash_transactions
    ADD CONSTRAINT ck_cash_transactions_amount CHECK (amount > 0);
ALTER TABLE bank_transactions
    ADD CONSTRAINT ck_bank_transactions_amount CHECK (amount <> 0);
ALTER TABLE bank_reconciliations
    ADD CONSTRAINT ck_bank_reconciliations_period CHECK (period_start <= period_end);
ALTER TABLE payment_transactions
    ADD CONSTRAINT ck_payment_transactions_amount CHECK (amount > 0),
    ADD CONSTRAINT ck_payment_transactions_direction CHECK (payment_direction IN ('incoming', 'outgoing'));
ALTER TABLE financial_transfers
    ADD CONSTRAINT ck_financial_transfers_amount CHECK (amount > 0 AND (exchange_rate IS NULL OR exchange_rate > 0));

ALTER TABLE accounts
    ADD CONSTRAINT ck_accounts_level CHECK (level > 0);
ALTER TABLE accounting_periods
    ADD CONSTRAINT ck_accounting_periods_date_order CHECK (starts_on <= ends_on),
    ADD CONSTRAINT uq_accounting_periods_company_year_period UNIQUE (tenant_id, company_id, fiscal_year, period_number);
ALTER TABLE journal_entries
    ADD CONSTRAINT uq_journal_entries_number UNIQUE (tenant_id, company_id, accounting_journal_id, entry_number),
    ADD CONSTRAINT ck_journal_entries_exchange_rate CHECK (exchange_rate IS NULL OR exchange_rate > 0);
ALTER TABLE journal_entry_lines
    ADD CONSTRAINT uq_journal_entry_lines_number UNIQUE (tenant_id, journal_entry_id, line_number);
ALTER TABLE accounting_cost_allocations
    ADD CONSTRAINT ck_accounting_cost_allocations_values CHECK (
        (allocation_percentage IS NULL OR allocation_percentage BETWEEN 0 AND 100)
        AND (allocated_amount IS NULL OR allocated_amount >= 0)
    );
ALTER TABLE accounting_opening_balances
    ADD CONSTRAINT ck_accounting_opening_balances_amounts CHECK (debit_amount >= 0 AND credit_amount >= 0 AND NOT (debit_amount > 0 AND credit_amount > 0));

ALTER TABLE document_sequences
    ADD CONSTRAINT ck_document_sequences_next_value CHECK (next_value > 0),
    ADD CONSTRAINT ck_document_sequences_padding CHECK (padding_length >= 0),
    ADD CONSTRAINT ck_document_sequences_valid_range CHECK (valid_during IS NULL OR NOT isempty(valid_during));
ALTER TABLE document_attachments
    ADD CONSTRAINT ck_document_attachments_file_size CHECK (file_size_bytes >= 0);
ALTER TABLE document_versions
    ADD CONSTRAINT uq_document_versions_attachment_version UNIQUE (tenant_id, document_attachment_id, version_number),
    ADD CONSTRAINT ck_document_versions_file_size CHECK (file_size_bytes >= 0 AND version_number > 0);
ALTER TABLE document_approval_steps
    ADD CONSTRAINT uq_document_approval_steps_number UNIQUE (tenant_id, document_approval_id, step_number);

ALTER TABLE electronic_document_transmissions
    ADD CONSTRAINT uq_electronic_document_transmissions_attempt UNIQUE (tenant_id, electronic_document_id, attempt_number),
    ADD CONSTRAINT ck_electronic_document_transmissions_http_status CHECK (http_status IS NULL OR http_status BETWEEN 100 AND 599);
ALTER TABLE report_parameters
    ADD CONSTRAINT uq_report_parameters_code UNIQUE (tenant_id, report_definition_id, parameter_code);
ALTER TABLE dashboard_widgets
    ADD CONSTRAINT uq_dashboard_widgets_code UNIQUE (tenant_id, dashboard_definition_id, widget_code),
    ADD CONSTRAINT ck_dashboard_widgets_layout_object CHECK (jsonb_typeof(layout_configuration) = 'object');
ALTER TABLE report_execution_history
    ADD CONSTRAINT ck_report_execution_history_duration CHECK (duration_ms IS NULL OR duration_ms >= 0),
    ADD CONSTRAINT ck_report_execution_history_row_count CHECK (row_count IS NULL OR row_count >= 0);

-- ---------------------------------------------------------------------------
-- Un perfil de cliente/proveedor exige el rol comercial correspondiente.
-- partner_roles conserva la vigencia; aquí se exige que el rol exista.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validate_business_partner_profile_role()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    expected_role_code VARCHAR(20);
BEGIN
    expected_role_code := CASE TG_TABLE_NAME
        WHEN 'customer_profiles' THEN 'CUSTOMER'
        WHEN 'supplier_profiles' THEN 'SUPPLIER'
        ELSE NULL
    END;

    IF expected_role_code IS NULL THEN
        RETURN NEW;
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM partner_roles
         WHERE tenant_id = NEW.tenant_id
           AND business_partner_id = NEW.business_partner_id
           AND role_code = expected_role_code
    ) THEN
        RAISE EXCEPTION 'Business partner % must have role % before creating its profile',
            NEW.business_partner_id, expected_role_code;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_customer_profiles_require_customer_role
BEFORE INSERT OR UPDATE OF tenant_id, business_partner_id
ON customer_profiles
FOR EACH ROW
EXECUTE FUNCTION validate_business_partner_profile_role();

CREATE TRIGGER trg_supplier_profiles_require_supplier_role
BEFORE INSERT OR UPDATE OF tenant_id, business_partner_id
ON supplier_profiles
FOR EACH ROW
EXECUTE FUNCTION validate_business_partner_profile_role();

CREATE OR REPLACE FUNCTION prevent_removing_partner_role_used_by_profile()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    IF OLD.role_code = 'CUSTOMER'
       AND EXISTS (
           SELECT 1 FROM customer_profiles
            WHERE tenant_id = OLD.tenant_id
              AND business_partner_id = OLD.business_partner_id
       ) THEN
        RAISE EXCEPTION 'Cannot remove CUSTOMER role while customer profile exists';
    END IF;

    IF OLD.role_code = 'SUPPLIER'
       AND EXISTS (
           SELECT 1 FROM supplier_profiles
            WHERE tenant_id = OLD.tenant_id
              AND business_partner_id = OLD.business_partner_id
       ) THEN
        RAISE EXCEPTION 'Cannot remove SUPPLIER role while supplier profile exists';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_partner_roles_protect_profiles_delete
BEFORE DELETE ON partner_roles
FOR EACH ROW
EXECUTE FUNCTION prevent_removing_partner_role_used_by_profile();

CREATE TRIGGER trg_partner_roles_protect_profiles_update
BEFORE UPDATE OF tenant_id, business_partner_id, role_code ON partner_roles
FOR EACH ROW
EXECUTE FUNCTION prevent_removing_partner_role_used_by_profile();

-- ---------------------------------------------------------------------------
-- EXCLUDE: las tasas de un mismo impuesto y jurisdicción no pueden solaparse.
-- Separamos jurisdicción NULL para que la regla también se aplique a tasas
-- generales sin jurisdicción específica.
-- ---------------------------------------------------------------------------
ALTER TABLE tax_rates
    ADD CONSTRAINT ex_tax_rates_jurisdiction_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        tax_id WITH =,
        jurisdiction_id WITH =,
        valid_during WITH &&
    ) WHERE (jurisdiction_id IS NOT NULL);

ALTER TABLE tax_rates
    ADD CONSTRAINT ex_tax_rates_general_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        tax_id WITH =,
        valid_during WITH &&
    ) WHERE (jurisdiction_id IS NULL);

-- ---------------------------------------------------------------------------
-- Triggers para reglas referenciales que una FK convencional no puede
-- garantizar sin duplicar company_id/warehouse_id en cada línea.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION validate_stock_movement_line_locations()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    movement_warehouse_id BIGINT;
    location_warehouse_id BIGINT;
BEGIN
    SELECT warehouse_id
      INTO movement_warehouse_id
      FROM stock_movements
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.stock_movement_id;

    IF movement_warehouse_id IS NULL THEN
        RAISE EXCEPTION 'Stock movement % does not exist for tenant %', NEW.stock_movement_id, NEW.tenant_id;
    END IF;

    IF NEW.source_location_id IS NOT NULL THEN
        SELECT warehouse_id INTO location_warehouse_id
          FROM warehouse_locations
         WHERE tenant_id = NEW.tenant_id AND id = NEW.source_location_id;
        IF location_warehouse_id IS DISTINCT FROM movement_warehouse_id THEN
            RAISE EXCEPTION 'Source location must belong to movement warehouse';
        END IF;
    END IF;

    IF NEW.destination_location_id IS NOT NULL THEN
        SELECT warehouse_id INTO location_warehouse_id
          FROM warehouse_locations
         WHERE tenant_id = NEW.tenant_id AND id = NEW.destination_location_id;
        IF location_warehouse_id IS DISTINCT FROM movement_warehouse_id THEN
            RAISE EXCEPTION 'Destination location must belong to movement warehouse';
        END IF;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_validate_stock_movement_line_locations
BEFORE INSERT OR UPDATE OF tenant_id, stock_movement_id, source_location_id, destination_location_id
ON stock_movement_lines
FOR EACH ROW
EXECUTE FUNCTION validate_stock_movement_line_locations();

CREATE OR REPLACE FUNCTION validate_journal_line_cost_center_company()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    journal_company_id BIGINT;
    center_company_id BIGINT;
BEGIN
    IF NEW.cost_center_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT company_id INTO journal_company_id
      FROM journal_entries
     WHERE tenant_id = NEW.tenant_id AND id = NEW.journal_entry_id;

    SELECT company_id INTO center_company_id
      FROM cost_centers
     WHERE tenant_id = NEW.tenant_id AND id = NEW.cost_center_id;

    IF journal_company_id IS DISTINCT FROM center_company_id THEN
        RAISE EXCEPTION 'Cost center must belong to the journal entry company';
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_validate_journal_line_cost_center_company
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_id, cost_center_id
ON journal_entry_lines
FOR EACH ROW
EXECUTE FUNCTION validate_journal_line_cost_center_company();

CREATE OR REPLACE FUNCTION validate_allocation_cost_center_company()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    journal_company_id BIGINT;
    center_company_id BIGINT;
BEGIN
    SELECT je.company_id INTO journal_company_id
      FROM journal_entry_lines jel
      JOIN journal_entries je
        ON je.tenant_id = jel.tenant_id AND je.id = jel.journal_entry_id
     WHERE jel.tenant_id = NEW.tenant_id AND jel.id = NEW.journal_entry_line_id;

    SELECT company_id INTO center_company_id
      FROM cost_centers
     WHERE tenant_id = NEW.tenant_id AND id = NEW.cost_center_id;

    IF journal_company_id IS DISTINCT FROM center_company_id THEN
        RAISE EXCEPTION 'Allocated cost center must belong to journal entry company';
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_validate_allocation_cost_center_company
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_line_id, cost_center_id
ON accounting_cost_allocations
FOR EACH ROW
EXECUTE FUNCTION validate_allocation_cost_center_company();

-- La pertenencia a la misma factura para notas/devoluciones se valida aquí.
CREATE OR REPLACE FUNCTION validate_sales_invoice_line_origin()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    header_invoice_id BIGINT;
    line_invoice_id BIGINT;
    header_id BIGINT;
    origin_line_id BIGINT;
BEGIN
    IF TG_TABLE_NAME = 'sales_credit_note_lines' THEN
        header_id := NEW.sales_credit_note_id;
        origin_line_id := NEW.sales_invoice_line_id;
        SELECT sales_invoice_id INTO header_invoice_id FROM sales_credit_notes
         WHERE tenant_id = NEW.tenant_id AND id = header_id;
    ELSIF TG_TABLE_NAME = 'sales_debit_note_lines' THEN
        header_id := NEW.sales_debit_note_id;
        origin_line_id := NEW.sales_invoice_line_id;
        SELECT sales_invoice_id INTO header_invoice_id FROM sales_debit_notes
         WHERE tenant_id = NEW.tenant_id AND id = header_id;
    ELSE
        header_id := NEW.sales_return_id;
        origin_line_id := NEW.sales_invoice_line_id;
        SELECT sales_invoice_id INTO header_invoice_id FROM sales_returns
         WHERE tenant_id = NEW.tenant_id AND id = header_id;
    END IF;

    IF origin_line_id IS NULL OR header_invoice_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT sales_invoice_id INTO line_invoice_id FROM sales_invoice_lines
     WHERE tenant_id = NEW.tenant_id AND id = origin_line_id;

    IF header_invoice_id IS DISTINCT FROM line_invoice_id THEN
        RAISE EXCEPTION 'Origin invoice line must belong to the invoice referenced by document header';
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_sales_credit_note_line_origin
BEFORE INSERT OR UPDATE OF tenant_id, sales_credit_note_id, sales_invoice_line_id
ON sales_credit_note_lines FOR EACH ROW
EXECUTE FUNCTION validate_sales_invoice_line_origin();

CREATE TRIGGER trg_sales_debit_note_line_origin
BEFORE INSERT OR UPDATE OF tenant_id, sales_debit_note_id, sales_invoice_line_id
ON sales_debit_note_lines FOR EACH ROW
EXECUTE FUNCTION validate_sales_invoice_line_origin();

CREATE TRIGGER trg_sales_return_line_origin
BEFORE INSERT OR UPDATE OF tenant_id, sales_return_id, sales_invoice_line_id
ON sales_return_lines FOR EACH ROW
EXECUTE FUNCTION validate_sales_invoice_line_origin();

CREATE OR REPLACE FUNCTION validate_purchase_return_invoice_line_origin()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    header_invoice_id BIGINT;
    line_invoice_id BIGINT;
BEGIN
    SELECT purchase_invoice_id INTO header_invoice_id FROM purchase_returns
     WHERE tenant_id = NEW.tenant_id AND id = NEW.purchase_return_id;
    IF NEW.purchase_invoice_line_id IS NULL OR header_invoice_id IS NULL THEN
        RETURN NEW;
    END IF;
    SELECT purchase_invoice_id INTO line_invoice_id FROM purchase_invoice_lines
     WHERE tenant_id = NEW.tenant_id AND id = NEW.purchase_invoice_line_id;
    IF header_invoice_id IS DISTINCT FROM line_invoice_id THEN
        RAISE EXCEPTION 'Purchase return line must belong to invoice referenced by return header';
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_purchase_return_line_origin
BEFORE INSERT OR UPDATE OF tenant_id, purchase_return_id, purchase_invoice_line_id
ON purchase_return_lines FOR EACH ROW
EXECUTE FUNCTION validate_purchase_return_invoice_line_origin();

COMMIT;
