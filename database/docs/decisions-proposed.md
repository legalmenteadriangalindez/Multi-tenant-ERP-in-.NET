# Decisiones propuestas

Las propuestas requieren aprobación de los responsables del producto. Los cambios técnicos implementados se registran en el informe de reconstrucción.

| ID | Módulo y problema | Alternativas | Propuesta y justificación | Impacto en tablas, rutinas y restricciones | Riesgo | Estado |
|---|---|---|---|---|---|---|
| D01 | Seguridad, identidad falsificable | GUC, afirmación firmada, LOGIN individual | LOGIN individual vinculado a actor. PostgreSQL verifica la conexión | Tablas privadas de identidad, funciones de alcance y RLS | Gestión de credenciales y conexiones por actor | Implementada técnicamente, aprobación operativa pendiente |
| D02 | Seguridad, acceso empresarial | Tenant, empresa, sucursal | Verificar membresía vigente y asignación de sucursal cuando exista en el registro | Políticas RLS y permisos por procedimiento | Referencias polimórficas quedan cerradas | Implementada con pruebas parciales |
| D03 | Plataforma, autorización | Lectura directa, RLS global, comandos controlados | Cerrar tablas al runtime y conceder ejecución por operación | Grants y permisos de conexión | Las consultas de aplicación requieren funciones específicas | Implementada técnicamente |
| D04 | Inventario, costeo | Promedio, FIFO, otros | Elegir método por empresa tras aprobación. Mantener el ledger | Capas, balances y procedimientos de movimiento | Diferencias de valoración | Pendiente |
| D05 | Inventario, disponibilidad | Stock negativo permitido o prohibido | Respetar configuración por almacén y definir reservas y concurrencia | Saldos, reservas y bloqueo de filas | Sobreventa y saldos negativos | Pendiente |
| D06 | Ventas, emisión | Emisión al confirmar o al facturar | Separar transiciones explícitas según política aprobada | Cabeceras, líneas, secuencias y reversos | Doble emisión o numeración | Pendiente |
| D07 | Compras, recepción | Tolerancia cero o tolerancia configurable | Definir tolerancia y autorización por empresa | Órdenes, recepciones y validación de cantidades | Recepciones excesivas | Pendiente |
| D08 | Cartera y pagos, aplicación | Aplicación automática o explícita | Definir prioridad y reversión antes de automatizar | Obligaciones, cuotas y asignaciones | Doble aplicación y diferencias | Pendiente |
| D09 | Tesorería, conciliación | Automática o confirmada | Mantener confirmación explícita hasta definir reglas | Movimientos, sesiones y conciliaciones | Descuadres de caja | Pendiente |
| D10 | Contabilidad, cierre | Reabrir o ajustar mediante asiento | Requerir política aprobada por responsable contable | Períodos, asientos y bloqueos | Incumplimiento contable | Pendiente |
| D11 | Impuestos y documentos electrónicos | Configuración genérica o reglas por jurisdicción | Mantener parámetros y exigir validación legal local | Tasas, documentos, eventos y validadores | Incumplimiento legal | Pendiente de aprobación legal |
| D12 | SaaS, cobro y renovación | Renovación automática o confirmación | Definir condiciones contractuales antes de transiciones | Suscripciones, facturas, pagos y eventos | Cobros duplicados o acceso indebido | Pendiente |
| D13 | Documentos, propiedad | Referencia polimórfica o vínculo explícito | Definir propietario verificable por tipo de documento | Tablas de adjuntos, aprobaciones e historial | Acceso entre empresas | Pendiente |
| D14 | Rendimiento, índices | Conservar o retirar índices similares | Medir consultas y escrituras antes de retirar índices | Índices y planes de ejecución | Degradación de consultas | Pendiente |
