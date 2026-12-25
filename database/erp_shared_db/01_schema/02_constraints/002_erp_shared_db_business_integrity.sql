-- ============================================================================
-- ERP_SHARED_DB | Reglas de negocio e integridad complementaria
-- PostgreSQL 15+
-- Ejecutar después de 02_erp_shared_db_relations.sql, sobre una base nueva.
-- ============================================================================

BEGIN;
SET search_path = pg_catalog, public, pg_temp;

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
ALTER TABLE public.warehouses
    ADD COLUMN allow_negative_stock BOOLEAN NOT NULL DEFAULT false;

-- ---------------------------------------------------------------------------
-- 5. Saldos de cartera: total aplicado mantenido transaccionalmente
-- ---------------------------------------------------------------------------
ALTER TABLE public.customer_payments
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_customer_payments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= amount_received);

ALTER TABLE public.receivables
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_receivables_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= original_amount);

ALTER TABLE public.receivable_installments
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_receivable_installments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= installment_amount);

ALTER TABLE public.supplier_payments
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_supplier_payments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= amount_paid);

ALTER TABLE public.payables
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_payables_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= original_amount);

ALTER TABLE public.payable_installments
    ADD COLUMN allocated_amount NUMERIC(20, 6) NOT NULL DEFAULT 0,
    ADD CONSTRAINT ck_payable_installments_allocated_amount
        CHECK (allocated_amount >= 0 AND allocated_amount <= installment_amount);

COMMENT ON COLUMN public.customer_payments.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.receivables.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.receivable_installments.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.supplier_payments.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.payables.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.payable_installments.allocated_amount IS
    'Aggregate maintained only by allocation triggers; do not update from application code.';
COMMENT ON COLUMN public.warehouses.allow_negative_stock IS
    'When false, stock_balances cannot contain a negative quantity_on_hand.';

CREATE OR REPLACE FUNCTION public.validate_customer_payment_allocation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    payment_company_id BIGINT;
    payment_customer_id BIGINT;
    payment_currency CHAR(3);
    receivable_company_id BIGINT;
    receivable_customer_id BIGINT;
    receivable_currency CHAR(3);
BEGIN
    IF TG_OP = 'UPDATE' AND (
        NEW.tenant_id IS DISTINCT FROM OLD.tenant_id OR
        NEW.customer_payment_id IS DISTINCT FROM OLD.customer_payment_id OR
        NEW.receivable_id IS DISTINCT FROM OLD.receivable_id OR
        NEW.receivable_installment_id IS DISTINCT FROM OLD.receivable_installment_id
    ) THEN
        RAISE EXCEPTION 'Payment allocation references are immutable; delete and recreate the allocation';
    END IF;

    SELECT company_id, customer_id, currency_code
      INTO payment_company_id, payment_customer_id, payment_currency
      FROM public.customer_payments
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.customer_payment_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Customer payment % does not exist in tenant %', NEW.customer_payment_id, NEW.tenant_id;
    END IF;

    SELECT company_id, customer_id, currency_code
      INTO receivable_company_id, receivable_customer_id, receivable_currency
      FROM public.receivables
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.receivable_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Receivable % does not exist in tenant %', NEW.receivable_id, NEW.tenant_id;
    END IF;

    IF payment_company_id IS DISTINCT FROM receivable_company_id
       OR payment_customer_id IS DISTINCT FROM receivable_customer_id
       OR payment_currency IS DISTINCT FROM receivable_currency THEN
        RAISE EXCEPTION 'Payment and receivable must have the same company, customer and currency';
    END IF;

    RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.validate_supplier_payment_allocation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    payment_company_id BIGINT;
    payment_supplier_id BIGINT;
    payment_currency CHAR(3);
    payable_company_id BIGINT;
    payable_supplier_id BIGINT;
    payable_currency CHAR(3);
