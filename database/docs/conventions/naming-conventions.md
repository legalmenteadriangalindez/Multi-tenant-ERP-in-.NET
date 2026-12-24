# Convenciones de nombres SQL

- Carpetas y archivos: `snake_case`.
- Tablas y columnas: `snake_case`, nombres de negocio en plural para tablas.
- Claves: `pk_`, `fk_`, `uq_`, `ck_`, `ex_`; índices: `idx_`.
- Funciones de consulta nuevas: `fn_read_<entity>_by_id`, `fn_list_<entities>`, `fn_search_<entities>`.
- Procedimientos de comando nuevos: `pr_create_<entity>`, `pr_update_<entity>`, `pr_delete_<entity>`, `pr_activate_<entity>`, `pr_deactivate_<entity>`, `pr_cancel_<entity>`, etc.
- Funciones de trigger: `fn_trg_<table>_<purpose>`. Triggers: `trg_<table>_<event>`.
- Cada rutina nueva debe tener su archivo individual, ubicado en `02_routines/<tipo>/<modulo>/<entidad>/`.
- La operación debe existir en las reglas del negocio: no generar CRUD artificial. Por ejemplo, documentos publicados se cancelan/revierten; no se eliminan físicamente.
- Las rutinas ya publicadas conservan el nombre y firma actuales (`sp_` incluido) hasta revisar y actualizar todos sus consumidores. No se renombra solo el archivo porque debe coincidir con el objeto SQL.
