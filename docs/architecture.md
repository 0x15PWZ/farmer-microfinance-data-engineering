# Farmer Microfinance — Data Architecture

## 1. Architecture Overview

The Farmer Microfinance Data Engineering Platform is designed using the Medallion Architecture to transform operational CSV data into reliable, analytics-ready datasets.

The platform follows a layered data architecture consisting of:

- **Source Layer:** Operational CSV files.
- **Bronze Layer:** Raw data ingestion using PySpark.
- **Silver Layer:** Data cleansing and transformation using dbt.
- **Gold Layer:** Dimensional modeling and business-ready fact tables using dbt.
- **Analytics Layer:** Power BI dashboards connected through Databricks SQL Warehouse.

The solution is orchestrated using Databricks Lakeflow Jobs, while GitHub provides version control for project code.

## 2. High-Level Data Flow

```mermaid
flowchart TD
    A["Operational CSV Files"] --> B["PySpark Bronze Ingestion"]

    B --> C["Bronze Layer - Delta Tables"]
    B --> D["Ingestion Audit Table"]

    C --> E["dbt Staging Models"]
    E --> F["Silver Layer"]

    F --> G["dbt Intermediate Models"]
    G --> H["dbt Gold Models"]

    H --> I["Gold Dimension Tables"]
    H --> J["Gold Fact Tables"]

    I --> K["Databricks SQL Warehouse"]
    J --> K

    K --> L["Power BI Dataset"]
    L --> M["Executive Overview"]
    L --> N["Loan Portfolio Analysis"]
    L --> O["Disbursement & Collection"]
    L --> P["Time Intelligence"]

    Q["Databricks Lakeflow Jobs"] -.-> B
    Q -.-> E
    Q -.-> H

    R["GitHub Repository"] -.-> Q
```

### Architecture Flow Explanation

1. Operational CSV files are stored in a Databricks Unity Catalog Volume.
2. PySpark discovers and ingests the source files into Bronze Delta tables.
3. Ingestion metadata and execution status are recorded in an audit table.
4. dbt staging models clean and standardize Bronze data.
5. Intermediate models combine related datasets and prepare them for analytical modeling.
6. Gold models create dimensional and fact tables.
7. Databricks SQL Warehouse provides access to Gold data.
8. Power BI imports Gold datasets and presents interactive dashboards.
9. Databricks Lakeflow Jobs orchestrates the pipeline execution.
10. GitHub stores the project source code and supports version control.

## 3. Source Data Layer

The project uses six synthetic operational CSV files.

| Source File | Business Purpose |
|---|---|
| customers.csv | Customer information |
| branches.csv | Branch information |
| loan_products.csv | Loan product definitions |
| loans.csv | Loan applications and loan details |
| loan_disbursements.csv | Loan disbursement transactions |
| loan_payments.csv | Loan repayment transactions |

### Source Storage

Platform: Databricks Unity Catalog Volume

Catalog: `farmer_microfinance`

Schema: `raw`

Volume: `source_files`

Source path:

```text
/Volumes/farmer_microfinance/raw/source_files/
```

The source files are maintained separately from the Bronze, Silver, and Gold schemas.

## 4. Bronze Layer — Raw Data Ingestion

### Purpose

The Bronze layer stores source records in Delta tables while preserving ingestion metadata and historical file versions.

### Technology

- Python
- PySpark
- Databricks Delta Tables
- Unity Catalog Volumes

### Ingestion Process

```mermaid
flowchart TD
    A["Start Ingestion"] --> B["Discover CSV Files"]
    B --> C["Read Source File"]
    C --> D["Calculate SHA-256 Fingerprint"]
    D --> E{"Fingerprint Exists?"}

    E -->|Yes| F["Skip Unchanged File"]
    E -->|No| G["Read and Validate CSV"]
    G --> H["Add Ingestion Metadata"]
    H --> I["Append to Bronze Delta Table"]

    I --> J["Record Successful Audit"]
    F --> K["Continue to Next File"]
    J --> K

    G -.->|Error| L["Record Failed Audit"]
    L --> K

    K --> M["Complete Ingestion"]
```

### Key Engineering Features

**1. Automated File Discovery**

The ingestion process discovers CSV files from the configured Unity Catalog Volume.

**2. SHA-256 File Fingerprinting**

A SHA-256 fingerprint is calculated for each source file.

This helps identify whether a file has changed since its previous successful ingestion.

- Unchanged file: skipped.
- New file: ingested.
- Modified file: ingested as a new version.

**3. Idempotency**

The ingestion process checks the file fingerprint against existing Bronze records before appending data.

This prevents unchanged source files from being ingested repeatedly.

**4. Metadata Tracking**

The following metadata columns are added to Bronze records:

