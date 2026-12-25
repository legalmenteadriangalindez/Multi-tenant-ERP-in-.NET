-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: comments. PostgreSQL 15+.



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
