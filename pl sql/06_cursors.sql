/*
===============================================================================
 MODULE 06: CURSORS
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Explicit cursor, parameterized cursor, and FOR UPDATE / WHERE
           CURRENT OF. Each block is followed by a verification query.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- PART 1: EXPLICIT CURSOR
-- Manually OPEN, FETCH (in a loop), and CLOSE - lists all PENDING loans.
-- =============================================================================
DECLARE
    CURSOR c_pending_loans IS
        SELECT loan_id, customer_id, loan_amount
        FROM loans2
        WHERE status = 'PENDING';

    v_loan_id     loans2.loan_id%TYPE;
    v_customer_id loans2.customer_id%TYPE;
    v_amount      loans2.loan_amount%TYPE;
BEGIN
    OPEN c_pending_loans;
    LOOP
        FETCH c_pending_loans INTO v_loan_id, v_customer_id, v_amount;
        EXIT WHEN c_pending_loans%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE('Pending loan ' || v_loan_id || ' - customer ' ||
                              v_customer_id || ' - amount ' || v_amount);
    END LOOP;
    CLOSE c_pending_loans;
END;
/

-- VERIFY: same result set via plain SQL
SELECT loan_id, customer_id, loan_amount FROM loans2 WHERE status = 'PENDING';


-- =============================================================================
-- PART 2: PARAMETERIZED CURSOR
-- Same cursor definition can be reused for different branch IDs.
-- =============================================================================
DECLARE
    CURSOR c_accounts_by_branch (p_branch_id branches2.branch_id%TYPE) IS
        SELECT account_id, account_type, balance
        FROM accounts2
        WHERE branch_id = p_branch_id;

    v_account_id   accounts2.account_id%TYPE;
    v_account_type accounts2.account_type%TYPE;
    v_balance      accounts2.balance%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- Accounts at branch 1 ---');
    OPEN c_accounts_by_branch(1);
    LOOP
        FETCH c_accounts_by_branch INTO v_account_id, v_account_type, v_balance;
        EXIT WHEN c_accounts_by_branch%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_account_id || ' - ' || v_account_type || ' - ' || v_balance);
    END LOOP;
    CLOSE c_accounts_by_branch;

    DBMS_OUTPUT.PUT_LINE('--- Accounts at branch 3 ---');
    OPEN c_accounts_by_branch(3);
    LOOP
        FETCH c_accounts_by_branch INTO v_account_id, v_account_type, v_balance;
        EXIT WHEN c_accounts_by_branch%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_account_id || ' - ' || v_account_type || ' - ' || v_balance);
    END LOOP;
    CLOSE c_accounts_by_branch;
END;
/

-- VERIFY: same data via plain SQL
SELECT branch_id, account_id, account_type, balance
FROM accounts2
WHERE branch_id IN (1, 3)
ORDER BY branch_id, account_id;


-- =============================================================================
-- PART 3: FOR UPDATE / WHERE CURRENT OF
-- Locks the fetched rows so no other session can change them until commit,
-- and updates exactly the row currently being processed - no extra WHERE
-- clause or account_id needed.
-- Business rule: credit 1% monthly interest to every ACTIVE savings account.
-- NOTE: this block is NOT idempotent - running it multiple times will keep
-- adding another 1% interest each time (compounding), which is expected
-- behavior for a monthly interest run, but worth knowing before re-running
-- it repeatedly just to re-test the demo.
-- =============================================================================
DECLARE
    CURSOR c_savings_accounts IS
        SELECT account_id, balance
        FROM accounts2
        WHERE account_type = 'SAVINGS' AND status = 'ACTIVE'
        FOR UPDATE OF balance;

    v_interest NUMBER;
BEGIN
    FOR rec IN c_savings_accounts LOOP
        v_interest := NVL(rec.balance, 0) * 0.01;

        UPDATE accounts2
        SET balance = NVL(balance, 0) + v_interest
        WHERE CURRENT OF c_savings_accounts;

        DBMS_OUTPUT.PUT_LINE('Account ' || rec.account_id || ': credited interest ' ||
                              ROUND(v_interest, 2));
    END LOOP;

    COMMIT;
END;
/

-- VERIFY: check the updated balances for SAVINGS accounts
SELECT account_id, account_type, status, balance
FROM accounts2
WHERE account_type = 'SAVINGS'
ORDER BY account_id;

-- =============================================================================
-- END OF MODULE 06
-- Next module (07 - Packages) groups related logic (like fn_acc_tier)
-- into a single named package with overloading.
-- =============================================================================
