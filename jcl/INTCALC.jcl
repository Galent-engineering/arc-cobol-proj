//INTCALC  JOB (ARCBANK),'DAILY INTEREST',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//*********************************************************************
//* Run the daily interest accrual batch program against DB2.        *
//* Scheduled nightly after online (CICS) is quiesced.               *
//*********************************************************************
//RUNINT   EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DSN=ARCBANK.LOADLIB,DISP=SHR
//RPTFILE  DD DSN=ARCBANK.INT.REPORT(+1),
//            DISP=(NEW,CATLG,DELETE),
//            SPACE=(TRK,(5,5),RLSE),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=8000)
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  RUN  PROGRAM(INTCALC) PLAN(INTCALC) LIB('ARCBANK.LOADLIB')
  END
/*
