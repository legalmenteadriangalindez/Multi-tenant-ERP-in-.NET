# Seguridad de identidad y alcance

## Identidad verificable

PostgreSQL autentica cada conexión LOGIN. `session_user` identifica esa conexión incluso durante una función `SECURITY DEFINER`. La tabla privada `authn.principals` vincula el nombre LOGIN con el actor, el tenant y la membresía de plataforma. `authn.permissions` autoriza operaciones por nombre de procedimiento. Solo un administrador de aprovisionamiento puede modificar estas tablas.

La aplicación debe utilizar conexiones autenticadas para el actor correspondiente. Una conexión compartida por actores distintos no satisface este modelo. La autenticación de PostgreSQL y la custodia de credenciales se configuran fuera del paquete. Las variables `app.tenant_id` y `app.actor_user_id` carecen de autoridad.

## ERP

Las políticas RLS comparan el tenant con la vinculación de la conexión. Las tablas con empresa o sucursal verifican membresías vigentes y asignaciones de sucursal. Las tablas hijas siguen rutas de FK hacia tablas protegidas. Las tablas sin ruta demostrada quedan cerradas al runtime. La clasificación se encuentra en `table-scope.csv`.

Los almacenes y movimientos que identifican almacén requieren una asignación vigente de almacén y, cuando corresponde, de sucursal. Las transferencias comprueban ambos almacenes. El rol administrativo conserva el límite de tenant.

El rol administrativo de ERP puede operar las empresas del tenant vinculado. Su asignación a un LOGIN requiere una decisión administrativa. Las operaciones de creación de empresa y asignación de membresías requieren este rol y un permiso explícito. Los permisos de cada comando se verifican en la rutina.

Algunas referencias documentales son polimórficas y no tienen FK que identifique el propietario. Su acceso permanece cerrado hasta definir el alcance. La autorización por sucursal se aplica cuando la fila contiene sucursal o existe una ruta protegida hacia ella. Los registros de empresa sin sucursal son visibles para sus miembros de empresa.

## Plataforma

La plataforma cierra la lectura directa de tablas al runtime. Los procedimientos existentes verifican sus reglas de membresía y permisos de tenant. Los comandos globales de administración y mantenimiento se conceden a roles separados. La medición exige una vinculación de tenant y una autorización específica.

## Límites y operación

Los propietarios de bases, roles de migración y superusuarios son administradores de confianza. Los roles de guardia leen únicamente las tablas necesarias para verificar alcance. Los propietarios de rutinas no tienen `BYPASSRLS`. Las funciones privilegiadas fijan `search_path` y restringen ejecución pública.

El administrador debe retirar la vinculación antes de eliminar o reutilizar un LOGIN, revocar sesiones cuando corresponda y sincronizar la baja de membresías de plataforma con ERP. La vinculación de identidad y los permisos no se generan automáticamente desde la plataforma. La sincronización y su latencia requieren un proceso de aprovisionamiento aprobado.