BEGIN
    IF TG_OP = 'UPDATE' AND (
        NEW.tenant_id IS DISTINCT FROM OLD.tenant_id OR
        NEW.supplier_payment_id IS DISTINCT FROM OLD.supplier_payment_id OR
        NEW.payable_id IS DISTINCT FROM OLD.payable_id OR
        NEW.payable_installment_id IS DISTINCT FROM OLD.payable_installment_id
    ) THEN
        RAISE EXCEPTION 'Payment allocation references are immutable; delete and recreate the allocation';
    END IF;

    SELECT company_id, supplier_id, currency_code
      INTO payment_company_id, payment_supplier_id, payment_currency
      FROM public.supplier_payments
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.supplier_payment_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Supplier payment % does not exist in tenant %', NEW.supplier_payment_id, NEW.tenant_id;
    END IF;

    SELECT company_id, supplier_id, currency_code
      INTO payable_company_id, payable_supplier_id, payable_currency
      FROM public.payables
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.payable_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Payable % does not exist in tenant %', NEW.payable_id, NEW.tenant_id;
    END IF;

    IF payment_company_id IS DISTINCT FROM payable_company_id
       OR payment_supplier_id IS DISTINCT FROM payable_supplier_id
       OR payment_currency IS DISTINCT FROM payable_currency THEN
        RAISE EXCEPTION 'Supplier payment and payable must have the same company, supplier and currency';
    END IF;

    RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.maintain_payment_allocation_totals()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    tenant_value UUID;
    payment_id_value BIGINT;
    document_id_value BIGINT;
    installment_id_value BIGINT;
    payment_table_name TEXT := TG_ARGV[0];
    payment_id_column TEXT := TG_ARGV[1];
    document_table_name TEXT := TG_ARGV[2];
    document_id_column TEXT := TG_ARGV[3];
    installment_table_name TEXT := TG_ARGV[4];
    installment_parent_id_column TEXT := TG_ARGV[5];
    installment_id_column TEXT := TG_ARGV[6];
    amount_delta NUMERIC(20, 6);
    affected_rows BIGINT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        tenant_value := NEW.tenant_id;
        payment_id_value := (to_jsonb(NEW) ->> payment_id_column)::BIGINT;
        document_id_value := (to_jsonb(NEW) ->> document_id_column)::BIGINT;
        installment_id_value := NULLIF(to_jsonb(NEW) ->> installment_id_column, '')::BIGINT;
        amount_delta := NEW.allocated_amount;
    ELSIF TG_OP = 'UPDATE' THEN
        tenant_value := NEW.tenant_id;
        payment_id_value := (to_jsonb(NEW) ->> payment_id_column)::BIGINT;
        document_id_value := (to_jsonb(NEW) ->> document_id_column)::BIGINT;
        installment_id_value := NULLIF(to_jsonb(NEW) ->> installment_id_column, '')::BIGINT;
        amount_delta := NEW.allocated_amount - OLD.allocated_amount;
    ELSE
        tenant_value := OLD.tenant_id;
        payment_id_value := (to_jsonb(OLD) ->> payment_id_column)::BIGINT;
        document_id_value := (to_jsonb(OLD) ->> document_id_column)::BIGINT;
        installment_id_value := NULLIF(to_jsonb(OLD) ->> installment_id_column, '')::BIGINT;
        amount_delta := -OLD.allocated_amount;
    END IF;

    IF amount_delta = 0 THEN
        RETURN NULL;
    END IF;

    -- Los UPDATE atómicos y sus CHECK impiden superar los importes disponibles,
    -- incluso cuando dos transacciones asignan pagos concurrentemente.
    EXECUTE format(
        'UPDATE public.%I
            SET allocated_amount = allocated_amount + $1
          WHERE tenant_id = $2 AND id = $3',
        payment_table_name
    ) USING amount_delta, tenant_value, payment_id_value;
    GET DIAGNOSTICS affected_rows = ROW_COUNT;

    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Could not maintain aggregate in % for tenant % and id %',
            payment_table_name, tenant_value, payment_id_value;
    END IF;

    EXECUTE format(
        'UPDATE public.%I
            SET allocated_amount = allocated_amount + $1
          WHERE tenant_id = $2 AND id = $3',
        document_table_name
    ) USING amount_delta, tenant_value, document_id_value;
    GET DIAGNOSTICS affected_rows = ROW_COUNT;

    IF affected_rows <> 1 THEN
        RAISE EXCEPTION 'Could not maintain aggregate in % for tenant % and id %',
            document_table_name, tenant_value, document_id_value;
    END IF;

    IF installment_id_value IS NOT NULL THEN
        EXECUTE format(
            'UPDATE public.%I
                SET allocated_amount = allocated_amount + $1
              WHERE tenant_id = $2 AND %I = $3 AND id = $4',
            installment_table_name,
            installment_parent_id_column
        ) USING amount_delta, tenant_value, document_id_value, installment_id_value;
        GET DIAGNOSTICS affected_rows = ROW_COUNT;

        IF affected_rows <> 1 THEN
            RAISE EXCEPTION 'Could not maintain installment aggregate in % for tenant %, parent %, installment %',
                installment_table_name, tenant_value, document_id_value, installment_id_value;
        END IF;
    END IF;

    RETURN NULL;
