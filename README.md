# DATABASE_RELEASE_CANDIDATE

Candidato de release para las bases PostgreSQL del ERP. Mantiene dos bases independientes: `platform_db` (plano de control SaaS) y `erp_shared_db` (operación empresarial).

## Instalación de desarrollo desde cero

Desde la raíz del repositorio, en una instancia PostgreSQL de pruebas vacía, ejecutar con una cuenta administradora/migradora autorizada para crear bases y roles:

```powershell
psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f .\database\install_all.psql
```

El instalador crea ambas bases en secuencia. No es una transacción global entre bases. Si una etapa falla, revisar el error y reinstalar en un entorno limpio o aplicar una migración correctiva; no ejecutar `DROP DATABASE` automáticamente. Los scripts iniciales no son migraciones y no deben ejecutarse encima de una instalación existente.

## Roles de ejecución

Los scripts crean roles grupales `NOLOGIN`: `platform_runtime`, `platform_admin_runtime`, `platform_worker`, `platform_routine_owner`, `erp_runtime` y `erp_routine_owner`. Las cuentas LOGIN de servicio deben crearse fuera del repositorio y recibir únicamente la membresía necesaria. Nunca usar `postgres`, propietarios de objetos ni roles `routine_owner` desde la API.

## Estado de preparación

Este paquete integra 63 tablas/94 FK de `PLATFORM_DB` y 139 tablas/309 FK de `ERP_SHARED_DB`. También integra los nueve procedimientos de tenant de plataforma, 18 procedimientos de escritura ERP y 21 funciones de consulta ERP.

**No está certificado para producción todavía.** No se ejecutaron los scripts contra un servidor PostgreSQL real en este entorno. La compatibilidad con .NET no se ha verificado porque el árbol `src/` no fue suministrado. Faltan procedimientos transaccionales para ventas, compras, inventario, cartera, tesorería, contabilidad y documentos. También queda pendiente decidir RLS para el plano de control y completar autorización por empresa en ERP.

Consulta `database/docs/architecture/release-readiness.md` para los bloqueantes y límites conocidos.
