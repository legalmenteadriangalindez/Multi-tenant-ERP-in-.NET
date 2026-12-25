-- Fuente canónica separada automáticamente de los DDL auditados; revisar antes de instalación.
-- Responsabilidad: constraints. PostgreSQL 15+.

ALTER TABLE public.users ADD CONSTRAINT pk_users PRIMARY KEY (id);

ALTER TABLE public.users ADD CONSTRAINT ck_users_status
        CHECK (status IN ('pending', 'active', 'suspended', 'locked', 'deleted'));

ALTER TABLE public.tenants ADD CONSTRAINT pk_tenants PRIMARY KEY (id);

ALTER TABLE public.tenants ADD CONSTRAINT uq_tenants_tenant_code UNIQUE (tenant_code);

ALTER TABLE public.tenants ADD CONSTRAINT ck_tenants_code_not_empty CHECK (btrim(tenant_code) <> '');

ALTER TABLE public.tenants ADD CONSTRAINT ck_tenants_name_not_empty CHECK (btrim(name) <> '');

ALTER TABLE public.tenants ADD CONSTRAINT fk_tenants_created_by
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenants ADD CONSTRAINT ck_tenants_status
        CHECK (status IN ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted'));

ALTER TABLE public.tenants ADD CONSTRAINT ck_tenants_country_code
        CHECK (country_code IS NULL OR country_code ~ '^[A-Z]{2}$');

ALTER TABLE public.tenant_domains ADD CONSTRAINT pk_tenant_domains PRIMARY KEY (id);

ALTER TABLE public.tenant_domains ADD CONSTRAINT fk_tenant_domains_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_domains ADD CONSTRAINT uq_tenant_domains_domain UNIQUE (domain_normalized);

ALTER TABLE public.tenant_domains ADD CONSTRAINT ck_tenant_domains_domain_not_empty CHECK (domain_normalized <> '');

ALTER TABLE public.tenant_domains ADD CONSTRAINT ck_tenant_domains_status
        CHECK (verification_status IN ('pending', 'verified', 'failed', 'disabled'));

ALTER TABLE public.tenant_domains ADD CONSTRAINT ck_tenant_domains_verified_at
        CHECK ((verification_status = 'verified' AND verified_at IS NOT NULL)
            OR verification_status <> 'verified');

ALTER TABLE public.tenant_status_history ADD CONSTRAINT pk_tenant_status_history PRIMARY KEY (id);

ALTER TABLE public.tenant_status_history ADD CONSTRAINT fk_tenant_status_history_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_status_history ADD CONSTRAINT fk_tenant_status_history_user
        FOREIGN KEY (changed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_status_history ADD CONSTRAINT ck_tenant_status_history_new_status
        CHECK (new_status IN ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted'));

ALTER TABLE public.tenant_status_history ADD CONSTRAINT ck_tenant_status_history_previous_status
        CHECK (previous_status IS NULL OR previous_status IN
            ('pending', 'trial', 'active', 'suspended', 'cancelled', 'deleted'));

ALTER TABLE public.tenant_memberships ADD CONSTRAINT pk_tenant_memberships PRIMARY KEY (id);

ALTER TABLE public.tenant_memberships ADD CONSTRAINT fk_tenant_memberships_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_memberships ADD CONSTRAINT fk_tenant_memberships_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_memberships ADD CONSTRAINT uq_tenant_memberships_tenant_user UNIQUE (tenant_id, user_id);

ALTER TABLE public.tenant_memberships ADD CONSTRAINT uq_tenant_memberships_id_tenant_user UNIQUE (id, tenant_id, user_id);

ALTER TABLE public.tenant_memberships ADD CONSTRAINT ck_tenant_memberships_status
        CHECK (membership_status IN ('invited', 'active', 'suspended', 'revoked'));

ALTER TABLE public.tenant_invitations ADD CONSTRAINT pk_tenant_invitations PRIMARY KEY (id);

ALTER TABLE public.tenant_invitations ADD CONSTRAINT fk_tenant_invitations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_invitations ADD CONSTRAINT fk_tenant_invitations_invited_by
        FOREIGN KEY (invited_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_invitations ADD CONSTRAINT uq_tenant_invitations_token UNIQUE (invitation_token_hash);

ALTER TABLE public.tenant_invitations ADD CONSTRAINT ck_tenant_invitations_email_not_empty CHECK (invited_email_normalized <> '');

ALTER TABLE public.tenant_invitations ADD CONSTRAINT ck_tenant_invitations_status
        CHECK (invitation_status IN ('pending', 'accepted', 'expired', 'revoked'));

ALTER TABLE public.tenant_invitations ADD CONSTRAINT ck_tenant_invitations_expiration
        CHECK (expires_at > created_at);

ALTER TABLE public.tenant_invitations ADD CONSTRAINT ck_tenant_invitations_accepted_at
        CHECK ((invitation_status = 'accepted' AND accepted_at IS NOT NULL)
            OR invitation_status <> 'accepted');

ALTER TABLE public.user_email_addresses ADD CONSTRAINT pk_user_email_addresses PRIMARY KEY (id);

ALTER TABLE public.user_email_addresses ADD CONSTRAINT fk_user_emails_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.user_email_addresses ADD CONSTRAINT uq_user_emails_normalized UNIQUE (email_normalized);

ALTER TABLE public.user_email_addresses ADD CONSTRAINT ck_user_emails_not_empty CHECK (email_normalized <> '');

ALTER TABLE public.user_authenticators ADD CONSTRAINT pk_user_authenticators PRIMARY KEY (id);

ALTER TABLE public.user_authenticators ADD CONSTRAINT fk_user_authenticators_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.user_authenticators ADD CONSTRAINT ck_user_authenticators_type
        CHECK (authenticator_type IN ('password', 'passkey'));

ALTER TABLE public.user_authenticators ADD CONSTRAINT ck_user_authenticators_credential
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
        );

ALTER TABLE public.user_authenticators ADD CONSTRAINT ck_user_authenticators_sign_count
        CHECK (sign_count >= 0);

ALTER TABLE public.external_identities ADD CONSTRAINT pk_external_identities PRIMARY KEY (id);

ALTER TABLE public.external_identities ADD CONSTRAINT fk_external_identities_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.external_identities ADD CONSTRAINT uq_external_identities_provider_subject
        UNIQUE (provider_code, provider_subject);

ALTER TABLE public.user_sessions ADD CONSTRAINT pk_user_sessions PRIMARY KEY (id);

ALTER TABLE public.user_sessions ADD CONSTRAINT fk_user_sessions_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.user_sessions ADD CONSTRAINT uq_user_sessions_token_hash UNIQUE (session_token_hash);

ALTER TABLE public.user_sessions ADD CONSTRAINT ck_user_sessions_expiration
        CHECK (expires_at > created_at);

ALTER TABLE public.user_mfa_methods ADD CONSTRAINT pk_user_mfa_methods PRIMARY KEY (id);

ALTER TABLE public.user_mfa_methods ADD CONSTRAINT fk_user_mfa_methods_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.user_mfa_methods ADD CONSTRAINT ck_user_mfa_methods_type
        CHECK (method_type IN ('totp', 'sms', 'email'));

ALTER TABLE public.user_mfa_methods ADD CONSTRAINT ck_user_mfa_methods_material
        CHECK (
            (method_type = 'totp' AND encrypted_secret IS NOT NULL AND destination IS NULL)
            OR (method_type IN ('sms', 'email') AND encrypted_secret IS NULL AND destination IS NOT NULL)
        );

ALTER TABLE public.user_recovery_codes ADD CONSTRAINT pk_user_recovery_codes PRIMARY KEY (id);

ALTER TABLE public.user_recovery_codes ADD CONSTRAINT fk_user_recovery_codes_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

ALTER TABLE public.user_recovery_codes ADD CONSTRAINT uq_user_recovery_codes_user_hash UNIQUE (user_id, code_hash);

ALTER TABLE public.roles ADD CONSTRAINT pk_roles PRIMARY KEY (id);

ALTER TABLE public.roles ADD CONSTRAINT uq_roles_scope_code UNIQUE (scope, role_code);

ALTER TABLE public.roles ADD CONSTRAINT uq_roles_id_scope UNIQUE (id, scope);

ALTER TABLE public.roles ADD CONSTRAINT ck_roles_scope CHECK (scope IN ('platform', 'tenant'));

ALTER TABLE public.roles ADD CONSTRAINT ck_roles_status CHECK (status IN ('active', 'inactive', 'retired'));

ALTER TABLE public.permissions ADD CONSTRAINT pk_permissions PRIMARY KEY (id);

ALTER TABLE public.permissions ADD CONSTRAINT uq_permissions_scope_code UNIQUE (scope, permission_code);

ALTER TABLE public.permissions ADD CONSTRAINT uq_permissions_id_scope UNIQUE (id, scope);

ALTER TABLE public.permissions ADD CONSTRAINT ck_permissions_scope CHECK (scope IN ('platform', 'tenant'));

ALTER TABLE public.role_permissions ADD CONSTRAINT pk_role_permissions PRIMARY KEY (role_id, permission_id);

ALTER TABLE public.role_permissions ADD CONSTRAINT fk_role_permissions_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.role_permissions ADD CONSTRAINT fk_role_permissions_permission
        FOREIGN KEY (permission_id, permission_scope)
        REFERENCES permissions (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.role_permissions ADD CONSTRAINT ck_role_permissions_same_scope
        CHECK (role_scope = permission_scope);

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT pk_platform_role_assignments PRIMARY KEY (id);

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT fk_platform_role_assignments_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT fk_platform_role_assignments_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT fk_platform_role_assignments_assigned_by
        FOREIGN KEY (assigned_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT uq_platform_role_assignments_user_role UNIQUE (user_id, role_id);

ALTER TABLE public.platform_role_assignments ADD CONSTRAINT ck_platform_role_assignments_scope CHECK (role_scope = 'platform');

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT pk_tenant_role_assignments PRIMARY KEY (id);

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT fk_tenant_role_assignments_membership
        FOREIGN KEY (membership_id)
        REFERENCES tenant_memberships (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT fk_tenant_role_assignments_role
        FOREIGN KEY (role_id, role_scope)
        REFERENCES roles (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT fk_tenant_role_assignments_assigned_by
        FOREIGN KEY (assigned_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT uq_tenant_role_assignments_membership_role UNIQUE (membership_id, role_id);

ALTER TABLE public.tenant_role_assignments ADD CONSTRAINT ck_tenant_role_assignments_scope CHECK (role_scope = 'tenant');

ALTER TABLE public.modules ADD CONSTRAINT pk_modules PRIMARY KEY (id);

ALTER TABLE public.modules ADD CONSTRAINT uq_modules_code UNIQUE (module_code);

ALTER TABLE public.modules ADD CONSTRAINT ck_modules_status CHECK (status IN ('draft', 'active', 'deprecated', 'retired'));

ALTER TABLE public.module_versions ADD CONSTRAINT pk_module_versions PRIMARY KEY (id);

ALTER TABLE public.module_versions ADD CONSTRAINT fk_module_versions_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.module_versions ADD CONSTRAINT uq_module_versions_module_version UNIQUE (module_id, version);

ALTER TABLE public.module_versions ADD CONSTRAINT uq_module_versions_id_module UNIQUE (id, module_id);

ALTER TABLE public.module_versions ADD CONSTRAINT ck_module_versions_status
        CHECK (release_status IN ('draft', 'released', 'deprecated', 'retired'));

ALTER TABLE public.capabilities ADD CONSTRAINT pk_capabilities PRIMARY KEY (id);

ALTER TABLE public.capabilities ADD CONSTRAINT uq_capabilities_code UNIQUE (capability_code);

ALTER TABLE public.capabilities ADD CONSTRAINT uq_capabilities_id_value_type UNIQUE (id, value_type);

ALTER TABLE public.capabilities ADD CONSTRAINT ck_capabilities_value_type
        CHECK (value_type IN ('boolean', 'integer', 'numeric', 'text'));

ALTER TABLE public.module_capabilities ADD CONSTRAINT pk_module_capabilities PRIMARY KEY (module_id, capability_id);

ALTER TABLE public.module_capabilities ADD CONSTRAINT fk_module_capabilities_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.module_capabilities ADD CONSTRAINT fk_module_capabilities_capability
        FOREIGN KEY (capability_id)
        REFERENCES capabilities (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.module_dependencies ADD CONSTRAINT pk_module_dependencies PRIMARY KEY (module_id, depends_on_module_id);

ALTER TABLE public.module_dependencies ADD CONSTRAINT fk_module_dependencies_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.module_dependencies ADD CONSTRAINT fk_module_dependencies_dependency
        FOREIGN KEY (depends_on_module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.module_dependencies ADD CONSTRAINT ck_module_dependencies_not_self
        CHECK (module_id <> depends_on_module_id);

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT pk_tenant_module_installations PRIMARY KEY (id);

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT fk_tenant_module_installations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT fk_tenant_module_installations_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT fk_tenant_module_installations_version
        FOREIGN KEY (module_version_id, module_id)
        REFERENCES module_versions (id, module_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT fk_tenant_module_installations_user
        FOREIGN KEY (installed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT uq_tenant_module_installations_tenant_module UNIQUE (tenant_id, module_id);

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT uq_tenant_module_installations_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.tenant_module_installations ADD CONSTRAINT ck_tenant_module_installations_status
        CHECK (installation_status IN ('pending', 'installing', 'active', 'failed', 'updating', 'disabled', 'uninstalled'));

ALTER TABLE public.tenant_module_installation_events ADD CONSTRAINT pk_tenant_module_installation_events PRIMARY KEY (id);

ALTER TABLE public.tenant_module_installation_events ADD CONSTRAINT fk_tenant_module_installation_events_installation
        FOREIGN KEY (installation_id)
        REFERENCES tenant_module_installations (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_module_installation_events ADD CONSTRAINT fk_tenant_module_installation_events_user
        FOREIGN KEY (performed_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.plans ADD CONSTRAINT pk_plans PRIMARY KEY (id);

ALTER TABLE public.plans ADD CONSTRAINT uq_plans_code UNIQUE (plan_code);

ALTER TABLE public.plans ADD CONSTRAINT ck_plans_status CHECK (plan_status IN ('draft', 'active', 'archived'));

ALTER TABLE public.plan_versions ADD CONSTRAINT pk_plan_versions PRIMARY KEY (id);

ALTER TABLE public.plan_versions ADD CONSTRAINT fk_plan_versions_plan
        FOREIGN KEY (plan_id)
        REFERENCES plans (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.plan_versions ADD CONSTRAINT uq_plan_versions_plan_version UNIQUE (plan_id, version_number);

ALTER TABLE public.plan_versions ADD CONSTRAINT uq_plan_versions_id_plan UNIQUE (id, plan_id);

ALTER TABLE public.plan_versions ADD CONSTRAINT ck_plan_versions_number CHECK (version_number > 0);

ALTER TABLE public.plan_versions ADD CONSTRAINT ck_plan_versions_status CHECK (version_status IN ('draft', 'published', 'retired'));

ALTER TABLE public.plan_versions ADD CONSTRAINT ck_plan_versions_period
        CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from);

ALTER TABLE public.plan_prices ADD CONSTRAINT pk_plan_prices PRIMARY KEY (id);

ALTER TABLE public.plan_prices ADD CONSTRAINT fk_plan_prices_plan_version
        FOREIGN KEY (plan_version_id)
        REFERENCES plan_versions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.plan_prices ADD CONSTRAINT uq_plan_prices_id_version UNIQUE (id, plan_version_id);

ALTER TABLE public.plan_prices ADD CONSTRAINT ck_plan_prices_currency CHECK (currency_code ~ '^[A-Z]{3}$');

ALTER TABLE public.plan_prices ADD CONSTRAINT ck_plan_prices_interval CHECK (billing_interval IN ('day', 'week', 'month', 'year', 'one_time'));

ALTER TABLE public.plan_prices ADD CONSTRAINT ck_plan_prices_interval_count CHECK (billing_interval_count > 0);

ALTER TABLE public.plan_prices ADD CONSTRAINT ck_plan_prices_amount CHECK (unit_price >= 0);

ALTER TABLE public.plan_prices ADD CONSTRAINT ck_plan_prices_period CHECK (valid_until IS NULL OR valid_until > valid_from);

ALTER TABLE public.plan_version_entitlements ADD CONSTRAINT pk_plan_version_entitlements PRIMARY KEY (id);

ALTER TABLE public.plan_version_entitlements ADD CONSTRAINT fk_plan_entitlements_version
        FOREIGN KEY (plan_version_id)
        REFERENCES plan_versions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.plan_version_entitlements ADD CONSTRAINT fk_plan_entitlements_capability_type
        FOREIGN KEY (capability_id, value_type)
        REFERENCES capabilities (id, value_type)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.plan_version_entitlements ADD CONSTRAINT uq_plan_version_entitlements UNIQUE (plan_version_id, capability_id);

ALTER TABLE public.plan_version_entitlements ADD CONSTRAINT ck_plan_entitlements_value_type
        CHECK (
            (value_type = 'boolean' AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'integer' AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'numeric' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL)
            OR (value_type = 'text' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
        );

ALTER TABLE public.subscriptions ADD CONSTRAINT pk_subscriptions PRIMARY KEY (id);

ALTER TABLE public.subscriptions ADD CONSTRAINT fk_subscriptions_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.subscriptions ADD CONSTRAINT fk_subscriptions_plan_version
        FOREIGN KEY (plan_version_id, plan_id)
        REFERENCES plan_versions (id, plan_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.subscriptions ADD CONSTRAINT fk_subscriptions_plan_price
        FOREIGN KEY (plan_price_id, plan_version_id)
        REFERENCES plan_prices (id, plan_version_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.subscriptions ADD CONSTRAINT uq_subscriptions_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.subscriptions ADD CONSTRAINT ck_subscriptions_status
        CHECK (subscription_status IN ('trialing', 'active', 'past_due', 'paused', 'cancelled', 'expired'));

ALTER TABLE public.subscriptions ADD CONSTRAINT ck_subscriptions_period
        CHECK (current_period_end IS NULL OR current_period_start IS NULL OR current_period_end > current_period_start);

ALTER TABLE public.subscriptions ADD CONSTRAINT ck_subscriptions_trial
        CHECK (trial_ends_at IS NULL OR trial_ends_at >= started_at);

ALTER TABLE public.subscription_items ADD CONSTRAINT pk_subscription_items PRIMARY KEY (id);

ALTER TABLE public.subscription_items ADD CONSTRAINT fk_subscription_items_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES subscriptions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.subscription_items ADD CONSTRAINT fk_subscription_items_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.subscription_items ADD CONSTRAINT ck_subscription_items_type
        CHECK (item_type IN ('module', 'seat', 'usage', 'service', 'discount', 'other'));

ALTER TABLE public.subscription_items ADD CONSTRAINT ck_subscription_items_module
        CHECK ((item_type = 'module' AND module_id IS NOT NULL)
            OR (item_type <> 'module' AND module_id IS NULL));

ALTER TABLE public.subscription_items ADD CONSTRAINT ck_subscription_items_quantity CHECK (quantity > 0);

ALTER TABLE public.subscription_items ADD CONSTRAINT ck_subscription_items_price CHECK (unit_price >= 0);

ALTER TABLE public.subscription_items ADD CONSTRAINT ck_subscription_items_currency CHECK (currency_code ~ '^[A-Z]{3}$');

ALTER TABLE public.subscription_events ADD CONSTRAINT pk_subscription_events PRIMARY KEY (id);

ALTER TABLE public.subscription_events ADD CONSTRAINT fk_subscription_events_subscription
        FOREIGN KEY (subscription_id)
        REFERENCES subscriptions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT pk_tenant_entitlement_overrides PRIMARY KEY (id);

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT fk_tenant_entitlement_overrides_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT fk_tenant_entitlement_overrides_capability
        FOREIGN KEY (capability_id, value_type)
        REFERENCES capabilities (id, value_type)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT fk_tenant_entitlement_overrides_user
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT ck_tenant_entitlement_overrides_value
        CHECK (
            (value_type = 'boolean' AND boolean_value IS NOT NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'integer' AND boolean_value IS NULL AND integer_value IS NOT NULL AND numeric_value IS NULL AND text_value IS NULL)
            OR (value_type = 'numeric' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NOT NULL AND text_value IS NULL)
            OR (value_type = 'text' AND boolean_value IS NULL AND integer_value IS NULL AND numeric_value IS NULL AND text_value IS NOT NULL)
        );

ALTER TABLE public.tenant_entitlement_overrides ADD CONSTRAINT ck_tenant_entitlement_overrides_period
        CHECK (valid_until IS NULL OR valid_until > valid_from);

ALTER TABLE public.saas_billing_profiles ADD CONSTRAINT pk_saas_billing_profiles PRIMARY KEY (id);

ALTER TABLE public.saas_billing_profiles ADD CONSTRAINT fk_saas_billing_profiles_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_billing_profiles ADD CONSTRAINT uq_saas_billing_profiles_tenant UNIQUE (tenant_id);

ALTER TABLE public.saas_billing_profiles ADD CONSTRAINT ck_saas_billing_profiles_country CHECK (country_code ~ '^[A-Z]{2}$');

ALTER TABLE public.saas_invoices ADD CONSTRAINT pk_saas_invoices PRIMARY KEY (id);

ALTER TABLE public.saas_invoices ADD CONSTRAINT fk_saas_invoices_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_invoices ADD CONSTRAINT fk_saas_invoices_subscription
        FOREIGN KEY (subscription_id, tenant_id)
        REFERENCES subscriptions (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_invoices ADD CONSTRAINT uq_saas_invoices_tenant_number UNIQUE (tenant_id, invoice_number);

ALTER TABLE public.saas_invoices ADD CONSTRAINT uq_saas_invoices_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.saas_invoices ADD CONSTRAINT ck_saas_invoices_status
        CHECK (invoice_status IN ('draft', 'issued', 'partially_paid', 'paid', 'void', 'overdue'));

ALTER TABLE public.saas_invoices ADD CONSTRAINT ck_saas_invoices_currency CHECK (currency_code ~ '^[A-Z]{3}$');

ALTER TABLE public.saas_invoices ADD CONSTRAINT ck_saas_invoices_amounts
        CHECK (subtotal_amount >= 0 AND tax_amount >= 0 AND total_amount >= 0
            AND total_amount = subtotal_amount + tax_amount);

ALTER TABLE public.saas_invoices ADD CONSTRAINT ck_saas_invoices_dates CHECK (due_at IS NULL OR issued_at IS NULL OR due_at >= issued_at);

ALTER TABLE public.saas_invoice_lines ADD CONSTRAINT pk_saas_invoice_lines PRIMARY KEY (id);

ALTER TABLE public.saas_invoice_lines ADD CONSTRAINT fk_saas_invoice_lines_invoice
        FOREIGN KEY (invoice_id, tenant_id)
        REFERENCES saas_invoices (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_invoice_lines ADD CONSTRAINT uq_saas_invoice_lines_number UNIQUE (invoice_id, line_number);

ALTER TABLE public.saas_invoice_lines ADD CONSTRAINT ck_saas_invoice_lines_line_number CHECK (line_number > 0);

ALTER TABLE public.saas_invoice_lines ADD CONSTRAINT ck_saas_invoice_lines_values
        CHECK (quantity > 0 AND unit_price >= 0 AND tax_rate >= 0
            AND subtotal_amount >= 0 AND tax_amount >= 0
            AND total_amount = subtotal_amount + tax_amount);

ALTER TABLE public.payment_methods ADD CONSTRAINT pk_payment_methods PRIMARY KEY (id);

ALTER TABLE public.payment_methods ADD CONSTRAINT fk_payment_methods_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.payment_methods ADD CONSTRAINT uq_payment_methods_provider_token UNIQUE (provider_code, provider_method_token);

ALTER TABLE public.payment_methods ADD CONSTRAINT uq_payment_methods_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.payment_methods ADD CONSTRAINT ck_payment_methods_type CHECK (method_type IN ('card', 'bank_account', 'wallet', 'other'));

ALTER TABLE public.payment_methods ADD CONSTRAINT ck_payment_methods_status CHECK (method_status IN ('active', 'disabled', 'expired'));

ALTER TABLE public.payment_methods ADD CONSTRAINT ck_payment_methods_last_four CHECK (card_last_four IS NULL OR card_last_four ~ '^[0-9]{4}$');

ALTER TABLE public.payment_methods ADD CONSTRAINT ck_payment_methods_expiry
        CHECK ((expiry_month IS NULL AND expiry_year IS NULL)
            OR (expiry_month IS NOT NULL AND expiry_year IS NOT NULL
                AND expiry_month BETWEEN 1 AND 12 AND expiry_year BETWEEN 2000 AND 2200));

ALTER TABLE public.saas_payments ADD CONSTRAINT pk_saas_payments PRIMARY KEY (id);

ALTER TABLE public.saas_payments ADD CONSTRAINT fk_saas_payments_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_payments ADD CONSTRAINT fk_saas_payments_method
        FOREIGN KEY (payment_method_id, tenant_id)
        REFERENCES payment_methods (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_payments ADD CONSTRAINT uq_saas_payments_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.saas_payments ADD CONSTRAINT ck_saas_payments_status
        CHECK (payment_status IN ('pending', 'authorized', 'captured', 'failed', 'partially_refunded', 'refunded', 'cancelled'));

ALTER TABLE public.saas_payments ADD CONSTRAINT ck_saas_payments_amount CHECK (amount > 0);

ALTER TABLE public.saas_payments ADD CONSTRAINT ck_saas_payments_currency CHECK (currency_code ~ '^[A-Z]{3}$');

ALTER TABLE public.saas_payment_allocations ADD CONSTRAINT pk_saas_payment_allocations PRIMARY KEY (tenant_id, payment_id, invoice_id);

ALTER TABLE public.saas_payment_allocations ADD CONSTRAINT fk_saas_payment_allocations_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_payment_allocations ADD CONSTRAINT fk_saas_payment_allocations_invoice
        FOREIGN KEY (invoice_id, tenant_id)
        REFERENCES saas_invoices (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.saas_payment_allocations ADD CONSTRAINT ck_saas_payment_allocations_amount CHECK (allocated_amount > 0);

ALTER TABLE public.payment_attempts ADD CONSTRAINT pk_payment_attempts PRIMARY KEY (id);

ALTER TABLE public.payment_attempts ADD CONSTRAINT fk_payment_attempts_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.payment_attempts ADD CONSTRAINT uq_payment_attempts_number UNIQUE (payment_id, attempt_number);

ALTER TABLE public.payment_attempts ADD CONSTRAINT uq_payment_attempts_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.payment_attempts ADD CONSTRAINT ck_payment_attempts_number CHECK (attempt_number > 0);

ALTER TABLE public.payment_attempts ADD CONSTRAINT ck_payment_attempts_status
        CHECK (attempt_status IN ('created', 'processing', 'succeeded', 'failed', 'cancelled'));

ALTER TABLE public.payment_attempts ADD CONSTRAINT ck_payment_attempts_dates CHECK (finished_at IS NULL OR finished_at >= started_at);

ALTER TABLE public.payment_provider_events ADD CONSTRAINT pk_payment_provider_events PRIMARY KEY (id);

ALTER TABLE public.payment_provider_events ADD CONSTRAINT fk_payment_provider_events_attempt
        FOREIGN KEY (payment_attempt_id)
        REFERENCES payment_attempts (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.payment_provider_events ADD CONSTRAINT uq_payment_provider_events_provider_event
        UNIQUE (provider_code, provider_event_id);

ALTER TABLE public.payment_refunds ADD CONSTRAINT pk_payment_refunds PRIMARY KEY (id);

ALTER TABLE public.payment_refunds ADD CONSTRAINT fk_payment_refunds_payment
        FOREIGN KEY (payment_id, tenant_id)
        REFERENCES saas_payments (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.payment_refunds ADD CONSTRAINT ck_payment_refunds_status
        CHECK (refund_status IN ('pending', 'succeeded', 'failed', 'cancelled'));

ALTER TABLE public.payment_refunds ADD CONSTRAINT ck_payment_refunds_amount CHECK (amount > 0);

ALTER TABLE public.payment_refunds ADD CONSTRAINT ck_payment_refunds_dates CHECK (completed_at IS NULL OR completed_at >= requested_at);

ALTER TABLE public.data_stores ADD CONSTRAINT pk_data_stores PRIMARY KEY (id);

ALTER TABLE public.data_stores ADD CONSTRAINT uq_data_stores_code UNIQUE (store_code);

ALTER TABLE public.data_stores ADD CONSTRAINT ck_data_stores_kind CHECK (store_kind IN ('shared', 'dedicated'));

ALTER TABLE public.data_stores ADD CONSTRAINT ck_data_stores_engine CHECK (database_engine IN ('postgresql'));

ALTER TABLE public.data_stores ADD CONSTRAINT ck_data_stores_environment CHECK (environment IN ('development', 'staging', 'production'));

ALTER TABLE public.data_stores ADD CONSTRAINT ck_data_stores_port CHECK (port_number IS NULL OR port_number BETWEEN 1 AND 65535);

ALTER TABLE public.data_stores ADD CONSTRAINT ck_data_stores_status CHECK (store_status IN ('provisioning', 'ready', 'maintenance', 'failed', 'retired'));

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT pk_tenant_database_assignments PRIMARY KEY (id);

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT fk_tenant_database_assignments_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT fk_tenant_database_assignments_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT fk_tenant_database_assignments_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT ck_tenant_database_assignments_purpose
        CHECK (assignment_purpose IN ('core', 'extension', 'analytics', 'documents'));

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT ck_tenant_database_assignments_module
        CHECK ((assignment_purpose = 'extension' AND module_id IS NOT NULL)
            OR (assignment_purpose <> 'extension' AND module_id IS NULL));

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT ck_tenant_database_assignments_status
        CHECK (assignment_status IN ('active', 'inactive', 'migration', 'failed'));

ALTER TABLE public.tenant_database_assignments ADD CONSTRAINT ck_tenant_database_assignments_dates
        CHECK (ended_at IS NULL OR ended_at > assigned_at);

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT pk_database_provisioning_jobs PRIMARY KEY (id);

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT fk_database_provisioning_jobs_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT fk_database_provisioning_jobs_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT fk_database_provisioning_jobs_user
        FOREIGN KEY (requested_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT ck_database_provisioning_jobs_type
        CHECK (job_type IN ('provision', 'deprovision', 'restore', 'clone', 'configure'));

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT ck_database_provisioning_jobs_status
        CHECK (job_status IN ('queued', 'running', 'succeeded', 'failed', 'cancelled'));

ALTER TABLE public.database_provisioning_jobs ADD CONSTRAINT ck_database_provisioning_jobs_dates
        CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at);

ALTER TABLE public.database_migration_runs ADD CONSTRAINT pk_database_migration_runs PRIMARY KEY (id);

ALTER TABLE public.database_migration_runs ADD CONSTRAINT fk_database_migration_runs_store
        FOREIGN KEY (data_store_id)
        REFERENCES data_stores (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.database_migration_runs ADD CONSTRAINT fk_database_migration_runs_module
        FOREIGN KEY (module_id)
        REFERENCES modules (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.database_migration_runs ADD CONSTRAINT uq_database_migration_runs_store_migration
        UNIQUE (data_store_id, migration_name, checksum);

ALTER TABLE public.database_migration_runs ADD CONSTRAINT ck_database_migration_runs_status
        CHECK (migration_status IN ('pending', 'running', 'succeeded', 'failed', 'rolled_back'));

ALTER TABLE public.database_migration_runs ADD CONSTRAINT ck_database_migration_runs_dates
        CHECK (finished_at IS NULL OR started_at IS NULL OR finished_at >= started_at);

ALTER TABLE public.usage_metric_definitions ADD CONSTRAINT pk_usage_metric_definitions PRIMARY KEY (id);

ALTER TABLE public.usage_metric_definitions ADD CONSTRAINT uq_usage_metric_definitions_code UNIQUE (metric_code);

ALTER TABLE public.usage_metric_definitions ADD CONSTRAINT ck_usage_metric_definitions_aggregation
        CHECK (aggregation_type IN ('sum', 'count', 'max', 'min', 'last'));

ALTER TABLE public.usage_events ADD CONSTRAINT pk_usage_events PRIMARY KEY (id);

ALTER TABLE public.usage_events ADD CONSTRAINT fk_usage_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_events ADD CONSTRAINT fk_usage_events_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_events ADD CONSTRAINT ck_usage_events_quantity CHECK (quantity >= 0);

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT pk_usage_period_aggregates PRIMARY KEY (id);

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT fk_usage_period_aggregates_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT fk_usage_period_aggregates_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT uq_usage_period_aggregates_grain
        UNIQUE (tenant_id, metric_id, period_start, period_end);

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT ck_usage_period_aggregates_period CHECK (period_end > period_start);

ALTER TABLE public.usage_period_aggregates ADD CONSTRAINT ck_usage_period_aggregates_count CHECK (event_count >= 0);

ALTER TABLE public.usage_alerts ADD CONSTRAINT pk_usage_alerts PRIMARY KEY (id);

ALTER TABLE public.usage_alerts ADD CONSTRAINT fk_usage_alerts_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_alerts ADD CONSTRAINT fk_usage_alerts_metric
        FOREIGN KEY (metric_id)
        REFERENCES usage_metric_definitions (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.usage_alerts ADD CONSTRAINT uq_usage_alerts_tenant_code UNIQUE (tenant_id, alert_code);

ALTER TABLE public.usage_alerts ADD CONSTRAINT ck_usage_alerts_operator CHECK (comparison_operator IN ('>', '>=', '<', '<=', '='));

ALTER TABLE public.usage_alerts ADD CONSTRAINT ck_usage_alerts_status CHECK (alert_status IN ('active', 'paused', 'deleted'));

ALTER TABLE public.audit_events ADD CONSTRAINT pk_audit_events PRIMARY KEY (id);

ALTER TABLE public.audit_events ADD CONSTRAINT fk_audit_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.audit_events ADD CONSTRAINT fk_audit_events_actor
        FOREIGN KEY (actor_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.security_events ADD CONSTRAINT pk_security_events PRIMARY KEY (id);

ALTER TABLE public.security_events ADD CONSTRAINT fk_security_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.security_events ADD CONSTRAINT fk_security_events_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.security_events ADD CONSTRAINT ck_security_events_severity CHECK (severity IN ('info', 'low', 'medium', 'high', 'critical'));

ALTER TABLE public.security_events ADD CONSTRAINT ck_security_events_resolved CHECK (resolved_at IS NULL OR resolved_at >= occurred_at);

ALTER TABLE public.api_keys ADD CONSTRAINT pk_api_keys PRIMARY KEY (id);

ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_created_by
        FOREIGN KEY (created_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.api_keys ADD CONSTRAINT uq_api_keys_key_hash UNIQUE (key_hash);

ALTER TABLE public.api_keys ADD CONSTRAINT uq_api_keys_id_scope UNIQUE (id, key_scope);

ALTER TABLE public.api_keys ADD CONSTRAINT ck_api_keys_scope
        CHECK ((key_scope = 'platform' AND tenant_id IS NULL)
            OR (key_scope = 'tenant' AND tenant_id IS NOT NULL));

ALTER TABLE public.api_keys ADD CONSTRAINT ck_api_keys_status CHECK (key_status IN ('active', 'expired', 'revoked'));

ALTER TABLE public.api_keys ADD CONSTRAINT ck_api_keys_revoked
        CHECK ((key_status = 'revoked' AND revoked_at IS NOT NULL)
            OR (key_status <> 'revoked' AND revoked_at IS NULL));

ALTER TABLE public.api_key_permissions ADD CONSTRAINT pk_api_key_permissions PRIMARY KEY (api_key_id, permission_id);

ALTER TABLE public.api_key_permissions ADD CONSTRAINT fk_api_key_permissions_key
        FOREIGN KEY (api_key_id, key_scope)
        REFERENCES api_keys (id, key_scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.api_key_permissions ADD CONSTRAINT fk_api_key_permissions_permission
        FOREIGN KEY (permission_id, permission_scope)
        REFERENCES permissions (id, scope)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.api_key_permissions ADD CONSTRAINT ck_api_key_permissions_same_scope CHECK (key_scope = permission_scope);

ALTER TABLE public.platform_settings ADD CONSTRAINT pk_platform_settings PRIMARY KEY (setting_key);

ALTER TABLE public.platform_settings ADD CONSTRAINT fk_platform_settings_updated_by
        FOREIGN KEY (updated_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_platform_settings ADD CONSTRAINT pk_tenant_platform_settings PRIMARY KEY (id);

ALTER TABLE public.tenant_platform_settings ADD CONSTRAINT fk_tenant_platform_settings_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_platform_settings ADD CONSTRAINT fk_tenant_platform_settings_user
        FOREIGN KEY (updated_by_user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_platform_settings ADD CONSTRAINT uq_tenant_platform_settings_key UNIQUE (tenant_id, setting_key);

ALTER TABLE public.notification_templates ADD CONSTRAINT pk_notification_templates PRIMARY KEY (id);

ALTER TABLE public.notification_templates ADD CONSTRAINT uq_notification_templates_code_channel_locale
        UNIQUE (template_code, channel, locale);

ALTER TABLE public.notification_templates ADD CONSTRAINT ck_notification_templates_channel CHECK (channel IN ('email', 'sms', 'push', 'in_app', 'webhook'));

ALTER TABLE public.notification_templates ADD CONSTRAINT ck_notification_templates_status CHECK (template_status IN ('active', 'inactive', 'retired'));

ALTER TABLE public.notifications ADD CONSTRAINT pk_notifications PRIMARY KEY (id);

ALTER TABLE public.notifications ADD CONSTRAINT fk_notifications_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.notifications ADD CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.notifications ADD CONSTRAINT fk_notifications_tenant_membership
        FOREIGN KEY (tenant_id, user_id)
        REFERENCES tenant_memberships (tenant_id, user_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.notifications ADD CONSTRAINT fk_notifications_template
        FOREIGN KEY (template_id)
        REFERENCES notification_templates (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.notifications ADD CONSTRAINT ck_notifications_channel CHECK (channel IN ('email', 'sms', 'push', 'in_app', 'webhook'));

ALTER TABLE public.notifications ADD CONSTRAINT ck_notifications_status
        CHECK (notification_status IN ('queued', 'sending', 'sent', 'failed', 'read', 'cancelled'));

ALTER TABLE public.notification_deliveries ADD CONSTRAINT pk_notification_deliveries PRIMARY KEY (id);

ALTER TABLE public.notification_deliveries ADD CONSTRAINT fk_notification_deliveries_notification
        FOREIGN KEY (notification_id)
        REFERENCES notifications (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.notification_deliveries ADD CONSTRAINT uq_notification_deliveries_attempt UNIQUE (notification_id, attempt_number);

ALTER TABLE public.notification_deliveries ADD CONSTRAINT ck_notification_deliveries_attempt CHECK (attempt_number > 0);

ALTER TABLE public.notification_deliveries ADD CONSTRAINT ck_notification_deliveries_status
        CHECK (delivery_status IN ('queued', 'sending', 'delivered', 'failed', 'cancelled'));

ALTER TABLE public.notification_deliveries ADD CONSTRAINT ck_notification_deliveries_dates
        CHECK (completed_at IS NULL OR completed_at >= attempted_at);

ALTER TABLE public.integration_providers ADD CONSTRAINT pk_integration_providers PRIMARY KEY (id);

ALTER TABLE public.integration_providers ADD CONSTRAINT uq_integration_providers_code UNIQUE (provider_code);

ALTER TABLE public.integration_providers ADD CONSTRAINT ck_integration_providers_status CHECK (provider_status IN ('active', 'inactive', 'deprecated'));

ALTER TABLE public.tenant_integrations ADD CONSTRAINT pk_tenant_integrations PRIMARY KEY (id);

ALTER TABLE public.tenant_integrations ADD CONSTRAINT fk_tenant_integrations_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_integrations ADD CONSTRAINT fk_tenant_integrations_provider
        FOREIGN KEY (provider_id)
        REFERENCES integration_providers (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.tenant_integrations ADD CONSTRAINT uq_tenant_integrations_tenant_provider UNIQUE (tenant_id, provider_id);

ALTER TABLE public.tenant_integrations ADD CONSTRAINT uq_tenant_integrations_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.tenant_integrations ADD CONSTRAINT ck_tenant_integrations_status
        CHECK (integration_status IN ('pending', 'connected', 'disabled', 'error', 'revoked'));

ALTER TABLE public.webhook_endpoints ADD CONSTRAINT pk_webhook_endpoints PRIMARY KEY (id);

ALTER TABLE public.webhook_endpoints ADD CONSTRAINT fk_webhook_endpoints_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.webhook_endpoints ADD CONSTRAINT uq_webhook_endpoints_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.webhook_endpoints ADD CONSTRAINT uq_webhook_endpoints_event_url UNIQUE (tenant_id, event_code, endpoint_url);

ALTER TABLE public.webhook_endpoints ADD CONSTRAINT ck_webhook_endpoints_status CHECK (endpoint_status IN ('active', 'disabled', 'failed'));

ALTER TABLE public.webhook_events ADD CONSTRAINT pk_webhook_events PRIMARY KEY (id);

ALTER TABLE public.webhook_events ADD CONSTRAINT fk_webhook_events_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES tenants (id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.webhook_events ADD CONSTRAINT uq_webhook_events_id_tenant UNIQUE (id, tenant_id);

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT pk_webhook_delivery_attempts PRIMARY KEY (id);

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT fk_webhook_delivery_attempts_endpoint
        FOREIGN KEY (endpoint_id, tenant_id)
        REFERENCES webhook_endpoints (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT fk_webhook_delivery_attempts_event
        FOREIGN KEY (event_id, tenant_id)
        REFERENCES webhook_events (id, tenant_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT uq_webhook_delivery_attempts_number UNIQUE (endpoint_id, event_id, attempt_number);

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT ck_webhook_delivery_attempts_number CHECK (attempt_number > 0);

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT ck_webhook_delivery_attempts_status
        CHECK (delivery_status IN ('queued', 'sending', 'delivered', 'failed', 'cancelled'));

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT ck_webhook_delivery_attempts_http_status
        CHECK (http_status_code IS NULL OR http_status_code BETWEEN 100 AND 599);

ALTER TABLE public.webhook_delivery_attempts ADD CONSTRAINT ck_webhook_delivery_attempts_dates
        CHECK (completed_at IS NULL OR completed_at >= attempted_at);



ALTER TABLE plan_prices
    ADD CONSTRAINT ex_plan_prices_no_overlapping_periods
    EXCLUDE USING gist (
        plan_version_id WITH =,
        currency_code WITH =,
        billing_interval WITH =,
        billing_interval_count WITH =,
        tstzrange(valid_from, COALESCE(valid_until, 'infinity'::timestamptz), '[)') WITH &&
    ) WHERE (is_active);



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
