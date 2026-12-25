# PLATFORM_DB

Plano de control SaaS. DDL canónico en `01_schema/01_tables/001_platform_db_schema.sql`; el archivo contiene el esquema consolidado, incluidas tablas, constraints, índices, helpers y triggers.

Instalación: ejecutar primero `../00_cluster/01_roles.sql` y `../00_cluster/02_create_databases.psql` desde la raíz `database/`; luego `05_install/install.psql` desde una sesión psql con acceso a la base. El instalador valida que `platform_db` esté vacía antes de crear objetos.

Incluye nueve procedimientos de tenant/membresía/invitación, seed `tenant_owner` y validadores estructurales. El DDL también declara suscripciones, billing, pagos, módulos y provisioning, pero sus workflows completos no están implementados. No hay RLS en esta versión; ver `../docs/decisions.md`.
