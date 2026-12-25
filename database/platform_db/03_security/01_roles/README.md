# Roles de PLATFORM_DB

Los roles globales se crean en `00_cluster/01_roles.sql` como grupos `NOLOGIN`. `platform_runtime` es el acceso general; `platform_admin_runtime` hereda el runtime y recibe la operación global de cambio de estado; `platform_worker` se reserva para jobs. `platform_routine_owner` es propietario de rutinas `SECURITY DEFINER` y no se debe asignar a cuentas de aplicación.

Crear las cuentas LOGIN y administrar sus secretos fuera del paquete.
