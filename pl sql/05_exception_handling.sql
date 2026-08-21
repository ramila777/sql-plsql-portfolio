/*
===============================================================================
 MODULE 05: EXCEPTION HANDLING
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Predefined exceptions, a custom exception, and logging errors
           into error_log2. Each block is followed by a verification query.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- PART 1: PREDEFINED EXCEPTION - NO_DATA_FOUND
-- Raised automatically when a SELECT INTO finds zero rows.
-- =============================================================================
DECLARE
    v_name customers2.first_name%TYPE;
BEGIN
    SELECT first_name INTO v_name FROM customers2 WHERE customer_id = 9999; -- does not exist
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Caught NO_DATA_FOUND: customer 9999 does not exist.');
END;
/

-- =============================================================================
-- PART 2: PREDEFINED EXCEPTION - VALUE_ERROR
-- Raised automatically on invalid type conversion or size mismatch.
-- =============================================================================
DECLARE
    v_small_text VARCHAR2(3); -- too small to hold the text below
BEGIN
    v_small_text := 'This text is too long for the variable';
EXCEPTION
    WHEN VALUE_ERROR THEN
        DBMS_OUTPUT.PUT_LINE('Caught VALUE_ERROR: value does not fit into the variable.');
END;
/

-- =============================================================================
-- PART 3: CUSTOM EXCEPTION - e_invalid_amount
-- User-defined exception for a business rule the database itself does not
-- enforce (a transaction amount that is unusually large for a single entry).
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_validate_transaction_amount (
    p_amount IN transactions2.amount%TYPE
)
IS
    e_invalid_amount EXCEPTION;
    c_max_single_amount CONSTANT NUMBER := 50000;
BEGIN
    IF p_amount > c_max_single_amount THEN
        RAISE e_invalid_amount;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Amount ' || p_amount || ' is valid.');
EXCEPTION
    WHEN e_invalid_amount THEN
        DBMS_OUTPUT.PUT_LINE('Custom exception caught: amount ' || p_amount ||
                              ' exceeds the single-transaction limit of ' || c_max_single_amount || '.');
END sp_validate_transaction_amount;
/

-- TEST: one valid amount, one invalid amount
BEGIN
    sp_validate_transaction_amount(2000);
    sp_validate_transaction_amount(75000);
END;
/

-- =============================================================================
-- PART 4: RAISE_APPLICATION_ERROR
-- Stops execution immediately with a custom error code (-20000 to -20999)
-- and message, visible to the calling application.
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_open_account_check (
    p_customer_id IN customers2.customer_id%TYPE
)
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM customers2 WHERE customer_id = p_customer_id;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Cannot open account: customer ' || p_customer_id || ' does not exist.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Customer ' || p_customer_id || ' exists - account can be opened.');
END sp_open_account_check;
/

-- TEST: call with an invalid customer and catch the raised error
BEGIN
    sp_open_account_check(9999);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Caught error ' || SQLCODE || ': ' || SQLERRM);
END;
/

-- =============================================================================
-- PART 5: LOGGING ERRORS INTO error_log2
-- Combines exception handling with the error_log2 table created in Module 01,
-- so failures are recorded for later review instead of only printed.
-- =============================================================================
CREATE OR REPLACE PROCEDURE sp_process_loan_payment (
    p_loan_id IN loan_payments2.loan_id%TYPE,
    p_amount  IN loan_payments2.payment_amount%TYPE
)
IS
    v_error_code    NUMBER;
    v_error_message VARCHAR2(4000);
BEGIN
    IF p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Payment amount must be positive.');
    END IF;

    INSERT INTO loan_payments2 (payment_id, loan_id, payment_amount, status)
    VALUES (seq_payment_id2.NEXTVAL, p_loan_id, p_amount, 'PAID');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Payment of ' || p_amount || ' recorded for loan ' || p_loan_id || '.');
EXCEPTION
    WHEN OTHERS THEN
        v_error_code    := SQLCODE;
        v_error_message := SQLERRM;

        INSERT INTO error_log2 (error_id, module_name, error_code, error_message, additional_info)
        VALUES (seq_error_log_id2.NEXTVAL, 'sp_process_loan_payment', v_error_code, v_error_message,
                'loan_id=' || p_loan_id || ', amount=' || p_amount);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Error logged into error_log2 for loan ' || p_loan_id || '.');
END sp_process_loan_payment;
/

-- TEST: one valid payment, one invalid (negative) payment
BEGIN
    sp_process_loan_payment(1, 300);
    sp_process_loan_payment(1, -50); -- triggers the exception branch
END;
/

-- VERIFY: confirm the error was written to error_log2
SELECT error_id, module_name, error_code, error_message, additional_info
FROM error_log2
ORDER BY error_id;

-- =============================================================================
-- END OF MODULE 05
-- Next module (06 - Cursors) uses explicit cursors, some with parameters
-- and row-level locking (FOR UPDATE).
-- =============================================================================
