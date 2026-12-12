# FoodSafe Inspect â€“ Phase V Test Results

**Student:** Nsabimana Simon Brice
**Student ID:** 27451
**Group:** Thursday Group D
**Project:** FoodSafe Inspect

## 1. Function tests

| Test | Expected result | Observed result | Status |
|---|---|---|---|
| Grade lookup for DACLR09EL | Grade C | C | PASS |
| Violation count for DACLR09EL | 12 | 12 | PASS |
| Total points for DACLR09EL | 22 | 22 | PASS |
| Facility average scores | Return facility averages | Five sample facilities returned averages | PASS |
| Invalid inspection | ORA-20102 | ORA-20102 | PASS |
| NULL inspection serial | ORA-20121 | ORA-20121 | PASS |
| Invalid facility | ORA-20132 | ORA-20132 | PASS |
| Invalid task | ORA-20142 | ORA-20142 | PASS |

## 2. Procedure transaction test

The procedure test created a reinspection task, assigned an inspector, completed the task, and generated an alert.

Observed test values:
- Failed inspection: DACLR09EL
- Completion reference inspection: DA5Y2L64H
- Inspector: EE0000006
- Created task ID: 6
- Created alert ID: 4

The test transaction was rolled back. Follow-up counts for the test task and alert were both zero.

Status: PASS.

## 3. Package and bulk processing test

| Measurement | Result |
|---|---:|
| Tasks before test | 0 |
| Tasks created by package | 332 |
| Tasks during test | 332 |
| Tasks after rollback | 0 |

The package used an explicit cursor, BULK COLLECT, and FORALL.

Status: PASS.

## 4. Analytical query verification

| Query | Function | Observed evidence | Status |
|---|---|---|---|
| 01 â€“ Facility ranking | RANK() | 13,545 rows selected; tied scores share ranks | PASS |
| 02 â€“ Latest inspection | ROW_NUMBER() | 13,545 rows selected; one latest row per facility | PASS |
| 03 â€“ Previous inspection comparison | LAG() | 67,573 rows selected; previous scores and changes displayed | PASS |
| 04 â€“ Cumulative inspections | SUM() OVER() | 860 rows selected in the captured output | PASS â€“ retain output |
| 05 â€“ Violation frequency ranking | DENSE_RANK() | 79 violation types returned; tied frequencies share ranks | PASS |

## 5. Compilation

The package specification and package body were both reported as VALID. The package USER_ERRORS query returned no rows.

Final compilation verification for all procedures, functions, and package objects must be retained with the final validation output.

## 6. Evidence still to attach

- Screenshot of the correct PDB name.
- Screenshot of procedure and function object compilation status.
- Screenshot of package specification and body status.
- Screenshot of USER_ERRORS with no rows.
- Screenshot of function and procedure test outputs.
- Screenshot of package bulk processing and rollback output.
- Screenshots or spool output for all five analytical queries.

Only mark the final submission complete after the remaining source-file and database validation checks have been performed.
