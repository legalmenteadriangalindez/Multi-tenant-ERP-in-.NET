CREATE OR REPLACE PROCEDURE public.pr_update_tenant_status(
    IN p_tenant_id           UUID,
    IN p_new_status          VARCHAR(20),
    IN p_changed_by_user_id  UUID,
    IN p_reason              TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_previous_status VARCHAR(20);
    v_transition_allowed BOOLEAN := FALSE;
BEGIN
    PERFORM authn.fn_assert_actor(p_changed_by_user_id);
    PERFORM authn.fn_assert_permission('pr_update_tenant_status');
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

COMMENT ON PROCEDURE public.pr_update_tenant_status(UUID, VARCHAR, UUID, TEXT) IS
'Cambia el estado de un tenant con bloqueo de fila, reglas de transición, historial y auditoría atómica.';


-- ---------------------------------------------------------------------------
-- 3. Crear invitación. Node.js genera el token aleatorio y envía el correo;
--    PostgreSQL recibe únicamente su hash.
-- ---------------------------------------------------------------------------
