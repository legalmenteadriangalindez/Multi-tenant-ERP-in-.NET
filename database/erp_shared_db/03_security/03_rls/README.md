# Row Level Security

`001_enable_tenant_rls.sql` crea `current_tenant_id()` y habilita `ENABLE ROW LEVEL SECURITY` más `FORCE ROW LEVEL SECURITY` en todas las tablas de `public` que tienen `tenant_id`. El aislamiento implementado es por tenant, no por empresa.
