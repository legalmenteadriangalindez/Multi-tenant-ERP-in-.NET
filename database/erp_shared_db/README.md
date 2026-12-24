# ERP_SHARED_DB

## Responsabilidad

Base operativa empresarial multi-tenant: organización, catálogos, terceros y, en su modelo completo, ventas, compras, inventario, cartera, tesorería, contabilidad y documentos. No tiene claves foráneas hacia `PLATFORM_DB`; `tenant_id` es solo un identificador de correlación.

## Alcance real de este ZIP

**Importante:** este ZIP no contiene el DDL completo del esquema de ERP_SHARED_DB. Incluye 18 procedimientos de organización, catálogos y terceros, soporte auxiliar, permisos y pruebas. No incluye en su carpeta activa los DDL de las 139 tablas ni las 309 claves foráneas. El instalador realiza una comprobación previa de tablas y se detiene con un error claro cuando el esquema base no está instalado.

Instale primero el paquete completo de esquema ERP_SHARED_DB que contiene tablas, relaciones, integridad, RLS y configuración de runtime. Después aplique este paquete de procedimientos. No use este ZIP como instalador único desde una base vacía.

## Estructura

- `00_database`: creación idempotente de la base.
- `01_schema`: soporte de restricciones y funciones/triggers auxiliares disponible en este ZIP; no es el esquema completo.
- `02_routines`: procedimientos individuales organizados por módulo y entidad.
- `03_security`: rol grupal runtime y concesiones de ejecución.
- `04_seed`: semillas (no hay datos de referencia incluidos actualmente).
- `05_migrations`: migraciones futuras.
- `06_tests`: validación e integración.
- `07_scripts`: instaladores y mantenimiento.
- `08_docs`: diccionario, diagramas y fuentes históricas.

## Procedimientos disponibles

Hay 18 procedimientos existentes: 6 de organización, 8 de catálogos y 4 de terceros. Son principalmente operaciones de creación y asignación; no se inventan operaciones `UPDATE`, `DELETE`, `ACTIVATE` o `DEACTIVATE` cuando no existen reglas o implementaciones verificadas.

## Convención de nombres y compatibilidad

Los procedimientos existentes conservan sus identificadores `sp_` y sus firmas para no romper consumidores que no están incluidos en este ZIP (por ejemplo, código C#). No renombre rutinas sin revisar `src/`, pruebas y despliegues. Para procedimientos nuevos se recomienda `pr_<operacion>_<entidad>` y para consultas `fn_read_`, `fn_list_` o `fn_search_`.

La estructura de archivos es `módulo/entidad/archivo_de_operación.sql`. El nombre del archivo debe coincidir con el identificador SQL existente.

## Instalación del paquete auxiliar

Desde la carpeta `database/erp_shared_db`, contra un entorno de pruebas:

```powershell
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f .\07_scripts\install.psql
```

El instalador crea la base si no existe, se conecta, verifica que las tablas base existan, aplica el soporte disponible, carga los 18 procedimientos, crea/verifica el rol grupal `erp_runtime`, aplica los GRANT y ejecuta validaciones estructurales. Si la base está vacía, el preflight detiene la ejecución. La prueba transaccional se ejecuta aparte con `07_scripts/test_integration.psql`.

El rol `erp_runtime` es `NOLOGIN`; crea por separado la cuenta de conexión de la aplicación y concédele membresía, luego completa los GRANT DML necesarios y las políticas RLS de acuerdo con el paquete de esquema completo. Las credenciales nunca deben quedar en archivos SQL versionados.

Las pruebas no se han ejecutado contra un servidor PostgreSQL en este proceso. Ejecuta el smoke test únicamente en una base desechable.
