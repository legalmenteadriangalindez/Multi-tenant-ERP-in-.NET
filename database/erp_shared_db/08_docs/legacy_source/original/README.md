# ERP_SHARED_DB

Base de datos operativa empresarial. El ZIP original contiene 18 procedimientos de organización, catálogos y terceros. Se conservaron sus nombres y firmas `sp_` por compatibilidad. Cada procedimiento ahora vive en un archivo individual por módulo/entidad.

## Dependencia

Este paquete de procedimientos no contiene el esquema completo de ERP_SHARED_DB. Antes de instalar, construye `erp_shared_db` y ejecuta el paquete `ERP_SHARED_DB_PROFESIONAL` (tablas, relaciones, integridad, RLS y rol runtime), según su documentación. No hay FK entre esta base y PLATFORM_DB.

## Instalación

Desde la carpeta `database/erp_shared_db`, contra una base de instalación controlada:

```powershell
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f .\07_scripts\install.psql
```

El instalador crea la base si no existe y luego carga restricciones y soporte, procedimientos, grants y semillas. `install_schema.psql` vuelve a aplicar el bloque de integridad del paquete; comprueba su idempotencia en una base desechable antes de usarlo. Las pruebas están en `06_tests`; no se ejecutaron sobre una base real.