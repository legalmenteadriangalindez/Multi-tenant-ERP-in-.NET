# Reglas funcionales pendientes

El handoff contiene tablas y algunas restricciones, pero no define suficientemente los procesos que necesitan rutinas transaccionales. Las siguientes decisiones no se asumieron en silencio:

| Área | Definición requerida | Impacto si queda abierta |
|---|---|---|
| Inventario | Política de stock negativo; reservas por almacén/ubicación/lote/serie; método y momento del costeo | No se pueden cerrar movimientos atómicos, disponibilidad ni valorización. |
| Ventas | Estados y transiciones de cotización/pedido/entrega/factura/notas/devoluciones; snapshots e inmutabilidad | No se pueden definir comandos, reversos ni cuándo generar cartera/inventario. |
| Compras | Aprobaciones; tolerancia de recepción sobre orden; ciclo de factura/devolución | No se puede validar recepción, obligaciones ni contabilización completa. |
| Cartera y cuentas por pagar | Anticipos, aplicaciones parciales, intereses, vencimientos, ajustes y reversos | No se pueden fijar saldos, idempotencia ni límites de aplicación. |
| Tesorería | Aperturas/cierres de caja, pagos y transferencias, conciliación | No se puede cerrar el efecto financiero y la trazabilidad del efectivo. |
| Contabilidad | Moneda funcional, diferencias de cambio, redondeos, período, cierre/reapertura y reversión | No se pueden implementar contabilización, balance ni bloqueos finales. |
| Impuestos/documentos electrónicos | Jurisdicción, vigencia, retenciones, proveedor, estados y reintentos | No se deben inferir reglas legales ni deduplicación de proveedor. |
| Identidad y ámbito | Actor autenticado, membership empresa/sucursal, permisos efectivos, uso de company scope | El RLS de tenant no protege datos de otra empresa dentro del mismo tenant. |
| Plataforma SaaS | Ciclos de entitlement, suscripción, invoice, pago, refund, aprovisionamiento y eventos repetidos | El modelo de tablas no ofrece operaciones seguras de ciclo de vida. |

Se necesitan reglas de negocio aprobadas para convertir estos puntos en procedimientos y pruebas. Mientras falten, el DDL actual es una base estructural y no una implementación completa de la operación ERP/SaaS.
