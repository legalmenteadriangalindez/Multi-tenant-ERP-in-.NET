# PLATFORM_DB — procedimientos almacenados

## Primera entrega: tenancy, invitaciones y acceso

### Estructura

```text
database/platform/
├── procedures/
│   └── 001_tenant_identity_access.sql
├── seeds/
│   └── 001_tenant_owner_role.sql
├── tests/
│   └── 001_validate_tenant_identity_access.sql
└── README_PROCEDURES.md
```

### Requisito previo

- Ejecutar el esquema base `01_platform_db_schema.sql` en `platform_db`.
- Ejecutar `seeds/001_tenant_owner_role.sql` para crear el rol activo `tenant_owner`. Este seed no asigna permisos; eso requiere definir `permissions` y `role_permissions`.
- Tener los usuarios creados y sus correos verificados en `users` y `user_email_addresses` cuando se acepten invitaciones.

## Procedimientos incluidos

1. `sp_register_tenant`: crea el tenant en estado `pending`, la membresía activa del creador, su rol inicial, el historial de estado y un evento de auditoría. Puede registrar un dominio primario pendiente de verificación.
2. `sp_update_tenant_status`: valida transiciones, bloquea la fila del tenant y registra historial y auditoría.
3. `sp_create_tenant_invitation`: crea invitaciones; recibe un hash de token y deja el envío del correo a Node.js.
4. `sp_revoke_tenant_invitation`: revoca una invitación pendiente.
5. `sp_expire_pending_tenant_invitations`: expira invitaciones vencidas en lotes usando `SKIP LOCKED`; se invoca desde un worker.
6. `sp_accept_tenant_invitation`: valida el hash del token, su vigencia y que el usuario tenga verificado el correo invitado. Crea/reactiva su membresía. La asignación de rol es una operación separada porque `tenant_invitations` no tiene `role_id`.
7. `sp_assign_tenant_role`: asigna idempotentemente un rol tenant a una membresía activa.
8. `sp_revoke_tenant_role`: revoca una asignación y devuelve si se efectuó la revocación.
9. `sp_revoke_tenant_membership`: revoca la membresía y elimina sus asignaciones de roles tenant. No revoca sesiones globales del usuario, porque podrían servir para otros tenants.

## Ejecución

Desde PowerShell, en el directorio `database/platform`:

```powershell
psql -U postgres -d platform_db -v ON_ERROR_STOP=1 -f .\seeds\001_tenant_owner_role.sql
psql -U postgres -d platform_db -v ON_ERROR_STOP=1 -f .\procedures\001_tenant_identity_access.sql
psql -U postgres -d platform_db -v ON_ERROR_STOP=1 -f .\tests\001_validate_tenant_identity_access.sql
```

La migración está envuelta en una transacción. Si cualquier definición falla, PostgreSQL revierte el conjunto.

## Reglas de seguridad

- Node.js genera el token de invitación criptográficamente aleatorio y almacena/envía solo el hash a PostgreSQL; el token sin hash no debe guardarse en la base.
- La autenticación, hashing de contraseñas, validación de JWT/OAuth y envío de correos permanecen en Node.js.
- La autorización del actor (por ejemplo, comprobar que quien asigna roles tiene permiso administrativo) debe validarse en el caso de uso de Node.js. Los procedimientos comprueban integridad y estado, no sustituyen la autorización de la aplicación.
- Los procedimientos se revocan de `PUBLIC`. Después de crear el rol de conexión de la aplicación, otorgar `EXECUTE` explícitamente solo sobre las rutinas necesarias.
- Estos procedimientos usan `SECURITY INVOKER`; el rol de runtime necesita los privilegios de tabla requeridos. Para revocar DML directo y permitir solo `EXECUTE`, se debe diseñar una versión `SECURITY DEFINER` propiedad de un rol `NOLOGIN`, con `search_path` fijo y permisos mínimos. No cambiar a `SECURITY DEFINER` sin revisar autorización y escalamiento de privilegios.
- No conceder privilegios de superusuario a la aplicación.

## Decisiones funcionales aplicadas

- El registro crea tenants en estado `pending`; la activación se realiza después de completar la configuración/provisión.
- `cancelled` y `deleted` no pueden reactivarse mediante `sp_update_tenant_status`. Una reactivación comercial debe diseñarse junto con el proceso de nueva suscripción.
- La aceptación de invitación requiere que `user_email_addresses.verified_at` no sea NULL y que coincida con el correo invitado normalizado.
- Si una invitación está vencida, el procedimiento rechaza la aceptación. `sp_expire_pending_tenant_invitations` marca vencimientos en lotes; no se intenta actualizar y luego lanzar una excepción porque eso revertiría la actualización.
- La aceptación no asigna un rol porque el esquema actual no incluye `role_id` en `tenant_invitations`; la asignación se efectúa con `sp_assign_tenant_role`.
- La revocación de una membresía no invalida las sesiones globales. El backend debe comprobar la membresía activa en cada contexto de tenant y no confiar únicamente en claims antiguos de un token.
- No hay idempotencia general para registrar tenant: `tenant_code` único evita duplicados, pero un reintento devuelve conflicto. Para garantizar idempotencia HTTP total conviene añadir una tabla `idempotency_keys` o un registro de solicitudes con clave única.
- Aún debe definirse la protección del último propietario/administrador del tenant antes de permitir revocar ciertos roles o membresías. El código del rol propietario debe estandarizarse antes de automatizar esa regla.

## Próximos grupos

- `002_module_management.sql`: instalación, actualización y desinstalación de módulos.
- `003_subscriptions_entitlements.sql`: suscripciones, plan, capacidad y excepciones.
- `004_database_provisioning.sql`: asignaciones y trabajos de aprovisionamiento.
- `005_saas_billing.sql`: facturas, pagos, asignaciones y reembolsos.
