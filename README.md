# ARCBANK — Savings Account System (COBOL / CICS / DB2 / JCL)

A minimal mainframe savings-account application, used as a sample legacy
codebase for app-modernization (cloud-native target state).

## What it does
Customers have savings accounts. Tellers inquire balances and post
deposits/withdrawals online (CICS), and a nightly batch job accrues
interest on every active account.

## Components
| File | Type | Role |
|------|------|------|
| `db2/ACCOUNT.sql` | DB2 DDL | `ACCOUNT` (system of record) + `ACCT_TXN` (audit) tables |
| `copybook/ACCTREC.cpy` | Copybook | DCLGEN host structure for `ACCOUNT` |
| `cobol/ACCTINQ.cbl` | CICS online (trans `AINQ`) | Account balance inquiry |
| `cobol/ACCTUPD.cbl` | CICS online (trans `AUPD`) | Deposit / withdrawal with validation |
| `cobol/INTCALC.cbl` | Batch | Daily interest accrual + report |
| `jcl/INTCALC.jcl` | JCL | Runs `INTCALC` against DB2 |
| `jcl/ACCTDDL.jcl` | JCL | Creates the DB2 tables |

## Data model
- `ACCOUNT(ACCT_ID, CUST_NAME, ACCT_STATUS, BALANCE, INT_RATE_BP, LAST_TXN_DATE)`
- `ACCT_TXN(TXN_ID, ACCT_ID, TXN_TYPE, TXN_AMOUNT, TXN_TS)` — `TXN_TYPE`: `DP` / `WD` / `IN`

## Online transactions
- **AINQ** → `ACCTINQ`: returns customer + balance for an account.
- **AUPD** → `ACCTUPD`: posts a deposit (`DP`) or withdrawal (`WD`); rejects
  inactive accounts, invalid types, and overdrafts.

## Batch
- **INTCALC**: cursors active accounts, credits daily interest
  (`balance × rate_bp / 10000 / 365`), writes an audit row + a report line per account.
