# PLATFORM_DB

Base para identidad global, tenants, membresías, roles y servicios SaaS. El archivo inicial de esquema se conserva íntegro porque contiene funciones y triggers junto con el DDL y extraerlos podría cambiar dependencias.

## Instalación

```powershell
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f .\07_scripts\install.psql
```

El instalador crea la base si falta, carga el esquema, procedimientos separados por entidad, grants y seed. El template de grants permanece manual y no se ejecuta automáticamente.

## Compatibilidad y duplicados

Se preserva el prefijo `sp_` y las firmas existentes. `08_docs/decisions/source_tenant_identity_procedures.sql` conserva el archivo combinado del ZIP. La versión separada se generó a partir de ese archivo; no se cargan duplicados. Revisa la compatibilidad de las firmas contra la aplicación antes del despliegue.

Las pruebas de `06_tests` son SQL estático/de integración y requieren una base de pruebas. No se ejecutaron contra servidores.