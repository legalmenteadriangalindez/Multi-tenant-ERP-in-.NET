-- ============================================================================
-- ERP_SHARED_DB | Soporte para procedimientos de negocio
-- PostgreSQL 15+
-- Requiere: esquema, relaciones, integridad y RLS instalados.
-- ============================================================================

BEGIN;
SET LOCAL search_path = pg_catalog, public;

CREATE OR REPLACE FUNCTION public.assert_tenant_context(
    p_tenant_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_context TEXT;
    v_context_tenant UUID;
BEGIN
    IF p_tenant_id IS NULL THEN
        RAISE EXCEPTION 'tenant_id es obligatorio'
            USING ERRCODE = '22004';
    END IF;

    v_context := NULLIF(current_setting('app.tenant_id', TRUE), '');

    IF v_context IS NULL THEN
        RAISE EXCEPTION 'No existe contexto de tenant en la transacción'
            USING ERRCODE = '42501';
    END IF;

    BEGIN
        v_context_tenant := v_context::UUID;
    EXCEPTION
        WHEN invalid_text_representation THEN
            RAISE EXCEPTION 'El contexto app.tenant_id no contiene un UUID válido'
                USING ERRCODE = '42501';
    END;

    IF v_context_tenant IS DISTINCT FROM p_tenant_id THEN
        RAISE EXCEPTION 'El tenant solicitado no coincide con el tenant autenticado'
            USING ERRCODE = '42501';
    END IF;
END;
$function$;

REVOKE ALL ON FUNCTION public.assert_tenant_context(UUID) FROM PUBLIC;

-- Una membresía no puede tener asignaciones repetidas/solapadas para la
-- misma sucursal. Los intervalos se interpretan como [inicio, fin).
DO $constraints$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.branch_assignments'::regclass
          AND conname = 'ex_branch_assignments_validity'
    ) THEN
        ALTER TABLE public.branch_assignments
            ADD CONSTRAINT ex_branch_assignments_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                company_membership_id WITH =,
                branch_id WITH =,
                (tstzrange(valid_from, valid_until, '[)')) WITH &&
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.unit_conversions'::regclass
          AND conname = 'ex_unit_conversions_validity'
    ) THEN
        ALTER TABLE public.unit_conversions
            ADD CONSTRAINT ex_unit_conversions_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                from_unit_id WITH =,
                to_unit_id WITH =,
                (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
            );
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conrelid = 'public.partner_roles'::regclass
          AND conname = 'ex_partner_roles_validity'
    ) THEN
        ALTER TABLE public.partner_roles
            ADD CONSTRAINT ex_partner_roles_validity
            EXCLUDE USING gist (
                tenant_id WITH =,
                business_partner_id WITH =,
                (upper(btrim(role_code))) WITH =,
                (COALESCE(valid_during, daterange(NULL, NULL, '[)'))) WITH &&
            );
    END IF;
END;
$constraints$;

-- La jerarquía de categorías debe conservar el mismo tipo en todos sus niveles.
CREATE OR REPLACE FUNCTION public.validate_category_parent_type()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $function$
DECLARE
    v_parent_type VARCHAR(30);
BEGIN
    IF NEW.parent_category_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT category_type
      INTO v_parent_type
      FROM public.categories
     WHERE tenant_id = NEW.tenant_id
       AND id = NEW.parent_category_id
     FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La categoría padre no existe en el tenant indicado'
            USING ERRCODE = '23503';
    END IF;

    IF upper(btrim(v_parent_type)) <> upper(btrim(NEW.category_type)) THEN
        RAISE EXCEPTION 'La categoría padre debe tener el mismo category_type'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS trg_categories_parent_type
    ON public.categories;

CREATE TRIGGER trg_categories_parent_type
BEFORE INSERT OR UPDATE OF tenant_id, parent_category_id, category_type
ON public.categories
FOR EACH ROW
EXECUTE FUNCTION public.validate_category_parent_type();

REVOKE ALL ON FUNCTION public.validate_category_parent_type() FROM PUBLIC;

COMMIT;
