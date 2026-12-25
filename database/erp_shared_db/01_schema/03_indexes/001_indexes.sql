-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: indexes. PostgreSQL 15+.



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



CREATE INDEX idx_warehouse_assignments_membership
    ON warehouse_assignments (tenant_id, company_membership_id, company_id);


CREATE INDEX idx_warehouse_assignments_warehouse
    ON warehouse_assignments (tenant_id, warehouse_id, company_id);


CREATE INDEX idx_purchase_requests_cost_center
    ON purchase_requests (tenant_id, company_id, cost_center_id);


CREATE INDEX idx_accounting_opening_balances_cost_center_company
    ON accounting_opening_balances (tenant_id, company_id, cost_center_id);



CREATE INDEX idx_operational_role_scopes_company
    ON operational_role_scopes (tenant_id, company_id);


CREATE INDEX idx_operational_role_scopes_branch
    ON operational_role_scopes (tenant_id, branch_id, company_id);


CREATE INDEX idx_operational_role_scopes_warehouse
    ON operational_role_scopes (tenant_id, warehouse_id, company_id);



CREATE INDEX idx_sales_invoice_line_taxes_tax
    ON sales_invoice_line_taxes (tenant_id, tax_id);


CREATE INDEX idx_purchase_invoice_line_taxes_tax
    ON purchase_invoice_line_taxes (tenant_id, tax_id);



-- NULL de product_variant_id se trata como un valor de dimensión real (PostgreSQL 15+).
CREATE UNIQUE INDEX uq_stock_balances_dimension
    ON stock_balances (tenant_id, company_id, warehouse_id, product_id, product_variant_id) NULLS NOT DISTINCT;



-- ---------------------------------------------------------------------------
-- 1. Claves naturales y unicidad de negocio
-- ---------------------------------------------------------------------------

-- Identificadores de organización normalizados.
CREATE UNIQUE INDEX uq_companies_tenant_code_normalized
    ON public.companies (tenant_id, upper(btrim(company_code)));



CREATE UNIQUE INDEX uq_branches_company_code_normalized
    ON public.branches (tenant_id, company_id, upper(btrim(branch_code)));



CREATE UNIQUE INDEX uq_warehouses_company_code_normalized
    ON public.warehouses (tenant_id, company_id, upper(btrim(warehouse_code)));



-- Catálogos tenant-wide.
CREATE UNIQUE INDEX uq_categories_tenant_type_code
    ON public.categories (tenant_id, category_type, upper(btrim(category_code)));



CREATE UNIQUE INDEX uq_brands_tenant_code
    ON public.brands (tenant_id, upper(btrim(brand_code)))
    WHERE brand_code IS NOT NULL AND btrim(brand_code) <> '';



CREATE UNIQUE INDEX uq_units_of_measure_tenant_code
    ON public.units_of_measure (tenant_id, upper(btrim(unit_code)));



CREATE UNIQUE INDEX uq_product_attributes_tenant_code
    ON public.product_attributes (tenant_id, upper(btrim(attribute_code)));



CREATE UNIQUE INDEX uq_services_tenant_code
    ON public.services (tenant_id, upper(btrim(service_code)));



CREATE UNIQUE INDEX uq_tax_categories_tenant_country_code
    ON public.tax_categories (tenant_id, country_code, upper(btrim(category_code)));



CREATE UNIQUE INDEX uq_taxes_tenant_category_code
    ON public.taxes (tenant_id, tax_category_id, upper(btrim(tax_code)));



CREATE UNIQUE INDEX uq_tax_jurisdictions_tenant_country_code
    ON public.tax_jurisdictions (tenant_id, country_code, upper(btrim(jurisdiction_code)));



CREATE UNIQUE INDEX uq_withholding_types_tenant_country_code
    ON public.withholding_types (tenant_id, country_code, upper(btrim(withholding_code)));



CREATE UNIQUE INDEX uq_report_definitions_tenant_code
    ON public.report_definitions (tenant_id, upper(btrim(report_code)));



CREATE UNIQUE INDEX uq_dashboard_definitions_tenant_code
    ON public.dashboard_definitions (tenant_id, upper(btrim(dashboard_code)));



-- Productos y terceros: company_id NULL significa compartido en todo el tenant.
CREATE UNIQUE INDEX uq_products_tenant_global_code
    ON public.products (tenant_id, upper(btrim(product_code)))
    WHERE company_id IS NULL;



