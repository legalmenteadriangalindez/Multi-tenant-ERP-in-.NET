CREATE OR REPLACE PROCEDURE public.pr_expire_pending_tenant_invitations(
    IN p_batch_size      INTEGER,
    INOUT p_expired_count INTEGER
)
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
BEGIN
    PERFORM authn.fn_assert_permission('pr_expire_pending_tenant_invitations');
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

COMMENT ON PROCEDURE public.pr_expire_pending_tenant_invitations(INTEGER, INTEGER) IS
'Expira invitaciones vencidas por lotes con SKIP LOCKED; invocar desde un worker de mantenimiento.';


-- ---------------------------------------------------------------------------
-- 6. Aceptar una invitación.
--    Solo se acepta si el usuario demuestra tener un correo verificado igual
--    al correo invitado. Repetir la misma aceptación es idempotente mientras
--    la membresía continúe activa.
-- ---------------------------------------------------------------------------
