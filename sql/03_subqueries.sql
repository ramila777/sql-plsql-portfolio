-- 03_subqueries.sql
-- Layered business questions using subqueries and inline aggregations

-- Note: Credit/Loan balances are negative, so SUM(balance) is a net position (assets minus liabilities).
-- Customers whose total balance > 5000
SELECT customer_id, total_balance
FROM (
    SELECT customer_id, SUM(balance) AS total_balance
    FROM accounts
    GROUP BY customer_id
)
WHERE total_balance > 5000
ORDER BY total_balance DESC;

-- Branches with average balance above overall average
SELECT branch_id,
       ROUND(AVG(balance), 2) AS avg_balance
FROM accounts
GROUP BY branch_id
HAVING AVG(balance) > (SELECT AVG(balance) FROM accounts)
ORDER BY avg_balance DESC;

-- Customers who hold at least one Loan account
SELECT c.customer_id, c.customer_name
FROM customers c
WHERE c.customer_id IN (
    SELECT customer_id
    FROM accounts
    WHERE account_type = 'Loan'
);
