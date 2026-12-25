-- ============================================================================
-- PLATFORM_DB - Esquema inicial del plano de control SaaS
-- PostgreSQL 15+
--
-- Alcance:
--   * Tenants e identidad global
--   * Membresías y control de acceso
--   * Catálogo e instalación de módulos
--   * Planes, suscripciones y facturación del SaaS
--   * Registro de almacenamiento, aprovisionamiento y migraciones
--   * Medición de uso, auditoría, notificaciones e integraciones
--
-- IMPORTANTE:
--   1. Ejecutar conectado a la base `platform_db` creada con el archivo 00.
--   2. Este script crea tablas nuevas. No es una migración para una BD existente.
--   3. UUID v4 se usa como PK para identificadores globales y referencias entre
--      PLATFORM_DB y ERP_SHARED_DB. No existen FKs entre bases PostgreSQL.
--   4. Las credenciales de conexiones y proveedores NO se guardan aquí: solo
--      referencias a un Secret Manager mediante *_secret_ref.
--   5. El alcance y nombres se basan en PLATFORM_DB_modelo_inicial.drawio; los
--      atributos detallados son una propuesta técnica donde el diagrama no los
--      especifica.
-- ============================================================================

BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist;

SET search_path TO public;

-- ============================================================================
-- 01. FUNCIONES COMUNES
-- ============================================================================

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

-- ============================================================================
-- 02. IDENTIDAD GLOBAL Y TENANCY
-- ============================================================================

CREATE TABLE users (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    display_name        VARCHAR(160) NOT NULL,
    preferred_locale    VARCHAR(20) NOT NULL DEFAULT 'es-CO',
    time_zone           VARCHAR(80) NOT NULL DEFAULT 'America/Bogota',
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    last_login_at       TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT ck_users_status
        CHECK (status IN ('pending', 'active', 'suspended', 'locked', 'deleted'))
);

