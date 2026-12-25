# Funciones de triggers

Las funciones de trigger del esquema base se declaran junto a las reglas/relaciones que implementan para mantener el orden de dependencias. Las nuevas funciones deben usar `fn_trg_<table>_<purpose>`, `SECURITY INVOKER` por defecto y `search_path` fijo.

Excepción controlada: `maintain_payment_allocation_totals()` usa `SECURITY DEFINER` para actualizar los acumulados derivados de asignaciones. Su propietario es `erp_routine_owner` (NOLOGIN, NOBYPASSRLS), que recibe UPDATE únicamente sobre las columnas `allocated_amount`; el runtime no recibe EXECUTE ni DML sobre esas columnas.