| Column | Description |
|---|---|
| source_file | Original source filename |
| file_fingerprint | SHA-256 file fingerprint |
| ingestion_timestamp | Ingestion timestamp |
| batch_id | Ingestion batch identifier |
| run_id | Unique execution identifier |

**5. Ingestion Audit Logging**

The audit table is:

```text
farmer_microfinance.bronze.ingestion_audit
```

Important audit fields include:

- run_id
- batch_id
- file_name
- file_fingerprint
- target_table
- started_at
- completed_at
- row_count
- status
- error_message

The audit table supports monitoring and troubleshooting of ingestion executions.

### Bronze Tables

All six source datasets are stored as Bronze Delta tables:

- `bronze.customers`
- `bronze.branches`
- `bronze.loan_products`
- `bronze.loans`
- `bronze.loan_disbursements`
- `bronze.loan_payments`

## 5. Silver Layer — Data Cleansing & Transformation

### Purpose

The Silver layer provides clean, standardized, and deduplicated datasets for analytical processing.

### Technology

- dbt Core
- dbt-databricks
- SQL
- Databricks SQL Warehouse

### Staging Models

| dbt Model | Source Table | Transformation |
|---|---|---|
| stg_customers | bronze.customers | Clean customer attributes |
| stg_branches | bronze.branches | Standardize branch data |
| stg_loan_products | bronze.loan_products | Clean product information |
| stg_loans | bronze.loans | Standardize loan application data |
| stg_loan_disbursements | bronze.loan_disbursements | Clean disbursement transactions |
| stg_loan_payments | bronze.loan_payments | Clean payment transactions |

### Transformation Logic

The staging layer implements:

- TRIM and NULLIF for whitespace and empty-string handling.
- TRY_TO_DATE for date conversion.
- TRY_CAST for safe data type conversion.
- Standardized text values.
- Latest-version deduplication using ROW_NUMBER().
- Preservation of relevant Bronze ingestion metadata.

### Latest-Version Deduplication

Because Bronze retains changed file versions, Silver selects the latest available record for each business key.

The deduplication logic uses:

```sql
ROW_NUMBER() OVER (
    PARTITION BY business_key
    ORDER BY
        ingestion_timestamp DESC,
        run_id DESC,
        file_fingerprint DESC
)
```

Only the latest record is retained in the staging model.

### Intermediate Models

| Model | Purpose |
|---|---|
| int_loan_details | Combines loan, customer, product, branch, and disbursement summary information |
| int_payment_details | Combines payment transaction information with related loan details |

The intermediate layer separates complex business joins from the final Gold models.

Pre-aggregation is used where necessary to avoid row multiplication when combining datasets with different grains.

## 6. Gold Layer — Dimensional Modeling

### Purpose

The Gold layer contains business-ready analytical datasets designed for reporting and business intelligence.

### Modeling Approach

The project follows a dimensional modeling approach using dimension and fact tables.

### Dimension Tables

| Dimension | Purpose |
|---|---|
| dim_customer | Customer attributes |
| dim_loan_product | Loan product attributes |
| dim_branch | Branch attributes |
| dim_loan_status | Loan status classification |
| dim_date | Calendar and date attributes |

### Fact Tables

| Fact Table | Grain | Purpose |
|---|---|---|
| fact_loan_application | One row per loan application | Application and approval analysis |
| fact_loan_disbursement | One row per disbursement transaction | Disbursement analysis |
| fact_loan_payment | One row per payment transaction | Repayment collection analysis |

### Star Schema Concept

```mermaid
flowchart TD
    DC["dim_customer"]
    DP["dim_loan_product"]
    DB["dim_branch"]
    DS["dim_loan_status"]
    DD["dim_date"]

    FA["fact_loan_application"]
    FD["fact_loan_disbursement"]
    FP["fact_loan_payment"]

    DC --> FA
    DP --> FA
    DB --> FA
    DS --> FA
    DD --> FA

    DC --> FD
    DP --> FD
    DB --> FD
    DD --> FD

    DC --> FP
    DP --> FP
    DB --> FP
    DD --> FP
```

*Conceptual relationship diagram. Actual foreign-key relationships should be verified against the implemented Gold models.*

### Fact Table Grain

Maintaining the correct grain is critical to accurate reporting.

- `fact_loan_application`: one record per loan application.
- `fact_loan_disbursement`: one record per disbursement.
- `fact_loan_payment`: one record per payment.

Fact tables must not be directly joined at their raw transaction grain without appropriate aggregation. Doing so can multiply rows and inflate financial metrics.

### Gold Storage

Catalog:

```text
farmer_microfinance
```

Schema:

```text
gold
```

## 7. Workflow Orchestration

