# Estado de reconstrucción

## Implementado en el paquete

- Fuentes canónicas para el DDL de `platform_db` y `erp_shared_db`; se retiraron duplicados, scripts históricos en rutas activas y un validador antiguo mal formado.
- Instaladores que separan bootstrap del clúster, ownership de base y DDL de cada base.
- Preflight que rechaza bases con objetos de aplicación existentes; no hay borrado automático.
- Roles grupales `NOLOGIN` con privilegios de superusuario/creación/BYPASSRLS deshabilitados. El runtime no recibe DML directo en ERP.
- RLS por tenant en las 139 tablas ERP con `tenant_id`, según el SQL existente.
- Seeds de rol y permisos `tenant_owner` para plataforma; no hay seeds de negocio universales en ERP.
- Validadores estructurales y smoke/integration tests disponibles en `tests/`.
- Diccionario de columnas e inventarios de tablas/relaciones estáticos.

## Inventario de referencia

| Base | Tablas | Columnas | FK | Procedimientos de aplicación | Funciones de consulta |
|---|---:|---:|---:|---:|---:|
| `platform_db` | 63 | 569 | 94 | 9 | 0 |
| `erp_shared_db` | 139 | 2.006 | 309 | 18 | 21 |

Los números proceden de extracción estática del SQL fuente; no son conteos consultados desde PostgreSQL. Hay funciones helper/trigger adicionales a las funciones de consulta indicadas.

## No completado

- Workflows de negocio transaccionales completos para ventas, compras, inventario, cartera, cuentas por pagar, tesorería, contabilidad y documentos electrónicos.
- Cobertura de escritura/lectura para módulos de suscripción, cobro, pagos, aprovisionamiento, medición y webhooks en plataforma.
- Autorización SQL por empresa dentro de un tenant ERP.
- Decisión y pruebas de seguridad para `platform_db`, que no aplica RLS en el esquema fuente.
- Instalación, validadores, permisos, RLS y workflows ejecutados contra un PostgreSQL real.

Por esos puntos, el resultado es un paquete de reconstrucción revisable, pero no una certificación de modelado final ni un paquete listo para producción.
