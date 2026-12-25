# Grants de ERP_SHARED_DB

El script `001_grant_erp_runtime_routines.sql` centraliza ACL de rutinas. Revoca `EXECUTE` a `PUBLIC`, asigna los 18 procedimientos de escritura al propietario NOLOGIN `erp_routine_owner`, concede su ejecución a `erp_runtime` y expone únicamente funciones de consulta/helpers al runtime.

`erp_runtime` no recibe INSERT, UPDATE ni DELETE directos sobre tablas. Para añadir una nueva operación de escritura:

1. Crear el procedimiento con `SECURITY DEFINER` y `search_path` fijo.
2. Validar `app.tenant_id` dentro de la rutina.
3. Añadir solamente los privilegios de tabla/columna necesarios a `erp_routine_owner`.
4. Incluir la rutina en el bloque de ownership y EXECUTE.
5. Añadir una prueba positiva y una negativa.
6. Actualizar el inventario de rutinas y los validadores.

No conceder `EXECUTE` indiscriminadamente sobre todas las funciones de `public`; las funciones de trigger no deben exponerse como API.
