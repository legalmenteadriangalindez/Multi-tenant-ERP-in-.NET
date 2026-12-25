# ERP_SHARED_DB

Base operativa multi-tenant del ERP. La secuencia canónica del esquema es: tablas, relaciones/FK, integridad complementaria y soporte de rutinas, invocada por `05_install/install_schema.psql`.

Incluye 139 tablas, 309 FK y RLS por `tenant_id` según extracción estática. Hay 18 procedimientos para organización, catálogos y terceros, y 21 funciones de consulta. No hay seeds universales de negocio.

El RLS aplica aislamiento de tenant con `app.tenant_id`. El GUC depende de una conexión/backend confiable y no demuestra la identidad del actor. El SQL no verifica de forma suficiente la asignación de actor a `company_id`; por eso no se certifica aislamiento entre empresas del mismo tenant. Los workflows transaccionales mayores y sus reglas siguen pendientes; ver `../docs/pending-business-rules.md`.
