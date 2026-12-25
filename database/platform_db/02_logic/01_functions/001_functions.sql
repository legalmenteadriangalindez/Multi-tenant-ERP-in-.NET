-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: functions. PostgreSQL 15+.



-- ============================================================================
-- 13.3. INTEGRIDAD FINANCIERA DE PAGOS Y FACTURAS
-- Las sumas entre filas se validan con constraint triggers diferidos. Esto
-- permite guardar cabecera y partidas dentro de una misma transacción.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.assert_saas_payment_allocation_integrity(
    p_tenant_id UUID,
    p_payment_id UUID,
    p_invoice_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_payment_amount       NUMERIC(20, 6);
    v_payment_currency     CHAR(3);
    v_invoice_amount       NUMERIC(20, 6);
    v_invoice_currency     CHAR(3);
    v_payment_allocated    NUMERIC(20, 6);
    v_invoice_allocated    NUMERIC(20, 6);
BEGIN
    SELECT p.amount, p.currency_code
      INTO v_payment_amount, v_payment_currency
      FROM public.saas_payments AS p
     WHERE p.id = p_payment_id
       AND p.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pago % no encontrado para tenant %',
            p_payment_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT i.total_amount, i.currency_code
      INTO v_invoice_amount, v_invoice_currency
      FROM public.saas_invoices AS i
     WHERE i.id = p_invoice_id
       AND i.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Factura % no encontrada para tenant %',
            p_invoice_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    IF v_payment_currency <> v_invoice_currency THEN
        RAISE EXCEPTION
            'Moneda incompatible: pago % / factura %',
            v_payment_currency, v_invoice_currency
            USING ERRCODE = '23514';
    END IF;

    SELECT COALESCE(SUM(a.allocated_amount), 0)
      INTO v_payment_allocated
      FROM public.saas_payment_allocations AS a
     WHERE a.tenant_id = p_tenant_id
       AND a.payment_id = p_payment_id;

    SELECT COALESCE(SUM(a.allocated_amount), 0)
      INTO v_invoice_allocated
      FROM public.saas_payment_allocations AS a
     WHERE a.tenant_id = p_tenant_id
       AND a.invoice_id = p_invoice_id;

    IF v_payment_allocated > v_payment_amount THEN
        RAISE EXCEPTION
            'El pago % tiene asignado % y su importe es %',
            p_payment_id, v_payment_allocated, v_payment_amount
            USING ERRCODE = '23514';
    END IF;

    IF v_invoice_allocated > v_invoice_amount THEN
        RAISE EXCEPTION
            'La factura % tiene asignado % y su total es %',
            p_invoice_id, v_invoice_allocated, v_invoice_amount
            USING ERRCODE = '23514';
    END IF;
END;
$$;



CREATE OR REPLACE FUNCTION public.assert_saas_payment_refund_integrity(
    p_tenant_id UUID,
    p_payment_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_payment_amount   NUMERIC(20, 6);
    v_payment_status   VARCHAR(20);
    v_refunded_amount  NUMERIC(20, 6);
BEGIN
    SELECT p.amount, p.payment_status
      INTO v_payment_amount, v_payment_status
      FROM public.saas_payments AS p
     WHERE p.id = p_payment_id
       AND p.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pago % no encontrado para tenant %',
            p_payment_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT COALESCE(SUM(r.amount), 0)
      INTO v_refunded_amount
      FROM public.payment_refunds AS r
     WHERE r.payment_id = p_payment_id
       AND r.tenant_id = p_tenant_id
       AND r.refund_status = 'succeeded';

    IF v_refunded_amount > v_payment_amount THEN
        RAISE EXCEPTION
            'Los reembolsos del pago % suman % y superan el importe %',
            p_payment_id, v_refunded_amount, v_payment_amount
            USING ERRCODE = '23514';
    END IF;

    IF v_refunded_amount > 0
       AND v_payment_status NOT IN ('captured', 'partially_refunded', 'refunded') THEN
        RAISE EXCEPTION
            'El pago % no admite reembolsos en estado %',
            p_payment_id, v_payment_status
            USING ERRCODE = '23514';
    END IF;
END;
$$;



-- ============================================================================
-- 13.4. CONSISTENCIA ENTRE CABECERA Y LÍNEAS DE FACTURA
-- Los importes de cabecera deben coincidir con la suma de las líneas.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.assert_saas_invoice_line_totals(
    p_tenant_id UUID,
    p_invoice_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_header_subtotal  NUMERIC(20, 6);
    v_header_tax       NUMERIC(20, 6);
    v_header_total     NUMERIC(20, 6);
    v_lines_subtotal   NUMERIC(20, 6);
    v_lines_tax        NUMERIC(20, 6);
    v_lines_total      NUMERIC(20, 6);
BEGIN
    SELECT i.subtotal_amount, i.tax_amount, i.total_amount
      INTO v_header_subtotal, v_header_tax, v_header_total
      FROM public.saas_invoices AS i
     WHERE i.id = p_invoice_id
       AND i.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Factura % no encontrada para tenant %',
            p_invoice_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT COALESCE(SUM(l.subtotal_amount), 0),
           COALESCE(SUM(l.tax_amount), 0),
           COALESCE(SUM(l.total_amount), 0)
      INTO v_lines_subtotal, v_lines_tax, v_lines_total
      FROM public.saas_invoice_lines AS l
     WHERE l.invoice_id = p_invoice_id
       AND l.tenant_id = p_tenant_id;

    IF v_header_subtotal <> v_lines_subtotal
       OR v_header_tax <> v_lines_tax
       OR v_header_total <> v_lines_total THEN
        RAISE EXCEPTION
            'Los totales de la factura % no coinciden con sus líneas. Cabecera: (%, %, %); líneas: (%, %, %)',
            p_invoice_id,
            v_header_subtotal, v_header_tax, v_header_total,
            v_lines_subtotal, v_lines_tax, v_lines_total
            USING ERRCODE = '23514';
    END IF;
END;
$$;
