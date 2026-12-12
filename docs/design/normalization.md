# FOODS​AFE INSPECT

## Phase II – Data Sourcing, Normalization and Logical Database Design

**Project:** FoodSafe Inspect – Food Safety Inspection Management System  
**Student:** Brice Simon Nsabimana  
**Student ID:** 27451  
**Project Repository:** brice_27451_foodSafe  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Phase:** Phase II – Data Profiling and Logical Database Design

---

# 1. Introduction

This document presents the data profiling and normalization process undertaken for the FoodSafe Inspect database project.

The objective is to transform the original restaurant and market health inspection datasets into a structured relational database that reduces unnecessary data duplication, improves data integrity, and supports the proposed inspection management, re-inspection scheduling and alert management functions.

Two original CSV datasets were used:

1. `restaurant-and-market-health-inspections.csv`
2. `restaurant-and-market-health-violations.csv`

The normalization process follows these stages:

- Unnormalized Form (UNF)
- First Normal Form (1NF)
- Second Normal Form (2NF)
- Third Normal Form (3NF)

The final logical design separates inspection information, facility information, inspector references, service classifications, violation classifications and individual violation occurrences.

Additional operational entities are proposed for FoodSafe Inspect's re-inspection and alert functionality. These operational entities are distinguished from entities derived directly from the historical datasets.

# 2. Source Dataset Analysis

The original CSV files were examined using Python and pandas profiling scripts.

## 2.1 Inspection dataset

**File:** `restaurant-and-market-health-inspections.csv`

| Attribute | Result |
|---|---:|
| Total records | 67,573 |
| Total columns | 20 |
| Duplicate complete records | 0 |
| Unique serial numbers | 67,573 |
| Unique facility names | 12,071 |
| Unique employee IDs | 143 |
| Unique owner IDs | 11,786 |
| Unique service codes | 2 |
| Blank or whitespace-only grade values | 4 |
| Blank or whitespace-only program names | 0 |

## 2.2 Violation dataset

**File:** `restaurant-and-market-health-violations.csv`

| Attribute | Result |
|---|---:|
| Total records | 313,675 |
| Total columns | 25 |
| Duplicate complete records | 0 |
| Unique serial numbers | 62,013 |
| Unique violation codes | 79 |
| Unique violation descriptions | 75 |
| Unique employee IDs | 140 |
| Unique owner IDs | 11,502 |
| Unique service codes | 2 |
| Blank or whitespace-only grade values | 57 |
| Blank or whitespace-only program names | 118 |
| Unique row_id values | 313,675 |

## 2.3 Initial data quality observations

The profiling results revealed the following characteristics:

1. Facility and inspection information is repeated across violation records.
2. Inspection information is repeated when an inspection has multiple violations.
3. Violation descriptions are repeated across different inspection records.
4. One inspection may have multiple associated violation records.
5. Some inspections have no associated violation records.
6. Violation points are associated with individual violation occurrences and are not determined exclusively by the violation code.
7. Four inspection records and 57 violation records contain blank or whitespace-only grade values.
8. Seventy facility identifiers have multiple facility-name spellings.
9. Eight facility identifiers are associated with multiple owner identifiers.
10. The `record_id` field is not unique and should not automatically be used as a primary key.
11. The `row_id` field in the violations dataset contains 313,675 unique values.
12. Inspection dates are stored as text in timestamp-like formats and will require conversion during data cleaning.
13. ZIP code values contain different formats, including five-digit and ZIP+4 formats.
14. The inspection dataset contains no blank or whitespace-only values in `program_name`, based on the completed Excel verification.

The original raw datasets have been retained without modification. Data cleaning will be performed during the implementation phase.

# 3. Unnormalized Form (UNF)

The original source files contain information about inspections, facilities, owners, inspectors, services and violations.

For the purpose of demonstrating normalization, the two source datasets can be viewed as a combined inspection-and-violation structure.

When inspection information is combined with its violation records, the same inspection attributes are repeated for every violation associated with that inspection.

The following examples are taken from the actual source records for inspection `DA08R0TCU`.

## 3.1 UNF sample records

| serial_number | activity_date | facility_name | owner_name | employee_id | score | violation_code | violation_description | points |
|---|---|---|---|---|---:|---|---|---:|
| DA08R0TCU | 2018-03-30 | KRUANG TEDD | 5151 HOLLYWOOD LLC | EE0000857 | 92 | F030 | Food properly stored; food storage containers identified | 1 |
| DA08R0TCU | 2018-03-30 | KRUANG TEDD | 5151 HOLLYWOOD LLC | EE0000857 | 92 | F027 | Food separated and protected | 1 |
| DA08R0TCU | 2018-03-30 | KRUANG TEDD | 5151 HOLLYWOOD LLC | EE0000857 | 92 | F035 | Equipment/Utensils - approved; installed; clean; good repair, capacity | 1 |

