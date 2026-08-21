/*
===============================================================================
 MODULE 01: DATABASE SETUP
 Project : Bank Loan & Transaction Processing System (PL/SQL Portfolio)
 Purpose : Creates the schema, tables, constraints, sequences, and indexes
           that every other module in this portfolio depends on.
 Note    : All object names end with "2" to avoid any naming conflict with
           pre-existing tables/objects already present in this schema.
 Author  : Ramila
===============================================================================
*/

-- =============================================================================
-- SECTION 1: TABLES
-- =============================================================================

-- ---------------------------------------------------------------------------
-- BRANCHES2: physical bank branches
-- ---------------------------------------------------------------------------
CREATE TABLE branches2 (
    branch_id     NUMBER          NOT NULL,
    branch_name   VARCHAR2(100)   NOT NULL,
    city          VARCHAR2(50)    NOT NULL,
    address       VARCHAR2(200),
    opened_date   DATE            DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------------
-- CUSTOMERS2: bank customers
-- ---------------------------------------------------------------------------
CREATE TABLE customers2 (
    customer_id     NUMBER          NOT NULL,
    first_name      VARCHAR2(50)    NOT NULL,
    last_name       VARCHAR2(50)    NOT NULL,
    email           VARCHAR2(100),
    phone           VARCHAR2(20),
    national_id     VARCHAR2(20)    NOT NULL,
    date_of_birth   DATE            NOT NULL,
    created_at      DATE            DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------------
-- ACCOUNTS2: customer bank accounts
-- ---------------------------------------------------------------------------
CREATE TABLE accounts2 (
    account_id      NUMBER          NOT NULL,
    customer_id     NUMBER          NOT NULL,
    branch_id       NUMBER          NOT NULL,
    account_type    VARCHAR2(20)    NOT NULL,
    balance         NUMBER(15,2)    DEFAULT 0,
    status          VARCHAR2(20)    DEFAULT 'ACTIVE',
    opened_date     DATE            DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------------
-- TRANSACTIONS2: deposits, withdrawals, transfers
-- ---------------------------------------------------------------------------
CREATE TABLE transactions2 (
    transaction_id      NUMBER          NOT NULL,
    account_id          NUMBER          NOT NULL,
    transaction_type    VARCHAR2(20)    NOT NULL,
    amount               NUMBER(15,2)    NOT NULL,
    transaction_date    DATE            DEFAULT SYSDATE,
    description          VARCHAR2(200)
);

-- ---------------------------------------------------------------------------
-- LOANS2: loan applications and their lifecycle
-- ---------------------------------------------------------------------------
CREATE TABLE loans2 (
    loan_id           NUMBER          NOT NULL,
    customer_id       NUMBER          NOT NULL,
    account_id        NUMBER          NOT NULL,
    loan_amount       NUMBER(15,2)    NOT NULL,
    interest_rate     NUMBER(5,2)     NOT NULL,
    loan_term_months  NUMBER(4)       NOT NULL,
    status            VARCHAR2(20)    DEFAULT 'PENDING',
    application_date  DATE            DEFAULT SYSDATE,
    approval_date     DATE
);

-- ---------------------------------------------------------------------------
-- LOAN_PAYMENTS2: scheduled / made payments against a loan
-- ---------------------------------------------------------------------------
CREATE TABLE loan_payments2 (
    payment_id         NUMBER          NOT NULL,
    loan_id            NUMBER          NOT NULL,
    payment_date       DATE            DEFAULT SYSDATE,
    payment_amount     NUMBER(15,2)    NOT NULL,
    principal_amount   NUMBER(15,2),
    interest_amount    NUMBER(15,2),
    status             VARCHAR2(20)    DEFAULT 'SCHEDULED'
);

-- ---------------------------------------------------------------------------
-- AUDIT_LOG2: used by the Triggers module to track DML changes
-- ---------------------------------------------------------------------------
CREATE TABLE audit_log2 (
    log_id          NUMBER          NOT NULL,
    table_name      VARCHAR2(30)    NOT NULL,
    operation       VARCHAR2(10)    NOT NULL,
    record_id       NUMBER,
    old_value       VARCHAR2(4000),
    new_value       VARCHAR2(4000),
    changed_by      VARCHAR2(30)    DEFAULT USER,
    changed_date    DATE            DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------------
-- ERROR_LOG2: used by the Exception Handling module
-- ---------------------------------------------------------------------------
CREATE TABLE error_log2 (
    error_id        NUMBER          NOT NULL,
    module_name     VARCHAR2(50),
    error_code      NUMBER,
    error_message   VARCHAR2(4000),
    error_date      DATE            DEFAULT SYSDATE,
    additional_info VARCHAR2(500)
);

-- =============================================================================
-- SECTION 2: CONSTRAINTS
-- Added separately from CREATE TABLE for clarity/readability.
-- =============================================================================

-- Primary Keys
ALTER TABLE branches2       ADD CONSTRAINT pk_branches2       PRIMARY KEY (branch_id);
ALTER TABLE customers2      ADD CONSTRAINT pk_customers2      PRIMARY KEY (customer_id);
ALTER TABLE accounts2       ADD CONSTRAINT pk_accounts2       PRIMARY KEY (account_id);
ALTER TABLE transactions2   ADD CONSTRAINT pk_transactions2   PRIMARY KEY (transaction_id);
ALTER TABLE loans2          ADD CONSTRAINT pk_loans2          PRIMARY KEY (loan_id);
ALTER TABLE loan_payments2  ADD CONSTRAINT pk_loan_payments2  PRIMARY KEY (payment_id);
ALTER TABLE audit_log2      ADD CONSTRAINT pk_audit_log2      PRIMARY KEY (log_id);
ALTER TABLE error_log2      ADD CONSTRAINT pk_error_log2      PRIMARY KEY (error_id);

-- Unique constraints
ALTER TABLE customers2 ADD CONSTRAINT uq_customers2_national_id UNIQUE (national_id);
ALTER TABLE customers2 ADD CONSTRAINT uq_customers2_email        UNIQUE (email);

-- Foreign Keys
ALTER TABLE accounts2 ADD CONSTRAINT fk_accounts2_customer
    FOREIGN KEY (customer_id) REFERENCES customers2(customer_id);
ALTER TABLE accounts2 ADD CONSTRAINT fk_accounts2_branch
    FOREIGN KEY (branch_id) REFERENCES branches2(branch_id);

ALTER TABLE transactions2 ADD CONSTRAINT fk_transactions2_account
    FOREIGN KEY (account_id) REFERENCES accounts2(account_id);

ALTER TABLE loans2 ADD CONSTRAINT fk_loans2_customer
    FOREIGN KEY (customer_id) REFERENCES customers2(customer_id);
ALTER TABLE loans2 ADD CONSTRAINT fk_loans2_account
    FOREIGN KEY (account_id) REFERENCES accounts2(account_id);

ALTER TABLE loan_payments2 ADD CONSTRAINT fk_loan_payments2_loan
    FOREIGN KEY (loan_id) REFERENCES loans2(loan_id);

-- Check constraints (business rules)
ALTER TABLE accounts2 ADD CONSTRAINT ck_accounts2_type
    CHECK (account_type IN ('CHECKING','SAVINGS','BUSINESS'));
ALTER TABLE accounts2 ADD CONSTRAINT ck_accounts2_status
    CHECK (status IN ('ACTIVE','FROZEN','CLOSED'));
ALTER TABLE accounts2 ADD CONSTRAINT ck_accounts2_balance
    CHECK (balance >= 0);

ALTER TABLE transactions2 ADD CONSTRAINT ck_transactions2_type
    CHECK (transaction_type IN ('DEPOSIT','WITHDRAWAL','TRANSFER_IN','TRANSFER_OUT'));
ALTER TABLE transactions2 ADD CONSTRAINT ck_transactions2_amount
    CHECK (amount > 0);

ALTER TABLE loans2 ADD CONSTRAINT ck_loans2_status
    CHECK (status IN ('PENDING','APPROVED','REJECTED','CLOSED'));
ALTER TABLE loans2 ADD CONSTRAINT ck_loans2_amount
    CHECK (loan_amount > 0);
ALTER TABLE loans2 ADD CONSTRAINT ck_loans2_rate
    CHECK (interest_rate > 0);

ALTER TABLE loan_payments2 ADD CONSTRAINT ck_loan_payments2_status
    CHECK (status IN ('SCHEDULED','PAID','LATE','MISSED'));

ALTER TABLE audit_log2 ADD CONSTRAINT ck_audit_log2_operation
    CHECK (operation IN ('INSERT','UPDATE','DELETE'));

-- =============================================================================
-- SECTION 3: SEQUENCES
-- Used by every module to generate primary key values.
-- =============================================================================
CREATE SEQUENCE seq_branch_id2       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_customer_id2     START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_account_id2      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_transaction_id2  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_loan_id2         START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_payment_id2      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit_log_id2    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_error_log_id2    START WITH 1 INCREMENT BY 1 NOCACHE;

-- =============================================================================
-- SECTION 4: INDEXES
-- Primary keys are auto-indexed by Oracle; here we index foreign keys
-- and columns that will be filtered/joined on frequently by later modules.
-- =============================================================================
CREATE INDEX idx_accounts2_customer      ON accounts2(customer_id);
CREATE INDEX idx_accounts2_branch        ON accounts2(branch_id);
CREATE INDEX idx_transactions2_account   ON transactions2(account_id);
CREATE INDEX idx_transactions2_date      ON transactions2(transaction_date);
CREATE INDEX idx_loans2_customer         ON loans2(customer_id);
CREATE INDEX idx_loans2_status           ON loans2(status);
CREATE INDEX idx_loan_payments2_loan     ON loan_payments2(loan_id);
CREATE INDEX idx_audit_log2_table        ON audit_log2(table_name);

-- =============================================================================
-- SECTION 5: SAMPLE DATA
-- Minimal, coherent dataset used consistently across all modules.
-- =============================================================================

-- Branches (5 rows) — address is NULL for one branch (not yet registered)
INSERT INTO branches2 VALUES (seq_branch_id2.NEXTVAL, 'Central Branch',   'Baku',     'Nizami St. 10',        TO_DATE('10.01.2015','DD.MM.YYYY'));
INSERT INTO branches2 VALUES (seq_branch_id2.NEXTVAL, 'Ganja Branch',     'Ganja',    'Heydar Aliyev Ave. 5', TO_DATE('22.03.2017','DD.MM.YYYY'));
INSERT INTO branches2 VALUES (seq_branch_id2.NEXTVAL, 'Sumgait Branch',   'Sumgait',  'Azadlig St. 12',       TO_DATE('15.06.2019','DD.MM.YYYY'));
INSERT INTO branches2 VALUES (seq_branch_id2.NEXTVAL, 'Sheki Branch',     'Sheki',    NULL,                   TO_DATE('01.09.2020','DD.MM.YYYY'));
INSERT INTO branches2 VALUES (seq_branch_id2.NEXTVAL, 'Lankaran Branch',  'Lankaran', 'Heydar Aliyev St. 22', TO_DATE('18.02.2021','DD.MM.YYYY'));

-- Customers (12 rows) — some customers have NULL email or NULL phone (incomplete profile, realistic)
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Aysel','Mammadova','aysel.m@email.com','+994501112233','AZE1234567',TO_DATE('12.04.1995','DD.MM.YYYY'),TO_DATE('15.01.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Elvin','Huseynov','elvin.h@email.com','+994502223344','AZE2345678',TO_DATE('25.08.1990','DD.MM.YYYY'),TO_DATE('10.02.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Nigar','Aliyeva',NULL,'+994503334455','AZE3456789',TO_DATE('03.11.1998','DD.MM.YYYY'),TO_DATE('05.03.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Tural','Qasimov','tural.q@email.com','+994504445566','AZE4567890',TO_DATE('19.01.1988','DD.MM.YYYY'),TO_DATE('20.04.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Leyla','Rzayeva','leyla.r@email.com',NULL,'AZE5678901',TO_DATE('30.07.1993','DD.MM.YYYY'),TO_DATE('11.05.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Kamran','Ismayilov','kamran.i@email.com','+994506667788','AZE6789012',TO_DATE('02.12.1985','DD.MM.YYYY'),TO_DATE('01.06.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Sevinj','Abbasova','sevinj.a@email.com','+994507778899','AZE7890123',TO_DATE('14.03.1997','DD.MM.YYYY'),TO_DATE('20.06.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Farid','Mustafayev',NULL,NULL,'AZE8901234',TO_DATE('09.09.1992','DD.MM.YYYY'),TO_DATE('15.07.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Gunel','Sadigova','gunel.s@email.com','+994509990011','AZE9012345',TO_DATE('27.01.1999','DD.MM.YYYY'),TO_DATE('02.08.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Orkhan','Valiyev','orkhan.v@email.com','+994501011122','AZE0123456',TO_DATE('18.06.1987','DD.MM.YYYY'),TO_DATE('25.08.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Zeynab','Karimova','zeynab.k@email.com','+994502122233','AZE1122334',TO_DATE('05.10.1994','DD.MM.YYYY'),TO_DATE('10.09.2022','DD.MM.YYYY'));
INSERT INTO customers2 VALUES (seq_customer_id2.NEXTVAL,'Rashad','Nabiyev','rashad.n@email.com','+994503233344','AZE2233445',TO_DATE('28.02.1991','DD.MM.YYYY'),TO_DATE('01.10.2022','DD.MM.YYYY'));

-- Accounts (14 rows) — row 14 has NULL balance (newly opened, not yet funded)
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,1,1,'CHECKING',5400.00,'ACTIVE',TO_DATE('16.01.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,2,1,'SAVINGS',12500.00,'ACTIVE',TO_DATE('11.02.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,3,2,'CHECKING',800.00,'ACTIVE',TO_DATE('06.03.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,4,2,'BUSINESS',34000.00,'ACTIVE',TO_DATE('21.04.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,5,3,'SAVINGS',2100.00,'FROZEN',TO_DATE('12.05.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,6,3,'CHECKING',9800.00,'ACTIVE',TO_DATE('02.06.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,7,4,'SAVINGS',1500.00,'ACTIVE',TO_DATE('21.06.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,8,4,'CHECKING',600.00,'ACTIVE',TO_DATE('16.07.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,9,5,'BUSINESS',47250.00,'ACTIVE',TO_DATE('03.08.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,10,5,'CHECKING',3300.00,'CLOSED',TO_DATE('26.08.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,11,1,'SAVINGS',8900.00,'ACTIVE',TO_DATE('11.09.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,12,2,'CHECKING',2200.00,'ACTIVE',TO_DATE('02.10.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,6,4,'SAVINGS',560.00,'FROZEN',TO_DATE('05.11.2022','DD.MM.YYYY'));
INSERT INTO accounts2 VALUES (seq_account_id2.NEXTVAL,2,1,'SAVINGS',NULL,'ACTIVE',TO_DATE('12.11.2022','DD.MM.YYYY')); -- newly opened, not yet funded

-- Transactions (16 rows) — description is NULL for a couple of rows (e.g. auto-generated transfer entries)
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,1,'DEPOSIT',1000,TO_DATE('05.01.2024','DD.MM.YYYY'),'Salary deposit');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,1,'WITHDRAWAL',200,TO_DATE('08.01.2024','DD.MM.YYYY'),'ATM withdrawal');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,2,'DEPOSIT',5000,TO_DATE('10.01.2024','DD.MM.YYYY'),'Transfer from savings');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,3,'DEPOSIT',300,TO_DATE('12.01.2024','DD.MM.YYYY'),NULL);
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,4,'WITHDRAWAL',1500,TO_DATE('15.01.2024','DD.MM.YYYY'),'Supplier payment');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,5,'DEPOSIT',700,TO_DATE('18.01.2024','DD.MM.YYYY'),'Cash deposit');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,6,'WITHDRAWAL',450,TO_DATE('20.01.2024','DD.MM.YYYY'),'Utility payment');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,7,'DEPOSIT',1200,TO_DATE('22.01.2024','DD.MM.YYYY'),'Salary deposit');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,8,'TRANSFER_OUT',300,TO_DATE('24.01.2024','DD.MM.YYYY'),NULL);
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,7,'TRANSFER_IN',300,TO_DATE('24.01.2024','DD.MM.YYYY'),NULL);
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,9,'DEPOSIT',15000,TO_DATE('27.01.2024','DD.MM.YYYY'),'Business revenue');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,9,'WITHDRAWAL',8000,TO_DATE('29.01.2024','DD.MM.YYYY'),'Payroll payment');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,11,'DEPOSIT',2000,TO_DATE('01.02.2024','DD.MM.YYYY'),'Bonus deposit');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,12,'WITHDRAWAL',100,TO_DATE('03.02.2024','DD.MM.YYYY'),'ATM withdrawal');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,1,'DEPOSIT',1000,TO_DATE('05.02.2024','DD.MM.YYYY'),'Salary deposit');
INSERT INTO transactions2 VALUES (seq_transaction_id2.NEXTVAL,3,'WITHDRAWAL',150,TO_DATE('08.02.2024','DD.MM.YYYY'),'ATM withdrawal');

