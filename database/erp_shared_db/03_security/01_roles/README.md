# Roles de ERP_SHARED_DB

Los roles globales se crean en `00_cluster/01_roles.sql` como grupos `NOLOGIN`. `erp_runtime` solo recibe lectura y ejecución autorizada. `erp_routine_owner` es `NOLOGIN`, `NOINHERIT`, no tiene `BYPASSRLS` y es propietario de rutinas de escritura/trigger concretas; no es propietario de tablas.

Crear cuentas LOGIN por fuera del paquete. No conceder `erp_routine_owner` a una cuenta LOGIN.
