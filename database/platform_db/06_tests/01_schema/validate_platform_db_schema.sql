-- ============================================================================
-- 02_validate_platform_db.sql
-- Ejecutar conectado a platform_db después de 01_platform_db_schema.sql.
-- No modifica datos.
-- ============================================================================

-- 1. Inventario de tablas.
SELECT COUNT(*) AS total_tables
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- 2. Inventario de relaciones.
SELECT COUNT(*) AS total_foreign_keys
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
  AND contype = 'f';

SELECT
    conrelid::regclass AS child_table,
    conname AS constraint_name,
    confrelid::regclass AS parent_table,
    pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
  AND contype = 'f'
ORDER BY child_table::text, constraint_name;

-- 3. Extensiones requeridas.
SELECT extname, extversion
FROM pg_extension
WHERE extname = 'btree_gist';

-- 4. Restricciones temporales.
SELECT conrelid::regclass AS table_name,
       conname,
       pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
  AND contype = 'x'
ORDER BY conrelid::regclass::text, conname;

-- 5. Triggers de integridad específicos.
SELECT event_object_table AS table_name,
       trigger_name,
       action_timing,
       event_manipulation
FROM information_schema.triggers
WHERE trigger_schema = 'public'
  AND trigger_name IN (
      'trg_data_store_assignment_rules',
      'trg_prevent_invalid_dedicated_store_conversion',
      'trg_validate_saas_payment_allocation_rows',
      'trg_validate_saas_payment_refund_rows',
      'trg_validate_saas_payment_updates',
      'trg_validate_saas_invoice_updates',
      'trg_validate_saas_invoice_line_rows'
  )
ORDER BY event_object_table, trigger_name, event_manipulation;

-- 6. Inconsistencias financieras: todos los conteos deben ser cero.
SELECT COUNT(*) AS payment_invoice_currency_mismatches
FROM public.saas_payment_allocations a
JOIN public.saas_payments p
  ON p.id = a.payment_id AND p.tenant_id = a.tenant_id
JOIN public.saas_invoices i
  ON i.id = a.invoice_id AND i.tenant_id = a.tenant_id
WHERE p.currency_code <> i.currency_code;

SELECT COUNT(*) AS overallocated_payments
FROM (
    SELECT p.id
    FROM public.saas_payments p
    JOIN public.saas_payment_allocations a
      ON a.payment_id = p.id AND a.tenant_id = p.tenant_id
    GROUP BY p.id, p.amount
    HAVING SUM(a.allocated_amount) > p.amount
) AS invalid_payments;

SELECT COUNT(*) AS overallocated_invoices
FROM (
    SELECT i.id
    FROM public.saas_invoices i
    JOIN public.saas_payment_allocations a
      ON a.invoice_id = i.id AND a.tenant_id = i.tenant_id
    GROUP BY i.id, i.total_amount
    HAVING SUM(a.allocated_amount) > i.total_amount
) AS invalid_invoices;

SELECT COUNT(*) AS over_refunded_payments
FROM (
    SELECT p.id
    FROM public.saas_payments p
    JOIN public.payment_refunds r
      ON r.payment_id = p.id AND r.tenant_id = p.tenant_id
    WHERE r.refund_status = 'succeeded'
    GROUP BY p.id, p.amount
    HAVING SUM(r.amount) > p.amount
) AS invalid_refunds;

SELECT COUNT(*) AS invoice_header_line_mismatches
FROM (
    SELECT i.id
    FROM public.saas_invoices i
    LEFT JOIN public.saas_invoice_lines l
      ON l.invoice_id = i.id AND l.tenant_id = i.tenant_id
    GROUP BY i.id, i.subtotal_amount, i.tax_amount, i.total_amount
    HAVING i.subtotal_amount <> COALESCE(SUM(l.subtotal_amount), 0)
        OR i.tax_amount <> COALESCE(SUM(l.tax_amount), 0)
        OR i.total_amount <> COALESCE(SUM(l.total_amount), 0)
) AS invalid_invoice_totals;

-- 7. Almacenes dedicados asignados a más de un tenant: debe devolver cero filas.
SELECT a.data_store_id,
       COUNT(DISTINCT a.tenant_id) AS tenant_count
FROM public.tenant_database_assignments a
JOIN public.data_stores ds ON ds.id = a.data_store_id
WHERE ds.store_kind = 'dedicated'
  AND a.assignment_status = 'active'
GROUP BY a.data_store_id
HAVING COUNT(DISTINCT a.tenant_id) > 1;

-- 8. Índices redundantes retirados: debe devolver cero filas.
SELECT indexname
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_tenant_module_events_performed_by',
      'idx_tenant_module_installations_installed_by',
      'idx_tenant_entitlement_overrides_created_by',
      'idx_saas_billing_profiles_tenant_id',
      'idx_tenant_platform_settings_tenant'
  );
