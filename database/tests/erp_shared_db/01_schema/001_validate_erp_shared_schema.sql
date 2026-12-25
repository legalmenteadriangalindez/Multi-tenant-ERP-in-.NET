-- ============================================================================
-- ERP_SHARED_DB | Validación integral posterior a instalación
-- PostgreSQL 15+
-- ============================================================================

DO $validation$
DECLARE
    table_count BIGINT;
    tenant_table_count BIGINT;
    fk_count BIGINT;
    rls_count BIGINT;
    forced_rls_count BIGINT;
    missing_tenant_count BIGINT;
    missing_fk_tenant_count BIGINT;
BEGIN
    SELECT COUNT(*)
      INTO table_count
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = 'public' AND c.relkind = 'r';

    SELECT COUNT(DISTINCT c.relname)
      INTO tenant_table_count
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
      JOIN information_schema.columns col
        ON col.table_schema = n.nspname
       AND col.table_name = c.relname
       AND col.column_name = 'tenant_id'
     WHERE n.nspname = 'public' AND c.relkind = 'r';

    SELECT COUNT(*)
      INTO fk_count
      FROM pg_catalog.pg_constraint
     WHERE contype = 'f'
       AND connamespace = 'public'::regnamespace;

    SELECT COUNT(*) FILTER (WHERE relrowsecurity),
           COUNT(*) FILTER (WHERE relforcerowsecurity)
      INTO rls_count, forced_rls_count
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = 'public' AND c.relkind = 'r';

    SELECT COUNT(*)
      INTO missing_tenant_count
      FROM pg_catalog.pg_class c
      JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     WHERE n.nspname = 'public'
       AND c.relkind = 'r'
       AND NOT EXISTS (
           SELECT 1 FROM information_schema.columns col
            WHERE col.table_schema = n.nspname
              AND col.table_name = c.relname
              AND col.column_name = 'tenant_id'
       );

    SELECT COUNT(*)
      INTO missing_fk_tenant_count
      FROM pg_catalog.pg_constraint con
     WHERE con.contype = 'f'
       AND con.connamespace = 'public'::regnamespace
       AND (
           NOT EXISTS (
               SELECT 1
                 FROM unnest(con.conkey) AS src(attnum)
                 JOIN pg_catalog.pg_attribute a
                   ON a.attrelid = con.conrelid AND a.attnum = src.attnum
                WHERE a.attname = 'tenant_id'
           )
           OR NOT EXISTS (
               SELECT 1
                 FROM unnest(con.confkey) AS dst(attnum)
                 JOIN pg_catalog.pg_attribute a
                   ON a.attrelid = con.confrelid AND a.attnum = dst.attnum
                WHERE a.attname = 'tenant_id'
           )
       );

    IF table_count <> 139 THEN
        RAISE EXCEPTION 'Expected 139 public tables, found %', table_count;
    END IF;
    IF tenant_table_count <> table_count OR missing_tenant_count <> 0 THEN
        RAISE EXCEPTION 'Not all tables contain tenant_id. Tables %, tenant tables %, missing %',
            table_count, tenant_table_count, missing_tenant_count;
    END IF;
    IF fk_count <> 309 THEN
        RAISE EXCEPTION 'Expected 309 foreign keys from the base model, found %', fk_count;
    END IF;
    IF missing_fk_tenant_count <> 0 THEN
        RAISE EXCEPTION '% foreign keys do not include tenant_id', missing_fk_tenant_count;
    END IF;
    IF rls_count <> table_count OR forced_rls_count <> table_count THEN
        RAISE EXCEPTION 'RLS is not enabled and forced on every table. RLS %, forced % of %',
            rls_count, forced_rls_count, table_count;
    END IF;

    RAISE NOTICE 'ERP_SHARED_DB OK: % tables, % FKs, RLS enabled and forced on all tables.',
        table_count, fk_count;
END;
$validation$;


-- El rol runtime debe existir, no ser superuser/BYPASSRLS y no ser propietario de tablas.
DO $runtime_validation$
DECLARE
    runtime_oid OID;
    is_superuser BOOLEAN;
    bypass_rls BOOLEAN;
    owned_table_count BIGINT;