CREATE UNIQUE INDEX uq_products_tenant_company_code
    ON public.products (tenant_id, company_id, upper(btrim(product_code)))
    WHERE company_id IS NOT NULL;



CREATE UNIQUE INDEX uq_business_partners_tenant_global_code
    ON public.business_partners (tenant_id, upper(btrim(partner_code)))
    WHERE company_id IS NULL;



CREATE UNIQUE INDEX uq_business_partners_tenant_company_code
    ON public.business_partners (tenant_id, company_id, upper(btrim(partner_code)))
    WHERE company_id IS NOT NULL;



CREATE UNIQUE INDEX uq_product_variants_tenant_sku
    ON public.product_variants (tenant_id, upper(btrim(sku)));



CREATE UNIQUE INDEX uq_product_variants_product_code
    ON public.product_variants (tenant_id, product_id, upper(btrim(variant_code)));



CREATE UNIQUE INDEX uq_product_barcodes_tenant_value
    ON public.product_barcodes (tenant_id, upper(btrim(barcode_value)));



-- Identificaciones tributarias/documentales: no duplicar la misma identidad dentro del tenant.
CREATE UNIQUE INDEX uq_company_identifications_natural_key
    ON public.company_identifications (
        tenant_id,
        country_code,
        upper(btrim(identification_type)),
        upper(btrim(identification_number)),
        COALESCE(btrim(check_digit), '')
    );



CREATE UNIQUE INDEX uq_partner_identifications_natural_key
    ON public.partner_identifications (
        tenant_id,
        country_code,
        upper(btrim(identification_type)),
        upper(btrim(identification_number)),
        COALESCE(btrim(check_digit), '')
    );



-- Listas de precios y tipos de documento permiten ámbito tenant o empresa.
CREATE UNIQUE INDEX uq_price_lists_tenant_global_code
    ON public.price_lists (tenant_id, upper(btrim(price_list_code)))
    WHERE company_id IS NULL;



CREATE UNIQUE INDEX uq_price_lists_tenant_company_code
    ON public.price_lists (tenant_id, company_id, upper(btrim(price_list_code)))
    WHERE company_id IS NOT NULL;



CREATE UNIQUE INDEX uq_document_types_tenant_global_code
    ON public.document_types (tenant_id, upper(btrim(document_type_code)))
    WHERE company_id IS NULL;



CREATE UNIQUE INDEX uq_document_types_tenant_company_code
    ON public.document_types (tenant_id, company_id, upper(btrim(document_type_code)))
    WHERE company_id IS NOT NULL;



-- Números de documentos internos. Branch NULL se trata como ámbito global de empresa.
CREATE UNIQUE INDEX uq_sales_quotes_number
    ON public.sales_quotes (tenant_id, company_id, COALESCE(branch_id, 0), COALESCE(upper(btrim(series_code)), ''), upper(btrim(quote_number)));



CREATE UNIQUE INDEX uq_sales_orders_number
    ON public.sales_orders (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(order_number)));



CREATE UNIQUE INDEX uq_sales_deliveries_number
    ON public.sales_deliveries (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(delivery_number)));



CREATE UNIQUE INDEX uq_sales_invoices_number
    ON public.sales_invoices (tenant_id, company_id, COALESCE(branch_id, 0), COALESCE(upper(btrim(series_code)), ''), upper(btrim(invoice_number)));



CREATE UNIQUE INDEX uq_sales_credit_notes_number
    ON public.sales_credit_notes (tenant_id, company_id, COALESCE(branch_id, 0), COALESCE(upper(btrim(series_code)), ''), upper(btrim(credit_note_number)));



CREATE UNIQUE INDEX uq_sales_debit_notes_number
    ON public.sales_debit_notes (tenant_id, company_id, COALESCE(upper(btrim(series_code)), ''), upper(btrim(debit_note_number)));



CREATE UNIQUE INDEX uq_sales_returns_number
    ON public.sales_returns (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(return_number)));



CREATE UNIQUE INDEX uq_purchase_requests_number
    ON public.purchase_requests (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(request_number)));



CREATE UNIQUE INDEX uq_purchase_orders_number
    ON public.purchase_orders (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(order_number)));



CREATE UNIQUE INDEX uq_purchase_receipts_number
    ON public.purchase_receipts (tenant_id, company_id, COALESCE(branch_id, 0), upper(btrim(receipt_number)));



