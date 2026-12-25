-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: tables. PostgreSQL 15+.



-- ============================================================================
-- 02. IDENTIDAD GLOBAL Y TENANCY
-- ============================================================================

CREATE TABLE users (
    id                  UUID  DEFAULT gen_random_uuid(),
    display_name        VARCHAR(160) NOT NULL,
    preferred_locale    VARCHAR(20) NOT NULL DEFAULT 'es-CO',
    time_zone           VARCHAR(80) NOT NULL DEFAULT 'America/Bogota',
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    last_login_at       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenants (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_code         VARCHAR(50) NOT NULL,
    name                VARCHAR(180) NOT NULL,
    legal_name          VARCHAR(250),
    status              VARCHAR(20) NOT NULL DEFAULT 'pending',
    country_code        CHAR(2),
    default_locale      VARCHAR(20) NOT NULL DEFAULT 'es-CO',
    time_zone           VARCHAR(80) NOT NULL DEFAULT 'America/Bogota',
    created_by_user_id  UUID,
    suspended_at        TIMESTAMPTZ,
    deleted_at          TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_domains (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    domain_name             VARCHAR(253) NOT NULL,
    domain_normalized       VARCHAR(253) GENERATED ALWAYS AS (lower(btrim(domain_name))) STORED,
    is_primary              BOOLEAN NOT NULL DEFAULT false,
    verification_status     VARCHAR(20) NOT NULL DEFAULT 'pending',
    verification_token_hash BYTEA,
    verified_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_status_history (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    previous_status     VARCHAR(20),
    new_status          VARCHAR(20) NOT NULL,
    reason              TEXT,
    changed_by_user_id  UUID,
    changed_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_memberships (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    user_id             UUID NOT NULL,
    membership_status   VARCHAR(20) NOT NULL DEFAULT 'invited',
    joined_at           TIMESTAMPTZ,
    suspended_at        TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_invitations (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    invited_email           VARCHAR(320) NOT NULL,
    invited_email_normalized VARCHAR(320) GENERATED ALWAYS AS (lower(btrim(invited_email))) STORED,
    invitation_token_hash   BYTEA NOT NULL,
    invitation_status       VARCHAR(20) NOT NULL DEFAULT 'pending',
    invited_by_user_id      UUID NOT NULL,
    expires_at              TIMESTAMPTZ NOT NULL,
    accepted_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 03. CREDENCIALES Y MÉTODOS DE AUTENTICACIÓN
-- ============================================================================

CREATE TABLE user_email_addresses (
    id                  UUID  DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    email               VARCHAR(320) NOT NULL,
    email_normalized    VARCHAR(320) GENERATED ALWAYS AS (lower(btrim(email))) STORED,
    is_primary          BOOLEAN NOT NULL DEFAULT false,
    verified_at         TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE user_authenticators (
    id                      UUID  DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL,
    authenticator_type      VARCHAR(20) NOT NULL,
    password_hash           TEXT,
    credential_id           BYTEA,
    credential_public_key   BYTEA,
    sign_count              BIGINT NOT NULL DEFAULT 0,
    display_label           VARCHAR(120),
    last_used_at            TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE external_identities (
    id                  UUID  DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    provider_code       VARCHAR(60) NOT NULL,
    provider_subject    VARCHAR(255) NOT NULL,
    email_at_provider   VARCHAR(320),
    linked_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_login_at       TIMESTAMPTZ);



CREATE TABLE user_sessions (
    id                  UUID  DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    session_token_hash  BYTEA NOT NULL,
    ip_address          INET,
    user_agent          TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at        TIMESTAMPTZ,
    expires_at          TIMESTAMPTZ NOT NULL,
    revoked_at          TIMESTAMPTZ);



CREATE TABLE user_mfa_methods (
    id                      UUID  DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL,
    method_type             VARCHAR(20) NOT NULL,
    encrypted_secret        BYTEA,
    destination             VARCHAR(320),
    is_primary              BOOLEAN NOT NULL DEFAULT false,
    verified_at             TIMESTAMPTZ,
    disabled_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE user_recovery_codes (
    id                  UUID  DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    code_hash           BYTEA NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    used_at             TIMESTAMPTZ);



-- ============================================================================
-- 04. ROLES Y PERMISOS
-- ============================================================================

CREATE TABLE roles (
    id                  UUID  DEFAULT gen_random_uuid(),
    scope               VARCHAR(20) NOT NULL,
    role_code           VARCHAR(80) NOT NULL,
    name                VARCHAR(120) NOT NULL,
    description         TEXT,
    is_system           BOOLEAN NOT NULL DEFAULT false,
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE permissions (
    id                  UUID  DEFAULT gen_random_uuid(),
    scope               VARCHAR(20) NOT NULL,
    permission_code     VARCHAR(120) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    resource            VARCHAR(100) NOT NULL,
    action              VARCHAR(60) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE role_permissions (
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL,
    permission_id       UUID NOT NULL,
    permission_scope    VARCHAR(20) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE platform_role_assignments (
    id                  UUID  DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL DEFAULT 'platform',
    assigned_by_user_id UUID,
    assigned_at         TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_role_assignments (
    id                  UUID  DEFAULT gen_random_uuid(),
    membership_id       UUID NOT NULL,
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL DEFAULT 'tenant',
    assigned_by_user_id UUID,
    assigned_at         TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 05. CATÁLOGO DE MÓDULOS Y CAPACIDADES
-- ============================================================================

CREATE TABLE modules (
    id                  UUID  DEFAULT gen_random_uuid(),
    module_code         VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    is_core             BOOLEAN NOT NULL DEFAULT false,
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE module_versions (
    id                  UUID  DEFAULT gen_random_uuid(),
    module_id           UUID NOT NULL,
    version             VARCHAR(40) NOT NULL,
    release_status      VARCHAR(20) NOT NULL DEFAULT 'draft',
    released_at         TIMESTAMPTZ,
    minimum_platform_version VARCHAR(40),
    release_notes       TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE capabilities (
    id                  UUID  DEFAULT gen_random_uuid(),
    capability_code     VARCHAR(120) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    value_type          VARCHAR(20) NOT NULL DEFAULT 'boolean',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE module_capabilities (
    module_id           UUID NOT NULL,
    capability_id      UUID NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE module_dependencies (
    module_id               UUID NOT NULL,
    depends_on_module_id    UUID NOT NULL,
    minimum_version         VARCHAR(40),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_module_installations (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    module_id           UUID NOT NULL,
    module_version_id   UUID NOT NULL,
    installation_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    installed_at        TIMESTAMPTZ,
    installed_by_user_id UUID,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_module_installation_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    installation_id     UUID NOT NULL,
    event_type          VARCHAR(40) NOT NULL,
    previous_status     VARCHAR(20),
    new_status          VARCHAR(20),
    message             TEXT,
    performed_by_user_id UUID,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 06. PLANES, VERSIONES, PRECIOS Y SUSCRIPCIONES
-- ============================================================================

CREATE TABLE plans (
    id                  UUID  DEFAULT gen_random_uuid(),
    plan_code           VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    is_public            BOOLEAN NOT NULL DEFAULT true,
    plan_status         VARCHAR(20) NOT NULL DEFAULT 'draft',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE plan_versions (
    id                  UUID  DEFAULT gen_random_uuid(),
    plan_id             UUID NOT NULL,
    version_number      INTEGER NOT NULL,
    version_status      VARCHAR(20) NOT NULL DEFAULT 'draft',
    effective_from      TIMESTAMPTZ,
    effective_until     TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at        TIMESTAMPTZ);



CREATE TABLE plan_prices (
    id                      UUID  DEFAULT gen_random_uuid(),
    plan_version_id         UUID NOT NULL,
    currency_code           CHAR(3) NOT NULL,
    billing_interval        VARCHAR(20) NOT NULL,
    billing_interval_count  SMALLINT NOT NULL DEFAULT 1,
    unit_price              NUMERIC(20, 6) NOT NULL,
    tax_inclusive           BOOLEAN NOT NULL DEFAULT false,
    valid_from              TIMESTAMPTZ NOT NULL,
    valid_until             TIMESTAMPTZ,
    is_active               BOOLEAN NOT NULL DEFAULT true,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE plan_version_entitlements (
    id                  UUID  DEFAULT gen_random_uuid(),
    plan_version_id     UUID NOT NULL,
    capability_id       UUID NOT NULL,
    value_type          VARCHAR(20) NOT NULL,
    boolean_value       BOOLEAN,
    integer_value       BIGINT,
    numeric_value       NUMERIC(20, 6),
    text_value          TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE subscriptions (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    plan_id                 UUID NOT NULL,
    plan_version_id         UUID NOT NULL,
    plan_price_id           UUID,
    subscription_status     VARCHAR(20) NOT NULL DEFAULT 'trialing',
    started_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    trial_ends_at           TIMESTAMPTZ,
    current_period_start    TIMESTAMPTZ,
    current_period_end      TIMESTAMPTZ,
    cancel_at_period_end    BOOLEAN NOT NULL DEFAULT false,
    cancelled_at            TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE subscription_items (
    id                  UUID  DEFAULT gen_random_uuid(),
    subscription_id     UUID NOT NULL,
    item_code           VARCHAR(100) NOT NULL,
    description         VARCHAR(250) NOT NULL,
    item_type           VARCHAR(30) NOT NULL,
    module_id           UUID,
    quantity            NUMERIC(18, 4) NOT NULL DEFAULT 1,
    unit_price          NUMERIC(20, 6) NOT NULL,
    currency_code       CHAR(3) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE subscription_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    subscription_id     UUID NOT NULL,
    event_type          VARCHAR(60) NOT NULL,
    description         TEXT,
    event_payload       JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_entitlement_overrides (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    capability_id       UUID NOT NULL,
    value_type          VARCHAR(20) NOT NULL,
    boolean_value       BOOLEAN,
    integer_value       BIGINT,
    numeric_value       NUMERIC(20, 6),
    text_value          TEXT,
    reason              TEXT NOT NULL,
    valid_from          TIMESTAMPTZ NOT NULL DEFAULT now(),
    valid_until         TIMESTAMPTZ,
    created_by_user_id  UUID,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 07. FACTURACIÓN DEL PROVEEDOR SaaS (NO facturación comercial del ERP)
-- ============================================================================

CREATE TABLE saas_billing_profiles (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    legal_name          VARCHAR(250) NOT NULL,
    tax_identifier      VARCHAR(100),
    billing_email       VARCHAR(320) NOT NULL,
    country_code        CHAR(2) NOT NULL,
    administrative_area VARCHAR(120),
    city                VARCHAR(120) NOT NULL,
    postal_code         VARCHAR(20),
    address_line_1      VARCHAR(250) NOT NULL,
    address_line_2      VARCHAR(250),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE saas_invoices (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    subscription_id         UUID,
    invoice_number           VARCHAR(60) NOT NULL,
    invoice_status           VARCHAR(20) NOT NULL DEFAULT 'draft',
    issued_at                TIMESTAMPTZ,
    due_at                   TIMESTAMPTZ,
    currency_code            CHAR(3) NOT NULL,
    customer_legal_name      VARCHAR(250) NOT NULL,
    customer_tax_identifier VARCHAR(100),
    billing_email            VARCHAR(320) NOT NULL,
    billing_address          TEXT NOT NULL,
    subtotal_amount          NUMERIC(20, 6) NOT NULL DEFAULT 0,
    tax_amount               NUMERIC(20, 6) NOT NULL DEFAULT 0,
    total_amount             NUMERIC(20, 6) NOT NULL DEFAULT 0,
    paid_at                  TIMESTAMPTZ,
    created_at               TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at               TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE saas_invoice_lines (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    invoice_id          UUID NOT NULL,
    line_number         INTEGER NOT NULL,
    description         VARCHAR(500) NOT NULL,
    quantity            NUMERIC(18, 4) NOT NULL,
    unit_price          NUMERIC(20, 6) NOT NULL,
    tax_rate            NUMERIC(12, 8) NOT NULL DEFAULT 0,
    subtotal_amount     NUMERIC(20, 6) NOT NULL,
    tax_amount          NUMERIC(20, 6) NOT NULL,
    total_amount        NUMERIC(20, 6) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE payment_methods (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    provider_code           VARCHAR(60) NOT NULL,
    method_type             VARCHAR(30) NOT NULL,
    provider_method_token   VARCHAR(255) NOT NULL,
    card_brand              VARCHAR(40),
    card_last_four          CHAR(4),
    expiry_month            SMALLINT,
    expiry_year             SMALLINT,
    is_default              BOOLEAN NOT NULL DEFAULT false,
    method_status           VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE saas_payments (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    payment_method_id       UUID,
    provider_code           VARCHAR(60) NOT NULL,
    provider_payment_id     VARCHAR(255),
    idempotency_key         VARCHAR(160),
    payment_status          VARCHAR(20) NOT NULL DEFAULT 'pending',
    amount                  NUMERIC(20, 6) NOT NULL,
    currency_code           CHAR(3) NOT NULL,
    authorized_at           TIMESTAMPTZ,
    captured_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE saas_payment_allocations (
    tenant_id       UUID NOT NULL,
    payment_id      UUID NOT NULL,
    invoice_id      UUID NOT NULL,
    allocated_amount NUMERIC(20, 6) NOT NULL,
    allocated_at    TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE payment_attempts (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    payment_id          UUID NOT NULL,
    attempt_number      SMALLINT NOT NULL,
    attempt_status      VARCHAR(20) NOT NULL DEFAULT 'created',
    provider_reference  VARCHAR(255),
    request_reference   VARCHAR(255),
    response_code       VARCHAR(80),
    error_message       TEXT,
    started_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at         TIMESTAMPTZ);



CREATE TABLE payment_provider_events (
    id                      UUID  DEFAULT gen_random_uuid(),
    payment_attempt_id      UUID NOT NULL,
    provider_code           VARCHAR(60) NOT NULL,
    provider_event_id       VARCHAR(255) NOT NULL,
    event_type              VARCHAR(100) NOT NULL,
    event_payload           JSONB NOT NULL,
    received_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    processed_at            TIMESTAMPTZ);



CREATE TABLE payment_refunds (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    payment_id          UUID NOT NULL,
    provider_refund_id  VARCHAR(255),
    refund_status       VARCHAR(20) NOT NULL DEFAULT 'pending',
    amount              NUMERIC(20, 6) NOT NULL,
    reason              TEXT,
    requested_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at        TIMESTAMPTZ);



-- ============================================================================
-- 08. REGISTRO Y ASIGNACIÓN DE ALMACENAMIENTO
-- ============================================================================

CREATE TABLE data_stores (
    id                      UUID  DEFAULT gen_random_uuid(),
    store_code              VARCHAR(80) NOT NULL,
    store_kind              VARCHAR(20) NOT NULL,
    database_engine         VARCHAR(30) NOT NULL DEFAULT 'postgresql',
    environment             VARCHAR(20) NOT NULL,
    host_name               VARCHAR(255),
    port_number             INTEGER,
    database_name           VARCHAR(120) NOT NULL,
    region_code             VARCHAR(60),
    connection_secret_ref   VARCHAR(500) NOT NULL,
    store_status            VARCHAR(20) NOT NULL DEFAULT 'provisioning',
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_database_assignments (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    data_store_id           UUID NOT NULL,
    assignment_purpose      VARCHAR(30) NOT NULL,
    module_id               UUID,
    schema_name             VARCHAR(120) NOT NULL DEFAULT 'public',
    assignment_status       VARCHAR(20) NOT NULL DEFAULT 'active',
    assigned_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    ended_at                TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE database_provisioning_jobs (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    data_store_id           UUID,
    requested_by_user_id    UUID,
    job_type                VARCHAR(30) NOT NULL,
    job_status              VARCHAR(20) NOT NULL DEFAULT 'queued',
    request_payload         JSONB NOT NULL DEFAULT '{}'::jsonb,
    result_payload          JSONB,
    error_message           TEXT,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    started_at              TIMESTAMPTZ,
    finished_at             TIMESTAMPTZ);



CREATE TABLE database_migration_runs (
    id                  UUID  DEFAULT gen_random_uuid(),
    data_store_id       UUID NOT NULL,
    module_id           UUID,
    migration_name      VARCHAR(180) NOT NULL,
    from_version        VARCHAR(40),
    to_version          VARCHAR(40) NOT NULL,
    checksum            VARCHAR(128) NOT NULL,
    migration_status    VARCHAR(20) NOT NULL DEFAULT 'pending',
    started_at          TIMESTAMPTZ,
    finished_at         TIMESTAMPTZ,
    error_message       TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 09. MEDICIÓN DE USO Y LÍMITES
-- ============================================================================

CREATE TABLE usage_metric_definitions (
    id                  UUID  DEFAULT gen_random_uuid(),
    metric_code         VARCHAR(100) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    unit_code           VARCHAR(40) NOT NULL,
    aggregation_type    VARCHAR(20) NOT NULL DEFAULT 'sum',
    is_billable         BOOLEAN NOT NULL DEFAULT false,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE usage_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    quantity            NUMERIC(20, 6) NOT NULL,
    occurred_at         TIMESTAMPTZ NOT NULL,
    source_code         VARCHAR(80) NOT NULL,
    idempotency_key     VARCHAR(160),
    event_attributes    JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE usage_period_aggregates (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    period_start        TIMESTAMPTZ NOT NULL,
    period_end          TIMESTAMPTZ NOT NULL,
    aggregate_value     NUMERIC(24, 6) NOT NULL,
    event_count         BIGINT NOT NULL DEFAULT 0,
    calculated_at       TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE usage_alerts (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    alert_code          VARCHAR(100) NOT NULL,
    comparison_operator VARCHAR(10) NOT NULL,
    threshold_value     NUMERIC(24, 6) NOT NULL,
    alert_status        VARCHAR(20) NOT NULL DEFAULT 'active',
    last_triggered_at   TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 10. AUDITORÍA, SEGURIDAD Y API KEYS
-- ============================================================================

CREATE TABLE audit_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID,
    actor_user_id       UUID,
    event_code          VARCHAR(120) NOT NULL,
    aggregate_type      VARCHAR(120) NOT NULL,
    aggregate_id        VARCHAR(160),
    correlation_id      UUID,
    source_ip           INET,
    event_payload       JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE security_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID,
    user_id             UUID,
    event_code          VARCHAR(120) NOT NULL,
    severity            VARCHAR(20) NOT NULL,
    source_ip           INET,
    user_agent          TEXT,
    details             JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at         TIMESTAMPTZ);



CREATE TABLE api_keys (
    id                  UUID  DEFAULT gen_random_uuid(),
    key_scope           VARCHAR(20) NOT NULL,
    tenant_id           UUID,
    created_by_user_id  UUID NOT NULL,
    key_name            VARCHAR(120) NOT NULL,
    key_prefix          VARCHAR(24) NOT NULL,
    key_hash            BYTEA NOT NULL,
    key_status          VARCHAR(20) NOT NULL DEFAULT 'active',
    expires_at          TIMESTAMPTZ,
    last_used_at        TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    revoked_at          TIMESTAMPTZ);



CREATE TABLE api_key_permissions (
    api_key_id          UUID NOT NULL,
    key_scope           VARCHAR(20) NOT NULL,
    permission_id       UUID NOT NULL,
    permission_scope    VARCHAR(20) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE platform_settings (
    setting_key         VARCHAR(160) ,
    setting_value       JSONB NOT NULL,
    description         TEXT,
    is_sensitive        BOOLEAN NOT NULL DEFAULT false,
    updated_by_user_id  UUID,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_platform_settings (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    setting_key         VARCHAR(160) NOT NULL,
    setting_value       JSONB NOT NULL,
    updated_by_user_id  UUID,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



-- ============================================================================
-- 11. NOTIFICACIONES
-- ============================================================================

CREATE TABLE notification_templates (
    id                  UUID  DEFAULT gen_random_uuid(),
    template_code       VARCHAR(120) NOT NULL,
    channel             VARCHAR(20) NOT NULL,
    locale              VARCHAR(20) NOT NULL DEFAULT 'es-CO',
    subject_template    TEXT,
    body_template       TEXT NOT NULL,
    template_status     VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE notifications (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID,
    user_id             UUID NOT NULL,
    template_id         UUID,
    channel             VARCHAR(20) NOT NULL,
    subject             TEXT,
    body                TEXT NOT NULL,
    notification_status VARCHAR(20) NOT NULL DEFAULT 'queued',
    scheduled_at        TIMESTAMPTZ,
    sent_at             TIMESTAMPTZ,
    read_at             TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE notification_deliveries (
    id                      UUID  DEFAULT gen_random_uuid(),
    notification_id         UUID NOT NULL,
    attempt_number          SMALLINT NOT NULL,
    delivery_status         VARCHAR(20) NOT NULL DEFAULT 'queued',
    provider_code           VARCHAR(60),
    provider_message_id     VARCHAR(255),
    response_code           VARCHAR(80),
    error_message           TEXT,
    attempted_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at            TIMESTAMPTZ);



-- ============================================================================
-- 12. INTEGRACIONES Y WEBHOOKS
-- ============================================================================

CREATE TABLE integration_providers (
    id                  UUID  DEFAULT gen_random_uuid(),
    provider_code       VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    integration_type    VARCHAR(40) NOT NULL,
    provider_status     VARCHAR(20) NOT NULL DEFAULT 'active',
    documentation_url   TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE tenant_integrations (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    provider_id             UUID NOT NULL,
    integration_status      VARCHAR(20) NOT NULL DEFAULT 'pending',
    external_account_ref    VARCHAR(255),
    connection_secret_ref   VARCHAR(500),
    configuration           JSONB NOT NULL DEFAULT '{}'::jsonb,
    connected_at            TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE webhook_endpoints (
    id                      UUID  DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    event_code              VARCHAR(120) NOT NULL,
    endpoint_url            TEXT NOT NULL,
    signing_secret_ref      VARCHAR(500) NOT NULL,
    endpoint_status         VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE webhook_events (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    event_code          VARCHAR(120) NOT NULL,
    event_payload       JSONB NOT NULL,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now());



CREATE TABLE webhook_delivery_attempts (
    id                  UUID  DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    endpoint_id         UUID NOT NULL,
    event_id            UUID NOT NULL,
    attempt_number      SMALLINT NOT NULL,
    delivery_status     VARCHAR(20) NOT NULL DEFAULT 'queued',
    http_status_code    SMALLINT,
    response_excerpt    TEXT,
    error_message       TEXT,
    attempted_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at        TIMESTAMPTZ);
