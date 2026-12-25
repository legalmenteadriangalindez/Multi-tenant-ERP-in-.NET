CREATE OR REPLACE PROCEDURE public.pr_create_tenant_invitation(
    IN p_tenant_id              UUID,
    IN p_invited_email          VARCHAR(320),
    IN p_invitation_token_hash  BYTEA,
    IN p_invited_by_user_id     UUID,
    IN p_expires_at             TIMESTAMPTZ,
    INOUT p_invitation_id       UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_email VARCHAR(320);
    v_tenant_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_invited_by_user_id);
    PERFORM authn.fn_assert_permission('pr_create_tenant_invitation');
    v_email := lower(btrim(p_invited_email));

    IF p_tenant_id IS NULL OR p_invited_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Tenant y usuario invitador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    IF v_email IS NULL OR v_email = '' OR position('@' IN v_email) < 2 THEN
        RAISE EXCEPTION 'Debe proporcionarse un correo electrónico válido.'
            USING ERRCODE = '22023';
    END IF;

    IF p_invitation_token_hash IS NULL
       OR pg_catalog.octet_length(p_invitation_token_hash) < 32 THEN
        RAISE EXCEPTION 'El hash del token debe tener al menos 32 bytes.'
            USING ERRCODE = '22023';
    END IF;

    IF p_expires_at IS NULL OR p_expires_at <= pg_catalog.clock_timestamp() THEN
        RAISE EXCEPTION 'La fecha de expiración debe ser futura.'
            USING ERRCODE = '22023';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    JOIN public.tenant_memberships tm ON tm.tenant_id = t.id
    JOIN public.users u ON u.id = tm.user_id
    WHERE t.id = p_tenant_id
      AND tm.user_id = p_invited_by_user_id
      AND tm.membership_status = 'active'
      AND u.status = 'active'
    FOR SHARE OF t, tm;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El invitador no tiene una membresía activa en el tenant.'
            USING ERRCODE = '23514';
    END IF;

    IF v_tenant_status IN ('suspended', 'cancelled', 'deleted') THEN
        RAISE EXCEPTION 'El tenant no permite crear invitaciones en estado %.', v_tenant_status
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
        WHERE actor_membership.tenant_id = p_tenant_id
          AND actor_membership.user_id = p_invited_by_user_id
          AND actor_membership.membership_status = 'active'
          AND actor_role.status = 'active'
          AND permission.scope = 'tenant'
          AND permission.permission_code = 'tenant.members.invite'
    ) THEN
        RAISE EXCEPTION 'El usuario no tiene permiso tenant.members.invite en este tenant.'
            USING ERRCODE = '42501';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.user_email_addresses e
        JOIN public.tenant_memberships tm ON tm.user_id = e.user_id
        WHERE tm.tenant_id = p_tenant_id
          AND tm.membership_status = 'active'
          AND e.email_normalized = v_email
    ) THEN
        RAISE EXCEPTION 'El correo ya pertenece a un miembro activo de este tenant.'
            USING ERRCODE = '23505';
    END IF;

    INSERT INTO public.tenant_invitations (
        tenant_id,
        invited_email,
        invitation_token_hash,
        invitation_status,
        invited_by_user_id,
        expires_at
    )
    VALUES (
        p_tenant_id,
        v_email,
        p_invitation_token_hash,
        'pending',
        p_invited_by_user_id,
        p_expires_at
    )
    RETURNING id INTO p_invitation_id;

    INSERT INTO public.audit_events (
        tenant_id,
        actor_user_id,
        event_code,
        aggregate_type,
        aggregate_id,
        event_payload
    )
    VALUES (
        p_tenant_id,
        p_invited_by_user_id,
        'tenant.invitation.created',
        'tenant_invitation',
        p_invitation_id::TEXT,
        pg_catalog.jsonb_build_object(
            'invited_email', v_email,
            'expires_at', p_expires_at
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.pr_create_tenant_invitation(UUID, VARCHAR, BYTEA, UUID, TIMESTAMPTZ, UUID) IS
'Crea una invitación pendiente con hash de token; el envío del correo se realiza desde Node.js.';


-- ---------------------------------------------------------------------------
-- 4. Revocar una invitación pendiente.
-- ---------------------------------------------------------------------------
