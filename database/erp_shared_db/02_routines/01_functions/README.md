# Query functions

Las funciones `fn_read_*`, `fn_list_*` y `fn_search_*` son consultas de solo lectura con `SECURITY INVOKER`, `search_path` fijo y validación del contexto del tenant. Las funciones se exponen a `erp_runtime` mediante allowlist en `03_security/02_grants`.
