/*
===============================================================================
 MODULE 08: TRIGGERS
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Two triggers - a compound-style row-level AUDIT trigger covering
           INSERT / UPDATE / DELETE on accounts2, and a BEFORE INSERT trigger
           on transactions2 that auto-generates a description when the
           caller does not supply one.
 Note    : trg_default_txn_date from the original draft was removed - the
           transaction_date column already defaults to SYSDATE at the table
           level (see Module 01), so a second trigger doing the same thing
           was redundant. Its slot was repurposed below for a trigger that
           adds real value: auto-filling a missing description.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- TRIGGER 1: trg_audit_accounts2
-- Row-level AFTER trigger - logs every INSERT, UPDATE (of balance), and
-- DELETE on accounts2 into audit_log2 for traceability.
-- Note: only balance changes are audited (AFTER ... UPDATE OF balance) -
-- a deliberate scope decision, not an oversight. Other column changes
-- (e.g. status) are not logged by this trigger.
-- =============================================================================
CREATE OR REPLACE TRIGGER trg_audit_accounts2
AFTER INSERT OR UPDATE OF balance OR DELETE ON accounts2
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO audit_log2 (log_id, table_name, operation, record_id, old_value, new_value)
        VALUES (seq_audit_log_id2.NEXTVAL, 'ACCOUNTS2', 'INSERT', :NEW.account_id,
                NULL, TO_CHAR(:NEW.balance));
    ELSIF UPDATING THEN
        INSERT INTO audit_log2 (log_id, table_name, operation, record_id, old_value, new_value)
        VALUES (seq_audit_log_id2.NEXTVAL, 'ACCOUNTS2', 'UPDATE', :NEW.account_id,
                TO_CHAR(:OLD.balance), TO_CHAR(:NEW.balance));
    ELSIF DELETING THEN
        INSERT INTO audit_log2 (log_id, table_name, operation, record_id, old_value, new_value)
        VALUES (seq_audit_log_id2.NEXTVAL, 'ACCOUNTS2', 'DELETE', :OLD.account_id,
                TO_CHAR(:OLD.balance), NULL);
    END IF;
END trg_audit_accounts2;
/

-- TEST 1: UPDATE - should log an UPDATE row
UPDATE accounts2 SET balance = balance + 100 WHERE account_id = 1;
COMMIT;

SELECT * FROM audit_log2 ORDER BY log_id DESC;

-- TEST 2: INSERT - should log an INSERT row
INSERT INTO accounts2 (account_id, customer_id, branch_id, account_type, balance, status)
VALUES (seq_account_id2.NEXTVAL, 1, 1, 'CHECKING', 1000, 'ACTIVE');
COMMIT;

SELECT * FROM audit_log2 ORDER BY log_id DESC;

-- TEST 3: DELETE - remove the test account created above and confirm the
-- DELETE is logged. FIX: the original draft matched by account_type/balance/
-- status, which is unsafe (could match unrelated rows with the same values).
-- This version targets the exact row via account_id, using MAX(account_id)
-- since it was the most recently inserted row via the sequence.
DELETE FROM accounts2
WHERE account_id = (SELECT MAX(account_id) FROM accounts2
                     WHERE account_type = 'CHECKING' AND balance = 1000 AND status = 'ACTIVE');
COMMIT;

SELECT * FROM audit_log2 ORDER BY log_id DESC;


-- =============================================================================
-- TRIGGER 2: trg_default_txn_description
-- Row-level BEFORE INSERT trigger - if the caller does not supply a
-- description, auto-generates one from the transaction_type so that
-- transactions2 never ends up with an unexplained blank description.
-- =============================================================================
CREATE OR REPLACE TRIGGER trg_default_txn_description
BEFORE INSERT ON transactions2
FOR EACH ROW
BEGIN
    IF :NEW.description IS NULL THEN
        :NEW.description := 'Auto-generated: ' || :NEW.transaction_type || ' transaction';
    END IF;
END trg_default_txn_description;
/

-- TEST: insert a transaction without a description
INSERT INTO transactions2 (transaction_id, account_id, transaction_type, amount, description)
VALUES (seq_transaction_id2.NEXTVAL, 1, 'DEPOSIT', 250, NULL);
COMMIT;

-- VERIFY: the trigger should have filled in the description
SELECT transaction_id, account_id, transaction_type, amount, transaction_date, description
FROM transactions2
WHERE description = 'Auto-generated: DEPOSIT transaction';

-- =============================================================================
-- END OF MODULE 08
-- End of Bank Loan & Transaction Processing System - PL/SQL Portfolio.
-- =============================================================================
