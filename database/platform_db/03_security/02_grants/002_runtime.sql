-- Privilegios mínimos para la API, el servicio administrativo, el worker y las rutinas privilegiadas.
-- Ejecutar como propietario de objetos/migrador autorizado o administrador.
BEGIN;

REVOKE CONNECT, TEMPORARY ON DATABASE platform_db FROM PUBLIC;
GRANT CONNECT ON DATABASE platform_db TO platform_runtime, platform_admin_runtime, platform_worker;
GRANT USAGE ON SCHEMA public TO platform_runtime, platform_admin_runtime, platform_worker, platform_routine_owner;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM platform_runtime, platform_admin_runtime, platform_worker, platform_routine_owner;

-- FUNCTIONS incluye también los procedimientos en ALTER DEFAULT PRIVILEGES.
-- La regla aplica al rol que crea las rutinas; usar consistentemente el migrador.
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

-- Revocar EXECUTE público de rutinas propias, preservando ACL de extensiones.
DO $revoke_public_routines$
DECLARE
    v_routine RECORD;
BEGIN
    FOR v_routine IN
        SELECT p.oid::regprocedure AS signature, p.prokind
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind IN ('f', 'p')
          AND NOT EXISTS (
              SELECT 1
              FROM pg_catalog.pg_depend AS d
              WHERE d.classid = 'pg_catalog.pg_proc'::regclass
                AND d.objid = p.oid
                AND d.deptype = 'e'
          )
    LOOP
        IF v_routine.prokind = 'p' THEN
            EXECUTE format('REVOKE EXECUTE ON PROCEDURE %s FROM PUBLIC', v_routine.signature);
        ELSE
            EXECUTE format('REVOKE EXECUTE ON FUNCTION %s FROM PUBLIC', v_routine.signature);
        END IF;
    END LOOP;
END;
$revoke_public_routines$;

-- La API puede leer el contexto del plano de control. Las escrituras críticas
-- se realizan exclusivamente a través de procedimientos con validación/auditoría.
GRANT SELECT ON
    public.users,
    public.user_email_addresses,
    public.roles,
    public.permissions,
    public.role_permissions,
    public.platform_role_assignments,
    public.tenants,
    public.tenant_domains,
    public.tenant_status_history,
    public.tenant_memberships,
    public.tenant_role_assignments,
    public.tenant_invitations,
    public.audit_events
TO platform_runtime;

-- Worker de mantenimiento: no se concede a la conexión HTTP de la API.
GRANT SELECT, UPDATE ON public.tenant_invitations TO platform_worker;
GRANT INSERT ON public.audit_events TO platform_worker;

-- Propietario NOLOGIN de un conjunto limitado de SECURITY DEFINER.
GRANT SELECT ON
    public.users,
    public.user_email_addresses,
    public.roles,
    public.permissions,
    public.role_permissions,
    public.tenants,
    public.tenant_memberships,
    public.tenant_role_assignments,
    public.tenant_invitations
TO platform_routine_owner;

GRANT INSERT ON
    public.tenants,
    public.tenant_status_history,
    public.tenant_memberships,
    public.tenant_role_assignments,
    public.tenant_domains,
    public.tenant_invitations,
    public.audit_events
TO platform_routine_owner;

GRANT UPDATE ON
    public.tenants,
    public.roles,
    public.tenant_invitations,
    public.tenant_memberships
TO platform_routine_owner;

GRANT DELETE ON public.tenant_role_assignments TO platform_routine_owner;