END;
$function$;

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

-- ---------------------------------------------------------------------------
-- 6. Alcance empresa-tercero y empresa-producto
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_partner_company_scope()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    partner_id_value BIGINT;
    document_company_id BIGINT;
    partner_company_id BIGINT;
    required_role TEXT := TG_ARGV[1];
BEGIN
    partner_id_value := (to_jsonb(NEW) ->> TG_ARGV[0])::BIGINT;
    IF partner_id_value IS NULL THEN
        RETURN NEW;
    END IF;

    document_company_id := NEW.company_id;

    SELECT company_id
      INTO partner_company_id
      FROM public.business_partners
     WHERE tenant_id = NEW.tenant_id
       AND id = partner_id_value
     FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Business partner % does not exist in tenant %', partner_id_value, NEW.tenant_id;
    END IF;

    IF partner_company_id IS NOT NULL
       AND partner_company_id IS DISTINCT FROM document_company_id THEN
        RAISE EXCEPTION 'Business partner % belongs to company %, not company %',
            partner_id_value, partner_company_id, document_company_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM public.partner_roles
         WHERE tenant_id = NEW.tenant_id
           AND business_partner_id = partner_id_value
           AND role_code = required_role
           AND (valid_during IS NULL OR valid_during @> CURRENT_DATE)
    ) THEN
        RAISE EXCEPTION 'Business partner % does not have active role %',
            partner_id_value, required_role;
    END IF;

    RETURN NEW;
END;
$function$;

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

CREATE OR REPLACE FUNCTION public.validate_product_company_scope()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    product_id_value BIGINT;
    header_id_value BIGINT;
    header_company_id BIGINT;
    product_company_id BIGINT;
    header_row_count BIGINT;
BEGIN
    product_id_value := (to_jsonb(NEW) ->> 'product_id')::BIGINT;
    IF product_id_value IS NULL THEN
        RETURN NEW;
    END IF;

    header_id_value := (to_jsonb(NEW) ->> TG_ARGV[1])::BIGINT;

    EXECUTE format(
        'SELECT company_id FROM public.%I WHERE tenant_id = $1 AND id = $2 FOR SHARE',
        TG_ARGV[0]
    ) INTO header_company_id USING NEW.tenant_id, header_id_value;
    GET DIAGNOSTICS header_row_count = ROW_COUNT;

    IF header_row_count = 0 THEN
        RAISE EXCEPTION 'Parent document % with id % does not exist for tenant %',
            TG_ARGV[0], header_id_value, NEW.tenant_id;
    END IF;

    SELECT company_id
      INTO product_company_id
      FROM public.products
     WHERE tenant_id = NEW.tenant_id
       AND id = product_id_value
     FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product % does not exist in tenant %', product_id_value, NEW.tenant_id;
    END IF;

    IF product_company_id IS NOT NULL
       AND product_company_id IS DISTINCT FROM header_company_id THEN
        RAISE EXCEPTION 'Product % belongs to company %, not company %',
            product_id_value, product_company_id, header_company_id;
    END IF;

    RETURN NEW;