-- Loans (10 rows) — approval_date is NULL for PENDING/REJECTED loans (not approved yet / ever)
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,1,1,10000,12.5,24,'APPROVED',TO_DATE('02.01.2024','DD.MM.YYYY'),TO_DATE('05.01.2024','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,3,3,3000,15.0,12,'PENDING',TO_DATE('01.02.2024','DD.MM.YYYY'),NULL);
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,4,4,20000,10.0,36,'APPROVED',TO_DATE('20.01.2024','DD.MM.YYYY'),TO_DATE('25.01.2024','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,5,5,50000,9.5,48,'APPROVED',TO_DATE('10.01.2024','DD.MM.YYYY'),TO_DATE('14.01.2024','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,6,6,7500,13.0,18,'REJECTED',TO_DATE('15.01.2024','DD.MM.YYYY'),NULL);
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,7,7,4000,14.0,12,'PENDING',TO_DATE('05.02.2024','DD.MM.YYYY'),NULL);
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,8,8,12000,11.0,24,'APPROVED',TO_DATE('18.01.2024','DD.MM.YYYY'),TO_DATE('22.01.2024','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,9,9,2500,16.0,6,'CLOSED',TO_DATE('01.06.2023','DD.MM.YYYY'),TO_DATE('05.06.2023','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,10,10,6000,12.0,18,'APPROVED',TO_DATE('02.02.2024','DD.MM.YYYY'),TO_DATE('06.02.2024','DD.MM.YYYY'));
INSERT INTO loans2 VALUES (seq_loan_id2.NEXTVAL,12,12,15000,10.5,30,'PENDING',TO_DATE('10.02.2024','DD.MM.YYYY'),NULL);

