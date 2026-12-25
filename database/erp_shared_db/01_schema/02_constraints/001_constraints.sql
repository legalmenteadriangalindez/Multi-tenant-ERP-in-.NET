-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: constraints. PostgreSQL 15+.

ALTER TABLE public.companies ADD CONSTRAINT pk_companies PRIMARY KEY (id);

ALTER TABLE public.company_identifications ADD CONSTRAINT pk_company_identifications PRIMARY KEY (id);

ALTER TABLE public.company_addresses ADD CONSTRAINT pk_company_addresses PRIMARY KEY (id);

ALTER TABLE public.branches ADD CONSTRAINT pk_branches PRIMARY KEY (id);

ALTER TABLE public.branch_addresses ADD CONSTRAINT pk_branch_addresses PRIMARY KEY (id);

ALTER TABLE public.organizational_units ADD CONSTRAINT pk_organizational_units PRIMARY KEY (id);

ALTER TABLE public.cost_centers ADD CONSTRAINT pk_cost_centers PRIMARY KEY (id);

ALTER TABLE public.company_contacts ADD CONSTRAINT pk_company_contacts PRIMARY KEY (id);

ALTER TABLE public.fiscal_periods ADD CONSTRAINT pk_fiscal_periods PRIMARY KEY (id);

ALTER TABLE public.company_memberships ADD CONSTRAINT pk_company_memberships PRIMARY KEY (id);

ALTER TABLE public.branch_assignments ADD CONSTRAINT pk_branch_assignments PRIMARY KEY (id);

ALTER TABLE public.warehouse_assignments ADD CONSTRAINT pk_warehouse_assignments PRIMARY KEY (id);

ALTER TABLE public.operational_role_scopes ADD CONSTRAINT pk_operational_role_scopes PRIMARY KEY (id);

ALTER TABLE public.categories ADD CONSTRAINT pk_categories PRIMARY KEY (id);

ALTER TABLE public.brands ADD CONSTRAINT pk_brands PRIMARY KEY (id);

ALTER TABLE public.units_of_measure ADD CONSTRAINT pk_units_of_measure PRIMARY KEY (id);

ALTER TABLE public.unit_conversions ADD CONSTRAINT pk_unit_conversions PRIMARY KEY (id);

ALTER TABLE public.products ADD CONSTRAINT pk_products PRIMARY KEY (id);

ALTER TABLE public.product_variants ADD CONSTRAINT pk_product_variants PRIMARY KEY (id);

ALTER TABLE public.product_categories ADD CONSTRAINT pk_product_categories PRIMARY KEY (tenant_id, product_id, category_id);

ALTER TABLE public.product_barcodes ADD CONSTRAINT pk_product_barcodes PRIMARY KEY (id);

ALTER TABLE public.product_images ADD CONSTRAINT pk_product_images PRIMARY KEY (id);

ALTER TABLE public.services ADD CONSTRAINT pk_services PRIMARY KEY (id);

ALTER TABLE public.product_prices ADD CONSTRAINT pk_product_prices PRIMARY KEY (id);

ALTER TABLE public.price_lists ADD CONSTRAINT pk_price_lists PRIMARY KEY (id);

ALTER TABLE public.price_list_items ADD CONSTRAINT pk_price_list_items PRIMARY KEY (id);

ALTER TABLE public.product_attributes ADD CONSTRAINT pk_product_attributes PRIMARY KEY (id);

ALTER TABLE public.product_attribute_values ADD CONSTRAINT pk_product_attribute_values PRIMARY KEY (id);

ALTER TABLE public.business_partners ADD CONSTRAINT pk_business_partners PRIMARY KEY (id);

ALTER TABLE public.partner_roles ADD CONSTRAINT pk_partner_roles PRIMARY KEY (id);

ALTER TABLE public.partner_identifications ADD CONSTRAINT pk_partner_identifications PRIMARY KEY (id);

ALTER TABLE public.partner_contacts ADD CONSTRAINT pk_partner_contacts PRIMARY KEY (id);

ALTER TABLE public.partner_addresses ADD CONSTRAINT pk_partner_addresses PRIMARY KEY (id);

