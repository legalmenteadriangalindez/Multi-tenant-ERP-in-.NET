CREATE OR REPLACE PROCEDURE public.pr_assign_tenant_role(
    IN p_membership_id         UUID,
    IN p_role_id               UUID,
    IN p_assigned_by_user_id   UUID,
    INOUT p_assignment_id      UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, pg_temp
AS $procedure$
DECLARE
    v_tenant_id UUID;
    v_membership_status VARCHAR(20);
    v_tenant_status VARCHAR(20);
    v_inserted_count INTEGER;
BEGIN
    PERFORM authn.fn_assert_actor(p_assigned_by_user_id);
    PERFORM authn.fn_assert_permission('pr_assign_tenant_role');
    IF p_membership_id IS NULL OR p_role_id IS NULL OR p_assigned_by_user_id IS NULL THEN
        RAISE EXCEPTION 'Membresía, rol y usuario asignador son obligatorios.'
            USING ERRCODE = '22023';
    END IF;

    SELECT tm.tenant_id
      INTO v_tenant_id
      FROM public.tenant_memberships AS tm
     WHERE tm.id = p_membership_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % no existe.', p_membership_id
            USING ERRCODE = 'P0002';
    END IF;

    SELECT t.status
      INTO v_tenant_status
      FROM public.tenants AS t
     WHERE t.id = v_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El tenant de la membresía no existe: %.', v_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT tm.membership_status
      INTO v_membership_status
      FROM public.tenant_memberships AS tm
     WHERE tm.id = p_membership_id
       AND tm.tenant_id = v_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La membresía % dejó de existir.', p_membership_id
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

    IF NOT EXISTS (
        SELECT 1
        FROM public.tenant_memberships AS actor_membership
        JOIN public.tenant_role_assignments AS actor_assignment
          ON actor_assignment.membership_id = actor_membership.id
        JOIN public.roles AS actor_role
          ON actor_role.id = actor_assignment.role_id
         AND actor_role.scope = actor_assignment.role_scope
        JOIN public.role_permissions AS role_permission
          ON role_permission.role_id = actor_role.id
         AND role_permission.role_scope = actor_role.scope
        JOIN public.permissions AS permission
          ON permission.id = role_permission.permission_id
         AND permission.scope = role_permission.permission_scope
        WHERE actor_membership.tenant_id = v_tenant_id
          AND actor_membership.user_id = p_assigned_by_user_id
          AND actor_membership.membership_status = 'active'
          AND actor_role.status = 'active'
          AND permission.scope = 'tenant'
          AND permission.permission_code = 'tenant.roles.assign'
    ) THEN
        RAISE EXCEPTION 'El usuario no tiene permiso tenant.roles.assign en este tenant.'
            USING ERRCODE = '42501';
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

COMMENT ON PROCEDURE public.pr_assign_tenant_role(UUID, UUID, UUID, UUID) IS
'Asigna de forma idempotente un rol activo de alcance tenant a una membresía activa.';


-- ---------------------------------------------------------------------------
-- 8. Revocar un rol. Repetir la operación no produce un segundo efecto.
-- ---------------------------------------------------------------------------
