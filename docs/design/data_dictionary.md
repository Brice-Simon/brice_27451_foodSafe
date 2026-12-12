\# FoodSafe Inspect – Logical Database Data Dictionary



\*\*Project:\*\* FoodSafe Inspect  

\*\*Document:\*\* Logical Database Data Dictionary  

\*\*Version:\*\* 1.2  

\*\*Phase:\*\* Phase II – Data Sourcing, Normalization and Logical Design



\---



\## 1. Introduction



This data dictionary describes the logical database structure proposed for the FoodSafe Inspect system.



It defines the entities, attributes, primary keys, foreign keys, uniqueness requirements, mandatory and optional attributes, and relationships within the proposed database.



The design is based on the restaurant and market health inspection and violation datasets analyzed during Phase II. Additional operational entities are included to support the proposed re-inspection scheduling and automated alert functionality.



This document presents the logical database design. Physical database data types, field sizes, Oracle-specific definitions and implementation constraints will be established during the physical database design and implementation phase.



\## 2. OWNER



Stores owner information associated with historical inspection records.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| owner\_id | PK | Required; Unique | Source identifier assigned to a facility owner |

| owner\_label | | Required | An anonymised or non-identifying label representing the owner |



\*\*Design note:\*\* Owner information is associated with individual inspection records because the source data shows that some facility identifiers are associated with multiple owner identifiers. The design therefore does not assume that a facility has had only one owner throughout the historical period.



\## 3. FACILITY



Stores information about restaurants and market facilities.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| facility\_id | PK | Required; Unique | Unique source identifier for a restaurant or market facility |

| facility\_name | | Required; subject to source quality checks | Name of the restaurant or market |

| facility\_address | | Required; subject to source quality checks | Street address of the facility |

| facility\_city | | Required; subject to source quality checks | City where the facility is located |

| facility\_state | | Required; subject to source quality checks | State or administrative area |

| facility\_zip | | Required; subject to format validation | Postal or ZIP code of the facility |



\*\*Design note:\*\* The facility identifier is used as the primary key because facility names contain spelling variations for some identifiers. Postal code formats also vary in the source data and will require appropriate validation during data preparation.



\## 4. INSPECTOR



Stores inspector identifiers associated with inspection records.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| employee\_id | PK | Required; Unique | Source identifier for the inspector or employee who conducted an inspection |



\*\*Design note:\*\* The source dataset provides employee identifiers but does not provide verified inspector email addresses or active-status information. Such attributes are therefore excluded from this logical design.



\## 5. SERVICE\_TYPE



Stores inspection service classifications.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| service\_code | PK | Required; Unique | Identifier for an inspection service type |

| service\_description | | Required; Unique in the observed source data | Description of the inspection service |



The service code identifies the inspection service classification, while the service description explains the type of service represented by the code.



\## 6. INSPECTION



Stores information about restaurant and market health inspections.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| serial\_number | PK | Required; Unique | Unique identifier for an inspection |

| activity\_date | | Required; subject to date validation | Date on which the inspection took place |

| score | | Required; subject to validation | Score assigned to the inspection |

| grade | | Optional; four blank or whitespace-only values identified in the source | Grade assigned to the inspection |

| facility\_id | FK | Required; subject to source validation | References the facility inspected in FACILITY |

| owner\_id | FK | Required; zero missing values confirmed | References the owner associated with the inspection in OWNER |

| employee\_id | FK | Required; zero missing values confirmed | References the inspector in INSPECTOR |

| service\_code | FK | Required; zero missing values confirmed | References the inspection service classification in SERVICE\_TYPE |

| pe\_description | | Required status to be confirmed | Description of the programme element |

| program\_element\_pe | | Required status to be confirmed | Programme element identifier |

| program\_name | | Required status to be confirmed | Name of the inspection programme |

| program\_status | | Required status to be confirmed | Status of the inspection programme |

| record\_id | | Optional / source-dependent | Source record identifier associated with the inspection |



\*\*Design notes:\*\*



1\. `serial\_number` uniquely identifies an inspection and serves as its primary key.

2\. `facility\_id`, `owner\_id`, `employee\_id` and `service\_code` reference their respective parent entities.

3\. The completeness of `owner\_id`, `employee\_id` and `service\_code` was checked against all 67,573 inspection records. Each field returned zero missing or whitespace-only values.

4\. Four inspection records contain blank or whitespace-only grade values. Therefore, `grade` is treated as optional.

