------------------------------------------------------------------------
-- ARCBANK Savings Account system - DB2 DDL
-- System of record for accounts plus an immutable transaction audit.
------------------------------------------------------------------------

CREATE DATABASE ARCBANK;

CREATE TABLESPACE ACCTTS IN ARCBANK
    USING STOGROUP SYSDEFLT
    LOCKSIZE ROW;

------------------------------------------------------------------------
-- ACCOUNT: one row per savings account (the system of record).
------------------------------------------------------------------------
CREATE TABLE ARCBANK.ACCOUNT (
    ACCT_ID        CHAR(10)       NOT NULL,
    CUST_NAME      VARCHAR(40)    NOT NULL,
    ACCT_STATUS    CHAR(1)        NOT NULL WITH DEFAULT 'A',
    BALANCE        DECIMAL(11,2)  NOT NULL WITH DEFAULT 0,
    INT_RATE_BP    SMALLINT       NOT NULL WITH DEFAULT 150,
    LAST_TXN_DATE  DATE,
    PRIMARY KEY (ACCT_ID)
) IN ARCBANK.ACCTTS;

CREATE UNIQUE INDEX ARCBANK.ACCT_PK
    ON ARCBANK.ACCOUNT (ACCT_ID);

------------------------------------------------------------------------
-- ACCT_TXN: audit of every balance-changing event (DP/WD/IN).
------------------------------------------------------------------------
CREATE TABLE ARCBANK.ACCT_TXN (
    TXN_ID         INTEGER        NOT NULL
                   GENERATED ALWAYS AS IDENTITY,
    ACCT_ID        CHAR(10)       NOT NULL,
    TXN_TYPE       CHAR(2)        NOT NULL,
    TXN_AMOUNT     DECIMAL(11,2)  NOT NULL,
    TXN_TS         TIMESTAMP      NOT NULL,
    PRIMARY KEY (TXN_ID),
    FOREIGN KEY (ACCT_ID) REFERENCES ARCBANK.ACCOUNT (ACCT_ID)
) IN ARCBANK.ACCTTS;

CREATE INDEX ARCBANK.TXN_ACCT_IX
    ON ARCBANK.ACCT_TXN (ACCT_ID, TXN_TS DESC);