ALTER TABLE public.customer_profiles ADD CONSTRAINT pk_customer_profiles PRIMARY KEY (id);

ALTER TABLE public.supplier_profiles ADD CONSTRAINT pk_supplier_profiles PRIMARY KEY (id);

ALTER TABLE public.partner_payment_terms ADD CONSTRAINT pk_partner_payment_terms PRIMARY KEY (id);

ALTER TABLE public.partner_bank_accounts ADD CONSTRAINT pk_partner_bank_accounts PRIMARY KEY (id);

ALTER TABLE public.tax_categories ADD CONSTRAINT pk_tax_categories PRIMARY KEY (id);

ALTER TABLE public.taxes ADD CONSTRAINT pk_taxes PRIMARY KEY (id);

ALTER TABLE public.tax_rates ADD CONSTRAINT pk_tax_rates PRIMARY KEY (id);

ALTER TABLE public.tax_jurisdictions ADD CONSTRAINT pk_tax_jurisdictions PRIMARY KEY (id);

ALTER TABLE public.tax_exemptions ADD CONSTRAINT pk_tax_exemptions PRIMARY KEY (id);

ALTER TABLE public.tax_document_rules ADD CONSTRAINT pk_tax_document_rules PRIMARY KEY (id);

ALTER TABLE public.withholding_types ADD CONSTRAINT pk_withholding_types PRIMARY KEY (id);

ALTER TABLE public.sales_quotes ADD CONSTRAINT pk_sales_quotes PRIMARY KEY (id);

ALTER TABLE public.sales_quote_lines ADD CONSTRAINT pk_sales_quote_lines PRIMARY KEY (id);

ALTER TABLE public.sales_orders ADD CONSTRAINT pk_sales_orders PRIMARY KEY (id);

ALTER TABLE public.sales_order_lines ADD CONSTRAINT pk_sales_order_lines PRIMARY KEY (id);

ALTER TABLE public.sales_deliveries ADD CONSTRAINT pk_sales_deliveries PRIMARY KEY (id);

ALTER TABLE public.sales_delivery_lines ADD CONSTRAINT pk_sales_delivery_lines PRIMARY KEY (id);

ALTER TABLE public.sales_invoices ADD CONSTRAINT pk_sales_invoices PRIMARY KEY (id);

ALTER TABLE public.sales_invoice_lines ADD CONSTRAINT pk_sales_invoice_lines PRIMARY KEY (id);

ALTER TABLE public.sales_credit_notes ADD CONSTRAINT pk_sales_credit_notes PRIMARY KEY (id);

ALTER TABLE public.sales_credit_note_lines ADD CONSTRAINT pk_sales_credit_note_lines PRIMARY KEY (id);

ALTER TABLE public.sales_debit_notes ADD CONSTRAINT pk_sales_debit_notes PRIMARY KEY (id);

ALTER TABLE public.sales_debit_note_lines ADD CONSTRAINT pk_sales_debit_note_lines PRIMARY KEY (id);

ALTER TABLE public.sales_returns ADD CONSTRAINT pk_sales_returns PRIMARY KEY (id);

ALTER TABLE public.sales_return_lines ADD CONSTRAINT pk_sales_return_lines PRIMARY KEY (id);

ALTER TABLE public.sales_document_status_history ADD CONSTRAINT pk_sales_document_status_history PRIMARY KEY (id);

ALTER TABLE public.purchase_requests ADD CONSTRAINT pk_purchase_requests PRIMARY KEY (id);

ALTER TABLE public.purchase_request_lines ADD CONSTRAINT pk_purchase_request_lines PRIMARY KEY (id);

ALTER TABLE public.purchase_orders ADD CONSTRAINT pk_purchase_orders PRIMARY KEY (id);

ALTER TABLE public.purchase_order_lines ADD CONSTRAINT pk_purchase_order_lines PRIMARY KEY (id);

ALTER TABLE public.purchase_receipts ADD CONSTRAINT pk_purchase_receipts PRIMARY KEY (id);

ALTER TABLE public.purchase_receipt_lines ADD CONSTRAINT pk_purchase_receipt_lines PRIMARY KEY (id);

ALTER TABLE public.purchase_invoices ADD CONSTRAINT pk_purchase_invoices PRIMARY KEY (id);

