# ERP_SHARED_DB schema

`001_erp_shared_db_tables.sql` owns table and primary-key declarations. The installer applies the canonical relation, business-integrity and procedure-support files in sequence. Some indexes/functions/triggers remain colocated with those rules to preserve dependency order.
