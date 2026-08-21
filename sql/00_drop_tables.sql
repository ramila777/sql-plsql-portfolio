-- 00_drop_tables.sql
-- Oracle SQL Analytics Portfolio Project
-- Drops all project objects for a clean rebuild.
-- Run this first if you want to reset the schema before re-running 01 onward.

-- Drop views and materialized views first (they depend on the base tables)
DROP MATERIALIZED VIEW mv_branch_balance_summary;
DROP VIEW v_customer_account_summary;

-- Drop test table created during performance tuning (07_index_performance.sql)
DROP TABLE transactions_test PURGE;

-- Drop base tables in reverse dependency order (child tables first).
-- CASCADE CONSTRAINTS is added as a safety net so the script still works
-- even if the drop order above were ever changed by mistake.
DROP TABLE transactions CASCADE CONSTRAINTS PURGE;
DROP TABLE accounts CASCADE CONSTRAINTS PURGE;
DROP TABLE branches CASCADE CONSTRAINTS PURGE;
DROP TABLE customers CASCADE CONSTRAINTS PURGE;

-- NOTE 1: No SEQUENCE objects exist in this project (primary keys are
-- hardcoded for this small demo dataset — see README "Design Notes"),
-- so there is nothing to drop there.
-- NOTE 2: If an object doesn't exist yet (e.g. first-time setup), Oracle
-- will throw ORA-00942 "table or view does not exist" — this is expected
-- and safe to ignore when running this script for the very first time.
