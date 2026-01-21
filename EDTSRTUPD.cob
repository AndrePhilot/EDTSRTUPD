      *****************************************************************
      * Program name:    EDTSRTUPD                               
      * Original author: ANDREPHILOT                                
      *
      * Maintenence Log                                              
      * Date      Author        Maintenance Requirement               
      * --------- ------------  --------------------------------------- 
      * 26/11/25 ANDREPHILOT  Created for COBOL class         
      *                                                               
      *REMARKS.
      * This program reads receipt transactions, validates and edits
      * them, and then sorts the valid transactions by item number.
      * Valid transactions are released to SORTWORK; invalid ones are
      * written to the ERRTRAN file.
      *
      * After sorting, the program reads the sorted transactions in
      * order and merges them with the inventory master. For each
      * matching item the on-hand and on-order quantities are updated.
      * Updated master records are written to NEWMAST.
      *
      * If a transaction has no matching master record, an update-
      * error record is written to UPDERR. File status checks are
      * performed on all writes and processing stops on serious errors.
      *
      * Processing ends when both the master file and the sorted
      * transactions reach end-of-file.

      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID.  EDTSRTUPD.
       AUTHOR. ANDREPHILOT. 
       INSTALLATION. COBOL DEVELOPMENT CENTER. 
       DATE-WRITTEN. 26/11/25. 
       DATE-COMPILED. 26/11/25. 
       SECURITY. NON-CONFIDENTIAL.
      *****************************************************************
      *****************************************************************
       ENVIRONMENT DIVISION. 
       CONFIGURATION SECTION. 
       SOURCE-COMPUTER. IBM-3081. 
       OBJECT-COMPUTER. IBM-3081. 
       INPUT-OUTPUT SECTION.
       FILE-CONTROL. 
           SELECT OLDMAST ASSIGN TO OLDMAST.
           SELECT RCTTRAN ASSIGN TO RCTTRAN.
           SELECT ERRTRAN ASSIGN TO ERRTRAN
              FILE STATUS IS ERRTRAN-FILE-STATUS.
           SELECT NEWMAST ASSIGN TO NEWMAST
              FILE STATUS IS NEWMAST-FILE-STATUS.
           SELECT SORTWORK ASSIGN TO SORTWK01.
           SELECT UPDERR ASSIGN TO UPDERR
              FILE STATUS IS UPDERR-FILE-STATUS.
      *****************************************************************
      *****************************************************************
       DATA DIVISION.
       FILE SECTION. 
       FD  OLDMAST.
       01  OLD-MASTER-RECORD PIC X(70).
      *
       FD  RCTTRAN.
       01  TRANSACTION-RECORD PIC X(23).
      *
       FD  ERRTRAN.
       01  ERROR-TRANSACTION PIC X(23).
      *
       FD  NEWMAST.
       01  NEW-MASTER-RECORD PIC X(70).
      *
       SD  SORTWORK.
       01  SORT-WORK-AREA.
           05  SW-ITEM-NO PIC X(5).
           05  SW-RECEIPT-QUANTITY PIC 9(5).
      *
       FD  UPDERR.
       01  UPDATE-ERROR-TRANSACTION PIC X(10).
      *
      *****************************************************************
       WORKING-STORAGE SECTION.
       01  SWITCHES.
           05 ALL-RECORDS-PROCESSED-SWITCH  PIC X VALUE "N".
              88 ALL-RECORDS-PROCESSED            VALUE "Y".
           05 FIRST-EXECUTION-SWITCH PIC X VALUE "Y".
              88 FIRST-EXECUTION           VALUE "Y".
           05 TRANSACTION-EOF-SWITCH        PIC X VALUE "N".
              88 TRANSACTION-EOF                  VALUE "Y".
           05 VALID-TRANSACTION-SWITCH      PIC X VALUE "Y".
              88 VALID-TRANSACTION                VALUE "Y".
      *
       01  FILE-STATUS-FIELDS.
           05 NEWMAST-FILE-STATUS PIC XX.
              88 NEWMAST-SUCCESSFUL      VALUE "00".
           05 ERRTRAN-FILE-STATUS PIC XX.
              88 ERRTRAN-SUCCESSFUL      VALUE "00".
           05 UPDERR-FILE-STATUS PIC XX.
              88 UPDERR-SUCCESSFUL       VALUE "00".
      *
       01  RECEIPT-TRANSACTION.
           05 RT-ITEM-NO  PIC X(5).
           05 RT-VENDOR-NO   PIC X(5).
           05 RT-RECEIPT-DATE PIC X(8).
           05 RT-RECEIPT-QUANTITY-X PIC X(5).
           05 RT-RECEIPT-QUANTITY REDEFINES
              RT-RECEIPT-QUANTITY-X PIC 9(5).
      *
       01  RETURN-RECEIPT-TRANSACTION.
           05 RRT-ITEM-NO          PIC X(5).
           05 RRT-RECEIPT-QUANTITY PIC 9(5).
      *     
       01  INVENTORY-MASTER-RECORD.
           05 IM-ITEM-NO  PIC X(5).
           05 IM-DESCRIPTIVE-DATA.
              10 IM-ITEM-DESC   PIC X(40).
              10 IM-UNIT-COST   PIC S9(3)V99.
              10 IM-UNIT-PRICE  PIC S9(3)V99.
           05 IM-INVENTORY-DATA.
              10 IM-REORDER-POINT  PIC S9(5).
              10 IM-ON-HAND        PIC S9(5).
              10 IM-ON-ORDER       PIC S9(5).
      *****************************************************************
       PROCEDURE DIVISION.
      *
       000-UPDATE-INVENTORY-MASTER.
           OPEN INPUT  OLDMAST
                       RCTTRAN
                OUTPUT ERRTRAN
                       NEWMAST
                       UPDERR.
           SORT SORTWORK
              ON ASCENDING KEY SW-ITEM-NO
              INPUT PROCEDURE IS 100-EDIT-RECEIPT-TRANSACTIONS 
              OUTPUT PROCEDURE IS 400-UPDATE-INVENTORY-RECORDS.
           CLOSE OLDMAST 
                 RCTTRAN 
                 ERRTRAN 
                 NEWMAST
                 UPDERR.
           STOP RUN.
      *
       100-EDIT-RECEIPT-TRANSACTIONS.
           PERFORM 200-EDIT-RECEIPT-TRANSACTION
              UNTIL TRANSACTION-EOF.
      *
       200-EDIT-RECEIPT-TRANSACTION.
           PERFORM 210-READ-RECEIPT-TRANSACTION.
           IF NOT TRANSACTION-EOF
              PERFORM 220-EDIT-TRANSACTION-FIELDS
              IF VALID-TRANSACTION 
                 PERFORM 230-RELEASE-VALID-TRANSACTION
              ELSE
                 PERFORM 240-WRITE-ERROR-TRANSACTION.
      *
       210-READ-RECEIPT-TRANSACTION.
           READ RCTTRAN INTO RECEIPT-TRANSACTION 
              AT END
                 SET TRANSACTION-EOF TO TRUE.
      *
       220-EDIT-TRANSACTION-FIELDS.
           SET VALID-TRANSACTION TO TRUE.
           IF RT-ITEM-NO NOT NUMERIC
           OR RT-VENDOR-NO NOT NUMERIC 
           OR RT-RECEIPT-QUANTITY-X NOT NUMERIC 
              SET VALID-TRANSACTION TO FALSE.
      *
       230-RELEASE-VALID-TRANSACTION.
           MOVE RT-ITEM-NO TO SW-ITEM-NO.
           MOVE RT-RECEIPT-QUANTITY TO SW-RECEIPT-QUANTITY.
           RELEASE SORT-WORK-AREA.
      *
       240-WRITE-ERROR-TRANSACTION.
           WRITE ERROR-TRANSACTION
              FROM RECEIPT-TRANSACTION.
           IF NOT ERRTRAN-SUCCESSFUL
              DISPLAY "WRITE ERROR ON ERRTRAN FOR ITEM NUMBER "
                 RT-ITEM-NO 
              DISPLAY "FILE STATUS CODE IS "
                 ERRTRAN-FILE-STATUS
              SET ALL-RECORDS-PROCESSED TO TRUE.
      *
      *300-SORT-VALID-TRANSACTIONS a dud procedure for sorting
      *
       400-UPDATE-INVENTORY-RECORDS.
           MOVE LOW-VALUE TO IM-ITEM-NO.
           PERFORM 500-PROCESS-RECEIPT-TRANS
              UNTIL ALL-RECORDS-PROCESSED.
      *
       500-PROCESS-RECEIPT-TRANS.
           PERFORM 510-RETURN-RECEIPT-TRANSACTION
           PERFORM 520-PROCESS-INVENTORY-MASTER
              UNTIL IM-ITEM-NO >= RRT-ITEM-NO.
           IF IM-ITEM-NO = HIGH-VALUE 
              AND RRT-ITEM-NO = HIGH-VALUE
                 SET ALL-RECORDS-PROCESSED TO TRUE 
           ELSE
              IF IM-ITEM-NO = RRT-ITEM-NO 
                 PERFORM 550-APPLY-RECEIPT-TRANSACTION
              ELSE
                 PERFORM 560-UPDATE-ERROR-TRANSACTION.
      *
       510-RETURN-RECEIPT-TRANSACTION.
           RETURN SORTWORK INTO RETURN-RECEIPT-TRANSACTION  
              AT END
                 MOVE HIGH-VALUE TO RRT-ITEM-NO.
      *
       520-PROCESS-INVENTORY-MASTER.
           IF FIRST-EXECUTION
              PERFORM 530-READ-OLDMAST
              MOVE "N" TO FIRST-EXECUTION-SWITCH
           ELSE
              PERFORM 540-WRITE-NEWMAST
              PERFORM 530-READ-OLDMAST.
      *
       530-READ-OLDMAST.
           READ OLDMAST INTO INVENTORY-MASTER-RECORD 
              AT END
                 MOVE HIGH-VALUE TO IM-ITEM-NO.
      *
       540-WRITE-NEWMAST.
           WRITE NEW-MASTER-RECORD
              FROM INVENTORY-MASTER-RECORD.
           IF NOT NEWMAST-SUCCESSFUL
              DISPLAY "WRITE ERROR ON NEWMAST FOR ITEM NUMBER "
                 IM-ITEM-NO 
              DISPLAY "FILE STATUS CODE IS "
                 NEWMAST-FILE-STATUS
              SET ALL-RECORDS-PROCESSED TO TRUE.
      *
       550-APPLY-RECEIPT-TRANSACTION.
           ADD RRT-RECEIPT-QUANTITY TO IM-ON-HAND.
           SUBTRACT RRT-RECEIPT-QUANTITY FROM IM-ON-ORDER.
      *
       560-UPDATE-ERROR-TRANSACTION.
           WRITE UPDATE-ERROR-TRANSACTION
              FROM RETURN-RECEIPT-TRANSACTION.
           IF NOT UPDERR-SUCCESSFUL
              DISPLAY "WRITE ERROR UPDATE ON UPDERR FOR ITEM NUMBER "
                 RRT-ITEM-NO 
              DISPLAY "FILE STATUS CODE IS "
                 UPDERR-FILE-STATUS
              SET ALL-RECORDS-PROCESSED TO TRUE.
           