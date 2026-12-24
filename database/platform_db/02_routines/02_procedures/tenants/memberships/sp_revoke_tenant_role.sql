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
