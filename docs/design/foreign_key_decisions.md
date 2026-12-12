# FoodSafe Inspect — Foreign-Key Decisions

| FK | Child | Parent | Rule | Reason |
|---|---|---|---|---|
| FK_INSPECTION_FACILITY | INSPECTION | FACILITY | NO ACTION | Preserve facility references in historical inspection records. |
| FK_INSPECTION_OWNER | INSPECTION | OWNER | NO ACTION | Preserve historical owner attribution. |
| FK_INSPECTION_INSPECTOR | INSPECTION | INSPECTOR | NO ACTION | Preserve who conducted a historical inspection. |
| FK_INSPECTION_SERVICE | INSPECTION | SERVICE_TYPE | NO ACTION | Retain service classifications used by history. |
| FK_INSPVIOL_INSPECTION | INSPECTION_VIOLATION | INSPECTION | ON DELETE CASCADE | An occurrence cannot exist without its inspection. |
| FK_INSPVIOL_VTYPE | INSPECTION_VIOLATION | VIOLATION_TYPE | NO ACTION | Retain violation types referenced by occurrences. |
| FK_TASK_FAILED_INSP | REINSPECTION_TASK | INSPECTION | NO ACTION | Preserve the source inspection that triggered follow-up. |
| FK_TASK_ASSIGNED_INSP | REINSPECTION_TASK | INSPECTOR | ON DELETE SET NULL | The task remains when an inspector is removed. |
| FK_TASK_COMPLETED_INSP | REINSPECTION_TASK | INSPECTION | NO ACTION | Preserve completed inspection history. |
| FK_ALERT_TASK | ALERT | REINSPECTION_TASK | ON DELETE CASCADE | Alerts depend on their task. |

## ON UPDATE
Oracle does not implement `ON UPDATE CASCADE`. Source identifiers are treated as stable keys and should not normally change. If correction is unavoidable, identify all dependent rows and perform the correction in a controlled transaction, validating every relationship before commit. Future designs can use immutable surrogate primary keys to reduce dependence on externally supplied identifiers.

## Test strategy
- CASCADE: delete a test inspection and confirm its test violation row is deleted; delete a test task and confirm its alert is deleted.
- SET NULL: delete a test inspector assigned only to a test task and confirm `assigned_employee_id` becomes NULL.
- NO ACTION: attempt to delete a test facility referenced by a test inspection and capture ORA-02292.
- All test fixtures end with ROLLBACK.
