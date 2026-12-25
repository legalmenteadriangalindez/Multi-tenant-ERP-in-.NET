-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: indexes. PostgreSQL 15+.



CREATE UNIQUE INDEX uq_tenant_domains_one_primary
    ON tenant_domains (tenant_id)
    WHERE is_primary;



CREATE INDEX idx_tenant_domains_tenant
    ON tenant_domains (tenant_id);



CREATE INDEX idx_tenant_status_history_tenant_changed
    ON tenant_status_history (tenant_id, changed_at DESC);



CREATE INDEX idx_tenant_memberships_user
    ON tenant_memberships (user_id);



CREATE INDEX idx_tenant_memberships_tenant_status
    ON tenant_memberships (tenant_id, membership_status);



CREATE UNIQUE INDEX uq_tenant_invitations_pending_email
    ON tenant_invitations (tenant_id, invited_email_normalized)
    WHERE invitation_status = 'pending';



CREATE INDEX idx_tenant_invitations_tenant_status
    ON tenant_invitations (tenant_id, invitation_status);



CREATE UNIQUE INDEX uq_user_emails_one_primary
    ON user_email_addresses (user_id)
    WHERE is_primary;



CREATE INDEX idx_user_emails_user
    ON user_email_addresses (user_id);



CREATE UNIQUE INDEX uq_user_authenticators_password
    ON user_authenticators (user_id)
    WHERE authenticator_type = 'password';



CREATE UNIQUE INDEX uq_user_authenticators_credential_id
    ON user_authenticators (credential_id)
    WHERE credential_id IS NOT NULL;



CREATE INDEX idx_user_authenticators_user
    ON user_authenticators (user_id);



CREATE INDEX idx_external_identities_user
    ON external_identities (user_id);



CREATE INDEX idx_user_sessions_user_expiration
    ON user_sessions (user_id, expires_at);



CREATE UNIQUE INDEX uq_user_mfa_methods_one_primary
    ON user_mfa_methods (user_id)
    WHERE is_primary AND disabled_at IS NULL;



CREATE INDEX idx_user_mfa_methods_user
    ON user_mfa_methods (user_id);



CREATE INDEX idx_user_recovery_codes_unused
    ON user_recovery_codes (user_id)
    WHERE used_at IS NULL;



CREATE INDEX idx_role_permissions_permission
    ON role_permissions (permission_id, permission_scope);



CREATE INDEX idx_platform_role_assignments_role
    ON platform_role_assignments (role_id, role_scope);



CREATE INDEX idx_tenant_role_assignments_role
    ON tenant_role_assignments (role_id, role_scope);



CREATE INDEX idx_module_versions_module
    ON module_versions (module_id);



CREATE INDEX idx_module_capabilities_capability
    ON module_capabilities (capability_id);



CREATE INDEX idx_module_dependencies_dependency
    ON module_dependencies (depends_on_module_id);



CREATE INDEX idx_tenant_module_installations_module
    ON tenant_module_installations (module_id);



CREATE INDEX idx_tenant_module_installations_version
    ON tenant_module_installations (module_version_id, module_id);



CREATE INDEX idx_tenant_module_installation_events_installation
    ON tenant_module_installation_events (installation_id, occurred_at DESC);



CREATE INDEX idx_plan_versions_plan
    ON plan_versions (plan_id, version_number DESC);



CREATE INDEX idx_plan_prices_version
    ON plan_prices (plan_version_id);



CREATE INDEX idx_plan_version_entitlements_capability
    ON plan_version_entitlements (capability_id, value_type);



CREATE UNIQUE INDEX uq_subscriptions_one_current_per_tenant
    ON subscriptions (tenant_id)
    WHERE subscription_status IN ('trialing', 'active', 'past_due', 'paused');



CREATE INDEX idx_subscriptions_plan
    ON subscriptions (plan_id, plan_version_id);



CREATE INDEX idx_subscription_items_subscription
    ON subscription_items (subscription_id);



CREATE INDEX idx_subscription_items_module
    ON subscription_items (module_id)
    WHERE module_id IS NOT NULL;



CREATE INDEX idx_subscription_events_subscription_time
    ON subscription_events (subscription_id, occurred_at DESC);



CREATE INDEX idx_tenant_entitlement_overrides_capability
    ON tenant_entitlement_overrides (capability_id, value_type);



CREATE INDEX idx_saas_invoices_tenant_status
    ON saas_invoices (tenant_id, invoice_status, issued_at DESC);



CREATE INDEX idx_saas_invoices_subscription
    ON saas_invoices (subscription_id, tenant_id)
    WHERE subscription_id IS NOT NULL;



CREATE INDEX idx_saas_invoice_lines_invoice
    ON saas_invoice_lines (invoice_id, tenant_id);



