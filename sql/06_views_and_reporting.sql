-- 06_views_and_reporting.sql
-- Oracle SQL Analytics Portfolio Project
-- Reusable VIEW and MATERIALIZED VIEW for reporting

-- Live reporting view
CREATE OR REPLACE VIEW v_customer_account_summary AS
SELECT c.customer_name,
       c.customer_city,
       a.account_type,
       a.balance,
       b.branch_name
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
JOIN branches b ON a.branch_id = b.branch_id;

-- Test
SELECT * FROM v_customer_account_summary WHERE account_type = 'Savings';

-- Materialized view for branch performance
CREATE MATERIALIZED VIEW mv_branch_balance_summary
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT b.branch_name,
       b.city,
       COUNT(a.account_id) AS total_accounts,
       SUM(a.balance) AS total_balance
FROM branches b
JOIN accounts a ON b.branch_id = a.branch_id
GROUP BY b.branch_name, b.city;

-- Test
SELECT * FROM mv_branch_balance_summary ORDER BY total_balance DESC;


-- Manual refresh (complete) of the materialized view
EXEC DBMS_MVIEW.REFRESH('MV_BRANCH_BALANCE_SUMMARY', 'C');
