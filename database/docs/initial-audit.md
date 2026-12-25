# Auditoría inicial

La fuente fue `CODEX_DATABASE_HANDOFF.zip` y su `01_SOURCE/database.zip`. La reconstrucción se realizó en un directorio independiente. La auditoría inicial y los inventarios de fase I del handoff sirvieron de referencia.

## Inventario

| Objeto | Plataforma | ERP |
|---|---:|---:|
| Tablas públicas | 63 | 139 |
| Columnas de tablas fuente | 569 | 2006 |
| FK declaradas | 94 | 309 |
| Procedimientos de aplicación | 9 | 18 |
| Vistas declaradas | 0 | 0 |
| Índices explícitos declarados | 107 | 371 |
| RLS original | Sin políticas | Tenant mediante GUC |

`source-inventory/files.csv` identifica los 183 archivos fuente con tamaño y SHA-256. `columns.csv` contiene las declaraciones de columnas extraídas en fase I. `relationships.md` conserva las FK de la fuente. Los conteos iniciales son estáticos. El diccionario final y los catálogos se obtuvieron de PostgreSQL después de instalar la reconstrucción.

El DDL de plataforma mezclaba tablas, restricciones, índices, funciones y triggers. Los archivos ERP de tablas y relaciones también mezclaban responsabilidades. Se identificaron copias históricas del esquema, soporte duplicado, validadores redundantes y un validador con sintaxis defectuosa. El instalador original dependía de un GUC editable para el tenant.

Los scripts de roles y seguridad, instaladores, semillas y pruebas del árbol original están enumerados en el inventario de archivos. Las definiciones activas se contrastaron con las rutas del instalador. Los roles de aplicación no deben ser propietarios de objetos.

## Integridad y alcance

Las FK compuestas protegen numerosas referencias por tenant y empresa. Existen referencias externas y polimórficas cuya propiedad no queda demostrada por una FK. La reconstrucción mantiene esas tablas cerradas cuando no se puede establecer una ruta de autorización.

La autorización original comprobaba pertenencia de empresa al tenant sin comprobar la asignación del actor. La reconstrucción incorpora identidad LOGIN y verifica asignaciones vigentes. La sincronización entre bases sigue requiriendo un proceso de aprovisionamiento autorizado.

## Normalización

Las claves primarias y candidatas determinan las columnas de cada fila según las restricciones declaradas. Esto permite identificar dependencias funcionales derivadas de claves. El handoff no documenta todas las dependencias entre atributos no clave.

- Las líneas y asociaciones separan relaciones de uno a muchos y muchos a muchos.
- Los importes de documentos y los datos históricos pueden representar instantáneas. Su redundancia exige confirmar la semántica de emisión.
- Los acumulados de pagos se mantienen mediante triggers. Deben reconciliarse con movimientos bajo concurrencia.
- Los identificadores externos dependen de la entidad administrada en plataforma.
- La clasificación completa de dependencias funcionales y la demostración de 3FN requieren reglas de negocio adicionales.

No se eliminaron atributos ni relaciones de negocio por inferencia. Los cambios de formato y seguridad se detallan en el registro de reconstrucción.
