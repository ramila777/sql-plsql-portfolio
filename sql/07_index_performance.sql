-- 07_index_performance.sql
-- Oracle SQL Analytics Portfolio Project
-- Cost-Based Optimizer index performance demo (CTAS + 50k rows + EXPLAIN PLAN)


-- 1. CTAS: create isolated copy
CREATE TABLE transactions_test AS
SELECT * FROM transactions;

-- 2. Populate 50,000 rows
BEGIN
    FOR i IN 1..50000 LOOP
        INSERT INTO transactions_test (transaction_id, account_id, transaction_date, amount, transaction_type)
        VALUES (
            20000 + i,
            500 + MOD(i, 5000),
            TO_DATE('01-01-2024','DD-MM-YYYY') + MOD(i, 365),
            ROUND(DBMS_RANDOM.VALUE(-2000, 3000), 2),
            CASE WHEN MOD(i, 2) = 0 THEN 'Deposit' ELSE 'Withdrawal' END
        );
    END LOOP;
    COMMIT;
END;
/

-- 3. Refresh CBO stats
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'TRANSACTIONS_TEST');

-- 4. EXPLAIN PLAN BEFORE index
EXPLAIN PLAN FOR
SELECT * FROM transactions_test WHERE account_id = 505;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- 5. Create index
CREATE INDEX idx_trans_test_acc_id ON transactions_test(account_id);

-- 6. EXPLAIN PLAN AFTER index
EXPLAIN PLAN FOR
SELECT * FROM transactions_test WHERE account_id = 505;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Observed (account_id = 505, 50,000 rows):
--   BEFORE index -> TABLE ACCESS FULL                 (Cost 103)
--   AFTER index  -> INDEX RANGE SCAN on IDX_TRANS_TEST_ACC_ID (Cost 12)
-- account_id has ~5000 distinct values, so the filter is highly selective
-- and the optimizer prefers the index over a full table scan.

-- Cleanup (optional)
-- DROP TABLE transactions_test PURGE;
