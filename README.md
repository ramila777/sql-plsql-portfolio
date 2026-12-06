# Oracle SQL Analytics Portfolio Project

A self-designed relational database that simulates a realistic banking environment — built end-to-end to demonstrate the daily workflow of a junior data analyst / SQL developer, from schema design through statistical validation and performance tuning.

### Why This Project?

Most beginner SQL portfolios use clean, pre-made datasets. I deliberately designed the schema from scratch and injected realistic data-quality problems — NULLs, inconsistent phone formats, and malformed values — to practice the full analyst workflow rather than just query syntax:

- Designing relationships and enforcing integrity
- Cleaning and validating messy data
- Answering layered business questions
- Detecting statistical outliers with two independent methods
- Building reusable reporting objects
- Understanding how the Oracle Cost-Based Optimizer chooses execution plans

This approach mirrors real analyst work far more closely than a polished toy dataset.

---

### Database Schema

| Table        | Description                                      |
|--------------|---------------------------------------------------|
| customers    | Customer details (name, birth date, city, phone) |
| branches     | Branch name and city                             |
| accounts     | Linked to customers & branches (5 account types) |
| transactions | Deposits and withdrawals linked to accounts      |

**Account types:** Savings, Checking, Credit, Fixed Deposit, Loan
**Transaction types:** Deposit, Withdrawal

![ERD Diagram](sql/erd_diagram.png)

Data integrity is enforced with:

- `PRIMARY KEY` and `FOREIGN KEY` constraints across all four tables
- `CHECK` constraints on `account_type` and `transaction_type` that block invalid values (e.g. `'Savngs'`, `'Withdrawl'`) while still permitting the intentional `NULL`s used in the data-quality exercise

---

### Project Flow

```mermaid
flowchart LR
    A["Schema Design"] --> B["Data Quality and Cleaning"]
    B --> C["Analytical Queries"]
    C --> D["Reporting Objects"]
    D --> E["Performance Tuning"]
```

---

## Project Structure

| File | Focus |
|------|-------|
| sql/00_drop_tables.sql | Drops all objects (for clean rebuilds) |
| sql/01_schema_and_data.sql | Schema + sample data with intentional quality issues |
| sql/02_data_quality_and_cleaning.sql | NULL detection + safe phone number standardization |
| sql/03_subqueries.sql | Layered business questions using subqueries |
| sql/04_window_functions.sql | Ranking, LAG, Month-over-Month analysis |
| sql/05_statistical_outlier_detection.sql | Z-Score and IQR outlier detection |
| sql/06_views_and_reporting.sql | Reusable VIEW and MATERIALIZED VIEW |
| sql/07_index_performance.sql | CTAS test table + 50k synthetic rows + EXPLAIN PLAN |

---

## Key Analyses

### 1. Data Integrity

- Full referential integrity across all four tables via `PRIMARY KEY` / `FOREIGN KEY`
- `CHECK` constraints restrict categorical values while deliberately allowing `NULL`s where the cleaning exercise requires them

### 2. Data Quality & Cleaning

- Identified NULLs across `customers`, `accounts`, and `transactions` in a single unified query
- Standardized inconsistent phone formats (`(212) 555-0134`, `2125550145`, `+1 312 555 0187`, `305.555.0199`, etc.) into a consistent `+1XXXXXXXXXX` format using `REGEXP_REPLACE`
- The cleaning logic validates digit length before formatting and flags anything with fewer than 10 digits as `INVALID_PHONE` instead of silently producing a malformed number

### 3. Subquery-Based Business Questions

- Customers whose total balance exceeds a threshold
- Branches with average balance above the overall average
- Customers holding at least one Loan account

### 4. Window Functions

- Ranked accounts by balance (`RANK` + `DENSE_RANK`, `NULLS LAST`)
- Compared each transaction to the previous one on the same account (`LAG`, partitioned by `account_id`)
- Calculated Month-over-Month change in net transaction amount using `LAG`; the first month is intentionally `NULL` because there is no prior month to compare with

