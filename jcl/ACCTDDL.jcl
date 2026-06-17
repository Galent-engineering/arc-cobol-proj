//ACCTDDL  JOB (ARCBANK),'CREATE TABLES',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//*********************************************************************
//* Create the ACCOUNT + ACCT_TXN tables by running the DDL through  *
//* the DB2 batch dynamic-SQL processor (DSNTIAD).                    *
//*********************************************************************
//DDL      EXEC PGM=IKJEFT01,DYNAMNBR=20
//STEPLIB  DD DSN=DB2P.SDSNLOAD,DISP=SHR
//SYSTSPRT DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DSN=ARCBANK.SRCLIB(ACCOUNT),DISP=SHR
//SYSTSIN  DD *
  DSN SYSTEM(DB2P)
  RUN  PROGRAM(DSNTIAD) PLAN(DSNTIA12) -
       LIB('DB2P.RUNLIB.LOAD')
  END
/*
