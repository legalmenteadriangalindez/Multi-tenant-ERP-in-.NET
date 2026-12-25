-- Línea base de permisos del tenant_owner.
-- Los permission_code son parte de la política de permisos del producto y deben mantenerse estables.
BEGIN;

WITH permission_seed(scope, permission_code, name, description, resource, action) AS (
    VALUES
      ('tenant', 'tenant.profile.read', 'Consultar perfil del tenant', 'Consultar datos generales del tenant.', 'tenant.profile', 'read'),
      ('tenant', 'tenant.profile.update', 'Actualizar perfil del tenant', 'Actualizar datos generales del tenant.', 'tenant.profile', 'update'),
      ('tenant', 'tenant.members.read', 'Consultar miembros', 'Consultar miembros del tenant.', 'tenant.members', 'read'),
      ('tenant', 'tenant.members.invite', 'Invitar miembros', 'Crear invitaciones para miembros.', 'tenant.members', 'invite'),
      ('tenant', 'tenant.members.manage', 'Administrar miembros', 'Revocar membresías y administrar miembros.', 'tenant.members', 'manage'),
      ('tenant', 'tenant.roles.read', 'Consultar roles', 'Consultar roles y permisos del tenant.', 'tenant.roles', 'read'),
      ('tenant', 'tenant.roles.assign', 'Asignar roles', 'Asignar y revocar roles de miembros.', 'tenant.roles', 'assign'),
      ('tenant', 'tenant.domains.read', 'Consultar dominios', 'Consultar dominios asociados al tenant.', 'tenant.domains', 'read'),
      ('tenant', 'tenant.domains.manage', 'Administrar dominios', 'Administrar dominios y su verificación.', 'tenant.domains', 'manage'),
      ('tenant', 'tenant.modules.read', 'Consultar módulos', 'Consultar módulos habilitados.', 'tenant.modules', 'read'),
      ('tenant', 'tenant.subscription.read', 'Consultar suscripción', 'Consultar la suscripción del tenant.', 'tenant.subscription', 'read'),
      ('tenant', 'tenant.billing.read', 'Consultar facturación', 'Consultar facturas y pagos SaaS.', 'tenant.billing', 'read'),
      ('tenant', 'tenant.settings.read', 'Consultar configuración', 'Consultar configuración del tenant.', 'tenant.settings', 'read'),
      ('tenant', 'tenant.settings.update', 'Actualizar configuración', 'Actualizar configuración del tenant.', 'tenant.settings', 'update'),
      ('tenant', 'tenant.integrations.read', 'Consultar integraciones', 'Consultar integraciones del tenant.', 'tenant.integrations', 'read'),
      ('tenant', 'tenant.integrations.manage', 'Administrar integraciones', 'Administrar integraciones del tenant.', 'tenant.integrations', 'manage'),
      ('tenant', 'tenant.api_keys.read', 'Consultar API keys', 'Consultar API keys y sus estados.', 'tenant.api_keys', 'read'),
      ('tenant', 'tenant.api_keys.manage', 'Administrar API keys', 'Crear, rotar y revocar API keys.', 'tenant.api_keys', 'manage'),
      ('tenant', 'tenant.audit.read', 'Consultar auditoría', 'Consultar eventos de auditoría del tenant.', 'tenant.audit', 'read'),
      ('tenant', 'tenant.notifications.read', 'Consultar notificaciones', 'Consultar notificaciones del tenant.', 'tenant.notifications', 'read')
)
INSERT INTO public.permissions(scope, permission_code, name, description, resource, action)
SELECT scope, permission_code, name, description, resource, action
FROM permission_seed
ON CONFLICT (scope, permission_code) DO NOTHING;

-- Falla de forma explícita si un código preexistente tiene una definición distinta.
DO $validate_permission_seed$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.permissions p
        JOIN (VALUES
          ('tenant.profile.read', 'tenant.profile', 'read'),
          ('tenant.profile.update', 'tenant.profile', 'update'),
          ('tenant.members.read', 'tenant.members', 'read'),
          ('tenant.members.invite', 'tenant.members', 'invite'),
          ('tenant.members.manage', 'tenant.members', 'manage'),
          ('tenant.roles.read', 'tenant.roles', 'read'),
          ('tenant.roles.assign', 'tenant.roles', 'assign'),
          ('tenant.domains.read', 'tenant.domains', 'read'),
          ('tenant.domains.manage', 'tenant.domains', 'manage'),
          ('tenant.modules.read', 'tenant.modules', 'read'),
          ('tenant.subscription.read', 'tenant.subscription', 'read'),
          ('tenant.billing.read', 'tenant.billing', 'read'),
          ('tenant.settings.read', 'tenant.settings', 'read'),
          ('tenant.settings.update', 'tenant.settings', 'update'),
          ('tenant.integrations.read', 'tenant.integrations', 'read'),
          ('tenant.integrations.manage', 'tenant.integrations', 'manage'),
          ('tenant.api_keys.read', 'tenant.api_keys', 'read'),
          ('tenant.api_keys.manage', 'tenant.api_keys', 'manage'),
          ('tenant.audit.read', 'tenant.audit', 'read'),
          ('tenant.notifications.read', 'tenant.notifications', 'read')
        ) AS expected(permission_code, resource, action)
          ON expected.permission_code = p.permission_code
        WHERE p.scope = 'tenant'
          AND (p.resource, p.action) IS DISTINCT FROM (expected.resource, expected.action)
    ) THEN
        RAISE EXCEPTION 'Los permission_code existentes de tenant_owner tienen resource/action incompatibles.';
    END IF;
END;
$validate_permission_seed$;

INSERT INTO public.role_permissions(role_id, role_scope, permission_id, permission_scope)
SELECT r.id, r.scope, p.id, p.scope
FROM public.roles r
JOIN public.permissions p ON p.scope = 'tenant'
WHERE r.scope = 'tenant'
  AND r.role_code = 'tenant_owner'
  AND r.is_system = TRUE
  AND p.permission_code IN (
      'tenant.profile.read', 'tenant.profile.update',
      'tenant.members.read', 'tenant.members.invite', 'tenant.members.manage',
      'tenant.roles.read', 'tenant.roles.assign',
      'tenant.domains.read', 'tenant.domains.manage',
      'tenant.modules.read', 'tenant.subscription.read', 'tenant.billing.read',
      'tenant.settings.read', 'tenant.settings.update',
      'tenant.integrations.read', 'tenant.integrations.manage',
      'tenant.api_keys.read', 'tenant.api_keys.manage',
      'tenant.audit.read', 'tenant.notifications.read'
  )
ON CONFLICT (role_id, permission_id) DO NOTHING;

COMMIT;

