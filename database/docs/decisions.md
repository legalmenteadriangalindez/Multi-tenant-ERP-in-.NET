# Decisiones y límites de seguridad

## Decisiones aplicadas

1. Se mantienen dos bases PostgreSQL independientes y no se agregan FK entre ellas. `tenant_id` y los identificadores globales conservan su carácter de referencias externas.
2. Se conservan los nombres `sp_*` existentes y sus firmas SQL, porque el handoff no contiene el consumidor que permitiría validar un renombrado seguro.
3. El bootstrap define propietarios `NOLOGIN` (`platform_db_owner`, `erp_shared_db_owner`), un grupo `database_migrator` y roles runtime/owner de rutinas. Las cuentas LOGIN y secretos quedan fuera del repositorio.
4. La instalación normal crea bases ausentes y falla si encuentra objetos de aplicación. No contiene un reset destructivo.
5. ERP conserva el aislamiento RLS por `tenant_id` con el GUC transaccional `app.tenant_id`. Ese GUC es contexto suministrado por el backend confiable, no autenticación criptográfica.
6. No se agregan reglas transaccionales que no estén respaldadas por el handoff. Se mantienen explícitos los vacíos de negocio.

## Decisiones abiertas que bloquean el cierre

- **Ámbito de empresa:** `assert_company_scope` comprueba pertenencia de la empresa al tenant; no prueba que el actor esté asignado a esa empresa. Deben definirse fuente de identidad del actor, asignaciones vigentes, alcance global/empresa/sucursal y comportamiento de `company_id` nulo. Hasta entonces, el tenant RLS no garantiza aislamiento entre empresas del mismo tenant.
- **PLATFORM_DB:** no se aplica RLS. Los grants y filtros dependen de un backend de confianza. Se debe decidir si eso es aceptable o si se requieren rutinas/contexto y políticas por tabla; las 34 tablas sin `tenant_id` requieren clasificación explícita antes de políticas uniformes.
- **Operación ERP:** faltan definiciones funcionales sobre costeo, stock negativo, reservas, numeración, impuestos/retenciones, monedas/redondeos, pagos/aplicaciones, aprobaciones y cierres. La lista detallada está en `pending-business-rules.md`.
- **Rutinas SaaS:** el DDL existe para módulos, suscripciones, facturación, pagos, aprovisionamiento y medición, pero no representa por sí mismo workflows completos.
- **Propiedad y ejecución:** el bootstrap y el instalador se revisaron estáticamente. El ownership real, `SET ROLE`, permisos y comportamiento de extensiones deben comprobarse al ejecutar en PostgreSQL.

Estas decisiones no se deben cerrar por inferencia del esquema solamente.
