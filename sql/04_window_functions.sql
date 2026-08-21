-- 04_window_functions.sql
-- Analytical window functions (RANK, DENSE_RANK, LAG, Month-over-Month)

-- Rank accounts by balance (NULLS LAST)
SELECT account_id, customer_id, balance,
       RANK() OVER (ORDER BY balance DESC NULLS LAST) AS balance_rank,
       DENSE_RANK() OVER (ORDER BY balance DESC NULLS LAST) AS dense_balance_rank
FROM accounts
ORDER BY balance_rank;

-- Previous transaction amount + change (per account)
SELECT account_id,
       transaction_date,
       amount,
       LAG(amount) OVER (PARTITION BY account_id ORDER BY transaction_date) AS previous_amount,
       amount - LAG(amount) OVER (PARTITION BY account_id ORDER BY transaction_date) AS amount_change
FROM transactions
ORDER BY account_id, transaction_date;

-- Month-over-Month transaction volume
SELECT transaction_month,
       total_amount,
       NVL(LAG(total_amount) OVER (ORDER BY transaction_month), 0) AS prev_month_amount,
       total_amount - NVL(LAG(total_amount) OVER (ORDER BY transaction_month), 0) AS mom_change
FROM (
    SELECT TRUNC(transaction_date, 'MM') AS transaction_month,
           SUM(amount) AS total_amount
    FROM transactions
    WHERE amount IS NOT NULL
    GROUP BY TRUNC(transaction_date, 'MM')
)
ORDER BY transaction_month;
