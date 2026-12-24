-- ============================================================================
-- PLATFORM_DB | TENANT / IDENTITY / ACCESS PROCEDURES
-- PostgreSQL 15+
-- Dependencia: ejecutar después de 01_platform_db_schema.sql.
-- Seguridad: SECURITY INVOKER. La autorización del actor se valida en Node.js.
-- Todos los objetos se califican con esquema y el search_path queda fijado.
-- ============================================================================

-- MÓDULO: invitaciones de tenant

BEGIN;

-- 3. Crear invitación. Node.js genera el token aleatorio y envía el correo;
--    PostgreSQL recibe únicamente su hash.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_create_tenant_invitation(
    IN p_tenant_id              UUID,
    IN p_invited_email          VARCHAR(320),
    IN p_invitation_token_hash  BYTEA,
    IN p_invited_by_user_id     UUID,
    IN p_expires_at             TIMESTAMPTZ,
    INOUT p_invitation_id       UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_email VARCHAR(320);
    v_tenant_status VARCHAR(20);
BEGIN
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

    PERFORM 1
    FROM public.tenant_memberships tm
    JOIN public.users u ON u.id = tm.user_id
    WHERE tm.tenant_id = p_tenant_id
      AND tm.user_id = p_invited_by_user_id
      AND tm.membership_status = 'active'
      AND u.status = 'active'
    FOR SHARE OF tm, u;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El invitador no tiene una membresía activa en el tenant.'
            USING ERRCODE = '23514';
    END IF;

    SELECT t.status
    INTO v_tenant_status
    FROM public.tenants t
    WHERE t.id = p_tenant_id
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El tenant no existe.'
            USING ERRCODE = 'P0002';
    END IF;

    IF v_tenant_status IN ('suspended', 'cancelled', 'deleted') THEN
        RAISE EXCEPTION 'El tenant no permite crear invitaciones en estado %.', v_tenant_status
            USING ERRCODE = '23514';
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

COMMENT ON PROCEDURE public.sp_create_tenant_invitation(UUID, VARCHAR, BYTEA, UUID, TIMESTAMPTZ, UUID) IS
'Crea una invitación pendiente con hash de token; el envío del correo se realiza desde Node.js.';


-- ---------------------------------------------------------------------------
-- 4. Revocar una invitación pendiente.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_revoke_tenant_invitation(
    IN p_invitation_id           UUID,
    IN p_revoked_by_user_id      UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_status VARCHAR(20);
BEGIN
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

COMMENT ON PROCEDURE public.sp_revoke_tenant_invitation(UUID, UUID) IS
'Revoca una invitación pendiente y registra auditoría.';


-- ---------------------------------------------------------------------------
-- 5. Expirar invitaciones vencidas en lotes. Diseñado para el worker Node.js.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_expire_pending_tenant_invitations(
    IN p_batch_size      INTEGER,
    INOUT p_expired_count INTEGER
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
BEGIN
    p_expired_count := 0;

    IF p_batch_size IS NULL OR p_batch_size < 1 OR p_batch_size > 1000 THEN
        RAISE EXCEPTION 'batch_size debe estar entre 1 y 1000.'
            USING ERRCODE = '22023';
    END IF;

    WITH candidates AS MATERIALIZED (
        SELECT i.id, i.tenant_id
        FROM public.tenant_invitations i
        WHERE i.invitation_status = 'pending'
          AND i.expires_at <= pg_catalog.clock_timestamp()
        ORDER BY i.expires_at, i.id
        LIMIT p_batch_size
        FOR UPDATE SKIP LOCKED
    ), expired AS (
        UPDATE public.tenant_invitations i
        SET invitation_status = 'expired'
        FROM candidates c
        WHERE i.id = c.id
        RETURNING i.id, i.tenant_id
    )
    INSERT INTO public.audit_events (
        tenant_id,
        actor_user_id,
        event_code,
        aggregate_type,
        aggregate_id,
        event_payload
    )
    SELECT
        e.tenant_id,
        NULL,
        'tenant.invitation.expired',
        'tenant_invitation',
        e.id::TEXT,
        '{}'::JSONB
    FROM expired e;

    GET DIAGNOSTICS p_expired_count = ROW_COUNT;
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_expire_pending_tenant_invitations(INTEGER, INTEGER) IS
'Expira invitaciones vencidas por lotes con SKIP LOCKED; invocar desde un worker de mantenimiento.';


-- ---------------------------------------------------------------------------
-- 6. Aceptar una invitación.
--    Solo se acepta si el usuario demuestra tener un correo verificado igual
--    al correo invitado. Repetir la misma aceptación es idempotente mientras
--    la membresía continúe activa.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_accept_tenant_invitation(
    IN p_invitation_id          UUID,
    IN p_invitation_token_hash  BYTEA,
    IN p_user_id                UUID,
    INOUT p_membership_id       UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_invited_email VARCHAR(320);
    v_invitation_status VARCHAR(20);
    v_expires_at TIMESTAMPTZ;
    v_tenant_status VARCHAR(20);
BEGIN
    IF p_invitation_id IS NULL OR p_invitation_token_hash IS NULL OR p_user_id IS NULL THEN
        RAISE EXCEPTION 'Invitación, hash de token y usuario son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    IF pg_catalog.octet_length(p_invitation_token_hash) < 32 THEN
        RAISE EXCEPTION 'El hash del token debe tener al menos 32 bytes.'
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
      AND u.status = 'active'
    FOR SHARE OF e, u;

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

    PERFORM 1
    FROM public.tenant_memberships tm
    WHERE tm.tenant_id = v_tenant_id
      AND tm.user_id = p_user_id
    FOR UPDATE;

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
        joined_at = CASE
            WHEN existing.membership_status IN ('invited', 'suspended', 'revoked')
                THEN EXCLUDED.joined_at
            ELSE COALESCE(existing.joined_at, EXCLUDED.joined_at)
        END,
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

COMMENT ON PROCEDURE public.sp_accept_tenant_invitation(UUID, BYTEA, UUID, UUID) IS
'Acepta una invitación con token hasheado y correo verificado; crea/reactiva la membresía y registra auditoría.';


-- ---------------------------------------------------------------------------

COMMIT;