ALTER TABLE public.purchase_invoice_lines ADD CONSTRAINT pk_purchase_invoice_lines PRIMARY KEY (id);

ALTER TABLE public.purchase_debit_notes ADD CONSTRAINT pk_purchase_debit_notes PRIMARY KEY (id);

ALTER TABLE public.purchase_credit_notes ADD CONSTRAINT pk_purchase_credit_notes PRIMARY KEY (id);

ALTER TABLE public.purchase_returns ADD CONSTRAINT pk_purchase_returns PRIMARY KEY (id);

ALTER TABLE public.purchase_return_lines ADD CONSTRAINT pk_purchase_return_lines PRIMARY KEY (id);

ALTER TABLE public.purchase_document_status_history ADD CONSTRAINT pk_purchase_document_status_history PRIMARY KEY (id);

ALTER TABLE public.warehouses ADD CONSTRAINT pk_warehouses PRIMARY KEY (id);

ALTER TABLE public.warehouse_locations ADD CONSTRAINT pk_warehouse_locations PRIMARY KEY (id);

ALTER TABLE public.stock_movements ADD CONSTRAINT pk_stock_movements PRIMARY KEY (id);

ALTER TABLE public.stock_movement_lines ADD CONSTRAINT pk_stock_movement_lines PRIMARY KEY (id);

ALTER TABLE public.stock_transfers ADD CONSTRAINT pk_stock_transfers PRIMARY KEY (id);

ALTER TABLE public.stock_transfer_lines ADD CONSTRAINT pk_stock_transfer_lines PRIMARY KEY (id);

ALTER TABLE public.stock_adjustments ADD CONSTRAINT pk_stock_adjustments PRIMARY KEY (id);

ALTER TABLE public.stock_adjustment_lines ADD CONSTRAINT pk_stock_adjustment_lines PRIMARY KEY (id);

ALTER TABLE public.stock_reservations ADD CONSTRAINT pk_stock_reservations PRIMARY KEY (id);

ALTER TABLE public.stock_lots ADD CONSTRAINT pk_stock_lots PRIMARY KEY (id);

ALTER TABLE public.stock_serial_numbers ADD CONSTRAINT pk_stock_serial_numbers PRIMARY KEY (id);

ALTER TABLE public.stock_counts ADD CONSTRAINT pk_stock_counts PRIMARY KEY (id);

ALTER TABLE public.stock_count_lines ADD CONSTRAINT pk_stock_count_lines PRIMARY KEY (id);

ALTER TABLE public.stock_cost_layers ADD CONSTRAINT pk_stock_cost_layers PRIMARY KEY (id);

ALTER TABLE public.stock_balances ADD CONSTRAINT pk_stock_balances PRIMARY KEY (id);

ALTER TABLE public.receivables ADD CONSTRAINT pk_receivables PRIMARY KEY (id);

ALTER TABLE public.receivable_installments ADD CONSTRAINT pk_receivable_installments PRIMARY KEY (id);

ALTER TABLE public.customer_payments ADD CONSTRAINT pk_customer_payments PRIMARY KEY (id);

ALTER TABLE public.customer_payment_allocations ADD CONSTRAINT pk_customer_payment_allocations PRIMARY KEY (id);

ALTER TABLE public.customer_payment_methods ADD CONSTRAINT pk_customer_payment_methods PRIMARY KEY (id);

ALTER TABLE public.receivable_adjustments ADD CONSTRAINT pk_receivable_adjustments PRIMARY KEY (id);

ALTER TABLE public.customer_credit_limits ADD CONSTRAINT pk_customer_credit_limits PRIMARY KEY (id);

ALTER TABLE public.payables ADD CONSTRAINT pk_payables PRIMARY KEY (id);

ALTER TABLE public.payable_installments ADD CONSTRAINT pk_payable_installments PRIMARY KEY (id);

ALTER TABLE public.supplier_payments ADD CONSTRAINT pk_supplier_payments PRIMARY KEY (id);

ALTER TABLE public.supplier_payment_allocations ADD CONSTRAINT pk_supplier_payment_allocations PRIMARY KEY (id);

