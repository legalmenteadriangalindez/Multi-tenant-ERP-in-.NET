REVOKE ALL ON SCHEMA authn FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA authn FROM PUBLIC;
GRANT USAGE ON SCHEMA authn TO platform_scope_guard, platform_runtime, platform_routine_owner, platform_admin_runtime, platform_worker;
GRANT SELECT ON authn.principals, authn.permissions TO platform_scope_guard;
