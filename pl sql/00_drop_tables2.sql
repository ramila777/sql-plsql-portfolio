/*
===============================================================================
 MODULE 00: DROP ALL OBJECTS (CLEAN RESET) — PLAIN SQL VERSION
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Same end result as 00_drop_tables2.sql, but written as plain SQL
           DROP statements instead of PL/SQL blocks with SQLCODE checks.
 Note    : Simpler to read, but NOT safe to run on an empty schema - if an
           object does not exist yet, that DROP line raises an error and
           stops the script. Run this only when you know the schema
           already has these objects (e.g. re-running after Module 01-08).
           If a line errors because the object doesn't exist, just skip
           that one line and continue with the rest.
 Author  : Ramila
===============================================================================
*/

-- Prevents dropped tables from going to the recycle bin, which avoids a
-- known Oracle internal bug (ORA-00600 [12259]) some environments hit
-- when PURGE interacts with automatic statistics collection.
ALTER SESSION SET recyclebin = OFF;

-- =============================================================================
-- SECTION 1: PACKAGES, PROCEDURES, FUNCTIONS
-- =============================================================================
DROP PACKAGE pkg_bank_utils;
DROP PROCEDURE sp_process_loan_payment;
DROP PROCEDURE sp_open_account_check;
DROP PROCEDURE sp_validate_transaction_amount;
DROP PROCEDURE sp_approve_loan;
DROP PROCEDURE sp_cap_withdrawal;
DROP PROCEDURE sp_get_account_summary;
DROP FUNCTION fn_commission;
DROP FUNCTION fn_monthly_installment;
DROP FUNCTION fn_acc_tier;

-- =============================================================================
-- SECTION 2: TABLES (children before parents, to satisfy FK order)
-- CASCADE CONSTRAINTS drops any dependent foreign keys along with the table.
-- Dropping a table also drops its triggers and indexes automatically.
-- =============================================================================
DROP TABLE error_log2 CASCADE CONSTRAINTS;
DROP TABLE audit_log2 CASCADE CONSTRAINTS;
DROP TABLE loan_payments2 CASCADE CONSTRAINTS;
DROP TABLE loans2 CASCADE CONSTRAINTS;
DROP TABLE transactions2 CASCADE CONSTRAINTS;
DROP TABLE accounts2 CASCADE CONSTRAINTS;
DROP TABLE customers2 CASCADE CONSTRAINTS;
DROP TABLE branches2 CASCADE CONSTRAINTS;

-- =============================================================================
-- SECTION 3: SEQUENCES
-- =============================================================================
DROP SEQUENCE seq_error_log_id2;
DROP SEQUENCE seq_audit_log_id2;
DROP SEQUENCE seq_payment_id2;
DROP SEQUENCE seq_loan_id2;
DROP SEQUENCE seq_transaction_id2;
DROP SEQUENCE seq_account_id2;
DROP SEQUENCE seq_customer_id2;
DROP SEQUENCE seq_branch_id2;

-- =============================================================================
-- SECTION 4: VERIFICATION
-- Confirms nothing named "*2" is left behind from this project.
-- =============================================================================
SELECT object_name, object_type
FROM user_objects
WHERE object_name LIKE '%2'
   OR object_name IN ('PKG_BANK_UTILS','SP_PROCESS_LOAN_PAYMENT','SP_OPEN_ACCOUNT_CHECK',
                       'SP_VALIDATE_TRANSACTION_AMOUNT','SP_APPROVE_LOAN','SP_CAP_WITHDRAWAL',
                       'SP_GET_ACCOUNT_SUMMARY','FN_COMMISSION','FN_MONTHLY_INSTALLMENT',
                       'FN_ACC_TIER')
ORDER BY object_type, object_name;
-- Expect: 0 rows if the reset was fully successful.

-- =============================================================================
-- END OF MODULE 00 (plain SQL version)
-- Next step: re-run 01_schema_setup.sql to rebuild everything from scratch.
-- =============================================================================