### 5. Statistical Outlier Detection

Two independent methods applied to the same transaction data:

- **Z-Score** — flags transactions where `|z| > 2`
- **IQR** — flags values outside `Q1 − 1.5×IQR` and `Q3 + 1.5×IQR`

> **Note:** Oracle's `STDDEV()` returns the sample standard deviation by default (equivalent to `STDDEV_SAMP`). On a small dataset this distinction can shift which rows cross the `|z| > 2` threshold — an important nuance when interpreting results.

### 6. Reporting Objects

- `v_customer_account_summary` — live join across customers, accounts, and branches
- `mv_branch_balance_summary` — pre-aggregated branch performance, refreshed on demand

### 7. Index & Performance Analysis

- Used CTAS to build an isolated `transactions_test` table so the performance experiment never touches the original data
- Populated the test table with 50,000 synthetic rows
- Refreshed optimizer statistics with `DBMS_STATS.GATHER_TABLE_STATS` before evaluating plans
- Compared `EXPLAIN PLAN` output before and after indexing `account_id`
- Observed the plan change from `TABLE ACCESS FULL` (cost 103) to `INDEX RANGE SCAN` (cost 12) after indexing, because `account_id` is highly selective (~5000 distinct values). The CBO's choice depends on selectivity.
---

## Design Notes

A few deliberate simplifications, made explicit so they read as decisions rather than oversights:

- **No indexes on foreign-key columns in the base schema.** This keeps the index behavior explored in `07_index_performance.sql` easy to isolate. In a production banking schema, FK columns would typically be indexed.
- **No `SEQUENCE` objects** — primary keys are hardcoded for a small, readable demo dataset. In production, `SEQUENCE` or `IDENTITY` columns would be used.
- **Minimal constraints** — apart from primary keys, no `NOT NULL` constraints are defined, so columns such as `birth_date`, `phone_number`, `balance` and `transaction_type` can hold the intentional NULLs used in the data-quality exercise. In production, key business columns would be `NOT NULL`.
- **Row-generation approach in 07** uses a straightforward PL/SQL loop for clarity. A set-based `CONNECT BY LEVEL` approach would be faster for larger volumes, but the loop keeps the synthetic-data logic easy to read and modify.
- **Synthetic rows are for plan analysis only** and are not referentially consistent with `accounts`.
- **Phone cleaning assumes US numbers** (`+1` + last 10 digits).
---

## Skills Demonstrated

- Schema design with primary/foreign keys and `CHECK` constraints
- Data quality awareness — NULL handling, format inconsistency, input validation
- Intermediate to advanced SQL (subqueries, window functions, analytic functions)
- Statistical thinking (Z-Score + IQR, sample vs. population variance)
- Building reusable reporting objects (`VIEW` & `MATERIALIZED VIEW`)
- Basic PL/SQL (loops, `DBMS_RANDOM`, synthetic data generation)
- CTAS for isolated, non-destructive performance testing
- Query performance analysis with `EXPLAIN PLAN`, `DBMS_XPLAN`, and `DBMS_STATS`
- Translating business questions into layered SQL queries

---

## Tools

- Oracle Database
- Oracle SQL Developer
- dbdiagram.io (ERD)

## How to Run

1. Run `sql/00_drop_tables.sql` if you want a clean start.
2. Run `sql/01_schema_and_data.sql` to create the schema and load sample data.
3. Run scripts `02` through `06` in order.
4. Run `sql/07_index_performance.sql` last — it operates on a separate test table and does not modify the original data.

---

## About Me

I'm Ramila, building a strong foundation in SQL, PL/SQL, and business-oriented problem solving. This project is part of my broader data-analytics portfolio.

Currently open to junior data analyst, SQL/PL/SQL developer, and internship opportunities.
