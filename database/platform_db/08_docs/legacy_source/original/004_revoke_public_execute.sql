-- ============================================================================
-- PLATFORM_DB | PRIVILEGIOS DE PROCEDIMIENTOS
-- Ejecutar después de crear los nueve procedimientos.
-- ============================================================================

BEGIN;

REVOKE ALL ON PROCEDURE public.sp_register_tenant(
    VARCHAR, VARCHAR, UUID, UUID, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, UUID
) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_update_tenant_status(UUID, VARCHAR, UUID, TEXT) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_create_tenant_invitation(UUID, VARCHAR, BYTEA, UUID, TIMESTAMPTZ, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_invitation(UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_expire_pending_tenant_invitations(INTEGER, INTEGER) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_accept_tenant_invitation(UUID, BYTEA, UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_assign_tenant_role(UUID, UUID, UUID, UUID) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_role(UUID, UUID, UUID, BOOLEAN) FROM PUBLIC;
REVOKE ALL ON PROCEDURE public.sp_revoke_tenant_membership(UUID, UUID) FROM PUBLIC;

COMMIT;