END;
$function$;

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

-- Impide cambiar el ámbito de un tercero si ya está usado por documentos
-- pertenecientes a otra empresa.
CREATE OR REPLACE FUNCTION public.prevent_partner_company_scope_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    item RECORD;
    has_conflict BOOLEAN;
BEGIN
    IF NEW.company_id IS NOT DISTINCT FROM OLD.company_id OR NEW.company_id IS NULL THEN
        RETURN NEW;
    END IF;

    FOR item IN
        SELECT * FROM (VALUES
            ('sales_quotes', 'customer_id'),
            ('sales_orders', 'customer_id'),
            ('sales_deliveries', 'customer_id'),
            ('sales_invoices', 'customer_id'),
            ('sales_credit_notes', 'customer_id'),
            ('sales_debit_notes', 'customer_id'),
            ('sales_returns', 'customer_id'),
            ('customer_credit_limits', 'customer_id'),
            ('receivables', 'customer_id'),
            ('customer_payments', 'customer_id'),
            ('purchase_orders', 'supplier_id'),
            ('purchase_receipts', 'supplier_id'),
            ('purchase_invoices', 'supplier_id'),
            ('purchase_debit_notes', 'supplier_id'),
            ('purchase_returns', 'supplier_id'),
            ('payables', 'supplier_id'),
            ('supplier_payments', 'supplier_id')
        ) AS v(table_name, partner_column)
    LOOP
        EXECUTE format(
            'SELECT EXISTS (
                SELECT 1 FROM public.%I
                 WHERE tenant_id = $1
                   AND %I = $2
                   AND company_id IS DISTINCT FROM $3
            )',
            item.table_name, item.partner_column
        ) INTO has_conflict USING NEW.tenant_id, NEW.id, NEW.company_id;

        IF has_conflict THEN
            RAISE EXCEPTION
                'Cannot change business partner % to company %: it is referenced by documents of another company',
                NEW.id, NEW.company_id;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_business_partners_prevent_scope_change
BEFORE UPDATE OF company_id ON public.business_partners
FOR EACH ROW EXECUTE FUNCTION public.prevent_partner_company_scope_change();

-- Impide restringir el ámbito de un producto cuando ya se utiliza en
-- documentos de una empresa diferente.
CREATE OR REPLACE FUNCTION public.prevent_product_company_scope_change()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    item RECORD;
    has_conflict BOOLEAN;
BEGIN
    IF NEW.company_id IS NOT DISTINCT FROM OLD.company_id OR NEW.company_id IS NULL THEN
        RETURN NEW;
    END IF;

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
            'SELECT EXISTS (
                SELECT 1
                  FROM public.%I AS line
                  JOIN public.%I AS header
                    ON header.tenant_id = line.tenant_id
                   AND header.id = line.%I
                 WHERE line.tenant_id = $1
                   AND line.product_id = $2
                   AND header.company_id IS DISTINCT FROM $3
            )',
            item.line_table, item.header_table, item.header_id_column
        ) INTO has_conflict USING NEW.tenant_id, NEW.id, NEW.company_id;

        IF has_conflict THEN
            RAISE EXCEPTION
                'Cannot change product % to company %: it is referenced by documents of another company',
                NEW.id, NEW.company_id;
        END IF;
    END LOOP;

    -- Inventario y capas de costo guardan company_id directamente, sin cabecera.
    FOR item IN
        SELECT * FROM (VALUES
            ('stock_balances'),
            ('stock_cost_layers')
        ) AS v(table_name)
    LOOP
        EXECUTE format(
            'SELECT EXISTS (
                SELECT 1 FROM public.%I
                 WHERE tenant_id = $1
                   AND product_id = $2
                   AND company_id IS DISTINCT FROM $3
            )',
            item.table_name
        ) INTO has_conflict USING NEW.tenant_id, NEW.id, NEW.company_id;

        IF has_conflict THEN
            RAISE EXCEPTION
                'Cannot change product % to company %: inventory records exist for another company',
                NEW.id, NEW.company_id;
        END IF;
    END LOOP;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_products_prevent_scope_change