*Source: Actual inspection and violation records from the supplied CSV datasets.*

## 3.2 Problems identified in UNF

The combined representation demonstrates the following problems:

- Inspection information is repeated for every associated violation.
- Facility information is repeated across inspection records.
- Owner information is repeated.
- Violation descriptions are repeated across different inspections.
- Repeated information increases the risk of inconsistent updates.
- Storing multiple violations in a single inspection record would create repeating groups.

**Dependency removed:** The repeating group of violations must be separated so that each violation occurrence is represented as an individual record.

# 4. First Normal Form (1NF)

First Normal Form requires that each field contains a single atomic value and that records can be individually identified.

The combined inspection-and-violation structure is separated into inspection-level records and individual violation-occurrence records.

## 4.1 INSPECTION – 1NF

The inspection information is represented separately.

| serial_number (PK) | activity_date | facility_id | employee_id | score | grade | service_code |
|---|---|---|---|---:|---|---|
| DAJ00E07B | 2017-12-29 | FA0170465 | EE0000923 | 95 | A | 1 |
| DAQOKRFZB | 2017-12-29 | FA0244690 | EE0000633 | 92 | A | 1 |
| DASJI4LUR | 2017-12-29 | FA0224109 | EE0000835 | 93 | A | 1 |

*Source: First three inspection records in the original inspections CSV.*

## 4.2 INSPECTION_VIOLATION – 1NF

Each row represents one violation occurrence associated with an inspection.

At this stage, the inspection serial number and violation code can identify an occurrence in the observed dataset. The source `row_id` is also retained as a unique occurrence identifier.

| row_id | serial_number | violation_code | points | violation_status |
|---|---|---|---:|---|
| DA08R0TCUF030 | DA08R0TCU | F030 | 1 | OUT OF COMPLIANCE |
| DA08R0TCUF027 | DA08R0TCU | F027 | 1 | OUT OF COMPLIANCE |
| DA08R0TCUF035 | DA08R0TCU | F035 | 1 | OUT OF COMPLIANCE |

*Source: Actual violation records for inspection DA08R0TCU.*

## 4.3 Changes achieved in 1NF

- Repeating violation groups are separated into individual records.
- Each inspection is represented by one inspection-level record.
- Each violation occurrence is represented by one row.
- The inspection serial number identifies an inspection.
- The violation occurrence retains its relationship to the original inspection.

**Dependency removed:** The repeating group of multiple violations within an inspection is separated into individual violation-occurrence records, making the values atomic.

# 5. Second Normal Form (2NF)

Second Normal Form requires that a relation satisfies 1NF and that every non-key attribute depends on the whole candidate key rather than only part of a composite candidate key.

The violation occurrence records have the following observed candidate key:

`(serial_number, violation_code)`

The following dependency applies to the observed data:

`(serial_number, violation_code) → points, violation_status`

However, violation descriptions depend on the violation code rather than on the complete inspection-and-violation combination.

The dependency is:

`violation_code → violation_description`

Therefore, storing the violation description repeatedly in the inspection-violation relation would create a partial dependency.

## 5.1 VIOLATION_TYPE

Violation classifications are moved into a separate table.

| violation_code (PK) | violation_description |
|---|---|
| F030 | Food properly stored; food storage containers identified |
| F027 | Food separated and protected |
| F035 | Equipment/Utensils - approved; installed; clean; good repair, capacity |

## 5.2 INSPECTION_VIOLATION

The occurrence table retains the inspection-specific violation information.

| row_id (PK) | serial_number (FK) | violation_code (FK) | points | violation_status |
|---|---|---|---:|---|
| DA08R0TCUF030 | DA08R0TCU | F030 | 1 | OUT OF COMPLIANCE |
| DA08R0TCUF027 | DA08R0TCU | F027 | 1 | OUT OF COMPLIANCE |
| DA08R0TCUF035 | DA08R0TCU | F035 | 1 | OUT OF COMPLIANCE |

The original source `row_id` is used as the primary key in the proposed logical design because it is unique across all 313,675 violation records.

The observed pair `(serial_number, violation_code)` is also unique in the supplied dataset. This should be verified and enforced as an additional uniqueness rule during implementation if appropriate.

