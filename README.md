# EDTSRTUPD – Edit, Sort, and Update Inventory Master (COBOL)

## Overview
EDTSRTUPD is a batch-oriented COBOL program that processes receipt transactions to update an inventory master file.  
The program validates incoming transactions, sorts valid records by item number, and applies the updates to the master file. Invalid or unmatched transactions are written to error files.

This program demonstrates classic mainframe batch-processing patterns commonly found in enterprise COBOL systems.

---

## Program Information
- Program ID: EDTSRTUPD
- Author: Andre Philot
- Date Written: November 26, 2025
- Installation: COBOL Development Center
- Language: COBOL
- Security: Non-Confidential

---

## Business Purpose
The program updates inventory quantities based on receipt transactions:
- Valid receipt transactions increase on-hand inventory
- Corresponding on-order quantities are reduced
- Transactions with errors or without matching master records are logged for review

Processing continues until both the inventory master file and the sorted transaction file reach end-of-file.

---

## Input and Output Files

### Input Files
- OLDMAST  
  Inventory master file containing existing inventory records
- RCTTRAN  
  Receipt transaction file containing incoming inventory transactions

### Output Files
- NEWMAST  
  Updated inventory master file
- ERRTRAN  
  File containing invalid receipt transactions
- UPDERR  
  File containing valid transactions with no matching master record

### Sort File
- SORTWORK  
  Temporary sort work file used to sort valid transactions by item number

---

## Processing Logic
1. Open all required input and output files.
2. Read receipt transactions from RCTTRAN.
3. Validate transaction fields (item number, vendor number, quantity).
4. Write invalid transactions to ERRTRAN.
5. Release valid transactions to SORTWORK.
6. Sort valid transactions by item number.
7. Merge sorted transactions with OLDMAST.
8. Update on-hand and on-order quantities for matching items.
9. Write updated records to NEWMAST.
10. Write update-error records to UPDERR when no matching master exists.
11. Perform file status checking on all writes.
12. Terminate processing on serious file errors.

---

## Key COBOL Concepts Demonstrated
- Batch file processing
- Sequential file I/O
- Internal SORT with INPUT and OUTPUT procedures
- Data validation and editing
- Merge logic between transaction and master files
- File status checking and error handling
- Use of 88-level condition names
- Working-storage switches and flags
- REDEFINES usage
- Structured PERFORM logic

---

## Error Handling
- Invalid receipt transactions are written to ERRTRAN.
- Transactions without matching master records are written to UPDERR.
- File status codes are checked after each write.
- Processing halts if a serious file error is encountered.

---

## Execution Environment
- Designed for IBM mainframe environments
- Tested with IBM-compatible COBOL compilers
- Uses standard sequential files and internal SORT utility

---

## Notes
- This program is intended for instructional and training purposes.
- File layouts are simplified for classroom use.
- No restart or recovery logic is implemented.
- Assumes input files are correctly sequenced and formatted.

---

## License
This program is provided for educational use.
You are free to study, modify, and extend it as part of your COBOL and mainframe learning journey.