-- PostgreSQL exige CREATE temporal en el schema para cambiar propietarios.
-- La instalación se ejecuta como propietario de objetos o superusuario controlado.
GRANT CREATE ON SCHEMA public TO platform_routine_owner;
ALTER PROCEDURE public.pr_register_tenant(VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_update_tenant_status(UUID, VARCHAR, UUID, TEXT)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_create_tenant_invitation(UUID, VARCHAR, BYTEA, UUID, TIMESTAMPTZ, UUID)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_revoke_tenant_invitation(UUID, UUID)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_accept_tenant_invitation(UUID, BYTEA, UUID, UUID)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_assign_tenant_role(UUID, UUID, UUID, UUID)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_revoke_tenant_role(UUID, UUID, UUID, BOOLEAN)
    OWNER TO platform_routine_owner;
ALTER PROCEDURE public.pr_revoke_tenant_membership(UUID, UUID)
    OWNER TO platform_routine_owner;
REVOKE CREATE ON SCHEMA public FROM platform_routine_owner;

-- API general: operaciones de tenant, membresías e invitaciones.
DO $runtime_permissions$
DECLARE
    v_routine RECORD;
BEGIN
    FOR v_routine IN
        SELECT p.oid::regprocedure AS signature
        FROM pg_catalog.pg_proc AS p
        JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'p'
          AND p.proname = ANY (ARRAY[
              'pr_register_tenant',
              'pr_create_tenant_invitation',
              'pr_revoke_tenant_invitation',
              'pr_accept_tenant_invitation',
              'pr_assign_tenant_role',
              'pr_revoke_tenant_role',
              'pr_revoke_tenant_membership'
          ])
    LOOP
        EXECUTE format('REVOKE ALL ON PROCEDURE %s FROM PUBLIC', v_routine.signature);
        EXECUTE format('GRANT EXECUTE ON PROCEDURE %s TO platform_runtime', v_routine.signature);
    END LOOP;
END;
$runtime_permissions$;

-- Administración global separada del runtime HTTP habitual.
GRANT EXECUTE ON PROCEDURE public.pr_update_tenant_status(UUID, VARCHAR, UUID, TEXT)
    TO platform_admin_runtime;
REVOKE ALL ON PROCEDURE public.pr_update_tenant_status(UUID, VARCHAR, UUID, TEXT)
    FROM PUBLIC, platform_runtime;

-- Worker de expiración de invitaciones.
GRANT EXECUTE ON PROCEDURE public.pr_expire_pending_tenant_invitations(INTEGER, INTEGER)
    TO platform_worker;
REVOKE ALL ON PROCEDURE public.pr_expire_pending_tenant_invitations(INTEGER, INTEGER)
    FROM PUBLIC, platform_runtime, platform_admin_runtime;

COMMIT;

-- Las lecturas directas del plano de control quedan cerradas.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM platform_runtime,platform_admin_runtime,platform_worker;
GRANT CREATE ON SCHEMA public TO platform_routine_owner;
ALTER PROCEDURE public.pr_expire_pending_tenant_invitations(integer,integer) OWNER TO platform_routine_owner;
REVOKE CREATE ON SCHEMA public FROM platform_routine_owner;
REVOKE EXECUTE ON PROCEDURE public.pr_register_tenant(varchar,varchar,uuid,uuid,varchar,varchar,varchar,varchar,varchar,uuid) FROM platform_runtime;
GRANT EXECUTE ON PROCEDURE public.pr_register_tenant(varchar,varchar,uuid,uuid,varchar,varchar,varchar,varchar,varchar,uuid) TO platform_admin_runtime;
GRANT SELECT, INSERT ON public.usage_events TO platform_routine_owner;
GRANT CREATE ON SCHEMA public TO platform_routine_owner;
ALTER PROCEDURE public.pr_record_usage_event(uuid,uuid,numeric,timestamptz,text,text,jsonb,uuid,uuid) OWNER TO platform_routine_owner;
REVOKE CREATE ON SCHEMA public FROM platform_routine_owner;
REVOKE ALL ON PROCEDURE public.pr_record_usage_event(uuid,uuid,numeric,timestamptz,text,text,jsonb,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE public.pr_record_usage_event(uuid,uuid,numeric,timestamptz,text,text,jsonb,uuid,uuid) TO platform_worker;
