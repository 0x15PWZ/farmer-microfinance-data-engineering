# Farmer Microfinance — Data Dictionary

## 1. Introduction

This document describes the Gold-layer data model used in the Farmer Microfinance Data Engineering & Analytics Platform.

It provides documentation for:

- Dimension tables.
- Fact tables.
- Table grain.
- Primary and foreign key concepts.
- Business definitions.
- Measures and analytical usage.
- Data relationships.

All Gold tables are stored in the `farmer_microfinance.gold` schema in Databricks Unity Catalog.

## 2. Gold Layer Overview

The Gold layer contains eight analytical tables.

### 2.1 Dimension Tables

| Table Name | Description |
|---|---|
| dim_customer | Customer information and descriptive attributes |
| dim_loan_product | Loan product information |
| dim_branch | Branch information |
| dim_loan_status | Loan application status classification |
| dim_date | Calendar and date attributes for time-based analysis |

### 2.2 Fact Tables

| Table Name | Grain | Description |
|---|---|---|
| fact_loan_application | One row per loan application | Loan application, requested amount, approval, and status analysis |
| fact_loan_disbursement | One row per disbursement transaction | Loan disbursement analysis |
| fact_loan_payment | One row per payment transaction | Repayment and collection analysis |

## 3. Dimension Table Definitions

### 3.1 dim_customer

**Purpose:** Stores customer-related descriptive information for customer-level loan portfolio analysis.

**Table Type:** Dimension

**Surrogate Key:** `customer_key`

**Business Identifier:** Customer identifier from the source system.

**Business Usage:**

- Analyze loan applications by customer.
- Understand customer-level portfolio distribution.
- Support customer-level reporting.

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| customer_key | Verify from Databricks | PK | Unique surrogate key |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 3.2 dim_loan_product

**Purpose:** Stores loan product descriptions and attributes.

**Table Type:** Dimension

**Surrogate Key:** `product_key`

**Business Usage:**

- Compare loan performance across products.
- Analyze requested, approved, and disbursed amounts.
- Evaluate collection performance by product.

**Loan Products:**

- Crop Loan
- Livestock Loan
- Hybrid Loan
- Small Business Loan
- On-the-Go Loan

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| product_key | Verify from Databricks | PK | Unique surrogate key |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 3.3 dim_branch

**Purpose:** Stores branch-level descriptive information.

**Table Type:** Dimension

**Surrogate Key:** `branch_key`

**Business Usage:**

- Compare loan application performance across branches.
- Analyze disbursement amounts by branch.
- Monitor repayment collection performance.

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| branch_key | Verify from Databricks | PK | Unique surrogate key |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 3.4 dim_loan_status

**Purpose:** Stores loan application status classifications.

**Table Type:** Dimension

**Surrogate Key:** `status_key`

**Business Usage:**

- Monitor application status distribution.
- Calculate approval and rejection rates.
- Identify pending applications.

**Known Status Values in the Sample Dataset:**

- APPROVED
- DISBURSED
- REJECTED
- PENDING
- CANCELLED

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| status_key | Verify from Databricks | PK | Unique surrogate key |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 3.5 dim_date

**Purpose:** Provides calendar attributes for time-based reporting and analysis.

**Table Type:** Dimension

**Surrogate Key:** `date_key`

**Business Usage:**

- Monthly application trends.
- Monthly disbursement trends.
- Monthly payment collection trends.
- Previous-month comparisons.
- Month-over-month growth calculations.

**Known Date Attribute:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| date_key | Verify from Databricks | PK | Unique date surrogate key |
| full_date | Verify from Databricks | — | Full calendar date used for time intelligence |
| Other columns | Verify from Databricks | — | Document actual calendar attributes |

## 4. Fact Table Definitions

### 4.1 fact_loan_application

**Purpose:** Stores loan application-level analytical records.

**Table Type:** Fact

**Grain:** One row per loan application.

**Business Identifier:** `loan_id`

**Known Measures:**

| Measure | Description |
|---|---|
| requested_amount | Amount requested by the applicant |
| approved_amount | Amount approved for the loan |
| application_count | Application count measure |

**Known Date Keys:**

| Date Key | Purpose |
|---|---|
| application_date_key | Application date relationship |
| disbursement_date_key | Alternative disbursement date relationship |

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| loan_id | Verify from Databricks | Business identifier | Source loan/application identifier |
| application_date_key | INT (previously documented) | FK | Application date key |
| disbursement_date_key | INT (previously documented) | FK | Disbursement date key |
| requested_amount | DECIMAL (previously documented) | Measure | Requested loan amount |
| approved_amount | DECIMAL (previously documented) | Measure | Approved loan amount |
| application_count | INT (previously documented) | Measure | Application count |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 4.2 fact_loan_disbursement

**Purpose:** Stores loan disbursement transaction records.

**Table Type:** Fact

**Grain:** One row per disbursement transaction.

**Known Measures:**

| Measure | Description |
|---|---|
| disbursement_count | Disbursement transaction count |
| disbursed_amount | Amount disbursed to the borrower |

**Known Date Key:**

| Date Key | Purpose |
|---|---|
| disbursement_date_key | Disbursement date relationship |

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| Disbursement identifier | Verify from Databricks | Business identifier | Unique source transaction identifier |
| disbursement_date_key | Verify from Databricks | FK | Disbursement date key |
| disbursed_amount | Verify from Databricks | Measure | Amount disbursed |
| disbursement_count | Verify from Databricks | Measure | Disbursement transaction count |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

