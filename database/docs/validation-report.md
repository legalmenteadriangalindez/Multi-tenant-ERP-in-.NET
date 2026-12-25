# Informe de validación

## Validaciones estáticas ejecutadas

- Árbol reconstruido: 131 archivos; 87 archivos `.sql`/`.psql` y 16 scripts psql.
- Se recorrieron todas las directivas `\ir` de los scripts psql: 0 rutas inexistentes.
- El cierre del instalador `install_all.psql` alcanza 83 archivos. Junto con los dos runners de integración, los scripts SQL/PSQL existentes están incluidos o son entrypoints opcionales documentados; 0 scripts SQL/PSQL quedaron como copias no invocadas.
- Comparación SHA-256 de los archivos `.sql`/`.psql`: 0 grupos de duplicados exactos.
- Conteos estáticos del DDL: `platform_db` 63 tablas y 94 FK; `erp_shared_db` 139 tablas y 309 FK.
- Triggers declarados: 185 (139 de `updated_at`, 46 de integridad/consistencia). Ver [`trigger-inventory.md`](trigger-inventory.md).
- El ZIP se abrió y extrajo en un directorio de verificación: contiene 131 archivos bajo `database/`, sin prefijo adicional ni `database/database/`.

Estas comprobaciones son sobre archivos y texto SQL. No prueban que PostgreSQL acepte la sintaxis ni que las rutinas se comporten correctamente.

## Pruebas PostgreSQL

No ejecutadas. `psql`, `postgres` y `pg_ctl` no están disponibles. Docker está instalado, pero `docker info` no pudo conectar al engine porque su named pipe no existe en esta sesión. Por tanto no se ejecutaron instalaciones, validadores SQL, pruebas de permisos, RLS, integración, concurrencia ni workflows.

El paquete no se declara instalado/verificado contra PostgreSQL. Los pasos y pruebas que quedan pendientes están detallados en [`pending-business-rules.md`](pending-business-rules.md) y en el README.
