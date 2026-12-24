-- ============================================================================
-- PLATFORM_DB - Procedimientos de tenancy, invitaciones y acceso
-- PostgreSQL 15+
-- Requiere haber ejecutado previamente: 01_platform_db_schema.sql
--
-- Alcance de esta primera entrega:
--   1. Registrar un tenant con su usuario propietario.
--   2. Cambiar el estado del tenant conservando historial.
--   3. Aceptar invitaciones mediante hash de token y correo verificado.
--   4. Asignar y revocar roles de tenant.
--   5. Revocar la membresía y todos sus roles asociados.
--
-- Decisiones:
--   * No se almacenan tokens en texto plano. Node.js debe enviar su hash.
--   * No se crean bases físicas ni se envían correos desde PostgreSQL.
--   * La autorización del operador se aplica en Node.js y mediante GRANTs.
--   * Los procedimientos no ejecutan COMMIT/ROLLBACK: la transacción la
--     controla el caller (una llamada CALL también es atómica como sentencia).
--   * La auditoría se escribe en la misma transacción de cada operación.
-- ============================================================================

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Registrar tenant y crear la membresía/rol inicial del propietario.
--    El rol tenant debe existir previamente en public.roles y estar activo.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_register_tenant(
    IN p_tenant_code          VARCHAR(50),
    IN p_name                 VARCHAR(180),
    IN p_created_by_user_id   UUID,
    IN p_owner_role_id        UUID,
    IN p_legal_name           VARCHAR(250),
    IN p_country_code         VARCHAR(2),
    IN p_default_locale       VARCHAR(20),
    IN p_time_zone            VARCHAR(80),
    IN p_primary_domain       VARCHAR(253),
    INOUT p_tenant_id         UUID
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $procedure$
DECLARE
    v_tenant_code VARCHAR(50);
    v_country_code VARCHAR(2);
    v_locale VARCHAR(20);
    v_time_zone VARCHAR(80);
    v_domain VARCHAR(253);
BEGIN
    v_tenant_code := upper(btrim(p_tenant_code));
    v_country_code := CASE
        WHEN p_country_code IS NULL THEN NULL
        ELSE upper(btrim(p_country_code))
    END;
    v_locale := COALESCE(NULLIF(btrim(p_default_locale), ''), 'es-CO');
    v_time_zone := COALESCE(NULLIF(btrim(p_time_zone), ''), 'America/Bogota');
    v_domain := NULLIF(lower(btrim(p_primary_domain)), '');

    IF v_tenant_code IS NULL OR v_tenant_code = '' THEN
        RAISE EXCEPTION 'El código del tenant es obligatorio.'
            USING ERRCODE = '22023';
    END IF;

    IF p_name IS NULL OR btrim(p_name) = '' THEN
        RAISE EXCEPTION 'El nombre del tenant es obligatorio.'
            USING ERRCODE = '22023';
    END IF;

    IF p_created_by_user_id IS NULL THEN
        RAISE EXCEPTION 'El usuario creador es obligatorio.'
            USING ERRCODE = '22023';
    END IF;

    IF p_owner_role_id IS NULL THEN
        RAISE EXCEPTION 'El rol inicial del propietario es obligatorio.'
            USING ERRCODE = '22023';
    END IF;

    IF v_country_code IS NOT NULL AND v_country_code !~ '^[A-Z]{2}$' THEN
        RAISE EXCEPTION 'El código de país debe tener exactamente dos letras ISO.'
            USING ERRCODE = '22023';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_timezone_names tz
        WHERE tz.name = v_time_zone
    ) THEN
        RAISE EXCEPTION 'Zona horaria no reconocida: %.', v_time_zone
            USING ERRCODE = '22023';
    END IF;

    IF v_domain IS NOT NULL AND position('://' IN v_domain) > 0 THEN
        RAISE EXCEPTION 'El dominio debe enviarse sin protocolo (https://).'
            USING ERRCODE = '22023';
    END IF;

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_created_by_user_id
      AND u.status = 'active';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario creador no existe o no está activo: %.', p_created_by_user_id
            USING ERRCODE = '23514';
    END IF;

    PERFORM 1
    FROM public.roles r
    WHERE r.id = p_owner_role_id
      AND r.scope = 'tenant'
      AND r.status = 'active'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El rol propietario no existe, no es de alcance tenant o está inactivo.'
            USING ERRCODE = '23514';
    END IF;

    INSERT INTO public.tenants (
        tenant_code,
        name,
        legal_name,
        status,
        country_code,
        default_locale,
        time_zone,
        created_by_user_id
    )
    VALUES (
        v_tenant_code,
        btrim(p_name),
        NULLIF(btrim(p_legal_name), ''),
        'pending',
        v_country_code,
        v_locale,
        v_time_zone,
        p_created_by_user_id
    )
    RETURNING id INTO p_tenant_id;

    INSERT INTO public.tenant_status_history (
        tenant_id,
        previous_status,
        new_status,
        reason,
        changed_by_user_id
    )
    VALUES (
        p_tenant_id,
        NULL,
        'pending',
        'Registro inicial del tenant.',
        p_created_by_user_id
    );

    INSERT INTO public.tenant_memberships (
        tenant_id,
        user_id,
        membership_status,
        joined_at
    )
    VALUES (
        p_tenant_id,
        p_created_by_user_id,
        'active',
        pg_catalog.clock_timestamp()
    );

    INSERT INTO public.tenant_role_assignments (
        membership_id,
        role_id,
        role_scope,
        assigned_by_user_id
    )
    SELECT
        tm.id,
        p_owner_role_id,
        'tenant',
        p_created_by_user_id
    FROM public.tenant_memberships tm
    WHERE tm.tenant_id = p_tenant_id
      AND tm.user_id = p_created_by_user_id;

    IF v_domain IS NOT NULL THEN
        INSERT INTO public.tenant_domains (
            tenant_id,
            domain_name,
            is_primary,
            verification_status
        )
        VALUES (
            p_tenant_id,
            v_domain,
            TRUE,
            'pending'
        );
    END IF;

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
        p_created_by_user_id,
        'tenant.created',
        'tenant',
        p_tenant_id::TEXT,
        pg_catalog.jsonb_build_object(
            'tenant_code', v_tenant_code,
            'initial_status', 'pending',
            'owner_user_id', p_created_by_user_id
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_register_tenant(
    VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID
) IS
'Registra un tenant pendiente, crea la membresía y asigna el rol tenant inicial al usuario creador. No aprovisiona recursos externos.';


-- ---------------------------------------------------------------------------
-- 2. Cambiar el estado de un tenant y registrar el historial.
--    deleted es terminal; cancelled no se reactiva mediante este procedimiento.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE public.sp_update_tenant_status(
    IN p_tenant_id           UUID,
    IN p_new_status          VARCHAR(20),
    IN p_changed_by_user_id  UUID,
    IN p_reason              TEXT
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $procedure$
DECLARE
    v_previous_status VARCHAR(20);
    v_transition_allowed BOOLEAN := FALSE;
BEGIN
    IF p_tenant_id IS NULL OR p_new_status IS NULL THEN
        RAISE EXCEPTION 'tenant_id y nuevo estado son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    IF p_new_status NOT IN ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted') THEN
        RAISE EXCEPTION 'Estado de tenant no permitido: %.', p_new_status
            USING ERRCODE = '22023';
    END IF;

    IF p_changed_by_user_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM public.users u
        WHERE u.id = p_changed_by_user_id AND u.status = 'active'
    ) THEN
        RAISE EXCEPTION 'El usuario que realiza el cambio no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    SELECT t.status
    INTO v_previous_status
    FROM public.tenants t
    WHERE t.id = p_tenant_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No existe el tenant %.', p_tenant_id
            USING ERRCODE = 'P0002';
    END IF;

    IF v_previous_status = p_new_status THEN
        RETURN;
    END IF;

    v_transition_allowed := CASE v_previous_status
        WHEN 'pending' THEN p_new_status IN ('trial', 'active', 'suspended', 'cancelled', 'deleted')
        WHEN 'trial' THEN p_new_status IN ('active', 'suspended', 'cancelled', 'deleted')
        WHEN 'active' THEN p_new_status IN ('suspended', 'cancelled', 'deleted')
        WHEN 'suspended' THEN p_new_status IN ('active', 'cancelled', 'deleted')
        WHEN 'cancelled' THEN p_new_status = 'deleted'
        WHEN 'deleted' THEN FALSE
        ELSE FALSE
    END;

    IF NOT v_transition_allowed THEN
        RAISE EXCEPTION 'Transición de estado no permitida: % -> %.',
            v_previous_status, p_new_status
            USING ERRCODE = '23514';
    END IF;

    UPDATE public.tenants
    SET status = p_new_status,
        suspended_at = CASE
            WHEN p_new_status = 'suspended'
                THEN COALESCE(suspended_at, pg_catalog.clock_timestamp())
            ELSE NULL
        END,
        deleted_at = CASE
            WHEN p_new_status = 'deleted'
                THEN COALESCE(deleted_at, pg_catalog.clock_timestamp())
            ELSE deleted_at
        END
    WHERE id = p_tenant_id;

    INSERT INTO public.tenant_status_history (
        tenant_id,
        previous_status,
        new_status,
        reason,
        changed_by_user_id
    )
    VALUES (
        p_tenant_id,
        v_previous_status,
        p_new_status,
        NULLIF(btrim(p_reason), ''),
        p_changed_by_user_id
    );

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
        p_changed_by_user_id,
        'tenant.status_changed',
        'tenant',
        p_tenant_id::TEXT,
        pg_catalog.jsonb_strip_nulls(
            pg_catalog.jsonb_build_object(
                'previous_status', v_previous_status,
                'new_status', p_new_status,
                'reason', NULLIF(btrim(p_reason), '')
            )
        )
    );