BEFORE UPDATE OF company_id ON public.products
FOR EACH ROW EXECUTE FUNCTION public.prevent_product_company_scope_change();

-- Una vez que un documento tiene líneas, su empresa queda fijada. Evita que
-- el cambio de company_id invalide el ámbito de los productos de sus líneas.
CREATE OR REPLACE FUNCTION public.prevent_document_company_change_with_lines()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    has_lines BOOLEAN;
BEGIN
    IF NEW.company_id IS NOT DISTINCT FROM OLD.company_id THEN
        RETURN NEW;
    END IF;

    EXECUTE format(
        'SELECT EXISTS (
            SELECT 1 FROM public.%I
             WHERE tenant_id = $1 AND %I = $2
        )',
        TG_ARGV[0], TG_ARGV[1]
    ) INTO has_lines USING OLD.tenant_id, OLD.id;

    IF has_lines THEN
        RAISE EXCEPTION
            'Cannot change company_id of % % after detail lines have been created',
            TG_TABLE_NAME, OLD.id;
    END IF;

    RETURN NEW;
END;
$function$;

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

-- Las tablas de existencias y capas de costo almacenan company_id directamente.
CREATE OR REPLACE FUNCTION public.validate_direct_product_company_scope()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    product_company_id BIGINT;
BEGIN
    SELECT company_id
      INTO product_company_id
      FROM public.products
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.product_id
     FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product % does not exist in tenant %', NEW.product_id, NEW.tenant_id;
    END IF;

    IF product_company_id IS NOT NULL
       AND product_company_id IS DISTINCT FROM NEW.company_id THEN
        RAISE EXCEPTION 'Product % belongs to company %, not company %',
            NEW.product_id, product_company_id, NEW.company_id;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_stock_balances_validate_product_scope
BEFORE INSERT OR UPDATE OF tenant_id, company_id, product_id
ON public.stock_balances
FOR EACH ROW EXECUTE FUNCTION public.validate_direct_product_company_scope();

CREATE TRIGGER trg_stock_cost_layers_validate_product_scope
BEFORE INSERT OR UPDATE OF tenant_id, company_id, product_id
ON public.stock_cost_layers
FOR EACH ROW EXECUTE FUNCTION public.validate_direct_product_company_scope();

-- ---------------------------------------------------------------------------
-- 7. Prevención de ciclos en jerarquías
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.prevent_hierarchy_cycle()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    parent_id_value BIGINT;
    creates_cycle BOOLEAN;
BEGIN
    -- Serializa cambios de jerarquía por tenant y tabla para impedir ciclos
    -- que podrían aparecer por dos movimientos concurrentes.
    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(TG_TABLE_NAME || ':' || NEW.tenant_id::TEXT, 0)
    );

    parent_id_value := (to_jsonb(NEW) ->> TG_ARGV[0])::BIGINT;

    IF parent_id_value IS NULL THEN
        RETURN NEW;
    END IF;

    IF parent_id_value = NEW.id THEN
        RAISE EXCEPTION 'A hierarchy node cannot be its own parent';
    END IF;

    EXECUTE format(
        'WITH RECURSIVE ancestors(id, parent_id) AS (
            SELECT id, %1$I
              FROM public.%2$I
             WHERE tenant_id = $1 AND id = $2
            UNION
            SELECT parent.id, parent.%1$I
              FROM public.%2$I AS parent
              JOIN ancestors AS child ON parent.id = child.parent_id
             WHERE parent.tenant_id = $1
        )
        SELECT EXISTS (SELECT 1 FROM ancestors WHERE id = $3)',
        TG_ARGV[0], TG_TABLE_NAME
    ) INTO creates_cycle USING NEW.tenant_id, parent_id_value, NEW.id;

    IF creates_cycle THEN
        RAISE EXCEPTION 'Hierarchy cycle detected in table % for record %', TG_TABLE_NAME, NEW.id;
    END IF;

    RETURN NEW;
END;
$function$;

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

