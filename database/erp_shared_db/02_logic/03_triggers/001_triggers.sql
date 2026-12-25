-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: triggers. PostgreSQL 15+.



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



CREATE TRIGGER trg_partner_roles_protect_profiles_delete
BEFORE DELETE ON partner_roles
FOR EACH ROW
EXECUTE FUNCTION prevent_removing_partner_role_used_by_profile();



CREATE TRIGGER trg_partner_roles_protect_profiles_update
BEFORE UPDATE OF tenant_id, business_partner_id, role_code ON partner_roles
FOR EACH ROW
EXECUTE FUNCTION prevent_removing_partner_role_used_by_profile();



CREATE TRIGGER trg_validate_stock_movement_line_locations
BEFORE INSERT OR UPDATE OF tenant_id, stock_movement_id, source_location_id, destination_location_id
ON stock_movement_lines
FOR EACH ROW
EXECUTE FUNCTION validate_stock_movement_line_locations();



CREATE TRIGGER trg_validate_journal_line_cost_center_company
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_id, cost_center_id
ON journal_entry_lines
FOR EACH ROW
EXECUTE FUNCTION validate_journal_line_cost_center_company();



CREATE TRIGGER trg_validate_allocation_cost_center_company
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_line_id, cost_center_id
ON accounting_cost_allocations
FOR EACH ROW
EXECUTE FUNCTION validate_allocation_cost_center_company();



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



CREATE TRIGGER trg_purchase_return_line_origin
BEFORE INSERT OR UPDATE OF tenant_id, purchase_return_id, purchase_invoice_line_id
ON purchase_return_lines FOR EACH ROW
EXECUTE FUNCTION validate_purchase_return_invoice_line_origin();



CREATE TRIGGER trg_validate_customer_payment_allocation
BEFORE INSERT OR UPDATE ON public.customer_payment_allocations
FOR EACH ROW EXECUTE FUNCTION public.validate_customer_payment_allocation();



CREATE TRIGGER trg_validate_supplier_payment_allocation
BEFORE INSERT OR UPDATE ON public.supplier_payment_allocations
FOR EACH ROW EXECUTE FUNCTION public.validate_supplier_payment_allocation();



CREATE TRIGGER trg_sync_customer_payment_allocation_totals
AFTER INSERT OR UPDATE OF allocated_amount OR DELETE ON public.customer_payment_allocations
FOR EACH ROW EXECUTE FUNCTION public.maintain_payment_allocation_totals(
    'customer_payments', 'customer_payment_id',
    'receivables', 'receivable_id',
    'receivable_installments', 'receivable_id', 'receivable_installment_id'
);



CREATE TRIGGER trg_sync_supplier_payment_allocation_totals
AFTER INSERT OR UPDATE OF allocated_amount OR DELETE ON public.supplier_payment_allocations
FOR EACH ROW EXECUTE FUNCTION public.maintain_payment_allocation_totals(
    'supplier_payments', 'supplier_payment_id',
    'payables', 'payable_id',
    'payable_installments', 'payable_id', 'payable_installment_id'
);



-- Los registros con company_id NULL son compartidos en el tenant.
DO $triggers$
DECLARE
    item RECORD;
BEGIN
    FOR item IN
        SELECT * FROM (VALUES
            ('sales_quotes', 'customer_id', 'CUSTOMER'),
            ('sales_orders', 'customer_id', 'CUSTOMER'),
            ('sales_deliveries', 'customer_id', 'CUSTOMER'),
            ('sales_invoices', 'customer_id', 'CUSTOMER'),
            ('sales_credit_notes', 'customer_id', 'CUSTOMER'),
            ('sales_debit_notes', 'customer_id', 'CUSTOMER'),
            ('sales_returns', 'customer_id', 'CUSTOMER'),
            ('customer_credit_limits', 'customer_id', 'CUSTOMER'),
            ('receivables', 'customer_id', 'CUSTOMER'),
            ('customer_payments', 'customer_id', 'CUSTOMER'),
            ('purchase_orders', 'supplier_id', 'SUPPLIER'),
            ('purchase_receipts', 'supplier_id', 'SUPPLIER'),
            ('purchase_invoices', 'supplier_id', 'SUPPLIER'),
            ('purchase_debit_notes', 'supplier_id', 'SUPPLIER'),
            ('purchase_returns', 'supplier_id', 'SUPPLIER'),
            ('payables', 'supplier_id', 'SUPPLIER'),
            ('supplier_payments', 'supplier_id', 'SUPPLIER')
        ) AS v(table_name, partner_column, role_code)
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE INSERT OR UPDATE OF tenant_id, company_id, %I ON public.%I FOR EACH ROW EXECUTE FUNCTION public.validate_partner_company_scope(%L, %L)',
            'trg_partner_scope_' || item.table_name,
            item.partner_column,
            item.table_name,
            item.partner_column,
            item.role_code
        );
    END LOOP;
END;
$triggers$;



DO $product_triggers$
DECLARE
    item RECORD;
