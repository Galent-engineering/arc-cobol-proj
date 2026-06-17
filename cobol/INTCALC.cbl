       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTCALC.
      *****************************************************************
      * INTCALC - Batch daily interest accrual.                      *
      * Cursors every active account, credits one day of interest,   *
      * writes an audit row, and emits a per-account report line.    *
      * Run nightly via the INTCALC JCL job.                         *
      *****************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE.
       01  RPT-REC                PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-INT-AMT             PIC S9(9)V99 COMP-3.
       01  WS-COUNT               PIC 9(7) VALUE 0.
       01  WS-EOF                 PIC X VALUE 'N'.
       01  WS-RPT-LINE.
           05  RL-ACCT            PIC X(10).
           05  FILLER             PIC X(02) VALUE SPACES.
           05  RL-INT             PIC ZZ,ZZ9.99.
           05  FILLER             PIC X(58) VALUE SPACES.
           EXEC SQL INCLUDE ACCTREC END-EXEC.
           EXEC SQL INCLUDE SQLCA   END-EXEC.
           EXEC SQL DECLARE ACCT-CUR CURSOR FOR
               SELECT ACCT_ID, BALANCE, INT_RATE_BP
                 FROM ARCBANK.ACCOUNT
                WHERE ACCT_STATUS = 'A'
           END-EXEC.
       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN OUTPUT RPT-FILE.
           EXEC SQL OPEN ACCT-CUR END-EXEC.
           PERFORM UNTIL WS-EOF = 'Y'
               EXEC SQL
                   FETCH ACCT-CUR
                    INTO :ACCT-ID, :BALANCE, :INT-RATE-BP
               END-EXEC
               IF SQLCODE = 100
                   MOVE 'Y' TO WS-EOF
               ELSE
                   PERFORM 1000-ACCRUE-INTEREST
               END-IF
           END-PERFORM.
           EXEC SQL CLOSE ACCT-CUR END-EXEC.
           MOVE SPACES TO RPT-REC.
           STRING 'ACCOUNTS PROCESSED: ' DELIMITED BY SIZE
                  WS-COUNT             DELIMITED BY SIZE
               INTO RPT-REC.
           WRITE RPT-REC.
           CLOSE RPT-FILE.
           GOBACK.
      *
       1000-ACCRUE-INTEREST.
      *    daily interest = balance * (rate_bp / 10000) / 365 days
           COMPUTE WS-INT-AMT ROUNDED =
               BALANCE * INT-RATE-BP / 10000 / 365.
           EXEC SQL
               UPDATE ARCBANK.ACCOUNT
                  SET BALANCE = BALANCE + :WS-INT-AMT
                WHERE ACCT_ID = :ACCT-ID
           END-EXEC.
           EXEC SQL
               INSERT INTO ARCBANK.ACCT_TXN
                   (ACCT_ID, TXN_TYPE, TXN_AMOUNT, TXN_TS)
               VALUES (:ACCT-ID, 'IN', :WS-INT-AMT, CURRENT TIMESTAMP)
           END-EXEC.
           MOVE ACCT-ID    TO RL-ACCT.
           MOVE WS-INT-AMT TO RL-INT.
           MOVE WS-RPT-LINE TO RPT-REC.
           WRITE RPT-REC.
           ADD 1 TO WS-COUNT.
