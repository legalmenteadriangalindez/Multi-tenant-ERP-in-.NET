-- ============================================================================
-- 00_create_platform_db.sql
-- Ejecutar conectado a la base administrativa postgres.
-- CREATE DATABASE no puede ejecutarse dentro de un bloque transaccional.
-- El script falla deliberadamente si platform_db ya existe: no borra datos.
-- ============================================================================

CREATE DATABASE platform_db
    WITH
    OWNER = CURRENT_USER
    ENCODING = 'UTF8'
    TEMPLATE = template0;
