-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: trigger_functions. PostgreSQL 15+.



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



-- La jerarquía de categorías debe conservar el mismo tipo en todos sus niveles.
CREATE OR REPLACE FUNCTION public.validate_category_parent_type()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_parent_type VARCHAR(30);
BEGIN
    IF NEW.parent_category_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT category_type
      INTO v_parent_type
      FROM public.categories
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.parent_category_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La categoría padre no existe en el tenant indicado'
            USING ERRCODE = '23503';
    END IF;

    IF upper(btrim(v_parent_type)) <> upper(btrim(NEW.category_type)) THEN
        RAISE EXCEPTION 'La categoría padre debe tener el mismo category_type'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$function$;