ALTER TABLE public.payable_adjustments ADD CONSTRAINT pk_payable_adjustments PRIMARY KEY (id);

ALTER TABLE public.financial_accounts ADD CONSTRAINT pk_financial_accounts PRIMARY KEY (id);

ALTER TABLE public.bank_accounts ADD CONSTRAINT pk_bank_accounts PRIMARY KEY (id);

ALTER TABLE public.cash_registers ADD CONSTRAINT pk_cash_registers PRIMARY KEY (id);

ALTER TABLE public.cash_sessions ADD CONSTRAINT pk_cash_sessions PRIMARY KEY (id);

ALTER TABLE public.cash_transactions ADD CONSTRAINT pk_cash_transactions PRIMARY KEY (id);

ALTER TABLE public.bank_transactions ADD CONSTRAINT pk_bank_transactions PRIMARY KEY (id);

ALTER TABLE public.bank_reconciliations ADD CONSTRAINT pk_bank_reconciliations PRIMARY KEY (id);

ALTER TABLE public.bank_reconciliation_lines ADD CONSTRAINT pk_bank_reconciliation_lines PRIMARY KEY (id);

ALTER TABLE public.payment_transactions ADD CONSTRAINT pk_payment_transactions PRIMARY KEY (id);

ALTER TABLE public.financial_transfers ADD CONSTRAINT pk_financial_transfers PRIMARY KEY (id);

ALTER TABLE public.chart_of_accounts ADD CONSTRAINT pk_chart_of_accounts PRIMARY KEY (id);

ALTER TABLE public.accounts ADD CONSTRAINT pk_accounts PRIMARY KEY (id);

ALTER TABLE public.accounting_periods ADD CONSTRAINT pk_accounting_periods PRIMARY KEY (id);

ALTER TABLE public.accounting_journals ADD CONSTRAINT pk_accounting_journals PRIMARY KEY (id);

ALTER TABLE public.journal_entries ADD CONSTRAINT pk_journal_entries PRIMARY KEY (id);

ALTER TABLE public.journal_entry_lines ADD CONSTRAINT pk_journal_entry_lines PRIMARY KEY (id);

ALTER TABLE public.accounting_document_links ADD CONSTRAINT pk_accounting_document_links PRIMARY KEY (id);

ALTER TABLE public.accounting_closures ADD CONSTRAINT pk_accounting_closures PRIMARY KEY (id);

ALTER TABLE public.accounting_opening_balances ADD CONSTRAINT pk_accounting_opening_balances PRIMARY KEY (id);

ALTER TABLE public.accounting_cost_allocations ADD CONSTRAINT pk_accounting_cost_allocations PRIMARY KEY (id);

ALTER TABLE public.accounting_period_locks ADD CONSTRAINT pk_accounting_period_locks PRIMARY KEY (id);

ALTER TABLE public.document_types ADD CONSTRAINT pk_document_types PRIMARY KEY (id);

ALTER TABLE public.document_sequences ADD CONSTRAINT pk_document_sequences PRIMARY KEY (id);

ALTER TABLE public.document_attachments ADD CONSTRAINT pk_document_attachments PRIMARY KEY (id);

ALTER TABLE public.document_versions ADD CONSTRAINT pk_document_versions PRIMARY KEY (id);

ALTER TABLE public.document_approvals ADD CONSTRAINT pk_document_approvals PRIMARY KEY (id);

ALTER TABLE public.document_approval_steps ADD CONSTRAINT pk_document_approval_steps PRIMARY KEY (id);

ALTER TABLE public.electronic_documents ADD CONSTRAINT pk_electronic_documents PRIMARY KEY (id);

ALTER TABLE public.electronic_document_events ADD CONSTRAINT pk_electronic_document_events PRIMARY KEY (id);

ALTER TABLE public.electronic_document_transmissions ADD CONSTRAINT pk_electronic_document_transmissions PRIMARY KEY (id);

ALTER TABLE public.electronic_document_responses ADD CONSTRAINT pk_electronic_document_responses PRIMARY KEY (id);

ALTER TABLE public.electronic_document_artifacts ADD CONSTRAINT pk_electronic_document_artifacts PRIMARY KEY (id);

