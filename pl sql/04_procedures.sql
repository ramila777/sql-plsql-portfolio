/*
===============================================================================
 MODULE 04: PROCEDURES
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : IN / OUT / IN OUT parameter examples, plus a real loan approval
           workflow procedure. Each procedure is followed by a test block.
 Note    : Procedures cannot be called from SELECT/DUAL - they are tested
           with anonymous PL/SQL blocks using DBMS_OUTPUT.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- PROCEDURE 1: sp_get_account_summary
-- Demonstrates IN and OUT parameters - looks up an account and returns
-- its balance and status.
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_get_account_summary (
    p_account_id IN  accounts2.account_id%TYPE,
    p_balance    OUT accounts2.balance%TYPE,
    p_status     OUT accounts2.status%TYPE
)
IS
BEGIN
    SELECT balance, status
    INTO p_balance, p_status
    FROM accounts2
    WHERE account_id = p_account_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_balance := NULL;
        p_status  := 'NOT FOUND';
END sp_get_account_summary;
/

-- TEST: call with an existing account, then a non-existing one
DECLARE
    v_balance accounts2.balance%TYPE;
    v_status  accounts2.status%TYPE;
BEGIN
    sp_get_account_summary(9, v_balance, v_status);
    DBMS_OUTPUT.PUT_LINE('Account 9  -> balance: ' || v_balance || ', status: ' || v_status);

    sp_get_account_summary(999, v_balance, v_status);
    DBMS_OUTPUT.PUT_LINE('Account 999 -> balance: ' || v_balance || ', status: ' || v_status);
END;
/


-- =============================================================================
-- PROCEDURE 2: sp_cap_withdrawal
-- Demonstrates IN OUT - the requested withdrawal amount is passed in, and if
-- it exceeds the account's balance, the procedure lowers it to the max
-- allowed amount and returns that adjusted value in the same parameter.
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_cap_withdrawal (
    p_account_id IN     accounts2.account_id%TYPE,
    p_amount     IN OUT NUMBER
)
IS
    v_balance accounts2.balance%TYPE;
BEGIN
    SELECT balance INTO v_balance FROM accounts2 WHERE account_id = p_account_id;

    IF p_amount > NVL(v_balance, 0) THEN
        p_amount := NVL(v_balance, 0); -- cap to whatever is available
    END IF;
END sp_cap_withdrawal;
/

-- TEST: request a withdrawal larger than the account balance
DECLARE
    v_requested NUMBER := 999999; -- account 3 does not have this much
BEGIN
    DBMS_OUTPUT.PUT_LINE('Requested withdrawal: ' || v_requested);
    sp_cap_withdrawal(3, v_requested);
    DBMS_OUTPUT.PUT_LINE('Actual withdrawal allowed: ' || v_requested);
END;
/


-- =============================================================================
-- PROCEDURE 3: sp_approve_loan
-- Real workflow: approves or rejects a PENDING loan based on a simple
-- business rule (loans over 20,000 require manual review -> rejected here
-- for portfolio simplicity), and returns the outcome via an OUT parameter.
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_approve_loan (
    p_loan_id IN  loans2.loan_id%TYPE,
    p_result  OUT VARCHAR2
)
IS
    v_status      loans2.status%TYPE;
    v_loan_amount loans2.loan_amount%TYPE;
BEGIN
    SELECT status, loan_amount INTO v_status, v_loan_amount
    FROM loans2
    WHERE loan_id = p_loan_id;

    IF v_status != 'PENDING' THEN
        p_result := 'ALREADY PROCESSED (current status: ' || v_status || ')';
        RETURN;
    END IF;

    IF v_loan_amount > 20000 THEN
        UPDATE loans2
        SET status = 'REJECTED', approval_date = NULL
        WHERE loan_id = p_loan_id;
        p_result := 'REJECTED (amount exceeds 20,000 auto-approval limit)';
    ELSE
        UPDATE loans2
        SET status = 'APPROVED', approval_date = SYSDATE
        WHERE loan_id = p_loan_id;
        p_result := 'APPROVED';
    END IF;

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_result := 'LOAN NOT FOUND';
END sp_approve_loan;
/

-- TEST: approve loan 2 (PENDING, 3000 - should be approved)
DECLARE
    v_result VARCHAR2(100);
BEGIN
    sp_approve_loan(2, v_result);
    DBMS_OUTPUT.PUT_LINE('Loan 2 result: ' || v_result);
END;
/

-- TEST: try loan 10 (PENDING, 15000 - should be approved) then run again
-- to see the "already processed" branch
DECLARE
    v_result VARCHAR2(100);
BEGIN
    sp_approve_loan(10, v_result);
    DBMS_OUTPUT.PUT_LINE('Loan 10 first call : ' || v_result);

    sp_approve_loan(10, v_result);
    DBMS_OUTPUT.PUT_LINE('Loan 10 second call: ' || v_result);
END;
/

-- VERIFY: check the updated loans
SELECT loan_id, status, approval_date FROM loans2 WHERE loan_id IN (2, 10);

-- =============================================================================
-- END OF MODULE 04
-- Next module (05 - Exception Handling) formalizes error handling for cases
-- like NO_DATA_FOUND that we already saw here.
-- =============================================================================