CREATE TABLE tenants (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_tenants_tenant_code UNIQUE (tenant_code),
    CONSTRAINT ck_tenants_code_not_empty CHECK (btrim(tenant_code) <> ''),
    CONSTRAINT ck_tenants_name_not_empty CHECK (btrim(name) <> ''),
    CONSTRAINT fk_tenants_created_by
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_tenants_status
        CHECK (status IN ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted')),
    CONSTRAINT ck_tenants_country_code
        CHECK (country_code IS NULL OR country_code ~ '^[A-Z]{2}$')
);

CREATE TABLE tenant_domains (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    domain_name             VARCHAR(253) NOT NULL,
    domain_normalized       VARCHAR(253) GENERATED ALWAYS AS (lower(btrim(domain_name))) STORED,
    is_primary              BOOLEAN NOT NULL DEFAULT false,
    verification_status     VARCHAR(20) NOT NULL DEFAULT 'pending',
    verification_token_hash BYTEA,
    verified_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_domains_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_domains_domain UNIQUE (domain_normalized),
    CONSTRAINT ck_tenant_domains_domain_not_empty CHECK (domain_normalized <> ''),
    CONSTRAINT ck_tenant_domains_status
        CHECK (verification_status IN ('pending', 'verified', 'failed', 'disabled')),
    CONSTRAINT ck_tenant_domains_verified_at
        CHECK ((verification_status = 'verified' AND verified_at IS NOT NULL)
            OR verification_status <> 'verified')
);

CREATE UNIQUE INDEX uq_tenant_domains_one_primary
    ON tenant_domains (tenant_id)
    WHERE is_primary;

CREATE INDEX idx_tenant_domains_tenant
    ON tenant_domains (tenant_id);

CREATE TABLE tenant_status_history (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    previous_status     VARCHAR(20),
    new_status          VARCHAR(20) NOT NULL,
    reason              TEXT,
    changed_by_user_id  UUID,
    changed_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_status_history_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_status_history_user
        FOREIGN KEY (changed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_tenant_status_history_new_status
        CHECK (new_status IN ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted')),
    CONSTRAINT ck_tenant_status_history_previous_status
        CHECK (previous_status IS NULL OR previous_status IN
            ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted'))
);

CREATE INDEX idx_tenant_status_history_tenant_changed
    ON tenant_status_history (tenant_id, changed_at DESC);

CREATE TABLE tenant_memberships (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    user_id             UUID NOT NULL,
    membership_status   VARCHAR(20) NOT NULL DEFAULT 'invited',
    joined_at           TIMESTAMPTZ,
    suspended_at        TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_memberships_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_memberships_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_memberships_tenant_user UNIQUE (tenant_id, user_id),
    CONSTRAINT uq_tenant_memberships_id_tenant_user UNIQUE (id, tenant_id, user_id),
    CONSTRAINT ck_tenant_memberships_status
        CHECK (membership_status IN ('invited', 'active', 'suspended', 'revoked'))
);

CREATE INDEX idx_tenant_memberships_user
    ON tenant_memberships (user_id);

CREATE INDEX idx_tenant_memberships_tenant_status
    ON tenant_memberships (tenant_id, membership_status);

CREATE TABLE tenant_invitations (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    invited_email           VARCHAR(320) NOT NULL,
    invited_email_normalized VARCHAR(320) GENERATED ALWAYS AS (lower(btrim(invited_email))) STORED,
    invitation_token_hash   BYTEA NOT NULL,
    invitation_status       VARCHAR(20) NOT NULL DEFAULT 'pending',
    invited_by_user_id      UUID NOT NULL,
    expires_at              TIMESTAMPTZ NOT NULL,
    accepted_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_invitations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_invitations_invited_by
        FOREIGN KEY (invited_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_invitations_token UNIQUE (invitation_token_hash),
    CONSTRAINT ck_tenant_invitations_email_not_empty CHECK (invited_email_normalized <> ''),
    CONSTRAINT ck_tenant_invitations_status
        CHECK (invitation_status IN ('pending', 'accepted', 'expired', 'revoked')),
    CONSTRAINT ck_tenant_invitations_expiration
        CHECK (expires_at > created_at),
    CONSTRAINT ck_tenant_invitations_accepted_at
        CHECK ((invitation_status = 'accepted' AND accepted_at IS NOT NULL)
            OR invitation_status <> 'accepted')
);

CREATE UNIQUE INDEX uq_tenant_invitations_pending_email
    ON tenant_invitations (tenant_id, invited_email_normalized)
    WHERE invitation_status = 'pending';

CREATE INDEX idx_tenant_invitations_tenant_status
    ON tenant_invitations (tenant_id, invitation_status);

-- ============================================================================
-- 03. CREDENCIALES Y MÉTODOS DE AUTENTICACIÓN
-- ============================================================================

CREATE TABLE user_email_addresses (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    email               VARCHAR(320) NOT NULL,
    email_normalized    VARCHAR(320) GENERATED ALWAYS AS (lower(btrim(email))) STORED,
    is_primary          BOOLEAN NOT NULL DEFAULT false,
    verified_at         TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_user_emails_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT uq_user_emails_normalized UNIQUE (email_normalized),
    CONSTRAINT ck_user_emails_not_empty CHECK (email_normalized <> '')
);

CREATE UNIQUE INDEX uq_user_emails_one_primary
    ON user_email_addresses (user_id)
    WHERE is_primary;

CREATE INDEX idx_user_emails_user
    ON user_email_addresses (user_id);

CREATE TABLE user_authenticators (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL,
    authenticator_type      VARCHAR(20) NOT NULL,
    password_hash           TEXT,
    credential_id           BYTEA,
    credential_public_key   BYTEA,
    sign_count              BIGINT NOT NULL DEFAULT 0,
    display_label           VARCHAR(120),
    last_used_at            TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_user_authenticators_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT ck_user_authenticators_type
        CHECK (authenticator_type IN ('password', 'passkey')),
    CONSTRAINT ck_user_authenticators_credential
        CHECK (
            (authenticator_type = 'password'
                AND password_hash IS NOT NULL
                AND credential_id IS NULL
                AND credential_public_key IS NULL)
            OR
            (authenticator_type = 'passkey'
                AND password_hash IS NULL
                AND credential_id IS NOT NULL
                AND credential_public_key IS NOT NULL)
        ),
    CONSTRAINT ck_user_authenticators_sign_count
        CHECK (sign_count >= 0)
);

CREATE UNIQUE INDEX uq_user_authenticators_password
    ON user_authenticators (user_id)
    WHERE authenticator_type = 'password';

CREATE UNIQUE INDEX uq_user_authenticators_credential_id
    ON user_authenticators (credential_id)
    WHERE credential_id IS NOT NULL;

CREATE INDEX idx_user_authenticators_user
    ON user_authenticators (user_id);

CREATE TABLE external_identities (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    provider_code       VARCHAR(60) NOT NULL,
    provider_subject    VARCHAR(255) NOT NULL,
    email_at_provider   VARCHAR(320),
    linked_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_login_at       TIMESTAMPTZ,

    CONSTRAINT fk_external_identities_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT uq_external_identities_provider_subject
        UNIQUE (provider_code, provider_subject)
);

CREATE INDEX idx_external_identities_user
    ON external_identities (user_id);

CREATE TABLE user_sessions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    session_token_hash  BYTEA NOT NULL,
    ip_address          INET,
    user_agent          TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at        TIMESTAMPTZ,
    expires_at          TIMESTAMPTZ NOT NULL,
    revoked_at          TIMESTAMPTZ,

    CONSTRAINT fk_user_sessions_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT uq_user_sessions_token_hash UNIQUE (session_token_hash),
    CONSTRAINT ck_user_sessions_expiration
        CHECK (expires_at > created_at)
);

CREATE INDEX idx_user_sessions_user_expiration
    ON user_sessions (user_id, expires_at);

CREATE TABLE user_mfa_methods (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id                 UUID NOT NULL,
    method_type             VARCHAR(20) NOT NULL,
    encrypted_secret        BYTEA,
    destination             VARCHAR(320),
    is_primary              BOOLEAN NOT NULL DEFAULT false,
    verified_at             TIMESTAMPTZ,
    disabled_at             TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_user_mfa_methods_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT ck_user_mfa_methods_type
        CHECK (method_type IN ('totp', 'sms', 'email')),
    CONSTRAINT ck_user_mfa_methods_material
        CHECK (
            (method_type = 'totp' AND encrypted_secret IS NOT NULL AND destination IS NULL)
            OR (method_type IN ('sms', 'email') AND encrypted_secret IS NULL AND destination IS NOT NULL)
        )
);

CREATE UNIQUE INDEX uq_user_mfa_methods_one_primary
    ON user_mfa_methods (user_id)
    WHERE is_primary AND disabled_at IS NULL;

CREATE INDEX idx_user_mfa_methods_user
    ON user_mfa_methods (user_id);

CREATE TABLE user_recovery_codes (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    code_hash           BYTEA NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    used_at             TIMESTAMPTZ,

    CONSTRAINT fk_user_recovery_codes_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT uq_user_recovery_codes_user_hash UNIQUE (user_id, code_hash)
);

CREATE INDEX idx_user_recovery_codes_unused
    ON user_recovery_codes (user_id)
    WHERE used_at IS NULL;

-- ============================================================================
-- 04. ROLES Y PERMISOS
-- ============================================================================

CREATE TABLE roles (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scope               VARCHAR(20) NOT NULL,
    role_code           VARCHAR(80) NOT NULL,
    name                VARCHAR(120) NOT NULL,
    description         TEXT,
    is_system           BOOLEAN NOT NULL DEFAULT false,
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_roles_scope_code UNIQUE (scope, role_code),
    CONSTRAINT uq_roles_id_scope UNIQUE (id, scope),
    CONSTRAINT ck_roles_scope CHECK (scope IN ('platform', 'tenant')),
    CONSTRAINT ck_roles_status CHECK (status IN ('active', 'inactive', 'retired'))
);

CREATE TABLE permissions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scope               VARCHAR(20) NOT NULL,
    permission_code     VARCHAR(120) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    resource            VARCHAR(100) NOT NULL,
    action              VARCHAR(60) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_permissions_scope_code UNIQUE (scope, permission_code),
    CONSTRAINT uq_permissions_id_scope UNIQUE (id, scope),
    CONSTRAINT ck_permissions_scope CHECK (scope IN ('platform', 'tenant'))
);

CREATE TABLE role_permissions (
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL,
    permission_id       UUID NOT NULL,
    permission_scope    VARCHAR(20) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_role_permissions PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_role_permissions_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_role_permissions_permission
        FOREIGN KEY (permission_id, permission_scope)
        REFERENCES permissions (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_role_permissions_same_scope
        CHECK (role_scope = permission_scope)
);

CREATE INDEX idx_role_permissions_permission
    ON role_permissions (permission_id, permission_scope);

CREATE TABLE platform_role_assignments (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL,
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL DEFAULT 'platform',
    assigned_by_user_id UUID,
    assigned_at         TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_platform_role_assignments_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_platform_role_assignments_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_platform_role_assignments_assigned_by
        FOREIGN KEY (assigned_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_platform_role_assignments_user_role UNIQUE (user_id, role_id),
    CONSTRAINT ck_platform_role_assignments_scope CHECK (role_scope = 'platform')
);

CREATE INDEX idx_platform_role_assignments_role
    ON platform_role_assignments (role_id, role_scope);

CREATE TABLE tenant_role_assignments (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    membership_id       UUID NOT NULL,
    role_id             UUID NOT NULL,
    role_scope          VARCHAR(20) NOT NULL DEFAULT 'tenant',
    assigned_by_user_id UUID,
    assigned_at         TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_role_assignments_membership
        FOREIGN KEY (membership_id)
        REFERENCES tenant_memberships (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_role_assignments_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_role_assignments_assigned_by
        FOREIGN KEY (assigned_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_role_assignments_membership_role UNIQUE (membership_id, role_id),
    CONSTRAINT ck_tenant_role_assignments_scope CHECK (role_scope = 'tenant')
);

CREATE INDEX idx_tenant_role_assignments_role
    ON tenant_role_assignments (role_id, role_scope);

-- ============================================================================
-- 05. CATÁLOGO DE MÓDULOS Y CAPACIDADES
-- ============================================================================

CREATE TABLE modules (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_code         VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    is_core             BOOLEAN NOT NULL DEFAULT false,
    status              VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_modules_code UNIQUE (module_code),
    CONSTRAINT ck_modules_status CHECK (status IN ('draft', 'active', 'deprecated', 'retired'))
);

CREATE TABLE module_versions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id           UUID NOT NULL,
    version             VARCHAR(40) NOT NULL,
    release_status      VARCHAR(20) NOT NULL DEFAULT 'draft',
    released_at         TIMESTAMPTZ,
    minimum_platform_version VARCHAR(40),
    release_notes       TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_module_versions_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_module_versions_module_version UNIQUE (module_id, version),
    CONSTRAINT uq_module_versions_id_module UNIQUE (id, module_id),
    CONSTRAINT ck_module_versions_status
        CHECK (release_status IN ('draft', 'released', 'deprecated', 'retired'))
);

CREATE INDEX idx_module_versions_module
    ON module_versions (module_id);

CREATE TABLE capabilities (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    capability_code     VARCHAR(120) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    value_type          VARCHAR(20) NOT NULL DEFAULT 'boolean',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_capabilities_code UNIQUE (capability_code),
    CONSTRAINT uq_capabilities_id_value_type UNIQUE (id, value_type),
    CONSTRAINT ck_capabilities_value_type
        CHECK (value_type IN ('boolean', 'integer', 'numeric', 'text'))
);

CREATE TABLE module_capabilities (
    module_id           UUID NOT NULL,
    capability_id      UUID NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_module_capabilities PRIMARY KEY (module_id, capability_id),
    CONSTRAINT fk_module_capabilities_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_module_capabilities_capability
        FOREIGN KEY (capability_id)
        REFERENCES capabilities (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE INDEX idx_module_capabilities_capability
    ON module_capabilities (capability_id);

CREATE TABLE module_dependencies (
    module_id               UUID NOT NULL,
    depends_on_module_id    UUID NOT NULL,
    minimum_version         VARCHAR(40),
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_module_dependencies PRIMARY KEY (module_id, depends_on_module_id),
    CONSTRAINT fk_module_dependencies_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_module_dependencies_dependency
        FOREIGN KEY (depends_on_module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_module_dependencies_not_self
        CHECK (module_id <> depends_on_module_id)
);

CREATE INDEX idx_module_dependencies_dependency
    ON module_dependencies (depends_on_module_id);

CREATE TABLE tenant_module_installations (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    module_id           UUID NOT NULL,
    module_version_id   UUID NOT NULL,
    installation_status VARCHAR(20) NOT NULL DEFAULT 'pending',
    installed_at        TIMESTAMPTZ,
    installed_by_user_id UUID,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_module_installations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_module_installations_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_module_installations_version
        FOREIGN KEY (module_version_id, module_id)
        REFERENCES module_versions (id, module_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_module_installations_user
        FOREIGN KEY (installed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_module_installations_tenant_module UNIQUE (tenant_id, module_id),
    CONSTRAINT uq_tenant_module_installations_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_tenant_module_installations_status
        CHECK (installation_status IN ('pending', 'installing', 'active', 'failed', 'updating', 'disabled', 'uninstalled'))
);

CREATE INDEX idx_tenant_module_installations_module
    ON tenant_module_installations (module_id);

CREATE INDEX idx_tenant_module_installations_version
    ON tenant_module_installations (module_version_id, module_id);

CREATE TABLE tenant_module_installation_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    installation_id     UUID NOT NULL,
    event_type          VARCHAR(40) NOT NULL,
    previous_status     VARCHAR(20),
    new_status          VARCHAR(20),
    message             TEXT,
    performed_by_user_id UUID,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_module_installation_events_installation
        FOREIGN KEY (installation_id)
        REFERENCES tenant_module_installations (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_module_installation_events_user
        FOREIGN KEY (performed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE INDEX idx_tenant_module_installation_events_installation
    ON tenant_module_installation_events (installation_id, occurred_at DESC);

-- ============================================================================
-- 06. PLANES, VERSIONES, PRECIOS Y SUSCRIPCIONES
-- ============================================================================

CREATE TABLE plans (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_code           VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    is_public            BOOLEAN NOT NULL DEFAULT true,
    plan_status         VARCHAR(20) NOT NULL DEFAULT 'draft',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_plans_code UNIQUE (plan_code),
    CONSTRAINT ck_plans_status CHECK (plan_status IN ('draft', 'active', 'archived'))
);

CREATE TABLE plan_versions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_id             UUID NOT NULL,
    version_number      INTEGER NOT NULL,
    version_status      VARCHAR(20) NOT NULL DEFAULT 'draft',
    effective_from      TIMESTAMPTZ,
    effective_until     TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    published_at        TIMESTAMPTZ,

    CONSTRAINT fk_plan_versions_plan
        FOREIGN KEY (plan_id)
        REFERENCES plans (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_plan_versions_plan_version UNIQUE (plan_id, version_number),
    CONSTRAINT uq_plan_versions_id_plan UNIQUE (id, plan_id),
    CONSTRAINT ck_plan_versions_number CHECK (version_number > 0),
    CONSTRAINT ck_plan_versions_status CHECK (version_status IN ('draft', 'published', 'retired')),
    CONSTRAINT ck_plan_versions_period
        CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from)
);

CREATE INDEX idx_plan_versions_plan
    ON plan_versions (plan_id, version_number DESC);

CREATE TABLE plan_prices (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_version_id         UUID NOT NULL,
    currency_code           CHAR(3) NOT NULL,
    billing_interval        VARCHAR(20) NOT NULL,
    billing_interval_count  SMALLINT NOT NULL DEFAULT 1,
    unit_price              NUMERIC(20, 6) NOT NULL,
    tax_inclusive           BOOLEAN NOT NULL DEFAULT false,
    valid_from              TIMESTAMPTZ NOT NULL,
    valid_until             TIMESTAMPTZ,
    is_active               BOOLEAN NOT NULL DEFAULT true,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_plan_prices_plan_version
        FOREIGN KEY (plan_version_id)
        REFERENCES plan_versions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_plan_prices_id_version UNIQUE (id, plan_version_id),
    CONSTRAINT ck_plan_prices_currency CHECK (currency_code ~ '^[A-Z]{3}$'),
    CONSTRAINT ck_plan_prices_interval CHECK (billing_interval IN ('day', 'week', 'month', 'year', 'one_time')),
    CONSTRAINT ck_plan_prices_interval_count CHECK (billing_interval_count > 0),
    CONSTRAINT ck_plan_prices_amount CHECK (unit_price >= 0),
    CONSTRAINT ck_plan_prices_period CHECK (valid_until IS NULL OR valid_until > valid_from)
);

ALTER TABLE plan_prices
    ADD CONSTRAINT ex_plan_prices_no_overlapping_periods
    EXCLUDE USING gist (
        plan_version_id WITH =,
        currency_code WITH =,
        billing_interval WITH =,
        billing_interval_count WITH =,
        tstzrange(valid_from, COALESCE(valid_until, 'infinity'::timestamptz), '[)') WITH &&
    ) WHERE (is_active);

CREATE INDEX idx_plan_prices_version
    ON plan_prices (plan_version_id);

CREATE TABLE plan_version_entitlements (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_version_id     UUID NOT NULL,
    capability_id       UUID NOT NULL,
    value_type          VARCHAR(20) NOT NULL,
    boolean_value       BOOLEAN,
    integer_value       BIGINT,
    numeric_value       NUMERIC(20, 6),
    text_value          TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_plan_entitlements_version
        FOREIGN KEY (plan_version_id)
        REFERENCES plan_versions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_plan_entitlements_capability_type
        FOREIGN KEY (capability_id, value_type)
        REFERENCES capabilities (id, value_type)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_plan_version_entitlements UNIQUE (plan_version_id, capability_id),
    CONSTRAINT ck_plan_entitlements_value_type
        CHECK (
            (value_type = 'boolean' AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'integer' AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'numeric' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL)
            OR (value_type = 'text' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
        )
);

CREATE INDEX idx_plan_version_entitlements_capability
    ON plan_version_entitlements (capability_id, value_type);

CREATE TABLE subscriptions (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_subscriptions_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_subscriptions_plan_version
        FOREIGN KEY (plan_version_id, plan_id)
        REFERENCES plan_versions (id, plan_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_subscriptions_plan_price
        FOREIGN KEY (plan_price_id, plan_version_id)
        REFERENCES plan_prices (id, plan_version_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_subscriptions_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_subscriptions_status
        CHECK (subscription_status IN ('trialing', 'active', 'past_due', 'paused', 'cancelled', 'expired')),
    CONSTRAINT ck_subscriptions_period
        CHECK (current_period_end IS NULL OR current_period_start IS NULL OR current_period_end > current_period_start),
    CONSTRAINT ck_subscriptions_trial
        CHECK (trial_ends_at IS NULL OR trial_ends_at >= started_at)
);

CREATE UNIQUE INDEX uq_subscriptions_one_current_per_tenant
    ON subscriptions (tenant_id)
    WHERE subscription_status IN ('trialing', 'active', 'past_due', 'paused');

CREATE INDEX idx_subscriptions_plan
    ON subscriptions (plan_id, plan_version_id);

CREATE TABLE subscription_items (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id     UUID NOT NULL,
    item_code           VARCHAR(100) NOT NULL,
    description         VARCHAR(250) NOT NULL,
    item_type           VARCHAR(30) NOT NULL,
    module_id           UUID,
    quantity            NUMERIC(18, 4) NOT NULL DEFAULT 1,
    unit_price          NUMERIC(20, 6) NOT NULL,
    currency_code       CHAR(3) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_subscription_items_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES subscriptions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_subscription_items_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_subscription_items_type
        CHECK (item_type IN ('module', 'seat', 'usage', 'service', 'discount', 'other')),
    CONSTRAINT ck_subscription_items_module
        CHECK ((item_type = 'module' AND module_id IS NOT NULL)
            OR (item_type <> 'module' AND module_id IS NULL)),
    CONSTRAINT ck_subscription_items_quantity CHECK (quantity > 0),
    CONSTRAINT ck_subscription_items_price CHECK (unit_price >= 0),
    CONSTRAINT ck_subscription_items_currency CHECK (currency_code ~ '^[A-Z]{3}$')
);

CREATE INDEX idx_subscription_items_subscription
    ON subscription_items (subscription_id);

CREATE INDEX idx_subscription_items_module
    ON subscription_items (module_id)
    WHERE module_id IS NOT NULL;

CREATE TABLE subscription_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id     UUID NOT NULL,
    event_type          VARCHAR(60) NOT NULL,
    description         TEXT,
    event_payload       JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_subscription_events_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES subscriptions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE INDEX idx_subscription_events_subscription_time
    ON subscription_events (subscription_id, occurred_at DESC);

CREATE TABLE tenant_entitlement_overrides (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_entitlement_overrides_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_entitlement_overrides_capability
        FOREIGN KEY (capability_id, value_type)
        REFERENCES capabilities (id, value_type)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_entitlement_overrides_user
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_tenant_entitlement_overrides_value
        CHECK (
            (value_type = 'boolean' AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'integer' AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'numeric' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL)
            OR (value_type = 'text' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
        ),
    CONSTRAINT ck_tenant_entitlement_overrides_period
        CHECK (valid_until IS NULL OR valid_until > valid_from)
);

CREATE INDEX idx_tenant_entitlement_overrides_capability
    ON tenant_entitlement_overrides (capability_id, value_type);

-- ============================================================================
-- 07. FACTURACIÓN DEL PROVEEDOR SaaS (NO facturación comercial del ERP)
-- ============================================================================

CREATE TABLE saas_billing_profiles (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_saas_billing_profiles_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_saas_billing_profiles_tenant UNIQUE (tenant_id),
    CONSTRAINT ck_saas_billing_profiles_country CHECK (country_code ~ '^[A-Z]{2}$')
);

CREATE TABLE saas_invoices (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at               TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_saas_invoices_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_saas_invoices_subscription
        FOREIGN KEY (subscription_id, tenant_id)
        REFERENCES subscriptions (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_saas_invoices_tenant_number UNIQUE (tenant_id, invoice_number),
    CONSTRAINT uq_saas_invoices_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_saas_invoices_status
        CHECK (invoice_status IN ('draft', 'issued', 'partially_paid', 'paid', 'void', 'overdue')),
    CONSTRAINT ck_saas_invoices_currency CHECK (currency_code ~ '^[A-Z]{3}$'),
    CONSTRAINT ck_saas_invoices_amounts
        CHECK (subtotal_amount >= 0 AND tax_amount >= 0 AND total_amount >= 0
            AND total_amount = subtotal_amount + tax_amount),
    CONSTRAINT ck_saas_invoices_dates CHECK (due_at IS NULL OR issued_at IS NULL OR due_at >= issued_at)
);

CREATE INDEX idx_saas_invoices_tenant_status
    ON saas_invoices (tenant_id, invoice_status, issued_at DESC);

CREATE INDEX idx_saas_invoices_subscription
    ON saas_invoices (subscription_id, tenant_id)
    WHERE subscription_id IS NOT NULL;

CREATE TABLE saas_invoice_lines (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_saas_invoice_lines_invoice
        FOREIGN KEY (invoice_id, tenant_id)
        REFERENCES saas_invoices (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_saas_invoice_lines_number UNIQUE (invoice_id, line_number),
    CONSTRAINT ck_saas_invoice_lines_line_number CHECK (line_number > 0),
    CONSTRAINT ck_saas_invoice_lines_values
        CHECK (quantity > 0 AND unit_price >= 0 AND tax_rate >= 0
            AND subtotal_amount >= 0 AND tax_amount >= 0
            AND total_amount = subtotal_amount + tax_amount)
);

CREATE INDEX idx_saas_invoice_lines_invoice
    ON saas_invoice_lines (invoice_id, tenant_id);

CREATE TABLE payment_methods (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_payment_methods_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_payment_methods_provider_token UNIQUE (provider_code, provider_method_token),
    CONSTRAINT uq_payment_methods_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_payment_methods_type CHECK (method_type IN ('card', 'bank_account', 'wallet', 'other')),
    CONSTRAINT ck_payment_methods_status CHECK (method_status IN ('active', 'disabled', 'expired')),
    CONSTRAINT ck_payment_methods_last_four CHECK (card_last_four IS NULL OR card_last_four ~ '^[0-9]{4}$'),
    CONSTRAINT ck_payment_methods_expiry
        CHECK ((expiry_month IS NULL AND expiry_year IS NULL)
            OR (expiry_month IS NOT NULL AND expiry_year IS NOT NULL
                AND expiry_month BETWEEN 1 AND 12 AND expiry_year BETWEEN 2000 AND 2200))
);

CREATE UNIQUE INDEX uq_payment_methods_one_default
    ON payment_methods (tenant_id)
    WHERE is_default AND method_status = 'active';

CREATE INDEX idx_payment_methods_tenant
    ON payment_methods (tenant_id);

CREATE TABLE saas_payments (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_saas_payments_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_saas_payments_method
        FOREIGN KEY (payment_method_id, tenant_id)
        REFERENCES payment_methods (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_saas_payments_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_saas_payments_status
        CHECK (payment_status IN ('pending', 'authorized', 'captured', 'failed', 'partially_refunded', 'refunded', 'cancelled')),
    CONSTRAINT ck_saas_payments_amount CHECK (amount > 0),
    CONSTRAINT ck_saas_payments_currency CHECK (currency_code ~ '^[A-Z]{3}$')
);

CREATE UNIQUE INDEX uq_saas_payments_provider_id
    ON saas_payments (provider_code, provider_payment_id)
    WHERE provider_payment_id IS NOT NULL;

CREATE UNIQUE INDEX uq_saas_payments_idempotency
    ON saas_payments (tenant_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;

CREATE INDEX idx_saas_payments_tenant_status
    ON saas_payments (tenant_id, payment_status, created_at DESC);

CREATE TABLE saas_payment_allocations (
    tenant_id       UUID NOT NULL,
    payment_id      UUID NOT NULL,
    invoice_id      UUID NOT NULL,
    allocated_amount NUMERIC(20, 6) NOT NULL,
    allocated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_saas_payment_allocations PRIMARY KEY (tenant_id, payment_id, invoice_id),
    CONSTRAINT fk_saas_payment_allocations_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_saas_payment_allocations_invoice
        FOREIGN KEY (invoice_id, tenant_id)
        REFERENCES saas_invoices (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_saas_payment_allocations_amount CHECK (allocated_amount > 0)
);

CREATE INDEX idx_saas_payment_allocations_invoice
    ON saas_payment_allocations (tenant_id, invoice_id);

CREATE TABLE payment_attempts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    payment_id          UUID NOT NULL,
    attempt_number      SMALLINT NOT NULL,
    attempt_status      VARCHAR(20) NOT NULL DEFAULT 'created',
    provider_reference  VARCHAR(255),
    request_reference   VARCHAR(255),
    response_code       VARCHAR(80),
    error_message       TEXT,
    started_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at         TIMESTAMPTZ,

    CONSTRAINT fk_payment_attempts_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_payment_attempts_number UNIQUE (payment_id, attempt_number),
    CONSTRAINT uq_payment_attempts_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_payment_attempts_number CHECK (attempt_number > 0),
    CONSTRAINT ck_payment_attempts_status
        CHECK (attempt_status IN ('created', 'processing', 'succeeded', 'failed', 'cancelled')),
    CONSTRAINT ck_payment_attempts_dates CHECK (finished_at IS NULL OR finished_at >= started_at)
);

CREATE INDEX idx_payment_attempts_payment
    ON payment_attempts (tenant_id, payment_id);

CREATE TABLE payment_provider_events (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_attempt_id      UUID NOT NULL,
    provider_code           VARCHAR(60) NOT NULL,
    provider_event_id       VARCHAR(255) NOT NULL,
    event_type              VARCHAR(100) NOT NULL,
    event_payload           JSONB NOT NULL,
    received_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    processed_at            TIMESTAMPTZ,

    CONSTRAINT fk_payment_provider_events_attempt
        FOREIGN KEY (payment_attempt_id)
        REFERENCES payment_attempts (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_payment_provider_events_provider_event
        UNIQUE (provider_code, provider_event_id)
);

CREATE INDEX idx_payment_provider_events_attempt
    ON payment_provider_events (payment_attempt_id, received_at DESC);

CREATE TABLE payment_refunds (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    payment_id          UUID NOT NULL,
    provider_refund_id  VARCHAR(255),
    refund_status       VARCHAR(20) NOT NULL DEFAULT 'pending',
    amount              NUMERIC(20, 6) NOT NULL,
    reason              TEXT,
    requested_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at        TIMESTAMPTZ,

    CONSTRAINT fk_payment_refunds_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_payment_refunds_status
        CHECK (refund_status IN ('pending', 'succeeded', 'failed', 'cancelled')),
    CONSTRAINT ck_payment_refunds_amount CHECK (amount > 0),
    CONSTRAINT ck_payment_refunds_dates CHECK (completed_at IS NULL OR completed_at >= requested_at)
);

CREATE UNIQUE INDEX uq_payment_refunds_provider_id
    ON payment_refunds (provider_refund_id)
    WHERE provider_refund_id IS NOT NULL;

CREATE INDEX idx_payment_refunds_payment
    ON payment_refunds (tenant_id, payment_id);

-- ============================================================================
-- 08. REGISTRO Y ASIGNACIÓN DE ALMACENAMIENTO
-- ============================================================================

CREATE TABLE data_stores (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_data_stores_code UNIQUE (store_code),
    CONSTRAINT ck_data_stores_kind CHECK (store_kind IN ('shared', 'dedicated')),
    CONSTRAINT ck_data_stores_engine CHECK (database_engine IN ('postgresql')),
    CONSTRAINT ck_data_stores_environment CHECK (environment IN ('development', 'staging', 'production')),
    CONSTRAINT ck_data_stores_port CHECK (port_number IS NULL OR port_number BETWEEN 1 AND 65535),
    CONSTRAINT ck_data_stores_status CHECK (store_status IN ('provisioning', 'ready', 'maintenance', 'failed', 'retired'))
);

CREATE TABLE tenant_database_assignments (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    data_store_id           UUID NOT NULL,
    assignment_purpose      VARCHAR(30) NOT NULL,
    module_id               UUID,
    schema_name             VARCHAR(120) NOT NULL DEFAULT 'public',
    assignment_status       VARCHAR(20) NOT NULL DEFAULT 'active',
    assigned_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    ended_at                TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_database_assignments_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_database_assignments_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_database_assignments_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_tenant_database_assignments_purpose
        CHECK (assignment_purpose IN ('core', 'extension', 'analytics', 'documents')),
    CONSTRAINT ck_tenant_database_assignments_module
        CHECK ((assignment_purpose = 'extension' AND module_id IS NOT NULL)
            OR (assignment_purpose <> 'extension' AND module_id IS NULL)),
    CONSTRAINT ck_tenant_database_assignments_status
        CHECK (assignment_status IN ('active', 'inactive', 'migration', 'failed')),
    CONSTRAINT ck_tenant_database_assignments_dates
        CHECK (ended_at IS NULL OR ended_at > assigned_at)
);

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

CREATE TABLE database_provisioning_jobs (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    finished_at             TIMESTAMPTZ,

    CONSTRAINT fk_database_provisioning_jobs_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_database_provisioning_jobs_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_database_provisioning_jobs_user
        FOREIGN KEY (requested_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_database_provisioning_jobs_type
        CHECK (job_type IN ('provision', 'deprovision', 'restore', 'clone', 'configure')),
    CONSTRAINT ck_database_provisioning_jobs_status
        CHECK (job_status IN ('queued', 'running', 'succeeded', 'failed', 'cancelled')),
    CONSTRAINT ck_database_provisioning_jobs_dates
        CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
);

CREATE INDEX idx_database_provisioning_jobs_tenant_status
    ON database_provisioning_jobs (tenant_id, job_status, created_at DESC);

CREATE INDEX idx_database_provisioning_jobs_store
    ON database_provisioning_jobs (data_store_id)
    WHERE data_store_id IS NOT NULL;

CREATE TABLE database_migration_runs (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_database_migration_runs_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_database_migration_runs_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_database_migration_runs_store_migration
        UNIQUE (data_store_id, migration_name, checksum),
    CONSTRAINT ck_database_migration_runs_status
        CHECK (migration_status IN ('pending', 'running', 'succeeded', 'failed', 'rolled_back')),
    CONSTRAINT ck_database_migration_runs_dates
        CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at)
);

CREATE INDEX idx_database_migration_runs_store
    ON database_migration_runs (data_store_id, created_at DESC);

-- ============================================================================
-- 09. MEDICIÓN DE USO Y LÍMITES
-- ============================================================================

CREATE TABLE usage_metric_definitions (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    metric_code         VARCHAR(100) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    description         TEXT,
    unit_code           VARCHAR(40) NOT NULL,
    aggregation_type    VARCHAR(20) NOT NULL DEFAULT 'sum',
    is_billable         BOOLEAN NOT NULL DEFAULT false,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_usage_metric_definitions_code UNIQUE (metric_code),
    CONSTRAINT ck_usage_metric_definitions_aggregation
        CHECK (aggregation_type IN ('sum', 'count', 'max', 'min', 'last'))
);

CREATE TABLE usage_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    quantity            NUMERIC(20, 6) NOT NULL,
    occurred_at         TIMESTAMPTZ NOT NULL,
    source_code         VARCHAR(80) NOT NULL,
    idempotency_key     VARCHAR(160),
    event_attributes    JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_usage_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_usage_events_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_usage_events_quantity CHECK (quantity >= 0)
);

CREATE UNIQUE INDEX uq_usage_events_idempotency
    ON usage_events (tenant_id, metric_id, idempotency_key)
    WHERE idempotency_key IS NOT NULL;

CREATE INDEX idx_usage_events_tenant_metric_time
    ON usage_events (tenant_id, metric_id, occurred_at DESC);

CREATE TABLE usage_period_aggregates (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    period_start        TIMESTAMPTZ NOT NULL,
    period_end          TIMESTAMPTZ NOT NULL,
    aggregate_value     NUMERIC(24, 6) NOT NULL,
    event_count         BIGINT NOT NULL DEFAULT 0,
    calculated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_usage_period_aggregates_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_usage_period_aggregates_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_usage_period_aggregates_grain
        UNIQUE (tenant_id, metric_id, period_start, period_end),
    CONSTRAINT ck_usage_period_aggregates_period CHECK (period_end > period_start),
    CONSTRAINT ck_usage_period_aggregates_count CHECK (event_count >= 0)
);

CREATE INDEX idx_usage_period_aggregates_tenant_period
    ON usage_period_aggregates (tenant_id, period_start, period_end);

CREATE TABLE usage_alerts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    metric_id           UUID NOT NULL,
    alert_code          VARCHAR(100) NOT NULL,
    comparison_operator VARCHAR(10) NOT NULL,
    threshold_value     NUMERIC(24, 6) NOT NULL,
    alert_status        VARCHAR(20) NOT NULL DEFAULT 'active',
    last_triggered_at   TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_usage_alerts_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_usage_alerts_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_usage_alerts_tenant_code UNIQUE (tenant_id, alert_code),
    CONSTRAINT ck_usage_alerts_operator CHECK (comparison_operator IN ('>', '>=', '<', '<=', '=')),
    CONSTRAINT ck_usage_alerts_status CHECK (alert_status IN ('active', 'paused', 'deleted'))
);

CREATE INDEX idx_usage_alerts_tenant_metric
    ON usage_alerts (tenant_id, metric_id);

-- ============================================================================
-- 10. AUDITORÍA, SEGURIDAD Y API KEYS
-- ============================================================================

CREATE TABLE audit_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID,
    actor_user_id       UUID,
    event_code          VARCHAR(120) NOT NULL,
    aggregate_type      VARCHAR(120) NOT NULL,
    aggregate_id        VARCHAR(160),
    correlation_id      UUID,
    source_ip           INET,
    event_payload       JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_audit_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_audit_events_actor
        FOREIGN KEY (actor_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE INDEX idx_audit_events_tenant_time
    ON audit_events (tenant_id, occurred_at DESC);

CREATE INDEX idx_audit_events_actor_time
    ON audit_events (actor_user_id, occurred_at DESC)
    WHERE actor_user_id IS NOT NULL;

CREATE INDEX idx_audit_events_aggregate
    ON audit_events (aggregate_type, aggregate_id, occurred_at DESC);

CREATE TABLE security_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID,
    user_id             UUID,
    event_code          VARCHAR(120) NOT NULL,
    severity            VARCHAR(20) NOT NULL,
    source_ip           INET,
    user_agent          TEXT,
    details             JSONB NOT NULL DEFAULT '{}'::jsonb,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at         TIMESTAMPTZ,

    CONSTRAINT fk_security_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_security_events_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_security_events_severity CHECK (severity IN ('info', 'low', 'medium', 'high', 'critical')),
    CONSTRAINT ck_security_events_resolved CHECK (resolved_at IS NULL OR resolved_at >= occurred_at)
);

CREATE INDEX idx_security_events_tenant_time
    ON security_events (tenant_id, occurred_at DESC);

CREATE INDEX idx_security_events_user_time
    ON security_events (user_id, occurred_at DESC)
    WHERE user_id IS NOT NULL;

CREATE TABLE api_keys (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    revoked_at          TIMESTAMPTZ,

    CONSTRAINT fk_api_keys_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_api_keys_created_by
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_api_keys_key_hash UNIQUE (key_hash),
    CONSTRAINT uq_api_keys_id_scope UNIQUE (id, key_scope),
    CONSTRAINT ck_api_keys_scope
        CHECK ((key_scope = 'platform' AND tenant_id IS NULL)
            OR (key_scope = 'tenant' AND tenant_id IS NOT NULL)),
    CONSTRAINT ck_api_keys_status CHECK (key_status IN ('active', 'expired', 'revoked')),
    CONSTRAINT ck_api_keys_revoked
        CHECK ((key_status = 'revoked' AND revoked_at IS NOT NULL)
            OR (key_status <> 'revoked' AND revoked_at IS NULL))
);

CREATE INDEX idx_api_keys_tenant_status
    ON api_keys (tenant_id, key_status)
    WHERE tenant_id IS NOT NULL;

CREATE TABLE api_key_permissions (
    api_key_id          UUID NOT NULL,
    key_scope           VARCHAR(20) NOT NULL,
    permission_id       UUID NOT NULL,
    permission_scope    VARCHAR(20) NOT NULL,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT pk_api_key_permissions PRIMARY KEY (api_key_id, permission_id),
    CONSTRAINT fk_api_key_permissions_key
        FOREIGN KEY (api_key_id, key_scope)
        REFERENCES api_keys (id, key_scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_api_key_permissions_permission
        FOREIGN KEY (permission_id, permission_scope)
        REFERENCES permissions (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_api_key_permissions_same_scope CHECK (key_scope = permission_scope)
);

CREATE INDEX idx_api_key_permissions_permission
    ON api_key_permissions (permission_id, permission_scope);

CREATE TABLE platform_settings (
    setting_key         VARCHAR(160) PRIMARY KEY,
    setting_value       JSONB NOT NULL,
    description         TEXT,
    is_sensitive        BOOLEAN NOT NULL DEFAULT false,
    updated_by_user_id  UUID,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_platform_settings_updated_by
        FOREIGN KEY (updated_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT
);

CREATE TABLE tenant_platform_settings (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    setting_key         VARCHAR(160) NOT NULL,
    setting_value       JSONB NOT NULL,
    updated_by_user_id  UUID,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_platform_settings_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_platform_settings_user
        FOREIGN KEY (updated_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_platform_settings_key UNIQUE (tenant_id, setting_key)
);

-- ============================================================================
-- 11. NOTIFICACIONES
-- ============================================================================

CREATE TABLE notification_templates (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    template_code       VARCHAR(120) NOT NULL,
    channel             VARCHAR(20) NOT NULL,
    locale              VARCHAR(20) NOT NULL DEFAULT 'es-CO',
    subject_template    TEXT,
    body_template       TEXT NOT NULL,
    template_status     VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_notification_templates_code_channel_locale
        UNIQUE (template_code, channel, locale),
    CONSTRAINT ck_notification_templates_channel CHECK (channel IN ('email', 'sms', 'push', 'in_app', 'webhook')),
    CONSTRAINT ck_notification_templates_status CHECK (template_status IN ('active', 'inactive', 'retired'))
);

CREATE TABLE notifications (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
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
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_notifications_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_notifications_tenant_membership
        FOREIGN KEY (tenant_id, user_id)
        REFERENCES tenant_memberships (tenant_id, user_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_notifications_template
        FOREIGN KEY (template_id)
        REFERENCES notification_templates (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT ck_notifications_channel CHECK (channel IN ('email', 'sms', 'push', 'in_app', 'webhook')),
    CONSTRAINT ck_notifications_status
        CHECK (notification_status IN ('queued', 'sending', 'sent', 'failed', 'read', 'cancelled'))
);

CREATE INDEX idx_notifications_user_status
    ON notifications (user_id, notification_status, created_at DESC);

CREATE INDEX idx_notifications_tenant_status
    ON notifications (tenant_id, notification_status, created_at DESC)
    WHERE tenant_id IS NOT NULL;

CREATE INDEX idx_notifications_template
    ON notifications (template_id)
    WHERE template_id IS NOT NULL;

CREATE TABLE notification_deliveries (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    notification_id         UUID NOT NULL,
    attempt_number          SMALLINT NOT NULL,
    delivery_status         VARCHAR(20) NOT NULL DEFAULT 'queued',
    provider_code           VARCHAR(60),
    provider_message_id     VARCHAR(255),
    response_code           VARCHAR(80),
    error_message           TEXT,
    attempted_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at            TIMESTAMPTZ,

    CONSTRAINT fk_notification_deliveries_notification
        FOREIGN KEY (notification_id)
        REFERENCES notifications (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_notification_deliveries_attempt UNIQUE (notification_id, attempt_number),
    CONSTRAINT ck_notification_deliveries_attempt CHECK (attempt_number > 0),
    CONSTRAINT ck_notification_deliveries_status
        CHECK (delivery_status IN ('queued', 'sending', 'delivered', 'failed', 'cancelled')),
    CONSTRAINT ck_notification_deliveries_dates
        CHECK (completed_at IS NULL OR completed_at >= attempted_at)
);

CREATE INDEX idx_notification_deliveries_notification
    ON notification_deliveries (notification_id, attempted_at DESC);

-- ============================================================================
-- 12. INTEGRACIONES Y WEBHOOKS
-- ============================================================================

CREATE TABLE integration_providers (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_code       VARCHAR(80) NOT NULL,
    name                VARCHAR(160) NOT NULL,
    integration_type    VARCHAR(40) NOT NULL,
    provider_status     VARCHAR(20) NOT NULL DEFAULT 'active',
    documentation_url   TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT uq_integration_providers_code UNIQUE (provider_code),
    CONSTRAINT ck_integration_providers_status CHECK (provider_status IN ('active', 'inactive', 'deprecated'))
);

CREATE TABLE tenant_integrations (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    provider_id             UUID NOT NULL,
    integration_status      VARCHAR(20) NOT NULL DEFAULT 'pending',
    external_account_ref    VARCHAR(255),
    connection_secret_ref   VARCHAR(500),
    configuration           JSONB NOT NULL DEFAULT '{}'::jsonb,
    connected_at            TIMESTAMPTZ,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_tenant_integrations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_tenant_integrations_provider
        FOREIGN KEY (provider_id)
        REFERENCES integration_providers (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_tenant_integrations_tenant_provider UNIQUE (tenant_id, provider_id),
    CONSTRAINT uq_tenant_integrations_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT ck_tenant_integrations_status
        CHECK (integration_status IN ('pending', 'connected', 'disabled', 'error', 'revoked'))
);

CREATE INDEX idx_tenant_integrations_provider
    ON tenant_integrations (provider_id);

CREATE TABLE webhook_endpoints (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id               UUID NOT NULL,
    event_code              VARCHAR(120) NOT NULL,
    endpoint_url            TEXT NOT NULL,
    signing_secret_ref      VARCHAR(500) NOT NULL,
    endpoint_status         VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_webhook_endpoints_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_webhook_endpoints_id_tenant UNIQUE (id, tenant_id),
    CONSTRAINT uq_webhook_endpoints_event_url UNIQUE (tenant_id, event_code, endpoint_url),
    CONSTRAINT ck_webhook_endpoints_status CHECK (endpoint_status IN ('active', 'disabled', 'failed'))
);

CREATE INDEX idx_webhook_endpoints_tenant_status
    ON webhook_endpoints (tenant_id, endpoint_status);

CREATE TABLE webhook_events (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    event_code          VARCHAR(120) NOT NULL,
    event_payload       JSONB NOT NULL,
    occurred_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_webhook_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_webhook_events_id_tenant UNIQUE (id, tenant_id)
);

CREATE INDEX idx_webhook_events_tenant_time
    ON webhook_events (tenant_id, occurred_at DESC);

CREATE TABLE webhook_delivery_attempts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id           UUID NOT NULL,
    endpoint_id         UUID NOT NULL,
    event_id            UUID NOT NULL,
    attempt_number      SMALLINT NOT NULL,
    delivery_status     VARCHAR(20) NOT NULL DEFAULT 'queued',
    http_status_code    SMALLINT,
    response_excerpt    TEXT,
    error_message       TEXT,
    attempted_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at        TIMESTAMPTZ,

    CONSTRAINT fk_webhook_delivery_attempts_endpoint
        FOREIGN KEY (endpoint_id, tenant_id)
        REFERENCES webhook_endpoints (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_webhook_delivery_attempts_event
        FOREIGN KEY (event_id, tenant_id)
        REFERENCES webhook_events (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT uq_webhook_delivery_attempts_number UNIQUE (endpoint_id, event_id, attempt_number),
    CONSTRAINT ck_webhook_delivery_attempts_number CHECK (attempt_number > 0),
    CONSTRAINT ck_webhook_delivery_attempts_status
        CHECK (delivery_status IN ('queued', 'sending', 'delivered', 'failed', 'cancelled')),
    CONSTRAINT ck_webhook_delivery_attempts_http_status
        CHECK (http_status_code IS NULL OR http_status_code BETWEEN 100 AND 599),
    CONSTRAINT ck_webhook_delivery_attempts_dates
        CHECK (completed_at IS NULL OR completed_at >= attempted_at)
);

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

-- ============================================================================
-- 13.1. RESTRICCIÓN TEMPORAL DE EXCEPCIONES DE CAPACIDADES
-- Un tenant puede tener varias excepciones históricas para una capacidad,
-- pero sus períodos de vigencia no pueden solaparse.
-- ============================================================================

ALTER TABLE public.tenant_entitlement_overrides
    ADD CONSTRAINT ex_tenant_entitlement_overrides_period
    EXCLUDE USING gist (
        tenant_id WITH =,
        capability_id WITH =,
        tstzrange(
            valid_from,
            COALESCE(valid_until, 'infinity'::timestamptz),
            '[)'
        ) WITH &&
    );

-- ============================================================================
-- 13.2. EXCLUSIVIDAD Y ESTADO DE LOS ALMACENES
-- Un almacén dedicado puede servir a un solo tenant. Un almacén compartido
-- puede servir a varios. Toda nueva asignación activa requiere store_status
-- = 'ready'. Las asignaciones existentes pueden permanecer durante maintenance.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.enforce_data_store_assignment_rules()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_store_kind       VARCHAR(20);
    v_store_status     VARCHAR(20);
    v_other_tenant_id  UUID;
BEGIN
    IF NEW.assignment_status <> 'active' THEN
        RETURN NEW;
    END IF;

    SELECT ds.store_kind, ds.store_status
      INTO v_store_kind, v_store_status
      FROM public.data_stores AS ds
     WHERE ds.id = NEW.data_store_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El almacén % no existe', NEW.data_store_id
            USING ERRCODE = '23503';
    END IF;

    IF v_store_status <> 'ready' THEN
        RAISE EXCEPTION
            'No se puede activar una asignación sobre el almacén %: estado %',
            NEW.data_store_id, v_store_status
            USING ERRCODE = '23514';
    END IF;

    IF v_store_kind = 'dedicated' THEN
        SELECT a.tenant_id
          INTO v_other_tenant_id
          FROM public.tenant_database_assignments AS a
         WHERE a.data_store_id = NEW.data_store_id
           AND a.assignment_status = 'active'
           AND a.tenant_id <> NEW.tenant_id
           AND a.id IS DISTINCT FROM NEW.id
         LIMIT 1;

        IF FOUND THEN
            RAISE EXCEPTION
                'El almacén dedicado % ya está asignado al tenant %',
                NEW.data_store_id, v_other_tenant_id
                USING ERRCODE = '23505';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_data_store_assignment_rules
BEFORE INSERT OR UPDATE OF data_store_id, tenant_id, assignment_status
ON public.tenant_database_assignments
FOR EACH ROW
EXECUTE FUNCTION public.enforce_data_store_assignment_rules();

CREATE OR REPLACE FUNCTION public.prevent_invalid_dedicated_store_conversion()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_tenant_count BIGINT;
BEGIN
    IF NEW.store_kind = 'dedicated' AND OLD.store_kind <> 'dedicated' THEN
        SELECT COUNT(DISTINCT a.tenant_id)
          INTO v_tenant_count
          FROM public.tenant_database_assignments AS a
         WHERE a.data_store_id = NEW.id
           AND a.assignment_status = 'active';

        IF v_tenant_count > 1 THEN
            RAISE EXCEPTION
                'No se puede convertir el almacén % a dedicated: sirve a % tenants',
                NEW.id, v_tenant_count
                USING ERRCODE = '23514';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_prevent_invalid_dedicated_store_conversion
BEFORE UPDATE OF store_kind
ON public.data_stores
FOR EACH ROW
EXECUTE FUNCTION public.prevent_invalid_dedicated_store_conversion();

-- ============================================================================
-- 13.3. INTEGRIDAD FINANCIERA DE PAGOS Y FACTURAS
-- Las sumas entre filas se validan con constraint triggers diferidos. Esto
-- permite guardar cabecera y partidas dentro de una misma transacción.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.assert_saas_payment_allocation_integrity(
    p_tenant_id UUID,
    p_payment_id UUID,
    p_invoice_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_payment_amount       NUMERIC(20, 6);
    v_payment_currency     CHAR(3);
    v_invoice_amount       NUMERIC(20, 6);
    v_invoice_currency     CHAR(3);
    v_payment_allocated    NUMERIC(20, 6);
    v_invoice_allocated    NUMERIC(20, 6);
BEGIN
    SELECT p.amount, p.currency_code
      INTO v_payment_amount, v_payment_currency
      FROM public.saas_payments AS p
     WHERE p.id = p_payment_id
       AND p.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pago % no encontrado para tenant %',
            p_payment_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT i.total_amount, i.currency_code
      INTO v_invoice_amount, v_invoice_currency
      FROM public.saas_invoices AS i
     WHERE i.id = p_invoice_id
       AND i.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Factura % no encontrada para tenant %',
            p_invoice_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    IF v_payment_currency <> v_invoice_currency THEN
        RAISE EXCEPTION
            'Moneda incompatible: pago % / factura %',
            v_payment_currency, v_invoice_currency
            USING ERRCODE = '23514';
    END IF;

    SELECT COALESCE(SUM(a.allocated_amount), 0)
      INTO v_payment_allocated
      FROM public.saas_payment_allocations AS a
     WHERE a.tenant_id = p_tenant_id
       AND a.payment_id = p_payment_id;

    SELECT COALESCE(SUM(a.allocated_amount), 0)
      INTO v_invoice_allocated
      FROM public.saas_payment_allocations AS a
     WHERE a.tenant_id = p_tenant_id
       AND a.invoice_id = p_invoice_id;

    IF v_payment_allocated > v_payment_amount THEN
        RAISE EXCEPTION
            'El pago % tiene asignado % y su importe es %',
            p_payment_id, v_payment_allocated, v_payment_amount
            USING ERRCODE = '23514';
    END IF;

    IF v_invoice_allocated > v_invoice_amount THEN
        RAISE EXCEPTION
            'La factura % tiene asignado % y su total es %',
            p_invoice_id, v_invoice_allocated, v_invoice_amount
            USING ERRCODE = '23514';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_saas_payment_allocation_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            NEW.tenant_id, NEW.payment_id, NEW.invoice_id
        );
    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            OLD.tenant_id, OLD.payment_id, OLD.invoice_id
        );
        PERFORM public.assert_saas_payment_allocation_integrity(
            NEW.tenant_id, NEW.payment_id, NEW.invoice_id
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM public.assert_saas_payment_allocation_integrity(
            OLD.tenant_id, OLD.payment_id, OLD.invoice_id
        );
    END IF;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_allocation_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.saas_payment_allocations
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_payment_allocation_rows();

CREATE OR REPLACE FUNCTION public.assert_saas_payment_refund_integrity(
    p_tenant_id UUID,
    p_payment_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_payment_amount   NUMERIC(20, 6);
    v_payment_status   VARCHAR(20);
    v_refunded_amount  NUMERIC(20, 6);
BEGIN
    SELECT p.amount, p.payment_status
      INTO v_payment_amount, v_payment_status
      FROM public.saas_payments AS p
     WHERE p.id = p_payment_id
       AND p.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pago % no encontrado para tenant %',
            p_payment_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT COALESCE(SUM(r.amount), 0)
      INTO v_refunded_amount
      FROM public.payment_refunds AS r
     WHERE r.payment_id = p_payment_id
       AND r.tenant_id = p_tenant_id
       AND r.refund_status = 'succeeded';

    IF v_refunded_amount > v_payment_amount THEN
        RAISE EXCEPTION
            'Los reembolsos del pago % suman % y superan el importe %',
            p_payment_id, v_refunded_amount, v_payment_amount
            USING ERRCODE = '23514';
    END IF;

    IF v_refunded_amount > 0
       AND v_payment_status NOT IN ('captured', 'partially_refunded', 'refunded') THEN
        RAISE EXCEPTION
            'El pago % no admite reembolsos en estado %',
            p_payment_id, v_payment_status
            USING ERRCODE = '23514';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_saas_payment_refund_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.payment_id
        );
    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            OLD.tenant_id, OLD.payment_id
        );
        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.payment_id
        );
    ELSIF TG_OP = 'DELETE' THEN
        PERFORM public.assert_saas_payment_refund_integrity(
            OLD.tenant_id, OLD.payment_id
        );
    END IF;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_refund_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.payment_refunds
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_payment_refund_rows();

-- ============================================================================
-- 13.4. CONSISTENCIA ENTRE CABECERA Y LÍNEAS DE FACTURA
-- Los importes de cabecera deben coincidir con la suma de las líneas.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.assert_saas_invoice_line_totals(
    p_tenant_id UUID,
    p_invoice_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_header_subtotal  NUMERIC(20, 6);
    v_header_tax       NUMERIC(20, 6);
    v_header_total     NUMERIC(20, 6);
    v_lines_subtotal   NUMERIC(20, 6);
    v_lines_tax        NUMERIC(20, 6);
    v_lines_total      NUMERIC(20, 6);
BEGIN
    SELECT i.subtotal_amount, i.tax_amount, i.total_amount
      INTO v_header_subtotal, v_header_tax, v_header_total
      FROM public.saas_invoices AS i
     WHERE i.id = p_invoice_id
       AND i.tenant_id = p_tenant_id
     FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Factura % no encontrada para tenant %',
            p_invoice_id, p_tenant_id
            USING ERRCODE = '23503';
    END IF;

    SELECT COALESCE(SUM(l.subtotal_amount), 0),
           COALESCE(SUM(l.tax_amount), 0),
           COALESCE(SUM(l.total_amount), 0)
      INTO v_lines_subtotal, v_lines_tax, v_lines_total
      FROM public.saas_invoice_lines AS l
     WHERE l.invoice_id = p_invoice_id
       AND l.tenant_id = p_tenant_id;

    IF v_header_subtotal <> v_lines_subtotal
       OR v_header_tax <> v_lines_tax
       OR v_header_total <> v_lines_total THEN
        RAISE EXCEPTION
            'Los totales de la factura % no coinciden con sus líneas. Cabecera: (%, %, %); líneas: (%, %, %)',
            p_invoice_id,
            v_header_subtotal, v_header_tax, v_header_total,
            v_lines_subtotal, v_lines_tax, v_lines_total
            USING ERRCODE = '23514';
    END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_saas_invoice_line_rows()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        PERFORM public.assert_saas_invoice_line_totals(
            OLD.tenant_id, OLD.invoice_id
        );
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        PERFORM public.assert_saas_invoice_line_totals(
            NEW.tenant_id, NEW.invoice_id
        );
    END IF;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_validate_saas_invoice_line_rows
AFTER INSERT OR UPDATE OR DELETE
ON public.saas_invoice_lines
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_invoice_line_rows();

-- ============================================================================
-- 13.5. VALIDACIÓN DE CAMBIOS EN CABECERAS FINANCIERAS
-- Las modificaciones posteriores en pagos/facturas vuelven a comprobar las
-- asignaciones, reembolsos y sumas de líneas relacionadas.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.validate_saas_financial_parent_updates()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, public, pg_temp
AS $$
DECLARE
    v_row RECORD;
BEGIN
    IF TG_TABLE_NAME = 'saas_payments' THEN
        IF OLD.amount IS NOT DISTINCT FROM NEW.amount
           AND OLD.currency_code IS NOT DISTINCT FROM NEW.currency_code
           AND OLD.payment_status IS NOT DISTINCT FROM NEW.payment_status
           AND OLD.tenant_id IS NOT DISTINCT FROM NEW.tenant_id THEN
            RETURN NULL;
        END IF;

        FOR v_row IN
            SELECT a.tenant_id, a.invoice_id
              FROM public.saas_payment_allocations AS a
             WHERE a.payment_id = NEW.id
        LOOP
            PERFORM public.assert_saas_payment_allocation_integrity(
                v_row.tenant_id, NEW.id, v_row.invoice_id
            );
        END LOOP;

        PERFORM public.assert_saas_payment_refund_integrity(
            NEW.tenant_id, NEW.id
        );

    ELSIF TG_TABLE_NAME = 'saas_invoices' THEN
        IF TG_OP = 'UPDATE' THEN
            IF OLD.total_amount IS NOT DISTINCT FROM NEW.total_amount
               AND OLD.currency_code IS NOT DISTINCT FROM NEW.currency_code
               AND OLD.tenant_id IS NOT DISTINCT FROM NEW.tenant_id
               AND OLD.subtotal_amount IS NOT DISTINCT FROM NEW.subtotal_amount
               AND OLD.tax_amount IS NOT DISTINCT FROM NEW.tax_amount THEN
                RETURN NULL;
            END IF;
        END IF;

        FOR v_row IN
            SELECT a.tenant_id, a.payment_id
              FROM public.saas_payment_allocations AS a
             WHERE a.invoice_id = NEW.id
        LOOP
            PERFORM public.assert_saas_payment_allocation_integrity(
                v_row.tenant_id, v_row.payment_id, NEW.id
            );
        END LOOP;

        PERFORM public.assert_saas_invoice_line_totals(NEW.tenant_id, NEW.id);
    END IF;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_validate_saas_payment_updates
AFTER UPDATE
ON public.saas_payments
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_financial_parent_updates();

CREATE CONSTRAINT TRIGGER trg_validate_saas_invoice_updates
AFTER INSERT OR UPDATE
ON public.saas_invoices
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.validate_saas_financial_parent_updates();

COMMENT ON FUNCTION public.enforce_data_store_assignment_rules() IS
'Impide nuevas asignaciones activas sobre almacenes no preparados y evita compartir almacenes dedicated entre tenants.';

COMMENT ON FUNCTION public.assert_saas_payment_allocation_integrity(UUID, UUID, UUID) IS
'Verifica moneda y límites acumulados de asignaciones de pagos SaaS.';

COMMENT ON FUNCTION public.assert_saas_payment_refund_integrity(UUID, UUID) IS
'Verifica que los reembolsos exitosos no superen el importe capturado y que el estado del pago sea compatible.';

COMMENT ON FUNCTION public.assert_saas_invoice_line_totals(UUID, UUID) IS
'Verifica que subtotal, impuestos y total de cabecera coincidan con la suma de las líneas de factura.';

-- Automatiza updated_at en todas las tablas que contienen esa columna.
DO $$
DECLARE
    table_record RECORD;
BEGIN
    FOR table_record IN
        SELECT table_name
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND column_name = 'updated_at'
    LOOP
        EXECUTE format(
            'CREATE TRIGGER %I BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.set_updated_at()',
            'trg_' || table_record.table_name || '_updated_at',
            table_record.table_name
        );
    END LOOP;
END;
$$;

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

COMMIT;

-- ============================================================================
-- 15. VALIDACIÓN POST-CREACIÓN
-- Ejecutar como consultas separadas después de aplicar el script.
-- ============================================================================
-- SELECT table_name FROM information_schema.tables
-- WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
-- ORDER BY table_name;
--
-- SELECT conrelid::regclass AS table_name, conname, pg_get_constraintdef(oid)
-- FROM pg_constraint
-- WHERE connamespace = 'public'::regnamespace AND contype = 'f'
-- ORDER BY conrelid::regclass::text, conname;