BEGIN
    SELECT oid, rolsuper, rolbypassrls
      INTO runtime_oid, is_superuser, bypass_rls
      FROM pg_catalog.pg_roles
     WHERE rolname = 'erp_runtime';

    IF runtime_oid IS NULL THEN
        RAISE EXCEPTION 'Role erp_runtime does not exist';
    END IF;

    IF is_superuser OR bypass_rls THEN
        RAISE EXCEPTION 'Role erp_runtime must not be SUPERUSER or BYPASSRLS';
    END IF;

    SELECT COUNT(*)
      INTO owned_table_count
      FROM pg_catalog.pg_class
     WHERE relnamespace = 'public'::regnamespace
       AND relkind IN ('r', 'p')
       AND relowner = runtime_oid;

    IF owned_table_count > 0 THEN
        RAISE EXCEPTION 'Role erp_runtime must not own application tables';
    END IF;
END;
$runtime_validation$;

-- Los agregados almacenados deben coincidir con el detalle auditable.
DO $aggregate_validation$
DECLARE
    mismatch_count BIGINT;
BEGIN
    SELECT COUNT(*)
      INTO mismatch_count
      FROM (
          SELECT p.tenant_id, p.id
            FROM public.customer_payments p
            LEFT JOIN public.customer_payment_allocations a
              ON a.tenant_id = p.tenant_id AND a.customer_payment_id = p.id
           GROUP BY p.tenant_id, p.id, p.allocated_amount
          HAVING p.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
          UNION ALL
          SELECT r.tenant_id, r.id
            FROM public.receivables r
            LEFT JOIN public.customer_payment_allocations a
              ON a.tenant_id = r.tenant_id AND a.receivable_id = r.id
           GROUP BY r.tenant_id, r.id, r.allocated_amount
          HAVING r.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
          UNION ALL
          SELECT p.tenant_id, p.id
            FROM public.supplier_payments p
            LEFT JOIN public.supplier_payment_allocations a
              ON a.tenant_id = p.tenant_id AND a.supplier_payment_id = p.id
           GROUP BY p.tenant_id, p.id, p.allocated_amount
          HAVING p.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
          UNION ALL
          SELECT p.tenant_id, p.id
            FROM public.payables p
            LEFT JOIN public.supplier_payment_allocations a
              ON a.tenant_id = p.tenant_id AND a.payable_id = p.id
           GROUP BY p.tenant_id, p.id, p.allocated_amount
          HAVING p.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
          UNION ALL
          SELECT i.tenant_id, i.id
            FROM public.receivable_installments i
            LEFT JOIN public.customer_payment_allocations a
              ON a.tenant_id = i.tenant_id
             AND a.receivable_id = i.receivable_id
             AND a.receivable_installment_id = i.id
           GROUP BY i.tenant_id, i.id, i.allocated_amount
          HAVING i.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
          UNION ALL
          SELECT i.tenant_id, i.id
            FROM public.payable_installments i
            LEFT JOIN public.supplier_payment_allocations a
              ON a.tenant_id = i.tenant_id
             AND a.payable_id = i.payable_id
             AND a.payable_installment_id = i.id
           GROUP BY i.tenant_id, i.id, i.allocated_amount
          HAVING i.allocated_amount <> COALESCE(SUM(a.allocated_amount), 0)
      ) AS mismatches;

    IF mismatch_count > 0 THEN
        RAISE EXCEPTION '% payment allocation aggregates differ from their detail rows', mismatch_count;
    END IF;
END;
$aggregate_validation$;

-- El impuesto declarado en cada línea debe corresponder al detalle tributario.
DO $tax_validation$
DECLARE
    mismatch_count BIGINT;
BEGIN
    SELECT COUNT(*)
      INTO mismatch_count
      FROM (
          SELECT l.tenant_id, l.id
            FROM public.sales_invoice_lines l
            LEFT JOIN public.sales_invoice_line_taxes t
              ON t.tenant_id = l.tenant_id AND t.sales_invoice_line_id = l.id
           GROUP BY l.tenant_id, l.id, l.line_tax_total
          HAVING l.line_tax_total <> COALESCE(SUM(t.tax_amount), 0)
          UNION ALL
          SELECT l.tenant_id, l.id
            FROM public.purchase_invoice_lines l
            LEFT JOIN public.purchase_invoice_line_taxes t
              ON t.tenant_id = l.tenant_id AND t.purchase_invoice_line_id = l.id
           GROUP BY l.tenant_id, l.id, l.line_tax_total
          HAVING l.line_tax_total <> COALESCE(SUM(t.tax_amount), 0)
      ) AS tax_mismatches;

    IF mismatch_count > 0 THEN
        RAISE EXCEPTION '% invoice lines have tax totals inconsistent with their tax detail', mismatch_count;
    END IF;
