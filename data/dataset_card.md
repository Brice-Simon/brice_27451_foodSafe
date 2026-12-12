# FoodSafe Inspect – Dataset Card

## 1. Dataset Overview

This project uses the Los Angeles Restaurant and Market Health Inspection dataset. It contains restaurant and market inspection records and associated health code violations.

The dataset is used to design a relational database for FoodSafe Inspect, a restaurant hygiene inspection and re-inspection scheduling system.

Two related datasets are used: an inspections dataset and a violations dataset.

## 2. Data Source

- **Dataset name:** LA Restaurant & Market Health Data
- **Publisher:** City of Los Angeles (`cityofLA`), as listed on Kaggle
- **Source platform:** Kaggle
- **Source link:** https://www.kaggle.com/datasets/cityofLA/la-restaurant-market-health-data
- **Original data context:** Los Angeles County restaurant and market health inspection records.

## 3. Licence and Usage

The Kaggle dataset page identifies the licence as "Other (specified in description)" and describes the underlying government data as public-domain material.

The original source and licence conditions should be checked before redistribution or publication. This project retains the downloaded source files without modification.

## 4. File Information

Two CSV files are used:

| File | Records | Columns | Approximate size |
|---|---:|---:|---:|
| restaurant-and-market-health-inspections.csv | 67,573 | 20 | 16.0 MB |
| restaurant-and-market-health-violations.csv | 313,675 | 25 | 103.5 MB |
| **Total records** | **381,248** | | **119.5 MB** |

- **Format:** CSV (Comma-Separated Values)
- **Storage location:** `data/raw/`
- **Download date:** 24 November 2026, based on the file modification dates shown in the project folder. Confirm this against the actual download date.
- **Original inspection data period:** 1 July 2015 to 31 July 2018.
- **Original violation data period:** 1 October 2015 to 31 July 2018.

## 5. Record Definition

### 5.1 Inspections file

One record represents one restaurant or market health inspection. It includes information such as the inspection serial number, inspection date, facility details, inspection score, grade, inspector identifier and inspection programme information.

### 5.2 Violations file

One record represents one health code violation associated with an inspection. It includes the inspection serial number, violation code, violation description, violation status and points assigned.

The two datasets are related through `serial_number`.

One inspection may have multiple violation records, while some inspections have no associated violation records.

## 6. Initial Data Quality Assessment

The initial profiling produced the following results:

| Quality check | Inspections | Violations |
|---|---:|---:|
| Total records | 67,573 | 313,675 |
| Total columns | 20 | 25 |
| Fully duplicated rows | 0 | 0 |
| Unique primary source identifiers | 67,573 serial numbers | 313,675 row IDs |
| Blank or whitespace-only grade values | 4 | 57 |

Additional findings:

- Seventy facility identifiers have multiple facility-name spellings.
- Eight facility identifiers are associated with multiple owner identifiers.
- ZIP code values contain different formats, including five-digit and ZIP+4 formats.
- Violation status values are inconsistent: 313,673 records are recorded as `OUT OF COMPLIANCE`, while two records contain other status values.
- Inspection dates are stored as text in timestamp-like formats and will require date conversion during cleaning.
- There are 79 distinct violation codes.
- A total of 62,013 distinct inspection serial numbers appear in the violations dataset.
- A total of 5,560 inspection records have no associated violation records in the violations dataset.

These findings are recorded for later data cleaning. The original raw datasets have not been modified.

## 7. Privacy and Anonymisation

The source fields must be reviewed for personal information, particularly owner names and employee identifiers.

Where owner names identify individuals or employee identifiers can identify individual inspectors, these details must be anonymised in the appropriate working or submission copy, in accordance with the assignment requirements.

The retained original source files in `data/raw/` must remain unchanged. Any anonymised working or submission copies should be stored separately and clearly identified.

## 8. Intended Use

The datasets will support:

- Relational database design and normalization.
- Restaurant and facility inspection management.
- Recording inspection findings and violations.
- Linking inspections to multiple violation records.
- Designing re-inspection scheduling and alert functionality.

The historical dataset is used as the source for the database design. FoodSafe Inspect's operational scheduling and alert functionality will be implemented as part of the project.

## 9. Limitations

The datasets represent historical inspection records from Los Angeles and do not directly represent current restaurant inspection activities in Rwanda.

Some source fields contain missing values and inconsistent formats. These limitations will be considered during the database design and implementation process.

The proposed re-inspection scheduling and alert entities are additional system requirements and are not directly supplied as operational records by the historical datasets.