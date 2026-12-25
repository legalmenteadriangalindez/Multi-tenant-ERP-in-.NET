# Arquitectura

## Plataforma

`platform_db` administra identidad global, tenants, membresías, RBAC, catálogo de módulos, planes, suscripciones, facturación SaaS, aprovisionamiento, medición e integraciones. Los procesos disponibles se enumeran en el catálogo de rutinas.

## ERP compartido

`erp_shared_db` almacena organización, catálogos, terceros, impuestos configurables, ventas, compras, inventario, cartera, tesorería, contabilidad y documentos. El modelo de tablas existe para estos dominios. La cobertura de comandos de negocio es parcial.

## Referencias externas

Los UUID de tenant, usuario, membresía y rol de plataforma se utilizan como identificadores externos donde aparecen en ERP. La plataforma conserva la identidad y las asignaciones globales. ERP conserva las empresas y las asignaciones operativas. El aprovisionamiento autorizado debe comprobar las referencias en la base de origen y mantener las vinculaciones de identidad. PostgreSQL no aplica FK entre las dos bases independientes.

## Organización

Los directorios de tablas, restricciones, índices y vistas contienen sus respectivas definiciones. Las funciones de trigger se instalan antes de los triggers. Los comentarios de catálogo se aplican después de crear los objetos que describen. Los archivos de seguridad y semillas se ejecutan al final del instalador.

Las restricciones de exclusión temporales y las reglas de integridad que ya existían se conservan. No se añadieron vistas sin una consulta de consumo definida.
