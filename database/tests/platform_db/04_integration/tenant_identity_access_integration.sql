-- ============================================================================
-- PLATFORM_DB | PRUEBAS DE INTEGRACIÓN (TRANSACCIÓN REVERTIDA)
-- Requisitos:
--   1. Ejecutar el esquema base.
--   2. Ejecutar seeds/001_tenant_owner_role.sql.
--   3. Ejecutar los tres módulos de procedimientos.
-- Ejecutar en una base de pruebas desechable como propietario/migrador autorizado.
-- La prueba asume la línea base RBAC tenant_owner (20 permisos).
-- Toda la información de prueba se revierte al finalizar.
-- ============================================================================

BEGIN;

DO $integration_tests$
DECLARE
    v_owner_role_id UUID;
    v_member_role_id UUID;
    v_owner_user_id UUID;
    v_member_user_id UUID;
    v_tenant_id UUID;
    v_owner_membership_id UUID;
    v_invitation_id UUID;
    v_membership_id UUID;
    v_assignment_first UUID;
    v_assignment_second UUID;
    v_expired_count INTEGER;
    v_revoked BOOLEAN;
    v_failed BOOLEAN;
    v_test_token BYTEA := pg_catalog.decode(pg_catalog.repeat('a1', 32), 'hex');
    v_expiration_token BYTEA := pg_catalog.decode(pg_catalog.repeat('b2', 32), 'hex');
