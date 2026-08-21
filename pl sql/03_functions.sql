/*
===============================================================================
 MODULE 03: FUNCTIONS
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Three standalone functions used across the rest of the project.
           Each function is followed immediately by a test call.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- FUNCTION 1: fn_acc_tier
-- Classifies an account by balance into a tier label.
-- =============================================================================
CREATE OR REPLACE FUNCTION fn_acc_tier(p_balance IN accounts2.balance%TYPE)
RETURN VARCHAR2
IS
    v_tier VARCHAR2(50);
BEGIN
    IF p_balance IS NULL THEN
        RETURN 'UNKNOWN';
    ELSIF p_balance >= 50000 THEN
        v_tier := 'PLATINUM';
    ELSIF p_balance >= 20000 THEN
        v_tier := 'GOLD';
    ELSIF p_balance >= 5000 THEN
        v_tier := 'SILVER';
    ELSE
        v_tier := 'STANDARD';
    END IF;
    RETURN v_tier;
END fn_acc_tier;
/

-- TEST: call directly from DUAL with different balances
SELECT fn_acc_tier(47250) AS tier_47250 FROM dual;
SELECT fn_acc_tier(800)   AS tier_800   FROM dual;
SELECT fn_acc_tier(NULL)  AS tier_null  FROM dual;

-- TEST: call using real data from accounts2
SELECT account_id, balance, fn_acc_tier(balance) AS tier
FROM accounts2
ORDER BY account_id;


-- =============================================================================
-- FUNCTION 2: fn_monthly_installment
-- Calculates a simple monthly loan payment (flat interest method - simplified
-- for portfolio purposes, not a full amortization schedule).
-- =============================================================================
CREATE OR REPLACE FUNCTION fn_monthly_installment(
    p_loan_amount   IN loans2.loan_amount%TYPE,
    p_interest_rate IN loans2.interest_rate%TYPE,
    p_term_months   IN loans2.loan_term_months%TYPE
) RETURN NUMBER
IS
    v_total_interest NUMBER;
    v_total_payable  NUMBER;
    v_monthly        NUMBER;
BEGIN
    IF NVL(p_term_months, 0) <= 0 OR NVL(p_loan_amount, 0) <= 0 THEN
        RETURN 0;
    END IF;

    v_total_interest := p_loan_amount * (p_interest_rate / 100) * (p_term_months / 12);
    v_total_payable  := p_loan_amount + v_total_interest;
    v_monthly        := ROUND(v_total_payable / p_term_months, 2);
    RETURN v_monthly;
END fn_monthly_installment;
/

-- TEST: call directly from DUAL
SELECT fn_monthly_installment(10000, 12.5, 24) AS monthly_payment FROM dual;

-- TEST: call using real loan data
SELECT loan_id, loan_amount, interest_rate, loan_term_months,
       fn_monthly_installment(loan_amount, interest_rate, loan_term_months) AS monthly_payment
FROM loans2
ORDER BY loan_id;


-- =============================================================================
-- FUNCTION 3: fn_commission
-- Calculates a transaction commission fee. Larger transactions get a lower
-- percentage rate (a simple tiered-rate business rule).
-- Note on boundaries: tiers use ">" (strictly greater than), so an amount of
-- exactly 1000 or exactly 10000 falls into the LOWER tier, not the higher one.
-- =============================================================================
CREATE OR REPLACE FUNCTION fn_commission(
    p_transaction_amount IN transactions2.amount%TYPE
) RETURN NUMBER
IS
    v_rate NUMBER;
BEGIN
    IF NVL(p_transaction_amount, 0) <= 0 THEN
        RETURN 0;
    ELSIF p_transaction_amount > 10000 THEN
        v_rate := 0.005;
    ELSIF p_transaction_amount > 1000 THEN
        v_rate := 0.01;
    ELSE
        v_rate := 0.02;
    END IF;
    RETURN ROUND(p_transaction_amount * v_rate, 2);
END fn_commission;
/

-- TEST: call directly from DUAL with different amounts
SELECT fn_commission(500)   AS commission_500   FROM dual;
SELECT fn_commission(5000)  AS commission_5000  FROM dual;
SELECT fn_commission(15000) AS commission_15000 FROM dual;

-- TEST: call using real transaction data
SELECT transaction_id, amount, fn_commission(amount) AS commission
FROM transactions2
ORDER BY transaction_id;

-- =============================================================================
-- END OF MODULE 03
-- Next module (04 - Procedures) uses these functions inside real workflows.
-- =============================================================================
