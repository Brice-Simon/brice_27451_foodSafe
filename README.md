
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

**View the interactive diagram:** [FoodSafe Inspect – Business Process Diagram](PASTE_THE_PHASE_I_DIAGRAM_URL_HERE)

The original editable diagrams.net file is also available at:

`docs/business_process/foodsafe_business_process.drawio`

**Project:** FoodSafe Inspect  
**Course:** INSY 8311 Final Practicum  
**Database:** Oracle Database 21c XE  
**Student ID:** 27451
