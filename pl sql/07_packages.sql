/*
===============================================================================
 MODULE 07: PACKAGES
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : A simple package with an overloaded function (same name, different
           parameter types) and a procedure. Tested via DUAL and anonymous
           blocks after the package body.
 Author  : Ramila
===============================================================================
*/

SET SERVEROUTPUT ON;

-- =============================================================================
-- PACKAGE SPECIFICATION
-- Declares what is visible to code outside the package.
-- =============================================================================
CREATE OR REPLACE PACKAGE pkg_bank_utils IS

    -- Overload 1: classify a tier directly from a balance
    FUNCTION get_tier (p_balance IN accounts2.balance%TYPE) RETURN VARCHAR2;

    -- Overload 2: classify a tier by looking up a customer's national ID
    -- (different parameter type -> Oracle can tell the two apart)
    FUNCTION get_tier (p_national_id IN customers2.national_id%TYPE) RETURN VARCHAR2;

    -- Procedure: prints a short summary line for a customer's total balance
    PROCEDURE print_customer_summary (p_national_id IN customers2.national_id%TYPE);

END pkg_bank_utils;
/

-- =============================================================================
-- PACKAGE BODY
-- Implements the logic declared in the specification.
-- =============================================================================
CREATE OR REPLACE PACKAGE BODY pkg_bank_utils IS

    -- Implementation of overload 1
    FUNCTION get_tier (p_balance IN accounts2.balance%TYPE) RETURN VARCHAR2
    IS
    BEGIN
        IF p_balance IS NULL THEN
            RETURN 'UNKNOWN';
        ELSIF p_balance >= 50000 THEN
            RETURN 'PLATINUM';
        ELSIF p_balance >= 20000 THEN
            RETURN 'GOLD';
        ELSIF p_balance >= 5000 THEN
            RETURN 'SILVER';
        ELSE
            RETURN 'STANDARD';
        END IF;
    END get_tier;

    -- Implementation of overload 2
    FUNCTION get_tier (p_national_id IN customers2.national_id%TYPE) RETURN VARCHAR2
    IS
        v_total_balance NUMBER;
    BEGIN
        SELECT NVL(SUM(a.balance), 0)
        INTO v_total_balance
        FROM accounts2 a
        JOIN customers2 c ON c.customer_id = a.customer_id
        WHERE c.national_id = p_national_id;

        RETURN get_tier(v_total_balance); -- reuses overload 1
    END get_tier;

    PROCEDURE print_customer_summary (p_national_id IN customers2.national_id%TYPE)
    IS
        v_name VARCHAR2(100);
    BEGIN
        SELECT first_name || ' ' || last_name INTO v_name
        FROM customers2
        WHERE national_id = p_national_id;

        DBMS_OUTPUT.PUT_LINE(v_name || ' (' || p_national_id || ') -> tier: ' ||
                              get_tier(p_national_id));
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('No customer found with national ID ' || p_national_id);
    END print_customer_summary;

END pkg_bank_utils;
/

-- =============================================================================
-- TEST 1: call overload 1 (by balance) directly from DUAL
-- =============================================================================
SELECT pkg_bank_utils.get_tier(47250) AS tier_by_balance FROM dual;

-- =============================================================================
-- TEST 2: call overload 2 (by national_id) directly from DUAL
-- =============================================================================
SELECT pkg_bank_utils.get_tier('AZE1234567') AS tier_by_national_id FROM dual;

-- =============================================================================
-- TEST 3: call the procedure from an anonymous block
-- =============================================================================
BEGIN
    pkg_bank_utils.print_customer_summary('AZE1234567');
    pkg_bank_utils.print_customer_summary('AZE9999999'); -- does not exist
END;
/

-- =============================================================================
-- END OF MODULE 07
-- Next module (08 - Triggers) automatically reacts to DML events on the
-- tables, using audit_log2 created in Module 01.
-- =============================================================================
