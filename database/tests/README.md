# Suites SQL

Los instaladores llaman los validadores estructurales de `tests/platform_db` y `tests/erp_shared_db`. Los archivos bajo `04_integration` requieren bases desechables y roles LOGIN no privilegiados miembros de los grupos runtime respectivos. No ejecutar las pruebas de RLS bajo superusuario; sus bypasses invalidan el resultado.

Los validadores disponibles no cubren los workflows aún pendientes ni sustituyen pruebas de concurrencia, rollback y aislamiento por empresa.
