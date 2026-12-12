# FoodSafe Inspect — Phase IV Build Pack

**Course:** INSY 8311 — Database Development with PL/SQL  
**Student:** Nsabimana Simon Brice | **ID:** 27451 | **Group:** Thursday Group D  
**PDB:** `D_27451_BRICE_FOODSAFE_DB` | **Oracle:** 21c

## Status and use
This implementation pack is prepared from the Phase II logical data dictionary, the official Phase IV brief, and the profiling transcript supplied on 12 December 2026. It has **not yet been executed** in the student's Oracle database. Run the scripts in order, stop at errors, and retain actual Oracle outputs as evidence. The original CSVs are not included in this ZIP.

## Verified source profile
| Source | Rows | Columns | File size |
|---|---:|---:|---:|
| `restaurant-and-market-health-inspections.csv` | 67,573 | 20 | 15.96 MB |
| `restaurant-and-market-health-violations.csv` | 313,675 | 25 | 103.51 MB |

Profile: 67,573 unique inspection serials; 313,675 unique violation row IDs; zero duplicate keys; 13,545 facility IDs and 11,786 owner IDs in inspections; 143 employee IDs; two service codes; 79 violation codes. Pair `(serial_number, violation_code)` had zero duplicates. Four inspection grades and 57 violation grades were blank. The raw CSVs were read without modification.

## Model
Nine application tables: OWNER, FACILITY, INSPECTOR, SERVICE_TYPE, INSPECTION, VIOLATION_TYPE, INSPECTION_VIOLATION, REINSPECTION_TASK, ALERT. Two text-only staging tables: STG_INSPECTIONS (20 columns) and STG_VIOLATIONS (25 columns).

`OWNER.OWNER_LABEL` is generated as `OWNER-<owner_id>`; source `owner_name` is not copied to the normalized owner table. Facility attribute variants are resolved using the most frequent complete trimmed attribute combination per facility ID; ties break alphabetically. Violation descriptions are resolved using the most frequent description per violation code; ties break alphabetically. Raw CSV files remain unchanged.

## Run order
Connect to FoodSafe PDB as `BRICE_ADMIN` (`localhost:1521`, service `d_27451_brice_foodsafe_db`). Execute:
1. `database/ddl/01_create_tables.sql`
2. `database/ddl/02_constraints.sql`
3. `database/ddl/03_indexes.sql`
4. `database/ddl/04_views.sql`
5. `database/dml/05_staging_load.sql`
6. Import both CSVs into their matching staging tables using SQL Developer Import Data.
7. `database/dml/06_clean.sql`
8. `database/dml/07_load_tables.sql`
9. `database/tests/08_constraint_tests.sql`
10. `database/tests/09_cascade_tests.sql`
11. `database/tests/10_validation.sql`
12. `queries/phase4_queries.sql`

Run each with SQL*Plus `@D:/.../script.sql` or SQL Developer Run Script (F5). Stop and diagnose any error before proceeding.

## Import steps
1. Expand FoodSafe connection > Tables.
2. Right-click `STG_INSPECTIONS` > Import Data; select the original inspections CSV.
3. Use comma delimiter and mark first row as column headers. Map by exact names; every staging column is VARCHAR2.
4. Repeat for `STG_VIOLATIONS` with the original violations CSV.
5. Verify counts before cleaning: expected 67,573 and 313,675.
Do not import sample, column-profile, duplicate-pair, consistency or violation-analysis CSVs as source data. Do not import either original file twice.

## Expected main table counts after successful load
OWNER 11,786; FACILITY 13,545; INSPECTOR 143; SERVICE_TYPE 2; INSPECTION 67,573; VIOLATION_TYPE 79; INSPECTION_VIOLATION 313,675. Counts can differ if data quality checks reveal issues; investigate rather than suppress discrepancies.

## Referential actions
- INSPECTION_VIOLATION → INSPECTION: ON DELETE CASCADE.
- REINSPECTION_TASK.ASSIGNED_EMPLOYEE_ID → INSPECTOR: ON DELETE SET NULL.
- Historical references from INSPECTION use default NO ACTION.
- ALERT → REINSPECTION_TASK: ON DELETE CASCADE.
Oracle has no ON UPDATE CASCADE. Keep source identifiers stable; use a controlled transaction for exceptional corrections, or immutable surrogate keys in future designs.

## Indexes and views
Every FK column is indexed. A composite index supports `(facility_id, activity_date)`. A function-based index supports `UPPER(facility_name)`. Run `queries/index_plan_before.sql` before `03_indexes.sql`, then `queries/index_plan_after.sql`.
Views: `VW_INSPECTION_REPORT` (joined report), `VW_VIOLATION_SUMMARY` (GROUP BY), `VW_INSPECTION_READONLY` (WITH READ ONLY).

## Constraint testing
PK, FK, NOT NULL, UNIQUE and CHECK should reject invalid DML. DEFAULT is not a rejecting constraint; it supplies a value when omitted, so the test demonstrates `ALERT_STATUS` defaulting to PENDING.

## Known Phase III naming issue
The actual PDB is `D_27451_BRICE_FOODSAFE_DB`; a working guide mentioned `thu_27451_brice_foodsafe_db`. Do not rename during Phase IV. Confirm the expected group-prefix convention before submission.

## Repository reminder
The violations CSV is 103.51 MB, above GitHub's ordinary 100 MiB per-file limit. Use instructor-approved Git LFS or external-source instructions if the raw file is to be referenced in the repository.