END;
$procedure$;

COMMENT ON PROCEDURE public.sp_update_tenant_status(UUID, VARCHAR, UUID, TEXT) IS
'Cambia el estado de un tenant con bloqueo de fila, reglas de transición, historial y auditoría atómica.';


-- ---------------------------------------------------------------------------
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

COMMENT ON PROCEDURE public.sp_accept_tenant_invitation(UUID, BYTEA, UUID, UUID) IS
'Acepta una invitación con token hasheado y correo verificado; crea/reactiva la membresía y registra auditoría.';


-- ---------------------------------------------------------------------------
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

    SELECT tm.tenant_id, tm.membership_status, t.status
    INTO v_tenant_id, v_membership_status, v_tenant_status
    FROM public.tenant_memberships tm
    JOIN public.tenants t ON t.id = tm.tenant_id
    WHERE tm.id = p_membership_id
    FOR UPDATE OF tm, t;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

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
      AND u.status = 'active';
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
AS $procedure$
DECLARE
    v_tenant_id UUID;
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

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_revoked_by_user_id
      AND u.status = 'active';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no existe o no está activo.'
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
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_user_id UUID;
    v_membership_status VARCHAR(20);
    v_deleted_roles INTEGER := 0;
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

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_revoked_by_user_id
      AND u.status = 'active';
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario revocador no existe o no está activo.'
            USING ERRCODE = '23514';
    END IF;

    DELETE FROM public.tenant_role_assignments tra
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

