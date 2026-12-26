# Farmer Microfinance — Data Quality & Validation

## 1. Introduction

Data quality is a critical component of the Farmer Microfinance Data Engineering & Analytics Platform.

This document describes the validation rules, automated data quality tests, financial reconciliation checks, and pipeline reliability controls implemented across the Medallion Architecture.

The objective is to ensure that data is:

- Accurate
- Complete
- Consistent
- Unique
- Valid
- Reliable for business reporting

Validation is performed across three data layers:

1. Bronze — Ingestion validation
2. Silver — Data cleansing and transformation validation
3. Gold — Business and financial validation

## 2. Data Quality Framework

```mermaid
flowchart TD
    A["Source CSV Files"] --> B["Bronze Validation"]
    B --> C["Silver Validation"]
    C --> D["Gold Validation"]
    D --> E["Business KPI Reconciliation"]
    E --> F["Power BI Reporting"]

    B --> G["Ingestion Audit"]
    C --> H["dbt Generic Tests"]
    D --> I["dbt Singular Tests"]
```

### Validation Strategy

| Layer | Validation Focus | Implementation |
|---|---|---|
| Bronze | File integrity and ingestion | PySpark and audit table |
| Silver | Data standardization and uniqueness | dbt models and generic tests |
| Gold | Referential and financial integrity | dbt tests and SQL reconciliation |
| Analytics | Business KPI consistency | Power BI and Databricks SQL |

## 3. Bronze Layer — Ingestion Validation

### 3.1 File Integrity

Each source CSV file is fingerprinted using SHA-256.

Validation rules:

- New files are ingested.
- Unchanged files are skipped.
- Modified files are ingested as new file versions.
- File processing errors are recorded in the audit table.

### 3.2 Idempotency Validation

The ingestion process checks whether a source file fingerprint already exists in its target Bronze table.

Expected behavior:

| Scenario | Expected Result |
|---|---|
| First ingestion | File is ingested |
| Second ingestion, unchanged file | File is skipped |
| Modified source file | New file version is ingested |
| Failed file processing | Failure is recorded in the audit table |

### 3.3 Metadata Validation

The following metadata fields are checked:

| Column | Validation |
|---|---|
| source_file | Identifies the source CSV |
| file_fingerprint | Tracks source file content |
| ingestion_timestamp | Records ingestion time |
| batch_id | Identifies ingestion batch |
| run_id | Identifies individual execution |

### 3.4 Ingestion Audit Validation

Audit table:

```text
farmer_microfinance.bronze.ingestion_audit
```

Important validation fields:

- file_name
- file_fingerprint
- target_table
- row_count
- status
- started_at
- completed_at
- error_message

The audit table supports operational monitoring and troubleshooting.

### 3.5 Bronze Row Count Validation

Validated sample dataset:

| Bronze Table | Expected Rows |
|---|---:|
| customers | 12 |
| branches | 3 |
| loan_products | 5 |
| loans | 12 |
| loan_disbursements | 8 |
| loan_payments | 12 |
| **Total** | **52** |

These values represent the validated sample dataset at the time of testing.

## 4. Silver Layer — dbt Data Quality Tests

The Silver layer validates cleaned and standardized data.

### 4.1 Data Cleansing Validation

The staging models apply:

- TRIM to remove unnecessary whitespace.
- NULLIF to convert empty strings into NULL.
- TRY_TO_DATE to safely convert date values.
- TRY_CAST to safely convert numeric and other typed values.
- Standardization of selected text attributes.
- Latest-version deduplication.

### 4.2 Uniqueness Validation

Business identifiers must be unique in the relevant staging models.

Examples:

| Model | Business Key |
|---|---|
| stg_customers | customer_id |
| stg_branches | branch_id |
| stg_loan_products | product_id |
| stg_loans | loan_id |
| stg_loan_disbursements | disbursement_id |
| stg_loan_payments | payment_id |

### 4.3 Not-Null Validation

Critical identifiers must not contain NULL values.

Examples:

- customer_id
- branch_id
- product_id
- loan_id
- disbursement_id
- payment_id

### 4.4 Referential Integrity Validation

Related business identifiers must reference valid records.

Examples:

- Loan customer identifiers must match customer records.
- Loan branch identifiers must match branch records.
- Loan product identifiers must match loan product records.
- Payment loan identifiers must match loan records.
- Disbursement loan identifiers must match loan records.

### 4.5 Latest-Version Deduplication

Because Bronze retains changed file versions, staging models select the latest record per business key.

The selection order uses:

1. ingestion_timestamp
2. run_id
3. file_fingerprint

Expected result: one latest record per business key in the staging model.

### 4.6 Silver Validation Results

Validated staging record counts:

| Staging Model | Expected Rows |
|---|---:|
| stg_customers | 12 |
| stg_branches | 3 |
| stg_loan_products | 5 |
| stg_loans | 12 |
| stg_loan_disbursements | 8 |
| stg_loan_payments | 12 |
| **Total** | **52** |

The staging and intermediate dbt builds completed successfully during project validation.

## 5. Gold Layer — dbt Data Quality Tests

The Gold layer applies data quality checks to the final analytical models.

### 5.1 Generic Tests

Generic tests validate:

- Primary key uniqueness.
- Required fields are not NULL.
- Referential integrity between related models.

### 5.2 Singular Tests

Five custom dbt singular tests were implemented.

| Test Name | Validation Purpose |
|---|---|
| assert_payment_amount_integrity | Validates payment amount consistency |
| assert_non_negative_financial_amounts | Prevents negative financial amounts |
| assert_no_over_disbursement | Checks for disbursement exceeding approved amount |
| assert_payment_principal_interest_reconciliation | Validates principal and interest reconciliation |
| assert_fact_foreign_keys_not_null | Checks critical fact foreign keys |

