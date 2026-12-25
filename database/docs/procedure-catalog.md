# Catálogo de procedimientos y funciones

Los permisos de ejecución dependen del rol y de la vinculación de identidad.

## platform_db

| Rutina | Tipo | Propietario | Seguridad |
|---|---|---|---|
| authn.fn_actor_id() | Función | platform_scope_guard | Definer |
| authn.fn_assert_actor(p_actor uuid) | Función | platform_scope_guard | Definer |
| authn.fn_assert_permission(p_code text) | Función | platform_scope_guard | Definer |
| authn.fn_tenant_id() | Función | platform_scope_guard | Definer |
| public.assert_saas_invoice_line_totals(p_tenant_id uuid, p_invoice_id uuid) | Función | platform_db_owner | Invoker |
| public.assert_saas_payment_allocation_integrity(p_tenant_id uuid, p_payment_id uuid, p_invoice_id uuid) | Función | platform_db_owner | Invoker |
| public.assert_saas_payment_refund_integrity(p_tenant_id uuid, p_payment_id uuid) | Función | platform_db_owner | Invoker |
| public.enforce_data_store_assignment_rules() | Función | platform_db_owner | Invoker |
| public.pr_accept_tenant_invitation(IN p_invitation_id uuid, IN p_invitation_token_hash bytea, IN p_user_id uuid, INOUT p_membership_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_assign_tenant_role(IN p_membership_id uuid, IN p_role_id uuid, IN p_assigned_by_user_id uuid, INOUT p_assignment_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_create_tenant_invitation(IN p_tenant_id uuid, IN p_invited_email character varying, IN p_invitation_token_hash bytea, IN p_invited_by_user_id uuid, IN p_expires_at timestamp with time zone, INOUT p_invitation_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_expire_pending_tenant_invitations(IN p_batch_size integer, INOUT p_expired_count integer) | Procedimiento | platform_routine_owner | Invoker |
| public.pr_record_usage_event(IN p_tenant_id uuid, IN p_metric_id uuid, IN p_quantity numeric, IN p_occurred_at timestamp with time zone, IN p_source_code text, IN p_idempotency_key text, IN p_attributes jsonb, IN p_actor_user_id uuid, INOUT p_event_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_register_tenant(IN p_tenant_code character varying, IN p_name character varying, IN p_created_by_user_id uuid, IN p_owner_role_id uuid, IN p_legal_name character varying, IN p_country_code character varying, IN p_default_locale character varying, IN p_time_zone character varying, IN p_primary_domain character varying, INOUT p_tenant_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_revoke_tenant_invitation(IN p_invitation_id uuid, IN p_revoked_by_user_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_revoke_tenant_membership(IN p_membership_id uuid, IN p_revoked_by_user_id uuid) | Procedimiento | platform_routine_owner | Definer |
| public.pr_revoke_tenant_role(IN p_membership_id uuid, IN p_role_id uuid, IN p_revoked_by_user_id uuid, INOUT p_was_revoked boolean) | Procedimiento | platform_routine_owner | Definer |
| public.pr_update_tenant_status(IN p_tenant_id uuid, IN p_new_status character varying, IN p_changed_by_user_id uuid, IN p_reason text) | Procedimiento | platform_routine_owner | Definer |
| public.prevent_invalid_dedicated_store_conversion() | Función | platform_db_owner | Invoker |
| public.set_updated_at() | Función | platform_db_owner | Invoker |
| public.validate_saas_financial_parent_updates() | Función | platform_db_owner | Invoker |
| public.validate_saas_invoice_line_rows() | Función | platform_db_owner | Invoker |
| public.validate_saas_payment_allocation_rows() | Función | platform_db_owner | Invoker |
| public.validate_saas_payment_refund_rows() | Función | platform_db_owner | Invoker |

## erp_shared_db

| Rutina | Tipo | Propietario | Seguridad |
|---|---|---|---|
| authn.fn_actor_id() | Función | erp_scope_guard | Definer |
| authn.fn_assert_actor(p_actor uuid) | Función | erp_scope_guard | Definer |
| authn.fn_assert_permission(p_code text) | Función | erp_scope_guard | Definer |
| authn.fn_scope(p_tenant uuid, p_company bigint, p_branch bigint) | Función | erp_scope_guard | Definer |
| authn.fn_tenant_id() | Función | erp_scope_guard | Definer |
| authn.fn_warehouse_scope(p_tenant uuid, p_company bigint, p_warehouse bigint) | Función | erp_scope_guard | Definer |
| public.assert_company_scope(p_tenant_id uuid, p_company_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.assert_journal_entry_balanced() | Función | erp_shared_db_owner | Invoker |
| public.assert_tenant_context(p_tenant_id uuid) | Función | erp_shared_db_owner | Invoker |
| public.current_tenant_id() | Función | erp_shared_db_owner | Invoker |
| public.fn_list_branches(p_tenant_id uuid, p_company_id bigint, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_brands(p_tenant_id uuid, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_business_partners(p_tenant_id uuid, p_company_id bigint, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_categories(p_tenant_id uuid, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_companies(p_tenant_id uuid, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_products(p_tenant_id uuid, p_company_id bigint, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_list_units_of_measure(p_tenant_id uuid, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_branch_by_id(p_tenant_id uuid, p_company_id bigint, p_branch_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_brand_by_id(p_tenant_id uuid, p_brand_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_business_partner_by_id(p_tenant_id uuid, p_company_id bigint, p_business_partner_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_category_by_id(p_tenant_id uuid, p_category_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_company_by_id(p_tenant_id uuid, p_company_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_product_by_id(p_tenant_id uuid, p_company_id bigint, p_product_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_read_unit_of_measure_by_id(p_tenant_id uuid, p_unit_id bigint) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_branches(p_tenant_id uuid, p_company_id bigint, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_brands(p_tenant_id uuid, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_business_partners(p_tenant_id uuid, p_company_id bigint, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_categories(p_tenant_id uuid, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_companies(p_tenant_id uuid, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_products(p_tenant_id uuid, p_company_id bigint, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.fn_search_units_of_measure(p_tenant_id uuid, p_search_text text, p_page_size integer, p_page_number integer) | Función | erp_shared_db_owner | Invoker |
| public.maintain_payment_allocation_totals() | Función | erp_routine_owner | Definer |
| public.pr_assign_branch_to_membership(IN p_tenant_id uuid, IN p_company_id bigint, IN p_company_membership_id bigint, IN p_branch_id bigint, IN p_valid_from timestamp with time zone, IN p_assignment_status character varying, IN p_valid_until timestamp with time zone, IN p_actor_user_id uuid, OUT p_branch_assignment_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_assign_company_membership(IN p_tenant_id uuid, IN p_company_id bigint, IN p_tenant_membership_id uuid, IN p_valid_from timestamp with time zone, IN p_membership_status character varying, IN p_valid_until timestamp with time zone, IN p_actor_user_id uuid, OUT p_company_membership_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_assign_partner_role(IN p_tenant_id uuid, IN p_business_partner_id bigint, IN p_role_code character varying, IN p_valid_during daterange, IN p_actor_user_id uuid, OUT p_partner_role_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_assign_product_barcode(IN p_tenant_id uuid, IN p_product_id bigint, IN p_barcode_type character varying, IN p_barcode_value character varying, IN p_product_variant_id bigint, IN p_is_primary boolean, IN p_actor_user_id uuid, OUT p_product_barcode_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_assign_product_category(IN p_tenant_id uuid, IN p_product_id bigint, IN p_category_id bigint, IN p_actor_user_id uuid, OUT p_was_inserted boolean) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_branch(IN p_tenant_id uuid, IN p_company_id bigint, IN p_branch_code character varying, IN p_name character varying, IN p_branch_type character varying, IN p_status character varying, IN p_timezone character varying, IN p_actor_user_id uuid, OUT p_branch_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_brand(IN p_tenant_id uuid, IN p_name character varying, IN p_status character varying, IN p_brand_code character varying, IN p_description text, IN p_website_url text, IN p_actor_user_id uuid, OUT p_brand_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_business_partner(IN p_tenant_id uuid, IN p_partner_code character varying, IN p_party_type character varying, IN p_status character varying, IN p_company_id bigint, IN p_legal_name character varying, IN p_given_name character varying, IN p_middle_name character varying, IN p_family_name character varying, IN p_second_family_name character varying, IN p_trade_name character varying, IN p_country_code character, IN p_actor_user_id uuid, OUT p_business_partner_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_category(IN p_tenant_id uuid, IN p_category_code character varying, IN p_name character varying, IN p_category_type character varying, IN p_status character varying, IN p_parent_category_id bigint, IN p_description text, IN p_actor_user_id uuid, OUT p_category_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_company(IN p_tenant_id uuid, IN p_company_code character varying, IN p_legal_name character varying, IN p_company_type character varying, IN p_country_code character, IN p_default_currency_code character, IN p_timezone character varying, IN p_trade_name character varying, IN p_language_code character varying, IN p_status character varying, IN p_actor_user_id uuid, OUT p_company_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_cost_center(IN p_tenant_id uuid, IN p_company_id bigint, IN p_cost_center_code character varying, IN p_name character varying, IN p_status character varying, IN p_parent_cost_center_id bigint, IN p_description text, IN p_valid_during daterange, IN p_actor_user_id uuid, OUT p_cost_center_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_customer_profile(IN p_tenant_id uuid, IN p_business_partner_id bigint, IN p_customer_status character varying, IN p_credit_limit numeric, IN p_credit_currency_code character, IN p_credit_days smallint, IN p_default_price_list_id bigint, IN p_actor_user_id uuid, OUT p_customer_profile_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_fiscal_period(IN p_tenant_id uuid, IN p_company_id bigint, IN p_fiscal_year smallint, IN p_period_number smallint, IN p_period_name character varying, IN p_starts_on date, IN p_ends_on date, IN p_status character varying, IN p_actor_user_id uuid, OUT p_fiscal_period_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_product(IN p_tenant_id uuid, IN p_product_code character varying, IN p_name character varying, IN p_product_type character varying, IN p_base_unit_id bigint, IN p_status character varying, IN p_company_id bigint, IN p_brand_id bigint, IN p_sales_unit_id bigint, IN p_purchase_unit_id bigint, IN p_description text, IN p_is_stockable boolean, IN p_is_sellable boolean, IN p_is_purchasable boolean, IN p_actor_user_id uuid, OUT p_product_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_product_variant(IN p_tenant_id uuid, IN p_product_id bigint, IN p_variant_code character varying, IN p_sku character varying, IN p_name character varying, IN p_status character varying, IN p_barcode character varying, IN p_actor_user_id uuid, OUT p_product_variant_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_supplier_profile(IN p_tenant_id uuid, IN p_business_partner_id bigint, IN p_supplier_status character varying, IN p_default_currency_code character, IN p_default_lead_time_days integer, IN p_supplier_rating numeric, IN p_actor_user_id uuid, OUT p_supplier_profile_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_unit_conversion(IN p_tenant_id uuid, IN p_from_unit_id bigint, IN p_to_unit_id bigint, IN p_conversion_factor numeric, IN p_valid_during daterange, IN p_is_exact boolean, IN p_actor_user_id uuid, OUT p_conversion_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.pr_create_unit_of_measure(IN p_tenant_id uuid, IN p_unit_code character varying, IN p_name character varying, IN p_symbol character varying, IN p_dimension character varying, IN p_decimal_precision smallint, IN p_status character varying, IN p_actor_user_id uuid, OUT p_unit_id bigint) | Procedimiento | erp_routine_owner | Definer |
| public.prevent_disabling_negative_stock_with_negative_balance() | Función | erp_shared_db_owner | Invoker |
| public.prevent_document_company_change_with_lines() | Función | erp_shared_db_owner | Invoker |
| public.prevent_hierarchy_cycle() | Función | erp_shared_db_owner | Invoker |
| public.prevent_partner_company_scope_change() | Función | erp_shared_db_owner | Invoker |
| public.prevent_product_company_scope_change() | Función | erp_shared_db_owner | Invoker |
| public.prevent_removing_partner_role_used_by_profile() | Función | erp_shared_db_owner | Invoker |
| public.protect_invoice_tax_line_reference() | Función | erp_shared_db_owner | Invoker |
| public.protect_posted_journal_entry() | Función | erp_shared_db_owner | Invoker |
| public.protect_posted_journal_entry_lines() | Función | erp_shared_db_owner | Invoker |
| public.set_updated_at() | Función | erp_shared_db_owner | Invoker |
| public.validate_allocation_cost_center_company() | Función | erp_shared_db_owner | Invoker |
| public.validate_business_partner_profile_role() | Función | erp_shared_db_owner | Invoker |
| public.validate_category_parent_type() | Función | erp_shared_db_owner | Invoker |
| public.validate_customer_payment_allocation() | Función | erp_shared_db_owner | Invoker |
| public.validate_direct_product_company_scope() | Función | erp_shared_db_owner | Invoker |
| public.validate_invoice_line_tax_total() | Función | erp_shared_db_owner | Invoker |
| public.validate_journal_entry_account_scope() | Función | erp_shared_db_owner | Invoker |
| public.validate_journal_entry_period_date() | Función | erp_shared_db_owner | Invoker |
| public.validate_journal_line_cost_center_company() | Función | erp_shared_db_owner | Invoker |
| public.validate_partner_company_scope() | Función | erp_shared_db_owner | Invoker |
| public.validate_product_company_scope() | Función | erp_shared_db_owner | Invoker |
| public.validate_purchase_return_invoice_line_origin() | Función | erp_shared_db_owner | Invoker |
| public.validate_sales_invoice_line_origin() | Función | erp_shared_db_owner | Invoker |
| public.validate_stock_balance_policy() | Función | erp_shared_db_owner | Invoker |
| public.validate_stock_movement_line_locations() | Función | erp_shared_db_owner | Invoker |
| public.validate_supplier_payment_allocation() | Función | erp_shared_db_owner | Invoker |
