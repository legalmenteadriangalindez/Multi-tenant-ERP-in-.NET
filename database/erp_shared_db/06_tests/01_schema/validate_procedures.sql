-- ============================================================================
-- Validación estructural y de permisos de procedimientos ERP_SHARED_DB.
-- Ejecutar conectado a erp_shared_db después de instalar los procedimientos
-- y aplicar 04_grant_procedure_execution.sql.
-- ============================================================================

WITH expected(procedure_name) AS (
    VALUES
        ('sp_create_company'),
        ('sp_create_branch'),
        ('sp_create_cost_center'),
        ('sp_create_fiscal_period'),
        ('sp_assign_company_membership'),
        ('sp_assign_branch_to_membership'),
        ('sp_create_unit_of_measure'),
        ('sp_create_unit_conversion'),
        ('sp_create_category'),
        ('sp_create_brand'),
        ('sp_create_product'),
        ('sp_create_product_variant'),
        ('sp_assign_product_category'),
        ('sp_assign_product_barcode'),
        ('sp_create_business_partner'),
        ('sp_assign_partner_role'),
        ('sp_create_customer_profile'),
        ('sp_create_supplier_profile')
), actual AS (
    SELECT p.proname, p.prosecdef, p.proconfig, p.oid, p.proacl, p.proowner
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.prokind = 'p'
)
SELECT
    e.procedure_name,
    CASE WHEN a.proname IS NULL THEN 'MISSING' ELSE 'OK' END AS exists_status,
    CASE
        WHEN a.proname IS NULL THEN 'NOT_CHECKED'
        WHEN a.prosecdef THEN 'FAIL_SECURITY_DEFINER'
        ELSE 'OK'
    END AS security_mode,
    CASE
        WHEN a.proname IS NULL THEN 'NOT_CHECKED'
        WHEN NOT COALESCE(a.proconfig::TEXT LIKE '%search_path=pg_catalog, public%', FALSE)
            THEN 'FAIL_SEARCH_PATH'
        ELSE 'OK'
    END AS search_path_status,
    CASE
        WHEN a.proname IS NULL THEN 'NOT_CHECKED'
        WHEN NOT pg_catalog.has_function_privilege('erp_runtime', a.oid, 'EXECUTE')
            THEN 'FAIL_RUNTIME_EXECUTE'
        ELSE 'OK'
    END AS runtime_permission_status,
    CASE
        WHEN a.proname IS NULL THEN 'NOT_CHECKED'
        WHEN EXISTS (
            SELECT 1
            FROM pg_catalog.aclexplode(
                COALESCE(a.proacl, pg_catalog.acldefault('f', a.proowner))
            ) AS acl
            WHERE acl.grantee = 0
              AND acl.privilege_type = 'EXECUTE'
        ) THEN 'FAIL_PUBLIC_EXECUTE'
        ELSE 'OK'
    END AS public_permission_status
FROM expected AS e
LEFT JOIN actual AS a ON a.proname = e.procedure_name
ORDER BY e.procedure_name;

-- Debe devolver cero filas: procedimientos esperados que faltan.
WITH expected(procedure_name) AS (
    VALUES
        ('sp_create_company'), ('sp_create_branch'), ('sp_create_cost_center'),
        ('sp_create_fiscal_period'), ('sp_assign_company_membership'),
        ('sp_assign_branch_to_membership'), ('sp_create_unit_of_measure'),
        ('sp_create_unit_conversion'), ('sp_create_category'), ('sp_create_brand'),
        ('sp_create_product'), ('sp_create_product_variant'),
        ('sp_assign_product_category'), ('sp_assign_product_barcode'),
        ('sp_create_business_partner'), ('sp_assign_partner_role'),
        ('sp_create_customer_profile'), ('sp_create_supplier_profile')
)
SELECT e.procedure_name AS missing_procedure
FROM expected AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.prokind = 'p'
      AND p.proname = e.procedure_name
);

-- Verifica las restricciones auxiliares del módulo.
SELECT
    c.conname AS constraint_name,
    CASE WHEN c.oid IS NULL THEN 'MISSING' ELSE 'OK' END AS validation_status
FROM (VALUES
    ('branch_assignments'::TEXT, 'ex_branch_assignments_validity'::TEXT),
    ('unit_conversions'::TEXT, 'ex_unit_conversions_validity'::TEXT),
    ('partner_roles'::TEXT, 'ex_partner_roles_validity'::TEXT)
) AS expected(table_name, constraint_name)
LEFT JOIN pg_catalog.pg_constraint AS c
  ON c.conrelid = format('public.%I', expected.table_name)::REGCLASS
 AND c.conname = expected.constraint_name
ORDER BY expected.table_name;
