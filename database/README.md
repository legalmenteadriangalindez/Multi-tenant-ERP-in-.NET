# database

Paquete PostgreSQL reconstruido a partir de los DDL y rutinas incluidos en el handoff. Contiene dos bases físicamente independientes: `platform_db` (plano de control SaaS) y `erp_shared_db` (operación ERP). No hay claves foráneas entre bases.

## Estado de modelado

El paquete consolida y organiza el SQL existente y añade un bootstrap de roles, ownership, preflight de bases vacías y rutas de instalación coherentes. El esquema base contiene 63 tablas y 94 FK en `PLATFORM_DB`, y 139 tablas y 309 FK en `ERP_SHARED_DB` según extracción estática.

**Este paquete aún no certifica el objetivo de modelado definitivo.** La fuente no define ni implementa los workflows completos de ventas, compras, inventario, cartera, tesorería, contabilidad y documentos electrónicos, ni los ciclos SaaS completos. Faltan reglas de negocio necesarias para implementarlos sin inventar comportamiento. Además, no se pudo ejecutar PostgreSQL en el entorno de reconstrucción. Ver [pendientes funcionales](docs/pending-business-rules.md) y [validación](docs/validation-report.md).

## Estructura

- `00_cluster/`: roles globales y creación de bases con propietarios dedicados.
- `platform_db/`: DDL, rutinas, seguridad, seeds, instaladores y documentación de `PLATFORM_DB`.
- `erp_shared_db/`: lo equivalente para `ERP_SHARED_DB`.
- `tests/`: validadores y smoke tests SQL disponibles.
- `docs/`: estado, decisiones, pendientes e inventarios estáticos.

## Instalación limpia

Requiere PostgreSQL 15+ y `psql`. Desde un directorio que contiene `database/`, usar una cuenta administrativa controlada con permisos para crear roles y bases de datos:

```powershell
psql -X -v ON_ERROR_STOP=1 -d postgres -f .\database\install_all.psql
```

El proceso crea los roles grupales `NOLOGIN`, crea las bases faltantes y luego instala cada base. Los instaladores abortan si encuentran objetos de aplicación en la base destino. No incluyen `DROP DATABASE` ni credenciales.

Las cuentas `LOGIN` de migración/runtime y sus secretos se administran fuera del paquete. Para ejecutar el instalador con un login de migración, asígnele `database_migrator` desde un canal de administración seguro. Para cada servicio, asigne únicamente el grupo runtime correspondiente; no conceda ningún `*_routine_owner` a cuentas `LOGIN`.

Las pruebas de integración requieren una instancia/base desechable y cuentas `LOGIN` de runtime no privilegiadas. Los instaladores ejecutan validaciones estructurales disponibles, pero estas no sustituyen pruebas funcionales, de RLS o concurrencia.

## Límites

Alcance del paquete: PostgreSQL y SQL. Las capas .NET/C#/Entity Framework y backend quedan fuera. Los ciclos de negocio faltantes están identificados, no implementados. No aplicar este instalador sobre una base persistente: los despliegues existentes requieren una estrategia de migración aparte.