CREATE UNIQUE INDEX uq_purchase_invoices_supplier_number
    ON public.purchase_invoices (tenant_id, company_id, supplier_id, upper(btrim(supplier_invoice_number)));



CREATE UNIQUE INDEX uq_purchase_debit_notes_number
    ON public.purchase_debit_notes (tenant_id, company_id, supplier_id, upper(btrim(debit_note_number)));



CREATE UNIQUE INDEX uq_purchase_returns_number
    ON public.purchase_returns (tenant_id, company_id, supplier_id, upper(btrim(return_number)));



CREATE UNIQUE INDEX uq_receivables_company_number
    ON public.receivables (tenant_id, company_id, upper(btrim(receivable_number)));



CREATE UNIQUE INDEX uq_payables_company_number
    ON public.payables (tenant_id, company_id, upper(btrim(payable_number)));



CREATE UNIQUE INDEX uq_customer_payments_company_number
    ON public.customer_payments (tenant_id, company_id, upper(btrim(payment_number)));



CREATE UNIQUE INDEX uq_supplier_payments_company_number
    ON public.supplier_payments (tenant_id, company_id, upper(btrim(payment_number)));



CREATE UNIQUE INDEX uq_stock_transfers_company_number
    ON public.stock_transfers (tenant_id, company_id, upper(btrim(transfer_number)));



CREATE UNIQUE INDEX uq_stock_movements_company_number
    ON public.stock_movements (tenant_id, company_id, upper(btrim(movement_number)));



CREATE UNIQUE INDEX uq_stock_adjustments_company_number
    ON public.stock_adjustments (tenant_id, company_id, upper(btrim(adjustment_number)));



CREATE UNIQUE INDEX uq_payment_transactions_provider_reference
    ON public.payment_transactions (tenant_id, provider_code, provider_transaction_id)
    WHERE provider_code IS NOT NULL AND provider_transaction_id IS NOT NULL;



CREATE UNIQUE INDEX uq_electronic_documents_provider_reference
    ON public.electronic_documents (tenant_id, provider_code, provider_document_id)
    WHERE provider_code IS NOT NULL AND provider_document_id IS NOT NULL;



-- Registro predeterminado único por empresa/moneda.
CREATE UNIQUE INDEX uq_price_lists_default_global_currency
    ON public.price_lists (tenant_id, currency_code)
    WHERE company_id IS NULL AND is_default;



CREATE UNIQUE INDEX uq_price_lists_default_company_currency
    ON public.price_lists (tenant_id, company_id, currency_code)
    WHERE company_id IS NOT NULL AND is_default;



-- Una sola caja sin sucursal por empresa y código. El índice original cubre branch_id no NULL.
CREATE UNIQUE INDEX uq_cash_registers_company_global_branch
    ON public.cash_registers (tenant_id, company_id, upper(btrim(register_code)))
    WHERE branch_id IS NULL;



-- ---------------------------------------------------------------------------
-- 2. Registros principales: máximo uno por ámbito funcional
-- ---------------------------------------------------------------------------
CREATE UNIQUE INDEX uq_company_identifications_primary
    ON public.company_identifications (tenant_id, company_id)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_company_addresses_primary_type
    ON public.company_addresses (tenant_id, company_id, address_type)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_branch_addresses_primary_type
    ON public.branch_addresses (tenant_id, branch_id, address_type)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_company_contacts_primary
    ON public.company_contacts (tenant_id, company_id)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_product_barcodes_primary_dimension
    ON public.product_barcodes (tenant_id, product_id, COALESCE(product_variant_id, 0))
    WHERE is_primary;



CREATE UNIQUE INDEX uq_partner_identifications_primary
    ON public.partner_identifications (tenant_id, business_partner_id)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_partner_contacts_primary_type
    ON public.partner_contacts (tenant_id, business_partner_id, contact_type) NULLS NOT DISTINCT
    WHERE is_primary;



CREATE UNIQUE INDEX uq_partner_addresses_primary_type
    ON public.partner_addresses (tenant_id, business_partner_id, address_type)
    WHERE is_primary;



CREATE UNIQUE INDEX uq_partner_bank_accounts_primary_currency
    ON public.partner_bank_accounts (tenant_id, business_partner_id, currency_code) NULLS NOT DISTINCT
    WHERE is_primary;