## 5.3 Changes achieved in 2NF

- Violation descriptions are stored once in `VIOLATION_TYPE`.
- `INSPECTION_VIOLATION` stores the occurrence of a violation during a particular inspection.
- Points and violation status remain associated with the individual occurrence.
- The original unique `row_id` is preserved.

**Dependency removed:** The partial dependency `violation_code → violation_description` is removed by moving violation descriptions into `VIOLATION_TYPE`.

# 6. Third Normal Form (3NF)

Third Normal Form requires that a relation satisfies 2NF and that non-key attributes depend on the key, the whole key and nothing but the key.

The source data contains information about different business entities. These attributes are separated into related tables to reduce unnecessary duplication.

The following tables form the proposed source-derived logical design.

## 6.1 OWNER

Stores owner reference information.

| Attribute | Description |
|---|---|
| owner_id (PK) | Unique owner identifier |
| owner_label | Owner name or anonymised owner label |

Functional dependency:

`owner_id → owner_label`

Owner information is kept separate from inspection records.

Because eight facility identifiers are associated with multiple owner identifiers, the design does not assume that one facility has only one owner throughout the historical dataset.

Owner information is therefore associated with individual inspection records.

## 6.2 FACILITY

Stores restaurant and market facility information.

| Attribute | Description |
|---|---|
| facility_id (PK) | Unique facility identifier |
| facility_name | Facility name |
| facility_address | Physical address |
| facility_city | City |
| facility_state | State |
| facility_zip | Postal code |

Functional dependency proposed:

`facility_id → facility attributes`

The source data shows that 70 facility identifiers have multiple facility-name spellings. This inconsistency must be reviewed during data cleaning before treating facility names as fully standardized.

The facility identifier is used as the principal business identifier.

## 6.3 INSPECTOR

Stores inspector reference information.

| Attribute | Description |
|---|---|
| employee_id (PK) | Unique inspector identifier |

Functional dependency:

`employee_id → inspector reference record`

The source datasets contain inspector identifiers but do not provide confirmed inspector email addresses or availability information.

Additional attributes may be introduced during implementation only when supported by the operational requirements.

## 6.4 SERVICE_TYPE

Stores inspection service classifications.

| Attribute | Description |
|---|---|
| service_code (PK) | Unique service code |
| service_description | Service description |

Functional dependency:

`service_code → service_description`

The service code and description are separated from the inspection table to avoid repeatedly storing the same service description.

## 6.5 INSPECTION

Stores inspection-level information.

| Attribute | Description |
|---|---|
| serial_number (PK) | Unique inspection identifier |
| activity_date | Date of inspection |
| score | Inspection score |
| grade | Inspection grade |
| facility_id (FK) | Inspected facility |
| owner_id (FK) | Owner recorded for the inspection |
| employee_id (FK) | Inspector identifier |
| service_code (FK) | Inspection service classification |
| pe_description | Programme element description |
| program_element_pe | Programme element identifier |
| program_name | Programme name |
| program_status | Programme status |
| record_id | Source programme record identifier |

Functional dependency:

`serial_number → inspection attributes`

The inspection table stores the owner identifier recorded for that particular inspection. This avoids incorrectly assuming that ownership is permanently determined by the facility identifier.

The source `record_id` is retained as a descriptive source field rather than being used as a primary key because it is not unique.

The programme-related fields are retained at inspection level pending confirmation of their functional dependencies. They are not separated into additional reference tables without sufficient evidence.

## 6.6 VIOLATION_TYPE

Stores violation classifications.

| Attribute | Description |
|---|---|
| violation_code (PK) | Unique violation identifier |
| violation_description | Violation description |

Functional dependency:

`violation_code → violation_description`

The profiling found 79 distinct violation codes and 75 distinct violation descriptions. The observed source data shows one description for each violation code.

## 6.7 INSPECTION_VIOLATION

Stores individual violations recorded during inspections.

| Attribute | Description |
|---|---|
| row_id (PK) | Unique violation occurrence identifier |
| serial_number (FK) | Associated inspection |
| violation_code (FK) | Associated violation classification |
| points | Points assigned to the violation |
| violation_status | Compliance status |

Functional dependency:

`row_id → serial_number, violation_code, points, violation_status`

The observed pair `(serial_number, violation_code)` is also unique in the supplied dataset.

This table resolves the one-to-many relationship between inspections and violation occurrences and links each occurrence to its violation classification.

# 7. Proposed Operational Tables for FoodSafe Inspect

