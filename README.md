# Farmer Microfinance Data Engineering & Analytics Platform

An end-to-end data engineering and business intelligence portfolio project for a fictional farmer microfinance institution. This project demonstrates how raw operational data can be ingested, transformed, validated, orchestrated, and presented through interactive business dashboards.

## 1. Project Overview
![alt text](powerbi/farmer_microfinace_dashboard.png)
![alt text](powerbi/executive_overview.png)
![alt text](powerbi/loan_portfolio_analysis.png)
![alt text](powerbi/disbursement_and_collection.png)
![alt text](powerbi/time_intelligence.png)
### Business Context

A microfinance institution provides financial services to farmers and small business owners through five loan products:

- Crop Loan
- Livestock Loan
- Hybrid Loan
- Small Business Loan
- On-the-Go Loan

The objective is to build a reliable analytics platform that enables business stakeholders to monitor loan applications, approval performance, loan disbursements, repayment collections, and portfolio performance across branches and loan products.

### Project Objectives

- Build a Medallion Architecture-based data platform.
- Develop automated and idempotent data ingestion.
- Transform raw data into analytics-ready data models using dbt.
- Implement data quality checks and financial reconciliation.
- Orchestrate the ETL workflow using Databricks Lakeflow Jobs.
- Develop interactive Power BI dashboards for business reporting.

## 2. Technology Stack

| Category | Technology |
|---|---|
| Data Platform | Databricks Free Edition |
| Data Processing | Python, PySpark |
| Data Transformation | dbt Core, dbt-databricks |
| Data Storage | Databricks Unity Catalog, Delta Tables |
| Architecture | Medallion Architecture |
| Workflow Orchestration | Databricks Lakeflow Jobs |
| Version Control | Git, GitHub |
| Business Intelligence | Power BI Desktop |
| Query Language | SQL, DAX |

## 3. Data Architecture

The project follows the Medallion Architecture with three primary data layers.

```text
                  SOURCE DATA
                Operational CSV Files
                        |
                        v
              PYSPARK BRONZE INGESTION
                        |
                        v
               +-------------------+
               |   BRONZE LAYER    |
               | Raw Delta Tables  |
               | Ingestion Audit   |
               +-------------------+
                        |
                        v
                  DBT TRANSFORMATION
                        |
                        v
               +-------------------+
               |   SILVER LAYER    |
               | Staging Models    |
               | Intermediate      |
               | Cleaned Data      |
               +-------------------+
                        |
                        v
                  DBT TRANSFORMATION
                        |
                        v
               +-------------------+
               |    GOLD LAYER     |
               | Dimensions        |
               | Fact Tables       |
               | Business Metrics  |
               +-------------------+
                        |
                        v
                DATBRICKS SQL WAREHOUSE
                        |
                        v
                  POWER BI DASHBOARDS
```

### Bronze Layer

The Bronze layer stores ingested source data in Delta tables.

Key features:

- Automated CSV file discovery.
- File fingerprinting using SHA-256.
- Duplicate ingestion prevention for unchanged files.
- Metadata tracking:
  - `source_file`
  - `file_fingerprint`
  - `ingestion_timestamp`
  - `batch_id`
  - `run_id`
- Ingestion audit logging.
- Error tracking for failed file ingestion.

### Silver Layer

The Silver layer contains cleaned, standardized, and deduplicated datasets.

Implemented dbt models:

- `stg_customers`
- `stg_branches`
- `stg_loans`
- `stg_loan_products`
- `stg_loan_disbursements`
- `stg_loan_payments`
- `int_loan_details`
- `int_payment_details`

Transformation logic includes data type conversion, whitespace cleanup, null handling, standardization, and latest-record deduplication.

### Gold Layer

The Gold layer contains analytics-ready dimensional and fact models.

**Dimension tables**

- `dim_customer`
- `dim_loan_product`
- `dim_branch`
- `dim_loan_status`
- `dim_date`

**Fact tables**

- `fact_loan_application`
- `fact_loan_disbursement`
- `fact_loan_payment`

The fact tables use different grains:

- Loan application: one row per loan.
- Loan disbursement: one row per disbursement.
- Loan payment: one row per payment.

This design supports reliable aggregation and business analysis.

## 4. Workflow Orchestration

The ETL workflow is orchestrated using Databricks Lakeflow Jobs.

```text
bronze_ingestion
       |
       v
silver_transform
       |
       v
gold_transform
```

The workflow executes three sequential tasks:

1. **Bronze Ingestion:** Ingest source CSV files using PySpark.
2. **Silver Transformation:** Build staging and intermediate dbt models.
3. **Gold Transformation:** Build Gold marts and execute singular data quality tests.

The configured job is named `farmer_microfinance_etl`.

## 5. Data Quality & Validation

Data quality is an important part of this project.

Validation includes:

- Primary key uniqueness.
- Not-null constraints.
- Referential integrity.
- Duplicate record prevention.
- Financial amount validation.
- Principal and interest reconciliation.
- Disbursement amount validation.
- Prevention of over-disbursement.

