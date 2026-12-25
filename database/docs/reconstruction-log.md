# Registro de reconstrucción

## Fuentes

Se utilizó `01_SOURCE/database.zip` y los inventarios/decisiones de `DATABASE_RECONSTRUCTION_PHASE1.zip` del handoff. Los ZIP de entrada y sus copias históricas no se incluyen en el entregable.

## Cambios del paquete

- Se conservó el DDL canónico activo y se eliminaron copias idénticas/obsoletas no invocadas, incluidos un esquema de plataforma anterior, el soporte ERP duplicado, seeds/validadores redundantes y un validador antiguo mal formado.
- Se retiró del árbol de instalación la carpeta histórica `legacy_source` y el preflight ERP que indicaba erróneamente que faltaba el DDL de 139 tablas.
- Se consolidaron rutas de instalador bajo `05_install/` y validadores bajo el `tests/` raíz; se reescribieron los `\ir` para apuntar a archivos existentes.
- Se añadió bootstrap de roles/ownership, creación de bases con owner dedicado y preflight que aborta sobre bases con objetos de aplicación.
- Se actualizaron README e informes para diferenciar inventario estático, cobertura existente, vacíos de negocio y pruebas PostgreSQL no ejecutadas.
- Se mantuvieron los nombres y firmas de rutinas existentes. No se agregaron workflows de negocio inferidos.

## Límite de la reconstrucción

No se fabricaron reglas fiscales, financieras, de costeo o autorización empresarial que no estaban en el handoff. Sus impactos y decisiones necesarias están en `pending-business-rules.md` y `decisions.md`.
## Reconstrucción y consolidación

Se conservó el DDL canónico activo. Se quitaron copias idénticas/obsoletas no invocadas, scripts de roles y grants antiguos sin incluir por instaladores, validadores redundantes y un validador antiguo mal formado. Los dos runners de integración permanecen como entrypoints opcionales documentados.
