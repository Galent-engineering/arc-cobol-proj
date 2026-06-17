      ******************************************************************
      * ACCTREC - DCLGEN host structure for table ARCBANK.ACCOUNT.     *
      * COPY this into every program that reads or updates an account. *
      ******************************************************************
       01  DCLACCOUNT.
           05  ACCT-ID            PIC X(10).
           05  CUST-NAME          PIC X(40).
           05  ACCT-STATUS        PIC X(01).
           05  BALANCE            PIC S9(9)V99 COMP-3.
           05  INT-RATE-BP        PIC S9(4)    COMP.
           05  LAST-TXN-DATE      PIC X(10).
      *
      * ACCT-STATUS values: 'A' active, 'C' closed, 'F' frozen.
      * INT-RATE-BP is the annual interest rate in basis points.
