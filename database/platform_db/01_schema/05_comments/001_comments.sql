-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: comments. PostgreSQL 15+.



COMMENT ON FUNCTION public.enforce_data_store_assignment_rules() IS
'Impide nuevas asignaciones activas sobre almacenes no preparados y evita compartir almacenes dedicated entre tenants.';



COMMENT ON FUNCTION public.assert_saas_payment_allocation_integrity(UUID, UUID, UUID) IS
'Verifica moneda y límites acumulados de asignaciones de pagos SaaS.';



COMMENT ON FUNCTION public.assert_saas_payment_refund_integrity(UUID, UUID) IS
'Verifica que los reembolsos exitosos no superen el importe capturado y que el estado del pago sea compatible.';



COMMENT ON FUNCTION public.assert_saas_invoice_line_totals(UUID, UUID) IS
'Verifica que subtotal, impuestos y total de cabecera coincidan con la suma de las líneas de factura.';



-- ============================================================================
-- 14. COMENTARIOS DE DISEÑO Y EXCEPCIONES CONTROLADAS
-- ============================================================================

COMMENT ON DATABASE platform_db IS
    'Plano de control SaaS del ERP. No almacena operaciones comerciales de ERP_SHARED_DB.';



COMMENT ON TABLE tenant_database_assignments IS
    'Enrutamiento lógico de un tenant a un data store. El router debe resolverlo con contexto autenticado, nunca desde un parámetro libre del cliente HTTP.';



COMMENT ON COLUMN data_stores.connection_secret_ref IS
    'Referencia a un secreto externo. Nunca almacenar aquí usuario, contraseña ni connection string.';



COMMENT ON COLUMN payment_methods.provider_method_token IS
    'Token del proveedor de pagos. No almacenar PAN completo, CVV ni credenciales de tarjeta.';



COMMENT ON TABLE usage_period_aggregates IS
    '[EXCEPCIÓN CONTROLADA] Agregación derivada de usage_events. Debe recalcularse/reconciliarse con una política documentada.';



COMMENT ON TABLE saas_payment_allocations IS
    'Tabla puente N:M entre pagos del SaaS y facturas del SaaS. Los triggers diferidos validan moneda y límites acumulados.';



COMMENT ON TABLE api_key_permissions IS
    'Tabla puente añadida para mantener permisos de API keys normalizados; evita listas de permisos en columnas de texto/JSON.';



COMMENT ON TABLE webhook_events IS
    'Evento inmutable de salida. webhook_delivery_attempts registra los reintentos por endpoint sin duplicar el payload del evento.';
