       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTUPD.
      *****************************************************************
      * ACCTUPD - CICS online deposit / withdrawal.                  *
      * Transaction AUPD. Validates account status and funds, posts  *
      * the balance change, and writes a row to the ACCT_TXN audit.  *
      *****************************************************************
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RESP                PIC S9(8) COMP.
       01  WS-MSG                 PIC X(60).
       01  WS-NEW-BAL             PIC S9(9)V99 COMP-3.
       01  WS-REQ.
           05  WS-REQ-ACCT        PIC X(10).
           05  WS-REQ-TYPE        PIC X(02).
           05  WS-REQ-AMT         PIC S9(7)V99.
           EXEC SQL INCLUDE ACCTREC END-EXEC.
           EXEC SQL INCLUDE SQLCA   END-EXEC.
       PROCEDURE DIVISION.
       0000-MAIN.
           EXEC CICS RECEIVE INTO(WS-REQ) LENGTH(21)
                RESP(WS-RESP) END-EXEC.
           MOVE WS-REQ-ACCT TO ACCT-ID.
           PERFORM 1000-READ-FOR-UPDATE.
           IF SQLCODE NOT = 0
               MOVE 'ACCOUNT NOT FOUND' TO WS-MSG
               PERFORM 9000-SEND-RETURN
           END-IF.
           IF ACCT-STATUS NOT = 'A'
               MOVE 'ACCOUNT NOT ACTIVE' TO WS-MSG
               PERFORM 9000-SEND-RETURN
           END-IF.
           EVALUATE WS-REQ-TYPE
               WHEN 'DP'
                   ADD WS-REQ-AMT TO BALANCE GIVING WS-NEW-BAL
               WHEN 'WD'
                   IF WS-REQ-AMT > BALANCE
                       MOVE 'INSUFFICIENT FUNDS' TO WS-MSG
                       PERFORM 9000-SEND-RETURN
                   END-IF
                   SUBTRACT WS-REQ-AMT FROM BALANCE GIVING WS-NEW-BAL
               WHEN OTHER
                   MOVE 'INVALID TRANSACTION TYPE' TO WS-MSG
                   PERFORM 9000-SEND-RETURN
           END-EVALUATE.
           PERFORM 2000-UPDATE-BALANCE.
           PERFORM 3000-WRITE-AUDIT.
           MOVE 'TRANSACTION POSTED' TO WS-MSG.
           PERFORM 9000-SEND-RETURN.
      *
       1000-READ-FOR-UPDATE.
           EXEC SQL
               SELECT ACCT_STATUS, BALANCE
                 INTO :ACCT-STATUS, :BALANCE
                 FROM ARCBANK.ACCOUNT
                WHERE ACCT_ID = :ACCT-ID
                FOR UPDATE OF BALANCE
           END-EXEC.
      *
       2000-UPDATE-BALANCE.
           EXEC SQL
               UPDATE ARCBANK.ACCOUNT
                  SET BALANCE       = :WS-NEW-BAL,
                      LAST_TXN_DATE = CURRENT DATE
                WHERE ACCT_ID = :ACCT-ID
           END-EXEC.
      *
       3000-WRITE-AUDIT.
           EXEC SQL
               INSERT INTO ARCBANK.ACCT_TXN
                   (ACCT_ID, TXN_TYPE, TXN_AMOUNT, TXN_TS)
               VALUES (:ACCT-ID, :WS-REQ-TYPE, :WS-REQ-AMT,
                       CURRENT TIMESTAMP)
           END-EXEC.
      *
       9000-SEND-RETURN.
           EXEC CICS SEND TEXT FROM(WS-MSG) LENGTH(60)
                RESP(WS-RESP) END-EXEC.
           EXEC CICS RETURN END-EXEC.