The following tables are introduced to support the proposed FoodSafe Inspect system. They are not directly represented as entities in the two original historical CSV files.

They support the proposed re-inspection scheduling and alert management functions.

## 7.1 REINSPECTION_TASK

Stores re-inspection tasks created following inspection outcomes that require follow-up.

| Attribute | Description |
|---|---|
| task_id (PK) | Unique re-inspection task identifier |
| failed_serial_number (FK, UQ) | Original inspection requiring follow-up |
| created_date | Date the task was created |
| due_date | Scheduled re-inspection deadline |
| status | Current task status |
| assigned_employee_id (FK, optional) | Inspector assigned to the task |
| completed_serial_number (FK, optional) | Inspection completed for the task |
| completed_date (optional) | Date the re-inspection was completed |

The failed inspection and completed inspection references point to records in `INSPECTION`.

The proposed unique rule on `failed_serial_number` assumes that one failed inspection creates at most one re-inspection task. This rule should be reviewed against the final business requirements.

## 7.2 ALERT

Stores alerts generated by the automated monitoring process.

| Attribute | Description |
|---|---|
| alert_id (PK) | Unique alert identifier |
| task_id (FK) | Associated re-inspection task |
| alert_date | Date the alert was generated |
| alert_type | Alert classification |
| message | Alert message |
| alert_status | Alert delivery or processing status |

The `ALERT` table supports notifications concerning approaching deadlines, overdue tasks and other re-inspection events.

These operational tables will be implemented and validated in later project phases.

# 8. Functional Dependency Summary

| Table | Main functional dependency |
|---|---|
| OWNER | owner_id → owner_label |
| FACILITY | facility_id → facility attributes, subject to source data inconsistencies |
| INSPECTOR | employee_id → inspector reference record |
| SERVICE_TYPE | service_code → service_description |
| INSPECTION | serial_number → inspection attributes |
| VIOLATION_TYPE | violation_code → violation_description |
| INSPECTION_VIOLATION | row_id → violation occurrence attributes |
| REINSPECTION_TASK | task_id → task attributes |
| ALERT | alert_id → alert attributes |

The functional dependencies for the source-derived entities are based on the observed identifiers and the proposed logical design. Operational dependencies are based on the proposed system structure.

# 9. Raw Field-to-Target Mapping

The following mapping identifies where the original source fields are represented in the proposed relational design.

## 9.1 Inspection CSV mapping

| Original field | Target table | Target column |
|---|---|---|
| serial_number | INSPECTION | serial_number |
| activity_date | INSPECTION | activity_date |
| facility_name | FACILITY | facility_name |
| score | INSPECTION | score |
| grade | INSPECTION | grade |
| service_code | SERVICE_TYPE / INSPECTION | service_code |
| service_description | SERVICE_TYPE | service_description |
| employee_id | INSPECTOR / INSPECTION | employee_id |
| facility_address | FACILITY | facility_address |
| facility_city | FACILITY | facility_city |
| facility_id | FACILITY / INSPECTION | facility_id |
| facility_state | FACILITY | facility_state |
| facility_zip | FACILITY | facility_zip |
| owner_id | OWNER / INSPECTION | owner_id |
| owner_name | OWNER | owner_label |
| pe_description | INSPECTION | pe_description |
| program_element_pe | INSPECTION | program_element_pe |
| program_name | INSPECTION | program_name |
| program_status | INSPECTION | program_status |
| record_id | INSPECTION | record_id |

## 9.2 Violations CSV mapping

| Original field | Target table | Target column |
|---|---|---|
| serial_number | INSPECTION_VIOLATION | serial_number |
| activity_date | INSPECTION | activity_date |
| facility_name | FACILITY | facility_name |
| violation_code | VIOLATION_TYPE / INSPECTION_VIOLATION | violation_code |
| violation_description | VIOLATION_TYPE | violation_description |
| violation_status | INSPECTION_VIOLATION | violation_status |
| points | INSPECTION_VIOLATION | points |
| grade | INSPECTION | grade |
| facility_address | FACILITY | facility_address |
| facility_city | FACILITY | facility_city |
| facility_id | FACILITY / INSPECTION | facility_id |
| facility_state | FACILITY | facility_state |
| facility_zip | FACILITY | facility_zip |
| employee_id | INSPECTOR / INSPECTION | employee_id |
| owner_id | OWNER / INSPECTION | owner_id |
| owner_name | OWNER | owner_label |
| pe_description | INSPECTION | pe_description |
| program_element_pe | INSPECTION | program_element_pe |
| program_name | INSPECTION | program_name |
| program_status | INSPECTION | program_status |
| record_id | INSPECTION | record_id |
| score | INSPECTION | score |
| service_code | SERVICE_TYPE / INSPECTION | service_code |
| service_description | SERVICE_TYPE | service_description |
| row_id | INSPECTION_VIOLATION | row_id |