BEGIN
    SELECT r.id
    INTO v_owner_role_id
    FROM public.roles r
    WHERE r.scope = 'tenant'
      AND r.role_code = 'tenant_owner'
      AND r.status = 'active';

    IF v_owner_role_id IS NULL THEN
        RAISE EXCEPTION 'Falta el seed activo tenant_owner.';
    END IF;

    INSERT INTO public.users (display_name, status)
    VALUES ('Integration Test Owner', 'active')
    RETURNING id INTO v_owner_user_id;

    INSERT INTO public.user_email_addresses (
        user_id, email, is_primary, verified_at
    ) VALUES (
        v_owner_user_id, 'integration-owner@example.test', TRUE, pg_catalog.clock_timestamp()
    );

    INSERT INTO public.users (display_name, status)
    VALUES ('Integration Test Member', 'active')
    RETURNING id INTO v_member_user_id;

    INSERT INTO public.roles (
        scope, role_code, name, description, is_system, status
    ) VALUES (
        'tenant', 'integration_reader', 'Integration Reader',
        'Rol temporal utilizado exclusivamente en pruebas.', FALSE, 'active'
    )
    ON CONFLICT (scope, role_code)
    DO UPDATE SET status = 'active'
    RETURNING id INTO v_member_role_id;

    INSERT INTO public.user_email_addresses (
        user_id, email, is_primary, verified_at
    ) VALUES (
        v_member_user_id, 'integration-member@example.test', TRUE, pg_catalog.clock_timestamp()
    );

    CALL public.sp_register_tenant(
        'TEST-' || pg_catalog.upper(pg_catalog.substr(v_owner_user_id::TEXT, 1, 8)),
        'Integration Test Tenant',
        v_owner_user_id,
        v_owner_role_id,
        'Integration Test Legal Entity',
        'CO',
        'es-CO',
        'America/Bogota',
        NULL,
        v_tenant_id
    );

    IF v_tenant_id IS NULL THEN
        RAISE EXCEPTION 'sp_register_tenant no devolvió tenant_id.';
    END IF;

    SELECT tm.id
    INTO v_owner_membership_id
    FROM public.tenant_memberships tm
    WHERE tm.tenant_id = v_tenant_id
      AND tm.user_id = v_owner_user_id;

    CALL public.sp_update_tenant_status(
        v_tenant_id, 'active', v_owner_user_id, 'Prueba de transición válida.'
    );

    v_failed := FALSE;
    BEGIN
        CALL public.sp_update_tenant_status(
            v_tenant_id, 'pending', v_owner_user_id, 'Prueba de transición inválida.'
        );
    EXCEPTION WHEN check_violation THEN
        v_failed := TRUE;
    END;

    IF NOT v_failed THEN
        RAISE EXCEPTION 'Se permitió una transición de estado no autorizada.';
    END IF;

    CALL public.sp_create_tenant_invitation(
        v_tenant_id,
        'integration-member@example.test',
        v_test_token,
        v_owner_user_id,
        pg_catalog.clock_timestamp() + INTERVAL '2 days',
        v_invitation_id
    );

    CALL public.sp_accept_tenant_invitation(
        v_invitation_id,
        v_test_token,
        v_member_user_id,
        v_membership_id
    );

    IF NOT EXISTS (
        SELECT 1
        FROM public.tenant_memberships tm
        WHERE tm.id = v_membership_id
          AND tm.tenant_id = v_tenant_id
          AND tm.user_id = v_member_user_id
          AND tm.membership_status = 'active'
          AND tm.joined_at IS NOT NULL
    ) THEN
        RAISE EXCEPTION 'La aceptación de invitación no creó una membresía activa válida.';
    END IF;

    -- Un miembro sin roles no puede invitar, revocar invitaciones ni asignar roles.
    CALL public.sp_create_tenant_invitation(
        v_tenant_id,
        'integration-revoke@example.test',
        pg_catalog.decode(pg_catalog.repeat('c3', 32), 'hex'),
        v_owner_user_id,
        pg_catalog.clock_timestamp() + INTERVAL '2 days',
        v_invitation_id
    );

    v_failed := FALSE;
    BEGIN
        CALL public.sp_create_tenant_invitation(
            v_tenant_id,
            'unauthorized-invite@example.test',
            pg_catalog.decode(pg_catalog.repeat('d4', 32), 'hex'),
            v_member_user_id,
            pg_catalog.clock_timestamp() + INTERVAL '2 days',
            v_invitation_id
        );
    EXCEPTION WHEN insufficient_privilege THEN
        v_failed := TRUE;
    END;
    IF NOT v_failed THEN
        RAISE EXCEPTION 'Un miembro sin tenant.members.invite pudo crear una invitación.';
    END IF;

    v_failed := FALSE;
    BEGIN
        CALL public.sp_revoke_tenant_invitation(v_invitation_id, v_member_user_id);
    EXCEPTION WHEN insufficient_privilege THEN
        v_failed := TRUE;
    END;
    IF NOT v_failed THEN
        RAISE EXCEPTION 'Un miembro sin tenant.members.invite pudo revocar una invitación.';
    END IF;

    v_failed := FALSE;
    BEGIN
        CALL public.sp_assign_tenant_role(
            v_membership_id, v_owner_role_id, v_member_user_id, v_assignment_first
        );
    EXCEPTION WHEN insufficient_privilege THEN
        v_failed := TRUE;
    END;
    IF NOT v_failed THEN
        RAISE EXCEPTION 'Un miembro sin tenant.roles.assign pudo asignar un rol.';
    END IF;

    CALL public.sp_assign_tenant_role(
        v_membership_id, v_owner_role_id, v_owner_user_id, v_assignment_first
    );
    CALL public.sp_assign_tenant_role(
        v_membership_id, v_owner_role_id, v_owner_user_id, v_assignment_second
    );

    IF v_assignment_first IS NULL OR v_assignment_first <> v_assignment_second THEN
        RAISE EXCEPTION 'La asignación de roles no es idempotente.';
    END IF;

    -- La revocación de un rol no propietario también debe ser idempotente.
    CALL public.sp_assign_tenant_role(
        v_membership_id, v_member_role_id, v_owner_user_id, v_assignment_first
    );
    CALL public.sp_revoke_tenant_role(
        v_membership_id, v_member_role_id, v_owner_user_id, v_revoked
    );
    IF v_revoked IS NOT TRUE THEN
        RAISE EXCEPTION 'No se revocó el rol de prueba.';
    END IF;
    CALL public.sp_revoke_tenant_role(
        v_membership_id, v_member_role_id, v_owner_user_id, v_revoked
    );
    IF v_revoked IS NOT FALSE THEN
        RAISE EXCEPTION 'La segunda revocación de rol debía ser idempotente.';
    END IF;

    -- Se permite retirar al propietario original porque el segundo propietario permanece activo.
    CALL public.sp_revoke_tenant_membership(
        v_owner_membership_id,
        v_member_user_id
    );

    -- No se debe permitir retirar al último propietario activo.
    v_failed := FALSE;
    BEGIN
        CALL public.sp_revoke_tenant_membership(v_membership_id, v_member_user_id);
    EXCEPTION WHEN check_violation THEN
        v_failed := TRUE;
    END;

    IF NOT v_failed THEN
        RAISE EXCEPTION 'No se bloqueó la revocación del último propietario activo.';
    END IF;

    v_failed := FALSE;
    BEGIN
        CALL public.sp_revoke_tenant_role(
            v_membership_id, v_owner_role_id, v_member_user_id, v_revoked
        );
    EXCEPTION WHEN check_violation THEN
        v_failed := TRUE;
    END;

    IF NOT v_failed THEN
        RAISE EXCEPTION 'No se bloqueó la revocación del último rol propietario.';
    END IF;

    -- La expiración por lotes debe modificar y auditar filas vencidas.
    INSERT INTO public.tenant_invitations (
        tenant_id,
        invited_email,
        invitation_token_hash,
        invitation_status,
        invited_by_user_id,
        expires_at,
        created_at
    ) VALUES (
        v_tenant_id,
        'integration-expiration@example.test',
        v_expiration_token,
        'pending',
        v_member_user_id,
        pg_catalog.clock_timestamp() - INTERVAL '1 day',
        pg_catalog.clock_timestamp() - INTERVAL '2 days'
    );

    CALL public.sp_expire_pending_tenant_invitations(10, v_expired_count);

    IF v_expired_count <> 1 THEN
        RAISE EXCEPTION 'La expiración por lotes esperaba 1 invitación y obtuvo %.', v_expired_count;
    END IF;

    -- La revocación repetida de una invitación debe ser idempotente.
    CALL public.sp_revoke_tenant_invitation(v_invitation_id, v_member_user_id);
    CALL public.sp_revoke_tenant_invitation(v_invitation_id, v_member_user_id);

    IF NOT EXISTS (
        SELECT 1 FROM public.tenant_invitations i
        WHERE i.id = v_invitation_id AND i.invitation_status = 'revoked'
    ) THEN
        RAISE EXCEPTION 'La revocación de invitación no dejó el estado esperado.';
    END IF;

    RAISE NOTICE 'OK: pruebas de registro, estados, invitaciones, aceptación, roles, membresías, protección del último propietario y expiración.';
END;
$integration_tests$;

ROLLBACK;
