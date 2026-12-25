# Instalación

## Requisitos

PostgreSQL 15 o posterior con `btree_gist` y cliente `psql`. La prueba realizada utilizó PostgreSQL 17.12. El bootstrap requiere permisos para crear roles y bases y asignar propietarios. Los nombres de roles están reservados para este paquete.

## Instalación nueva

```powershell
psql -X -v ON_ERROR_STOP=1 -d postgres -f .\database\install_all.psql
```

Los instaladores independientes son `install_platform_db.psql` e `install_erp_shared_db.psql`. Requieren ejecutar primero `00_cluster/03_install/bootstrap.psql` sobre la base de mantenimiento. Cada instalador conecta a su base y comprueba que no contenga objetos de aplicación. Un clúster con roles reservados parcialmente presentes se rechaza.

La instalación de objetos usa `SET ROLE` al propietario de cada base. La cuenta que ejecuta debe poder asumir esos roles. El bootstrap comprueba los propietarios de bases existentes. Un fallo puede dejar objetos ya creados. La recuperación requiere una base nueva o un procedimiento de migración revisado.

## Identidades

Crear las cuentas LOGIN fuera del repositorio y conceder el grupo runtime correspondiente. Vincular cada cuenta con su identidad mediante `authn.principals` en cada base. Cargar solo los códigos de operación autorizados en `authn.permissions`. La membresía ERP debe corresponder a la membresía de plataforma validada.

El administrador debe efectuar este aprovisionamiento mediante un canal seguro. No conceder a runtime acceso de escritura a las tablas de identidad ni membresía en roles propietarios. Los grupos administrativos y worker deben asignarse por separado.

## Pruebas

Los validadores estructurales se ejecutan durante la instalación. Para las pruebas SQL de seguridad en un clúster desechable, conectarse como administrador y ejecutar

```powershell
psql -X -v ON_ERROR_STOP=1 -d postgres -f .\database\tests\run_security.psql
```

Las pruebas de conexiones LOGIN reales de `tests/security/login_tests.js` requieren Node.js y el paquete `pg`. Crean datos y roles de prueba persistentes en el clúster desechable. Consulte `tests/README.md`.