The repeated inspection and facility fields in the violations CSV are not stored as separate copies in the final relational model. They are represented through the corresponding inspection and facility relationships.

# 10. Data Type Conversion and Cleaning Checklist

The following conversions and checks will be considered during the implementation and cleaning phase.

| Source field | Current representation | Required treatment |
|---|---|---|
| activity_date | Text timestamp | Convert to DATE |
| score | Text numeric value | Convert to NUMBER |
| points | Text numeric value | Convert to NUMBER |
| program_element_pe | Text identifier | Validate before conversion; preserve identifier formatting |
| facility_zip | Text | Retain as text to preserve postal formatting |
| grade | Text | Validate permitted values and handle blanks |
| service_code | Text identifier | Validate and retain consistent identifier format |
| employee_id | Text identifier | Retain as text |
| owner_id | Text identifier | Retain as text |
| facility_id | Text identifier | Retain as text |
| serial_number | Text identifier | Retain as text |
| row_id | Text identifier | Retain as text |
| violation_code | Text identifier | Retain as text |

The cleaning phase will also address:

- Blank or whitespace-only values.
- Inconsistent facility-name spellings.
- Inconsistent ZIP code formats.
- Programme-related data consistency.
- Personal information requiring anonymisation in accordance with the assignment instructions.
- Referential integrity between inspection and violation records.

The raw source files will remain unchanged.

# 11. Relationship and Cardinality Summary

The proposed logical relationships are:

| Parent entity | Child entity | Relationship | Optionality |
|---|---|---|---|
| FACILITY | INSPECTION | One-to-many | A facility may have zero or many inspections; each inspection references one facility. |
| OWNER | INSPECTION | One-to-many | An owner may be associated with zero or many inspections; each inspection references one recorded owner. |
| INSPECTOR | INSPECTION | One-to-many | An inspector may conduct zero or many inspections; each inspection references one inspector. |
| SERVICE_TYPE | INSPECTION | One-to-many | A service type may be used by zero or many inspections; each inspection references one service type. |
| INSPECTION | INSPECTION_VIOLATION | One-to-many | An inspection may have zero or many violation occurrences; each occurrence belongs to one inspection. |
| VIOLATION_TYPE | INSPECTION_VIOLATION | One-to-many | A violation type may occur zero or many times; each occurrence references one violation type. |
| INSPECTION | REINSPECTION_TASK | One-to-zero-or-one | An inspection may generate a re-inspection task as the failed inspection. |
| INSPECTOR | REINSPECTION_TASK | One-to-many | An inspector may be assigned zero or many re-inspection tasks. |
| REINSPECTION_TASK | ALERT | One-to-many | A task may generate zero or many alerts. |

The `REINSPECTION_TASK` entity also has an optional relationship to `INSPECTION` through `completed_serial_number`, identifying the inspection that completes the task. This is separate from the failed-inspection relationship.

These relationships should be represented using crow's-foot notation in the logical ERD.

# 12. Normalization Summary

| Stage | Main transformation | Result |
|---|---|---|
| UNF | Combined inspection and violation information | Repeated inspection attributes and violation groups |
| 1NF | Separate inspection records and individual violation occurrences | Atomic values and individual records |
| 2NF | Separate violation descriptions from occurrence records | Removal of the partial dependency on violation code |
| 3NF | Separate facility, owner, inspector, service and violation reference information | Reduced duplication and clearer entity relationships |

# 13. Conclusion

The normalization process provides a logical foundation for the FoodSafe Inspect database.

The original datasets contain 67,573 inspection records and 313,675 violation records. Profiling identified repeated information, blank grade values, inconsistent facility names and other data quality issues that must be addressed during implementation.

The inspection dataset contains four blank or whitespace-only grade values. The completed missing-value verification also confirmed zero blank or whitespace-only values in its `program_name` field.

The proposed relational design separates the major entities and establishes relationships through primary and foreign keys.

The design also distinguishes historical inspection data from the additional operational entities required for re-inspection scheduling and alert management.

The resulting logical model will guide the physical database design and Oracle implementation in the subsequent project phases.

---

**End of Phase II Normalization Document**