Custom dbt singular tests include:

- `assert_payment_amount_integrity`
- `assert_non_negative_financial_amounts`
- `assert_no_over_disbursement`
- `assert_payment_principal_interest_reconciliation`
- `assert_fact_foreign_keys_not_null`

Gold-level reconciliation and business KPI validation were also performed against the source business data.

## 6. Power BI Dashboards

The Power BI report contains four analytical pages.

### Page 1 — Executive Overview

Provides a high-level overview of the loan portfolio.

Key metrics:

- Total Loan Applications
- Loan Approval Rate
- Approved Loan Applications
- Total Approved Amount
- Total Disbursed Amount
- Total Payment Collected

### Page 2 — Loan Portfolio Analysis

Analyzes loan application and approval performance by product and branch.

Key analyses:

- Applications by Loan Product
- Requested vs. Approved Amount
- Applications by Branch
- Approved Amount by Branch
- Loan Status Distribution by Product

### Page 3 — Disbursement & Collection

Monitors loan disbursement and repayment collection performance.

Key metrics and analyses:

- Total Disbursement Count
- Total Disbursed Amount
- Total Payment Count
- Total Payment Collected
- Principal vs. Interest Collection
- Payment Collection by Method
- Monthly Disbursement and Collection Trends

### Page 4 — Time Intelligence

Analyzes monthly performance and month-over-month changes.

Key metrics:

- Previous Month Applications
- Application MoM Growth
- Previous Month Disbursement
- Disbursement MoM Growth
- Previous Month Payment Collection
- Payment Collection MoM Growth

## 7. Sample Business KPI Results

The current synthetic dataset contains the following validated results:

| Metric | Result |
|---|---:|
| Loan Applications | 12 |
| Approved Applications* | 8 |
| Approval Rate* | 66.67% |
| Rejected Applications | 1 |
| Rejection Rate | 8.33% |
| Pending Applications | 2 |
| Disbursement Records | 8 |
| Payment Records | 12 |

*For this project, approved applications include both `APPROVED` and `DISBURSED` statuses.*

These figures describe the current sample dataset, not real-world institutional performance.

## 8. Repository Structure

```text
farmer-microfinance-data-engineering/
│
├── notebooks/
│   └── bronze_ingestion/
│
├── farmer_microfinance_dbt/
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   │       ├── dimensions/
│   │       └── facts/
│   │
│   ├── tests/
│   ├── macros/
│   ├── dbt_project.yml
│   └── packages.yml
│
├── docs/
│   ├── architecture.md
│   ├── data_dictionary.md
│   ├── data_quality.md
│   ├── powerbi_dashboard.md
│   └── screenshots/
│
├── powerbi/
│   └── Farmer_Microfinance_Analytics_Dashboard.pbix
│
├── .gitignore
└── README.md
```

*Adjust folder names to match the actual GitHub repository before publishing.*

## 9. Key Engineering Decisions

- Used SHA-256 file fingerprints to identify unchanged source files.
- Used an ingestion audit table to track execution status and row counts.
- Used dbt to separate data cleaning, intermediate transformations, and business-facing data models.
- Used separate fact tables to preserve their individual grains.
- Used dimensional modeling to support Power BI reporting.
- Used automated orchestration to execute the pipeline in dependency order.
- Used dbt tests and reconciliation queries to validate data quality.

## 10. Current Limitations & Future Improvements

Current limitations:

- The project uses a small synthetic dataset.
- Historical changes are retained in Bronze, but full Slowly Changing Dimension Type 2 (SCD2) processing is not implemented.
- Full source snapshot deletion handling is not implemented.
- The current model does not include loan due dates or outstanding overdue balances; therefore, PAR30 and arrears KPIs are not calculated.
- Power BI Import mode requires dataset refresh after upstream data changes.

Potential future improvements:

- Implement SCD Type 2 for customer and loan product dimensions.
- Add incremental dbt models where appropriate.
- Implement source deletion and snapshot handling.
- Add loan repayment schedules and overdue tracking.
- Introduce automated monitoring and failure notifications.
- Add CI/CD validation through GitHub Actions.
- Expand the dataset to support more realistic portfolio analysis.

## 11. How to Explore the Project

1. Review the architecture and pipeline implementation.
2. Explore PySpark Bronze ingestion and audit logging.
3. Review dbt staging, intermediate, and Gold models.
4. Inspect dbt tests and reconciliation queries.
5. Review the Lakeflow Job task dependencies.
6. Open the Power BI report to explore the four dashboard pages.

## 12. Project Repository

GitHub: [Farmer Microfinance Data Engineering](https://github.com/0x15PWZ/farmer-microfinance-data-engineering)

---

**Project Type:** Data Engineering & Business Intelligence Portfolio Project

**Architecture:** Medallion Architecture

**Primary Focus:** Data Ingestion, Data Transformation, Data Quality, Workflow Orchestration, Dimensional Modeling, and Business Analytics.