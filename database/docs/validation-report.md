# Informe de validación

## Estado

**APROBADO TÉCNICAMENTE CONDICIONADO para la instalación estructural en PostgreSQL 17.12. PENDIENTE DE APROBACIÓN FUNCIONAL y de revisión de seguridad para producción.** El alcance probado no certifica los procesos comerciales, financieros ni legales completos.

## PostgreSQL real

Se iniciaron dos clústeres nuevos y desechables en Windows con PostgreSQL 17.12, cada uno con su propio directorio de datos y conexión local. En ambos se ejecutó el instalador completo, se instalaron las dos bases y se ejecutaron los validadores estructurales, las dos pruebas SQL de seguridad y 14 comprobaciones con conexiones LOGIN reales. Ambas ejecuciones finalizaron correctamente y los servidores se detuvieron.

El cliente nativo psql no estaba disponible. Se ejecutaron los scripts mediante un adaptador local basado en el controlador PostgreSQL `pg`, que interpreta las directivas psql utilizadas por el instalador. El servidor ejecutó el SQL real. La ejecución con el cliente psql nativo sigue pendiente de verificación.

| Objeto de catálogo | Plataforma | ERP compartido |
|---|---:|---:|
| Tablas públicas | 63 | 139 |
| Columnas públicas | 569 | 2013 |
| Claves foráneas públicas | 94 | 309 |
| Índices públicos | 229 | 651 |
| Funciones públicas y de identidad | 14 | 58 |
| Procedimientos | 10 | 18 |
| Triggers de usuario | 27 | 227 |
| Políticas RLS | 0 | 145 |

Los conteos proceden del catálogo instalado. El diccionario y los catálogos de documentación se generaron desde ese catálogo. Se añadieron dos tablas privadas de identidad por base, fuera del conteo de tablas públicas. Los siete atributos públicos ERP adicionales ya estaban declarados mediante ALTER en la fuente.

Se verificaron identidad no privilegiada, acceso autorizado, aislamiento entre tenants, empresas, sucursales y almacenes, rechazo de suplantación mediante GUC, actor falso, escritura directa y acceso a vínculos privados. Se probó el rol administrativo limitado al tenant, la imposibilidad de asumir el propietario, autorización de un procedimiento y rechazo sin permiso. Dos sesiones concurrentes registraron una sola medición para la misma clave y se rechazó reutilizarla con datos incompatibles. Las pruebas SQL usan transacciones revertidas. Las pruebas LOGIN crean datos sintéticos persistentes en el clúster desechable.

## Validación estática

`node tests/validate_package.js` comprobó archivos SQL no vacíos, referencias `\\ir`, duplicados de definiciones detectables por el analizador, separación básica de responsabilidades, PK de tablas públicas y presencia de políticas ERP. El resultado fue CORRECTO, sin errores ni advertencias. Este analizador no sustituye al parser de PostgreSQL ni demuestra semántica, permisos efectivos o cobertura de todos los casos de negocio.

## Límites y trabajo pendiente

- No se ejecutaron ciclos completos de ventas, compras, inventario, cartera, cuentas por pagar, tesorería, contabilidad, emisión electrónica ni cobro SaaS. Faltan decisiones documentadas en `decisions-proposed.md` y `pending-business-rules.md`.
- No se probaron concurrencia financiera, cierres contables, reversos ni conciliación integral. La prueba concurrente cubre la medición de consumo.
- No se validó el aprovisionamiento automático ni la sincronización de identidades entre bases. Las referencias externas requieren validación por un proceso autorizado.
- Ocho tablas con propiedad polimórfica no demostrada permanecen cerradas al runtime. La revisión de seguridad debe ampliar pruebas negativas a cada ruta y procedimiento antes de producción.
- La revisión de 3FN se limita a dependencias conocidas. No se dispone de dependencias funcionales de negocio completas.
- No se usaron datos representativos ni se ejecutaron pruebas de carga o EXPLAIN ANALYZE para justificar cambios de índices.
- PostgreSQL 15 y 16 no se probaron. La versión validada fue 17.12.