The ETL pipeline is orchestrated using Databricks Lakeflow Jobs.

Job name:

```text
farmer_microfinance_etl
```

### Task Dependencies

```mermaid
flowchart TD
    A["bronze_ingestion"] --> B["silver_transform"]
    B --> C["gold_transform"]
```

### Task Responsibilities

**Task 1 — bronze_ingestion**

- Execute PySpark Bronze ingestion.
- Discover and process source files.
- Check file fingerprints.
- Write Bronze Delta tables.
- Record ingestion audit results.

**Task 2 — silver_transform**

Execute dbt commands:

```bash
dbt deps

dbt build --select path:models/staging path:models/intermediate
```

**Task 3 — gold_transform**

Execute dbt commands:

```bash
dbt deps

dbt build --select path:models/marts

dbt test --select test_type:singular
```

The tasks run sequentially according to their dependencies.

The pipeline uses a maximum concurrent run setting of one to reduce the risk of overlapping ingestion executions.

## 8. Analytics Layer — Power BI

### Data Connection

Power BI Desktop connects to Databricks SQL Warehouse and imports the Gold tables.

### Data Model

The Power BI semantic model uses:

- Five dimension tables.
- Three fact tables.
- A dedicated `_Measures` table for DAX measures.

Dimension-to-fact relationships use one-to-many relationships where applicable, with single-direction filtering.

The Date dimension has an active relationship for each fact table's primary reporting date. The application fact also has an inactive relationship for its alternative date key, which can be activated in specific DAX calculations when needed.

### Dashboard Pages

| Page | Dashboard | Business Purpose |
|---|---|---|
| 1 | Executive Overview | High-level portfolio performance |
| 2 | Loan Portfolio Analysis | Product and branch performance |
| 3 | Disbursement & Collection | Financial transaction monitoring |
| 4 | Time Intelligence | Monthly trends and MoM growth |

### Refresh Strategy

The report uses Power BI Import mode.

When upstream Gold data changes, the Power BI semantic model requires a refresh to load the updated data.

## 9. Data Quality & Reliability

Data quality is validated at multiple stages.

### Bronze Validation

- Source file discovery.
- File fingerprint verification.
- Ingestion audit logging.
- Duplicate unchanged-file prevention.
- Row-count validation.

### Silver Validation

- Primary key uniqueness.
- Not-null constraints.
- Standardized data types.
- Latest-record deduplication.
- Referential integrity.

### Gold Validation

Custom dbt singular tests include:

- `assert_payment_amount_integrity`
- `assert_non_negative_financial_amounts`
- `assert_no_over_disbursement`
- `assert_payment_principal_interest_reconciliation`
- `assert_fact_foreign_keys_not_null`

Business-level reconciliation also validates payment totals, principal and interest amounts, disbursement amounts, and product/branch aggregations.

## 10. Security & Configuration

The platform uses Databricks authentication and configuration for local development and scheduled execution.

Security considerations:

- Do not commit access tokens or passwords to GitHub.
- Keep local dbt profiles outside the repository.
- Use OAuth authentication where supported.
- Use appropriate workspace permissions for production workloads.
- Avoid exposing sensitive customer information in public documentation.
- Use synthetic data for this portfolio project.

## 11. Architecture Limitations & Future Enhancements

### Current Limitations

- The project uses synthetic CSV datasets.
- Dimensions are currently built without full SCD Type 2 historical tracking.
- Full source snapshot deletion handling is not implemented.
- Bronze file fingerprinting is designed for the current small files and is not optimized for very large source files.
- Bronze writes and audit writes are not an atomic transaction.
- The pipeline is not designed to coordinate multiple concurrent ingestion runs.
- The data model does not currently include repayment schedules or loan due dates, so overdue and PAR30 metrics are not calculated.
- Power BI Import mode requires refresh after upstream changes.

### Future Enhancements

- Implement SCD Type 2 dimensions.
- Introduce incremental dbt models where appropriate.
- Implement source deletion and snapshot handling.
- Add loan repayment schedules and overdue tracking.
- Add pipeline monitoring and automated notifications.
- Introduce CI/CD with GitHub Actions.
- Expand the source data to support larger-scale portfolio analytics.

## 12. Conclusion

This architecture demonstrates an end-to-end data engineering workflow using PySpark, dbt, Databricks Lakeflow Jobs, Delta Lake, and Power BI.

It showcases practical engineering concepts including:

- Medallion Architecture.
- Idempotent file ingestion.
- Data transformation and deduplication.
- Dimensional modeling.
- Data quality testing.
- Financial reconciliation.
- Workflow orchestration.
- Business intelligence reporting.

The project provides a foundation for further improvements toward a production-grade microfinance analytics platform.