-- ---------------------------------------------------------------------------
-- 8. Inventario negativo por almacén
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_stock_balance_policy()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    negative_stock_allowed BOOLEAN;
BEGIN
    SELECT allow_negative_stock
      INTO negative_stock_allowed
      FROM public.warehouses
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.warehouse_id
     FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Warehouse % does not exist in tenant %', NEW.warehouse_id, NEW.tenant_id;
    END IF;

    IF NEW.quantity_on_hand < 0 AND NOT negative_stock_allowed THEN
        RAISE EXCEPTION 'Negative stock is disabled for warehouse %', NEW.warehouse_id;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_stock_balances_validate_policy
BEFORE INSERT OR UPDATE OF tenant_id, warehouse_id, quantity_on_hand
ON public.stock_balances
FOR EACH ROW EXECUTE FUNCTION public.validate_stock_balance_policy();

CREATE OR REPLACE FUNCTION public.prevent_disabling_negative_stock_with_negative_balance()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    IF OLD.allow_negative_stock AND NOT NEW.allow_negative_stock
       AND EXISTS (
           SELECT 1
             FROM public.stock_balances
            WHERE tenant_id = OLD.tenant_id
              AND warehouse_id = OLD.id
              AND quantity_on_hand < 0
       ) THEN
        RAISE EXCEPTION
            'Cannot disable negative stock while warehouse % contains negative balances',
            OLD.id;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_warehouses_protect_negative_stock_policy
BEFORE UPDATE OF allow_negative_stock ON public.warehouses
FOR EACH ROW EXECUTE FUNCTION public.prevent_disabling_negative_stock_with_negative_balance();

-- ---------------------------------------------------------------------------
-- 9. Impuestos de línea y total declarado en línea
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.validate_invoice_line_tax_total()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    tenant_value UUID;
    line_id_value BIGINT;
    declared_tax_total NUMERIC(20, 6);
    calculated_tax_total NUMERIC(20, 6);
    affected_rows BIGINT;
    line_table_name TEXT := TG_ARGV[0];
    tax_table_name TEXT := TG_ARGV[1];
    line_fk_name TEXT := TG_ARGV[2];
BEGIN
    IF TG_TABLE_NAME = line_table_name THEN
        IF TG_OP = 'DELETE' THEN
            tenant_value := OLD.tenant_id;
            line_id_value := OLD.id;
        ELSE
            tenant_value := NEW.tenant_id;
            line_id_value := NEW.id;
        END IF;
    ELSE
        IF TG_OP = 'DELETE' THEN
            tenant_value := OLD.tenant_id;
            line_id_value := (to_jsonb(OLD) ->> line_fk_name)::BIGINT;
        ELSE
            tenant_value := NEW.tenant_id;
            line_id_value := (to_jsonb(NEW) ->> line_fk_name)::BIGINT;
        END IF;
    END IF;

    EXECUTE format(
        'SELECT line_tax_total FROM public.%I WHERE tenant_id = $1 AND id = $2',
        line_table_name
    ) INTO declared_tax_total USING tenant_value, line_id_value;
    GET DIAGNOSTICS affected_rows = ROW_COUNT;

    IF affected_rows = 0 THEN
        RETURN NULL;
    END IF;

    EXECUTE format(
        'SELECT COALESCE(SUM(tax_amount), 0)::NUMERIC(20,6) FROM public.%I WHERE tenant_id = $1 AND %I = $2',
        tax_table_name, line_fk_name
    ) INTO calculated_tax_total USING tenant_value, line_id_value;

    IF declared_tax_total IS DISTINCT FROM calculated_tax_total THEN
        RAISE EXCEPTION 'Declared line_tax_total (%) differs from tax detail total (%) for line %',
            declared_tax_total, calculated_tax_total, line_id_value;
    END IF;

    RETURN NULL;
END;
$function$;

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

CREATE OR REPLACE FUNCTION public.protect_invoice_tax_line_reference()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    reference_column TEXT := TG_ARGV[0];
BEGIN
    IF NEW.tenant_id IS DISTINCT FROM OLD.tenant_id
       OR (to_jsonb(NEW) ->> reference_column)
          IS DISTINCT FROM (to_jsonb(OLD) ->> reference_column) THEN
        RAISE EXCEPTION 'Invoice tax detail cannot be moved to another invoice line; delete and recreate it';
    END IF;
    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_sales_invoice_tax_detail_reference_immutable
