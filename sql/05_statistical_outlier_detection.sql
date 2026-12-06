-- 05_statistical_outlier_detection.sql
-- Statistical methods for identifying transaction anomalies

-- Basic stats (sample vs population standard deviation)
SELECT ROUND(AVG(amount), 2)         AS avg_amount,
       ROUND(STDDEV_SAMP(amount), 2) AS sd_sample,
       ROUND(STDDEV_POP(amount), 2)  AS sd_population
FROM transactions;

-- Z-score outliers (|z| > 2)
SELECT transaction_id, amount, z_score
FROM (
    SELECT transaction_id,
           amount,
           ROUND((amount - AVG(amount) OVER ()) / NULLIF(STDDEV(amount) OVER (), 0), 2) AS z_score
    FROM transactions
)
WHERE ABS(z_score) > 2
ORDER BY ABS(z_score) DESC;

-- IQR method bounds
SELECT
    q1, q3,
    (q3 - q1) AS iqr,
    q1 - 1.5 * (q3 - q1) AS lower_bound,
    q3 + 1.5 * (q3 - q1) AS upper_bound
FROM (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY amount) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY amount) AS q3
    FROM transactions
);

-- Flag IQR outliers
SELECT t.transaction_id, t.amount
FROM transactions t
CROSS JOIN (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY amount) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY amount) AS q3
    FROM transactions
) s
WHERE t.amount < s.q1 - 1.5 * (s.q3 - s.q1)
   OR t.amount > s.q3 + 1.5 * (s.q3 - s.q1);
