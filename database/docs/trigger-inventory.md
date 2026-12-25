# Triggers: inventario y razón

Este inventario se extrajo estáticamente de los DDL canónicos. El ZIP no se instaló en PostgreSQL en esta sesión, por lo que el catálogo real de triggers y el comportamiento quedan pendientes de prueba.

## Conteo

- 185 triggers declarados: 139 `updated_at` y 46 de integridad/consistencia.
- Los triggers de timestamp mantienen el metadato `updated_at` cuando cambia la fila. Están asociados al helper de timestamp de cada base.
- Los restantes se conservan porque protegen invariantes entre filas o tablas que no quedan cubiertas por una FK o un `CHECK` de una sola fila.

## Plataforma

| Trigger | Razón declarada por nombre/función |
|---|---|
| `trg_data_store_assignment_rules` | Valida coherencia de asignaciones de almacenamiento. |
| `trg_prevent_invalid_dedicated_store_conversion` | Impide convertir un almacén dedicado mientras existan asignaciones incompatibles. |
| `trg_validate_saas_payment_allocation_rows` | Comprueba integridad entre pagos SaaS y aplicaciones. |
| `trg_validate_saas_payment_refund_rows` | Comprueba límites y coherencia de reembolsos. |
| `trg_validate_saas_invoice_line_rows` | Comprueba totales y líneas de factura SaaS. |
| `trg_validate_saas_payment_updates` | Protege invariantes al modificar pagos con dependencias. |
| `trg_validate_saas_invoice_updates` | Protege invariantes al modificar facturas con dependencias. |

## ERP

Los nombres siguientes corresponden a los triggers de integridad (los 139 triggers `*_updated_at` se justifican por el mantenimiento del metadato):

- **Rol/perfil de tercero:** `trg_customer_profiles_require_customer_role`, `trg_supplier_profiles_require_supplier_role`, `trg_partner_roles_protect_profiles_delete`, `trg_partner_roles_protect_profiles_update`. Mantienen consistencia entre rol de partner y perfil de cliente/proveedor.
- **Ubicación/costos/origen documental:** `trg_validate_stock_movement_line_locations`, `trg_validate_journal_line_cost_center_company`, `trg_validate_allocation_cost_center_company`, `trg_sales_credit_note_line_origin`, `trg_sales_debit_note_line_origin`, `trg_sales_return_line_origin`, `trg_purchase_return_line_origin`. Verifican pertenencia y referencia de filas relacionadas.
- **Aplicaciones de pago:** `trg_validate_customer_payment_allocation`, `trg_validate_supplier_payment_allocation`, `trg_sync_customer_payment_allocation_totals`, `trg_sync_supplier_payment_allocation_totals`. Validan aplicaciones y mantienen acumulados derivados en la misma transacción.
- **Ámbito e identidad de productos/terceros:** `trg_business_partners_prevent_scope_change`, `trg_products_prevent_scope_change`, `trg_stock_balances_validate_product_scope`, `trg_stock_cost_layers_validate_product_scope`. Evitan cambios inconsistentes de ámbito o referencias entre empresa/producto.
- **Jerarquías:** `trg_categories_prevent_cycle`, `trg_organizational_units_prevent_cycle`, `trg_cost_centers_prevent_cycle`, `trg_tax_jurisdictions_prevent_cycle`, `trg_accounts_prevent_cycle`. Rechazan ciclos en árboles autorreferenciados.
- **Inventario:** `trg_stock_balances_validate_policy`, `trg_warehouses_protect_negative_stock_policy`. Aplican la política declarada de saldo y protegen cambios incompatibles; no sustituyen los workflows de movimientos/reservas aún ausentes.
- **Impuestos:** `trg_sales_invoice_line_tax_total_from_line`, `trg_sales_invoice_line_tax_total_from_tax`, `trg_purchase_invoice_line_tax_total_from_line`, `trg_purchase_invoice_line_tax_total_from_tax`, `trg_sales_invoice_tax_detail_reference_immutable`, `trg_purchase_invoice_tax_detail_reference_immutable`. Mantienen/verifican totales de impuestos y protegen referencias tras emisión.
- **Contabilidad:** `trg_00_protect_posted_journal_entry`, `trg_00_protect_posted_journal_entry_lines`, `trg_journal_entry_lines_account_scope`, `trg_journal_entries_validate_period`, `trg_journal_entries_balance_header`, `trg_journal_entry_lines_balance_detail`. Protegen comprobantes contabilizados, ámbito de cuenta/período y balance diferido.
- **Catálogos:** `trg_categories_parent_type`. Comprueba que la jerarquía de categorías no mezcle tipos incompatibles.

Los propósitos se describen a partir de nombres, nombres de funciones y comentarios próximos al DDL; deben cotejarse con reglas funcionales aprobadas y pruebas de ejecución antes de certificar el modelo.