-- Loan payments (13 rows) — principal/interest split is NULL for a SCHEDULED (future) payment not yet processed
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,1,TO_DATE('05.02.2024','DD.MM.YYYY'),462.50,400.00,62.50,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,1,TO_DATE('05.03.2024','DD.MM.YYYY'),462.50,405.00,57.50,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,3,TO_DATE('25.02.2024','DD.MM.YYYY'),611.11,510.00,101.11,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,3,TO_DATE('25.03.2024','DD.MM.YYYY'),611.11,515.00,96.11,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,4,TO_DATE('14.02.2024','DD.MM.YYYY'),1247.92,850.00,397.92,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,4,TO_DATE('14.03.2024','DD.MM.YYYY'),1247.92,860.00,387.92,'LATE');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,7,TO_DATE('22.02.2024','DD.MM.YYYY'),560.00,470.00,90.00,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,7,TO_DATE('22.03.2024','DD.MM.YYYY'),560.00,NULL,NULL,'SCHEDULED');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,8,TO_DATE('01.07.2023','DD.MM.YYYY'),430.00,395.00,35.00,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,8,TO_DATE('01.08.2023','DD.MM.YYYY'),430.00,398.00,32.00,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,9,TO_DATE('06.03.2024','DD.MM.YYYY'),370.00,320.00,50.00,'PAID');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,9,TO_DATE('06.04.2024','DD.MM.YYYY'),370.00,325.00,45.00,'MISSED');
INSERT INTO loan_payments2 VALUES (seq_payment_id2.NEXTVAL,1,TO_DATE('05.04.2024','DD.MM.YYYY'),462.50,NULL,NULL,'SCHEDULED');

