-- 02_data_quality_and_cleaning.sql
-- Identify missing values and standardize phone numbers

-- 1. Find rows with any NULL values
SELECT 'customers' AS table_name, customer_id AS id, 'birth_date or phone' AS issue
FROM customers
WHERE birth_date IS NULL OR phone_number IS NULL
UNION ALL
SELECT 'accounts', account_id, 'balance'
FROM accounts
WHERE balance IS NULL
UNION ALL
SELECT 'transactions', transaction_id, 'transaction_type'
FROM transactions
WHERE transaction_type IS NULL;

-- 2. Phone number standardization
-- Goal: convert all formats to +1XXXXXXXXXX safely
SELECT
    customer_id,
    customer_name,
    phone_number AS original_phone,
    CASE
        WHEN phone_number IS NULL THEN NULL
        WHEN LENGTH(REGEXP_REPLACE(phone_number, '[^0-9]', '')) >= 10 THEN
            '+1' || SUBSTR(REGEXP_REPLACE(phone_number, '[^0-9]', ''), -10)
        ELSE 'INVALID_PHONE'
    END AS cleaned_phone
FROM customers;

-- Optional: permanent fix
/*
UPDATE customers
SET phone_number = '+1' || SUBSTR(REGEXP_REPLACE(phone_number, '[^0-9]', ''), -10)
WHERE phone_number IS NOT NULL AND LENGTH(REGEXP_REPLACE(phone_number, '[^0-9]', '')) >= 10;
COMMIT;
*/
