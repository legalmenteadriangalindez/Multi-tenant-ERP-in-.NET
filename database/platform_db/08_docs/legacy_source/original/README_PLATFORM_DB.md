# PLATFORM_DB — scripts de creación

## Archivos

- `00_create_platform_db.sql`: crea la base vacía `platform_db`.
- `01_platform_db_schema.sql`: crea sus tablas, atributos, claves, restricciones, índices, triggers y comentarios.
- `02_validate_platform_db.sql`: consultas para comprobar el resultado.

## Orden de ejecución

### Opción A: psql

Ejecutar desde la terminal:

```bash
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f 00_create_platform_db.sql
psql -U postgres -d platform_db -v ON_ERROR_STOP=1 -f 01_platform_db_schema.sql
psql -U postgres -d platform_db -v ON_ERROR_STOP=1 -f 02_validate_platform_db.sql
```

Si el servidor no usa el usuario `postgres`, sustituirlo por el usuario administrador correspondiente. El primer archivo falla deliberadamente si `platform_db` ya existe: no elimina ni sobrescribe una base existente.

### Opción B: pgAdmin

1. Conectarse a la base administrativa `postgres`.
2. Abrir Query Tool, ejecutar el contenido de `00_create_platform_db.sql` y actualizar el árbol de bases de datos.
3. Conectarse a `platform_db`.
4. Abrir Query Tool y ejecutar `01_platform_db_schema.sql` completo.
5. Ejecutar `02_validate_platform_db.sql` para revisar tablas y claves foráneas.

No se debe ejecutar el segundo archivo conectado a `postgres`: el comentario `COMMENT ON DATABASE platform_db` y el esquema deben aplicarse sobre la base creada.

## Cobertura del modelo

El diagrama inicial `PLATFORM_DB_modelo_inicial.drawio` contiene 60 tablas conceptuales. El script mantiene las 60 y añade tres tablas justificadas por normalización:

- `api_key_permissions`: relación N:M entre API keys y permisos, sin guardar listas de permisos en texto o JSON.
- `saas_payment_allocations`: relación N:M entre pagos SaaS y facturas SaaS.
- `webhook_events`: separa el evento/payload del intento de entrega, evitando duplicar el payload en cada reintento.

Total del script: **63 tablas**, **94 claves foráneas** y **112 índices explícitos** (además de los índices creados por PK, UNIQUE y la restricción EXCLUDE).

## Decisiones estructurales

1. Los identificadores globales (`tenants`, `users`, módulos y otros objetos del plano de control) usan UUID generado por PostgreSQL. El UUID del tenant será el mismo valor referenciado como `tenant_id` en `ERP_SHARED_DB`, pero no se crea una FK entre bases independientes.
2. La identidad (`users`) es global. La relación entre una persona y una organización SaaS se representa por `tenant_memberships`.
3. `roles` y `permissions` son catálogos globales con un atributo `scope` (`platform` o `tenant`). La asignación por plataforma y por tenant se separa en tablas distintas. Los roles personalizados definidos por cada tenant no están incluidos en esta primera versión.
4. `module_versions` pertenece a un módulo. `tenant_module_installations` valida que la versión seleccionada pertenezca al módulo instalado mediante FK compuesta.
5. Planes y precios son versionados. `plan_prices` impide solapamientos de vigencia para la misma versión, moneda e intervalo mediante una restricción `EXCLUDE`.
6. `saas_invoices` representa exclusivamente la facturación del proveedor del ERP al tenant. No representa las facturas comerciales de `ERP_SHARED_DB`.
7. `data_stores` conserva metadatos de conexión y una referencia externa `connection_secret_ref`; nunca almacena contraseñas ni cadenas de conexión con credenciales.
8. Las asignaciones de base de datos se resuelven internamente usando el tenant autenticado. El cliente HTTP no debe elegir libremente `data_store_id` ni un nombre de base de datos.
9. `usage_period_aggregates` es una [EXCEPCIÓN CONTROLADA]: datos agregados derivados de `usage_events`; debe definirse un proceso de cálculo y reconciliación.
10. Los `JSONB` se reservan para payloads/eventos, configuración flexible e información semiestructurada. No sustituyen tablas puente ni relaciones que necesiten FKs.

## Política de claves y borrado

- Todas las PK son `UUID PRIMARY KEY` con `DEFAULT gen_random_uuid()`.
- Las FKs llevan `ON UPDATE RESTRICT` explícito.
- Se usa `ON DELETE RESTRICT` para entidades de negocio, facturación, suscripciones, auditoría y registros históricos.
- Se usa `ON DELETE CASCADE` únicamente en datos de autenticación subordinados a `users` (correos, autenticadores, identidades externas, sesiones, MFA y códigos de recuperación). Revisar esta política frente a retención y privacidad antes de producción.
- Cada FK tiene índice de soporte; las relaciones N:M tienen PK compuesta o una UNIQUE equivalente.

## Supuestos que deben validarse

- Los roles tenant del catálogo son roles reutilizables/globales. Si cada tenant necesita crear roles propios, se debe añadir `tenant_id` a `roles` y ajustar las FKs de `role_permissions` y `tenant_role_assignments` para comprobar la pertenencia al mismo tenant.
- Cada tenant tiene como máximo una suscripción en estados `trialing`, `active`, `past_due` o `paused`; la regla se aplica mediante índice único parcial.
- `tenant_database_assignments` admite una asignación activa por tenant y propósito (y por módulo si es una extensión). La exclusividad de una base dedicada para un solo tenant debe validarse en el servicio de aprovisionamiento o mediante un trigger adicional.
- Los importes de facturas y las sumas de asignaciones/reembolsos requieren validación transaccional o un trigger diferido: un `CHECK` por fila no puede validar la suma de otras filas.
- Los estados de membresías, invitaciones, suscripciones y entregas son catálogos iniciales. Deben ajustarse al flujo real de negocio.
- La retención legal de sesiones, auditoría, eventos de seguridad, facturas y datos personales está pendiente de política.

## Requisitos y advertencias

- El script está preparado para PostgreSQL 15 o superior.
- `btree_gist` se instala para poder declarar la restricción de exclusión temporal de `plan_prices`. El usuario de base de datos necesita permiso para instalar esa extensión; en un servicio administrado se debe verificar su disponibilidad.
- El script crea una base desde cero. No es una migración idempotente para una base existente.
- No habilita RLS automáticamente: primero deben definirse los roles SQL de aplicación/administración y el contexto de tenant establecido por transacción. Habilitar RLS sin configurar ese flujo puede bloquear operaciones legítimas del plano de control.
- La aplicación debe asignar un `tenant_id` a partir del contexto autenticado, nunca confiar en un `tenant_id` libre enviado por el cliente.
- Las claves, tokens, contraseñas y secretos deben llegar como hashes o referencias seguras, según el campo. No persistir secretos en texto plano.

## Estado de validación

Se realizó una revisión estática del DDL: tablas esperadas, relaciones, claves candidatas, índices de FK y reglas de integridad. No se ejecutó sobre un servidor PostgreSQL real en este entorno; antes de producción debe probarse en una instancia desechable con la misma versión/extensiones del servidor destino.
