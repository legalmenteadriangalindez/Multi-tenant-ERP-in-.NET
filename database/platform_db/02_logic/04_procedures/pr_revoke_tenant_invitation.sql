CREATE OR REPLACE PROCEDURE public.pr_revoke_tenant_invitation(
    IN p_invitation_id           UUID,
    IN p_revoked_by_user_id      UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_revoked_by_user_id);
    PERFORM authn.fn_assert_permission('pr_revoke_tenant_invitation');
    IF p_invitation_id IS NULL OR p_revoked_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Invitación y usuario revocador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT i.tenant_id, i.invitation_status
    INTO v_tenant_id, v_status
    FROM public.tenant_invitations i
    WHERE i.id = p_invitation_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La invitación % no existe.', p_invitation_id
            USING ERRCODE = 'P0002';
    END IF;

    PERFORM 1
    FROM public.tenant_memberships tm
    JOIN public.users u ON u.id = tm.user_id
    WHERE tm.tenant_id = v_tenant_id
      AND tm.user_id = p_revoked_by_user_id
      AND tm.membership_status = 'active'
      AND u.status = 'active';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no tiene una membresía activa en el tenant.'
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
        JOIN public.role_permissions AS role_permission
          ON role_permission.role_id = actor_role.id
         AND role_permission.role_scope = actor_role.scope
        JOIN public.permissions AS permission
          ON permission.id = role_permission.permission_id
         AND permission.scope = role_permission.permission_scope
        WHERE actor_membership.tenant_id = v_tenant_id
          AND actor_membership.user_id = p_revoked_by_user_id
          AND actor_membership.membership_status = 'active'
          AND actor_role.status = 'active'
          AND permission.scope = 'tenant'
          AND permission.permission_code = 'tenant.members.invite'
    ) THEN
        RAISE EXCEPTION 'El usuario no tiene permiso tenant.members.invite en este tenant.'
            USING ERRCODE = '42501';
    END IF;

    IF v_status = 'revoked' THEN
        RETURN;
    END IF;

    IF v_status <> 'pending' THEN
        RAISE EXCEPTION 'Solo pueden revocarse invitaciones pendientes (estado: %).', v_status
            USING ERRCODE = '23514';
    END IF;

    UPDATE public.tenant_invitations
    SET invitation_status = 'revoked'
    WHERE id = p_invitation_id;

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
        'tenant.invitation.revoked',
        'tenant_invitation',
        p_invitation_id::TEXT,
        '{}'::JSONB
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.pr_revoke_tenant_invitation(UUID, UUID) IS
'Revoca una invitación pendiente y registra auditoría.';


-- ---------------------------------------------------------------------------
-- 5. Expirar invitaciones vencidas en lotes. Diseñado para el worker Node.js.
-- ---------------------------------------------------------------------------
