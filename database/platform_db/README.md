# PLATFORM_DB

## Responsabilidad

Base del plano de control SaaS: identidad global, tenants, membresías, roles, módulos, suscripciones, facturación SaaS, aprovisionamiento, consumo, auditoría e integraciones.

`PLATFORM_DB` y `ERP_SHARED_DB` son bases independientes. No existen ni deben crearse claves foráneas entre ellas. `tenant_id` es un identificador de correlación validado por los servicios de aplicación.

## Estructura

- `00_database`: creación idempotente de la base.
- `01_schema`: esquema inicial. El DDL original contiene en un único archivo tablas, restricciones, índices, funciones y triggers; se conserva unido para no alterar el orden ni las dependencias.
- `02_routines`: procedimientos existentes organizados por módulo y caso de uso.
- `03_security`: revocación de permisos públicos y plantilla de concesiones.
- `04_seed`: datos de referencia.
- `05_migrations`: cambios incrementales posteriores al baseline.
- `06_tests`: validación de esquema, reglas y seguridad.
- `07_scripts`: instaladores, validación y mantenimiento.
- `08_docs`: diccionario, diagramas, decisiones y fuentes históricas.

## Instalación inicial

Desde la carpeta `database/platform_db`:

```powershell
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f .\07_scripts\install.psql
```

El instalador crea la base si no existe, carga el esquema, los nueve procedimientos modulares, la revocación de ejecución pública y el seed `tenant_owner`. No elimina una base existente.

## Convención de rutinas

Las rutinas existentes conservan sus nombres y firmas `sp_` por compatibilidad con consumidores no incluidos en este archivo ZIP. No se deben renombrar a `pr_` sin revisar primero `src/`, pruebas y despliegues. Para rutinas nuevas se recomienda `pr_<operacion>_<entidad>` para comandos (`CREATE`, `UPDATE`, `CANCEL`, `ACTIVATE`, etc.) y `fn_<operacion>_<entidad>` para consultas (`READ`, `LIST`, `SEARCH`).

## Límites

El archivo de esquema no se descompone automáticamente porque integra funciones, triggers, índices y restricciones. La separación requiere una migración controlada y pruebas en PostgreSQL. La validación estructural se ejecuta con `07_scripts/validate.psql`. Las pruebas transaccionales se ejecutan por separado con `07_scripts/test_integration.psql` y solo en una base desechable.
