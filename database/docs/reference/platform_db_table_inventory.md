# Inventario de tablas — PLATFORM_DB

Tablas declaradas en el DDL principal: **63**. Columnas identificadas estáticamente: **569**.

> La clasificación por módulo es provisional y se debe confirmar con las reglas funcionales. La definición de cada columna se encuentra en `DATABASE_DATA_DICTIONARY.csv`.

| Tabla | Módulo provisional | Columnas |
|---|---|---:|
| `audit_events` | `audit_integrations_notifications` | 10 |
| `integration_providers` | `audit_integrations_notifications` | 7 |
| `notification_deliveries` | `audit_integrations_notifications` | 10 |
| `notification_templates` | `audit_integrations_notifications` | 9 |
| `notifications` | `audit_integrations_notifications` | 12 |
| `security_events` | `audit_integrations_notifications` | 10 |
| `webhook_delivery_attempts` | `audit_integrations_notifications` | 11 |
| `webhook_endpoints` | `audit_integrations_notifications` | 8 |
| `webhook_events` | `audit_integrations_notifications` | 6 |
| `user_authenticators` | `identity_authentication` | 11 |
| `user_email_addresses` | `identity_authentication` | 7 |
| `user_mfa_methods` | `identity_authentication` | 9 |
| `user_recovery_codes` | `identity_authentication` | 5 |
| `user_sessions` | `identity_authentication` | 9 |
| `users` | `identity_authentication` | 8 |
| `capabilities` | `modules_entitlements` | 6 |
| `module_capabilities` | `modules_entitlements` | 3 |
| `module_dependencies` | `modules_entitlements` | 4 |
| `module_versions` | `modules_entitlements` | 8 |
| `modules` | `modules_entitlements` | 8 |
| `plan_version_entitlements` | `modules_entitlements` | 9 |
| `api_keys` | `platform_configuration` | 12 |
| `platform_settings` | `platform_configuration` | 6 |
| `data_stores` | `provisioning_metering` | 13 |
| `database_migration_runs` | `provisioning_metering` | 12 |
| `database_provisioning_jobs` | `provisioning_metering` | 12 |
| `usage_alerts` | `provisioning_metering` | 10 |
| `usage_events` | `provisioning_metering` | 9 |
| `usage_metric_definitions` | `provisioning_metering` | 8 |
| `usage_period_aggregates` | `provisioning_metering` | 8 |
| `external_identities` | `requires_functional_classification` | 7 |
| `payment_attempts` | `subscriptions_billing_payments` | 11 |
| `payment_methods` | `subscriptions_billing_payments` | 13 |
| `payment_provider_events` | `subscriptions_billing_payments` | 8 |
| `payment_refunds` | `subscriptions_billing_payments` | 9 |
| `plan_prices` | `subscriptions_billing_payments` | 11 |
| `plan_versions` | `subscriptions_billing_payments` | 8 |
| `plans` | `subscriptions_billing_payments` | 8 |
| `saas_billing_profiles` | `subscriptions_billing_payments` | 13 |
| `saas_invoice_lines` | `subscriptions_billing_payments` | 12 |
| `saas_invoices` | `subscriptions_billing_payments` | 18 |
| `saas_payment_allocations` | `subscriptions_billing_payments` | 5 |
| `saas_payments` | `subscriptions_billing_payments` | 13 |
| `subscription_events` | `subscriptions_billing_payments` | 6 |
| `subscription_items` | `subscriptions_billing_payments` | 10 |
| `subscriptions` | `subscriptions_billing_payments` | 14 |
| `api_key_permissions` | `tenants_memberships_rbac` | 5 |
| `permissions` | `tenants_memberships_rbac` | 8 |
| `platform_role_assignments` | `tenants_memberships_rbac` | 6 |
| `role_permissions` | `tenants_memberships_rbac` | 5 |
| `roles` | `tenants_memberships_rbac` | 9 |
| `tenant_database_assignments` | `tenants_memberships_rbac` | 10 |
| `tenant_domains` | `tenants_memberships_rbac` | 9 |
| `tenant_entitlement_overrides` | `tenants_memberships_rbac` | 13 |
| `tenant_integrations` | `tenants_memberships_rbac` | 10 |
| `tenant_invitations` | `tenants_memberships_rbac` | 10 |
| `tenant_memberships` | `tenants_memberships_rbac` | 8 |
| `tenant_module_installation_events` | `tenants_memberships_rbac` | 8 |
| `tenant_module_installations` | `tenants_memberships_rbac` | 9 |
| `tenant_platform_settings` | `tenants_memberships_rbac` | 7 |
| `tenant_role_assignments` | `tenants_memberships_rbac` | 6 |
| `tenant_status_history` | `tenants_memberships_rbac` | 7 |
| `tenants` | `tenants_memberships_rbac` | 13 |