ALTER TABLE public.report_definitions ADD CONSTRAINT pk_report_definitions PRIMARY KEY (id);

ALTER TABLE public.report_parameters ADD CONSTRAINT pk_report_parameters PRIMARY KEY (id);

ALTER TABLE public.saved_reports ADD CONSTRAINT pk_saved_reports PRIMARY KEY (id);

ALTER TABLE public.dashboard_definitions ADD CONSTRAINT pk_dashboard_definitions PRIMARY KEY (id);

ALTER TABLE public.dashboard_widgets ADD CONSTRAINT pk_dashboard_widgets PRIMARY KEY (id);

ALTER TABLE public.report_execution_history ADD CONSTRAINT pk_report_execution_history PRIMARY KEY (id);

ALTER TABLE public.sales_invoice_line_taxes ADD CONSTRAINT pk_sales_invoice_line_taxes PRIMARY KEY (id);

ALTER TABLE public.purchase_invoice_line_taxes ADD CONSTRAINT pk_purchase_invoice_line_taxes PRIMARY KEY (id);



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
-- 3. Exclusión de vigencias superpuestas
-- ---------------------------------------------------------------------------
ALTER TABLE public.product_prices
    ADD CONSTRAINT ex_product_prices_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        product_id WITH =,
        (COALESCE(product_variant_id, 0)) WITH =,
        currency_code WITH =,
        price_type WITH =,
        (COALESCE(minimum_quantity, 0)) WITH =,
        (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
    );



ALTER TABLE public.price_list_items
    ADD CONSTRAINT ex_price_list_items_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        price_list_id WITH =,
        product_id WITH =,
        (COALESCE(product_variant_id, 0)) WITH =,
        (COALESCE(unit_of_measure_id, 0)) WITH =,
        (COALESCE(minimum_quantity, 0)) WITH =,
        (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
    );



ALTER TABLE public.document_sequences
    ADD CONSTRAINT ex_document_sequences_active_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        company_id WITH =,
        (COALESCE(branch_id, 0)) WITH =,
        document_type_id WITH =,
        series_code WITH =,
        (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
    ) WHERE (status = 'active');



ALTER TABLE public.fiscal_periods
    ADD CONSTRAINT ex_fiscal_periods_company_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        company_id WITH =,
        (daterange(starts_on, ends_on + 1, '[)')) WITH &&
    );



ALTER TABLE public.accounting_periods
    ADD CONSTRAINT ex_accounting_periods_company_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        company_id WITH =,
        (daterange(starts_on, ends_on + 1, '[)')) WITH &&
    );



-- ---------------------------------------------------------------------------
-- 4. Reglas locales adicionales
-- ---------------------------------------------------------------------------
ALTER TABLE public.companies
    ADD CONSTRAINT ck_companies_company_code_not_blank
    CHECK (btrim(company_code) <> '');



ALTER TABLE public.branches
    ADD CONSTRAINT ck_branches_branch_code_not_blank
    CHECK (btrim(branch_code) <> '');



ALTER TABLE public.products
    ADD CONSTRAINT ck_products_product_code_not_blank
    CHECK (btrim(product_code) <> '');



ALTER TABLE public.business_partners
    ADD CONSTRAINT ck_business_partners_code_not_blank
    CHECK (btrim(partner_code) <> '');



ALTER TABLE public.product_variants
    ADD CONSTRAINT ck_product_variants_sku_not_blank
    CHECK (btrim(sku) <> '');



ALTER TABLE public.product_barcodes
    ADD CONSTRAINT ck_product_barcodes_value_not_blank
    CHECK (btrim(barcode_value) <> '');



ALTER TABLE public.document_sequences
    ADD CONSTRAINT ck_document_sequences_positive_configuration
    CHECK (next_value > 0 AND padding_length BETWEEN 1 AND 19);



ALTER TABLE public.unit_conversions
    ADD CONSTRAINT ck_unit_conversions_distinct_units
    CHECK (from_unit_id <> to_unit_id);