### 5.3 Test Execution

Run all singular tests:

```bash
dbt test --select test_type:singular
```

Build Gold models:

```bash
dbt build --select path:models/marts
```

Run the complete dbt project:

```bash
dbt build
```

All Gold validation tests and the full dbt build completed successfully during the documented project validation.

## 6. Financial Integrity & Reconciliation

Financial integrity is particularly important for microfinance reporting.

### 6.1 Payment Amount Reconciliation

The payment amount must equal the sum of principal and interest.

Business rule:

```text
payment_amount = principal_amount + interest_amount
```

The validation allows a tolerance of 0.01 for decimal comparisons where implemented.

### 6.2 Non-Negative Financial Amounts

The following measures must not contain negative values:

- requested_amount
- approved_amount
- disbursed_amount
- payment_amount
- principal_amount
- interest_amount

### 6.3 Disbursement Validation

The disbursed amount must not exceed the approved amount for the relevant loan.

Business rule:

```text
Total Disbursed Amount <= Approved Amount
```

This check is evaluated at the loan level using the appropriate aggregated disbursement amount.

### 6.4 Principal and Interest Reconciliation

At the transaction level:

```text
Principal Collected + Interest Collected = Payment Amount
```

At the aggregated level:

```text
Total Principal Collected
+
Total Interest Collected
=
Total Payment Collected
```

### 6.5 Important Financial Definitions

| Metric | Definition |
|---|---|
| Requested Amount | Amount requested by the borrower |
| Approved Amount | Amount approved by the institution |
| Disbursed Amount | Amount actually disbursed |
| Payment Amount | Amount collected from the borrower |
| Principal Collected | Principal portion of repayment |
| Interest Collected | Interest portion of repayment |

These metrics represent different business events and must not be treated as interchangeable.

## 7. Business KPI Validation

Business KPI calculations were reconciled against the Gold data.

### 7.1 Loan Application Validation

Validated sample results:

| Metric | Expected Result |
|---|---:|
| Total Applications | 12 |
| Approved Applications | 8 |
| Rejected Applications | 1 |
| Pending Applications | 2 |
| Approval Rate | 66.67% |
| Rejection Rate | 8.33% |

Project approval definition:

```text
Approved Applications =
APPROVED Applications + DISBURSED Applications
```

```text
Approval Rate =
Approved Applications / Total Applications
```

### 7.2 Transaction Count Validation

| Metric | Expected Result |
|---|---:|
| Disbursement Records | 8 |
| Payment Records | 12 |

### 7.3 Product and Branch Reconciliation

The following aggregations were validated:

- Applications by loan product.
- Applications by branch.
- Requested amount by product.
- Approved amount by branch.
- Disbursed amount by product.
- Disbursed amount by branch.
- Payment collection by product.
- Payment collection by branch.
- Principal and interest collection.

Product-level and branch-level aggregated values were reconciled against the corresponding overall totals.

### 7.4 Fact Table Grain Validation

The three Gold fact tables have different grains:

| Fact Table | Grain | Expected Rows |
|---|---|---:|
| fact_loan_application | One row per loan application | 12 |
| fact_loan_disbursement | One row per disbursement | 8 |
| fact_loan_payment | One row per payment | 12 |

Fact tables must be aggregated independently before combining their financial measures.

## 8. Pipeline Reliability

### 8.1 Sequential Orchestration

The Lakeflow Job runs tasks in dependency order:

```text
bronze_ingestion
       |
       v
silver_transform
       |
       v
gold_transform
```

Downstream tasks depend on successful upstream execution.

### 8.2 Failure Handling

Bronze ingestion records individual file processing errors in the audit table and continues processing other files where possible.

The pipeline's task dependencies help prevent downstream transformation tasks from executing after an upstream task failure.

### 8.3 Concurrent Execution

The job is configured to limit concurrent runs to one to reduce the risk of overlapping ingestion executions.

### 8.4 Pipeline Validation

The complete Lakeflow pipeline successfully executed after the final task configuration was updated.

## 9. Known Limitations

The following limitations are important when interpreting the validation results:

1. The project uses synthetic data with a relatively small number of records.
2. SHA-256 file fingerprinting is designed for the current small CSV files and is not optimized for very large files.
3. Bronze Delta writes and audit writes are not an atomic transaction.
4. Concurrent ingestion runs can introduce race conditions; the current single-concurrency configuration reduces this risk.
5. Full source snapshot deletion handling is not implemented.
6. Silver latest-version selection assumes the source files represent record versions that can be compared using ingestion metadata.
7. Full SCD Type 2 historical dimension tracking is not implemented.
8. No repayment schedule or due-date data is available; therefore, overdue and PAR30 metrics are not validated or reported.
9. A successful dbt build validates the implemented tests, but does not prove every possible business rule is covered.

## 10. Future Data Quality Improvements

Potential improvements include:

- Add source schema validation before Bronze ingestion.
- Implement configurable data quality thresholds.
- Add reconciliation checks between source and target row counts.
- Introduce automated failure alerts.
- Add pipeline execution monitoring dashboards.
- Implement source deletion and snapshot handling.
- Introduce SCD Type 2 historical tracking.
- Expand financial validation to repayment schedules and overdue balances.
- Integrate automated testing into GitHub Actions.

## 11. Conclusion

The Farmer Microfinance Data Engineering Platform implements data quality validation across Bronze, Silver, and Gold layers.

The project demonstrates practical data engineering concepts including:

- Idempotent ingestion.
- File-level integrity checking.
- Data cleansing and deduplication.
- Primary and foreign key validation.
- Financial integrity checks.
- Business KPI reconciliation.
- Workflow failure handling.

These controls provide a foundation for trustworthy analytics and business intelligence reporting.