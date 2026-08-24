# Bank Loan & Transaction Processing System (Oracle PL/SQL)

A full Oracle PL/SQL portfolio project that simulates a realistic banking backend — schema, business logic, and automation — built to demonstrate both correct PL/SQL syntax and the reasoning behind each design decision.

> **Naming note:** every table and sequence name ends with `2` (e.g. `accounts2`, `loans2`) to avoid collisions with any pre-existing objects in the same schema.

---

## Project Flow

```mermaid
flowchart LR
    A["Schema Setup"] --> B["PL/SQL Fundamentals"]
    B --> C["Functions"]
    C --> D["Procedures"]
    D --> E["Exception Handling"]
    E --> F["Cursors"]
    F --> G["Packages"]
    G --> H["Triggers"]
```

---

## Database Schema

| Table | Description |
|---|---|
| `branches2` | Physical bank branches |
| `customers2` | Customer records |
| `accounts2` | Customer accounts (balance, type, status) |
| `transactions2` | Deposits, withdrawals, transfers |
| `loans2` | Loan applications and lifecycle status |
| `loan_payments2` | Payment schedule per loan |
| `audit_log2` | Populated by triggers — tracks DML changes |
| `error_log2` | Populated by exception handlers — tracks runtime errors |

```mermaid
erDiagram
    BRANCHES2 ||--o{ ACCOUNTS2 : has
    CUSTOMERS2 ||--o{ ACCOUNTS2 : owns
    ACCOUNTS2 ||--o{ TRANSACTIONS2 : records
    CUSTOMERS2 ||--o{ LOANS2 : applies_for
    ACCOUNTS2 ||--o{ LOANS2 : linked_to
    LOANS2 ||--o{ LOAN_PAYMENTS2 : has
```

Data integrity is enforced with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `CHECK` constraints (account type/status, transaction type, loan status, positive amounts). The sample data intentionally includes `NULL` values (a missing branch address, an unfunded account, a customer with no email) to keep the dataset realistic rather than artificially clean.

---

## Module Structure

| # | Module | Demonstrates |
|---|---|---|
| 01 | **Database Setup** | Table design, constraints, sequences, indexes, seed data |
| 02 | **PL/SQL Fundamentals** | Block structure, `%TYPE`/`%ROWTYPE`, control flow, `COMMIT`/`ROLLBACK`/`SAVEPOINT` |
| 03 | **Functions** | Three standalone functions — account tiering, loan installment calculation, tiered commission |
| 04 | **Procedures** | `IN`/`OUT`/`IN OUT` parameters, a real loan-approval workflow |
| 05 | **Exception Handling** | Built-in and custom exceptions, `RAISE_APPLICATION_ERROR`, centralized error logging |
| 06 | **Cursors** | Simple and parameterized explicit cursors, `FOR UPDATE` / `WHERE CURRENT OF` |
| 07 | **Packages** | Function overloading, modular API design |
| 08 | **Triggers** | Row-level audit trail (`INSERT`/`UPDATE`/`DELETE`), `BEFORE INSERT` default-value logic |

Each module is self-contained and ends with a `-- TEST` / `-- VERIFY` block, so every piece of logic is proven to work immediately after it's defined — not just declared.

---

## Design Notes

Written so each choice reads as a decision, not an oversight — useful for interview follow-up questions.

**Tiered commission (`fn_commission`)**
Larger transactions get a lower percentage fee (0.5% / 1% / 2%), mirroring how real banks reduce marginal cost as transaction volume grows. Boundaries are strict (`>`, not `>=`) — an amount of exactly 1,000 or exactly 10,000 falls into the lower tier, which is a documented, intentional choice.

**Auto-approval limit (`sp_approve_loan`)**
Loans above 20,000 are auto-rejected as a stand-in for "requires manual review." A full risk-scoring model would be unnecessary complexity for a portfolio project — the goal here is to show a clean decision workflow, not a credit-risk engine.

**`SAVEPOINT` over a `CHECK` constraint**
The single-transaction withdrawal limit (3,000) is enforced at the application/PL/SQL level rather than as a database constraint, because bank policy limits change more often than schema — this way the rule can be adjusted without a DDL migration. `SAVEPOINT` rolls back only the invalid withdrawal while keeping the earlier, valid deposit in the same transaction.

**`FOR UPDATE` / `WHERE CURRENT OF`**
Used when crediting monthly interest to savings accounts, so concurrent sessions can't modify the same row mid-update — a realistic safeguard against race conditions in a banking system.

**Audit trigger scope (`trg_audit_accounts2`)**
Only tracks `UPDATE OF balance`, not every column change, because the audit requirement here is financial traceability, not general change-logging. This keeps the audit table focused and avoids noise from unrelated status updates.

**Trigger consolidation (`trg_default_txn_description`)**
An earlier draft had a `BEFORE INSERT` trigger that only defaulted `transaction_date` — redundant, since the column already has `DEFAULT SYSDATE` at the table level. That slot was replaced with a trigger that adds real value: auto-generating a description from `transaction_type` whenever the caller omits one, so no transaction row is ever left unexplained.

---

## Skills Demonstrated

- DDL: table design, constraints, sequences, indexes
- Transaction control: `COMMIT`, `ROLLBACK`, `SAVEPOINT`
- PL/SQL: functions, procedures, packages, triggers, cursors (simple, parameterized, `FOR UPDATE`)
- Exception handling: built-in and custom exceptions, centralized error logging
- `NULL`-aware business logic (`NVL`, three-valued logic)
- API design via function overloading (`pkg_bank_utils`)
- Audit/compliance thinking — every change is traceable

---

## How to Run

Modules must run in order, since each depends on the schema and objects created before it:

```
01_database_setup.sql        -- schema + seed data
02_plsql_fundamentals.sql    -- includes SET DEFINE OFF
03_functions.sql
04_procedures.sql
05_exception_handling.sql
06_cursors.sql
07_packages.sql
08_triggers.sql
```

In Oracle SQL Developer, each PL/SQL block is separated by `/` — use **F5** (Run Script) to execute a full file, or **F9** (Run Statement) to step through statement by statement.

---

## About Me

I'm Ramila, a final-year Information Security student building a portfolio in Oracle SQL/PL/SQL development, with a focus on banking-sector use cases.

Currently open to junior Oracle SQL/PL/SQL developer and data analyst roles.
