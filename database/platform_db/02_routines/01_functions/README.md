# Functions

Las funciones de soporte y triggers del esquema inicial se conservan dentro del script principal para mantener el orden de creación. Las funciones de consulta nuevas deben utilizar `fn_read_*`, `fn_list_*` o `fn_search_*` y definirse en archivos individuales.