CREATE UNIQUE INDEX uq_payment_methods_one_default
    ON payment_methods (tenant_id)
    WHERE is_default AND method_status = 'active';



CREATE INDEX idx_payment_methods_tenant
    ON payment_methods (tenant_id);



CREATE UNIQUE INDEX uq_saas_payments_provider_id
    ON saas_payments (provider_code, provider_payment_id)
    WHERE provider_payment_id IS NOT NULL;



CREATE UNIQUE INDEX uq_saas_payments_idempotency
    ON saas_payments (tenant_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;



CREATE INDEX idx_saas_payments_tenant_status
    ON saas_payments (tenant_id, payment_status, created_at DESC);



CREATE INDEX idx_saas_payment_allocations_invoice
    ON saas_payment_allocations (tenant_id, invoice_id);



CREATE INDEX idx_payment_attempts_payment
    ON payment_attempts (tenant_id, payment_id);



CREATE INDEX idx_payment_provider_events_attempt
    ON payment_provider_events (payment_attempt_id, received_at DESC);



CREATE UNIQUE INDEX uq_payment_refunds_provider_id
    ON payment_refunds (provider_refund_id)
    WHERE provider_refund_id IS NOT NULL;



CREATE INDEX idx_payment_refunds_payment
    ON payment_refunds (tenant_id, payment_id);



CREATE UNIQUE INDEX uq_tenant_database_assignments_active
    ON tenant_database_assignments (
        tenant_id,
        assignment_purpose,
        COALESCE(module_id, '00000000-0000-0000-0000-000000000000'::uuid)
    )
    WHERE assignment_status = 'active';



CREATE INDEX idx_tenant_database_assignments_store
    ON tenant_database_assignments (data_store_id);



CREATE INDEX idx_tenant_database_assignments_tenant
    ON tenant_database_assignments (tenant_id, assignment_status);



CREATE INDEX idx_database_provisioning_jobs_tenant_status
    ON database_provisioning_jobs (tenant_id, job_status, created_at DESC);



CREATE INDEX idx_database_provisioning_jobs_store
    ON database_provisioning_jobs (data_store_id)
    WHERE data_store_id IS NOT NULL;



CREATE INDEX idx_database_migration_runs_store
    ON database_migration_runs (data_store_id, created_at DESC);



CREATE UNIQUE INDEX uq_usage_events_idempotency
    ON usage_events (tenant_id, metric_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;



CREATE INDEX idx_usage_events_tenant_metric_time
    ON usage_events (tenant_id, metric_id, occurred_at DESC);



CREATE INDEX idx_usage_period_aggregates_tenant_period
    ON usage_period_aggregates (tenant_id, period_start, period_end);



CREATE INDEX idx_usage_alerts_tenant_metric
    ON usage_alerts (tenant_id, metric_id);



CREATE INDEX idx_audit_events_tenant_time
    ON audit_events (tenant_id, occurred_at DESC);



CREATE INDEX idx_audit_events_actor_time
    ON audit_events (actor_user_id, occurred_at DESC)
    WHERE actor_user_id IS NOT NULL;



CREATE INDEX idx_audit_events_aggregate
    ON audit_events (aggregate_type, aggregate_id, occurred_at DESC);



CREATE INDEX idx_security_events_tenant_time
    ON security_events (tenant_id, occurred_at DESC);



CREATE INDEX idx_security_events_user_time
    ON security_events (user_id, occurred_at DESC)
    WHERE user_id IS NOT NULL;



CREATE INDEX idx_api_keys_tenant_status
    ON api_keys (tenant_id, key_status)
    WHERE tenant_id IS NOT NULL;



CREATE INDEX idx_api_key_permissions_permission
    ON api_key_permissions (permission_id, permission_scope);



CREATE INDEX idx_notifications_user_status
    ON notifications (user_id, notification_status, created_at DESC);



CREATE INDEX idx_notifications_tenant_status
    ON notifications (tenant_id, notification_status, created_at DESC)
    WHERE tenant_id IS NOT NULL;



CREATE INDEX idx_notifications_template
    ON notifications (template_id)
    WHERE template_id IS NOT NULL;



CREATE INDEX idx_notification_deliveries_notification
    ON notification_deliveries (notification_id, attempted_at DESC);



CREATE INDEX idx_tenant_integrations_provider
    ON tenant_integrations (provider_id);



CREATE INDEX idx_webhook_endpoints_tenant_status
    ON webhook_endpoints (tenant_id, endpoint_status);



CREATE INDEX idx_webhook_events_tenant_time
    ON webhook_events (tenant_id, occurred_at DESC);



CREATE INDEX idx_webhook_delivery_attempts_endpoint
    ON webhook_delivery_attempts (tenant_id, endpoint_id, attempted_at DESC);



CREATE INDEX idx_webhook_delivery_attempts_event
    ON webhook_delivery_attempts (tenant_id, event_id);



-- ============================================================================
-- 13. ÍNDICES DE FKs RESTANTES, INTEGRIDAD Y TRIGGERS updated_at
-- (Los índices específicos de la mayoría de FKs ya se declararon junto a tablas.)
-- ============================================================================


CREATE INDEX idx_role_permissions_role_scope
    ON role_permissions (role_id, role_scope);



CREATE INDEX idx_api_key_permissions_key_scope
    ON api_key_permissions (api_key_id, key_scope);



CREATE INDEX idx_tenants_created_by_user
    ON tenants (created_by_user_id)
    WHERE created_by_user_id IS NOT NULL;



CREATE INDEX idx_subscriptions_tenant
    ON subscriptions (tenant_id);



CREATE INDEX idx_subscriptions_plan_version
    ON subscriptions (plan_version_id, plan_id);



CREATE INDEX idx_subscriptions_plan_price
    ON subscriptions (plan_price_id, plan_version_id)
    WHERE plan_price_id IS NOT NULL;



CREATE INDEX idx_saas_payments_payment_method
    ON saas_payments (payment_method_id, tenant_id)
    WHERE payment_method_id IS NOT NULL;



CREATE INDEX idx_saas_payment_allocations_payment
    ON saas_payment_allocations (payment_id, tenant_id);



CREATE INDEX idx_saas_payment_allocations_invoice_fk
    ON saas_payment_allocations (invoice_id, tenant_id);



CREATE INDEX idx_payment_attempts_payment_fk
    ON payment_attempts (payment_id, tenant_id);



CREATE INDEX idx_payment_refunds_payment_fk
    ON payment_refunds (payment_id, tenant_id);



CREATE INDEX idx_tenant_database_assignments_module
    ON tenant_database_assignments (module_id)
    WHERE module_id IS NOT NULL;



CREATE INDEX idx_database_provisioning_jobs_requested_by
    ON database_provisioning_jobs (requested_by_user_id)
    WHERE requested_by_user_id IS NOT NULL;



CREATE INDEX idx_usage_events_metric
    ON usage_events (metric_id);



CREATE INDEX idx_usage_period_aggregates_metric
    ON usage_period_aggregates (metric_id);



CREATE INDEX idx_usage_alerts_metric
    ON usage_alerts (metric_id);



CREATE INDEX idx_api_keys_created_by
    ON api_keys (created_by_user_id);



CREATE INDEX idx_notifications_tenant_user
    ON notifications (tenant_id, user_id)
    WHERE tenant_id IS NOT NULL;



CREATE INDEX idx_webhook_delivery_attempts_endpoint_fk
    ON webhook_delivery_attempts (endpoint_id, tenant_id);



CREATE INDEX idx_webhook_delivery_attempts_event_fk
    ON webhook_delivery_attempts (event_id, tenant_id);



CREATE INDEX idx_tenant_module_installation_events_user
    ON tenant_module_installation_events (performed_by_user_id)
    WHERE performed_by_user_id IS NOT NULL;



CREATE INDEX idx_tenant_module_installations_installed_by_user
    ON tenant_module_installations (installed_by_user_id)
    WHERE installed_by_user_id IS NOT NULL;



CREATE INDEX idx_tenant_entitlement_overrides_created_by_user
    ON tenant_entitlement_overrides (created_by_user_id)
    WHERE created_by_user_id IS NOT NULL;



CREATE INDEX idx_tenant_status_history_user
    ON tenant_status_history (changed_by_user_id)
    WHERE changed_by_user_id IS NOT NULL;



CREATE INDEX idx_tenant_invitations_invited_by
    ON tenant_invitations (invited_by_user_id);



CREATE INDEX idx_module_installations_tenant_status
    ON tenant_module_installations (tenant_id, installation_status);



CREATE INDEX idx_payment_provider_events_provider
    ON payment_provider_events (provider_code, received_at DESC);



CREATE INDEX idx_database_migration_runs_module
    ON database_migration_runs (module_id)
    WHERE module_id IS NOT NULL;



CREATE INDEX idx_platform_role_assignments_assigned_by
    ON platform_role_assignments (assigned_by_user_id)
    WHERE assigned_by_user_id IS NOT NULL;



CREATE INDEX idx_tenant_role_assignments_assigned_by
    ON tenant_role_assignments (assigned_by_user_id)
    WHERE assigned_by_user_id IS NOT NULL;



CREATE INDEX idx_payment_methods_tenant_status
    ON payment_methods (tenant_id, method_status);



CREATE INDEX idx_tenant_platform_settings_updated_by
    ON tenant_platform_settings (updated_by_user_id)
    WHERE updated_by_user_id IS NOT NULL;



CREATE INDEX idx_platform_settings_updated_by
    ON platform_settings (updated_by_user_id)
    WHERE updated_by_user_id IS NOT NULL;
