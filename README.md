
# GoVentes BI — ETL & Data Warehouse Project

![SQL Server](https://img.shields.io/badge/SQL_Server-Database-CC2927)
![SSIS](https://img.shields.io/badge/SSIS-ETL-512BD4)
![SQL](https://img.shields.io/badge/SQL-T--SQL-blue)
![Data Warehouse](https://img.shields.io/badge/Data_Warehouse-SCD_Type_2-orange)
![Status](https://img.shields.io/badge/ETL-Completed-success)

## 1. Project Overview

GoVentes BI is an academic Business Intelligence project focused on designing and implementing a multi-layer data integration and warehousing solution for sales analysis.

The project transforms operational sales data into structured, consistent, and analysis-ready information using Microsoft SQL Server, SQL Server Integration Services (SSIS), and dimensional modeling.

The solution implements incremental loading, historical data management, data quality controls, and error handling.

## 2. Project Objectives

- Design a multi-layer Business Intelligence architecture.
- Develop an ETL pipeline using SSIS.
- Integrate and consolidate operational sales data.
- Implement incremental loading to prevent duplicate records.
- Manage historical changes using Slowly Changing Dimension Type 2 (SCD2).
- Build a dimensional data mart based on a star schema.
- Ensure data quality and referential integrity.
- Prepare reliable data for future Power BI reporting.

## 3. Solution Architecture

```text
Operational Database (goventes)
             |
             v
       SSIS ETL Pipeline
             |
             v
    Staging (goventes_STG)
             |
             v
 Data Warehouse (goventes_DWH)
             |
             v
    Data Mart (goventes_DM)
             |
             v
   Power BI (Future Extension)
```

### Architecture Layers

| Layer | Database | Purpose |
|---|---|---|
| Source | goventes | Operational sales data |
| Staging | goventes_STG | Temporary extraction and preparation |
| Data Warehouse | goventes_DWH | Data integration and historical management |
| Data Mart | goventes_DM | Dimensional modeling and analytical queries |

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| Microsoft SQL Server | Database management |
| SQL Server Integration Services | ETL development |
| SQL Server Management Studio | Database administration and validation |
| Visual Studio | SSIS package development |
| T-SQL | Data transformation and loading |
| SCD Type 2 | Historical data management |
| Star Schema | Dimensional data modeling |

## 5. ETL Pipeline

The SSIS package is organized into four main processing stages:

### Stage 1 — Staging Cleanup

- Remove previously extracted staging records.
- Prepare staging tables for a new execution.

### Stage 2 — Staging Loading

Extract operational data from the following source tables:

- branch
- product
- retailer_contact
- order_header
- order_details

### Stage 3 — Data Warehouse Loading

- Integrate source records.
- Implement incremental insertion.
- Prevent duplicate business records.
- Track historical branch changes using SCD Type 2.

### Stage 4 — Data Mart Loading

- Populate dimension tables.
- Synchronize historical branch versions.
- Resolve dimension keys.
- Populate the sales fact table.
- Reject records with invalid shipping dates.

### ETL Control Flow

![ETL Architecture](Screenshots/01_ETL_Architecture.png)

### Successful Execution

![ETL Execution](Screenshots/02_ETL_Execution.png)

## 6. Dimensional Modeling

The data mart follows a star schema architecture with one central fact table and four dimensions.

### Fact Table

**Fact_Ventes**

Stores sales transactions at the order-detail level and connects sales measures to their associated dimensions.

### Dimension Tables

| Dimension | Description |
|---|---|
| Dim_Client | Customer information |
| Dim_Produit | Product information |
| Dim_Filiale | Branch information and historical versions |
| Dim_Date | Calendar and time-based analysis |

The date dimension supports order, closing, and shipping dates.

Unknown dimension members are represented using the surrogate key `-1`.

### Star Schema

![Star Schema](Screenshots/05_Star_Schema.png)

## 7. Slowly Changing Dimension Type 2

SCD Type 2 is implemented to preserve historical changes in branch information.

The historical management mechanism uses:

- BranchVersionKey
- IsCurrent
- DateDebutValidite
- DateFinValidite

When a tracked branch attribute changes, the previous version is closed and a new active version is created.

### Validation Example

| BranchVersionKey | Branch Code | City | IsCurrent |
|---|---|---|---|
| 3 | 9 | Amsterdam | 0 |
| 33 | 9 | Amsterdam TEST | 1 |

This controlled test demonstrates that historical branch versions are preserved rather than overwritten.

The data mart synchronizes these versions and associates sales with the appropriate historical branch key, using the earliest known version as a fallback when no validity interval matches.

![SCD Type 2](Screenshots/04_SCD_Type2.png)

## 8. Incremental Loading

Incremental loading is implemented using SQL operations such as:

- MERGE
- INSERT INTO
- NOT EXISTS
- Business key matching
- Surrogate key management

The pipeline avoids reinserting existing sales records during repeated executions.

Repeated execution tests confirmed that the number of sales remained stable without generating duplicate fact records.

## 9. Data Quality and Error Handling

Data quality controls include:

- Duplicate detection and prevention.
- Referential integrity.
- Unknown dimension members.
- Shipping date validation.
- Rejected record management.

The supported calendar period is 2004–2007.

Records containing shipping dates outside this period are redirected to the technical rejection table:

`goventes_STG.dbo.err_order_details`

![Error Handling](Screenshots/06_Error_Handling.png)

## 10. Results and Validation

The ETL pipeline was successfully executed and validated using SQL queries.

### Data Mart Results

| Table | Number of Records |
|---|---:|
| Dim_Client | 848 |
| Dim_Produit | 275 |
| Dim_Filiale | 34 |
| Dim_Date | 1,462 |
| Fact_Ventes | 446,023 |

Dimension counts include unknown members and, where applicable, historical versions.

### Sales Data Quality

| Indicator | Result |
|---|---:|
| Source order details | 446,024 |
| Loaded sales | 446,023 |
| Unique sales | 446,023 |
| Duplicate sales | 0 |

The difference between source and loaded records corresponds to the identified out-of-period shipping date.

![Data Validation](Screenshots/03_Data_Validation.png)

## 11. Repository Structure

```text
GoVentes-BI-ETL/
|
|-- Documentation/
|   `-- GoVentes_Technical_Report.pdf
|
|-- Screenshots/
|   |-- 01_ETL_Architecture.png
|   |-- 02_ETL_Execution.png
|   |-- 03_Data_Validation.png
|   |-- 04_SCD_Type2.png
|   |-- 05_Star_Schema.png
|   `-- 06_Error_Handling.png
|
|-- SQL/
|   |-- 01_Source_goventes.sql
|   |-- 02_Staging.sql
|   |-- 03_DataWarehouse.sql
|   |-- 04_Datamart.sql
|   `-- 05_Initialize_Dimensions.sql
|
|-- SSIS/
|   |-- minipr.slnx
|   `-- minipr/
|
|-- Graphical_Abstract.png
|-- README.md
`-- .gitignore
```

## 12. Installation and Execution

### Prerequisites

- Microsoft SQL Server
- SQL Server Management Studio
- Visual Studio
- SQL Server Integration Services Projects extension
- Compatible SQL Server connection provider
- Access to the original GoVentes dataset

### Setup

1. Clone or download the repository.
2. Open SQL Server Management Studio.
3. Review the SQL scripts before execution.
4. Enable SQLCMD Mode if required by the scripts.
5. Execute the database creation scripts in numerical order on a clean environment.
6. Import the original GoVentes source data.
7. Open the SSIS solution in Visual Studio.
8. Configure the database connection managers.
9. Verify the SSIS connection provider and package compatibility.
10. Execute the `01_Staging.dtsx` package.
11. Validate the results using SQL queries.

### Important Notes

The original development environment uses a local SQL Server Express instance with Windows Authentication.

Connection settings must be adapted to the target environment.

The repository contains database schema scripts, but the original operational dataset is not included.

The portable database creation scripts have not yet been validated through a complete clean-environment installation.

## 13. Technical Documentation

The detailed technical report covers:

- Business Intelligence architecture.
- Data modeling.
- ETL organization.
- Staging, Data Warehouse, and Data Mart.
- Historical data management.
- Data quality controls.
- Technical rejection tables.

[View the Technical Report (French)](Documentation/GoVentes_Technical_Report.pdf)

## 14. Project Status and Future Improvements

### Completed

- Multi-layer database architecture.
- SSIS ETL pipeline.
- Incremental loading.
- SCD Type 2 implementation.
- Star schema modeling.
- Error handling.
- Data validation.
- Technical documentation.

### Planned Improvements

- Deploy the SSIS project to SSISDB.
- Configure automated execution and scheduling.
- Implement enhanced execution logging and monitoring.
- Develop interactive Power BI dashboards.
- Add sales KPIs and analytical reports.
- Improve ETL parameterization and portability.
- Validate installation in a clean environment.

## 15. Skills Demonstrated

- Business Intelligence
- ETL Development
- SQL and T-SQL
- Data Integration
- Data Warehousing
- Dimensional Modeling
- Slowly Changing Dimensions
- Incremental Loading
- Data Quality Management
- Database Design
- Technical Documentation

## 16. Author

**Saad ECH-CHAHBI**

Academic Business Intelligence Project

Faculty of Sciences Dhar El Mahraz (FSDM)

Academic Year: 2026–2027

Supervised by Mr. Mohamed Mhaouach

---

*Transforming operational data into reliable, analysis-ready information.*
