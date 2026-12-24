-- ============================================================================
-- PLATFORM_DB | VALIDACIÓN ESTRUCTURAL DE PROCEDIMIENTOS
-- Ejecutar después de instalar los tres módulos de procedures.
-- La salida missing_procedure debe estar vacía.
-- ============================================================================

WITH expected_routines (routine_name) AS (
    VALUES
        ('sp_register_tenant',
        ('sp_update_tenant_status',
        ('sp_create_tenant_invitation',
        ('sp_revoke_tenant_invitation',
        ('sp_expire_pending_tenant_invitations',
        ('sp_accept_tenant_invitation',
        ('sp_assign_tenant_role',
        ('sp_revoke_tenant_role',
        ('sp_revoke_tenant_membership')
), actual AS (
    SELECT
        p.oid,
        p.proname,
        p.prosecdef,
        p.proconfig,
        pg_catalog.pg_get_function_identity_arguments(p.oid) AS identity_arguments
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.prokind = 'p'
)
SELECT
    e.routine_name,
    CASE WHEN a.oid IS NULL THEN 'MISSING' ELSE 'OK' END AS existence_status,
    CASE WHEN a.oid IS NULL THEN NULL ELSE a.identity_arguments END AS installed_arguments,
    CASE WHEN a.oid IS NULL THEN NULL WHEN a.prosecdef THEN 'DEFINER' ELSE 'INVOKER' END AS security_mode,
    CASE
        WHEN a.oid IS NULL THEN 'NOT_CHECKED'
        WHEN a.proconfig @> ARRAY['search_path=pg_catalog, public'] THEN 'OK'
        ELSE 'CHECK_SEARCH_PATH'
    END AS search_path_status
FROM expected_routines e
LEFT JOIN actual a ON a.proname = e.routine_name
ORDER BY e.routine_name;

-- Debe devolver cero filas.
WITH expected_routines (routine_name) AS (
    VALUES
        ('sp_register_tenant'),
        ('sp_update_tenant_status'),
        ('sp_create_tenant_invitation'),
        ('sp_revoke_tenant_invitation'),
        ('sp_expire_pending_tenant_invitations'),
        ('sp_accept_tenant_invitation'),
        ('sp_assign_tenant_role'),
        ('sp_revoke_tenant_role'),
        ('sp_revoke_tenant_membership')
)
SELECT e.routine_name AS missing_procedure
FROM expected_routines e
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc p
    JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.proname = e.routine_name
      AND p.prokind = 'p'
);

-- Las rutinas no deben quedar ejecutables por PUBLIC.
SELECT
    p.proname AS procedure_name,
    EXISTS (
        SELECT 1
        FROM pg_catalog.aclexplode(
            COALESCE(p.proacl, pg_catalog.acldefault('f', p.proowner))
        ) AS privilege
        WHERE privilege.grantee = 0
          AND privilege.privilege_type = 'EXECUTE'
    ) AS public_can_execute
FROM pg_catalog.pg_proc p
JOIN pg_catalog.pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.prokind = 'p'
  AND p.proname IN (
      'sp_register_tenant',
      'sp_update_tenant_status',
      'sp_create_tenant_invitation',
      'sp_revoke_tenant_invitation',
      'sp_expire_pending_tenant_invitations',
      'sp_accept_tenant_invitation',
      'sp_assign_tenant_role',
      'sp_revoke_tenant_role',
      'sp_revoke_tenant_membership'
  )
ORDER BY p.proname;
