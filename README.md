\# FoodSafe Inspect



\*\*A Database-Driven Food Safety Inspection Management System\*\*



\## Project Overview



FoodSafe Inspect is a database project built around restaurant and market health inspection data. It focuses on organizing inspection records, managing violations, supporting inspection analysis, and improving the monitoring of facilities requiring reinspection.



The project uses Oracle Database and PL/SQL, supported by Python-based data loading and a local web dashboard.



\## Objectives



\- Design and implement a structured relational database for food safety inspection data.

\- Clean, transform, and load inspection datasets.

\- Apply database normalization, constraints, indexes, and views.

\- Develop PL/SQL procedures, functions, packages, and analytical queries.

\- Evaluate database performance through execution plans and trace analysis.

\- Implement automated reinspection alerts and a monitoring dashboard.



\## Technology Stack



\- \*\*Database:\*\* Oracle Database 21c Express Edition

\- \*\*Database programming:\*\* SQL and PL/SQL

\- \*\*Data processing:\*\* Python

\- \*\*Python libraries:\*\* pandas, openpyxl, python-oracledb, Flask

\- \*\*Dashboard:\*\* HTML, CSS, JavaScript and Flask

\- \*\*Diagrams:\*\* diagrams.net

\- \*\*Version control:\*\* Git and GitHub



\## Repository Structure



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

│   ├── business\_process/

│   ├── design/

│   ├── performance/

│   ├── pipeline/

│   ├── presentation/

│   ├── proposal/

│   └── research/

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

│   ├── data\_loading/

│   └── data\_profiling/

├── tests/

├── .gitignore

└── README.md

```



\## Database



The project uses Oracle Database 21c XE and a dedicated pluggable database.



The database design includes entities for inspections, facilities, owners, inspectors, violations, and related operational records.



The implementation includes:



\- Table creation and relational constraints.

\- Indexes and views.

\- Data staging, cleaning, and loading.

\- PL/SQL procedures and functions.

\- PL/SQL packages and analytical queries.

\- Database testing and validation.



\## Phase VII: Smart Automation and Dashboard



The Phase VII implementation includes:



\- Reinspection task management.

\- Automated generation of due-soon and overdue alerts.

\- An Oracle Scheduler job configured for daily execution.

\- A Flask dashboard connected to Oracle.

\- Monitoring of reinspection tasks, alerts, and scheduler status.



The dashboard is intended for local academic demonstration and runs on `127.0.0.1:5000`.



\## Running the Dashboard



Requirements:



\- Python 3.10 or newer.

\- Oracle Database running and accessible.

\- The FoodSafe Oracle PDB configured.

\- Dependencies installed from `innovation/requirements.txt`.



For detailed setup and troubleshooting, see `innovation/README.md`.



Do not commit database passwords or other credentials.



\## Documentation and Evidence



The `docs/` directory contains project research, database design, business-process documentation, performance reports, and phase-specific documentation.



The `screenshots/` directory is reserved for genuine implementation and testing evidence from each project phase.



\## Data and Reproducibility



The project uses restaurant and market health inspection datasets.



The original datasets are stored under `data/raw/`. Large datasets may need to be obtained separately if they exceed GitHub's file-size limits.



Database setup scripts are located in `database/setup/`. SQL scripts for schema creation, data loading, and testing are organized in their respective directories.



\## Academic Project



\*\*Project:\*\* FoodSafe Inspect  

\*\*Database:\*\* Oracle Database 21c XE  

\*\*Purpose:\*\* Academic database development and implementation project.