COMMENT ON PROCEDURE public.sp_revoke_tenant_membership(UUID, UUID) IS
'Revoca una membresía, elimina sus asignaciones de roles tenant y registra auditoría en la misma transacción.';

-- ---------------------------------------------------------------------------
-- Permisos: por defecto no se exponen estos procedimientos a PUBLIC.
-- Después de crear el rol de conexión de Node.js, conceder EXECUTE explícito:
-- GRANT EXECUTE ON PROCEDURE public.sp_register_tenant(
--   VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID
-- ) TO erp_app;
-- Repetir GRANT EXECUTE para cada procedimiento requerido por la aplicación.
-- Estos procedimientos usan SECURITY INVOKER: el rol de runtime necesita
-- los privilegios de tabla requeridos por cada operación. Si se desea revocar
-- DML directo y permitir solo EXECUTE, diseñar una segunda versión SECURITY
-- DEFINER, propiedad de un rol NOLOGIN, con search_path fijo y permisos mínimos.
-- No convertir a SECURITY DEFINER sin revisar el modelo de autorización.
-- ---------------------------------------------------------------------------
REVOKE ALL ON PROCEDURE public.sp_create_tenant_invitation(UUID, VARCHAR, BYTEA, UUID, TIMESTAMPTZ, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_invitation(UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_expire_pending_tenant_invitations(INTEGER, INTEGER) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_register_tenant(
    VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID
) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_update_tenant_status(UUID, VARCHAR, UUID, TEXT) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_accept_tenant_invitation(UUID, BYTEA, UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_assign_tenant_role(UUID, UUID, UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_role(UUID, UUID, UUID, BOOLEAN) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_membership(UUID, UUID) FROM PUBLIC;

COMMIT;

-- ============================================================================
-- EJEMPLOS DE LLAMADA (usar UUID reales; ejecutar en una transacción de prueba)
-- ============================================================================
--
-- CALL public.sp_register_tenant(
--     'ACME-CO', 'Acme Colombia', '<user_uuid>', '<tenant_owner_role_uuid>',
--     'Acme Colombia S.A.S.', 'CO', 'es-CO', 'America/Bogota', 'acme.example', NULL
-- );
--
-- CALL public.sp_update_tenant_status(
--     '<tenant_uuid>', 'active', '<admin_user_uuid>', 'Aprovisionamiento completado.'
-- );
--
-- CALL public.sp_create_tenant_invitation(
--     '<tenant_uuid>', 'person@example.com', decode('<hex_sha256_token_hash>', 'hex'),
--     '<inviter_user_uuid>', now() + interval '2 days', NULL
-- );
--
-- CALL public.sp_revoke_tenant_invitation('<invitation_uuid>', '<admin_user_uuid>');
--
-- CALL public.sp_expire_pending_tenant_invitations(100, NULL);
--
-- CALL public.sp_accept_tenant_invitation(
--     '<invitation_uuid>', decode('<hex_sha256_token_hash>', 'hex'), '<user_uuid>', NULL
-- );
--
-- CALL public.sp_assign_tenant_role(
--     '<membership_uuid>', '<role_uuid>', '<admin_user_uuid>', NULL
-- );
--
-- CALL public.sp_revoke_tenant_role(
--     '<membership_uuid>', '<role_uuid>', '<admin_user_uuid>', NULL
-- );
--
-- CALL public.sp_revoke_tenant_membership(
--     '<membership_uuid>', '<admin_user_uuid>'
-- );
-- ============================================================================
