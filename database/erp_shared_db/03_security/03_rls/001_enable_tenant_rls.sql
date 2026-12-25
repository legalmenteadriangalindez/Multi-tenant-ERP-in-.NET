-- ============================================================================
-- ERP_SHARED_DB | Aislamiento multi-tenant con Row-Level Security
-- PostgreSQL 15+
-- Ejecutar después de 03_business_integrity.sql.
-- ============================================================================

BEGIN;
SET search_path = pg_catalog, public, pg_temp;

CREATE OR REPLACE FUNCTION public.current_tenant_id()
RETURNS UUID
LANGUAGE SQL
STABLE
PARALLEL SAFE
SET search_path = pg_catalog, public, pg_temp
AS $function$
    SELECT NULLIF(pg_catalog.current_setting('app.tenant_id', true), '')::UUID;
$function$;

COMMENT ON FUNCTION public.current_tenant_id() IS
    'Obtiene el tenant de la transacción desde app.tenant_id. Debe establecerlo exclusivamente el backend autenticado.';

DO $rls$
DECLARE
    table_record RECORD;
BEGIN
    FOR table_record IN
        SELECT c.relname AS table_name
          FROM pg_catalog.pg_class AS c
          JOIN pg_catalog.pg_namespace AS n ON n.oid = c.relnamespace
          JOIN information_schema.columns AS col
            ON col.table_schema = n.nspname
           AND col.table_name = c.relname
           AND col.column_name = 'tenant_id'
         WHERE n.nspname = 'public'
           AND c.relkind = 'r'
         ORDER BY c.relname
    LOOP
        EXECUTE format(
            'ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',
            table_record.table_name
        );

        EXECUTE format(
            'ALTER TABLE public.%I FORCE ROW LEVEL SECURITY',
            table_record.table_name
        );

        EXECUTE format(
            'DROP POLICY IF EXISTS tenant_isolation ON public.%I',
            table_record.table_name
        );

        EXECUTE format(
            'CREATE POLICY tenant_isolation ON public.%I USING (tenant_id = public.current_tenant_id()) WITH CHECK (tenant_id = public.current_tenant_id())',
            table_record.table_name
        );
    END LOOP;
END;
$rls$;

COMMIT;

-- CONTEXTO DE EJECUCIÓN (dentro de cada transacción de negocio):
-- BEGIN;
-- SELECT pg_catalog.set_config('app.tenant_id', :tenant_uuid::text, true);
-- ... consultas DML de un solo tenant ...
-- COMMIT;
--
-- En pools de conexiones, usar siempre SET LOCAL / set_config(..., true).
-- No usar SET de sesión persistente, pues puede filtrar contexto entre requests.