ALTER TABLE public.journal_entry_lines
    ADD CONSTRAINT ck_journal_entry_lines_nonzero_amount
    CHECK (debit_amount > 0 OR credit_amount > 0),
    ADD CONSTRAINT ck_journal_entry_lines_base_amounts
    CHECK (
        (debit_base_amount IS NULL OR debit_base_amount >= 0)
        AND (credit_base_amount IS NULL OR credit_base_amount >= 0)
        AND NOT (debit_base_amount > 0 AND credit_base_amount > 0)
    );



ALTER TABLE public.stock_balances
    ADD CONSTRAINT ck_stock_balances_reserved_nonnegative
    CHECK (quantity_reserved >= 0);



ALTER TABLE public.partner_bank_accounts
    ADD CONSTRAINT ck_partner_bank_accounts_nonempty_ciphertext
    CHECK (account_number_encrypted IS NULL OR octet_length(account_number_encrypted) > 0);



ALTER TABLE public.document_attachments
    ADD CONSTRAINT ck_document_attachments_checksum_sha256
    CHECK (checksum_sha256 IS NULL OR checksum_sha256 ~ '^[0-9A-Fa-f]{64}$');



ALTER TABLE public.document_versions
    ADD CONSTRAINT ck_document_versions_checksum_sha256
    CHECK (checksum_sha256 IS NULL OR checksum_sha256 ~ '^[0-9A-Fa-f]{64}$');



ALTER TABLE public.sales_quotes
    ADD CONSTRAINT ck_sales_quotes_exchange_rate_positive
    CHECK (exchange_rate IS NULL OR exchange_rate > 0);



ALTER TABLE public.sales_orders
    ADD CONSTRAINT ck_sales_orders_exchange_rate_positive
    CHECK (exchange_rate IS NULL OR exchange_rate > 0);



ALTER TABLE public.sales_invoices
    ADD CONSTRAINT ck_sales_invoices_exchange_rate_positive
    CHECK (exchange_rate IS NULL OR exchange_rate > 0);



ALTER TABLE public.purchase_orders
    ADD CONSTRAINT ck_purchase_orders_exchange_rate_positive
    CHECK (exchange_rate IS NULL OR exchange_rate > 0);



ALTER TABLE public.purchase_invoices
    ADD CONSTRAINT ck_purchase_invoices_exchange_rate_positive
    CHECK (exchange_rate IS NULL OR exchange_rate > 0);



-- Política por almacén para permitir/prohibir existencias negativas.




-- ---------------------------------------------------------------------------
-- 5. Saldos de cartera: total aplicado mantenido transaccionalmente
-- ---------------------------------------------------------------------------
ALTER TABLE public.customer_payments
    ADD CONSTRAINT ck_customer_payments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= amount_received);



ALTER TABLE public.receivables
    ADD CONSTRAINT ck_receivables_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= original_amount);



ALTER TABLE public.receivable_installments
    ADD CONSTRAINT ck_receivable_installments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= installment_amount);



ALTER TABLE public.supplier_payments
    ADD CONSTRAINT ck_supplier_payments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= amount_paid);



ALTER TABLE public.payables
    ADD CONSTRAINT ck_payables_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= original_amount);



ALTER TABLE public.payable_installments
    ADD CONSTRAINT ck_payable_installments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= installment_amount);



-- Una membresía no puede tener asignaciones repetidas/solapadas para la
-- misma sucursal. Los intervalos se interpretan como [inicio, fin).
DO $constraints$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.branch_assignments'::regclass
          AND conname = 'ex_branch_assignments_validity'
    ) THEN
        ALTER TABLE public.branch_assignments
            ADD CONSTRAINT ex_branch_assignments_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                company_membership_id WITH =,
                branch_id WITH =,
                (tstzrange(valid_from, valid_until, '[)')) WITH &&
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.unit_conversions'::regclass
          AND conname = 'ex_unit_conversions_validity'
    ) THEN
        ALTER TABLE public.unit_conversions
            ADD CONSTRAINT ex_unit_conversions_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                from_unit_id WITH =,
                to_unit_id WITH =,
                (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.partner_roles'::regclass
          AND conname = 'ex_partner_roles_validity'
    ) THEN
        ALTER TABLE public.partner_roles
            ADD CONSTRAINT ex_partner_roles_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                business_partner_id WITH =,
                (upper(btrim(role_code))) WITH =,
                (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
            );
    END IF;
END;
$constraints$;
