# Reglas de negocio

Las restricciones instaladas son las definiciones verificadas en el catálogo PostgreSQL. El detalle por tabla aparece en el diccionario y las relaciones.

## Reglas conservadas

- Las referencias operativas incluyen el tenant cuando el modelo fuente lo define.
- Las asignaciones de sucursal y varias relaciones de empresa conservan claves compuestas.
- Las aplicaciones de pagos mantienen acumulados y verificaciones de integridad mediante triggers.
- Los comprobantes contables contabilizados tienen protecciones de modificación y balance diferido.
- Los documentos de venta y compra conservan verificaciones de referencias e impuestos.
- Los procedimientos existentes validan sus entradas y utilizan la transacción del llamador.
- La medición de plataforma identifica eventos repetidos por tenant, métrica y clave. La reutilización con datos distintos se rechaza.

Estas reglas no acreditan el ciclo completo de cada módulo. Las políticas de costeo, numeración, impuestos, aprobación y cierre siguen pendientes. Las propuestas se registran por separado.
