# FoodSafe Inspect Ã¢â‚¬â€œ Phase V: PL/SQL Programming

**Student:** Nsabimana Simon Brice
**Student ID:** 27451
**Group:** Thursday Group D
**Course:** INSY 8311 - Database Development with PL/SQL
**Academic Year:** 2026Ã¢â‚¬â€œ2027
**Database:** Oracle Database 21c
**PDB:** D_27451_BRICE_FOODSAFE_DB

---

## 1. Phase V Overview

Phase V implements database-side business logic and analytical processing for FoodSafe Inspect. The work includes stored procedures, functions, a PL/SQL package, bulk processing, transaction management, exception handling, and analytical queries using Oracle window functions.

The implementation builds on the existing FoodSafe Inspect schema and loaded inspection data. It does not recreate the tables or reload the dataset.

## 2. Stored Procedures

The project includes four stored procedures:

| Procedure | Business purpose | Main parameters |
|---|---|---|
| PR_CREATE_REINSPECTION | Creates a reinspection task for an eligible failed inspection. | Failed inspection serial number, due date, task ID OUT, eligible grade |
| PR_ASSIGN_REINSPECTION | Assigns a pending reinspection task to an inspector. | Task ID and inspector employee ID |
| PR_COMPLETE_REINSPECTION | Records completion information for an assigned reinspection task. | Task ID and completion inspection serial number |
| PR_GENERATE_ALERT | Creates an alert associated with a reinspection task. | Task ID, alert type, message and alert ID OUT |

These procedures centralize validation and data modification in Oracle. This supports consistent enforcement of business rules regardless of which application or client invokes the database.

The procedures do not commit automatically. Transaction control is left to the calling application or session.

**Implementation limitation:** PR_COMPLETE_REINSPECTION uses an existing inspection serial number as the completion reference. It records the supplied reference but does not independently establish that the inspection occurred after the original failed inspection. This distinction should be considered if the business process is extended.

## 3. Stored Functions

Five functions support inspection lookups, calculations, and validation.

| Function | Purpose |
|---|---|
| FN_GET_INSPECTION_GRADE | Retrieves the grade associated with an inspection. |
| FN_COUNT_VIOLATIONS | Counts violation records associated with an inspection. |
| FN_GET_TOTAL_POINTS | Calculates the total violation points for an inspection. |
| FN_GET_FACILITY_SCORE | Calculates the average inspection score for a facility. |
| FN_IS_REINSPECTION_OVERDUE | Checks whether a reinspection task is overdue. |

Functions allow reusable database calculations and lookups. They reduce duplicated SQL logic in applications and reports.

The implementation uses database column types where appropriate so that variables remain aligned with the underlying schema.

## 4. Package Design

**Package:** PKG_FOODSAFE_OPERATIONS

The package contains the public procedure:

`PR_CREATE_REINSPECTION_BATCH`

It accepts a due date, a maximum batch size, and an OUT parameter reporting the number of tasks created.

The package body also contains the private procedure:

`PR_VALIDATE_BATCH_INPUT`

This private procedure validates the due date and batch size. It is not declared in the package specification and therefore cannot be called directly by external users of the package.

The package separates its public interface from its internal validation logic. This improves encapsulation and makes the package easier to maintain.

## 5. Explicit Cursor and Bulk Processing

The batch procedure uses an explicit cursor to identify Grade C inspections that do not already have a reinspection task.

The processing uses:

- `BULK COLLECT` to fetch multiple inspection serial numbers into a PL/SQL collection.
- `LIMIT` to control the number of rows fetched in each batch.
- `FORALL` to perform bulk inserts into REINSPECTION_TASK.
- `SQL%ROWCOUNT` to track the number of rows inserted.

The package test processed 332 eligible inspections. The test then rolled back the transaction, returning REINSPECTION_TASK to its original count of zero.

The batch procedure does not issue COMMIT. The caller remains responsible for deciding whether to commit or roll back the work.

## 6. Adapting to Column Data Type or Size Changes

The implementation uses schema-anchored declarations such as `%TYPE` and collection types based on table columns where appropriate.

For example, the package collection uses:

`INSPECTION.SERIAL_NUMBER%TYPE`

This reduces the risk of a mismatch if the underlying column's data type or size changes.

For records containing several columns, `%ROWTYPE` can be used to anchor a PL/SQL record to a table or cursor structure.

When a schema change occurs, dependent procedures, functions, packages, constraints, and applications must still be reviewed and recompiled or retested. Anchored declarations reduce manual changes but do not remove the need for impact analysis.

## 7. Values That May Change and Avoiding Hardcoding

Values likely to change include:

- Reinspection eligibility grade.
- Reinspection due date.
- Maximum batch size.
- Alert type and message.
- Task status and other controlled business values.

The reinspection creation procedure accepts an eligibility grade parameter with a default value. The batch package accepts a due date and maximum batch size as parameters.

The batch size is validated within the allowed range of 1 to 500. The due date is supplied by the caller rather than being fixed to a particular number of days.

Business rules that are expected to change frequently should eventually be stored in configuration tables rather than scattered through program code.

## 8. Exception Handling

