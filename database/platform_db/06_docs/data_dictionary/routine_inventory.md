# Inventario de rutinas SQL

Base: `platform_db`

- `function` `set_updated_at` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `enforce_data_store_assignment_rules` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `prevent_invalid_dedicated_store_conversion` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `assert_saas_payment_allocation_integrity` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `validate_saas_payment_allocation_rows` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `assert_saas_payment_refund_integrity` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `validate_saas_payment_refund_rows` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `assert_saas_invoice_line_totals` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `validate_saas_invoice_line_rows` — `01_schema/01_tables/001_platform_db_schema.sql`
- `function` `validate_saas_financial_parent_updates` — `01_schema/01_tables/001_platform_db_schema.sql`
- `procedure` `sp_accept_tenant_invitation` — `02_routines/02_procedures/tenants/invitations/sp_accept_tenant_invitation.sql`
- `procedure` `sp_create_tenant_invitation` — `02_routines/02_procedures/tenants/invitations/sp_create_tenant_invitation.sql`
- `procedure` `sp_expire_pending_tenant_invitations` — `02_routines/02_procedures/tenants/invitations/sp_expire_pending_tenant_invitations.sql`
- `procedure` `sp_revoke_tenant_invitation` — `02_routines/02_procedures/tenants/invitations/sp_revoke_tenant_invitation.sql`
- `procedure` `sp_register_tenant` — `02_routines/02_procedures/tenants/lifecycle/sp_register_tenant.sql`
- `procedure` `sp_update_tenant_status` — `02_routines/02_procedures/tenants/lifecycle/sp_update_tenant_status.sql`
- `procedure` `sp_assign_tenant_role` — `02_routines/02_procedures/tenants/memberships/sp_assign_tenant_role.sql`
- `procedure` `sp_revoke_tenant_membership` — `02_routines/02_procedures/tenants/memberships/sp_revoke_tenant_membership.sql`
- `procedure` `sp_revoke_tenant_role` — `02_routines/02_procedures/tenants/memberships/sp_revoke_tenant_role.sql`
