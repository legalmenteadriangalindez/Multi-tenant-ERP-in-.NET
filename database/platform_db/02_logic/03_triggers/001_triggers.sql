-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: triggers. PostgreSQL 15+.



CREATE TRIGGER trg_data_store_assignment_rules
BEFORE INSERT OR UPDATE OF data_store_id, tenant_id, assignment_status
ON public.tenant_database_assignments
FOR EACH ROW
EXECUTE FUNCTION public.enforce_data_store_assignment_rules();



CREATE TRIGGER trg_prevent_invalid_dedicated_store_conversion
BEFORE UPDATE OF store_kind
ON public.data_stores
FOR EACH ROW
EXECUTE FUNCTION public.prevent_invalid_dedicated_store_conversion();



CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_allocation_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.saas_payment_allocations
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_payment_allocation_rows();



CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_refund_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.payment_refunds
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_payment_refund_rows();



CREATE CONSTRAINT TRIGGER trg_validate_saas_invoice_line_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.saas_invoice_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_invoice_line_rows();



CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_updates
AFTER UPDATE
ON public.saas_payments
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_financial_parent_updates();



CREATE CONSTRAINT TRIGGER trg_validate_saas_invoice_updates
AFTER INSERT OR UPDATE
ON public.saas_invoices
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_financial_parent_updates();



-- Automatiza updated_at en todas las tablas que contienen esa columna.
DO $$
DECLARE
    table_record RECORD;
BEGIN
    FOR table_record IN
        SELECT table_name
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND column_name = 'updated_at'
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.set_updated_at()',
            'trg_' || table_record.table_name || '_updated_at',
            table_record.table_name
        );
    END LOOP;
END;
$$;