COMMIT;

-- =============================================================================
-- SECTION 6: VERIFICATION QUERIES
-- Quick sanity checks — run after setup to confirm everything loaded correctly.
-- =============================================================================
SELECT 'BRANCHES2'      AS table_name, COUNT(*) AS row_count FROM branches2
UNION ALL
SELECT 'CUSTOMERS2',      COUNT(*) FROM customers2
UNION ALL
SELECT 'ACCOUNTS2',       COUNT(*) FROM accounts2
UNION ALL
SELECT 'TRANSACTIONS2',   COUNT(*) FROM transactions2
UNION ALL
SELECT 'LOANS2',          COUNT(*) FROM loans2
UNION ALL
SELECT 'LOAN_PAYMENTS2',  COUNT(*) FROM loan_payments2;

-- Constraint check — expect: 1 P + 2 U on CUSTOMERS2, 1 P + 2 R + 3 C on ACCOUNTS2, etc.
SELECT table_name, constraint_name, constraint_type
FROM user_constraints
WHERE table_name IN ('BRANCHES2','CUSTOMERS2','ACCOUNTS2','TRANSACTIONS2',
                      'LOANS2','LOAN_PAYMENTS2','AUDIT_LOG2','ERROR_LOG2')
ORDER BY table_name, constraint_type;

-- =============================================================================
-- END OF MODULE 01
-- Next module (02 - PL/SQL Fundamentals) builds on this schema.
-- =============================================================================
