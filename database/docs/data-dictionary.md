# Diccionario de datos

Catálogo obtenido de PostgreSQL 17.12 después de una instalación limpia. Incluye las tablas de identidad de conexión.

## platform_db

### authn.permissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| login_name | name | No |  |
| permission_code | text | No |  |

Restricciones

- `fk_permissions_principals` FOREIGN KEY (login_name) REFERENCES authn.principals(login_name) ON DELETE CASCADE
- `pk_permissions` PRIMARY KEY (login_name, permission_code)

### authn.principals

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| login_name | name | No |  |
| actor_user_id | uuid | No |  |
| tenant_id | uuid | Sí |  |
| tenant_membership_id | uuid | Sí |  |
| enabled | boolean | No | true |

Restricciones

- `pk_principals` PRIMARY KEY (login_name)

### public.api_key_permissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| api_key_id | uuid | No |  |
| key_scope | character varying(20) | No |  |
| permission_id | uuid | No |  |
| permission_scope | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_api_key_permissions_same_scope` CHECK (key_scope::text = permission_scope::text)
- `fk_api_key_permissions_key` FOREIGN KEY (api_key_id, key_scope) REFERENCES api_keys(id, key_scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_api_key_permissions_permission` FOREIGN KEY (permission_id, permission_scope) REFERENCES permissions(id, scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_api_key_permissions` PRIMARY KEY (api_key_id, permission_id)

### public.api_keys

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| key_scope | character varying(20) | No |  |
| tenant_id | uuid | Sí |  |
| created_by_user_id | uuid | No |  |
| key_name | character varying(120) | No |  |
| key_prefix | character varying(24) | No |  |
| key_hash | bytea | No |  |
| key_status | character varying(20) | No | 'active'::character varying |
| expires_at | timestamp with time zone | Sí |  |
| last_used_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| revoked_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_api_keys_revoked` CHECK (key_status::text = 'revoked'::text AND revoked_at IS NOT NULL OR key_status::text <> 'revoked'::text AND revoked_at IS NULL)
- `ck_api_keys_scope` CHECK (key_scope::text = 'platform'::text AND tenant_id IS NULL OR key_scope::text = 'tenant'::text AND tenant_id IS NOT NULL)
- `ck_api_keys_status` CHECK (key_status::text = ANY (ARRAY['active'::character varying, 'expired'::character varying, 'revoked'::character varying]::text[]))
- `fk_api_keys_created_by` FOREIGN KEY (created_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_api_keys_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_api_keys` PRIMARY KEY (id)
- `uq_api_keys_id_scope` UNIQUE (id, key_scope)
- `uq_api_keys_key_hash` UNIQUE (key_hash)

### public.audit_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | Sí |  |
| actor_user_id | uuid | Sí |  |
| event_code | character varying(120) | No |  |
| aggregate_type | character varying(120) | No |  |
| aggregate_id | character varying(160) | Sí |  |
| correlation_id | uuid | Sí |  |
| source_ip | inet | Sí |  |
| event_payload | jsonb | No | '{}'::jsonb |
| occurred_at | timestamp with time zone | No | now() |

Restricciones

- `fk_audit_events_actor` FOREIGN KEY (actor_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_audit_events_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_audit_events` PRIMARY KEY (id)

### public.capabilities

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| capability_code | character varying(120) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| value_type | character varying(20) | No | 'boolean'::character varying |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_capabilities_value_type` CHECK (value_type::text = ANY (ARRAY['boolean'::character varying, 'integer'::character varying, 'numeric'::character varying, 'text'::character varying]::text[]))
- `pk_capabilities` PRIMARY KEY (id)
- `uq_capabilities_code` UNIQUE (capability_code)
- `uq_capabilities_id_value_type` UNIQUE (id, value_type)

### public.data_stores

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| store_code | character varying(80) | No |  |
| store_kind | character varying(20) | No |  |
| database_engine | character varying(30) | No | 'postgresql'::character varying |
| environment | character varying(20) | No |  |
| host_name | character varying(255) | Sí |  |
| port_number | integer | Sí |  |
| database_name | character varying(120) | No |  |
| region_code | character varying(60) | Sí |  |
| connection_secret_ref | character varying(500) | No |  |
| store_status | character varying(20) | No | 'provisioning'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_data_stores_engine` CHECK (database_engine::text = 'postgresql'::text)
- `ck_data_stores_environment` CHECK (environment::text = ANY (ARRAY['development'::character varying, 'staging'::character varying, 'production'::character varying]::text[]))
- `ck_data_stores_kind` CHECK (store_kind::text = ANY (ARRAY['shared'::character varying, 'dedicated'::character varying]::text[]))
- `ck_data_stores_port` CHECK (port_number IS NULL OR port_number >= 1 AND port_number <= 65535)
- `ck_data_stores_status` CHECK (store_status::text = ANY (ARRAY['provisioning'::character varying, 'ready'::character varying, 'maintenance'::character varying, 'failed'::character varying, 'retired'::character varying]::text[]))
- `pk_data_stores` PRIMARY KEY (id)
- `uq_data_stores_code` UNIQUE (store_code)

### public.database_migration_runs

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| data_store_id | uuid | No |  |
| module_id | uuid | Sí |  |
| migration_name | character varying(180) | No |  |
| from_version | character varying(40) | Sí |  |
| to_version | character varying(40) | No |  |
| checksum | character varying(128) | No |  |
| migration_status | character varying(20) | No | 'pending'::character varying |
| started_at | timestamp with time zone | Sí |  |
| finished_at | timestamp with time zone | Sí |  |
| error_message | text | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_database_migration_runs_dates` CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
- `ck_database_migration_runs_status` CHECK (migration_status::text = ANY (ARRAY['pending'::character varying, 'running'::character varying, 'succeeded'::character varying, 'failed'::character varying, 'rolled_back'::character varying]::text[]))
- `fk_database_migration_runs_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_database_migration_runs_store` FOREIGN KEY (data_store_id) REFERENCES data_stores(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_database_migration_runs` PRIMARY KEY (id)
- `uq_database_migration_runs_store_migration` UNIQUE (data_store_id, migration_name, checksum)

### public.database_provisioning_jobs

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| data_store_id | uuid | Sí |  |
| requested_by_user_id | uuid | Sí |  |
| job_type | character varying(30) | No |  |
| job_status | character varying(20) | No | 'queued'::character varying |
| request_payload | jsonb | No | '{}'::jsonb |
| result_payload | jsonb | Sí |  |
| error_message | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| started_at | timestamp with time zone | Sí |  |
| finished_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_database_provisioning_jobs_dates` CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
- `ck_database_provisioning_jobs_status` CHECK (job_status::text = ANY (ARRAY['queued'::character varying, 'running'::character varying, 'succeeded'::character varying, 'failed'::character varying, 'cancelled'::character varying]::text[]))
- `ck_database_provisioning_jobs_type` CHECK (job_type::text = ANY (ARRAY['provision'::character varying, 'deprovision'::character varying, 'restore'::character varying, 'clone'::character varying, 'configure'::character varying]::text[]))
- `fk_database_provisioning_jobs_store` FOREIGN KEY (data_store_id) REFERENCES data_stores(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_database_provisioning_jobs_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_database_provisioning_jobs_user` FOREIGN KEY (requested_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_database_provisioning_jobs` PRIMARY KEY (id)

### public.external_identities

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| provider_code | character varying(60) | No |  |
| provider_subject | character varying(255) | No |  |
| email_at_provider | character varying(320) | Sí |  |
| linked_at | timestamp with time zone | No | now() |
| last_login_at | timestamp with time zone | Sí |  |

Restricciones

- `fk_external_identities_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_external_identities` PRIMARY KEY (id)
- `uq_external_identities_provider_subject` UNIQUE (provider_code, provider_subject)

### public.integration_providers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| provider_code | character varying(80) | No |  |
| name | character varying(160) | No |  |
| integration_type | character varying(40) | No |  |
| provider_status | character varying(20) | No | 'active'::character varying |
| documentation_url | text | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_integration_providers_status` CHECK (provider_status::text = ANY (ARRAY['active'::character varying, 'inactive'::character varying, 'deprecated'::character varying]::text[]))
- `pk_integration_providers` PRIMARY KEY (id)
- `uq_integration_providers_code` UNIQUE (provider_code)

### public.module_capabilities

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| module_id | uuid | No |  |
| capability_id | uuid | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `fk_module_capabilities_capability` FOREIGN KEY (capability_id) REFERENCES capabilities(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_module_capabilities_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_module_capabilities` PRIMARY KEY (module_id, capability_id)

### public.module_dependencies

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| module_id | uuid | No |  |
| depends_on_module_id | uuid | No |  |
| minimum_version | character varying(40) | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_module_dependencies_not_self` CHECK (module_id <> depends_on_module_id)
- `fk_module_dependencies_dependency` FOREIGN KEY (depends_on_module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_module_dependencies_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_module_dependencies` PRIMARY KEY (module_id, depends_on_module_id)

### public.module_versions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| module_id | uuid | No |  |
| version | character varying(40) | No |  |
| release_status | character varying(20) | No | 'draft'::character varying |
| released_at | timestamp with time zone | Sí |  |
| minimum_platform_version | character varying(40) | Sí |  |
| release_notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_module_versions_status` CHECK (release_status::text = ANY (ARRAY['draft'::character varying, 'released'::character varying, 'deprecated'::character varying, 'retired'::character varying]::text[]))
- `fk_module_versions_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_module_versions` PRIMARY KEY (id)
- `uq_module_versions_id_module` UNIQUE (id, module_id)
- `uq_module_versions_module_version` UNIQUE (module_id, version)

### public.modules

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| module_code | character varying(80) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| is_core | boolean | No | false |
| status | character varying(20) | No | 'active'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_modules_status` CHECK (status::text = ANY (ARRAY['draft'::character varying, 'active'::character varying, 'deprecated'::character varying, 'retired'::character varying]::text[]))
- `pk_modules` PRIMARY KEY (id)
- `uq_modules_code` UNIQUE (module_code)

### public.notification_deliveries

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| notification_id | uuid | No |  |
| attempt_number | smallint | No |  |
| delivery_status | character varying(20) | No | 'queued'::character varying |
| provider_code | character varying(60) | Sí |  |
| provider_message_id | character varying(255) | Sí |  |
| response_code | character varying(80) | Sí |  |
| error_message | text | Sí |  |
| attempted_at | timestamp with time zone | No | now() |
| completed_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_notification_deliveries_attempt` CHECK (attempt_number > 0)
- `ck_notification_deliveries_dates` CHECK (completed_at IS NULL OR completed_at >= attempted_at)
- `ck_notification_deliveries_status` CHECK (delivery_status::text = ANY (ARRAY['queued'::character varying, 'sending'::character varying, 'delivered'::character varying, 'failed'::character varying, 'cancelled'::character varying]::text[]))
- `fk_notification_deliveries_notification` FOREIGN KEY (notification_id) REFERENCES notifications(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_notification_deliveries` PRIMARY KEY (id)
- `uq_notification_deliveries_attempt` UNIQUE (notification_id, attempt_number)

### public.notification_templates

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| template_code | character varying(120) | No |  |
| channel | character varying(20) | No |  |
| locale | character varying(20) | No | 'es-CO'::character varying |
| subject_template | text | Sí |  |
| body_template | text | No |  |
| template_status | character varying(20) | No | 'active'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_notification_templates_channel` CHECK (channel::text = ANY (ARRAY['email'::character varying, 'sms'::character varying, 'push'::character varying, 'in_app'::character varying, 'webhook'::character varying]::text[]))
- `ck_notification_templates_status` CHECK (template_status::text = ANY (ARRAY['active'::character varying, 'inactive'::character varying, 'retired'::character varying]::text[]))
- `pk_notification_templates` PRIMARY KEY (id)
- `uq_notification_templates_code_channel_locale` UNIQUE (template_code, channel, locale)

### public.notifications

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | Sí |  |
| user_id | uuid | No |  |
| template_id | uuid | Sí |  |
| channel | character varying(20) | No |  |
| subject | text | Sí |  |
| body | text | No |  |
| notification_status | character varying(20) | No | 'queued'::character varying |
| scheduled_at | timestamp with time zone | Sí |  |
| sent_at | timestamp with time zone | Sí |  |
| read_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_notifications_channel` CHECK (channel::text = ANY (ARRAY['email'::character varying, 'sms'::character varying, 'push'::character varying, 'in_app'::character varying, 'webhook'::character varying]::text[]))
- `ck_notifications_status` CHECK (notification_status::text = ANY (ARRAY['queued'::character varying, 'sending'::character varying, 'sent'::character varying, 'failed'::character varying, 'read'::character varying, 'cancelled'::character varying]::text[]))
- `fk_notifications_template` FOREIGN KEY (template_id) REFERENCES notification_templates(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_notifications_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_notifications_tenant_membership` FOREIGN KEY (tenant_id, user_id) REFERENCES tenant_memberships(tenant_id, user_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_notifications_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_notifications` PRIMARY KEY (id)

### public.payment_attempts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| payment_id | uuid | No |  |
| attempt_number | smallint | No |  |
| attempt_status | character varying(20) | No | 'created'::character varying |
| provider_reference | character varying(255) | Sí |  |
| request_reference | character varying(255) | Sí |  |
| response_code | character varying(80) | Sí |  |
| error_message | text | Sí |  |
| started_at | timestamp with time zone | No | now() |
| finished_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_payment_attempts_dates` CHECK (finished_at IS NULL OR finished_at >= started_at)
- `ck_payment_attempts_number` CHECK (attempt_number > 0)
- `ck_payment_attempts_status` CHECK (attempt_status::text = ANY (ARRAY['created'::character varying, 'processing'::character varying, 'succeeded'::character varying, 'failed'::character varying, 'cancelled'::character varying]::text[]))
- `fk_payment_attempts_payment` FOREIGN KEY (payment_id, tenant_id) REFERENCES saas_payments(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payment_attempts` PRIMARY KEY (id)
- `uq_payment_attempts_id_tenant` UNIQUE (id, tenant_id)
- `uq_payment_attempts_number` UNIQUE (payment_id, attempt_number)

### public.payment_methods

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| provider_code | character varying(60) | No |  |
| method_type | character varying(30) | No |  |
| provider_method_token | character varying(255) | No |  |
| card_brand | character varying(40) | Sí |  |
| card_last_four | character(4) | Sí |  |
| expiry_month | smallint | Sí |  |
| expiry_year | smallint | Sí |  |
| is_default | boolean | No | false |
| method_status | character varying(20) | No | 'active'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_payment_methods_expiry` CHECK (expiry_month IS NULL AND expiry_year IS NULL OR expiry_month IS NOT NULL AND expiry_year IS NOT NULL AND expiry_month >= 1 AND expiry_month <= 12 AND expiry_year >= 2000 AND expiry_year <= 2200)
- `ck_payment_methods_last_four` CHECK (card_last_four IS NULL OR card_last_four ~ '^[0-9]{4}$'::text)
- `ck_payment_methods_status` CHECK (method_status::text = ANY (ARRAY['active'::character varying, 'disabled'::character varying, 'expired'::character varying]::text[]))
- `ck_payment_methods_type` CHECK (method_type::text = ANY (ARRAY['card'::character varying, 'bank_account'::character varying, 'wallet'::character varying, 'other'::character varying]::text[]))
- `fk_payment_methods_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payment_methods` PRIMARY KEY (id)
- `uq_payment_methods_id_tenant` UNIQUE (id, tenant_id)
- `uq_payment_methods_provider_token` UNIQUE (provider_code, provider_method_token)

### public.payment_provider_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| payment_attempt_id | uuid | No |  |
| provider_code | character varying(60) | No |  |
| provider_event_id | character varying(255) | No |  |
| event_type | character varying(100) | No |  |
| event_payload | jsonb | No |  |
| received_at | timestamp with time zone | No | now() |
| processed_at | timestamp with time zone | Sí |  |

Restricciones

- `fk_payment_provider_events_attempt` FOREIGN KEY (payment_attempt_id) REFERENCES payment_attempts(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payment_provider_events` PRIMARY KEY (id)
- `uq_payment_provider_events_provider_event` UNIQUE (provider_code, provider_event_id)

### public.payment_refunds

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| payment_id | uuid | No |  |
| provider_refund_id | character varying(255) | Sí |  |
| refund_status | character varying(20) | No | 'pending'::character varying |
| amount | numeric(20,6) | No |  |
| reason | text | Sí |  |
| requested_at | timestamp with time zone | No | now() |
| completed_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_payment_refunds_amount` CHECK (amount > 0::numeric)
- `ck_payment_refunds_dates` CHECK (completed_at IS NULL OR completed_at >= requested_at)
- `ck_payment_refunds_status` CHECK (refund_status::text = ANY (ARRAY['pending'::character varying, 'succeeded'::character varying, 'failed'::character varying, 'cancelled'::character varying]::text[]))
- `fk_payment_refunds_payment` FOREIGN KEY (payment_id, tenant_id) REFERENCES saas_payments(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payment_refunds` PRIMARY KEY (id)
- `trg_validate_saas_payment_refund_rows` TRIGGER DEFERRABLE INITIALLY DEFERRED

### public.permissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| scope | character varying(20) | No |  |
| permission_code | character varying(120) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| resource | character varying(100) | No |  |
| action | character varying(60) | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_permissions_scope` CHECK (scope::text = ANY (ARRAY['platform'::character varying, 'tenant'::character varying]::text[]))
- `pk_permissions` PRIMARY KEY (id)
- `uq_permissions_id_scope` UNIQUE (id, scope)
- `uq_permissions_scope_code` UNIQUE (scope, permission_code)

### public.plan_prices

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| plan_version_id | uuid | No |  |
| currency_code | character(3) | No |  |
| billing_interval | character varying(20) | No |  |
| billing_interval_count | smallint | No | 1 |
| unit_price | numeric(20,6) | No |  |
| tax_inclusive | boolean | No | false |
| valid_from | timestamp with time zone | No |  |
| valid_until | timestamp with time zone | Sí |  |
| is_active | boolean | No | true |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_plan_prices_amount` CHECK (unit_price >= 0::numeric)
- `ck_plan_prices_currency` CHECK (currency_code ~ '^[A-Z]{3}$'::text)
- `ck_plan_prices_interval` CHECK (billing_interval::text = ANY (ARRAY['day'::character varying, 'week'::character varying, 'month'::character varying, 'year'::character varying, 'one_time'::character varying]::text[]))
- `ck_plan_prices_interval_count` CHECK (billing_interval_count > 0)
- `ck_plan_prices_period` CHECK (valid_until IS NULL OR valid_until > valid_from)
- `ex_plan_prices_no_overlapping_periods` EXCLUDE USING gist (plan_version_id WITH =, currency_code WITH =, billing_interval WITH =, billing_interval_count WITH =, tstzrange(valid_from, COALESCE(valid_until, 'infinity'::timestamp with time zone), '[)'::text) WITH &&) WHERE (is_active)
- `fk_plan_prices_plan_version` FOREIGN KEY (plan_version_id) REFERENCES plan_versions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_plan_prices` PRIMARY KEY (id)
- `uq_plan_prices_id_version` UNIQUE (id, plan_version_id)

### public.plan_version_entitlements

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| plan_version_id | uuid | No |  |
| capability_id | uuid | No |  |
| value_type | character varying(20) | No |  |
| boolean_value | boolean | Sí |  |
| integer_value | bigint | Sí |  |
| numeric_value | numeric(20,6) | Sí |  |
| text_value | text | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_plan_entitlements_value_type` CHECK (value_type::text = 'boolean'::text AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL OR value_type::text = 'integer'::text AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL OR value_type::text = 'numeric'::text AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL OR value_type::text = 'text'::text AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
- `fk_plan_entitlements_capability_type` FOREIGN KEY (capability_id, value_type) REFERENCES capabilities(id, value_type) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_plan_entitlements_version` FOREIGN KEY (plan_version_id) REFERENCES plan_versions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_plan_version_entitlements` PRIMARY KEY (id)
- `uq_plan_version_entitlements` UNIQUE (plan_version_id, capability_id)

### public.plan_versions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| plan_id | uuid | No |  |
| version_number | integer | No |  |
| version_status | character varying(20) | No | 'draft'::character varying |
| effective_from | timestamp with time zone | Sí |  |
| effective_until | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| published_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_plan_versions_number` CHECK (version_number > 0)
- `ck_plan_versions_period` CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from)
- `ck_plan_versions_status` CHECK (version_status::text = ANY (ARRAY['draft'::character varying, 'published'::character varying, 'retired'::character varying]::text[]))
- `fk_plan_versions_plan` FOREIGN KEY (plan_id) REFERENCES plans(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_plan_versions` PRIMARY KEY (id)
- `uq_plan_versions_id_plan` UNIQUE (id, plan_id)
- `uq_plan_versions_plan_version` UNIQUE (plan_id, version_number)

### public.plans

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| plan_code | character varying(80) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| is_public | boolean | No | true |
| plan_status | character varying(20) | No | 'draft'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_plans_status` CHECK (plan_status::text = ANY (ARRAY['draft'::character varying, 'active'::character varying, 'archived'::character varying]::text[]))
- `pk_plans` PRIMARY KEY (id)
- `uq_plans_code` UNIQUE (plan_code)

### public.platform_role_assignments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| role_id | uuid | No |  |
| role_scope | character varying(20) | No | 'platform'::character varying |
| assigned_by_user_id | uuid | Sí |  |
| assigned_at | timestamp with time zone | No | now() |

Restricciones

- `ck_platform_role_assignments_scope` CHECK (role_scope::text = 'platform'::text)
- `fk_platform_role_assignments_assigned_by` FOREIGN KEY (assigned_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_platform_role_assignments_role` FOREIGN KEY (role_id, role_scope) REFERENCES roles(id, scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_platform_role_assignments_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_platform_role_assignments` PRIMARY KEY (id)
- `uq_platform_role_assignments_user_role` UNIQUE (user_id, role_id)

### public.platform_settings

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| setting_key | character varying(160) | No |  |
| setting_value | jsonb | No |  |
| description | text | Sí |  |
| is_sensitive | boolean | No | false |
| updated_by_user_id | uuid | Sí |  |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `fk_platform_settings_updated_by` FOREIGN KEY (updated_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_platform_settings` PRIMARY KEY (setting_key)

### public.role_permissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| role_id | uuid | No |  |
| role_scope | character varying(20) | No |  |
| permission_id | uuid | No |  |
| permission_scope | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_role_permissions_same_scope` CHECK (role_scope::text = permission_scope::text)
- `fk_role_permissions_permission` FOREIGN KEY (permission_id, permission_scope) REFERENCES permissions(id, scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_role_permissions_role` FOREIGN KEY (role_id, role_scope) REFERENCES roles(id, scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_role_permissions` PRIMARY KEY (role_id, permission_id)

### public.roles

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| scope | character varying(20) | No |  |
| role_code | character varying(80) | No |  |
| name | character varying(120) | No |  |
| description | text | Sí |  |
| is_system | boolean | No | false |
| status | character varying(20) | No | 'active'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_roles_scope` CHECK (scope::text = ANY (ARRAY['platform'::character varying, 'tenant'::character varying]::text[]))
- `ck_roles_status` CHECK (status::text = ANY (ARRAY['active'::character varying, 'inactive'::character varying, 'retired'::character varying]::text[]))
- `pk_roles` PRIMARY KEY (id)
- `uq_roles_id_scope` UNIQUE (id, scope)
- `uq_roles_scope_code` UNIQUE (scope, role_code)

### public.saas_billing_profiles

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| legal_name | character varying(250) | No |  |
| tax_identifier | character varying(100) | Sí |  |
| billing_email | character varying(320) | No |  |
| country_code | character(2) | No |  |
| administrative_area | character varying(120) | Sí |  |
| city | character varying(120) | No |  |
| postal_code | character varying(20) | Sí |  |
| address_line_1 | character varying(250) | No |  |
| address_line_2 | character varying(250) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_saas_billing_profiles_country` CHECK (country_code ~ '^[A-Z]{2}$'::text)
- `fk_saas_billing_profiles_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saas_billing_profiles` PRIMARY KEY (id)
- `uq_saas_billing_profiles_tenant` UNIQUE (tenant_id)

### public.saas_invoice_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| invoice_id | uuid | No |  |
| line_number | integer | No |  |
| description | character varying(500) | No |  |
| quantity | numeric(18,4) | No |  |
| unit_price | numeric(20,6) | No |  |
| tax_rate | numeric(12,8) | No | 0 |
| subtotal_amount | numeric(20,6) | No |  |
| tax_amount | numeric(20,6) | No |  |
| total_amount | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_saas_invoice_lines_line_number` CHECK (line_number > 0)
- `ck_saas_invoice_lines_values` CHECK (quantity > 0::numeric AND unit_price >= 0::numeric AND tax_rate >= 0::numeric AND subtotal_amount >= 0::numeric AND tax_amount >= 0::numeric AND total_amount = (subtotal_amount + tax_amount))
- `fk_saas_invoice_lines_invoice` FOREIGN KEY (invoice_id, tenant_id) REFERENCES saas_invoices(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saas_invoice_lines` PRIMARY KEY (id)
- `trg_validate_saas_invoice_line_rows` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_saas_invoice_lines_number` UNIQUE (invoice_id, line_number)

### public.saas_invoices

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| subscription_id | uuid | Sí |  |
| invoice_number | character varying(60) | No |  |
| invoice_status | character varying(20) | No | 'draft'::character varying |
| issued_at | timestamp with time zone | Sí |  |
| due_at | timestamp with time zone | Sí |  |
| currency_code | character(3) | No |  |
| customer_legal_name | character varying(250) | No |  |
| customer_tax_identifier | character varying(100) | Sí |  |
| billing_email | character varying(320) | No |  |
| billing_address | text | No |  |
| subtotal_amount | numeric(20,6) | No | 0 |
| tax_amount | numeric(20,6) | No | 0 |
| total_amount | numeric(20,6) | No | 0 |
| paid_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_saas_invoices_amounts` CHECK (subtotal_amount >= 0::numeric AND tax_amount >= 0::numeric AND total_amount >= 0::numeric AND total_amount = (subtotal_amount + tax_amount))
- `ck_saas_invoices_currency` CHECK (currency_code ~ '^[A-Z]{3}$'::text)
- `ck_saas_invoices_dates` CHECK (due_at IS NULL OR issued_at IS NULL OR due_at >= issued_at)
- `ck_saas_invoices_status` CHECK (invoice_status::text = ANY (ARRAY['draft'::character varying, 'issued'::character varying, 'partially_paid'::character varying, 'paid'::character varying, 'void'::character varying, 'overdue'::character varying]::text[]))
- `fk_saas_invoices_subscription` FOREIGN KEY (subscription_id, tenant_id) REFERENCES subscriptions(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_saas_invoices_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saas_invoices` PRIMARY KEY (id)
- `trg_validate_saas_invoice_updates` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_saas_invoices_id_tenant` UNIQUE (id, tenant_id)
- `uq_saas_invoices_tenant_number` UNIQUE (tenant_id, invoice_number)

### public.saas_payment_allocations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| payment_id | uuid | No |  |
| invoice_id | uuid | No |  |
| allocated_amount | numeric(20,6) | No |  |
| allocated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_saas_payment_allocations_amount` CHECK (allocated_amount > 0::numeric)
- `fk_saas_payment_allocations_invoice` FOREIGN KEY (invoice_id, tenant_id) REFERENCES saas_invoices(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_saas_payment_allocations_payment` FOREIGN KEY (payment_id, tenant_id) REFERENCES saas_payments(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saas_payment_allocations` PRIMARY KEY (tenant_id, payment_id, invoice_id)
- `trg_validate_saas_payment_allocation_rows` TRIGGER DEFERRABLE INITIALLY DEFERRED

### public.saas_payments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| payment_method_id | uuid | Sí |  |
| provider_code | character varying(60) | No |  |
| provider_payment_id | character varying(255) | Sí |  |
| idempotency_key | character varying(160) | Sí |  |
| payment_status | character varying(20) | No | 'pending'::character varying |
| amount | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| authorized_at | timestamp with time zone | Sí |  |
| captured_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_saas_payments_amount` CHECK (amount > 0::numeric)
- `ck_saas_payments_currency` CHECK (currency_code ~ '^[A-Z]{3}$'::text)
- `ck_saas_payments_status` CHECK (payment_status::text = ANY (ARRAY['pending'::character varying, 'authorized'::character varying, 'captured'::character varying, 'failed'::character varying, 'partially_refunded'::character varying, 'refunded'::character varying, 'cancelled'::character varying]::text[]))
- `fk_saas_payments_method` FOREIGN KEY (payment_method_id, tenant_id) REFERENCES payment_methods(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_saas_payments_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saas_payments` PRIMARY KEY (id)
- `trg_validate_saas_payment_updates` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_saas_payments_id_tenant` UNIQUE (id, tenant_id)

### public.security_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | Sí |  |
| user_id | uuid | Sí |  |
| event_code | character varying(120) | No |  |
| severity | character varying(20) | No |  |
| source_ip | inet | Sí |  |
| user_agent | text | Sí |  |
| details | jsonb | No | '{}'::jsonb |
| occurred_at | timestamp with time zone | No | now() |
| resolved_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_security_events_resolved` CHECK (resolved_at IS NULL OR resolved_at >= occurred_at)
- `ck_security_events_severity` CHECK (severity::text = ANY (ARRAY['info'::character varying, 'low'::character varying, 'medium'::character varying, 'high'::character varying, 'critical'::character varying]::text[]))
- `fk_security_events_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_security_events_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_security_events` PRIMARY KEY (id)

### public.subscription_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| subscription_id | uuid | No |  |
| event_type | character varying(60) | No |  |
| description | text | Sí |  |
| event_payload | jsonb | No | '{}'::jsonb |
| occurred_at | timestamp with time zone | No | now() |

Restricciones

- `fk_subscription_events_subscription` FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_subscription_events` PRIMARY KEY (id)

### public.subscription_items

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| subscription_id | uuid | No |  |
| item_code | character varying(100) | No |  |
| description | character varying(250) | No |  |
| item_type | character varying(30) | No |  |
| module_id | uuid | Sí |  |
| quantity | numeric(18,4) | No | 1 |
| unit_price | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_subscription_items_currency` CHECK (currency_code ~ '^[A-Z]{3}$'::text)
- `ck_subscription_items_module` CHECK (item_type::text = 'module'::text AND module_id IS NOT NULL OR item_type::text <> 'module'::text AND module_id IS NULL)
- `ck_subscription_items_price` CHECK (unit_price >= 0::numeric)
- `ck_subscription_items_quantity` CHECK (quantity > 0::numeric)
- `ck_subscription_items_type` CHECK (item_type::text = ANY (ARRAY['module'::character varying, 'seat'::character varying, 'usage'::character varying, 'service'::character varying, 'discount'::character varying, 'other'::character varying]::text[]))
- `fk_subscription_items_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_subscription_items_subscription` FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_subscription_items` PRIMARY KEY (id)

### public.subscriptions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| plan_id | uuid | No |  |
| plan_version_id | uuid | No |  |
| plan_price_id | uuid | Sí |  |
| subscription_status | character varying(20) | No | 'trialing'::character varying |
| started_at | timestamp with time zone | No | now() |
| trial_ends_at | timestamp with time zone | Sí |  |
| current_period_start | timestamp with time zone | Sí |  |
| current_period_end | timestamp with time zone | Sí |  |
| cancel_at_period_end | boolean | No | false |
| cancelled_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_subscriptions_period` CHECK (current_period_end IS NULL OR current_period_start IS NULL OR current_period_end > current_period_start)
- `ck_subscriptions_status` CHECK (subscription_status::text = ANY (ARRAY['trialing'::character varying, 'active'::character varying, 'past_due'::character varying, 'paused'::character varying, 'cancelled'::character varying, 'expired'::character varying]::text[]))
- `ck_subscriptions_trial` CHECK (trial_ends_at IS NULL OR trial_ends_at >= started_at)
- `fk_subscriptions_plan_price` FOREIGN KEY (plan_price_id, plan_version_id) REFERENCES plan_prices(id, plan_version_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_subscriptions_plan_version` FOREIGN KEY (plan_version_id, plan_id) REFERENCES plan_versions(id, plan_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_subscriptions_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_subscriptions` PRIMARY KEY (id)
- `uq_subscriptions_id_tenant` UNIQUE (id, tenant_id)

### public.tenant_database_assignments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| data_store_id | uuid | No |  |
| assignment_purpose | character varying(30) | No |  |
| module_id | uuid | Sí |  |
| schema_name | character varying(120) | No | 'public'::character varying |
| assignment_status | character varying(20) | No | 'active'::character varying |
| assigned_at | timestamp with time zone | No | now() |
| ended_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_database_assignments_dates` CHECK (ended_at IS NULL OR ended_at > assigned_at)
- `ck_tenant_database_assignments_module` CHECK (assignment_purpose::text = 'extension'::text AND module_id IS NOT NULL OR assignment_purpose::text <> 'extension'::text AND module_id IS NULL)
- `ck_tenant_database_assignments_purpose` CHECK (assignment_purpose::text = ANY (ARRAY['core'::character varying, 'extension'::character varying, 'analytics'::character varying, 'documents'::character varying]::text[]))
- `ck_tenant_database_assignments_status` CHECK (assignment_status::text = ANY (ARRAY['active'::character varying, 'inactive'::character varying, 'migration'::character varying, 'failed'::character varying]::text[]))
- `fk_tenant_database_assignments_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_database_assignments_store` FOREIGN KEY (data_store_id) REFERENCES data_stores(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_database_assignments_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_database_assignments` PRIMARY KEY (id)

### public.tenant_domains

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| domain_name | character varying(253) | No |  |
| domain_normalized | character varying(253) | Sí | GENERATED lower(btrim((domain_name)::text)) |
| is_primary | boolean | No | false |
| verification_status | character varying(20) | No | 'pending'::character varying |
| verification_token_hash | bytea | Sí |  |
| verified_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_domains_domain_not_empty` CHECK (domain_normalized::text <> ''::text)
- `ck_tenant_domains_status` CHECK (verification_status::text = ANY (ARRAY['pending'::character varying, 'verified'::character varying, 'failed'::character varying, 'disabled'::character varying]::text[]))
- `ck_tenant_domains_verified_at` CHECK (verification_status::text = 'verified'::text AND verified_at IS NOT NULL OR verification_status::text <> 'verified'::text)
- `fk_tenant_domains_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_domains` PRIMARY KEY (id)
- `uq_tenant_domains_domain` UNIQUE (domain_normalized)

### public.tenant_entitlement_overrides

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| capability_id | uuid | No |  |
| value_type | character varying(20) | No |  |
| boolean_value | boolean | Sí |  |
| integer_value | bigint | Sí |  |
| numeric_value | numeric(20,6) | Sí |  |
| text_value | text | Sí |  |
| reason | text | No |  |
| valid_from | timestamp with time zone | No | now() |
| valid_until | timestamp with time zone | Sí |  |
| created_by_user_id | uuid | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_entitlement_overrides_period` CHECK (valid_until IS NULL OR valid_until > valid_from)
- `ck_tenant_entitlement_overrides_value` CHECK (value_type::text = 'boolean'::text AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL OR value_type::text = 'integer'::text AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL OR value_type::text = 'numeric'::text AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL OR value_type::text = 'text'::text AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
- `ex_tenant_entitlement_overrides_period` EXCLUDE USING gist (tenant_id WITH =, capability_id WITH =, tstzrange(valid_from, COALESCE(valid_until, 'infinity'::timestamp with time zone), '[)'::text) WITH &&)
- `fk_tenant_entitlement_overrides_capability` FOREIGN KEY (capability_id, value_type) REFERENCES capabilities(id, value_type) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_entitlement_overrides_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_entitlement_overrides_user` FOREIGN KEY (created_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_entitlement_overrides` PRIMARY KEY (id)

### public.tenant_integrations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| provider_id | uuid | No |  |
| integration_status | character varying(20) | No | 'pending'::character varying |
| external_account_ref | character varying(255) | Sí |  |
| connection_secret_ref | character varying(500) | Sí |  |
| configuration | jsonb | No | '{}'::jsonb |
| connected_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_integrations_status` CHECK (integration_status::text = ANY (ARRAY['pending'::character varying, 'connected'::character varying, 'disabled'::character varying, 'error'::character varying, 'revoked'::character varying]::text[]))
- `fk_tenant_integrations_provider` FOREIGN KEY (provider_id) REFERENCES integration_providers(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_integrations_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_integrations` PRIMARY KEY (id)
- `uq_tenant_integrations_id_tenant` UNIQUE (id, tenant_id)
- `uq_tenant_integrations_tenant_provider` UNIQUE (tenant_id, provider_id)

### public.tenant_invitations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| invited_email | character varying(320) | No |  |
| invited_email_normalized | character varying(320) | Sí | GENERATED lower(btrim((invited_email)::text)) |
| invitation_token_hash | bytea | No |  |
| invitation_status | character varying(20) | No | 'pending'::character varying |
| invited_by_user_id | uuid | No |  |
| expires_at | timestamp with time zone | No |  |
| accepted_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_invitations_accepted_at` CHECK (invitation_status::text = 'accepted'::text AND accepted_at IS NOT NULL OR invitation_status::text <> 'accepted'::text)
- `ck_tenant_invitations_email_not_empty` CHECK (invited_email_normalized::text <> ''::text)
- `ck_tenant_invitations_expiration` CHECK (expires_at > created_at)
- `ck_tenant_invitations_status` CHECK (invitation_status::text = ANY (ARRAY['pending'::character varying, 'accepted'::character varying, 'expired'::character varying, 'revoked'::character varying]::text[]))
- `fk_tenant_invitations_invited_by` FOREIGN KEY (invited_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_invitations_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_invitations` PRIMARY KEY (id)
- `uq_tenant_invitations_token` UNIQUE (invitation_token_hash)

### public.tenant_memberships

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| user_id | uuid | No |  |
| membership_status | character varying(20) | No | 'invited'::character varying |
| joined_at | timestamp with time zone | Sí |  |
| suspended_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_memberships_status` CHECK (membership_status::text = ANY (ARRAY['invited'::character varying, 'active'::character varying, 'suspended'::character varying, 'revoked'::character varying]::text[]))
- `fk_tenant_memberships_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_memberships_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_memberships` PRIMARY KEY (id)
- `uq_tenant_memberships_id_tenant_user` UNIQUE (id, tenant_id, user_id)
- `uq_tenant_memberships_tenant_user` UNIQUE (tenant_id, user_id)

### public.tenant_module_installation_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| installation_id | uuid | No |  |
| event_type | character varying(40) | No |  |
| previous_status | character varying(20) | Sí |  |
| new_status | character varying(20) | Sí |  |
| message | text | Sí |  |
| performed_by_user_id | uuid | Sí |  |
| occurred_at | timestamp with time zone | No | now() |

Restricciones

- `fk_tenant_module_installation_events_installation` FOREIGN KEY (installation_id) REFERENCES tenant_module_installations(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_module_installation_events_user` FOREIGN KEY (performed_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_module_installation_events` PRIMARY KEY (id)

### public.tenant_module_installations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| module_id | uuid | No |  |
| module_version_id | uuid | No |  |
| installation_status | character varying(20) | No | 'pending'::character varying |
| installed_at | timestamp with time zone | Sí |  |
| installed_by_user_id | uuid | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_module_installations_status` CHECK (installation_status::text = ANY (ARRAY['pending'::character varying, 'installing'::character varying, 'active'::character varying, 'failed'::character varying, 'updating'::character varying, 'disabled'::character varying, 'uninstalled'::character varying]::text[]))
- `fk_tenant_module_installations_module` FOREIGN KEY (module_id) REFERENCES modules(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_module_installations_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_module_installations_user` FOREIGN KEY (installed_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_module_installations_version` FOREIGN KEY (module_version_id, module_id) REFERENCES module_versions(id, module_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_module_installations` PRIMARY KEY (id)
- `uq_tenant_module_installations_id_tenant` UNIQUE (id, tenant_id)
- `uq_tenant_module_installations_tenant_module` UNIQUE (tenant_id, module_id)

### public.tenant_platform_settings

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| setting_key | character varying(160) | No |  |
| setting_value | jsonb | No |  |
| updated_by_user_id | uuid | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `fk_tenant_platform_settings_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_platform_settings_user` FOREIGN KEY (updated_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_platform_settings` PRIMARY KEY (id)
- `uq_tenant_platform_settings_key` UNIQUE (tenant_id, setting_key)

### public.tenant_role_assignments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| membership_id | uuid | No |  |
| role_id | uuid | No |  |
| role_scope | character varying(20) | No | 'tenant'::character varying |
| assigned_by_user_id | uuid | Sí |  |
| assigned_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_role_assignments_scope` CHECK (role_scope::text = 'tenant'::text)
- `fk_tenant_role_assignments_assigned_by` FOREIGN KEY (assigned_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_role_assignments_membership` FOREIGN KEY (membership_id) REFERENCES tenant_memberships(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_role_assignments_role` FOREIGN KEY (role_id, role_scope) REFERENCES roles(id, scope) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_role_assignments` PRIMARY KEY (id)
- `uq_tenant_role_assignments_membership_role` UNIQUE (membership_id, role_id)

### public.tenant_status_history

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| previous_status | character varying(20) | Sí |  |
| new_status | character varying(20) | No |  |
| reason | text | Sí |  |
| changed_by_user_id | uuid | Sí |  |
| changed_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenant_status_history_new_status` CHECK (new_status::text = ANY (ARRAY['pending'::character varying, 'trial'::character varying, 'active'::character varying, 'suspended'::character varying, 'cancelled'::character varying, 'deleted'::character varying]::text[]))
- `ck_tenant_status_history_previous_status` CHECK (previous_status IS NULL OR (previous_status::text = ANY (ARRAY['pending'::character varying, 'trial'::character varying, 'active'::character varying, 'suspended'::character varying, 'cancelled'::character varying, 'deleted'::character varying]::text[])))
- `fk_tenant_status_history_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tenant_status_history_user` FOREIGN KEY (changed_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenant_status_history` PRIMARY KEY (id)

### public.tenants

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_code | character varying(50) | No |  |
| name | character varying(180) | No |  |
| legal_name | character varying(250) | Sí |  |
| status | character varying(20) | No | 'pending'::character varying |
| country_code | character(2) | Sí |  |
| default_locale | character varying(20) | No | 'es-CO'::character varying |
| time_zone | character varying(80) | No | 'America/Bogota'::character varying |
| created_by_user_id | uuid | Sí |  |
| suspended_at | timestamp with time zone | Sí |  |
| deleted_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_tenants_code_not_empty` CHECK (btrim(tenant_code::text) <> ''::text)
- `ck_tenants_country_code` CHECK (country_code IS NULL OR country_code ~ '^[A-Z]{2}$'::text)
- `ck_tenants_name_not_empty` CHECK (btrim(name::text) <> ''::text)
- `ck_tenants_status` CHECK (status::text = ANY (ARRAY['pending'::character varying, 'trial'::character varying, 'active'::character varying, 'suspended'::character varying, 'cancelled'::character varying, 'deleted'::character varying]::text[]))
- `fk_tenants_created_by` FOREIGN KEY (created_by_user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tenants` PRIMARY KEY (id)
- `uq_tenants_tenant_code` UNIQUE (tenant_code)

### public.usage_alerts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| metric_id | uuid | No |  |
| alert_code | character varying(100) | No |  |
| comparison_operator | character varying(10) | No |  |
| threshold_value | numeric(24,6) | No |  |
| alert_status | character varying(20) | No | 'active'::character varying |
| last_triggered_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_usage_alerts_operator` CHECK (comparison_operator::text = ANY (ARRAY['>'::character varying, '>='::character varying, '<'::character varying, '<='::character varying, '='::character varying]::text[]))
- `ck_usage_alerts_status` CHECK (alert_status::text = ANY (ARRAY['active'::character varying, 'paused'::character varying, 'deleted'::character varying]::text[]))
- `fk_usage_alerts_metric` FOREIGN KEY (metric_id) REFERENCES usage_metric_definitions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_usage_alerts_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_usage_alerts` PRIMARY KEY (id)
- `uq_usage_alerts_tenant_code` UNIQUE (tenant_id, alert_code)

### public.usage_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| metric_id | uuid | No |  |
| quantity | numeric(20,6) | No |  |
| occurred_at | timestamp with time zone | No |  |
| source_code | character varying(80) | No |  |
| idempotency_key | character varying(160) | Sí |  |
| event_attributes | jsonb | No | '{}'::jsonb |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_usage_events_quantity` CHECK (quantity >= 0::numeric)
- `fk_usage_events_metric` FOREIGN KEY (metric_id) REFERENCES usage_metric_definitions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_usage_events_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_usage_events` PRIMARY KEY (id)

### public.usage_metric_definitions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| metric_code | character varying(100) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| unit_code | character varying(40) | No |  |
| aggregation_type | character varying(20) | No | 'sum'::character varying |
| is_billable | boolean | No | false |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_usage_metric_definitions_aggregation` CHECK (aggregation_type::text = ANY (ARRAY['sum'::character varying, 'count'::character varying, 'max'::character varying, 'min'::character varying, 'last'::character varying]::text[]))
- `pk_usage_metric_definitions` PRIMARY KEY (id)
- `uq_usage_metric_definitions_code` UNIQUE (metric_code)

### public.usage_period_aggregates

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| metric_id | uuid | No |  |
| period_start | timestamp with time zone | No |  |
| period_end | timestamp with time zone | No |  |
| aggregate_value | numeric(24,6) | No |  |
| event_count | bigint | No | 0 |
| calculated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_usage_period_aggregates_count` CHECK (event_count >= 0)
- `ck_usage_period_aggregates_period` CHECK (period_end > period_start)
- `fk_usage_period_aggregates_metric` FOREIGN KEY (metric_id) REFERENCES usage_metric_definitions(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_usage_period_aggregates_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_usage_period_aggregates` PRIMARY KEY (id)
- `uq_usage_period_aggregates_grain` UNIQUE (tenant_id, metric_id, period_start, period_end)

### public.user_authenticators

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| authenticator_type | character varying(20) | No |  |
| password_hash | text | Sí |  |
| credential_id | bytea | Sí |  |
| credential_public_key | bytea | Sí |  |
| sign_count | bigint | No | 0 |
| display_label | character varying(120) | Sí |  |
| last_used_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_user_authenticators_credential` CHECK (authenticator_type::text = 'password'::text AND password_hash IS NOT NULL AND credential_id IS NULL AND credential_public_key IS NULL OR authenticator_type::text = 'passkey'::text AND password_hash IS NULL AND credential_id IS NOT NULL AND credential_public_key IS NOT NULL)
- `ck_user_authenticators_sign_count` CHECK (sign_count >= 0)
- `ck_user_authenticators_type` CHECK (authenticator_type::text = ANY (ARRAY['password'::character varying, 'passkey'::character varying]::text[]))
- `fk_user_authenticators_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_user_authenticators` PRIMARY KEY (id)

### public.user_email_addresses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| email | character varying(320) | No |  |
| email_normalized | character varying(320) | Sí | GENERATED lower(btrim((email)::text)) |
| is_primary | boolean | No | false |
| verified_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_user_emails_not_empty` CHECK (email_normalized::text <> ''::text)
- `fk_user_emails_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_user_email_addresses` PRIMARY KEY (id)
- `uq_user_emails_normalized` UNIQUE (email_normalized)

### public.user_mfa_methods

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| method_type | character varying(20) | No |  |
| encrypted_secret | bytea | Sí |  |
| destination | character varying(320) | Sí |  |
| is_primary | boolean | No | false |
| verified_at | timestamp with time zone | Sí |  |
| disabled_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `ck_user_mfa_methods_material` CHECK (method_type::text = 'totp'::text AND encrypted_secret IS NOT NULL AND destination IS NULL OR (method_type::text = ANY (ARRAY['sms'::character varying, 'email'::character varying]::text[])) AND encrypted_secret IS NULL AND destination IS NOT NULL)
- `ck_user_mfa_methods_type` CHECK (method_type::text = ANY (ARRAY['totp'::character varying, 'sms'::character varying, 'email'::character varying]::text[]))
- `fk_user_mfa_methods_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_user_mfa_methods` PRIMARY KEY (id)

### public.user_recovery_codes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| code_hash | bytea | No |  |
| created_at | timestamp with time zone | No | now() |
| used_at | timestamp with time zone | Sí |  |

Restricciones

- `fk_user_recovery_codes_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_user_recovery_codes` PRIMARY KEY (id)
- `uq_user_recovery_codes_user_hash` UNIQUE (user_id, code_hash)

### public.user_sessions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| user_id | uuid | No |  |
| session_token_hash | bytea | No |  |
| ip_address | inet | Sí |  |
| user_agent | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| last_seen_at | timestamp with time zone | Sí |  |
| expires_at | timestamp with time zone | No |  |
| revoked_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_user_sessions_expiration` CHECK (expires_at > created_at)
- `fk_user_sessions_user` FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE RESTRICT ON DELETE CASCADE
- `pk_user_sessions` PRIMARY KEY (id)
- `uq_user_sessions_token_hash` UNIQUE (session_token_hash)

### public.users

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| display_name | character varying(160) | No |  |
| preferred_locale | character varying(20) | No | 'es-CO'::character varying |
| time_zone | character varying(80) | No | 'America/Bogota'::character varying |
| status | character varying(20) | No | 'active'::character varying |
| last_login_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_users_status` CHECK (status::text = ANY (ARRAY['pending'::character varying, 'active'::character varying, 'suspended'::character varying, 'locked'::character varying, 'deleted'::character varying]::text[]))
- `pk_users` PRIMARY KEY (id)

### public.webhook_delivery_attempts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| endpoint_id | uuid | No |  |
| event_id | uuid | No |  |
| attempt_number | smallint | No |  |
| delivery_status | character varying(20) | No | 'queued'::character varying |
| http_status_code | smallint | Sí |  |
| response_excerpt | text | Sí |  |
| error_message | text | Sí |  |
| attempted_at | timestamp with time zone | No | now() |
| completed_at | timestamp with time zone | Sí |  |

Restricciones

- `ck_webhook_delivery_attempts_dates` CHECK (completed_at IS NULL OR completed_at >= attempted_at)
- `ck_webhook_delivery_attempts_http_status` CHECK (http_status_code IS NULL OR http_status_code >= 100 AND http_status_code <= 599)
- `ck_webhook_delivery_attempts_number` CHECK (attempt_number > 0)
- `ck_webhook_delivery_attempts_status` CHECK (delivery_status::text = ANY (ARRAY['queued'::character varying, 'sending'::character varying, 'delivered'::character varying, 'failed'::character varying, 'cancelled'::character varying]::text[]))
- `fk_webhook_delivery_attempts_endpoint` FOREIGN KEY (endpoint_id, tenant_id) REFERENCES webhook_endpoints(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_webhook_delivery_attempts_event` FOREIGN KEY (event_id, tenant_id) REFERENCES webhook_events(id, tenant_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_webhook_delivery_attempts` PRIMARY KEY (id)
- `uq_webhook_delivery_attempts_number` UNIQUE (endpoint_id, event_id, attempt_number)

### public.webhook_endpoints

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| event_code | character varying(120) | No |  |
| endpoint_url | text | No |  |
| signing_secret_ref | character varying(500) | No |  |
| endpoint_status | character varying(20) | No | 'active'::character varying |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |

Restricciones

- `ck_webhook_endpoints_status` CHECK (endpoint_status::text = ANY (ARRAY['active'::character varying, 'disabled'::character varying, 'failed'::character varying]::text[]))
- `fk_webhook_endpoints_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_webhook_endpoints` PRIMARY KEY (id)
- `uq_webhook_endpoints_event_url` UNIQUE (tenant_id, event_code, endpoint_url)
- `uq_webhook_endpoints_id_tenant` UNIQUE (id, tenant_id)

### public.webhook_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| id | uuid | No | gen_random_uuid() |
| tenant_id | uuid | No |  |
| event_code | character varying(120) | No |  |
| event_payload | jsonb | No |  |
| occurred_at | timestamp with time zone | No | now() |
| created_at | timestamp with time zone | No | now() |

Restricciones

- `fk_webhook_events_tenant` FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_webhook_events` PRIMARY KEY (id)
- `uq_webhook_events_id_tenant` UNIQUE (id, tenant_id)

## erp_shared_db

### authn.permissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| login_name | name | No |  |
| permission_code | text | No |  |

Restricciones

- `fk_permissions_principals` FOREIGN KEY (login_name) REFERENCES authn.principals(login_name) ON DELETE CASCADE
- `pk_permissions` PRIMARY KEY (login_name, permission_code)

### authn.principals

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| login_name | name | No |  |
| actor_user_id | uuid | No |  |
| tenant_id | uuid | No |  |
| tenant_membership_id | uuid | No |  |
| enabled | boolean | No | true |

Restricciones

- `pk_principals` PRIMARY KEY (login_name)

### public.accounting_closures

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| accounting_period_id | bigint | No |  |
| closure_type | character varying(30) | No |  |
| started_at | timestamp with time zone | No |  |
| completed_at | timestamp with time zone | Sí |  |
| closed_by_user_id | uuid | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_accounting_closures_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_closures_period_company` FOREIGN KEY (tenant_id, accounting_period_id, company_id) REFERENCES accounting_periods(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_closures` PRIMARY KEY (id)

### public.accounting_cost_allocations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| journal_entry_line_id | bigint | No |  |
| cost_center_id | bigint | No |  |
| allocation_percentage | numeric(7,4) | Sí |  |
| allocated_amount | numeric(20,6) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_accounting_cost_allocations_values` CHECK ((allocation_percentage IS NULL OR allocation_percentage >= 0::numeric AND allocation_percentage <= 100::numeric) AND (allocated_amount IS NULL OR allocated_amount >= 0::numeric))
- `fk_accounting_cost_allocations_cost_center` FOREIGN KEY (tenant_id, cost_center_id) REFERENCES cost_centers(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_cost_allocations_line` FOREIGN KEY (tenant_id, journal_entry_line_id) REFERENCES journal_entry_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_cost_allocations` PRIMARY KEY (id)

### public.accounting_document_links

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| journal_entry_id | bigint | No |  |
| document_type | character varying(40) | No |  |
| document_id | bigint | No |  |
| link_role | character varying(30) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_accounting_document_links_entry` FOREIGN KEY (tenant_id, journal_entry_id) REFERENCES journal_entries(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_document_links` PRIMARY KEY (id)

### public.accounting_journals

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| journal_code | character varying(30) | No |  |
| name | character varying(120) | No |  |
| journal_type | character varying(30) | No |  |
| default_numbering_sequence_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_accounting_journals_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_journals_sequence` FOREIGN KEY (tenant_id, default_numbering_sequence_id) REFERENCES document_sequences(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_journals` PRIMARY KEY (id)
- `uq_accounting_journals_tenant_id` UNIQUE (tenant_id, id)
- `uq_accounting_journals_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.accounting_opening_balances

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| accounting_period_id | bigint | No |  |
| account_id | bigint | No |  |
| currency_code | character(3) | No |  |
| debit_amount | numeric(20,6) | No | 0 |
| credit_amount | numeric(20,6) | No | 0 |
| cost_center_id | bigint | Sí |  |
| business_partner_id | bigint | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_accounting_opening_balances_amounts` CHECK (debit_amount >= 0::numeric AND credit_amount >= 0::numeric AND NOT (debit_amount > 0::numeric AND credit_amount > 0::numeric))
- `fk_accounting_opening_balances_account` FOREIGN KEY (tenant_id, account_id) REFERENCES accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_opening_balances_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_opening_balances_cost_center` FOREIGN KEY (tenant_id, company_id, cost_center_id) REFERENCES cost_centers(tenant_id, company_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_opening_balances_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_opening_balances_period_company` FOREIGN KEY (tenant_id, accounting_period_id, company_id) REFERENCES accounting_periods(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_opening_balances` PRIMARY KEY (id)

### public.accounting_period_locks

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| accounting_period_id | bigint | No |  |
| locked_at | timestamp with time zone | No |  |
| locked_by_user_id | uuid | No |  |
| unlocked_at | timestamp with time zone | Sí |  |
| unlocked_by_user_id | uuid | Sí |  |
| reason | text | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_accounting_period_locks_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounting_period_locks_period_company` FOREIGN KEY (tenant_id, accounting_period_id, company_id) REFERENCES accounting_periods(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_period_locks` PRIMARY KEY (id)

### public.accounting_periods

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| fiscal_year | smallint | No |  |
| period_number | smallint | No |  |
| starts_on | date | No |  |
| ends_on | date | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_accounting_periods_date_order` CHECK (starts_on <= ends_on)
- `ex_accounting_periods_company_period` EXCLUDE USING gist (tenant_id WITH =, company_id WITH =, daterange(starts_on, ends_on + 1, '[)'::text) WITH &&)
- `fk_accounting_periods_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounting_periods` PRIMARY KEY (id)
- `uq_accounting_periods_company_year_period` UNIQUE (tenant_id, company_id, fiscal_year, period_number)
- `uq_accounting_periods_tenant_id` UNIQUE (tenant_id, id)
- `uq_accounting_periods_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.accounts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| chart_of_accounts_id | bigint | No |  |
| parent_account_id | bigint | Sí |  |
| account_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| account_nature | character varying(20) | No |  |
| account_type | character varying(30) | No |  |
| level | smallint | No |  |
| allows_posting | boolean | No | true |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_accounts_level` CHECK (level > 0)
- `fk_accounts_chart` FOREIGN KEY (tenant_id, chart_of_accounts_id) REFERENCES chart_of_accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_accounts_parent_same_chart` FOREIGN KEY (tenant_id, chart_of_accounts_id, parent_account_id) REFERENCES accounts(tenant_id, chart_of_accounts_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_accounts` PRIMARY KEY (id)
- `uq_accounts_tenant_chart_account_code` UNIQUE (tenant_id, chart_of_accounts_id, account_code)
- `uq_accounts_tenant_chart_of_accounts_id_id` UNIQUE (tenant_id, chart_of_accounts_id, id)
- `uq_accounts_tenant_id` UNIQUE (tenant_id, id)

### public.bank_accounts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| financial_account_id | bigint | No |  |
| bank_name | character varying(160) | No |  |
| bank_code | character varying(40) | Sí |  |
| account_type | character varying(30) | No |  |
| account_number_encrypted | bytea | Sí |  |
| account_holder_name | character varying(200) | Sí |  |
| branch_name | character varying(120) | Sí |  |
| iban | character varying(34) | Sí |  |
| swift_bic | character varying(11) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_bank_accounts_financial_account` FOREIGN KEY (tenant_id, financial_account_id) REFERENCES financial_accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_bank_accounts` PRIMARY KEY (id)
- `uq_bank_accounts_tenant_id` UNIQUE (tenant_id, id)

### public.bank_reconciliation_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| bank_reconciliation_id | bigint | No |  |
| bank_transaction_id | bigint | Sí |  |
| cash_transaction_id | bigint | Sí |  |
| line_type | character varying(30) | No |  |
| amount | numeric(20,6) | No |  |
| matched_at | timestamp with time zone | Sí |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_bank_reconciliation_lines_exactly_one_source` CHECK (bank_transaction_id IS NOT NULL AND cash_transaction_id IS NULL OR bank_transaction_id IS NULL AND cash_transaction_id IS NOT NULL)
- `fk_bank_reconciliation_lines_bank_transaction` FOREIGN KEY (tenant_id, bank_transaction_id) REFERENCES bank_transactions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_bank_reconciliation_lines_cash_transaction` FOREIGN KEY (tenant_id, cash_transaction_id) REFERENCES cash_transactions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_bank_reconciliation_lines_reconciliation` FOREIGN KEY (tenant_id, bank_reconciliation_id) REFERENCES bank_reconciliations(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_bank_reconciliation_lines` PRIMARY KEY (id)

### public.bank_reconciliations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| bank_account_id | bigint | No |  |
| reconciliation_number | character varying(60) | No |  |
| period_start | date | No |  |
| period_end | date | No |  |
| statement_opening_balance | numeric(20,6) | No |  |
| statement_closing_balance | numeric(20,6) | No |  |
| completed_at | timestamp with time zone | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_bank_reconciliations_period` CHECK (period_start <= period_end)
- `fk_bank_reconciliations_bank_account` FOREIGN KEY (tenant_id, bank_account_id) REFERENCES bank_accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_bank_reconciliations` PRIMARY KEY (id)
- `uq_bank_reconciliations_tenant_id` UNIQUE (tenant_id, id)

### public.bank_transactions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| bank_account_id | bigint | No |  |
| external_reference | character varying(120) | Sí |  |
| transaction_date | date | No |  |
| value_date | date | Sí |  |
| description | text | Sí |  |
| amount | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| balance_after | numeric(20,6) | Sí |  |
| reconciliation_status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_bank_transactions_amount` CHECK (amount <> 0::numeric)
- `fk_bank_transactions_bank_account` FOREIGN KEY (tenant_id, bank_account_id) REFERENCES bank_accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_bank_transactions` PRIMARY KEY (id)
- `uq_bank_transactions_tenant_id` UNIQUE (tenant_id, id)

### public.branch_addresses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| branch_id | bigint | No |  |
| address_type | character varying(30) | No |  |
| country_code | character(2) | No |  |
| administrative_area | character varying(120) | Sí |  |
| city | character varying(120) | No |  |
| postal_code | character varying(20) | Sí |  |
| address_line_1 | character varying(250) | No |  |
| address_line_2 | character varying(250) | Sí |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_branch_addresses_branch` FOREIGN KEY (tenant_id, branch_id) REFERENCES branches(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_branch_addresses` PRIMARY KEY (id)

### public.branch_assignments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| company_membership_id | bigint | No |  |
| branch_id | bigint | No |  |
| valid_from | timestamp with time zone | No |  |
| valid_until | timestamp with time zone | Sí |  |
| assignment_status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_branch_assignments_validity` CHECK (valid_until IS NULL OR valid_until > valid_from)
- `ex_branch_assignments_validity` EXCLUDE USING gist (tenant_id WITH =, company_membership_id WITH =, branch_id WITH =, tstzrange(valid_from, valid_until, '[)'::text) WITH &&)
- `fk_branch_assignments_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_branch_assignments_membership_company` FOREIGN KEY (tenant_id, company_membership_id, company_id) REFERENCES company_memberships(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_branch_assignments` PRIMARY KEY (id)

### public.branches

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_code | character varying(30) | No |  |
| name | character varying(160) | No |  |
| branch_type | character varying(30) | No |  |
| timezone | character varying(80) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_branches_branch_code_not_blank` CHECK (btrim(branch_code::text) <> ''::text)
- `fk_branches_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_branches` PRIMARY KEY (id)
- `uq_branches_tenant_company_branch_code` UNIQUE (tenant_id, company_id, branch_code)
- `uq_branches_tenant_company_id` UNIQUE (tenant_id, id, company_id)
- `uq_branches_tenant_id` UNIQUE (tenant_id, id)

### public.brands

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| brand_code | character varying(40) | Sí |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| website_url | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_brands` PRIMARY KEY (id)
- `uq_brands_tenant_id` UNIQUE (tenant_id, id)

### public.business_partners

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | Sí |  |
| partner_code | character varying(60) | No |  |
| party_type | character varying(20) | No |  |
| legal_name | character varying(250) | Sí |  |
| given_name | character varying(100) | Sí |  |
| middle_name | character varying(100) | Sí |  |
| family_name | character varying(100) | Sí |  |
| second_family_name | character varying(100) | Sí |  |
| trade_name | character varying(250) | Sí |  |
| country_code | character(2) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_business_partners_code_not_blank` CHECK (btrim(partner_code::text) <> ''::text)
- `fk_business_partners_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_business_partners` PRIMARY KEY (id)
- `uq_business_partners_tenant_id` UNIQUE (tenant_id, id)

### public.cash_registers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | No |  |
| financial_account_id | bigint | Sí |  |
| register_code | character varying(40) | No |  |
| name | character varying(120) | No |  |
| currency_code | character(3) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_cash_registers_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_cash_registers_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_cash_registers_financial_account_company` FOREIGN KEY (tenant_id, financial_account_id, company_id) REFERENCES financial_accounts(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_cash_registers` PRIMARY KEY (id)
- `uq_cash_registers_branch_code` UNIQUE (tenant_id, company_id, branch_id, register_code)
- `uq_cash_registers_tenant_id` UNIQUE (tenant_id, id)

### public.cash_sessions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| cash_register_id | bigint | No |  |
| opened_by_user_id | uuid | No |  |
| opened_at | timestamp with time zone | No |  |
| opening_amount | numeric(20,6) | No |  |
| closed_by_user_id | uuid | Sí |  |
| closed_at | timestamp with time zone | Sí |  |
| counted_amount | numeric(20,6) | Sí |  |
| expected_amount | numeric(20,6) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_cash_sessions_amounts` CHECK (opening_amount >= 0::numeric AND (counted_amount IS NULL OR counted_amount >= 0::numeric) AND (expected_amount IS NULL OR expected_amount >= 0::numeric))
- `fk_cash_sessions_register` FOREIGN KEY (tenant_id, cash_register_id) REFERENCES cash_registers(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_cash_sessions` PRIMARY KEY (id)
- `uq_cash_sessions_tenant_cash_register_id_id` UNIQUE (tenant_id, cash_register_id, id)

### public.cash_transactions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| cash_register_id | bigint | No |  |
| cash_session_id | bigint | Sí |  |
| transaction_number | character varying(60) | No |  |
| transaction_type | character varying(20) | No |  |
| occurred_at | timestamp with time zone | No |  |
| amount | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| source_document_type | character varying(40) | Sí |  |
| source_document_id | bigint | Sí |  |
| description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_cash_transactions_amount` CHECK (amount > 0::numeric)
- `fk_cash_transactions_register` FOREIGN KEY (tenant_id, cash_register_id) REFERENCES cash_registers(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_cash_transactions_session_same_register` FOREIGN KEY (tenant_id, cash_register_id, cash_session_id) REFERENCES cash_sessions(tenant_id, cash_register_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_cash_transactions` PRIMARY KEY (id)
- `uq_cash_transactions_tenant_id` UNIQUE (tenant_id, id)

### public.categories

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| parent_category_id | bigint | Sí |  |
| category_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| category_type | character varying(30) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_categories_parent` FOREIGN KEY (tenant_id, parent_category_id) REFERENCES categories(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_categories` PRIMARY KEY (id)
- `uq_categories_tenant_id` UNIQUE (tenant_id, id)

### public.chart_of_accounts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| chart_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| country_code | character(2) | Sí |  |
| accounting_standard | character varying(40) | Sí |  |
| valid_during | daterange | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_chart_of_accounts_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_chart_of_accounts` PRIMARY KEY (id)
- `uq_chart_of_accounts_tenant_id` UNIQUE (tenant_id, id)

### public.companies

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_code | character varying(30) | No |  |
| legal_name | character varying(250) | No |  |
| trade_name | character varying(250) | Sí |  |
| company_type | character varying(30) | No |  |
| country_code | character(2) | No |  |
| default_currency_code | character(3) | No |  |
| timezone | character varying(80) | No |  |
| language_code | character varying(10) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_companies_company_code_not_blank` CHECK (btrim(company_code::text) <> ''::text)
- `pk_companies` PRIMARY KEY (id)
- `uq_companies_tenant_company_code` UNIQUE (tenant_id, company_code)
- `uq_companies_tenant_id` UNIQUE (tenant_id, id)

### public.company_addresses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| address_type | character varying(30) | No |  |
| country_code | character(2) | No |  |
| administrative_area | character varying(120) | Sí |  |
| city | character varying(120) | No |  |
| postal_code | character varying(20) | Sí |  |
| address_line_1 | character varying(250) | No |  |
| address_line_2 | character varying(250) | Sí |  |
| address_line_3 | character varying(250) | Sí |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_company_addresses_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_company_addresses` PRIMARY KEY (id)

### public.company_contacts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| contact_name | character varying(160) | No |  |
| contact_role | character varying(80) | Sí |  |
| email | character varying(254) | Sí |  |
| phone_country_code | character varying(5) | Sí |  |
| phone_number | character varying(30) | Sí |  |
| is_primary | boolean | No | false |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_company_contacts_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_company_contacts` PRIMARY KEY (id)

### public.company_identifications

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| country_code | character(2) | No |  |
| identification_type | character varying(40) | No |  |
| identification_number | character varying(80) | No |  |
| check_digit | character varying(5) | Sí |  |
| issuing_authority | character varying(120) | Sí |  |
| is_primary | boolean | No | false |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_company_identifications_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_company_identifications` PRIMARY KEY (id)

### public.company_memberships

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| tenant_membership_id | uuid | No |  |
| membership_status | character varying(20) | No |  |
| valid_from | timestamp with time zone | No |  |
| valid_until | timestamp with time zone | Sí |  |
| assigned_at | timestamp with time zone | No | now() |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_company_memberships_validity` CHECK (valid_until IS NULL OR valid_until > valid_from)
- `fk_company_memberships_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_company_memberships` PRIMARY KEY (id)
- `uq_company_memberships_company_external_membership` UNIQUE (tenant_id, company_id, tenant_membership_id)
- `uq_company_memberships_tenant_company_id` UNIQUE (tenant_id, id, company_id)

### public.cost_centers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| parent_cost_center_id | bigint | Sí |  |
| cost_center_code | character varying(30) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| valid_during | daterange | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_cost_centers_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_cost_centers_parent` FOREIGN KEY (tenant_id, company_id, parent_cost_center_id) REFERENCES cost_centers(tenant_id, company_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_cost_centers` PRIMARY KEY (id)
- `uq_cost_centers_tenant_company_code` UNIQUE (tenant_id, company_id, cost_center_code)
- `uq_cost_centers_tenant_company_id` UNIQUE (tenant_id, company_id, id)
- `uq_cost_centers_tenant_id` UNIQUE (tenant_id, id)

### public.customer_credit_limits

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| customer_id | bigint | No |  |
| credit_limit | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| valid_during | daterange | No |  |
| approved_by_user_id | uuid | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_customer_credit_limits_amount` CHECK (credit_limit >= 0::numeric AND NOT isempty(valid_during))
- `fk_customer_credit_limits_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_credit_limits_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_customer_credit_limits` PRIMARY KEY (id)

### public.customer_payment_allocations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| customer_payment_id | bigint | No |  |
| receivable_id | bigint | No |  |
| receivable_installment_id | bigint | Sí |  |
| allocated_amount | numeric(20,6) | No |  |
| allocated_at | timestamp with time zone | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_customer_payment_allocations_amount` CHECK (allocated_amount > 0::numeric)
- `fk_customer_payment_allocations_installment_parent` FOREIGN KEY (tenant_id, receivable_id, receivable_installment_id) REFERENCES receivable_installments(tenant_id, receivable_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_payment_allocations_payment` FOREIGN KEY (tenant_id, customer_payment_id) REFERENCES customer_payments(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_payment_allocations_receivable` FOREIGN KEY (tenant_id, receivable_id) REFERENCES receivables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_customer_payment_allocations` PRIMARY KEY (id)

### public.customer_payment_methods

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| customer_payment_id | bigint | No |  |
| payment_method_code | character varying(30) | No |  |
| amount | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| financial_account_id | bigint | Sí |  |
| provider_reference | character varying(120) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_customer_payment_methods_amount` CHECK (amount > 0::numeric)
- `fk_customer_payment_methods_financial_account` FOREIGN KEY (tenant_id, financial_account_id) REFERENCES financial_accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_payment_methods_payment` FOREIGN KEY (tenant_id, customer_payment_id) REFERENCES customer_payments(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_customer_payment_methods` PRIMARY KEY (id)

### public.customer_payments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| customer_id | bigint | No |  |
| payment_number | character varying(60) | No |  |
| received_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| amount_received | numeric(20,6) | No |  |
| financial_account_id | bigint | Sí |  |
| reference_number | character varying(120) | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_customer_payments_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= amount_received)
- `ck_customer_payments_amount` CHECK (amount_received > 0::numeric)
- `fk_customer_payments_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_payments_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_payments_financial_account_company` FOREIGN KEY (tenant_id, financial_account_id, company_id) REFERENCES financial_accounts(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_customer_payments` PRIMARY KEY (id)
- `uq_customer_payments_tenant_id` UNIQUE (tenant_id, id)
- `uq_customer_payments_tenant_id_company_id_customer_id` UNIQUE (tenant_id, id, company_id, customer_id)

### public.customer_profiles

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| credit_limit | numeric(20,6) | Sí |  |
| credit_currency_code | character(3) | Sí |  |
| credit_days | smallint | Sí |  |
| default_price_list_id | bigint | Sí |  |
| customer_status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_customer_profiles_credit_days` CHECK (credit_days IS NULL OR credit_days >= 0)
- `ck_customer_profiles_credit_limit` CHECK (credit_limit IS NULL OR credit_limit >= 0::numeric)
- `fk_customer_profiles_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_customer_profiles_price_list` FOREIGN KEY (tenant_id, default_price_list_id) REFERENCES price_lists(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_customer_profiles` PRIMARY KEY (id)
- `uq_customer_profiles_tenant_business_partner_id` UNIQUE (tenant_id, business_partner_id)

### public.dashboard_definitions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| dashboard_code | character varying(60) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| owner_user_id | uuid | Sí |  |
| sharing_scope | character varying(20) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_dashboard_definitions` PRIMARY KEY (id)
- `uq_dashboard_definitions_tenant_id` UNIQUE (tenant_id, id)

### public.dashboard_widgets

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| dashboard_definition_id | bigint | No |  |
| widget_code | character varying(60) | No |  |
| widget_type | character varying(40) | No |  |
| title | character varying(160) | Sí |  |
| data_source_key | character varying(120) | No |  |
| layout_configuration | jsonb | No |  |
| query_parameters | jsonb | Sí |  |
| display_order | smallint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_dashboard_widgets_layout_object` CHECK (jsonb_typeof(layout_configuration) = 'object'::text)
- `fk_dashboard_widgets_dashboard` FOREIGN KEY (tenant_id, dashboard_definition_id) REFERENCES dashboard_definitions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_dashboard_widgets` PRIMARY KEY (id)
- `uq_dashboard_widgets_code` UNIQUE (tenant_id, dashboard_definition_id, widget_code)
- `uq_dashboard_widgets_tenant_id` UNIQUE (tenant_id, id)

### public.document_approval_steps

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_approval_id | bigint | No |  |
| step_number | smallint | No |  |
| approver_user_id | uuid | Sí |  |
| approver_role_id | uuid | Sí |  |
| decision | character varying(20) | Sí |  |
| decided_at | timestamp with time zone | Sí |  |
| comments | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_document_approval_steps_approval` FOREIGN KEY (tenant_id, document_approval_id) REFERENCES document_approvals(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_document_approval_steps` PRIMARY KEY (id)
- `uq_document_approval_steps_number` UNIQUE (tenant_id, document_approval_id, step_number)

### public.document_approvals

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_type | character varying(40) | No |  |
| document_id | bigint | No |  |
| approval_workflow_code | character varying(50) | Sí |  |
| status | character varying(20) | No |  |
| requested_at | timestamp with time zone | No |  |
| completed_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_document_approvals` PRIMARY KEY (id)
- `uq_document_approvals_tenant_id` UNIQUE (tenant_id, id)

### public.document_attachments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_type | character varying(40) | No |  |
| document_id | bigint | No |  |
| storage_provider | character varying(40) | No |  |
| storage_key | text | No |  |
| file_name | character varying(255) | No |  |
| media_type | character varying(100) | No |  |
| file_size_bytes | bigint | No |  |
| checksum_sha256 | character(64) | Sí |  |
| uploaded_at | timestamp with time zone | No |  |
| uploaded_by_user_id | uuid | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_document_attachments_checksum_sha256` CHECK (checksum_sha256 IS NULL OR checksum_sha256 ~ '^[0-9A-Fa-f]{64}$'::text)
- `ck_document_attachments_file_size` CHECK (file_size_bytes >= 0)
- `pk_document_attachments` PRIMARY KEY (id)
- `uq_document_attachments_tenant_id` UNIQUE (tenant_id, id)

### public.document_sequences

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| document_type_id | bigint | No |  |
| series_code | character varying(30) | No |  |
| next_value | bigint | No |  |
| padding_length | smallint | No |  |
| prefix | character varying(30) | Sí |  |
| suffix | character varying(30) | Sí |  |
| valid_during | daterange | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_document_sequences_next_value` CHECK (next_value > 0)
- `ck_document_sequences_padding` CHECK (padding_length >= 0)
- `ck_document_sequences_positive_configuration` CHECK (next_value > 0 AND padding_length >= 1 AND padding_length <= 19)
- `ck_document_sequences_valid_range` CHECK (valid_during IS NULL OR NOT isempty(valid_during))
- `ex_document_sequences_active_period` EXCLUDE USING gist (tenant_id WITH =, company_id WITH =, COALESCE(branch_id, 0::bigint) WITH =, document_type_id WITH =, series_code WITH =, COALESCE(valid_during, daterange(NULL::date, NULL::date, '[)'::text)) WITH &&) WHERE (status::text = 'active'::text)
- `fk_document_sequences_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_document_sequences_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_document_sequences_type` FOREIGN KEY (tenant_id, document_type_id) REFERENCES document_types(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_document_sequences` PRIMARY KEY (id)
- `uq_document_sequences_tenant_id` UNIQUE (tenant_id, id)

### public.document_types

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | Sí |  |
| document_type_code | character varying(40) | No |  |
| name | character varying(120) | No |  |
| document_domain | character varying(40) | No |  |
| requires_approval | boolean | No | false |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_document_types_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_document_types` PRIMARY KEY (id)
- `uq_document_types_tenant_id` UNIQUE (tenant_id, id)

### public.document_versions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_attachment_id | bigint | No |  |
| version_number | integer | No |  |
| storage_key | text | No |  |
| checksum_sha256 | character(64) | Sí |  |
| file_size_bytes | bigint | No |  |
| created_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| change_summary | text | Sí |  |
| updated_at | timestamp with time zone | No | now() |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_document_versions_checksum_sha256` CHECK (checksum_sha256 IS NULL OR checksum_sha256 ~ '^[0-9A-Fa-f]{64}$'::text)
- `ck_document_versions_file_size` CHECK (file_size_bytes >= 0 AND version_number > 0)
- `fk_document_versions_attachment` FOREIGN KEY (tenant_id, document_attachment_id) REFERENCES document_attachments(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_document_versions` PRIMARY KEY (id)
- `uq_document_versions_attachment_version` UNIQUE (tenant_id, document_attachment_id, version_number)

### public.electronic_document_artifacts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| electronic_document_id | bigint | No |  |
| artifact_type | character varying(30) | No |  |
| storage_provider | character varying(40) | No |  |
| storage_key | text | No |  |
| media_type | character varying(100) | No |  |
| checksum_sha256 | character(64) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_electronic_document_artifacts_document` FOREIGN KEY (tenant_id, electronic_document_id) REFERENCES electronic_documents(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_electronic_document_artifacts` PRIMARY KEY (id)

### public.electronic_document_events

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| electronic_document_id | bigint | No |  |
| event_code | character varying(60) | No |  |
| event_description | text | Sí |  |
| occurred_at | timestamp with time zone | No |  |
| source | character varying(40) | No |  |
| payload | jsonb | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_electronic_document_events_document` FOREIGN KEY (tenant_id, electronic_document_id) REFERENCES electronic_documents(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_electronic_document_events` PRIMARY KEY (id)

### public.electronic_document_responses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| electronic_document_transmission_id | bigint | No |  |
| response_code | character varying(80) | Sí |  |
| response_message | text | Sí |  |
| received_at | timestamp with time zone | No |  |
| accepted | boolean | Sí |  |
| response_payload | jsonb | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_electronic_document_responses_transmission` FOREIGN KEY (tenant_id, electronic_document_transmission_id) REFERENCES electronic_document_transmissions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_electronic_document_responses` PRIMARY KEY (id)

### public.electronic_document_transmissions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| electronic_document_id | bigint | No |  |
| attempt_number | integer | No |  |
| provider_code | character varying(50) | No |  |
| requested_at | timestamp with time zone | No |  |
| completed_at | timestamp with time zone | Sí |  |
| http_status | smallint | Sí |  |
| provider_reference | character varying(150) | Sí |  |
| status | character varying(30) | No |  |
| error_code | character varying(80) | Sí |  |
| error_message | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_electronic_document_transmissions_http_status` CHECK (http_status IS NULL OR http_status >= 100 AND http_status <= 599)
- `fk_electronic_document_transmissions_document` FOREIGN KEY (tenant_id, electronic_document_id) REFERENCES electronic_documents(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_electronic_document_transmissions` PRIMARY KEY (id)
- `uq_electronic_document_transmissions_attempt` UNIQUE (tenant_id, electronic_document_id, attempt_number)
- `uq_electronic_document_transmissions_tenant_id` UNIQUE (tenant_id, id)

### public.electronic_documents

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| source_document_type | character varying(40) | No |  |
| source_document_id | bigint | No |  |
| document_type_code | character varying(40) | No |  |
| electronic_document_number | character varying(100) | Sí |  |
| country_code | character(2) | No |  |
| authority_code | character varying(60) | Sí |  |
| provider_code | character varying(50) | Sí |  |
| provider_document_id | character varying(150) | Sí |  |
| issued_at | timestamp with time zone | Sí |  |
| status | character varying(30) | No |  |
| last_submitted_at | timestamp with time zone | Sí |  |
| accepted_at | timestamp with time zone | Sí |  |
| rejected_at | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_electronic_documents_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_electronic_documents` PRIMARY KEY (id)
- `uq_electronic_documents_tenant_id` UNIQUE (tenant_id, id)

### public.financial_accounts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| account_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| account_type | character varying(30) | No |  |
| currency_code | character(3) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_financial_accounts_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_financial_accounts` PRIMARY KEY (id)
- `uq_financial_accounts_company_code` UNIQUE (tenant_id, company_id, account_code)
- `uq_financial_accounts_tenant_id` UNIQUE (tenant_id, id)
- `uq_financial_accounts_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.financial_transfers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| transfer_number | character varying(60) | No |  |
| source_financial_account_id | bigint | No |  |
| destination_financial_account_id | bigint | No |  |
| currency_code | character(3) | No |  |
| amount | numeric(20,6) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| transferred_at | timestamp with time zone | No |  |
| reference_number | character varying(120) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_financial_transfers_amount` CHECK (amount > 0::numeric AND (exchange_rate IS NULL OR exchange_rate > 0::numeric))
- `ck_financial_transfers_different_accounts` CHECK (source_financial_account_id <> destination_financial_account_id)
- `fk_financial_transfers_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_financial_transfers_destination_account_company` FOREIGN KEY (tenant_id, destination_financial_account_id, company_id) REFERENCES financial_accounts(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_financial_transfers_source_account_company` FOREIGN KEY (tenant_id, source_financial_account_id, company_id) REFERENCES financial_accounts(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_financial_transfers` PRIMARY KEY (id)

### public.fiscal_periods

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| fiscal_year | smallint | No |  |
| period_number | smallint | No |  |
| period_name | character varying(50) | No |  |
| starts_on | date | No |  |
| ends_on | date | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_fiscal_periods_date_order` CHECK (starts_on <= ends_on)
- `ex_fiscal_periods_company_period` EXCLUDE USING gist (tenant_id WITH =, company_id WITH =, daterange(starts_on, ends_on + 1, '[)'::text) WITH &&)
- `fk_fiscal_periods_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_fiscal_periods` PRIMARY KEY (id)
- `uq_fiscal_periods_company_year_number` UNIQUE (tenant_id, company_id, fiscal_year, period_number)

### public.journal_entries

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| accounting_period_id | bigint | No |  |
| accounting_journal_id | bigint | No |  |
| entry_number | character varying(60) | No |  |
| entry_date | date | No |  |
| posted_at | timestamp with time zone | Sí |  |
| description | text | No |  |
| source_type | character varying(40) | Sí |  |
| source_id | bigint | Sí |  |
| entry_status | character varying(20) | No |  |
| reversal_of_entry_id | bigint | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_journal_entries_exchange_rate` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `fk_journal_entries_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entries_journal_company` FOREIGN KEY (tenant_id, accounting_journal_id, company_id) REFERENCES accounting_journals(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entries_period_company` FOREIGN KEY (tenant_id, accounting_period_id, company_id) REFERENCES accounting_periods(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entries_reversal` FOREIGN KEY (tenant_id, reversal_of_entry_id) REFERENCES journal_entries(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_journal_entries` PRIMARY KEY (id)
- `trg_journal_entries_balance_header` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_journal_entries_number` UNIQUE (tenant_id, company_id, accounting_journal_id, entry_number)
- `uq_journal_entries_tenant_id` UNIQUE (tenant_id, id)

### public.journal_entry_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| journal_entry_id | bigint | No |  |
| line_number | integer | No |  |
| account_id | bigint | No |  |
| description | text | Sí |  |
| debit_amount | numeric(20,6) | No | 0 |
| credit_amount | numeric(20,6) | No | 0 |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| debit_base_amount | numeric(20,6) | Sí |  |
| credit_base_amount | numeric(20,6) | Sí |  |
| cost_center_id | bigint | Sí |  |
| business_partner_id | bigint | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_journal_entry_lines_amounts` CHECK (debit_amount >= 0::numeric AND credit_amount >= 0::numeric AND NOT (debit_amount > 0::numeric AND credit_amount > 0::numeric))
- `ck_journal_entry_lines_base_amounts` CHECK ((debit_base_amount IS NULL OR debit_base_amount >= 0::numeric) AND (credit_base_amount IS NULL OR credit_base_amount >= 0::numeric) AND NOT (debit_base_amount > 0::numeric AND credit_base_amount > 0::numeric))
- `ck_journal_entry_lines_nonzero_amount` CHECK (debit_amount > 0::numeric OR credit_amount > 0::numeric)
- `fk_journal_entry_lines_account` FOREIGN KEY (tenant_id, account_id) REFERENCES accounts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entry_lines_cost_center` FOREIGN KEY (tenant_id, cost_center_id) REFERENCES cost_centers(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entry_lines_entry` FOREIGN KEY (tenant_id, journal_entry_id) REFERENCES journal_entries(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_journal_entry_lines_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_journal_entry_lines` PRIMARY KEY (id)
- `trg_journal_entry_lines_balance_detail` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_journal_entry_lines_number` UNIQUE (tenant_id, journal_entry_id, line_number)
- `uq_journal_entry_lines_tenant_id` UNIQUE (tenant_id, id)

### public.operational_role_scopes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| platform_role_id | uuid | No |  |
| company_id | bigint | Sí |  |
| branch_id | bigint | Sí |  |
| warehouse_id | bigint | Sí |  |
| scope_type | character varying(30) | No |  |
| valid_from | timestamp with time zone | No |  |
| valid_until | timestamp with time zone | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_operational_role_scopes_company_required` CHECK (branch_id IS NULL AND warehouse_id IS NULL OR company_id IS NOT NULL)
- `fk_operational_role_scopes_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_operational_role_scopes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_operational_role_scopes_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_operational_role_scopes` PRIMARY KEY (id)

### public.organizational_units

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| parent_unit_id | bigint | Sí |  |
| unit_code | character varying(30) | No |  |
| name | character varying(160) | No |  |
| unit_type | character varying(40) | No |  |
| description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_org_units_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_org_units_parent` FOREIGN KEY (tenant_id, company_id, parent_unit_id) REFERENCES organizational_units(tenant_id, company_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_organizational_units` PRIMARY KEY (id)
- `uq_org_units_tenant_company_id` UNIQUE (tenant_id, company_id, id)
- `uq_org_units_tenant_company_unit_code` UNIQUE (tenant_id, company_id, unit_code)

### public.partner_addresses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| address_type | character varying(30) | No |  |
| country_code | character(2) | No |  |
| administrative_area | character varying(120) | Sí |  |
| city | character varying(120) | No |  |
| postal_code | character varying(20) | Sí |  |
| address_line_1 | character varying(250) | No |  |
| address_line_2 | character varying(250) | Sí |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_partner_addresses_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_addresses` PRIMARY KEY (id)

### public.partner_bank_accounts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| country_code | character(2) | No |  |
| bank_name | character varying(160) | Sí |  |
| bank_code | character varying(40) | Sí |  |
| account_type | character varying(30) | No |  |
| account_number_encrypted | bytea | Sí |  |
| currency_code | character(3) | Sí |  |
| account_holder_name | character varying(200) | Sí |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_partner_bank_accounts_nonempty_ciphertext` CHECK (account_number_encrypted IS NULL OR octet_length(account_number_encrypted) > 0)
- `fk_partner_bank_accounts_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_bank_accounts` PRIMARY KEY (id)

### public.partner_contacts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| contact_name | character varying(160) | No |  |
| job_title | character varying(100) | Sí |  |
| email | character varying(254) | Sí |  |
| phone_country_code | character varying(5) | Sí |  |
| phone_number | character varying(30) | Sí |  |
| contact_type | character varying(30) | Sí |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_partner_contacts_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_contacts` PRIMARY KEY (id)

### public.partner_identifications

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| country_code | character(2) | No |  |
| identification_type | character varying(40) | No |  |
| identification_number | character varying(80) | No |  |
| check_digit | character varying(5) | Sí |  |
| is_primary | boolean | No | false |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_partner_identifications_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_identifications` PRIMARY KEY (id)

### public.partner_payment_terms

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| transaction_direction | character varying(20) | No |  |
| payment_method_code | character varying(30) | Sí |  |
| due_days | integer | No | 0 |
| discount_days | integer | Sí |  |
| discount_percentage | numeric(7,4) | Sí |  |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_partner_payment_terms_direction` CHECK (transaction_direction::text = ANY (ARRAY['receivable'::character varying, 'payable'::character varying]::text[]))
- `ck_partner_payment_terms_discount_days` CHECK (discount_days IS NULL OR discount_days >= 0)
- `ck_partner_payment_terms_discount_pct` CHECK (discount_percentage IS NULL OR discount_percentage >= 0::numeric AND discount_percentage <= 100::numeric)
- `ck_partner_payment_terms_due_days` CHECK (due_days >= 0)
- `fk_partner_payment_terms_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_payment_terms` PRIMARY KEY (id)

### public.partner_roles

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| role_code | character varying(20) | No |  |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ex_partner_roles_validity` EXCLUDE USING gist (tenant_id WITH =, business_partner_id WITH =, upper(btrim(role_code::text)) WITH =, COALESCE(valid_during, daterange(NULL::date, NULL::date, '[)'::text)) WITH &&)
- `fk_partner_roles_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_partner_roles` PRIMARY KEY (id)

### public.payable_adjustments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| payable_id | bigint | No |  |
| adjustment_number | character varying(60) | No |  |
| adjustment_type | character varying(30) | No |  |
| adjustment_amount | numeric(20,6) | No |  |
| occurred_at | timestamp with time zone | No |  |
| reason_code | character varying(40) | No |  |
| description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_payable_adjustments_payable` FOREIGN KEY (tenant_id, payable_id) REFERENCES payables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payable_adjustments` PRIMARY KEY (id)

### public.payable_installments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| payable_id | bigint | No |  |
| installment_number | smallint | No |  |
| due_on | date | No |  |
| installment_amount | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_payable_installments_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= installment_amount)
- `ck_payable_installments_amount` CHECK (installment_amount > 0::numeric)
- `fk_payable_installments_payable` FOREIGN KEY (tenant_id, payable_id) REFERENCES payables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payable_installments` PRIMARY KEY (id)
- `uq_payable_installments_number` UNIQUE (tenant_id, payable_id, installment_number)
- `uq_payable_installments_tenant_payable_id_id` UNIQUE (tenant_id, payable_id, id)

### public.payables

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| supplier_id | bigint | No |  |
| source_document_type | character varying(40) | No |  |
| source_document_id | bigint | No |  |
| payable_number | character varying(60) | No |  |
| issued_on | date | No |  |
| due_on | date | No |  |
| currency_code | character(3) | No |  |
| original_amount | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_payables_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= original_amount)
- `ck_payables_amount` CHECK (original_amount >= 0::numeric AND due_on >= issued_on)
- `fk_payables_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_payables_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payables` PRIMARY KEY (id)
- `uq_payables_tenant_id` UNIQUE (tenant_id, id)
- `uq_payables_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.payment_transactions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| payment_direction | character varying(20) | No |  |
| payment_method_code | character varying(30) | No |  |
| provider_code | character varying(50) | Sí |  |
| provider_transaction_id | character varying(150) | Sí |  |
| amount | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| requested_at | timestamp with time zone | No |  |
| processed_at | timestamp with time zone | Sí |  |
| status | character varying(30) | No |  |
| failure_code | character varying(80) | Sí |  |
| failure_message | text | Sí |  |
| source_reference_type | character varying(40) | Sí |  |
| source_reference_id | bigint | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_payment_transactions_amount` CHECK (amount > 0::numeric)
- `ck_payment_transactions_direction` CHECK (payment_direction::text = ANY (ARRAY['incoming'::character varying, 'outgoing'::character varying]::text[]))
- `fk_payment_transactions_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_payment_transactions` PRIMARY KEY (id)
- `uq_payment_transactions_tenant_id` UNIQUE (tenant_id, id)

### public.price_list_items

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| price_list_id | bigint | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_price | numeric(20,6) | No |  |
| minimum_quantity | numeric(20,6) | No | 1 |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_price_list_items_minimum_quantity` CHECK (minimum_quantity > 0::numeric)
- `ck_price_list_items_nonnegative` CHECK (unit_price >= 0::numeric)
- `ck_price_list_items_valid_range` CHECK (valid_during IS NULL OR NOT isempty(valid_during))
- `ex_price_list_items_period` EXCLUDE USING gist (tenant_id WITH =, price_list_id WITH =, product_id WITH =, COALESCE(product_variant_id, 0::bigint) WITH =, COALESCE(unit_of_measure_id, 0::bigint) WITH =, COALESCE(minimum_quantity, 0::numeric) WITH =, COALESCE(valid_during, daterange(NULL::date, NULL::date, '[)'::text)) WITH &&)
- `fk_price_list_items_price_list` FOREIGN KEY (tenant_id, price_list_id) REFERENCES price_lists(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_price_list_items_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_price_list_items_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_price_list_items_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_price_list_items` PRIMARY KEY (id)

### public.price_lists

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | Sí |  |
| price_list_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| currency_code | character(3) | No |  |
| valid_during | daterange | Sí |  |
| is_default | boolean | No | false |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_price_lists` PRIMARY KEY (id)
- `uq_price_lists_tenant_id` UNIQUE (tenant_id, id)

### public.product_attribute_values

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| product_attribute_id | bigint | No |  |
| value_text | text | Sí |  |
| value_numeric | numeric(20,6) | Sí |  |
| value_boolean | boolean | Sí |  |
| value_date | date | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_product_attribute_values_exactly_one_value` CHECK (num_nonnulls(value_text, value_numeric, value_boolean, value_date) = 1)
- `fk_product_attribute_values_attribute` FOREIGN KEY (tenant_id, product_attribute_id) REFERENCES product_attributes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_attribute_values_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_attribute_values_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_attribute_values` PRIMARY KEY (id)

### public.product_attributes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| attribute_code | character varying(50) | No |  |
| name | character varying(120) | No |  |
| data_type | character varying(20) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| is_required | boolean | No | false |
| is_variant_defining | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_product_attributes_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_attributes` PRIMARY KEY (id)
- `uq_product_attributes_tenant_id` UNIQUE (tenant_id, id)

### public.product_barcodes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| barcode_type | character varying(30) | No |  |
| barcode_value | character varying(100) | No |  |
| is_primary | boolean | No | false |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_product_barcodes_value_not_blank` CHECK (btrim(barcode_value::text) <> ''::text)
- `fk_product_barcodes_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_barcodes_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_barcodes` PRIMARY KEY (id)

### public.product_categories

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| product_id | bigint | No |  |
| category_id | bigint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_product_categories_category` FOREIGN KEY (tenant_id, category_id) REFERENCES categories(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_categories_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_categories` PRIMARY KEY (tenant_id, product_id, category_id)

### public.product_images

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| storage_provider | character varying(40) | No |  |
| storage_key | text | No |  |
| media_type | character varying(100) | No |  |
| file_name | character varying(255) | Sí |  |
| file_size_bytes | bigint | Sí |  |
| display_order | integer | No | 0 |
| alt_text | character varying(250) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_product_images_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_images_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_images` PRIMARY KEY (id)

### public.product_prices

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| currency_code | character(3) | No |  |
| price_type | character varying(30) | No |  |
| unit_price | numeric(20,6) | No |  |
| valid_during | daterange | No |  |
| minimum_quantity | numeric(20,6) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_product_prices_minimum_quantity` CHECK (minimum_quantity IS NULL OR minimum_quantity > 0::numeric)
- `ck_product_prices_nonnegative` CHECK (unit_price >= 0::numeric)
- `ck_product_prices_valid_range` CHECK (NOT isempty(valid_during))
- `ex_product_prices_period` EXCLUDE USING gist (tenant_id WITH =, product_id WITH =, COALESCE(product_variant_id, 0::bigint) WITH =, currency_code WITH =, price_type WITH =, COALESCE(minimum_quantity, 0::numeric) WITH =, COALESCE(valid_during, daterange(NULL::date, NULL::date, '[)'::text)) WITH &&)
- `fk_product_prices_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_product_prices_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_prices` PRIMARY KEY (id)

### public.product_variants

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| variant_code | character varying(60) | No |  |
| sku | character varying(80) | No |  |
| name | character varying(160) | No |  |
| barcode | character varying(100) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_product_variants_sku_not_blank` CHECK (btrim(sku::text) <> ''::text)
- `fk_product_variants_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_product_variants` PRIMARY KEY (id)
- `uq_product_variants_tenant_product_id_id` UNIQUE (tenant_id, product_id, id)

### public.products

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | Sí |  |
| product_code | character varying(60) | No |  |
| name | character varying(200) | No |  |
| description | text | Sí |  |
| product_type | character varying(30) | No |  |
| brand_id | bigint | Sí |  |
| base_unit_id | bigint | No |  |
| sales_unit_id | bigint | Sí |  |
| purchase_unit_id | bigint | Sí |  |
| is_stockable | boolean | No | true |
| is_sellable | boolean | No | true |
| is_purchasable | boolean | No | true |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_products_product_code_not_blank` CHECK (btrim(product_code::text) <> ''::text)
- `fk_products_base_unit` FOREIGN KEY (tenant_id, base_unit_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_products_brand` FOREIGN KEY (tenant_id, brand_id) REFERENCES brands(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_products_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_products_purchase_unit` FOREIGN KEY (tenant_id, purchase_unit_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_products_sales_unit` FOREIGN KEY (tenant_id, sales_unit_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_products` PRIMARY KEY (id)
- `uq_products_tenant_id` UNIQUE (tenant_id, id)
- `uq_products_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.purchase_credit_notes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| supplier_id | bigint | No |  |
| purchase_invoice_id | bigint | No |  |
| credit_note_number | character varying(60) | No |  |
| issued_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| subtotal | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| reason_code | character varying(40) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_credit_notes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_credit_notes_invoice_company_supplier` FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id) REFERENCES purchase_invoices(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_credit_notes_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_credit_notes` PRIMARY KEY (id)
- `uq_purchase_credit_notes_tenant_id` UNIQUE (tenant_id, id)

### public.purchase_debit_notes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| supplier_id | bigint | No |  |
| purchase_invoice_id | bigint | No |  |
| debit_note_number | character varying(60) | No |  |
| issued_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| subtotal | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| reason_code | character varying(40) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_debit_notes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_debit_notes_invoice_company_supplier` FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id) REFERENCES purchase_invoices(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_debit_notes_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_debit_notes` PRIMARY KEY (id)
- `uq_purchase_debit_notes_tenant_id` UNIQUE (tenant_id, id)

### public.purchase_document_status_history

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_type | character varying(30) | No |  |
| document_id | bigint | No |  |
| previous_status | character varying(20) | Sí |  |
| new_status | character varying(20) | No |  |
| changed_at | timestamp with time zone | No | now() |
| changed_by_user_id | uuid | Sí |  |
| reason | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_purchase_document_status_history` PRIMARY KEY (id)

### public.purchase_invoice_line_taxes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_invoice_line_id | bigint | No |  |
| line_number | smallint | No |  |
| tax_id | bigint | Sí |  |
| tax_code_snapshot | character varying(40) | No |  |
| tax_name_snapshot | character varying(120) | No |  |
| tax_rate_snapshot | numeric(12,8) | No |  |
| taxable_base | numeric(20,6) | No |  |
| tax_amount | numeric(20,6) | No |  |
| jurisdiction_code_snapshot | character varying(50) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_invoice_line_taxes_values` CHECK (tax_rate_snapshot >= 0::numeric AND taxable_base >= 0::numeric AND tax_amount >= 0::numeric)
- `fk_purchase_invoice_line_taxes_invoice_line` FOREIGN KEY (tenant_id, purchase_invoice_line_id) REFERENCES purchase_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoice_line_taxes_tax` FOREIGN KEY (tenant_id, tax_id) REFERENCES taxes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_invoice_line_taxes` PRIMARY KEY (id)
- `trg_purchase_invoice_line_tax_total_from_tax` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_purchase_invoice_line_taxes_line_number` UNIQUE (tenant_id, purchase_invoice_line_id, line_number)

### public.purchase_invoice_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_invoice_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| item_code_snapshot | character varying(80) | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_price | numeric(20,6) | No |  |
| discount_amount | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_invoice_lines_amounts` CHECK (quantity > 0::numeric AND unit_price >= 0::numeric AND discount_amount >= 0::numeric AND line_subtotal >= 0::numeric AND line_tax_total >= 0::numeric AND line_total >= 0::numeric)
- `fk_purchase_invoice_lines_header` FOREIGN KEY (tenant_id, purchase_invoice_id) REFERENCES purchase_invoices(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoice_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoice_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoice_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoice_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_invoice_lines` PRIMARY KEY (id)
- `trg_purchase_invoice_line_tax_total_from_line` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_purchase_invoice_lines_number` UNIQUE (tenant_id, purchase_invoice_id, line_number)
- `uq_purchase_invoice_lines_tenant_id` UNIQUE (tenant_id, id)

### public.purchase_invoices

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| supplier_id | bigint | No |  |
| purchase_order_id | bigint | Sí |  |
| purchase_receipt_id | bigint | Sí |  |
| supplier_invoice_number | character varying(80) | No |  |
| received_at | timestamp with time zone | No |  |
| issued_on | date | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| supplier_name_snapshot | character varying(250) | No |  |
| supplier_identification_snapshot | character varying(100) | Sí |  |
| subtotal | numeric(20,6) | No |  |
| discount_total | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_invoices_exchange_rate_positive` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `ck_purchase_invoices_totals` CHECK (subtotal >= 0::numeric AND discount_total >= 0::numeric AND tax_total >= 0::numeric AND grand_total >= 0::numeric)
- `fk_purchase_invoices_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoices_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoices_order_company_supplier` FOREIGN KEY (tenant_id, purchase_order_id, company_id, supplier_id) REFERENCES purchase_orders(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoices_receipt_company_supplier` FOREIGN KEY (tenant_id, purchase_receipt_id, company_id, supplier_id) REFERENCES purchase_receipts(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_invoices_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_invoices` PRIMARY KEY (id)
- `uq_purchase_invoices_tenant_id` UNIQUE (tenant_id, id)
- `uq_purchase_invoices_tenant_id_company_id_supplier_id` UNIQUE (tenant_id, id, company_id, supplier_id)

### public.purchase_order_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_order_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| item_code_snapshot | character varying(80) | Sí |  |
| description_snapshot | text | No |  |
| quantity_ordered | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_price | numeric(20,6) | No |  |
| discount_amount | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_order_lines_amounts` CHECK (quantity_ordered > 0::numeric AND unit_price >= 0::numeric AND discount_amount >= 0::numeric AND line_subtotal >= 0::numeric AND line_tax_total >= 0::numeric AND line_total >= 0::numeric)
- `fk_purchase_order_lines_header` FOREIGN KEY (tenant_id, purchase_order_id) REFERENCES purchase_orders(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_order_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_order_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_order_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_order_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_order_lines` PRIMARY KEY (id)
- `uq_purchase_order_lines_number` UNIQUE (tenant_id, purchase_order_id, line_number)
- `uq_purchase_order_lines_tenant_id` UNIQUE (tenant_id, id)

### public.purchase_orders

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| supplier_id | bigint | No |  |
| purchase_request_id | bigint | Sí |  |
| order_number | character varying(60) | No |  |
| ordered_at | timestamp with time zone | No |  |
| expected_delivery_on | date | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| subtotal | numeric(20,6) | No |  |
| discount_total | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_orders_exchange_rate_positive` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `ck_purchase_orders_totals` CHECK (subtotal >= 0::numeric AND discount_total >= 0::numeric AND tax_total >= 0::numeric AND grand_total >= 0::numeric)
- `fk_purchase_orders_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_orders_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_orders_request_company` FOREIGN KEY (tenant_id, purchase_request_id, company_id) REFERENCES purchase_requests(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_orders_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_orders` PRIMARY KEY (id)
- `uq_purchase_orders_tenant_id` UNIQUE (tenant_id, id)
- `uq_purchase_orders_tenant_id_company_id_supplier_id` UNIQUE (tenant_id, id, company_id, supplier_id)

### public.purchase_receipt_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_receipt_id | bigint | No |  |
| line_number | integer | No |  |
| purchase_order_line_id | bigint | Sí |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity_received | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_receipt_lines_header` FOREIGN KEY (tenant_id, purchase_receipt_id) REFERENCES purchase_receipts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipt_lines_order_line` FOREIGN KEY (tenant_id, purchase_order_line_id) REFERENCES purchase_order_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipt_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipt_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipt_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipt_lines_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_receipt_lines` PRIMARY KEY (id)

### public.purchase_receipts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| supplier_id | bigint | No |  |
| purchase_order_id | bigint | Sí |  |
| receipt_number | character varying(60) | No |  |
| received_at | timestamp with time zone | No |  |
| warehouse_id | bigint | No |  |
| supplier_delivery_reference | character varying(100) | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_receipts_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipts_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipts_order_company_supplier` FOREIGN KEY (tenant_id, purchase_order_id, company_id, supplier_id) REFERENCES purchase_orders(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipts_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_receipts_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_receipts` PRIMARY KEY (id)
- `uq_purchase_receipts_tenant_id` UNIQUE (tenant_id, id)
- `uq_purchase_receipts_tenant_id_company_id_supplier_id` UNIQUE (tenant_id, id, company_id, supplier_id)

### public.purchase_request_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_request_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| estimated_unit_price | numeric(20,6) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_purchase_request_lines_quantity` CHECK (quantity > 0::numeric AND (estimated_unit_price IS NULL OR estimated_unit_price >= 0::numeric))
- `fk_purchase_request_lines_header` FOREIGN KEY (tenant_id, purchase_request_id) REFERENCES purchase_requests(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_request_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_request_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_request_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_request_lines` PRIMARY KEY (id)
- `uq_purchase_request_lines_number` UNIQUE (tenant_id, purchase_request_id, line_number)

### public.purchase_requests

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| request_number | character varying(60) | No |  |
| requested_by_user_id | uuid | Sí |  |
| requested_at | timestamp with time zone | No |  |
| required_on | date | Sí |  |
| cost_center_id | bigint | Sí |  |
| justification | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_requests_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_requests_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_requests_cost_center` FOREIGN KEY (tenant_id, company_id, cost_center_id) REFERENCES cost_centers(tenant_id, company_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_requests` PRIMARY KEY (id)
- `uq_purchase_requests_tenant_id` UNIQUE (tenant_id, id)
- `uq_purchase_requests_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.purchase_return_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| purchase_return_id | bigint | No |  |
| line_number | integer | No |  |
| purchase_invoice_line_id | bigint | Sí |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | No |  |
| condition_code | character varying(30) | Sí |  |
| disposition | character varying(30) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_return_lines_header` FOREIGN KEY (tenant_id, purchase_return_id) REFERENCES purchase_returns(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_return_lines_invoice_line` FOREIGN KEY (tenant_id, purchase_invoice_line_id) REFERENCES purchase_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_return_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_return_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_return_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_return_lines` PRIMARY KEY (id)

### public.purchase_returns

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| supplier_id | bigint | No |  |
| purchase_invoice_id | bigint | Sí |  |
| return_number | character varying(60) | No |  |
| returned_at | timestamp with time zone | No |  |
| warehouse_id | bigint | No |  |
| reason_code | character varying(40) | No |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_purchase_returns_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_returns_invoice_company_supplier` FOREIGN KEY (tenant_id, purchase_invoice_id, company_id, supplier_id) REFERENCES purchase_invoices(tenant_id, id, company_id, supplier_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_returns_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_purchase_returns_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_purchase_returns` PRIMARY KEY (id)
- `uq_purchase_returns_tenant_id` UNIQUE (tenant_id, id)

### public.receivable_adjustments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| receivable_id | bigint | No |  |
| adjustment_number | character varying(60) | No |  |
| adjustment_type | character varying(30) | No |  |
| adjustment_amount | numeric(20,6) | No |  |
| occurred_at | timestamp with time zone | No |  |
| reason_code | character varying(40) | No |  |
| description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_receivable_adjustments_receivable` FOREIGN KEY (tenant_id, receivable_id) REFERENCES receivables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_receivable_adjustments` PRIMARY KEY (id)

### public.receivable_installments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| receivable_id | bigint | No |  |
| installment_number | smallint | No |  |
| due_on | date | No |  |
| installment_amount | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_receivable_installments_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= installment_amount)
- `ck_receivable_installments_amount` CHECK (installment_amount > 0::numeric)
- `fk_receivable_installments_receivable` FOREIGN KEY (tenant_id, receivable_id) REFERENCES receivables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_receivable_installments` PRIMARY KEY (id)
- `uq_receivable_installments_number` UNIQUE (tenant_id, receivable_id, installment_number)
- `uq_receivable_installments_tenant_receivable_id_id` UNIQUE (tenant_id, receivable_id, id)

### public.receivables

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| customer_id | bigint | No |  |
| source_document_type | character varying(40) | No |  |
| source_document_id | bigint | No |  |
| receivable_number | character varying(60) | No |  |
| issued_on | date | No |  |
| due_on | date | No |  |
| currency_code | character(3) | No |  |
| original_amount | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_receivables_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= original_amount)
- `ck_receivables_amount` CHECK (original_amount >= 0::numeric AND due_on >= issued_on)
- `fk_receivables_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_receivables_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_receivables` PRIMARY KEY (id)
- `uq_receivables_tenant_id` UNIQUE (tenant_id, id)
- `uq_receivables_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.report_definitions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| report_code | character varying(60) | No |  |
| name | character varying(160) | No |  |
| description | text | Sí |  |
| module_code | character varying(50) | No |  |
| query_key | character varying(120) | No |  |
| required_permission_code | character varying(100) | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_report_definitions` PRIMARY KEY (id)
- `uq_report_definitions_tenant_id` UNIQUE (tenant_id, id)

### public.report_execution_history

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| report_definition_id | bigint | No |  |
| saved_report_id | bigint | Sí |  |
| executed_by_user_id | uuid | Sí |  |
| started_at | timestamp with time zone | No |  |
| completed_at | timestamp with time zone | Sí |  |
| execution_status | character varying(20) | No |  |
| row_count | bigint | Sí |  |
| duration_ms | bigint | Sí |  |
| error_code | character varying(80) | Sí |  |
| error_message | text | Sí |  |
| output_storage_key | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_report_execution_history_duration` CHECK (duration_ms IS NULL OR duration_ms >= 0)
- `ck_report_execution_history_row_count` CHECK (row_count IS NULL OR row_count >= 0)
- `fk_report_execution_history_definition` FOREIGN KEY (tenant_id, report_definition_id) REFERENCES report_definitions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_report_execution_history_saved_report` FOREIGN KEY (tenant_id, saved_report_id) REFERENCES saved_reports(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_report_execution_history` PRIMARY KEY (id)

### public.report_parameters

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| report_definition_id | bigint | No |  |
| parameter_code | character varying(60) | No |  |
| label | character varying(120) | No |  |
| data_type | character varying(20) | No |  |
| is_required | boolean | No | false |
| default_value | text | Sí |  |
| validation_rules | jsonb | Sí |  |
| display_order | smallint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_report_parameters_definition` FOREIGN KEY (tenant_id, report_definition_id) REFERENCES report_definitions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_report_parameters` PRIMARY KEY (id)
- `uq_report_parameters_code` UNIQUE (tenant_id, report_definition_id, parameter_code)

### public.sales_credit_note_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_credit_note_id | bigint | No |  |
| line_number | integer | No |  |
| sales_invoice_line_id | bigint | Sí |  |
| product_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_price | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_credit_note_lines_header` FOREIGN KEY (tenant_id, sales_credit_note_id) REFERENCES sales_credit_notes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_credit_note_lines_invoice_line` FOREIGN KEY (tenant_id, sales_invoice_line_id) REFERENCES sales_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_credit_note_lines` PRIMARY KEY (id)

### public.sales_credit_notes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| sales_invoice_id | bigint | No |  |
| credit_note_number | character varying(60) | No |  |
| series_code | character varying(30) | Sí |  |
| issued_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| subtotal | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| reason_code | character varying(40) | No |  |
| reason_description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_credit_notes_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_credit_notes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_credit_notes_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_credit_notes_invoice_same_customer_company` FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id) REFERENCES sales_invoices(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_credit_notes` PRIMARY KEY (id)
- `uq_sales_credit_notes_tenant_id` UNIQUE (tenant_id, id)

### public.sales_debit_note_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_debit_note_id | bigint | No |  |
| line_number | integer | No |  |
| sales_invoice_line_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_price | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_debit_note_lines_header` FOREIGN KEY (tenant_id, sales_debit_note_id) REFERENCES sales_debit_notes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_debit_note_lines_invoice_line` FOREIGN KEY (tenant_id, sales_invoice_line_id) REFERENCES sales_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_debit_note_lines` PRIMARY KEY (id)

### public.sales_debit_notes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| customer_id | bigint | No |  |
| sales_invoice_id | bigint | No |  |
| debit_note_number | character varying(60) | No |  |
| series_code | character varying(30) | Sí |  |
| issued_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| subtotal | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| reason_code | character varying(40) | No |  |
| reason_description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_debit_notes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_debit_notes_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_debit_notes_invoice_same_customer_company` FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id) REFERENCES sales_invoices(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_debit_notes` PRIMARY KEY (id)
- `uq_sales_debit_notes_tenant_id` UNIQUE (tenant_id, id)

### public.sales_deliveries

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| sales_order_id | bigint | Sí |  |
| delivery_number | character varying(60) | No |  |
| delivered_at | timestamp with time zone | Sí |  |
| delivery_address_snapshot | text | Sí |  |
| carrier_name | character varying(120) | Sí |  |
| tracking_reference | character varying(120) | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_deliveries_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_deliveries_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_deliveries_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_deliveries_order_same_customer_company` FOREIGN KEY (tenant_id, sales_order_id, company_id, customer_id) REFERENCES sales_orders(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_deliveries` PRIMARY KEY (id)
- `uq_sales_deliveries_tenant_id` UNIQUE (tenant_id, id)
- `uq_sales_deliveries_tenant_id_company_id_customer_id` UNIQUE (tenant_id, id, company_id, customer_id)

### public.sales_delivery_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_delivery_id | bigint | No |  |
| line_number | integer | No |  |
| sales_order_line_id | bigint | Sí |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity_ordered | numeric(20,6) | Sí |  |
| quantity_delivered | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| warehouse_id | bigint | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_delivery_lines_header` FOREIGN KEY (tenant_id, sales_delivery_id) REFERENCES sales_deliveries(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_delivery_lines_order_line` FOREIGN KEY (tenant_id, sales_order_line_id) REFERENCES sales_order_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_delivery_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_delivery_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_delivery_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_delivery_lines_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_delivery_lines` PRIMARY KEY (id)

### public.sales_document_status_history

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| document_type | character varying(30) | No |  |
| document_id | bigint | No |  |
| previous_status | character varying(20) | Sí |  |
| new_status | character varying(20) | No |  |
| changed_at | timestamp with time zone | No | now() |
| changed_by_user_id | uuid | Sí |  |
| reason | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_sales_document_status_history` PRIMARY KEY (id)

### public.sales_invoice_line_taxes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_invoice_line_id | bigint | No |  |
| line_number | smallint | No |  |
| tax_id | bigint | Sí |  |
| tax_code_snapshot | character varying(40) | No |  |
| tax_name_snapshot | character varying(120) | No |  |
| tax_rate_snapshot | numeric(12,8) | No |  |
| taxable_base | numeric(20,6) | No |  |
| tax_amount | numeric(20,6) | No |  |
| jurisdiction_code_snapshot | character varying(50) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_invoice_line_taxes_values` CHECK (tax_rate_snapshot >= 0::numeric AND taxable_base >= 0::numeric AND tax_amount >= 0::numeric)
- `fk_sales_invoice_line_taxes_invoice_line` FOREIGN KEY (tenant_id, sales_invoice_line_id) REFERENCES sales_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoice_line_taxes_tax` FOREIGN KEY (tenant_id, tax_id) REFERENCES taxes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_invoice_line_taxes` PRIMARY KEY (id)
- `trg_sales_invoice_line_tax_total_from_tax` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_sales_invoice_line_taxes_line_number` UNIQUE (tenant_id, sales_invoice_line_id, line_number)

### public.sales_invoice_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_invoice_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| item_code_snapshot | character varying(80) | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_symbol_snapshot | character varying(20) | Sí |  |
| unit_price | numeric(20,6) | No |  |
| discount_amount | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_invoice_lines_amounts` CHECK (quantity > 0::numeric AND unit_price >= 0::numeric AND discount_amount >= 0::numeric AND line_subtotal >= 0::numeric AND line_tax_total >= 0::numeric AND line_total >= 0::numeric)
- `fk_sales_invoice_lines_header` FOREIGN KEY (tenant_id, sales_invoice_id) REFERENCES sales_invoices(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoice_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoice_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoice_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoice_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_invoice_lines` PRIMARY KEY (id)
- `trg_sales_invoice_line_tax_total_from_line` TRIGGER DEFERRABLE INITIALLY DEFERRED
- `uq_sales_invoice_lines_number` UNIQUE (tenant_id, sales_invoice_id, line_number)
- `uq_sales_invoice_lines_tenant_id` UNIQUE (tenant_id, id)

### public.sales_invoices

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| sales_order_id | bigint | Sí |  |
| sales_delivery_id | bigint | Sí |  |
| invoice_number | character varying(60) | No |  |
| series_code | character varying(30) | Sí |  |
| issued_at | timestamp with time zone | No |  |
| due_on | date | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| customer_name_snapshot | character varying(250) | No |  |
| customer_identification_snapshot | character varying(100) | Sí |  |
| customer_address_snapshot | text | Sí |  |
| subtotal | numeric(20,6) | No |  |
| discount_total | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_invoices_exchange_rate_positive` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `ck_sales_invoices_totals` CHECK (subtotal >= 0::numeric AND discount_total >= 0::numeric AND tax_total >= 0::numeric AND grand_total >= 0::numeric)
- `fk_sales_invoices_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoices_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoices_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoices_delivery_same_customer_company` FOREIGN KEY (tenant_id, sales_delivery_id, company_id, customer_id) REFERENCES sales_deliveries(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_invoices_order_same_customer_company` FOREIGN KEY (tenant_id, sales_order_id, company_id, customer_id) REFERENCES sales_orders(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_invoices` PRIMARY KEY (id)
- `uq_sales_invoices_tenant_id` UNIQUE (tenant_id, id)
- `uq_sales_invoices_tenant_id_company_id_customer_id` UNIQUE (tenant_id, id, company_id, customer_id)

### public.sales_order_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_order_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| item_code_snapshot | character varying(80) | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_symbol_snapshot | character varying(20) | Sí |  |
| unit_price | numeric(20,6) | No |  |
| discount_amount | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_order_lines_amounts` CHECK (quantity > 0::numeric AND unit_price >= 0::numeric AND discount_amount >= 0::numeric AND line_subtotal >= 0::numeric AND line_tax_total >= 0::numeric AND line_total >= 0::numeric)
- `fk_sales_order_lines_header` FOREIGN KEY (tenant_id, sales_order_id) REFERENCES sales_orders(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_order_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_order_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_order_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_order_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_order_lines` PRIMARY KEY (id)
- `uq_sales_order_lines_number` UNIQUE (tenant_id, sales_order_id, line_number)
- `uq_sales_order_lines_tenant_id` UNIQUE (tenant_id, id)

### public.sales_orders

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| sales_quote_id | bigint | Sí |  |
| order_number | character varying(60) | No |  |
| ordered_at | timestamp with time zone | No |  |
| requested_delivery_date | date | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| subtotal | numeric(20,6) | No |  |
| discount_total | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_orders_exchange_rate_positive` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `ck_sales_orders_totals` CHECK (subtotal >= 0::numeric AND discount_total >= 0::numeric AND tax_total >= 0::numeric AND grand_total >= 0::numeric)
- `fk_sales_orders_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_orders_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_orders_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_orders_quote_same_customer_company` FOREIGN KEY (tenant_id, sales_quote_id, company_id, customer_id) REFERENCES sales_quotes(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_orders` PRIMARY KEY (id)
- `uq_sales_orders_tenant_id` UNIQUE (tenant_id, id)
- `uq_sales_orders_tenant_id_company_id_customer_id` UNIQUE (tenant_id, id, company_id, customer_id)

### public.sales_quote_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_quote_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| service_id | bigint | Sí |  |
| item_code_snapshot | character varying(80) | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| unit_symbol_snapshot | character varying(20) | Sí |  |
| unit_price | numeric(20,6) | No |  |
| discount_amount | numeric(20,6) | No |  |
| line_subtotal | numeric(20,6) | No |  |
| line_tax_total | numeric(20,6) | No |  |
| line_total | numeric(20,6) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_quote_lines_amounts` CHECK (quantity > 0::numeric AND unit_price >= 0::numeric AND discount_amount >= 0::numeric AND line_subtotal >= 0::numeric AND line_tax_total >= 0::numeric AND line_total >= 0::numeric)
- `fk_sales_quote_lines_header` FOREIGN KEY (tenant_id, sales_quote_id) REFERENCES sales_quotes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quote_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quote_lines_service` FOREIGN KEY (tenant_id, service_id) REFERENCES services(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quote_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quote_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_quote_lines` PRIMARY KEY (id)
- `uq_sales_quote_lines_number` UNIQUE (tenant_id, sales_quote_id, line_number)

### public.sales_quotes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| quote_number | character varying(60) | No |  |
| series_code | character varying(30) | Sí |  |
| issued_on | date | No |  |
| expires_on | date | Sí |  |
| currency_code | character(3) | No |  |
| exchange_rate | numeric(20,10) | Sí |  |
| subtotal | numeric(20,6) | No |  |
| discount_total | numeric(20,6) | No |  |
| tax_total | numeric(20,6) | No |  |
| grand_total | numeric(20,6) | No |  |
| notes | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_sales_quotes_date_order` CHECK (expires_on IS NULL OR expires_on >= issued_on)
- `ck_sales_quotes_exchange_rate_positive` CHECK (exchange_rate IS NULL OR exchange_rate > 0::numeric)
- `ck_sales_quotes_totals` CHECK (subtotal >= 0::numeric AND discount_total >= 0::numeric AND tax_total >= 0::numeric AND grand_total >= 0::numeric)
- `fk_sales_quotes_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quotes_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_quotes_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_quotes` PRIMARY KEY (id)
- `uq_sales_quotes_tenant_id` UNIQUE (tenant_id, id)
- `uq_sales_quotes_tenant_id_company_id_customer_id` UNIQUE (tenant_id, id, company_id, customer_id)

### public.sales_return_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| sales_return_id | bigint | No |  |
| line_number | integer | No |  |
| sales_invoice_line_id | bigint | Sí |  |
| product_id | bigint | Sí |  |
| product_variant_id | bigint | Sí |  |
| description_snapshot | text | No |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | Sí |  |
| warehouse_id | bigint | Sí |  |
| condition_code | character varying(30) | Sí |  |
| disposition | character varying(30) | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_return_lines_header` FOREIGN KEY (tenant_id, sales_return_id) REFERENCES sales_returns(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_return_lines_invoice_line` FOREIGN KEY (tenant_id, sales_invoice_line_id) REFERENCES sales_invoice_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_return_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_return_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_return_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_return_lines_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_return_lines` PRIMARY KEY (id)

### public.sales_returns

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| customer_id | bigint | No |  |
| sales_invoice_id | bigint | Sí |  |
| return_number | character varying(60) | No |  |
| returned_at | timestamp with time zone | No |  |
| reason_code | character varying(40) | No |  |
| reason_description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_sales_returns_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_returns_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_returns_customer` FOREIGN KEY (tenant_id, customer_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_sales_returns_invoice_same_customer_company` FOREIGN KEY (tenant_id, sales_invoice_id, company_id, customer_id) REFERENCES sales_invoices(tenant_id, id, company_id, customer_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_sales_returns` PRIMARY KEY (id)
- `uq_sales_returns_tenant_id` UNIQUE (tenant_id, id)

### public.saved_reports

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| report_definition_id | bigint | No |  |
| owner_user_id | uuid | No |  |
| report_name | character varying(160) | No |  |
| parameters | jsonb | No |  |
| sharing_scope | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_saved_reports_definition` FOREIGN KEY (tenant_id, report_definition_id) REFERENCES report_definitions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_saved_reports` PRIMARY KEY (id)
- `uq_saved_reports_tenant_id` UNIQUE (tenant_id, id)

### public.services

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| service_code | character varying(60) | No |  |
| name | character varying(200) | No |  |
| description | text | Sí |  |
| unit_of_measure_id | bigint | No |  |
| default_duration_minutes | integer | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_services_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_services` PRIMARY KEY (id)
- `uq_services_tenant_id` UNIQUE (tenant_id, id)

### public.stock_adjustment_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| stock_adjustment_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| quantity_delta | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | No |  |
| unit_cost | numeric(20,6) | Sí |  |
| reason_detail | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_adjustment_lines_cost` CHECK (unit_cost IS NULL OR unit_cost >= 0::numeric)
- `fk_stock_adjustment_lines_adjustment` FOREIGN KEY (tenant_id, stock_adjustment_id) REFERENCES stock_adjustments(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_adjustment_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_adjustment_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_adjustment_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_adjustment_lines` PRIMARY KEY (id)
- `uq_stock_adjustment_lines_number` UNIQUE (tenant_id, stock_adjustment_id, line_number)

### public.stock_adjustments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| adjustment_number | character varying(60) | No |  |
| adjustment_type | character varying(30) | No |  |
| occurred_at | timestamp with time zone | No |  |
| reason_code | character varying(40) | No |  |
| status | character varying(20) | No |  |
| approved_by_user_id | uuid | Sí |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_adjustments_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_adjustments_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_adjustments` PRIMARY KEY (id)
- `uq_stock_adjustments_tenant_id` UNIQUE (tenant_id, id)

### public.stock_balances

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| quantity_on_hand | numeric(20,6) | No |  |
| quantity_reserved | numeric(20,6) | No |  |
| quantity_available | numeric(20,6) | No |  |
| calculated_at | timestamp with time zone | No |  |
| version | bigint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_balances_consistency` CHECK (quantity_available = (quantity_on_hand - quantity_reserved) AND version >= 0)
- `ck_stock_balances_reserved_nonnegative` CHECK (quantity_reserved >= 0::numeric)
- `fk_stock_balances_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_balances_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_balances_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_balances_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_balances` PRIMARY KEY (id)

### public.stock_cost_layers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| source_movement_line_id | bigint | No |  |
| received_at | timestamp with time zone | No |  |
| quantity_in | numeric(20,6) | No |  |
| quantity_remaining | numeric(20,6) | No |  |
| unit_cost | numeric(20,6) | No |  |
| currency_code | character(3) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_cost_layers_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_cost_layers_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_cost_layers_source_movement_line` FOREIGN KEY (tenant_id, source_movement_line_id) REFERENCES stock_movement_lines(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_cost_layers_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_cost_layers_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_cost_layers` PRIMARY KEY (id)
- `uq_stock_cost_layers_tenant_id` UNIQUE (tenant_id, id)

### public.stock_count_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| stock_count_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| system_quantity | numeric(20,6) | No |  |
| counted_quantity | numeric(20,6) | Sí |  |
| unit_of_measure_id | bigint | No |  |
| variance_reason | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_count_lines_quantities` CHECK (system_quantity >= 0::numeric AND (counted_quantity IS NULL OR counted_quantity >= 0::numeric))
- `fk_stock_count_lines_count` FOREIGN KEY (tenant_id, stock_count_id) REFERENCES stock_counts(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_count_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_count_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_count_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_count_lines` PRIMARY KEY (id)
- `uq_stock_count_lines_number` UNIQUE (tenant_id, stock_count_id, line_number)

### public.stock_counts

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| count_number | character varying(60) | No |  |
| scheduled_at | timestamp with time zone | Sí |  |
| started_at | timestamp with time zone | Sí |  |
| completed_at | timestamp with time zone | Sí |  |
| count_type | character varying(30) | No |  |
| status | character varying(20) | No |  |
| created_by_user_id | uuid | Sí |  |
| approved_by_user_id | uuid | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_counts_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_counts_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_counts` PRIMARY KEY (id)
- `uq_stock_counts_tenant_id` UNIQUE (tenant_id, id)

### public.stock_lots

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| lot_number | character varying(100) | No |  |
| manufactured_on | date | Sí |  |
| expires_on | date | Sí |  |
| supplier_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_lots_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_lots_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_lots_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_lots` PRIMARY KEY (id)
- `uq_stock_lots_tenant_id` UNIQUE (tenant_id, id)

### public.stock_movement_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| stock_movement_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| quantity | numeric(20,6) | No |  |
| unit_of_measure_id | bigint | No |  |
| quantity_base | numeric(20,6) | No |  |
| unit_cost | numeric(20,6) | Sí |  |
| total_cost | numeric(20,6) | Sí |  |
| source_location_id | bigint | Sí |  |
| destination_location_id | bigint | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_movement_lines_quantity` CHECK (quantity > 0::numeric AND quantity_base > 0::numeric AND (unit_cost IS NULL OR unit_cost >= 0::numeric) AND (total_cost IS NULL OR total_cost >= 0::numeric))
- `fk_stock_movement_lines_destination_location` FOREIGN KEY (tenant_id, destination_location_id) REFERENCES warehouse_locations(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movement_lines_movement` FOREIGN KEY (tenant_id, stock_movement_id) REFERENCES stock_movements(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movement_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movement_lines_source_location` FOREIGN KEY (tenant_id, source_location_id) REFERENCES warehouse_locations(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movement_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movement_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_movement_lines` PRIMARY KEY (id)
- `uq_stock_movement_lines_number` UNIQUE (tenant_id, stock_movement_id, line_number)
- `uq_stock_movement_lines_tenant_id` UNIQUE (tenant_id, id)

### public.stock_movements

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| movement_number | character varying(60) | No |  |
| movement_type | character varying(30) | No |  |
| occurred_at | timestamp with time zone | No |  |
| source_document_type | character varying(40) | Sí |  |
| source_document_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_movements_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_movements_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_movements` PRIMARY KEY (id)
- `uq_stock_movements_tenant_id` UNIQUE (tenant_id, id)

### public.stock_reservations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| source_document_type | character varying(40) | No |  |
| source_document_id | bigint | No |  |
| quantity_reserved | numeric(20,6) | No |  |
| reserved_at | timestamp with time zone | No |  |
| expires_at | timestamp with time zone | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_reservations_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_reservations_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_reservations_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_reservations_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_reservations` PRIMARY KEY (id)

### public.stock_serial_numbers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| serial_number | character varying(120) | No |  |
| lot_id | bigint | Sí |  |
| current_warehouse_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_stock_serial_numbers_lot` FOREIGN KEY (tenant_id, lot_id) REFERENCES stock_lots(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_serial_numbers_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_serial_numbers_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_serial_numbers_warehouse` FOREIGN KEY (tenant_id, current_warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_serial_numbers` PRIMARY KEY (id)
- `uq_stock_serial_numbers_tenant_id` UNIQUE (tenant_id, id)

### public.stock_transfer_lines

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| stock_transfer_id | bigint | No |  |
| line_number | integer | No |  |
| product_id | bigint | No |  |
| product_variant_id | bigint | Sí |  |
| quantity_requested | numeric(20,6) | No |  |
| quantity_shipped | numeric(20,6) | Sí |  |
| quantity_received | numeric(20,6) | Sí |  |
| unit_of_measure_id | bigint | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_transfer_lines_quantities` CHECK (quantity_requested > 0::numeric AND (quantity_shipped IS NULL OR quantity_shipped >= 0::numeric) AND (quantity_received IS NULL OR quantity_received >= 0::numeric))
- `fk_stock_transfer_lines_product` FOREIGN KEY (tenant_id, product_id) REFERENCES products(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_transfer_lines_transfer` FOREIGN KEY (tenant_id, stock_transfer_id) REFERENCES stock_transfers(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_transfer_lines_unit` FOREIGN KEY (tenant_id, unit_of_measure_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_transfer_lines_variant_product` FOREIGN KEY (tenant_id, product_id, product_variant_id) REFERENCES product_variants(tenant_id, product_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_transfer_lines` PRIMARY KEY (id)
- `uq_stock_transfer_lines_number` UNIQUE (tenant_id, stock_transfer_id, line_number)

### public.stock_transfers

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| transfer_number | character varying(60) | No |  |
| source_warehouse_id | bigint | No |  |
| destination_warehouse_id | bigint | No |  |
| requested_at | timestamp with time zone | No |  |
| shipped_at | timestamp with time zone | Sí |  |
| received_at | timestamp with time zone | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_stock_transfers_different_warehouses` CHECK (source_warehouse_id <> destination_warehouse_id)
- `fk_stock_transfers_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_transfers_destination_warehouse_company` FOREIGN KEY (tenant_id, destination_warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_stock_transfers_source_warehouse_company` FOREIGN KEY (tenant_id, source_warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_stock_transfers` PRIMARY KEY (id)
- `uq_stock_transfers_tenant_id` UNIQUE (tenant_id, id)

### public.supplier_payment_allocations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| supplier_payment_id | bigint | No |  |
| payable_id | bigint | No |  |
| payable_installment_id | bigint | Sí |  |
| allocated_amount | numeric(20,6) | No |  |
| allocated_at | timestamp with time zone | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_supplier_payment_allocations_amount` CHECK (allocated_amount > 0::numeric)
- `fk_supplier_payment_allocations_installment_belongs_to_payable` FOREIGN KEY (tenant_id, payable_id, payable_installment_id) REFERENCES payable_installments(tenant_id, payable_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_supplier_payment_allocations_payable` FOREIGN KEY (tenant_id, payable_id) REFERENCES payables(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_supplier_payment_allocations_payment` FOREIGN KEY (tenant_id, supplier_payment_id) REFERENCES supplier_payments(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_supplier_payment_allocations` PRIMARY KEY (id)

### public.supplier_payments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| supplier_id | bigint | No |  |
| payment_number | character varying(60) | No |  |
| paid_at | timestamp with time zone | No |  |
| currency_code | character(3) | No |  |
| amount_paid | numeric(20,6) | No |  |
| financial_account_id | bigint | Sí |  |
| reference_number | character varying(120) | Sí |  |
| status | character varying(20) | No |  |
| notes | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allocated_amount | numeric(20,6) | No | 0 |

Restricciones

- `ck_supplier_payments_allocated_amount` CHECK (allocated_amount >= 0::numeric AND allocated_amount <= amount_paid)
- `ck_supplier_payments_amount` CHECK (amount_paid > 0::numeric)
- `fk_supplier_payments_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_supplier_payments_financial_account_company` FOREIGN KEY (tenant_id, financial_account_id, company_id) REFERENCES financial_accounts(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_supplier_payments_supplier` FOREIGN KEY (tenant_id, supplier_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_supplier_payments` PRIMARY KEY (id)
- `uq_supplier_payments_tenant_id` UNIQUE (tenant_id, id)
- `uq_supplier_payments_tenant_id_company_id_supplier_id` UNIQUE (tenant_id, id, company_id, supplier_id)

### public.supplier_profiles

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | No |  |
| default_currency_code | character(3) | Sí |  |
| default_lead_time_days | integer | Sí |  |
| supplier_rating | numeric(5,2) | Sí |  |
| supplier_status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_supplier_profiles_lead_time` CHECK (default_lead_time_days IS NULL OR default_lead_time_days >= 0)
- `fk_supplier_profiles_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_supplier_profiles` PRIMARY KEY (id)
- `uq_supplier_profiles_tenant_business_partner_id` UNIQUE (tenant_id, business_partner_id)

### public.tax_categories

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| country_code | character(2) | No |  |
| category_code | character varying(40) | No |  |
| name | character varying(120) | No |  |
| description | text | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_tax_categories` PRIMARY KEY (id)
- `uq_tax_categories_tenant_id` UNIQUE (tenant_id, id)

### public.tax_document_rules

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| country_code | character(2) | No |  |
| document_type_code | character varying(40) | No |  |
| tax_id | bigint | No |  |
| rule_code | character varying(50) | No |  |
| is_required | boolean | No | false |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_tax_document_rules_tax` FOREIGN KEY (tenant_id, tax_id) REFERENCES taxes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tax_document_rules` PRIMARY KEY (id)

### public.tax_exemptions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| business_partner_id | bigint | Sí |  |
| tax_id | bigint | No |  |
| exemption_code | character varying(60) | No |  |
| reference_number | character varying(100) | Sí |  |
| valid_during | daterange | No |  |
| supporting_document_key | text | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_tax_exemptions_partner` FOREIGN KEY (tenant_id, business_partner_id) REFERENCES business_partners(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tax_exemptions_tax` FOREIGN KEY (tenant_id, tax_id) REFERENCES taxes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tax_exemptions` PRIMARY KEY (id)

### public.tax_jurisdictions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| country_code | character(2) | No |  |
| jurisdiction_code | character varying(50) | No |  |
| name | character varying(160) | No |  |
| parent_jurisdiction_id | bigint | Sí |  |
| jurisdiction_type | character varying(30) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_tax_jurisdictions_parent` FOREIGN KEY (tenant_id, parent_jurisdiction_id) REFERENCES tax_jurisdictions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tax_jurisdictions` PRIMARY KEY (id)
- `uq_tax_jurisdictions_tenant_id` UNIQUE (tenant_id, id)

### public.tax_rates

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| tax_id | bigint | No |  |
| rate | numeric(12,8) | No |  |
| valid_during | daterange | No |  |
| jurisdiction_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_tax_rates_nonnegative` CHECK (rate >= 0::numeric)
- `ck_tax_rates_valid_range` CHECK (NOT isempty(valid_during))
- `ex_tax_rates_general_period` EXCLUDE USING gist (tenant_id WITH =, tax_id WITH =, valid_during WITH &&) WHERE (jurisdiction_id IS NULL)
- `ex_tax_rates_jurisdiction_period` EXCLUDE USING gist (tenant_id WITH =, tax_id WITH =, jurisdiction_id WITH =, valid_during WITH &&) WHERE (jurisdiction_id IS NOT NULL)
- `fk_tax_rates_jurisdiction` FOREIGN KEY (tenant_id, jurisdiction_id) REFERENCES tax_jurisdictions(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_tax_rates_tax` FOREIGN KEY (tenant_id, tax_id) REFERENCES taxes(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_tax_rates` PRIMARY KEY (id)

### public.taxes

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| tax_category_id | bigint | No |  |
| tax_code | character varying(40) | No |  |
| name | character varying(120) | No |  |
| tax_type | character varying(30) | No |  |
| calculation_method | character varying(30) | No |  |
| is_inclusive | boolean | No | false |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_taxes_category` FOREIGN KEY (tenant_id, tax_category_id) REFERENCES tax_categories(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_taxes` PRIMARY KEY (id)
- `uq_taxes_tenant_id` UNIQUE (tenant_id, id)

### public.unit_conversions

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| from_unit_id | bigint | No |  |
| to_unit_id | bigint | No |  |
| conversion_factor | numeric(20,10) | No |  |
| valid_during | daterange | Sí |  |
| is_exact | boolean | No | true |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_unit_conversions_distinct_units` CHECK (from_unit_id <> to_unit_id)
- `ck_unit_conversions_positive_factor` CHECK (conversion_factor > 0::numeric)
- `ex_unit_conversions_validity` EXCLUDE USING gist (tenant_id WITH =, from_unit_id WITH =, to_unit_id WITH =, COALESCE(valid_during, daterange(NULL::date, NULL::date, '[)'::text)) WITH &&)
- `fk_unit_conversions_from_unit` FOREIGN KEY (tenant_id, from_unit_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_unit_conversions_to_unit` FOREIGN KEY (tenant_id, to_unit_id) REFERENCES units_of_measure(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_unit_conversions` PRIMARY KEY (id)

### public.units_of_measure

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| unit_code | character varying(20) | No |  |
| name | character varying(100) | No |  |
| symbol | character varying(20) | No |  |
| dimension | character varying(30) | No |  |
| decimal_precision | smallint | No |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_units_of_measure` PRIMARY KEY (id)
- `uq_units_of_measure_tenant_id` UNIQUE (tenant_id, id)

### public.warehouse_assignments

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| company_membership_id | bigint | No |  |
| warehouse_id | bigint | No |  |
| valid_from | timestamp with time zone | No |  |
| valid_until | timestamp with time zone | Sí |  |
| assignment_status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `ck_warehouse_assignments_validity` CHECK (valid_until IS NULL OR valid_until > valid_from)
- `fk_warehouse_assignments_membership_company` FOREIGN KEY (tenant_id, company_membership_id, company_id) REFERENCES company_memberships(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_warehouse_assignments_warehouse_company` FOREIGN KEY (tenant_id, warehouse_id, company_id) REFERENCES warehouses(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_warehouse_assignments` PRIMARY KEY (id)

### public.warehouse_locations

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| warehouse_id | bigint | No |  |
| parent_location_id | bigint | Sí |  |
| location_code | character varying(60) | No |  |
| name | character varying(120) | Sí |  |
| location_type | character varying(30) | No |  |
| is_pickable | boolean | No | true |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `fk_warehouse_locations_parent_same_warehouse` FOREIGN KEY (tenant_id, warehouse_id, parent_location_id) REFERENCES warehouse_locations(tenant_id, warehouse_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_warehouse_locations_warehouse` FOREIGN KEY (tenant_id, warehouse_id) REFERENCES warehouses(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_warehouse_locations` PRIMARY KEY (id)
- `uq_warehouse_locations_tenant_id` UNIQUE (tenant_id, id)
- `uq_warehouse_locations_tenant_warehouse_id_id` UNIQUE (tenant_id, warehouse_id, id)

### public.warehouses

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| company_id | bigint | No |  |
| branch_id | bigint | Sí |  |
| warehouse_code | character varying(40) | No |  |
| name | character varying(160) | No |  |
| warehouse_type | character varying(30) | No |  |
| address_id | bigint | Sí |  |
| status | character varying(20) | No |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |
| allow_negative_stock | boolean | No | false |

Restricciones

- `fk_warehouses_branch_company` FOREIGN KEY (tenant_id, branch_id, company_id) REFERENCES branches(tenant_id, id, company_id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `fk_warehouses_company` FOREIGN KEY (tenant_id, company_id) REFERENCES companies(tenant_id, id) ON UPDATE RESTRICT ON DELETE RESTRICT
- `pk_warehouses` PRIMARY KEY (id)
- `uq_warehouses_tenant_id` UNIQUE (tenant_id, id)
- `uq_warehouses_tenant_id_company_id` UNIQUE (tenant_id, id, company_id)

### public.withholding_types

| Columna | Tipo | Nulo | Valor inicial |
|---|---|---|---|
| tenant_id | uuid | No |  |
| id | bigint | No | IDENTITY a |
| country_code | character(2) | No |  |
| withholding_code | character varying(40) | No |  |
| name | character varying(120) | No |  |
| calculation_base | character varying(30) | No |  |
| default_rate | numeric(12,8) | Sí |  |
| valid_during | daterange | Sí |  |
| created_at | timestamp with time zone | No | now() |
| updated_at | timestamp with time zone | No | now() |
| created_by_user_id | uuid | Sí |  |
| updated_by_user_id | uuid | Sí |  |

Restricciones

- `pk_withholding_types` PRIMARY KEY (id)
