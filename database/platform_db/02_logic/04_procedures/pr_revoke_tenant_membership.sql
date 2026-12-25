CREATE OR REPLACE PROCEDURE public.pr_revoke_tenant_membership(
    IN p_membership_id          UUID,
    IN p_revoked_by_user_id     UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_user_id UUID;
    v_membership_status VARCHAR(20);
    v_deleted_roles INTEGER := 0;
    v_is_owner BOOLEAN := FALSE;
    v_active_owner_count BIGINT := 0;
BEGIN
    PERFORM authn.fn_assert_actor(p_revoked_by_user_id);
    PERFORM authn.fn_assert_permission('pr_revoke_tenant_membership');
    IF p_membership_id IS NULL OR p_revoked_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Membresía y usuario revocador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT tm.tenant_id
      INTO v_tenant_id
      FROM public.tenant_memberships AS tm
     WHERE tm.id = p_membership_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    -- Mantener el mismo orden de bloqueo que las operaciones de asignación/revocación.
    PERFORM 1
      FROM public.tenants AS t
     WHERE t.id = v_tenant_id
     FOR UPDATE;

    SELECT tm.user_id, tm.membership_status
      INTO v_user_id, v_membership_status
      FROM public.tenant_memberships AS tm
     WHERE tm.id = p_membership_id
       AND tm.tenant_id = v_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % dejó de existir.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    PERFORM 1
      FROM public.users AS u
     WHERE u.id = p_revoked_by_user_id
       AND u.status = 'active';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.tenant_memberships AS actor_membership
        JOIN public.tenant_role_assignments AS actor_assignment
          ON actor_assignment.membership_id = actor_membership.id
        JOIN public.roles AS actor_role
          ON actor_role.id = actor_assignment.role_id
         AND actor_role.scope = actor_assignment.role_scope
        JOIN public.role_permissions AS rp
          ON rp.role_id = actor_role.id
         AND rp.role_scope = actor_role.scope
        JOIN public.permissions AS permission
          ON permission.id = rp.permission_id
         AND permission.scope = rp.permission_scope
        WHERE actor_membership.tenant_id = v_tenant_id
          AND actor_membership.user_id = p_revoked_by_user_id
          AND actor_membership.membership_status = 'active'
          AND actor_role.status = 'active'
          AND permission.scope = 'tenant'
          AND permission.permission_code = 'tenant.members.manage'
    ) THEN
        RAISE EXCEPTION 'El usuario no tiene permiso tenant.members.manage en este tenant.'
            USING ERRCODE = '42501';
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM public.tenant_role_assignments AS tra
        JOIN public.roles AS r
          ON r.id = tra.role_id
         AND r.scope = tra.role_scope
        WHERE tra.membership_id = p_membership_id
          AND r.scope = 'tenant'
          AND r.role_code = 'tenant_owner'
          AND r.status = 'active'
    ) INTO v_is_owner;

    IF v_is_owner AND v_membership_status = 'active' THEN
        SELECT COUNT(*)
          INTO v_active_owner_count
          FROM public.tenant_role_assignments AS tra
          JOIN public.tenant_memberships AS tm
            ON tm.id = tra.membership_id
          JOIN public.roles AS r
            ON r.id = tra.role_id
           AND r.scope = tra.role_scope
         WHERE tm.tenant_id = v_tenant_id
           AND tm.membership_status = 'active'
           AND r.scope = 'tenant'
           AND r.role_code = 'tenant_owner'
           AND r.status = 'active';

        IF v_active_owner_count <= 1 THEN
            RAISE EXCEPTION 'No se puede revocar la última membresía de propietario activo del tenant %.', v_tenant_id
                USING ERRCODE = '23514';
        END IF;
    END IF;

    DELETE FROM public.tenant_role_assignments AS tra
     WHERE tra.membership_id = p_membership_id;

    GET DIAGNOSTICS v_deleted_roles = ROW_COUNT;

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
            'roles_revoked', v_deleted_roles
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.pr_revoke_tenant_membership(UUID, UUID) IS
'Revoca una membresía, impide retirar al último propietario activo, elimina sus asignaciones de roles y registra auditoría en la misma transacción.';