BEFORE UPDATE OF tenant_id, sales_invoice_line_id
ON public.sales_invoice_line_taxes
FOR EACH ROW EXECUTE FUNCTION public.protect_invoice_tax_line_reference('sales_invoice_line_id');

CREATE TRIGGER trg_purchase_invoice_tax_detail_reference_immutable
BEFORE UPDATE OF tenant_id, purchase_invoice_line_id
ON public.purchase_invoice_line_taxes
FOR EACH ROW EXECUTE FUNCTION public.protect_invoice_tax_line_reference('purchase_invoice_line_id');

-- ---------------------------------------------------------------------------
-- 10. Contabilidad: proteger asientos publicados y exigir balance
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.protect_posted_journal_entry()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
BEGIN
    IF OLD.entry_status = 'posted' THEN
        RAISE EXCEPTION 'Posted journal entries are immutable; create a reversal entry instead';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_00_protect_posted_journal_entry
BEFORE UPDATE OR DELETE ON public.journal_entries
FOR EACH ROW EXECUTE FUNCTION public.protect_posted_journal_entry();

CREATE OR REPLACE FUNCTION public.protect_posted_journal_entry_lines()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    entry_id_value BIGINT;
    entry_status_value VARCHAR(20);
BEGIN
    IF TG_OP = 'UPDATE' AND (
        NEW.tenant_id IS DISTINCT FROM OLD.tenant_id OR
        NEW.journal_entry_id IS DISTINCT FROM OLD.journal_entry_id
    ) THEN
        RAISE EXCEPTION 'A journal entry line cannot be moved to another journal entry';
    END IF;

    entry_id_value := CASE WHEN TG_OP = 'DELETE' THEN OLD.journal_entry_id ELSE NEW.journal_entry_id END;

    SELECT entry_status
      INTO entry_status_value
      FROM public.journal_entries
     WHERE tenant_id = CASE WHEN TG_OP = 'DELETE' THEN OLD.tenant_id ELSE NEW.tenant_id END
       AND id = entry_id_value
     FOR UPDATE;

    IF entry_status_value = 'posted' THEN
        RAISE EXCEPTION 'Lines of a posted journal entry are immutable';
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_00_protect_posted_journal_entry_lines
BEFORE INSERT OR UPDATE OR DELETE ON public.journal_entry_lines
FOR EACH ROW EXECUTE FUNCTION public.protect_posted_journal_entry_lines();

CREATE OR REPLACE FUNCTION public.validate_journal_entry_account_scope()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    entry_company_id BIGINT;
    chart_company_id BIGINT;
    can_post BOOLEAN;
BEGIN
    SELECT company_id
      INTO entry_company_id
      FROM public.journal_entries
     WHERE tenant_id = NEW.tenant_id AND id = NEW.journal_entry_id;

    SELECT coa.company_id, account.allows_posting
      INTO chart_company_id, can_post
      FROM public.accounts AS account
      JOIN public.chart_of_accounts AS coa
        ON coa.tenant_id = account.tenant_id
       AND coa.id = account.chart_of_accounts_id
     WHERE account.tenant_id = NEW.tenant_id
       AND account.id = NEW.account_id
     FOR SHARE OF account, coa;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Account % does not exist in tenant %', NEW.account_id, NEW.tenant_id;
    END IF;

    IF chart_company_id IS DISTINCT FROM entry_company_id THEN
        RAISE EXCEPTION 'Account chart must belong to the journal entry company';
    END IF;

    IF NOT can_post THEN
        RAISE EXCEPTION 'Account % is a parent account and does not allow posting', NEW.account_id;
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_journal_entry_lines_account_scope
BEFORE INSERT OR UPDATE OF tenant_id, journal_entry_id, account_id
ON public.journal_entry_lines
FOR EACH ROW EXECUTE FUNCTION public.validate_journal_entry_account_scope();

