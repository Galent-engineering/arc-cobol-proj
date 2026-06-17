       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTINQ.
      *****************************************************************
      * ACCTINQ - CICS online account balance inquiry.               *
      * Transaction AINQ. Receives a 10-byte account id, looks up    *
      * the account in DB2, and sends back customer + balance.       *
      *****************************************************************
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESP                PIC S9(8) COMP.
       01  WS-MSG                 PIC X(60).
       01  WS-IN-ACCT             PIC X(10).
       01  WS-BAL-ED              PIC ZZ,ZZZ,ZZ9.99.
           EXEC SQL INCLUDE ACCTREC END-EXEC.
           EXEC SQL INCLUDE SQLCA   END-EXEC.
       PROCEDURE DIVISION.
       0000-MAIN.
           EXEC CICS RECEIVE INTO(WS-IN-ACCT) LENGTH(10)
                RESP(WS-RESP) END-EXEC.
           MOVE WS-IN-ACCT TO ACCT-ID.
           PERFORM 1000-READ-ACCOUNT.
           IF SQLCODE = 0
               MOVE BALANCE TO WS-BAL-ED
               STRING 'ACCT ' DELIMITED BY SIZE
                      ACCT-ID  DELIMITED BY SIZE
                      ' '      DELIMITED BY SIZE
                      CUST-NAME DELIMITED BY SIZE
                      ' BAL '  DELIMITED BY SIZE
                      WS-BAL-ED DELIMITED BY SIZE
                   INTO WS-MSG
           ELSE
               MOVE 'ACCOUNT NOT FOUND' TO WS-MSG
           END-IF.
           EXEC CICS SEND TEXT FROM(WS-MSG) LENGTH(60)
                RESP(WS-RESP) END-EXEC.
           EXEC CICS RETURN END-EXEC.
      *
       1000-READ-ACCOUNT.
           EXEC SQL
               SELECT CUST_NAME, ACCT_STATUS, BALANCE
                 INTO :CUST-NAME, :ACCT-STATUS, :BALANCE
                 FROM ARCBANK.ACCOUNT
                WHERE ACCT_ID = :ACCT-ID
           END-EXEC.
