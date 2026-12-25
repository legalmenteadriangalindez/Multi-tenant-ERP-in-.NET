REVOKE ALL ON SCHEMA authn FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA authn FROM PUBLIC;
GRANT USAGE ON SCHEMA authn TO erp_scope_guard, erp_runtime, erp_routine_owner, erp_admin_runtime;
GRANT SELECT ON authn.principals, authn.permissions TO erp_scope_guard;
