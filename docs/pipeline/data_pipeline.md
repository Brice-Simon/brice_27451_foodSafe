# FoodSafe Inspect – Data Pipeline

```mermaid
flowchart TD
    A["Raw LA Inspection Dataset"] --> B["Python Data Profiling"]
    A2["Raw LA Violations Dataset"] --> B
    B --> C["Data Quality Analysis"]
    C --> D["Oracle Staging Table"]
    D --> E["Data Cleaning and Transformation"]
    E --> F["Relational Database Tables"]
    F --> G["Constraints, Indexes and Views"]
    G --> H["PL/SQL Procedures, Functions and Packages"]
    H --> I["Inspection Analytics"]
    H --> J["Reinspection Task Management"]
    J --> K["Oracle Scheduler"]
    K --> L["Due-Soon and Overdue Alerts"]
    L --> M["Flask Dashboard"]
    I --> M
