-- ============================================================================
-- PLATFORM_DB | TENANT / IDENTITY / ACCESS PROCEDURES
-- PostgreSQL 15+
-- Dependencia: ejecutar después de 01_platform_db_schema.sql.
-- Seguridad: SECURITY INVOKER. La autorización del actor se valida en Node.js.
-- Todos los objetos se califican con esquema y el search_path queda fijado.
-- ============================================================================

-- MÓDULO: registro y ciclo de vida de tenants

BEGIN;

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
SET search_path = pg_catalog, public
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
        RAISE EXCEPTION 'El código de país debe tener exactamente dos letras.'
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

    IF v_domain IS NOT NULL
       AND v_domain !~ '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?(\.[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)*$' THEN
        RAISE EXCEPTION 'El dominio no tiene un formato DNS válido. Use un dominio sin protocolo.'
            USING ERRCODE = '22023';
    END IF;

    PERFORM 1
    FROM public.users u
    WHERE u.id = p_created_by_user_id
      AND u.status = 'active'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El usuario creador no existe o no está activo: %.', p_created_by_user_id
            USING ERRCODE = '23514';
    END IF;

    PERFORM 1
    FROM public.roles r
    WHERE r.id = p_owner_role_id
      AND r.scope = 'tenant'
      AND r.role_code = 'tenant_owner'
      AND r.status = 'active'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El rol debe ser tenant_owner, de alcance tenant y estar activo.'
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
SET search_path = pg_catalog, public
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

    IF p_changed_by_user_id IS NOT NULL THEN
        PERFORM 1
        FROM public.users u
        WHERE u.id = p_changed_by_user_id
          AND u.status = 'active'
        FOR SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'El usuario que realiza el cambio no existe o no está activo.'
                USING ERRCODE = '23514';
        END IF;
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

COMMIT;
