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