BEGIN
    FOR item IN
        SELECT * FROM (VALUES
            ('price_list_items', 'price_lists', 'price_list_id'),
            ('sales_quote_lines', 'sales_quotes', 'sales_quote_id'),
            ('sales_order_lines', 'sales_orders', 'sales_order_id'),
            ('sales_delivery_lines', 'sales_deliveries', 'sales_delivery_id'),
            ('sales_invoice_lines', 'sales_invoices', 'sales_invoice_id'),
            ('sales_credit_note_lines', 'sales_credit_notes', 'sales_credit_note_id'),
            ('sales_return_lines', 'sales_returns', 'sales_return_id'),
            ('purchase_request_lines', 'purchase_requests', 'purchase_request_id'),
            ('purchase_order_lines', 'purchase_orders', 'purchase_order_id'),
            ('purchase_receipt_lines', 'purchase_receipts', 'purchase_receipt_id'),
            ('purchase_invoice_lines', 'purchase_invoices', 'purchase_invoice_id'),
            ('purchase_return_lines', 'purchase_returns', 'purchase_return_id'),
            ('stock_movement_lines', 'stock_movements', 'stock_movement_id'),
            ('stock_transfer_lines', 'stock_transfers', 'stock_transfer_id'),
            ('stock_adjustment_lines', 'stock_adjustments', 'stock_adjustment_id'),
            ('stock_count_lines', 'stock_counts', 'stock_count_id')
        ) AS v(line_table, header_table, header_id_column)
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE INSERT OR UPDATE OF tenant_id, product_id, %I ON public.%I FOR EACH ROW EXECUTE FUNCTION public.validate_product_company_scope(%L, %L)',
            'trg_product_scope_' || item.line_table,
            item.header_id_column,
            item.line_table,
            item.header_table,
            item.header_id_column
        );
    END LOOP;
END;
$product_triggers$;



CREATE TRIGGER trg_business_partners_prevent_scope_change
BEFORE UPDATE OF company_id ON public.business_partners
FOR EACH ROW EXECUTE FUNCTION public.prevent_partner_company_scope_change();



CREATE TRIGGER trg_products_prevent_scope_change
BEFORE UPDATE OF company_id ON public.products
FOR EACH ROW EXECUTE FUNCTION public.prevent_product_company_scope_change();



DO $document_scope_triggers$
DECLARE
    item RECORD;
BEGIN
    FOR item IN
        SELECT * FROM (VALUES
            ('price_lists', 'price_list_items', 'price_list_id'),
            ('sales_quotes', 'sales_quote_lines', 'sales_quote_id'),
            ('sales_orders', 'sales_order_lines', 'sales_order_id'),
            ('sales_deliveries', 'sales_delivery_lines', 'sales_delivery_id'),
            ('sales_invoices', 'sales_invoice_lines', 'sales_invoice_id'),
            ('sales_credit_notes', 'sales_credit_note_lines', 'sales_credit_note_id'),
            ('sales_returns', 'sales_return_lines', 'sales_return_id'),
            ('purchase_requests', 'purchase_request_lines', 'purchase_request_id'),
            ('purchase_orders', 'purchase_order_lines', 'purchase_order_id'),
            ('purchase_receipts', 'purchase_receipt_lines', 'purchase_receipt_id'),
            ('purchase_invoices', 'purchase_invoice_lines', 'purchase_invoice_id'),
            ('purchase_returns', 'purchase_return_lines', 'purchase_return_id'),
            ('stock_movements', 'stock_movement_lines', 'stock_movement_id'),
            ('stock_transfers', 'stock_transfer_lines', 'stock_transfer_id'),
            ('stock_adjustments', 'stock_adjustment_lines', 'stock_adjustment_id'),
            ('stock_counts', 'stock_count_lines', 'stock_count_id')
        ) AS v(header_table, line_table, header_id_column)
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE OF company_id ON public.%I
             FOR EACH ROW EXECUTE FUNCTION public.prevent_document_company_change_with_lines(%L, %L)',
            'trg_' || item.header_table || '_company_immutable_with_lines',
            item.header_table,
            item.line_table,
            item.header_id_column
        );
    END LOOP;
END;
$document_scope_triggers$;



CREATE TRIGGER trg_stock_balances_validate_product_scope
BEFORE INSERT OR UPDATE OF tenant_id, company_id, product_id
ON public.stock_balances
FOR EACH ROW EXECUTE FUNCTION public.validate_direct_product_company_scope();



CREATE TRIGGER trg_stock_cost_layers_validate_product_scope
BEFORE INSERT OR UPDATE OF tenant_id, company_id, product_id
ON public.stock_cost_layers
FOR EACH ROW EXECUTE FUNCTION public.validate_direct_product_company_scope();



CREATE TRIGGER trg_categories_prevent_cycle
BEFORE INSERT OR UPDATE OF tenant_id, parent_category_id
ON public.categories
FOR EACH ROW EXECUTE FUNCTION public.prevent_hierarchy_cycle('parent_category_id');



CREATE TRIGGER trg_organizational_units_prevent_cycle
BEFORE INSERT OR UPDATE OF tenant_id, parent_unit_id
ON public.organizational_units
FOR EACH ROW EXECUTE FUNCTION public.prevent_hierarchy_cycle('parent_unit_id');