### 4.3 fact_loan_payment

**Purpose:** Stores loan repayment transaction records.

**Table Type:** Fact

**Grain:** One row per payment transaction.

**Known Measures:**

| Measure | Description |
|---|---|
| payment_count | Payment transaction count |
| payment_amount | Total payment amount |
| principal_amount | Principal repayment amount |
| interest_amount | Interest payment amount |

**Known Date Key:**

| Date Key | Purpose |
|---|---|
| payment_date_key | Payment date relationship |

**Column Dictionary:**

| Column Name | Data Type | Key | Description |
|---|---|---|---|
| Payment identifier | Verify from Databricks | Business identifier | Unique source payment identifier |
| payment_date_key | Verify from Databricks | FK | Payment date key |
| payment_amount | Verify from Databricks | Measure | Total amount collected |
| principal_amount | Verify from Databricks | Measure | Principal collected |
| interest_amount | Verify from Databricks | Measure | Interest collected |
| payment_count | Verify from Databricks | Measure | Payment transaction count |
| Other columns | Verify from Databricks | — | Document actual columns and business definitions |

## 5. Key Relationships

The Gold data model uses dimension-to-fact relationships.

| Dimension | Surrogate Key | Related Fact Tables |
|---|---|---|
| dim_customer | customer_key | Application, Disbursement, Payment |
| dim_loan_product | product_key | Application, Disbursement, Payment |
| dim_branch | branch_key | Application, Disbursement, Payment |
| dim_loan_status | status_key | Application |
| dim_date | date_key | Application, Disbursement, Payment |

**Important:** The table above describes the logical analytical relationships. Confirm each exact foreign-key column against the implemented Gold schemas and Power BI Model View before treating this as a complete physical relationship specification.

### Date Relationships

The Power BI model uses these known date relationships:

| Fact Table | Date Column | Relationship Status |
|---|---|---|
| fact_loan_application | application_date_key | Active |
| fact_loan_application | disbursement_date_key | Inactive |
| fact_loan_disbursement | disbursement_date_key | Active |
| fact_loan_payment | payment_date_key | Active |

The inactive application disbursement-date relationship can be activated in DAX calculations when required.

## 6. Business Metrics Definitions

| Metric | Business Definition |
|---|---|
| Total Loan Applications | Total number of loan applications |
| Approved Loan Applications | Applications with APPROVED or DISBURSED status |
| Loan Approval Rate | Approved Loan Applications / Total Loan Applications |
| Loan Rejection Rate | Rejected Loan Applications / Total Loan Applications |
| Total Requested Amount | Sum of requested loan amounts |
| Total Approved Amount | Sum of approved loan amounts |
| Total Disbursed Amount | Sum of disbursed amounts |
| Total Payment Collected | Sum of payment amounts |
| Total Principal Collected | Sum of principal amounts |
| Total Interest Collected | Sum of interest amounts |
| Application MoM Growth | Month-over-month change in applications |
| Disbursement MoM Growth | Month-over-month change in disbursed amount |
| Payment Collection MoM Growth | Month-over-month change in payment collection |

## 7. Important Data Modeling Considerations

### Fact Table Grain

Each fact table represents a different business event:

- Application: one loan application.
- Disbursement: one disbursement transaction.
- Payment: one repayment transaction.

These tables should not be joined directly at transaction grain without pre-aggregation because this can create duplicate combinations and inflated financial totals.

### Amount Definitions

The following financial measures represent different business events:

- Requested Amount: Amount requested by a borrower.
- Approved Amount: Amount approved by the institution.
- Disbursed Amount: Amount actually disbursed.
- Payment Amount: Amount collected from a borrower.

These measures should not be treated as interchangeable.

### Historical Tracking

The current dimension models do not implement full Slowly Changing Dimension Type 2 (SCD2) tracking.

Historical changes to descriptive dimension attributes are therefore not fully preserved as separate dimension versions.

## 8. Schema Verification

Column-level data types and additional attributes must be verified directly against the deployed Gold tables in Databricks.

Use the following SQL commands:

```sql
DESCRIBE TABLE farmer_microfinance.gold.dim_customer;

DESCRIBE TABLE farmer_microfinance.gold.dim_loan_product;

DESCRIBE TABLE farmer_microfinance.gold.dim_branch;

DESCRIBE TABLE farmer_microfinance.gold.dim_loan_status;

DESCRIBE TABLE farmer_microfinance.gold.dim_date;

DESCRIBE TABLE farmer_microfinance.gold.fact_loan_application;

DESCRIBE TABLE farmer_microfinance.gold.fact_loan_disbursement;

DESCRIBE TABLE farmer_microfinance.gold.fact_loan_payment;
```

Update the column dictionaries with the actual column names, data types, key mappings, and business definitions returned by Databricks.

## 9. Conclusion

This Data Dictionary documents the analytical structure of the Farmer Microfinance Gold layer.

It establishes a common reference for data engineers, analytics engineers, BI developers, and business stakeholders who work with the platform.

The documented table grains and business metric definitions help ensure consistent and accurate reporting across Power BI dashboards.