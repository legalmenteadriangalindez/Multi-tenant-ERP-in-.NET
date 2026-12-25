-- ============================================================================
-- PLATFORM_DB | SEED DEL ROL SISTÉMICO TENANT_OWNER
-- Ejecutar después de 01_platform_db_schema.sql y antes de los procedimientos.
-- Este archivo crea el rol. La matriz inicial de permisos se carga en
-- 002_tenant_owner_permissions.sql y debe validarse contra la política RBAC de la capa de aplicación.
-- ============================================================================

BEGIN;

INSERT INTO public.roles (
    scope,
    role_code,
    name,
    description,
    is_system,
    status
)
VALUES (
    'tenant',
    'tenant_owner',
    'Propietario del tenant',
    'Rol sistémico del propietario inicial de una organización.',
    TRUE,
    'active'
)
ON CONFLICT (scope, role_code)
DO UPDATE SET
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    is_system = TRUE,
    status = 'active',
    updated_at = pg_catalog.clock_timestamp();

DO $seed_validation$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.roles
        WHERE scope = 'tenant'
          AND role_code = 'tenant_owner'
          AND is_system = TRUE
          AND status = 'active'
    ) THEN
        RAISE EXCEPTION 'No fue posible garantizar el rol tenant_owner activo.';
    END IF;
END;
$seed_validation$;

COMMIT;

SELECT id, scope, role_code, name, status
FROM public.roles
WHERE scope = 'tenant'
  AND role_code = 'tenant_owner';

