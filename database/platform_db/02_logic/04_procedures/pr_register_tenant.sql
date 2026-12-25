CREATE OR REPLACE PROCEDURE public.pr_register_tenant(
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
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_tenant_code VARCHAR(50);
    v_country_code VARCHAR(2);
    v_locale VARCHAR(20);
    v_time_zone VARCHAR(80);
    v_domain VARCHAR(253);
BEGIN
    PERFORM authn.fn_assert_actor(p_created_by_user_id);
    PERFORM authn.fn_assert_permission('pr_register_tenant');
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
      AND r.role_code = 'tenant_owner'
      AND r.is_system = TRUE
      AND r.status = 'active'
    FOR SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El rol inicial debe ser el rol sistémico tenant_owner activo.'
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

COMMENT ON PROCEDURE public.pr_register_tenant(
    VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID
) IS
'Registra un tenant pendiente, crea la membresía y asigna el rol tenant inicial al usuario creador. No aprovisiona recursos externos.';


-- ---------------------------------------------------------------------------
-- 2. Cambiar el estado de un tenant y registrar el historial.
--    deleted es terminal; cancelled no se reactiva mediante este procedimiento.
-- ---------------------------------------------------------------------------