CREATE OR REPLACE FUNCTION public.validate_journal_entry_period_date()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    period_start DATE;
    period_end DATE;
BEGIN
    SELECT starts_on, ends_on
      INTO period_start, period_end
      FROM public.accounting_periods
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.accounting_period_id
       AND company_id = NEW.company_id
     FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Accounting period % does not belong to company %',
            NEW.accounting_period_id, NEW.company_id;
    END IF;

    IF NEW.entry_date < period_start OR NEW.entry_date > period_end THEN
        RAISE EXCEPTION 'Journal entry date % is outside accounting period [% - %]',
            NEW.entry_date, period_start, period_end;
    END IF;

    IF NEW.entry_status = 'posted' AND NEW.posted_at IS NULL THEN
        RAISE EXCEPTION 'posted_at is required when a journal entry is posted';
    END IF;

    RETURN NEW;
END;
$function$;

CREATE TRIGGER trg_journal_entries_validate_period
BEFORE INSERT OR UPDATE OF tenant_id, company_id, accounting_period_id, entry_date, entry_status, posted_at
ON public.journal_entries
FOR EACH ROW EXECUTE FUNCTION public.validate_journal_entry_period_date();

CREATE OR REPLACE FUNCTION public.assert_journal_entry_balanced()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $function$
DECLARE
    tenant_value UUID;
    entry_id_value BIGINT;
    entry_status_value VARCHAR(20);
    line_count BIGINT;
    missing_base_count BIGINT;
    debit_total NUMERIC(30, 6);
    credit_total NUMERIC(30, 6);
BEGIN
    IF TG_TABLE_NAME = 'journal_entries' THEN
        tenant_value := CASE WHEN TG_OP = 'DELETE' THEN OLD.tenant_id ELSE NEW.tenant_id END;
        entry_id_value := CASE WHEN TG_OP = 'DELETE' THEN OLD.id ELSE NEW.id END;
    ELSE
        tenant_value := CASE WHEN TG_OP = 'DELETE' THEN OLD.tenant_id ELSE NEW.tenant_id END;
        entry_id_value := CASE WHEN TG_OP = 'DELETE' THEN OLD.journal_entry_id ELSE NEW.journal_entry_id END;
    END IF;

    SELECT entry_status
      INTO entry_status_value
      FROM public.journal_entries
     WHERE tenant_id = tenant_value AND id = entry_id_value;

    IF NOT FOUND OR entry_status_value <> 'posted' THEN
        RETURN NULL;
    END IF;

    SELECT COUNT(*),
           COUNT(*) FILTER (WHERE debit_base_amount IS NULL OR credit_base_amount IS NULL),
           COALESCE(SUM(debit_base_amount), 0),
           COALESCE(SUM(credit_base_amount), 0)
      INTO line_count, missing_base_count, debit_total, credit_total
      FROM public.journal_entry_lines
     WHERE tenant_id = tenant_value
       AND journal_entry_id = entry_id_value;

    IF line_count < 2 THEN
        RAISE EXCEPTION 'A posted journal entry must contain at least two lines';
    END IF;

    IF missing_base_count > 0 THEN
        RAISE EXCEPTION 'All posted journal entry lines require debit_base_amount and credit_base_amount';
    END IF;

    IF round(debit_total, 6) <> round(credit_total, 6) OR debit_total <= 0 THEN
        RAISE EXCEPTION 'Journal entry % is not balanced: debit %, credit %',
            entry_id_value, debit_total, credit_total;
    END IF;

    RETURN NULL;
END;
$function$;

CREATE CONSTRAINT TRIGGER trg_journal_entries_balance_header
AFTER INSERT OR UPDATE ON public.journal_entries
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.assert_journal_entry_balanced();

CREATE CONSTRAINT TRIGGER trg_journal_entry_lines_balance_detail
AFTER INSERT OR UPDATE OR DELETE ON public.journal_entry_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW EXECUTE FUNCTION public.assert_journal_entry_balanced();

COMMIT;
