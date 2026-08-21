-- 01_schema_and_data.sql
-- Oracle SQL Analytics Portfolio Project
-- Schema design with intentional data quality issues (NULLs + inconsistent phone formats)
-- Includes CHECK constraints on categorical columns (account_type, transaction_type)

CREATE TABLE customers (
    customer_id       NUMBER PRIMARY KEY,
    customer_name     VARCHAR2(30),
    birth_date        DATE,
    customer_city     VARCHAR2(40),
    registration_date DATE,
    phone_number      VARCHAR2(20)
);

CREATE TABLE branches (
    branch_id   NUMBER PRIMARY KEY,
    branch_name VARCHAR2(30),
    city        VARCHAR2(40)
);

CREATE TABLE accounts (
    account_id   NUMBER PRIMARY KEY,
    customer_id  NUMBER,
    branch_id    NUMBER,
    account_type VARCHAR2(20) CHECK (account_type IN ('Savings','Checking','Credit','Fixed Deposit','Loan')),
    balance      NUMBER,
    open_date    DATE,
    CONSTRAINT fk_accounts_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_accounts_branch   FOREIGN KEY (branch_id)   REFERENCES branches(branch_id)
);

CREATE TABLE transactions (
    transaction_id   NUMBER PRIMARY KEY,
    account_id       NUMBER,
    transaction_date DATE,
    amount           NUMBER,
    transaction_type VARCHAR2(20) CHECK (transaction_type IN ('Deposit','Withdrawal')),
    CONSTRAINT fk_transactions_account FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

-- NOTE: CHECK constraints do NOT block NULL values by default.
-- transaction_type still allows NULL (see 9010, 9017) — this preserves
-- the intentional data-quality gap used in 02_data_quality_and_cleaning.sql.

-- Sample data (customers) - includes NULLs and messy phones
INSERT INTO customers VALUES (101, 'John Smith', TO_DATE('12-05-1990','DD-MM-YYYY'), 'New York', TO_DATE('10-03-2019','DD-MM-YYYY'), '(212) 555-0134');
INSERT INTO customers VALUES (102, 'Emma Johnson', TO_DATE('23-11-1988','DD-MM-YYYY'), 'Chicago', TO_DATE('15-01-2020','DD-MM-YYYY'), '312-555-0198');
INSERT INTO customers VALUES (103, 'Michael Brown', TO_DATE('08-07-1995','DD-MM-YYYY'), 'Boston', TO_DATE('20-06-2021','DD-MM-YYYY'), NULL);
INSERT INTO customers VALUES (104, 'Olivia Davis', TO_DATE('28-02-1992','DD-MM-YYYY'), 'New York', TO_DATE('05-09-2018','DD-MM-YYYY'), '2125550145');
INSERT INTO customers VALUES (105, 'James Wilson', TO_DATE('01-12-1985','DD-MM-YYYY'), 'Chicago', TO_DATE('18-04-2022','DD-MM-YYYY'), '+1 312 555 0187');
INSERT INTO customers VALUES (106, 'Sophia Miller', TO_DATE('17-04-1998','DD-MM-YYYY'), 'Boston', TO_DATE('30-11-2021','DD-MM-YYYY'), '617-555-0163');
INSERT INTO customers VALUES (107, 'William Moore', TO_DATE('09-09-1993','DD-MM-YYYY'), 'Los Angeles', TO_DATE('22-08-2019','DD-MM-YYYY'), '(213) 555-0122');
INSERT INTO customers VALUES (108, 'Ava Taylor', NULL, 'Miami', TO_DATE('01-12-2020','DD-MM-YYYY'), '305.555.0199');
INSERT INTO customers VALUES (109, 'Daniel Anderson', TO_DATE('19-10-1987','DD-MM-YYYY'), 'Los Angeles', TO_DATE('14-05-2020','DD-MM-YYYY'), '2135550111');
INSERT INTO customers VALUES (110, 'Isabella Thomas', TO_DATE('25-01-1996','DD-MM-YYYY'), 'Miami', TO_DATE('08-02-2022','DD-MM-YYYY'), '+1-305-555-0155');
INSERT INTO customers VALUES (111, 'Ethan Martinez', TO_DATE('03-08-1989','DD-MM-YYYY'), 'Chicago', TO_DATE('27-11-2019','DD-MM-YYYY'), '312-555-0177');
INSERT INTO customers VALUES (112, 'Mia Garcia', NULL, 'Boston', TO_DATE('15-03-2021','DD-MM-YYYY'), '1-617-555-0190');

-- Branches
INSERT INTO branches VALUES (1, 'Downtown Branch', 'New York');
INSERT INTO branches VALUES (2, 'Lakeside Branch', 'Chicago');
INSERT INTO branches VALUES (3, 'Harbor Branch', 'Boston');
INSERT INTO branches VALUES (4, 'Sunset Branch', 'Los Angeles');
INSERT INTO branches VALUES (5, 'Bayview Branch', 'Miami');

-- Accounts (includes NULL balance and negative balances for Credit/Loan)
INSERT INTO accounts VALUES (501, 101, 1, 'Savings', 5000, TO_DATE('12-03-2019','DD-MM-YYYY'));
INSERT INTO accounts VALUES (502, 101, 1, 'Checking', 1200, TO_DATE('12-03-2019','DD-MM-YYYY'));
INSERT INTO accounts VALUES (503, 102, 2, 'Savings', 8500, TO_DATE('17-01-2020','DD-MM-YYYY'));
INSERT INTO accounts VALUES (504, 103, 3, 'Checking', 300, TO_DATE('22-06-2021','DD-MM-YYYY'));
INSERT INTO accounts VALUES (505, 104, 1, 'Fixed Deposit', 20000, TO_DATE('07-09-2018','DD-MM-YYYY'));
INSERT INTO accounts VALUES (506, 105, 2, 'Credit', -1500, TO_DATE('20-04-2022','DD-MM-YYYY'));
INSERT INTO accounts VALUES (507, 106, 3, 'Savings', 4300, TO_DATE('02-12-2021','DD-MM-YYYY'));
INSERT INTO accounts VALUES (508, 107, 4, 'Loan', -8000, TO_DATE('24-08-2019','DD-MM-YYYY'));
INSERT INTO accounts VALUES (509, 108, 5, 'Savings', 9800, TO_DATE('03-12-2020','DD-MM-YYYY'));
INSERT INTO accounts VALUES (510, 109, 4, 'Checking', 6200, TO_DATE('16-05-2020','DD-MM-YYYY'));
INSERT INTO accounts VALUES (511, 110, 5, 'Credit', -2200, TO_DATE('10-02-2022','DD-MM-YYYY'));
INSERT INTO accounts VALUES (512, 111, 2, 'Fixed Deposit', NULL, TO_DATE('29-11-2019','DD-MM-YYYY'));
INSERT INTO accounts VALUES (513, 112, 3, 'Loan', -5000, TO_DATE('17-03-2021','DD-MM-YYYY'));

-- Transactions (includes NULL transaction_type)
INSERT INTO transactions VALUES (9001, 501, TO_DATE('05-01-2024','DD-MM-YYYY'), 500, 'Deposit');
INSERT INTO transactions VALUES (9002, 501, TO_DATE('20-01-2024','DD-MM-YYYY'), -200, 'Withdrawal');
INSERT INTO transactions VALUES (9003, 502, TO_DATE('01-02-2024','DD-MM-YYYY'), 1000, 'Deposit');
INSERT INTO transactions VALUES (9004, 503, TO_DATE('10-02-2024','DD-MM-YYYY'), -1500, 'Withdrawal');
INSERT INTO transactions VALUES (9005, 504, TO_DATE('15-02-2024','DD-MM-YYYY'), 300, 'Deposit');
INSERT INTO transactions VALUES (9006, 505, TO_DATE('01-03-2024','DD-MM-YYYY'), 2000, 'Deposit');
INSERT INTO transactions VALUES (9007, 506, TO_DATE('10-03-2024','DD-MM-YYYY'), -500, 'Withdrawal');
INSERT INTO transactions VALUES (9008, 507, TO_DATE('15-03-2024','DD-MM-YYYY'), 150, 'Deposit');
INSERT INTO transactions VALUES (9009, 508, TO_DATE('20-03-2024','DD-MM-YYYY'), -100, 'Withdrawal');
INSERT INTO transactions VALUES (9010, 509, TO_DATE('01-04-2024','DD-MM-YYYY'), 400, NULL);
INSERT INTO transactions VALUES (9011, 510, TO_DATE('05-04-2024','DD-MM-YYYY'), -300, 'Withdrawal');
INSERT INTO transactions VALUES (9012, 511, TO_DATE('12-04-2024','DD-MM-YYYY'), 700, 'Deposit');
INSERT INTO transactions VALUES (9013, 512, TO_DATE('18-04-2024','DD-MM-YYYY'), 1200, 'Deposit');
INSERT INTO transactions VALUES (9014, 513, TO_DATE('25-04-2024','DD-MM-YYYY'), -150, 'Withdrawal');
INSERT INTO transactions VALUES (9015, 505, TO_DATE('02-05-2024','DD-MM-YYYY'), 3000, 'Deposit');
INSERT INTO transactions VALUES (9016, 508, TO_DATE('08-05-2024','DD-MM-YYYY'), -200, 'Withdrawal');
INSERT INTO transactions VALUES (9017, 501, TO_DATE('15-05-2024','DD-MM-YYYY'), 250, NULL);

COMMIT;

-- Verification
SELECT COUNT(*) AS customers_count FROM customers;       -- 12
SELECT COUNT(*) AS branches_count FROM branches;         -- 5
SELECT COUNT(*) AS accounts_count FROM accounts;         -- 13
SELECT COUNT(*) AS transactions_count FROM transactions; -- 17
