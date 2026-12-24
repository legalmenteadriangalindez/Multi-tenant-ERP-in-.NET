-- ============================================================================
-- PLATFORM_DB | TENANT / IDENTITY / ACCESS PROCEDURES
-- PostgreSQL 15+
-- Dependencia: ejecutar después de 01_platform_db_schema.sql.
-- Seguridad: SECURITY INVOKER. La autorización del actor se valida en Node.js.
-- Todos los objetos se califican con esquema y el search_path queda fijado.
-- ============================================================================

-- MÓDULO: roles y membresías de tenant

BEGIN;

-- 7. Asignar un rol tenant a una membresía activa.
--    La autorización del operador debe validarse en el caso de uso Node.js.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_assign_tenant_role(
    IN p_membership_id         UUID,
    IN p_role_id               UUID,
    IN p_assigned_by_user_id   UUID,
    INOUT p_assignment_id      UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_membership_status VARCHAR(20);
    v_tenant_status VARCHAR(20);
    v_inserted_count INTEGER;
BEGIN
    IF p_membership_id IS NULL OR p_role_id IS NULL OR p_assigned_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Membresía, rol y usuario asignador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT tm.tenant_id, tm.membership_status
    INTO v_tenant_id, v_membership_status
    FROM public.tenant_memberships tm
    WHERE tm.id = p_membership_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    WHERE t.id = v_tenant_id
    FOR UPDATE;

    IF v_membership_status <> 'active' THEN
        RAISE EXCEPTION 'No se puede asignar un rol a una membresía que no está activa.'
            USING ERRCODE = '23514';
    END IF;

    IF v_tenant_status IN ('suspended', 'cancelled', 'deleted') THEN
        RAISE EXCEPTION 'No se pueden asignar roles a un tenant en estado %.', v_tenant_status
            USING ERRCODE = '23514';
    END IF;

    PERFORM 1
    FROM public.roles r
    WHERE r.id = p_role_id
      AND r.scope = 'tenant'
      AND r.status = 'active'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El rol no existe, no es de alcance tenant o está inactivo.'
            USING ERRCODE = '23514';
    END IF;

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_assigned_by_user_id
      AND u.status = 'active'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario asignador no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.tenant_role_assignments (
        membership_id,
        role_id,
        role_scope,
        assigned_by_user_id
    )
    VALUES (
        p_membership_id,
        p_role_id,
        'tenant',
        p_assigned_by_user_id
    )
    ON CONFLICT (membership_id, role_id) DO NOTHING
    RETURNING id INTO p_assignment_id;

    GET DIAGNOSTICS v_inserted_count = ROW_COUNT;

    IF v_inserted_count = 0 THEN
        SELECT tra.id
        INTO p_assignment_id
        FROM public.tenant_role_assignments tra
        WHERE tra.membership_id = p_membership_id
          AND tra.role_id = p_role_id;
    ELSE
        INSERT INTO public.audit_events (
            tenant_id,
            actor_user_id,
            event_code,
            aggregate_type,
            aggregate_id,
            event_payload
        )
        VALUES (
            v_tenant_id,
            p_assigned_by_user_id,
            'tenant.role_assigned',
            'tenant_role_assignment',
            p_assignment_id::TEXT,
            pg_catalog.jsonb_build_object(
                'membership_id', p_membership_id,
                'role_id', p_role_id
            )
        );
    END IF;
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_assign_tenant_role(UUID, UUID, UUID, UUID) IS
'Asigna de forma idempotente un rol activo de alcance tenant a una membresía activa.';


-- ---------------------------------------------------------------------------
-- 8. Revocar un rol. Repetir la operación no produce un segundo efecto.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_revoke_tenant_role(
    IN p_membership_id          UUID,
    IN p_role_id                UUID,
    IN p_revoked_by_user_id     UUID,
    INOUT p_was_revoked         BOOLEAN
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_tenant_status VARCHAR(20);
    v_role_code VARCHAR(80);
    v_assignment_id UUID;
BEGIN
    p_was_revoked := FALSE;

    IF p_membership_id IS NULL OR p_role_id IS NULL OR p_revoked_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Membresía, rol y usuario revocador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT tm.tenant_id
    INTO v_tenant_id
    FROM public.tenant_memberships tm
    WHERE tm.id = p_membership_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    WHERE t.id = v_tenant_id
    FOR UPDATE;

    SELECT r.role_code
    INTO v_role_code
    FROM public.roles r
    WHERE r.id = p_role_id
      AND r.scope = 'tenant';

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_revoked_by_user_id
      AND u.status = 'active'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    IF v_role_code = 'tenant_owner'
       AND v_tenant_status <> 'deleted'
       AND EXISTS (
            SELECT 1
            FROM public.tenant_role_assignments current_assignment
            WHERE current_assignment.membership_id = p_membership_id
              AND current_assignment.role_id = p_role_id
       )
       AND NOT EXISTS (
            SELECT 1
            FROM public.tenant_role_assignments other_assignment
            JOIN public.roles other_role
              ON other_role.id = other_assignment.role_id
             AND other_role.scope = 'tenant'
             AND other_role.role_code = 'tenant_owner'
            JOIN public.tenant_memberships other_membership
              ON other_membership.id = other_assignment.membership_id
            WHERE other_membership.tenant_id = v_tenant_id
              AND other_membership.membership_status = 'active'
              AND other_membership.id <> p_membership_id
       ) THEN
        RAISE EXCEPTION 'No se puede revocar el último propietario activo del tenant.'
            USING ERRCODE = '23514';
    END IF;

    DELETE FROM public.tenant_role_assignments tra
    WHERE tra.membership_id = p_membership_id
      AND tra.role_id = p_role_id
    RETURNING tra.id INTO v_assignment_id;

    IF NOT FOUND THEN
        RETURN;
    END IF;

    p_was_revoked := TRUE;

    INSERT INTO public.audit_events (
        tenant_id,
        actor_user_id,
        event_code,
        aggregate_type,
        aggregate_id,
        event_payload
    )
    VALUES (
        v_tenant_id,
        p_revoked_by_user_id,
        'tenant.role_revoked',
        'tenant_role_assignment',
        v_assignment_id::TEXT,
        pg_catalog.jsonb_build_object(
            'membership_id', p_membership_id,
            'role_id', p_role_id
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_revoke_tenant_role(UUID, UUID, UUID, BOOLEAN) IS
'Revoca un rol asignado a una membresía y registra auditoría; devuelve si eliminó una asignación.';


-- ---------------------------------------------------------------------------
-- 9. Revocar una membresía y retirar sus roles de tenant.
--    No revoca las sesiones globales del usuario: podría pertenecer a otros
--    tenants. Node.js debe comprobar la membresía en cada contexto tenant.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_revoke_tenant_membership(
    IN p_membership_id          UUID,
    IN p_revoked_by_user_id     UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_user_id UUID;
    v_membership_status VARCHAR(20);
    v_tenant_status VARCHAR(20);
    v_deleted_roles BIGINT := 0;
    v_revoked_roles JSONB := '[]'::JSONB;
BEGIN
    IF p_membership_id IS NULL OR p_revoked_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Membresía y usuario revocador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT tm.tenant_id, tm.user_id, tm.membership_status
    INTO v_tenant_id, v_user_id, v_membership_status
    FROM public.tenant_memberships tm
    WHERE tm.id = p_membership_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    WHERE t.id = v_tenant_id
    FOR UPDATE;

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_revoked_by_user_id
      AND u.status = 'active'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    IF v_membership_status = 'active'
       AND v_tenant_status <> 'deleted'
       AND EXISTS (
            SELECT 1
            FROM public.tenant_role_assignments current_assignment
            JOIN public.roles current_role
              ON current_role.id = current_assignment.role_id
             AND current_role.scope = 'tenant'
             AND current_role.role_code = 'tenant_owner'
            WHERE current_assignment.membership_id = p_membership_id
       )
       AND NOT EXISTS (
            SELECT 1
            FROM public.tenant_role_assignments other_assignment
            JOIN public.roles other_role
              ON other_role.id = other_assignment.role_id
             AND other_role.scope = 'tenant'
             AND other_role.role_code = 'tenant_owner'
            JOIN public.tenant_memberships other_membership
              ON other_membership.id = other_assignment.membership_id
            WHERE other_membership.tenant_id = v_tenant_id
              AND other_membership.membership_status = 'active'
              AND other_membership.id <> p_membership_id
       ) THEN
        RAISE EXCEPTION 'No se puede revocar la membresía del último propietario activo del tenant.'
            USING ERRCODE = '23514';
    END IF;

    WITH deleted_roles AS (
        DELETE FROM public.tenant_role_assignments tra
        WHERE tra.membership_id = p_membership_id
        RETURNING tra.role_id, tra.role_scope
    )
    SELECT
        count(*),
        COALESCE(
            pg_catalog.jsonb_agg(
                pg_catalog.jsonb_build_object(
                    'role_id', role_id,
                    'role_scope', role_scope
                ) ORDER BY role_id
            ),
            '[]'::JSONB
        )
    INTO v_deleted_roles, v_revoked_roles
    FROM deleted_roles;

    IF v_membership_status = 'revoked' AND v_deleted_roles = 0 THEN
        RETURN;
    END IF;

    UPDATE public.tenant_memberships
    SET membership_status = 'revoked',
        suspended_at = NULL,
        updated_at = pg_catalog.clock_timestamp()
    WHERE id = p_membership_id;

    INSERT INTO public.audit_events (
        tenant_id,
        actor_user_id,
        event_code,
        aggregate_type,
        aggregate_id,
        event_payload
    )
    VALUES (
        v_tenant_id,
        p_revoked_by_user_id,
        'tenant.membership_revoked',
        'tenant_membership',
        p_membership_id::TEXT,
        pg_catalog.jsonb_build_object(
            'user_id', v_user_id,
            'roles_revoked_count', v_deleted_roles,
            'revoked_roles', v_revoked_roles
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_revoke_tenant_membership(UUID, UUID) IS
'Revoca una membresía, elimina sus asignaciones de roles tenant y registra auditoría en la misma transacción.';

-- ---------------------------------------------------------------------------

COMMIT;
