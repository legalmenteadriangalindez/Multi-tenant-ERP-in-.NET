CREATE OR REPLACE PROCEDURE public.pr_accept_tenant_invitation(
    IN p_invitation_id          UUID,
    IN p_invitation_token_hash  BYTEA,
    IN p_user_id                UUID,
    INOUT p_membership_id       UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_invited_email VARCHAR(320);
    v_invitation_status VARCHAR(20);
    v_expires_at TIMESTAMPTZ;
    v_tenant_status VARCHAR(20);
BEGIN
    PERFORM authn.fn_assert_actor(p_user_id);
    PERFORM authn.fn_assert_permission('pr_accept_tenant_invitation');
    IF p_invitation_id IS NULL OR p_invitation_token_hash IS NULL OR p_user_id IS NULL THEN
        RAISE EXCEPTION 'Invitación, hash de token y usuario son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT
        i.tenant_id,
        i.invited_email_normalized,
        i.invitation_status,
        i.expires_at
    INTO
        v_tenant_id,
        v_invited_email,
        v_invitation_status,
        v_expires_at
    FROM public.tenant_invitations i
    WHERE i.id = p_invitation_id
      AND i.invitation_token_hash = p_invitation_token_hash
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La invitación no existe o el token no es válido.'
            USING ERRCODE = 'P0002';
    END IF;

    PERFORM 1
    FROM public.user_email_addresses e
    JOIN public.users u ON u.id = e.user_id
    WHERE e.user_id = p_user_id
      AND e.email_normalized = v_invited_email
      AND e.verified_at IS NOT NULL
      AND u.status = 'active';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario no tiene verificado el correo al que se envió la invitación.'
            USING ERRCODE = '23514';
    END IF;

    IF v_invitation_status = 'accepted' THEN
        SELECT tm.id
        INTO p_membership_id
        FROM public.tenant_memberships tm
        WHERE tm.tenant_id = v_tenant_id
          AND tm.user_id = p_user_id
          AND tm.membership_status = 'active';

        IF FOUND THEN
            RETURN;
        END IF;

        RAISE EXCEPTION 'La invitación ya fue aceptada y la membresía ya no está activa.'
            USING ERRCODE = '23514';
    END IF;

    IF v_invitation_status <> 'pending' THEN
        RAISE EXCEPTION 'La invitación no está pendiente (estado: %).', v_invitation_status
            USING ERRCODE = '23514';
    END IF;

    IF v_expires_at <= pg_catalog.clock_timestamp() THEN
        -- No se modifica el estado aquí: lanzar una excepción revierte toda la
        -- transacción. Un proceso de expiración independiente actualiza el
        -- estado y registra el evento sin provocar rollback.
        RAISE EXCEPTION 'La invitación ha expirado.'
            USING ERRCODE = '23514';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    WHERE t.id = v_tenant_id
    FOR SHARE;

    IF NOT FOUND OR v_tenant_status IN ('suspended', 'cancelled', 'deleted') THEN
        RAISE EXCEPTION 'El tenant no permite aceptar invitaciones en su estado actual.'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.tenant_memberships AS existing (
        tenant_id,
        user_id,
        membership_status,
        joined_at
    )
    VALUES (
        v_tenant_id,
        p_user_id,
        'active',
        pg_catalog.clock_timestamp()
    )
    ON CONFLICT (tenant_id, user_id)
    DO UPDATE SET
        membership_status = 'active',
        joined_at = COALESCE(existing.joined_at, EXCLUDED.joined_at),
        suspended_at = NULL,
        updated_at = pg_catalog.clock_timestamp()
    RETURNING id INTO p_membership_id;

    UPDATE public.tenant_invitations
    SET invitation_status = 'accepted',
        accepted_at = pg_catalog.clock_timestamp()
    WHERE id = p_invitation_id
      AND invitation_status = 'pending';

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
        p_user_id,
        'tenant.invitation.accepted',
        'tenant_membership',
        p_membership_id::TEXT,
        pg_catalog.jsonb_build_object('invitation_id', p_invitation_id)
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.pr_accept_tenant_invitation(UUID, BYTEA, UUID, UUID) IS
'Acepta una invitación con token hasheado y correo verificado; crea/reactiva la membresía y registra auditoría.';


-- ---------------------------------------------------------------------------
-- 7. Asignar un rol tenant a una membresía activa.
--    La autorización del operador debe validarse en el caso de uso Node.js.
-- ---------------------------------------------------------------------------
