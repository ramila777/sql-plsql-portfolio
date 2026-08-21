/*
===============================================================================
 MODULE 02: PL/SQL FUNDAMENTALS
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Covers core PL/SQL building blocks — block structure, variables,
           %TYPE / %ROWTYPE, control flow, and transaction control —
           using the schema created in Module 01 (tables ending in "2").
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;
-- FIX: disables substitution-variable prompting so the "&" character in the
-- literal text below (and anywhere else in this script) is NOT interpreted
-- as a SQL*Plus/SQL Developer bind/substitution variable.
SET DEFINE OFF;

-- =============================================================================
-- SECTION 1: PL/SQL BLOCK STRUCTURE
-- Every PL/SQL block has three parts:
--   DECLARE   (optional) — variables, constants, cursors, types
--   BEGIN     (mandatory) — executable statements
--   EXCEPTION (optional) — error handling
--   END;      (mandatory)
-- =============================================================================

-- 1.1 Minimal block (no DECLARE section needed if nothing is declared)
BEGIN
    DBMS_OUTPUT.PUT_LINE('Bank Loan & Transaction Processing System — PL/SQL Portfolio');
END;
/

-- 1.2 Full structure with all four sections
DECLARE
    v_message VARCHAR2(100);
    v_result  NUMBER;
BEGIN
    v_message := 'This block has a DECLARE and an EXCEPTION section.';
    DBMS_OUTPUT.PUT_LINE(v_message);

    -- Division by zero assigned to variable first
    v_result := 10 / 0;
EXCEPTION
    WHEN ZERO_DIVIDE THEN
        DBMS_OUTPUT.PUT_LINE('Caught error: division by zero is not allowed.');
END;
/
-- =============================================================================
-- SECTION 2: VARIABLES AND CONSTANTS
-- =============================================================================

-- 2.1 Basic variable declaration and assignment
DECLARE
    v_customer_name  VARCHAR2(100);      -- uninitialized, defaults to NULL
    v_balance        NUMBER(15,2) := 0;  -- initialized with :=
    v_status         VARCHAR2(10) := 'ACTIVE';
    v_today          DATE := SYSDATE;
BEGIN
    v_customer_name := 'Aysel Mammadova';
    v_balance := v_balance + 5400.00;

    DBMS_OUTPUT.PUT_LINE('Customer: ' || v_customer_name);
    DBMS_OUTPUT.PUT_LINE('Balance : ' || v_balance);
    DBMS_OUTPUT.PUT_LINE('Today   : ' || TO_CHAR(v_today, 'DD.MM.YYYY'));

    IF v_status = 'ACTIVE' THEN
        DBMS_OUTPUT.PUT_LINE('Account status: ACTIVE');
    END IF;
END;
/


-- =============================================================================
-- SECTION 3: %TYPE AND %ROWTYPE
-- Anchoring variables to column/row types keeps code in sync with the schema —
-- if a column's data type changes later, these variables adapt automatically.
-- =============================================================================

-- 3.1 %TYPE — declare a variable with the exact type of a table column
DECLARE
    v_first_name  customers2.first_name%TYPE;
    v_balance     accounts2.balance%TYPE;
BEGIN
    SELECT first_name INTO v_first_name FROM customers2 WHERE customer_id = 1;
    SELECT balance    INTO v_balance    FROM accounts2  WHERE account_id  = 1;

    DBMS_OUTPUT.PUT_LINE('Customer 1 first name: ' || v_first_name);
    DBMS_OUTPUT.PUT_LINE('Account 1 balance    : ' || v_balance);
END;
/

-- 3.2 %ROWTYPE — declare a variable that holds an entire row (one field per column)
DECLARE
    v_customer  customers2%ROWTYPE;
BEGIN
    SELECT * INTO v_customer FROM customers2 WHERE customer_id = 3;

    DBMS_OUTPUT.PUT_LINE('--- Customer record (via %ROWTYPE) ---');
    DBMS_OUTPUT.PUT_LINE('ID    : ' || v_customer.customer_id);
    DBMS_OUTPUT.PUT_LINE('Name  : ' || v_customer.first_name || ' ' || v_customer.last_name);
    DBMS_OUTPUT.PUT_LINE('Email : ' || NVL(v_customer.email, '(not provided)'));
    DBMS_OUTPUT.PUT_LINE('Phone : ' || NVL(v_customer.phone, '(not provided)'));
END;
/

-- 3.3 %TYPE with a NULL value — shows why NVL matters when a column allows NULL
-- (account 14 was inserted in Module 01 with balance = NULL, "not yet funded")
DECLARE
    v_balance accounts2.balance%TYPE;
BEGIN
    SELECT balance INTO v_balance FROM accounts2 WHERE account_id = 14;

    DBMS_OUTPUT.PUT_LINE('Raw balance (NULL)      : ' || v_balance);
    DBMS_OUTPUT.PUT_LINE('Balance via NVL default : ' || NVL(v_balance, 0));

    IF v_balance IS NULL THEN
        DBMS_OUTPUT.PUT_LINE('Note: NULL means "unknown/not yet set" - never equal to 0 with "=".');
    END IF;
END;
/

-- =============================================================================
-- SECTION 4: CONTROL FLOW — IF / ELSIF / CASE
-- =============================================================================

-- 4.1 IF / ELSIF / ELSE — classify an account by balance
DECLARE
    v_balance accounts2.balance%TYPE;
    v_tier    VARCHAR2(20);
BEGIN
    SELECT balance INTO v_balance FROM accounts2 WHERE account_id = 9; -- BUSINESS acc, 47250

    IF v_balance >= 50000 THEN
        v_tier := 'PLATINUM';
    ELSIF v_balance >= 20000 THEN
        v_tier := 'GOLD';
    ELSIF v_balance >= 5000 THEN
        v_tier := 'SILVER';
    ELSE
        v_tier := 'STANDARD';
    END IF;

    DBMS_OUTPUT.PUT_LINE('Account 9 balance ' || v_balance || ' -> Tier: ' || v_tier);
END;
/

-- 4.2 Simple CASE — matches an expression against fixed values
DECLARE
    v_status  accounts2.status%TYPE;
    v_label   VARCHAR2(50);
BEGIN
    SELECT status INTO v_status FROM accounts2 WHERE account_id = 5; -- FROZEN

    CASE v_status
        WHEN 'ACTIVE' THEN v_label := 'Account is operational.';
        WHEN 'FROZEN' THEN v_label := 'Account is temporarily blocked.';
        WHEN 'CLOSED' THEN v_label := 'Account is permanently closed.';
        ELSE v_label := 'Unknown status.';
    END CASE;

    DBMS_OUTPUT.PUT_LINE('Account 5 status (' || v_status || '): ' || v_label);
END;
/

 --SECTION 5: LOOPS
-- =============================================================================
 
-- 5.1 Basic LOOP with EXIT WHEN — print numbers 1 to 5
DECLARE
    v_counter NUMBER := 1;
BEGIN
    LOOP
        DBMS_OUTPUT.PUT_LINE('Basic LOOP counter: ' || v_counter);
        v_counter := v_counter + 1;
        EXIT WHEN v_counter > 5;
    END LOOP;
END;
/
 
-- 5.2 FOR LOOP (numeric range) — simplest way to iterate a known range
BEGIN
    FOR i IN 1..5 LOOP
        DBMS_OUTPUT.PUT_LINE('FOR LOOP iteration: ' || i);
    END LOOP;
 
    -- REVERSE keyword iterates the range backwards
    FOR i IN REVERSE 1..3 LOOP
        DBMS_OUTPUT.PUT_LINE('Reverse iteration: ' || i);
    END LOOP;
END;
/
 
-- =============================================================================
-- SECTION 6: TRANSACTION CONTROL — COMMIT, ROLLBACK, SAVEPOINT
-- These statements control when changes become permanent, and allow
-- partial undo within a single session.
-- =============================================================================
 
-- 6.1 COMMIT — makes changes permanent
BEGIN
    UPDATE accounts2 SET balance = balance + 50 WHERE account_id = 3;
    COMMIT; -- change is now permanent and visible to other sessions
    DBMS_OUTPUT.PUT_LINE('Deposited 50 into account 3 and committed.');
END;
/
 
-- 6.2 ROLLBACK — undoes all uncommitted changes in the current transaction
DECLARE
    v_balance accounts2.balance%TYPE;
BEGIN
    SELECT balance INTO v_balance FROM accounts2 WHERE account_id = 3;
    DBMS_OUTPUT.PUT_LINE('Balance before mistake: ' || v_balance);
 
    UPDATE accounts2 SET balance = balance - 500 WHERE account_id = 3; -- mistake!
    DBMS_OUTPUT.PUT_LINE('Applied an incorrect withdrawal — rolling back...');
    ROLLBACK; -- undoes the incorrect update above
 
    SELECT balance INTO v_balance FROM accounts2 WHERE account_id = 3;
    DBMS_OUTPUT.PUT_LINE('Balance after rollback: ' || v_balance || ' (unchanged, as expected)');
END;
/
 
-- 6.3 SAVEPOINT — roll back to a specific point without undoing everything
-- Business rule demonstrated here is enforced at the APPLICATION level
-- (not by a database CHECK constraint) — a single withdrawal above a policy
-- limit should be blocked while keeping any earlier, valid change in the
-- same transaction.
DECLARE
    v_single_txn_limit CONSTANT NUMBER := 3000; -- bank policy, not a DB constraint
    v_withdrawal        NUMBER := 5000;
    v_balance_before    accounts2.balance%TYPE;
    v_balance_after     accounts2.balance%TYPE;
BEGIN
    SELECT balance INTO v_balance_before FROM accounts2 WHERE account_id = 9; -- high-balance account
 
    UPDATE accounts2 SET balance = balance + 200 WHERE account_id = 9;
    SAVEPOINT after_deposit;                       -- checkpoint #1
 
    UPDATE accounts2 SET balance = balance - v_withdrawal WHERE account_id = 9;
    SAVEPOINT after_withdrawal;                    -- checkpoint #2
 
    -- Business rule check: single withdrawal exceeds the allowed policy limit
    IF v_withdrawal > v_single_txn_limit THEN
        ROLLBACK TO after_deposit; -- undo only the withdrawal, keep the deposit
        DBMS_OUTPUT.PUT_LINE('Withdrawal rejected (exceeds single-transaction limit of '
                              || v_single_txn_limit || '). Deposit kept.');
    END IF;
 
    COMMIT;
 
    SELECT balance INTO v_balance_after FROM accounts2 WHERE account_id = 9;
    DBMS_OUTPUT.PUT_LINE('Balance before: ' || v_balance_before || ', after: ' || v_balance_after);
END;
/
 
-- =============================================================================
-- END OF MODULE 02
-- Next module (03 - Functions) builds on these fundamentals to create
-- reusable, named PL/SQL program units.
-- =============================================================================
