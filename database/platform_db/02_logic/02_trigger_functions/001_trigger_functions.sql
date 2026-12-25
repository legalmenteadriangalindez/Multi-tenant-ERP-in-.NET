-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: trigger_functions. PostgreSQL 15+.



-- ============================================================================
-- 01. FUNCIONES COMUNES
-- ============================================================================

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;



-- ============================================================================
-- 13.2. EXCLUSIVIDAD Y ESTADO DE LOS ALMACENES
-- Un almacén dedicado puede servir a un solo tenant. Un almacén compartido
-- puede servir a varios. Toda nueva asignación activa requiere store_status
-- = 'ready'. Las asignaciones existentes pueden permanecer durante maintenance.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.enforce_data_store_assignment_rules()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_store_kind       VARCHAR(20);
    v_store_status     VARCHAR(20);
    v_other_tenant_id  UUID;
BEGIN
    IF NEW.assignment_status <> 'active' THEN
        RETURN NEW;
    END IF;

    SELECT ds.store_kind, ds.store_status
      INTO v_store_kind, v_store_status
      FROM public.data_stores AS ds
     WHERE ds.id = NEW.data_store_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El almacén % no existe', NEW.data_store_id
            USING ERRCODE = '23503';
    END IF;

    IF v_store_status <> 'ready' THEN
        RAISE EXCEPTION
            'No se puede activar una asignación sobre el almacén %: estado %',
            NEW.data_store_id, v_store_status
            USING ERRCODE = '23514';
    END IF;

    IF v_store_kind = 'dedicated' THEN
        SELECT a.tenant_id
          INTO v_other_tenant_id
          FROM public.tenant_database_assignments AS a
         WHERE a.data_store_id = NEW.data_store_id
           AND a.assignment_status = 'active'
           AND a.tenant_id <> NEW.tenant_id
           AND a.id IS DISTINCT FROM NEW.id
         LIMIT 1;

        IF FOUND THEN
            RAISE EXCEPTION
                'El almacén dedicado % ya está asignado al tenant %',
                NEW.data_store_id, v_other_tenant_id
                USING ERRCODE = '23505';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;



CREATE OR REPLACE FUNCTION public.prevent_invalid_dedicated_store_conversion()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_tenant_count BIGINT;
BEGIN
    IF NEW.store_kind = 'dedicated' AND OLD.store_kind <> 'dedicated' THEN
        SELECT COUNT(DISTINCT a.tenant_id)
          INTO v_tenant_count
          FROM public.tenant_database_assignments AS a
         WHERE a.data_store_id = NEW.id
           AND a.assignment_status = 'active';

        IF v_tenant_count > 1 THEN
            RAISE EXCEPTION
                'No se puede convertir el almacén % a dedicated: sirve a % tenants',
                NEW.id, v_tenant_count
                USING ERRCODE = '23514';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;



CREATE OR REPLACE FUNCTION public.validate_saas_payment_allocation_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            NEW.tenant_id, NEW.payment_id, NEW.invoice_id
        );
    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            OLD.tenant_id, OLD.payment_id, OLD.invoice_id
        );
        PERFORM public.assert_saas_payment_allocation_integrity(
            NEW.tenant_id, NEW.payment_id, NEW.invoice_id
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            OLD.tenant_id, OLD.payment_id, OLD.invoice_id
        );
    END IF;

    RETURN NULL;
END;
$$;



CREATE OR REPLACE FUNCTION public.validate_saas_payment_refund_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.payment_id
        );
    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            OLD.tenant_id, OLD.payment_id
        );
        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.payment_id
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            OLD.tenant_id, OLD.payment_id
        );
    END IF;

    RETURN NULL;
END;
$$;



CREATE OR REPLACE FUNCTION public.validate_saas_invoice_line_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        PERFORM public.assert_saas_invoice_line_totals(
            OLD.tenant_id, OLD.invoice_id
        );
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        PERFORM public.assert_saas_invoice_line_totals(
            NEW.tenant_id, NEW.invoice_id
        );
    END IF;

    RETURN NULL;
END;
$$;



-- ============================================================================
-- 13.5. VALIDACIÓN DE CAMBIOS EN CABECERAS FINANCIERAS
-- Las modificaciones posteriores en pagos/facturas vuelven a comprobar las
-- asignaciones, reembolsos y sumas de líneas relacionadas.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.validate_saas_financial_parent_updates()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_row RECORD;
BEGIN
    IF TG_TABLE_NAME = 'saas_payments' THEN
        IF OLD.amount IS NOT DISTINCT FROM NEW.amount
           AND OLD.currency_code IS NOT DISTINCT FROM NEW.currency_code
           AND OLD.payment_status IS NOT DISTINCT FROM NEW.payment_status
           AND OLD.tenant_id IS NOT DISTINCT FROM NEW.tenant_id THEN
            RETURN NULL;
        END IF;

        FOR v_row IN
            SELECT a.tenant_id, a.invoice_id
              FROM public.saas_payment_allocations AS a
             WHERE a.payment_id = NEW.id
        LOOP
            PERFORM public.assert_saas_payment_allocation_integrity(
                v_row.tenant_id, NEW.id, v_row.invoice_id
            );
        END LOOP;

        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.id
        );

    ELSIF TG_TABLE_NAME = 'saas_invoices' THEN
        IF TG_OP = 'UPDATE' THEN
            IF OLD.total_amount IS NOT DISTINCT FROM NEW.total_amount
               AND OLD.currency_code IS NOT DISTINCT FROM NEW.currency_code
               AND OLD.tenant_id IS NOT DISTINCT FROM NEW.tenant_id
               AND OLD.subtotal_amount IS NOT DISTINCT FROM NEW.subtotal_amount
               AND OLD.tax_amount IS NOT DISTINCT FROM NEW.tax_amount THEN
                RETURN NULL;
            END IF;
        END IF;

        FOR v_row IN
            SELECT a.tenant_id, a.payment_id
              FROM public.saas_payment_allocations AS a
             WHERE a.invoice_id = NEW.id
        LOOP
            PERFORM public.assert_saas_payment_allocation_integrity(
                v_row.tenant_id, v_row.payment_id, NEW.id
            );
        END LOOP;

        PERFORM public.assert_saas_invoice_line_totals(NEW.tenant_id, NEW.id);
    END IF;

    RETURN NULL;
END;
$$;
