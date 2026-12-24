SELECT format('CREATE DATABASE %I', 'erp_shared_db')
WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_database WHERE datname = 'erp_shared_db')
\gexec
