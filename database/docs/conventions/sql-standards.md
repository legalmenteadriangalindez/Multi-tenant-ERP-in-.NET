# Estándares SQL

Motor objetivo: PostgreSQL 15 o superior.

1. Usar `SECURITY INVOKER` por defecto. `SECURITY DEFINER` requiere justificación, `search_path` fijo y permisos mínimos.
2. Calificar objetos con el schema (`public.table_name`) en rutinas privilegiadas.
3. Validar `tenant_id` con el contexto autenticado; no confiar en valores no verificados del cliente.
4. No crear claves foráneas entre `platform_db` y `erp_shared_db`.
5. Mantener integridad referencial compuesta por tenant en las tablas multi-tenant.
6. Preferir restricciones declarativas; usar funciones/triggers solo para reglas agregadas, temporales o transaccionales que no se puedan expresar con un `CHECK`.
7. Usar `\ir` desde scripts `psql`, con rutas relativas al archivo que las incluye.
8. Instalación inicial no equivale a migración. No ejecutar scripts de bootstrap sobre una base con datos sin revisar su efecto.
9. No almacenar secretos ni credenciales en archivos versionados.
10. Las funciones de consulta devuelven resultados mediante `SELECT`; los procedimientos de comando se invocan mediante `CALL`.
