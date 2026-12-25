# Registro de reconstrucción

| Fase | Archivos y trabajo | Resultado | Pendiente |
|---|---|---|---|
| 1 | Auditoría inicial e inventario del handoff | Se identificaron 202 tablas y SQL mezclado | Dependencias funcionales no documentadas |
| 2 | Directorios de esquema y lógica | Se separaron tablas, restricciones, índices, funciones y triggers | Algunos nombres históricos de restricciones e índices se conservan |
| 3 | Restricciones y referencias | Se conservaron las relaciones originales y se trasladaron columnas añadidas a sus tablas | Revisión funcional de cardinalidades |
| 4 | Seguridad, roles y políticas | Se incorporó identidad por LOGIN y verificación de alcance | Aprovisionamiento y validación integral de permisos |
| 5 | Rutinas | Se renombraron procedimientos a `pr_*`, se añadieron verificaciones de actor y permiso y medición idempotente | Flujos comerciales y financieros incompletos |
| 6 | Documentación | Se generaron inventarios del catálogo instalado y decisiones propuestas | Aprobación de reglas de negocio |
| 7 | Instaladores | Se incorporaron bootstrap, comprobaciones de vaciedad y rutas deterministas | Recuperación manual de instalaciones parciales |
| 8 | Pruebas | Se ejecutaron instalaciones en clústeres desechables y pruebas de identidad | Cobertura funcional y concurrencia financiera pendientes |
| 9 | Entrega | Se empaquetó el árbol independiente sin modificar el handoff | Estado condicionado por los puntos anteriores |

Los cambios de nombres de procedimientos se aplicaron a las referencias de instalación y permisos. Se retiraron valores predeterminados de parámetros de entrada de procedimientos ERP con parámetros OUT posteriores, porque PostgreSQL rechaza esa declaración. Las llamadas deben proporcionar todos los argumentos.

Los objetos originales se conservaron en el archivo fuente. Las copias históricas y los validadores que asumían el contexto GUC se excluyeron del paquete.
