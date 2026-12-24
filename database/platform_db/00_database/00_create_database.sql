SELECT format('CREATE DATABASE %I', 'platform_db')
WHERE NOT EXISTS (SELECT 1 FROM pg_catalog.pg_database WHERE datname = 'platform_db')
\gexec
