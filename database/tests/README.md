# Pruebas

Los validadores de cada base se ejecutan durante la instalación. `run_security.psql` ejecuta pruebas SQL con identidad de sesión y revierte sus datos y roles al terminar. Requiere una cuenta superusuario en un clúster desechable recién instalado.

`security/login_tests.js` abre conexiones LOGIN reales y prueba los permisos, el aislamiento y la idempotencia concurrente. Requiere Node.js, el paquete `pg` y conexión administrativa a `platform_db` y `erp_shared_db`. Usa las variables estándar de conexión de PostgreSQL. El script crea roles y datos sintéticos persistentes. Ejecutarlo únicamente en una instancia desechable con bases recién instaladas.

El validador estático se ejecuta con `node tests/validate_package.js` desde el directorio `database/`. Sus resultados no sustituyen las pruebas en PostgreSQL.

Los procesos de ventas, compras, inventario, cartera y contabilidad requieren pruebas adicionales después de aprobar sus políticas. No se ejecutaron pruebas de rendimiento con datos representativos.