5\. The mandatory status and functional dependencies of the programme attributes require further verification before final implementation.

6\. `record\_id` is retained as a source attribute, but it is not used as the primary key because it is not unique across inspection records.



\## 7. VIOLATION\_TYPE



Stores the catalogue of health code violation types.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| violation\_code | PK | Required; Unique | Identifier for a type of health code violation |

| violation\_description | | Required | Description of the health code violation |



The violation code identifies the type of violation, while the description provides its corresponding explanation.



\## 8. INSPECTION\_VIOLATION



Records individual violation occurrences associated with inspections. This entity links INSPECTION and VIOLATION\_TYPE.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| row\_id | PK | Required; Unique | Unique source identifier for an individual violation record |

| serial\_number | FK | Required | References the inspection in INSPECTION |

| violation\_code | FK | Required | References the violation type in VIOLATION\_TYPE |

| points | | Required; subject to validation | Points assigned to the recorded violation |

| violation\_status | | Required; subject to source validation | Compliance status of the recorded violation |



\*\*Design notes:\*\*



1\. `row\_id` is used as the primary key because it uniquely identifies individual violation records in the source dataset.

2\. `serial\_number` links each violation occurrence to its corresponding inspection.

3\. `violation\_code` identifies the relevant violation type.

4\. `points` and `violation\_status` describe the individual occurrence and therefore belong to this entity rather than VIOLATION\_TYPE.

5\. One inspection may have zero or multiple violation occurrences.



\## 9. REINSPECTION\_TASK



Stores operational re-inspection tasks generated when an inspection requires follow-up.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| task\_id | PK | Required; Unique | Unique identifier for a re-inspection task |

| failed\_serial\_number | FK | Required; Unique | References the original inspection that triggered the follow-up task |

| created\_date | | Required | Date on which the re-inspection task was created |

| due\_date | | Required | Deadline for completing the re-inspection |

| status | | Required | Current status of the re-inspection task |

| assigned\_employee\_id | FK | Optional | References the inspector assigned to the task in INSPECTOR |

| completed\_serial\_number | FK | Optional; Unique when provided | References the inspection that completed the follow-up task |

| completed\_date | | Optional | Date on which the follow-up task was completed |



\*\*Design notes:\*\*



1\. `task\_id` uniquely identifies each re-inspection task.

2\. `failed\_serial\_number` references the original inspection that requires follow-up.

3\. The unique requirement on `failed\_serial\_number` supports a design of no more than one follow-up task per original inspection.

4\. `assigned\_employee\_id` is optional because a task may be created before an inspector is assigned.

5\. `completed\_serial\_number` and `completed\_date` remain optional until the re-inspection has been completed.

6\. A completed task should have both a completed inspection reference and a completion date.



\## 10. ALERT



Stores alerts generated in relation to re-inspection tasks.



| Attribute | Key | Required / Unique | Description |

|---|---|---|---|

| alert\_id | PK | Required; Unique | Unique identifier for an alert |

| task\_id | FK | Required | References the re-inspection task in REINSPECTION\_TASK |

| alert\_date | | Required | Date and time the alert was generated |

| alert\_type | | Required | Classification of the alert |

| message | | Required | Message or notification content |

| alert\_status | | Required | Current processing or delivery status of the alert |



\*\*Design note:\*\* An alert is associated with a re-inspection task. A task may generate multiple alerts, for example, when reminders or overdue notifications are required.



\## 11. Primary Key Summary



| Entity | Primary Key |

|---|---|

| OWNER | owner\_id |

| FACILITY | facility\_id |

| INSPECTOR | employee\_id |

| SERVICE\_TYPE | service\_code |

| INSPECTION | serial\_number |

| VIOLATION\_TYPE | violation\_code |

| INSPECTION\_VIOLATION | row\_id |

| REINSPECTION\_TASK | task\_id |

| ALERT | alert\_id |



\## 12. Foreign Key Summary



| Entity | Foreign Key | Referenced Entity |

|---|---|---|

| INSPECTION | facility\_id | FACILITY.facility\_id |

| INSPECTION | owner\_id | OWNER.owner\_id |

| INSPECTION | employee\_id | INSPECTOR.employee\_id |

| INSPECTION | service\_code | SERVICE\_TYPE.service\_code |

| INSPECTION\_VIOLATION | serial\_number | INSPECTION.serial\_number |

| INSPECTION\_VIOLATION | violation\_code | VIOLATION\_TYPE.violation\_code |

| REINSPECTION\_TASK | failed\_serial\_number | INSPECTION.serial\_number |

