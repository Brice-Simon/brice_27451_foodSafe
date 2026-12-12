
# FoodSafe Inspect
## Restaurant Hygiene Inspection and Re-Inspection Scheduler

**INSY 8311 Final Practicum Project – Oracle Database and PL/SQL**

## Student Information

- **Student:** Nsabimana Simon Brice
- **Student ID:** 27451

## 1. Project Overview

FoodSafe Inspect is a database-driven food safety inspection management system built around restaurant and market health inspection data.

The project focuses on organizing inspection records, managing violations, calculating inspection scores and grades, supporting inspection analysis, and monitoring facilities requiring reinspection.

It uses Oracle Database and PL/SQL, supported by Python-based data processing and a local web dashboard.

## 2. Problem Statement

Food safety inspectors may rely on paper records or spreadsheets to track restaurant visits and inspection outcomes. This can make it difficult to monitor failed businesses and identify when follow-up inspections are due.

FoodSafe Inspect provides a structured database system for managing inspection information and supporting reinspection monitoring.

## 3. Project Objectives

- Design and implement a structured relational database for food safety inspection data.
- Clean, transform, and load inspection datasets.
- Apply database normalization, constraints, indexes, and views.
- Develop PL/SQL procedures, functions, packages, and analytical queries.
- Evaluate database performance through execution plans and trace analysis.
- Implement automated reinspection alerts and a monitoring dashboard.

## 4. Data Source

The project uses the City of Los Angeles Restaurant and Market Health Inspection dataset.

**Source:** City of Los Angeles Open Data, via Kaggle.

https://www.kaggle.com/datasets/cityofLA/la-restaurant-market-health-data

## 5. Technology Stack

- **Database:** Oracle Database 21c Express Edition
- **Database programming:** SQL and PL/SQL
- **Data processing:** Python
- **Python libraries:** pandas, openpyxl, python-oracledb, Flask
- **Dashboard:** HTML, CSS, JavaScript and Flask
- **Diagrams:** diagrams.net
- **Version control:** Git and GitHub

## 6. Repository Structure

```text
FoodSafe-Inspect/
├── data/
│   └── raw/
├── database/
│   ├── setup/
│   ├── ddl/
│   ├── dml/
│   └── tests/
├── docs/
│   ├── business_process/
│   ├── design/
│   ├── performance/
│   ├── research/
│   ├── pipeline/
│   ├── presentation/
│   └── proposal/
├── innovation/
├── plsql/
│   ├── analytics/
│   ├── functions/
│   ├── packages/
│   ├── procedures/
│   └── triggers/
├── queries/
├── screenshots/
│   ├── phase0/
│   ├── phase1/
│   ├── phase2/
│   ├── phase3/
│   ├── phase4/
│   ├── phase5/
│   ├── phase6/
│   └── phase7/
├── scripts/
│   ├── data_loading/
│   └── data_profiling/
├── tests/
├── .gitignore
├── .gitattributes
└── README.md
```

## 7. Database Implementation

The project uses Oracle Database 21c XE and a dedicated pluggable database.

The database design includes entities for inspections, facilities, owners, inspectors, violations, and related operational records.

The implementation includes:

- Table creation and relational constraints.
- Indexes and database views.
- Data staging, cleaning, and loading.
- PL/SQL procedures and functions.
- PL/SQL packages and analytical queries.
- Database testing and validation.

## 8. Phase VII: Smart Automation and Dashboard

The Phase VII implementation introduces smart automation for reinspection monitoring.

Implemented components include:

- Reinspection task management.
- Automated generation of due-soon and overdue alerts.
- Duplicate alert prevention.
- An Oracle Scheduler job configured for daily execution.
- A Flask dashboard connected to Oracle.
- Monitoring of reinspection tasks, alerts, and scheduler status.

The dashboard is intended for local academic demonstration and runs at:

`http://127.0.0.1:5000`

## 9. Running the Dashboard

Requirements:

- Python 3.10 or newer.
- Oracle Database running and accessible.
- The FoodSafe Oracle PDB configured.
- Dependencies installed from `innovation/requirements.txt`.
- Oracle credentials configured through environment variables.

For detailed setup and troubleshooting, see `innovation/README.md`.

Do not commit database passwords or other credentials.

## 10. Documentation and Evidence

The `docs/` directory contains project research, database design, business-process documentation, performance reports, and phase-specific documentation.

The `screenshots/` directory contains implementation and testing evidence organized by project phase.

## 11. Data and Reproducibility

The original datasets are stored under `data/raw/`.

The large violations dataset is tracked using Git Large File Storage (Git LFS). Users cloning the repository should have Git LFS installed to retrieve the original dataset.

Database setup scripts are located in `database/setup/`. SQL scripts for schema creation, data loading, and testing are organized in their respective directories.

## 12. Planned Innovation

The project explores smart automation through scheduler-based monitoring, alerts, and dashboard integration to support more effective reinspection management.

---

## Phase I: Business Process Diagram

The Phase I business process diagram illustrates the FoodSafe Inspect business workflow.

**View the interactive diagram:** [FoodSafe Inspect – Business Process Diagram]([PASTE_THE_PHASE_I_DIAGRAM_URL_HERE](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=foodsafe_business_process.drawio&dark=auto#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))

The original editable diagrams.net file is also available at:

`docs/business_process/foodsafe_business_process.drawio`

**Project:** FoodSafe Inspect  
**Course:** INSY 8311 Final Practicum  
**Database:** Oracle Database 21c XE  
**Student ID:** 27451
