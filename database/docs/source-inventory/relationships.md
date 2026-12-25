# Inventario de relaciones — extracción estática

Referencias FK identificadas: **403** (PLATFORM_DB: 94; ERP_SHARED_DB: 309).

> Los conteos coinciden con el inventario de la auditoría inicial. La extracción es estática desde DDL y `ALTER TABLE`; no sustituye la comprobación de `pg_constraint` en una instancia PostgreSQL. Las cardinalidades y la semántica de cada relación requieren validación funcional.

| Base | Tabla origen | Columnas origen | Tabla destino | Columnas destino | Archivo |
|---|---|---|---|---|---|
| ERP_SHARED_DB | `accounting_closures` | `tenant_id, accounting_period_id, company_id` | `accounting_periods` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_closures` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_cost_allocations` | `tenant_id, cost_center_id` | `cost_centers` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_cost_allocations` | `tenant_id, journal_entry_line_id` | `journal_entry_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_document_links` | `tenant_id, journal_entry_id` | `journal_entries` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_journals` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_journals` | `tenant_id, default_numbering_sequence_id` | `document_sequences` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_opening_balances` | `tenant_id, account_id` | `accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_opening_balances` | `tenant_id, accounting_period_id, company_id` | `accounting_periods` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_opening_balances` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_opening_balances` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_opening_balances` | `tenant_id, company_id, cost_center_id` | `cost_centers` | `tenant_id, company_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_period_locks` | `tenant_id, accounting_period_id, company_id` | `accounting_periods` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_period_locks` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounting_periods` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounts` | `tenant_id, chart_of_accounts_id` | `chart_of_accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `accounts` | `tenant_id, chart_of_accounts_id, parent_account_id` | `accounts` | `tenant_id, chart_of_accounts_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_accounts` | `tenant_id, financial_account_id` | `financial_accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_reconciliation_lines` | `tenant_id, bank_reconciliation_id` | `bank_reconciliations` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_reconciliation_lines` | `tenant_id, bank_transaction_id` | `bank_transactions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_reconciliation_lines` | `tenant_id, cash_transaction_id` | `cash_transactions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_reconciliations` | `tenant_id, bank_account_id` | `bank_accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `bank_transactions` | `tenant_id, bank_account_id` | `bank_accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `branch_addresses` | `tenant_id, branch_id` | `branches` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `branch_assignments` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `branch_assignments` | `tenant_id, company_membership_id, company_id` | `company_memberships` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `branches` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `business_partners` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_registers` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_registers` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_registers` | `tenant_id, financial_account_id, company_id` | `financial_accounts` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_sessions` | `tenant_id, cash_register_id` | `cash_registers` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_transactions` | `tenant_id, cash_register_id` | `cash_registers` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cash_transactions` | `tenant_id, cash_register_id, cash_session_id` | `cash_sessions` | `tenant_id, cash_register_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `categories` | `tenant_id, parent_category_id` | `categories` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `chart_of_accounts` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `company_addresses` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `company_contacts` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `company_identifications` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `company_memberships` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cost_centers` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `cost_centers` | `tenant_id, company_id, parent_cost_center_id` | `cost_centers` | `tenant_id, company_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_credit_limits` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_credit_limits` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payment_allocations` | `tenant_id, customer_payment_id` | `customer_payments` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payment_allocations` | `tenant_id, receivable_id` | `receivables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payment_allocations` | `tenant_id, receivable_id, receivable_installment_id` | `receivable_installments` | `tenant_id, receivable_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payment_methods` | `tenant_id, customer_payment_id` | `customer_payments` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payment_methods` | `tenant_id, financial_account_id` | `financial_accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payments` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payments` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_payments` | `tenant_id, financial_account_id, company_id` | `financial_accounts` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_profiles` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `customer_profiles` | `tenant_id, default_price_list_id` | `price_lists` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `dashboard_widgets` | `tenant_id, dashboard_definition_id` | `dashboard_definitions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_approval_steps` | `tenant_id, document_approval_id` | `document_approvals` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_sequences` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_sequences` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_sequences` | `tenant_id, document_type_id` | `document_types` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_types` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `document_versions` | `tenant_id, document_attachment_id` | `document_attachments` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `electronic_document_artifacts` | `tenant_id, electronic_document_id` | `electronic_documents` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `electronic_document_events` | `tenant_id, electronic_document_id` | `electronic_documents` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `electronic_document_responses` | `tenant_id, electronic_document_transmission_id` | `electronic_document_transmissions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `electronic_document_transmissions` | `tenant_id, electronic_document_id` | `electronic_documents` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `electronic_documents` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `financial_accounts` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `financial_transfers` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `financial_transfers` | `tenant_id, destination_financial_account_id, company_id` | `financial_accounts` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `financial_transfers` | `tenant_id, source_financial_account_id, company_id` | `financial_accounts` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `fiscal_periods` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entries` | `tenant_id, accounting_journal_id, company_id` | `accounting_journals` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entries` | `tenant_id, accounting_period_id, company_id` | `accounting_periods` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entries` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entries` | `tenant_id, reversal_of_entry_id` | `journal_entries` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entry_lines` | `tenant_id, account_id` | `accounts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entry_lines` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entry_lines` | `tenant_id, cost_center_id` | `cost_centers` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `journal_entry_lines` | `tenant_id, journal_entry_id` | `journal_entries` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `operational_role_scopes` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `operational_role_scopes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `operational_role_scopes` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `organizational_units` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `organizational_units` | `tenant_id, company_id, parent_unit_id` | `organizational_units` | `tenant_id, company_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_addresses` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_bank_accounts` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_contacts` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_identifications` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_payment_terms` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `partner_roles` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `payable_adjustments` | `tenant_id, payable_id` | `payables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `payable_installments` | `tenant_id, payable_id` | `payables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `payables` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `payables` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `payment_transactions` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `price_list_items` | `tenant_id, price_list_id` | `price_lists` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `price_list_items` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `price_list_items` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `price_list_items` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_attribute_values` | `tenant_id, product_attribute_id` | `product_attributes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_attribute_values` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_attribute_values` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_attributes` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_barcodes` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_barcodes` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_categories` | `tenant_id, category_id` | `categories` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_categories` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_images` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_images` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_prices` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_prices` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `product_variants` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `products` | `tenant_id, base_unit_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `products` | `tenant_id, brand_id` | `brands` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `products` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `products` | `tenant_id, purchase_unit_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `products` | `tenant_id, sales_unit_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_credit_notes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_credit_notes` | `tenant_id, purchase_invoice_id, company_id, supplier_id` | `purchase_invoices` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_credit_notes` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_debit_notes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_debit_notes` | `tenant_id, purchase_invoice_id, company_id, supplier_id` | `purchase_invoices` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_debit_notes` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_line_taxes` | `tenant_id, purchase_invoice_line_id` | `purchase_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_line_taxes` | `tenant_id, tax_id` | `taxes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_lines` | `tenant_id, purchase_invoice_id` | `purchase_invoices` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoice_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoices` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoices` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoices` | `tenant_id, purchase_order_id, company_id, supplier_id` | `purchase_orders` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoices` | `tenant_id, purchase_receipt_id, company_id, supplier_id` | `purchase_receipts` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_invoices` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_order_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_order_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_order_lines` | `tenant_id, purchase_order_id` | `purchase_orders` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_order_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_order_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_orders` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_orders` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_orders` | `tenant_id, purchase_request_id, company_id` | `purchase_requests` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_orders` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, purchase_order_line_id` | `purchase_order_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, purchase_receipt_id` | `purchase_receipts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipt_lines` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipts` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipts` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipts` | `tenant_id, purchase_order_id, company_id, supplier_id` | `purchase_orders` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipts` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_receipts` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_request_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_request_lines` | `tenant_id, purchase_request_id` | `purchase_requests` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_request_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_request_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_requests` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_requests` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_requests` | `tenant_id, company_id, cost_center_id` | `cost_centers` | `tenant_id, company_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_return_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_return_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_return_lines` | `tenant_id, purchase_invoice_line_id` | `purchase_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_return_lines` | `tenant_id, purchase_return_id` | `purchase_returns` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_return_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_returns` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_returns` | `tenant_id, purchase_invoice_id, company_id, supplier_id` | `purchase_invoices` | `tenant_id, id, company_id, supplier_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_returns` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `purchase_returns` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `receivable_adjustments` | `tenant_id, receivable_id` | `receivables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `receivable_installments` | `tenant_id, receivable_id` | `receivables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `receivables` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `receivables` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `report_execution_history` | `tenant_id, report_definition_id` | `report_definitions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `report_execution_history` | `tenant_id, saved_report_id` | `saved_reports` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `report_parameters` | `tenant_id, report_definition_id` | `report_definitions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_note_lines` | `tenant_id, sales_credit_note_id` | `sales_credit_notes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_note_lines` | `tenant_id, sales_invoice_line_id` | `sales_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_notes` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_notes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_notes` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_credit_notes` | `tenant_id, sales_invoice_id, company_id, customer_id` | `sales_invoices` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_debit_note_lines` | `tenant_id, sales_debit_note_id` | `sales_debit_notes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_debit_note_lines` | `tenant_id, sales_invoice_line_id` | `sales_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_debit_notes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_debit_notes` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_debit_notes` | `tenant_id, sales_invoice_id, company_id, customer_id` | `sales_invoices` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_deliveries` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_deliveries` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_deliveries` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_deliveries` | `tenant_id, sales_order_id, company_id, customer_id` | `sales_orders` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, sales_delivery_id` | `sales_deliveries` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, sales_order_line_id` | `sales_order_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_delivery_lines` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_line_taxes` | `tenant_id, sales_invoice_line_id` | `sales_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_line_taxes` | `tenant_id, tax_id` | `taxes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_lines` | `tenant_id, sales_invoice_id` | `sales_invoices` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoice_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoices` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoices` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoices` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoices` | `tenant_id, sales_delivery_id, company_id, customer_id` | `sales_deliveries` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_invoices` | `tenant_id, sales_order_id, company_id, customer_id` | `sales_orders` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_order_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_order_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_order_lines` | `tenant_id, sales_order_id` | `sales_orders` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_order_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_order_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_orders` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_orders` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_orders` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_orders` | `tenant_id, sales_quote_id, company_id, customer_id` | `sales_quotes` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quote_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quote_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quote_lines` | `tenant_id, sales_quote_id` | `sales_quotes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quote_lines` | `tenant_id, service_id` | `services` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quote_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quotes` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quotes` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_quotes` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, sales_invoice_line_id` | `sales_invoice_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, sales_return_id` | `sales_returns` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_return_lines` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_returns` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_returns` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_returns` | `tenant_id, customer_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `sales_returns` | `tenant_id, sales_invoice_id, company_id, customer_id` | `sales_invoices` | `tenant_id, id, company_id, customer_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `saved_reports` | `tenant_id, report_definition_id` | `report_definitions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `services` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustment_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustment_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustment_lines` | `tenant_id, stock_adjustment_id` | `stock_adjustments` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustment_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustments` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_adjustments` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_balances` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_balances` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_balances` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_balances` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_cost_layers` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_cost_layers` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_cost_layers` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_cost_layers` | `tenant_id, source_movement_line_id` | `stock_movement_lines` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_cost_layers` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_count_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_count_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_count_lines` | `tenant_id, stock_count_id` | `stock_counts` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_count_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_counts` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_counts` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_lots` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_lots` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_lots` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, destination_location_id` | `warehouse_locations` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, source_location_id` | `warehouse_locations` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, stock_movement_id` | `stock_movements` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movement_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movements` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_movements` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_reservations` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_reservations` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_reservations` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_reservations` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_serial_numbers` | `tenant_id, current_warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_serial_numbers` | `tenant_id, lot_id` | `stock_lots` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_serial_numbers` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_serial_numbers` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfer_lines` | `tenant_id, product_id` | `products` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfer_lines` | `tenant_id, product_id, product_variant_id` | `product_variants` | `tenant_id, product_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfer_lines` | `tenant_id, stock_transfer_id` | `stock_transfers` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfer_lines` | `tenant_id, unit_of_measure_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfers` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfers` | `tenant_id, destination_warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `stock_transfers` | `tenant_id, source_warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payment_allocations` | `tenant_id, payable_id` | `payables` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payment_allocations` | `tenant_id, payable_id, payable_installment_id` | `payable_installments` | `tenant_id, payable_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payment_allocations` | `tenant_id, supplier_payment_id` | `supplier_payments` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payments` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payments` | `tenant_id, financial_account_id, company_id` | `financial_accounts` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_payments` | `tenant_id, supplier_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `supplier_profiles` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_document_rules` | `tenant_id, tax_id` | `taxes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_exemptions` | `tenant_id, business_partner_id` | `business_partners` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_exemptions` | `tenant_id, tax_id` | `taxes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_jurisdictions` | `tenant_id, parent_jurisdiction_id` | `tax_jurisdictions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_rates` | `tenant_id, jurisdiction_id` | `tax_jurisdictions` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `tax_rates` | `tenant_id, tax_id` | `taxes` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `taxes` | `tenant_id, tax_category_id` | `tax_categories` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `unit_conversions` | `tenant_id, from_unit_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `unit_conversions` | `tenant_id, to_unit_id` | `units_of_measure` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouse_assignments` | `tenant_id, company_membership_id, company_id` | `company_memberships` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouse_assignments` | `tenant_id, warehouse_id, company_id` | `warehouses` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouse_locations` | `tenant_id, warehouse_id` | `warehouses` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouse_locations` | `tenant_id, warehouse_id, parent_location_id` | `warehouse_locations` | `tenant_id, warehouse_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouses` | `tenant_id, branch_id, company_id` | `branches` | `tenant_id, id, company_id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| ERP_SHARED_DB | `warehouses` | `tenant_id, company_id` | `companies` | `tenant_id, id` | `erp_shared_db/01_schema/02_constraints/001_erp_shared_db_relations.sql` |
| PLATFORM_DB | `api_key_permissions` | `api_key_id, key_scope` | `api_keys` | `id, key_scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `api_key_permissions` | `permission_id, permission_scope` | `permissions` | `id, scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `api_keys` | `created_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `api_keys` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `audit_events` | `actor_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `audit_events` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `database_migration_runs` | `data_store_id` | `data_stores` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `database_migration_runs` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `database_provisioning_jobs` | `data_store_id` | `data_stores` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `database_provisioning_jobs` | `requested_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `database_provisioning_jobs` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `external_identities` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `module_capabilities` | `capability_id` | `capabilities` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `module_capabilities` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `module_dependencies` | `depends_on_module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `module_dependencies` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `module_versions` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `notification_deliveries` | `notification_id` | `notifications` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `notifications` | `template_id` | `notification_templates` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `notifications` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `notifications` | `tenant_id, user_id` | `tenant_memberships` | `tenant_id, user_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `notifications` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `payment_attempts` | `payment_id, tenant_id` | `saas_payments` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `payment_methods` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `payment_provider_events` | `payment_attempt_id` | `payment_attempts` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `payment_refunds` | `payment_id, tenant_id` | `saas_payments` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `plan_prices` | `plan_version_id` | `plan_versions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `plan_version_entitlements` | `capability_id, value_type` | `capabilities` | `id, value_type` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `plan_version_entitlements` | `plan_version_id` | `plan_versions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `plan_versions` | `plan_id` | `plans` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `platform_role_assignments` | `assigned_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `platform_role_assignments` | `role_id, role_scope` | `roles` | `id, scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `platform_role_assignments` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `platform_settings` | `updated_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `role_permissions` | `permission_id, permission_scope` | `permissions` | `id, scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `role_permissions` | `role_id, role_scope` | `roles` | `id, scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_billing_profiles` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_invoice_lines` | `invoice_id, tenant_id` | `saas_invoices` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_invoices` | `subscription_id, tenant_id` | `subscriptions` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_invoices` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_payment_allocations` | `invoice_id, tenant_id` | `saas_invoices` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_payment_allocations` | `payment_id, tenant_id` | `saas_payments` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_payments` | `payment_method_id, tenant_id` | `payment_methods` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `saas_payments` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `security_events` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `security_events` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscription_events` | `subscription_id` | `subscriptions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscription_items` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscription_items` | `subscription_id` | `subscriptions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscriptions` | `plan_price_id, plan_version_id` | `plan_prices` | `id, plan_version_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscriptions` | `plan_version_id, plan_id` | `plan_versions` | `id, plan_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `subscriptions` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_database_assignments` | `data_store_id` | `data_stores` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_database_assignments` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_database_assignments` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_domains` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_entitlement_overrides` | `capability_id, value_type` | `capabilities` | `id, value_type` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_entitlement_overrides` | `created_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_entitlement_overrides` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_integrations` | `provider_id` | `integration_providers` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_integrations` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_invitations` | `invited_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_invitations` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_memberships` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_memberships` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installation_events` | `installation_id` | `tenant_module_installations` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installation_events` | `performed_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installations` | `installed_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installations` | `module_id` | `modules` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installations` | `module_version_id, module_id` | `module_versions` | `id, module_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_module_installations` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_platform_settings` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_platform_settings` | `updated_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_role_assignments` | `assigned_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_role_assignments` | `membership_id` | `tenant_memberships` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_role_assignments` | `role_id, role_scope` | `roles` | `id, scope` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_status_history` | `changed_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenant_status_history` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `tenants` | `created_by_user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_alerts` | `metric_id` | `usage_metric_definitions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_alerts` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_events` | `metric_id` | `usage_metric_definitions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_events` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_period_aggregates` | `metric_id` | `usage_metric_definitions` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `usage_period_aggregates` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `user_authenticators` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `user_email_addresses` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `user_mfa_methods` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `user_recovery_codes` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `user_sessions` | `user_id` | `users` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `webhook_delivery_attempts` | `endpoint_id, tenant_id` | `webhook_endpoints` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `webhook_delivery_attempts` | `event_id, tenant_id` | `webhook_events` | `id, tenant_id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `webhook_endpoints` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
| PLATFORM_DB | `webhook_events` | `tenant_id` | `tenants` | `id` | `platform_db/01_schema/01_tables/001_platform_db_schema.sql` |
