# Bootstrap de clúster

Ejecutar desde una conexión a una base de mantenimiento (por ejemplo `postgres`) con una cuenta administradora que pueda crear/alterar roles y bases de datos.

`01_roles.sql` crea roles grupales `NOLOGIN` sin contraseñas. `database_migrator` puede asumir los propietarios de base durante la instalación. Las cuentas `LOGIN`, rotación de secretos y membresías de cuentas operativas se configuran fuera del repositorio.

`02_create_databases.psql` crea las bases faltantes con propietario dedicado. Si una base ya existe con otro propietario, falla y requiere corregir ese estado explícitamente. El instalador de cada base también aborta si encuentra objetos de aplicación.

No conceder los roles `*_routine_owner` a cuentas de aplicación. Los roles `*_runtime` no son propietarios ni tienen `BYPASSRLS`.
