# Informe de reorganización de database.zip

## Resultado

Se creó una estructura canónica uniforme para `platform_db` y `erp_shared_db`. Los archivos SQL canónicos se movieron sin modificar el cuerpo de las rutinas existentes, salvo los instaladores y la documentación que se ajustaron para reflejar dependencias reales. Los originales no canónicos se preservaron bajo `08_docs/legacy_source/original/`.

## Inventario de rutinas

- PLATFORM_DB: 9 procedimientos modulares identificados.
- ERP_SHARED_DB: 18 procedimientos modulares identificados.

## Hallazgos importantes

1. PLATFORM_DB tenía el DDL completo duplicado en la raíz y en `01_schema/01_tables`; se seleccionó una copia canónica y se preservó la otra en legacy. El DDL contiene funciones, triggers, índices y restricciones integrados; no se separó de forma automática para no alterar dependencias.
2. PLATFORM_DB tenía bundles consolidados junto a procedimientos individuales. Los individuales son la fuente de instalación; los bundles quedaron archivados y no se cargan.
3. ERP_SHARED_DB tenía bundles de organización, catálogos y terceros duplicando los procedimientos individuales. Se eligieron los 18 archivos individuales como fuente canónica y los bundles se archivaron.
4. ERP_SHARED_DB no incluía en el ZIP el DDL completo de 139 tablas ni las 309 FKs. Su instalador ahora realiza preflight y se detiene con un mensaje explícito si faltan tablas base. No se afirma que este ZIP por sí solo pueda crear ERP_SHARED_DB desde cero.
5. Las rutinas existentes conservan `sp_` y sus firmas. El ZIP no incluye `src/` ni los consumidores C#; por tanto, renombrar objetos a `pr_` no sería seguro. Se documenta `pr_`/`fn_` para nuevas rutinas.
6. Se evitó inventar operaciones CRUD ausentes. ERP_SHARED_DB tiene principalmente create/assign; PLATFORM_DB tiene create/register/update/revoke/accept/expire/assign.

## Instaladores

- PLATFORM_DB: `platform_db/07_scripts/install.psql` crea/usa la base e instala su esquema, rutinas, seguridad y seed.
- ERP_SHARED_DB: `erp_shared_db/07_scripts/install.psql` crea la base si no existe, comprueba el esquema previo, instala soporte, procedimientos, permisos y validaciones. El preflight aborta si faltan tablas. Primero debe instalarse el paquete de esquema completo de ERP_SHARED_DB que no estaba en el ZIP.

## Límite de validación

Se ejecutaron verificaciones estáticas de rutas `\ir`, presencia de archivos y correspondencia de nombres en procedimientos individuales. Las pruebas de integración se dejaron como scripts manuales separados y no se ejecutan dentro de los instaladores. No se ejecutaron scripts SQL en un servidor PostgreSQL ni se probaron consumidores .NET.
