# Arquitectura de bases de datos

## Límites

- `platform_db`: plano de control SaaS, identidad global, tenants, membresías, roles globales, suscripciones, facturación de plataforma y aprovisionamiento.
- `erp_shared_db`: datos operativos de empresas, catálogos, terceros, ventas, compras, inventario, cartera, tesorería, contabilidad y documentos.

Son bases independientes. `tenant_id` se correlaciona entre servicios, pero no se crea una FK entre bases.

## Organización de código

Las carpetas por módulo solo organizan scripts y rutinas. No implican un schema PostgreSQL distinto. Cada base conserva su propio instalador, permisos, pruebas y ciclo de migraciones.

## Fuente de verdad

Los scripts canónicos se encuentran bajo la estructura numerada de cada base. Los archivos antiguos/consolidados se guardan en `08_docs/legacy_source/` y nunca deben incluirse en instaladores.