| REINSPECTION\_TASK | assigned\_employee\_id | INSPECTOR.employee\_id |

| REINSPECTION\_TASK | completed\_serial\_number | INSPECTION.serial\_number |

| ALERT | task\_id | REINSPECTION\_TASK.task\_id |



\## 13. Relationships and Cardinality



The logical database design contains the following relationships:



1\. One OWNER may be associated with many INSPECTION records. Each INSPECTION references one OWNER.

2\. One FACILITY may have many INSPECTION records. Each INSPECTION concerns one FACILITY.

3\. One INSPECTOR may conduct many INSPECTION records. Each INSPECTION references one INSPECTOR.

4\. One SERVICE\_TYPE may classify many INSPECTION records. Each INSPECTION references one SERVICE\_TYPE.

5\. One INSPECTION may have zero or many INSPECTION\_VIOLATION records. Each violation occurrence belongs to one INSPECTION.

6\. One VIOLATION\_TYPE may appear in zero or many INSPECTION\_VIOLATION records. Each violation occurrence references one VIOLATION\_TYPE.

7\. One failed INSPECTION may generate zero or one REINSPECTION\_TASK. Each task references one failed inspection.

8\. One INSPECTOR may be assigned zero or many REINSPECTION\_TASK records. A task may have zero or one assigned inspector.

9\. One completed INSPECTION may be associated with a re-inspection task. A task may have no completed inspection until the follow-up is performed.

10\. One REINSPECTION\_TASK may generate zero or many ALERT records. Each ALERT belongs to one REINSPECTION\_TASK.



\## 14. Data Integrity Considerations



The following integrity rules are proposed for the database:



1\. Every entity must have a primary key.

2\. Foreign keys must reference existing records in their respective parent entities.

3\. Inspection serial numbers must be unique.

4\. Each violation occurrence must have a unique source row identifier.

5\. Violation points must not be negative.

6\. Inspection scores must be validated against the applicable source scoring rules.

7\. Re-inspection due dates must not precede task creation dates.

8\. A completed re-inspection task should have a completed inspection reference and completion date.

9\. An alert must be associated with a valid re-inspection task.

10\. Optional attributes must permit missing values where the business rules allow them.

11\. Required attributes must be populated before a record is accepted.

12\. Unique constraints must be applied to attributes identified as unique in the logical design.



The final physical implementation and validation constraints will be established during the physical database design and implementation phase.



\## 15. Design Notes and Limitations



\- The source datasets contain historical restaurant and market health inspection and violation records. They do not directly represent current inspection operations in Rwanda.

\- The inspection dataset contains 67,573 records and 20 columns, while the violation dataset contains 313,675 records and 25 columns.

\- No fully duplicated rows were identified in either dataset during the initial profiling.

\- Four inspection records contain blank or whitespace-only grade values.

\- Seventy facility identifiers have multiple facility-name spellings. The facility identifier is therefore used as the facility key, while name inconsistencies are documented for subsequent data cleaning.

\- Eight facility identifiers are associated with multiple owner identifiers. Owner information is therefore associated with individual inspection records rather than assuming that each facility has only one owner throughout the historical period.

\- ZIP code values contain different formats, including five-digit and ZIP+4 formats. These require validation during data preparation.

\- Inspection dates are stored in timestamp-like text formats and require appropriate date conversion during implementation.

\- The source violation status field contains inconsistent values. These values should be reviewed and standardized during data preparation without changing the retained original source files.

\- `row\_id` is retained as the primary identifier for individual violation records.

\- REINSPECTION\_TASK and ALERT are proposed operational entities for FoodSafe Inspect. They are not direct record types supplied by the historical source CSV files.

\- Personal names and other identifying information must be anonymised in appropriate working or submission copies where required by the assignment. The retained original raw files must remain unchanged.

\- The mandatory status of the programme attributes and the completeness of `record\_id` remain subject to further source-data verification.



\## 16. Conclusion



This logical data dictionary provides a structured reference for the FoodSafe Inspect database design.



It identifies the entities, attributes, primary keys, foreign keys, uniqueness requirements, optionality and relationships needed to support inspection management, violation recording, re-inspection scheduling and alert generation.



The design separates historical source-derived entities from the additional operational entities proposed for the FoodSafe Inspect system.



This document is intended to be used alongside the normalization report and logical ERD during the subsequent physical database design and implementation phase.



\---



\*\*End of Phase II Logical Database Data Dictionary\*\*