END;
$tax_validation$;


-- Los asientos publicados deben tener al menos dos líneas y estar balanceados.
DO $journal_validation$
DECLARE
    invalid_entries BIGINT;
BEGIN
    SELECT COUNT(*)
      INTO invalid_entries
      FROM (
          SELECT j.tenant_id, j.id
            FROM public.journal_entries j
            LEFT JOIN public.journal_entry_lines l
              ON l.tenant_id = j.tenant_id
             AND l.journal_entry_id = j.id
           WHERE j.entry_status = 'posted'
           GROUP BY j.tenant_id, j.id
          HAVING COUNT(l.id) < 2
              OR COUNT(*) FILTER (
                    WHERE l.id IS NOT NULL
                      AND (l.debit_base_amount IS NULL OR l.credit_base_amount IS NULL)
                 ) > 0
              OR COALESCE(SUM(l.debit_base_amount), 0) <> COALESCE(SUM(l.credit_base_amount), 0)
              OR COALESCE(SUM(l.debit_base_amount), 0) <= 0
      ) AS invalid;

    IF invalid_entries > 0 THEN
        RAISE EXCEPTION '% posted journal entries are not balanced or have incomplete lines', invalid_entries;
    END IF;
END;
$journal_validation$;

-- Un almacén con política de inventario negativo desactivada no puede tener
-- cantidades negativas en su proyección de existencias.
DO $stock_validation$
DECLARE
    invalid_balances BIGINT;
BEGIN
    SELECT COUNT(*)
      INTO invalid_balances
      FROM public.stock_balances b
      JOIN public.warehouses w
        ON w.tenant_id = b.tenant_id
       AND w.id = b.warehouse_id
     WHERE b.quantity_on_hand < 0
       AND w.allow_negative_stock = false;

    IF invalid_balances > 0 THEN
        RAISE EXCEPTION '% stock balances violate the warehouse negative-stock policy', invalid_balances;
    END IF;
END;
$stock_validation$;

-- Inventario por tipo de restricción.
SELECT
    CASE contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'c' THEN 'CHECK'
        WHEN 'x' THEN 'EXCLUDE'
        ELSE contype::TEXT
    END AS constraint_type,
    COUNT(*) AS total
FROM pg_catalog.pg_constraint
WHERE connamespace = 'public'::regnamespace
GROUP BY contype
ORDER BY constraint_type;

-- Tablas con RLS y FORCE RLS.
SELECT c.relname AS table_name, c.relrowsecurity AS rls_enabled,
       c.relforcerowsecurity AS force_rls
FROM pg_catalog.pg_class c
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relkind = 'r'
ORDER BY c.relname;

-- Índices no válidos o no listos: el resultado esperado es cero filas.
SELECT schemaname, tablename, indexname
FROM pg_catalog.pg_indexes i
JOIN pg_catalog.pg_class c ON c.relname = i.indexname
JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace AND n.nspname = i.schemaname
JOIN pg_catalog.pg_index x ON x.indexrelid = c.oid
WHERE i.schemaname = 'public'
  AND (NOT x.indisvalid OR NOT x.indisready)
ORDER BY tablename, indexname;

-- Documentos con agregados de pago fuera de rango.
SELECT 'customer_payments' AS table_name, tenant_id, id, allocated_amount, amount_received AS total_amount
FROM public.customer_payments
WHERE allocated_amount < 0 OR allocated_amount > amount_received
UNION ALL
SELECT 'receivables', tenant_id, id, allocated_amount, original_amount
FROM public.receivables
WHERE allocated_amount < 0 OR allocated_amount > original_amount
UNION ALL
SELECT 'supplier_payments', tenant_id, id, allocated_amount, amount_paid
FROM public.supplier_payments
WHERE allocated_amount < 0 OR allocated_amount > amount_paid
UNION ALL
SELECT 'payables', tenant_id, id, allocated_amount, original_amount
FROM public.payables
WHERE allocated_amount < 0 OR allocated_amount > original_amount
UNION ALL
SELECT 'receivable_installments', tenant_id, id, allocated_amount, installment_amount
FROM public.receivable_installments
WHERE allocated_amount < 0 OR allocated_amount > installment_amount
UNION ALL
SELECT 'payable_installments', tenant_id, id, allocated_amount, installment_amount
FROM public.payable_installments
WHERE allocated_amount < 0 OR allocated_amount > installment_amount;