The procedures and functions validate expected conditions and raise understandable application errors for invalid inputs or missing records.

Examples observed during testing include:

| Error | Meaning |
|---|---|
| ORA-20102 | Inspection record was not found. |
| ORA-20121 | Inspection serial number is required. |
| ORA-20132 | Facility was not found. |
| ORA-20142 | Reinspection task was not found. |

The package uses application errors for invalid batch input and unexpected batch-processing failures:

| Error | Meaning |
|---|---|
| ORA-20501 | A due date is required. |
| ORA-20502 | The due date cannot be in the past. |
| ORA-20503 | Batch size must be between 1 and 500. |
| ORA-20599 | Batch reinspection creation failed. |

Predefined Oracle exceptions such as `NO_DATA_FOUND` and `OTHERS` are used where appropriate. User-defined application errors provide meaningful messages to callers.

Errors should not be silently ignored. Unexpected errors should be raised again after appropriate transaction cleanup.

## 9. Transaction Management

Transaction control is intentionally placed with the caller for the individual business procedures. This allows multiple operations to be treated as one logical transaction.

The package establishes a savepoint before batch processing. If an error occurs during the batch, the package rolls back to that savepoint and raises an application error.

The package does not commit successful processing. The calling session can decide to commit or roll back.

The test scripts demonstrate `SAVEPOINT` and `ROLLBACK`. A successful multi-step procedure test was also rolled back, and the task and alert records created during that test were confirmed absent afterward.

A production application should commit only after all required operations in its business transaction have succeeded.

## 10. Analytical Queries and Business Meaning

Five analytical queries use Oracle window functions.

| Query | Window function | Business question and value |
|---|---|---|
| 01 Ã¢â‚¬â€œ Facility ranking | RANK() | Ranks facilities by average inspection score, helping identify higher- and lower-scoring facilities. |
| 02 Ã¢â‚¬â€œ Latest inspection | ROW_NUMBER() | Selects the most recent inspection per facility, supporting current facility review. |
| 03 Ã¢â‚¬â€œ Previous inspection comparison | LAG() | Compares each inspection score with the previous inspection at the same facility, showing score changes over time. |
| 04 Ã¢â‚¬â€œ Cumulative inspections | SUM() OVER() | Shows daily and cumulative inspection volumes, supporting workload and activity analysis. |
| 05 Ã¢â‚¬â€œ Violation frequency | DENSE_RANK() | Ranks violation types by frequency, helping identify recurring public-health compliance issues. |

`RANK()` assigns the same rank to tied values and leaves gaps in subsequent rank numbers. `DENSE_RANK()` assigns the same rank to ties without leaving gaps. `ROW_NUMBER()` assigns a unique sequence within each facility partition. `LAG()` retrieves the preceding score in the ordered inspection history. The cumulative `SUM()` uses an ordered window from the first row through the current row.

The queries provide decision-support information without modifying the source records.

## 11. Testing and Verification

The implementation was tested using valid inputs, invalid inputs, lookup failures, and transaction rollback.

### Function tests

Observed results included:

- Grade lookup for inspection DACLR09EL returned C.
- Violation count for DACLR09EL returned 12.
- Total violation points for DACLR09EL returned 22.
- Facility average score calculations returned results.
- Invalid inspection, NULL input, invalid facility, and invalid task tests raised their expected application errors.

### Procedure transaction test

The multi-step procedure test created a reinspection task, assigned an inspector, completed the task, and generated an alert. The transaction was rolled back. Follow-up queries confirmed that the test task and alert were absent.

### Package test

The package processed 332 eligible inspections. After rollback, the task table returned to zero rows.

### Compilation verification

The package specification and body compiled successfully and were reported as VALID. The package USER_ERRORS query returned no rows.

The final validation script checks the current PDB, required PL/SQL objects, compilation errors, and table counts.

## 12. Proving Compilation

Oracle's `USER_OBJECTS` view provides object status. A status of `VALID` indicates that the object is valid in the current schema.

Oracle's `USER_ERRORS` view provides compilation diagnostics. A query returning no rows for the relevant objects indicates that no stored compilation errors are recorded for those objects.

The final validation script queries both views.

## 13. Naming Conventions

The following naming conventions are used:

| Object | Convention | Example |
|---|---|---|
| Procedures | PR_ | PR_CREATE_REINSPECTION |
| Functions | FN_ | FN_GET_TOTAL_POINTS |
| Packages | PKG_ | PKG_FOODSAFE_OPERATIONS |
| Cursors | C_ | C_ELIGIBLE_INSPECTIONS |
| Parameters | P_ | P_DUE_DATE |
| Local variables | V_ | V_CREATED_COUNT |
| Constants | C_ | C_MAX_BATCH_SIZE |
| User-defined application errors | ORA-20xxx | ORA-20501 |

Names are descriptive and use uppercase words separated by underscores.

## 14. Conclusion

Phase V adds reusable PL/SQL business logic, database-side validation, bulk processing, transaction management, exception handling, and analytical reporting to FoodSafe Inspect.

The implementation builds on the existing database schema and inspection data. Final submission should include the SQL source files, test scripts, this README, final validation output, and screenshots showing the database environment and test evidence.