CREATE TRIGGER trg_cost_centers_prevent_cycle
BEFORE INSERT OR UPDATE OF tenant_id, parent_cost_center_id
ON public.cost_centers
FOR EACH ROW EXECUTE FUNCTION public.prevent_hierarchy_cycle('parent_cost_center_id');



CREATE TRIGGER trg_tax_jurisdictions_prevent_cycle
BEFORE INSERT OR UPDATE OF tenant_id, parent_jurisdiction_id
ON public.tax_jurisdictions
FOR EACH ROW EXECUTE FUNCTION public.prevent_hierarchy_cycle('parent_jurisdiction_id');



CREATE TRIGGER trg_accounts_prevent_cycle
BEFORE INSERT OR UPDATE OF tenant_id, parent_account_id
ON public.accounts
FOR EACH ROW EXECUTE FUNCTION public.prevent_hierarchy_cycle('parent_account_id');



CREATE TRIGGER trg_stock_balances_validate_policy
BEFORE INSERT OR UPDATE OF tenant_id, warehouse_id, quantity_on_hand
ON public.stock_balances
FOR EACH ROW EXECUTE FUNCTION public.validate_stock_balance_policy();



CREATE TRIGGER trg_warehouses_protect_negative_stock_policy
BEFORE UPDATE OF allow_negative_stock ON public.warehouses
FOR EACH ROW EXECUTE FUNCTION public.prevent_disabling_negative_stock_with_negative_balance();



CREATE CONSTRAINT TRIGGER trg_sales_invoice_line_tax_total_from_line
AFTER INSERT OR UPDATE ON public.sales_invoice_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.validate_invoice_line_tax_total(
    'sales_invoice_lines', 'sales_invoice_line_taxes', 'sales_invoice_line_id'
);



CREATE CONSTRAINT TRIGGER trg_sales_invoice_line_tax_total_from_tax
AFTER INSERT OR UPDATE OR DELETE ON public.sales_invoice_line_taxes
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.validate_invoice_line_tax_total(
    'sales_invoice_lines', 'sales_invoice_line_taxes', 'sales_invoice_line_id'
);



CREATE CONSTRAINT TRIGGER trg_purchase_invoice_line_tax_total_from_line
AFTER INSERT OR UPDATE ON public.purchase_invoice_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.validate_invoice_line_tax_total(
    'purchase_invoice_lines', 'purchase_invoice_line_taxes', 'purchase_invoice_line_id'
);



CREATE CONSTRAINT TRIGGER trg_purchase_invoice_line_tax_total_from_tax
AFTER INSERT OR UPDATE OR DELETE ON public.purchase_invoice_line_taxes
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.validate_invoice_line_tax_total(
    'purchase_invoice_lines', 'purchase_invoice_line_taxes', 'purchase_invoice_line_id'
);



CREATE TRIGGER trg_sales_invoice_tax_detail_reference_immutable
BEFORE UPDATE OF tenant_id, sales_invoice_line_id
ON public.sales_invoice_line_taxes
FOR EACH ROW EXECUTE FUNCTION public.protect_invoice_tax_line_reference('sales_invoice_line_id');



CREATE TRIGGER trg_purchase_invoice_tax_detail_reference_immutable
BEFORE UPDATE OF tenant_id, purchase_invoice_line_id
ON public.purchase_invoice_line_taxes
FOR EACH ROW EXECUTE FUNCTION public.protect_invoice_tax_line_reference('purchase_invoice_line_id');



CREATE TRIGGER trg_00_protect_posted_journal_entry
BEFORE UPDATE OR DELETE ON public.journal_entries
FOR EACH ROW EXECUTE FUNCTION public.protect_posted_journal_entry();



CREATE TRIGGER trg_00_protect_posted_journal_entry_lines
BEFORE INSERT OR UPDATE OR DELETE ON public.journal_entry_lines
FOR EACH ROW EXECUTE FUNCTION public.protect_posted_journal_entry_lines();



CREATE TRIGGER trg_journal_entry_lines_account_scope
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_id, account_id
ON public.journal_entry_lines
FOR EACH ROW EXECUTE FUNCTION public.validate_journal_entry_account_scope();



CREATE TRIGGER trg_journal_entries_validate_period
BEFORE INSERT OR UPDATE OF tenant_id, company_id, accounting_period_id, entry_date, entry_status, posted_at
ON public.journal_entries
FOR EACH ROW EXECUTE FUNCTION public.validate_journal_entry_period_date();



CREATE CONSTRAINT TRIGGER trg_journal_entries_balance_header
AFTER INSERT OR UPDATE ON public.journal_entries
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.assert_journal_entry_balanced();



CREATE CONSTRAINT TRIGGER trg_journal_entry_lines_balance_detail
AFTER INSERT OR UPDATE OR DELETE ON public.journal_entry_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.assert_journal_entry_balanced();







CREATE TRIGGER trg_categories_parent_type
BEFORE INSERT OR UPDATE OF tenant_id, parent_category_id, category_type
ON public.categories
FOR EACH ROW
EXECUTE FUNCTION public.validate_category_parent_type();
