# Farmer Microfinance — Power BI Dashboard Documentation

## 1. Overview

The Farmer Microfinance Analytics Dashboard is an interactive business intelligence solution designed to monitor loan portfolio performance, disbursement activities, repayment collections, and monthly business trends.

The dashboard connects to Gold-layer analytical tables stored in Databricks and uses Power BI for data modeling, DAX calculations, visualization, and reporting.

### Dashboard Objectives

- Monitor overall loan portfolio performance.
- Analyze applications and approval rates.
- Compare loan product and branch performance.
- Monitor loan disbursement and repayment collections.
- Analyze monthly trends and month-over-month growth.
- Provide business stakeholders with an interactive reporting experience.

## 2. Technology & Data Architecture

### Technology Stack

| Component | Technology |
|---|---|
| Data Platform | Databricks |
| Data Storage | Delta Tables |
| Data Warehouse Access | Databricks SQL Warehouse |
| BI Tool | Power BI Desktop |
| Data Modeling | Power BI Semantic Model |
| Calculations | DAX |
| Data Connection | Databricks Connector |
| Storage Mode | Import Mode |

### Data Flow

```mermaid
flowchart TD
    A["Databricks Gold Layer"] --> B["Databricks SQL Warehouse"]
    B --> C["Power BI Connector"]
    C --> D["Power BI Semantic Model"]
    D --> E["DAX Measures"]
    E --> F["Dashboard Visualizations"]
    F --> G["Business Reporting"]
```

### Gold Tables Imported into Power BI

**Dimension Tables**

- `dim_customer`
- `dim_loan_product`
- `dim_branch`
- `dim_loan_status`
- `dim_date`

**Fact Tables**

- `fact_loan_application`
- `fact_loan_disbursement`
- `fact_loan_payment`

A dedicated `_Measures` table is used to organize DAX measures.

## 3. Data Model & Relationships

The Power BI semantic model follows a dimensional modeling approach.

### Relationship Design

- Dimension tables filter related fact tables.
- Relationships use one-to-many cardinality where applicable.
- Cross-filter direction is Single.
- Date relationships support time-based analysis.
- Fact tables retain their individual transaction grains.

### Date Relationships

| Dimension Column | Fact Column | Status |
|---|---|---|
| dim_date.date_key | fact_loan_application.application_date_key | Active |
| dim_date.date_key | fact_loan_application.disbursement_date_key | Inactive |
| dim_date.date_key | fact_loan_disbursement.disbursement_date_key | Active |
| dim_date.date_key | fact_loan_payment.payment_date_key | Active |

The inactive application disbursement-date relationship can be activated using DAX when required.

### Date Table Configuration

The `dim_date` table is marked as the Date Table in Power BI using:

`dim_date[full_date]`

This supports DAX time-intelligence calculations.

## 4. DAX Measures

All primary DAX measures are organized in the `_Measures` table.

### 4.1 Loan Application Measures

```dax
Total Loan Applications =
SUM ( fact_loan_application[application_count] )
```

### 4.2 Loan Amount Measures

```dax
Total Requested Amount =
SUM ( fact_loan_application[requested_amount] )

Total Approved Amount =
SUM ( fact_loan_application[approved_amount] )

Average Requested Amount =
DIVIDE (
    [Total Requested Amount],
    [Total Loan Applications],
    0
)
```

### 4.3 Disbursement & Collection Measures

```dax
Total Disbursement Count =
SUM ( fact_loan_disbursement[disbursement_count] )

Total Disbursed Amount =
SUM ( fact_loan_disbursement[disbursed_amount] )

Total Payment Count =
SUM ( fact_loan_payment[payment_count] )

Total Payment Collected =
SUM ( fact_loan_payment[payment_amount] )

Total Principal Collected =
SUM ( fact_loan_payment[principal_amount] )

Total Interest Collected =
SUM ( fact_loan_payment[interest_amount] )
```

### 4.4 Approval & Portfolio Performance Measures

```dax
Approved Loan Applications =
CALCULATE (
    [Total Loan Applications],
    dim_loan_status[loan_status] IN {"APPROVED","DISBURSED"}
)

Loan Approval Rate =
DIVIDE (
    [Approved Loan Applications],
    [Total Loan Applications],
    0
)

Rejected Loan Applications =
CALCULATE (
    [Total Loan Applications],
    dim_loan_status[loan_status] = "REJECTED"
)

Loan Rejection Rate =
DIVIDE (
    [Rejected Loan Applications],
    [Total Loan Applications],
    0
)

Pending Loan Applications =
CALCULATE (
    [Total Loan Applications],
    dim_loan_status[loan_status] = "PENDING"
)

Disbursement-to-Approved Ratio =
DIVIDE (
    [Total Disbursed Amount],
    [Total Approved Amount],
    0
)
```

**Business Definition:** Approved applications include both `APPROVED` and `DISBURSED` statuses for this project.

### 4.5 Time Intelligence Measures

```dax
Previous Month Applications =
CALCULATE (
    [Total Loan Applications],
    DATEADD ( dim_date[full_date], -1, MONTH )
)

Previous Month Disbursement =
CALCULATE (
    [Total Disbursed Amount],
    DATEADD ( dim_date[full_date], -1, MONTH )
)

Previous Month Payment Collection =
CALCULATE (
    [Total Payment Collected],
    DATEADD ( dim_date[full_date], -1, MONTH )
)
```

### 4.6 Month-over-Month Growth

```dax
Application MoM Growth % =
DIVIDE (
    [Total Loan Applications] - [Previous Month Applications],
    [Previous Month Applications],
    BLANK()
)

Disbursement MoM Growth % =
DIVIDE (
    [Total Disbursed Amount] - [Previous Month Disbursement],
    [Previous Month Disbursement],
    BLANK()
)

Payment Collection MoM Growth % =
DIVIDE (
    [Total Payment Collected] - [Previous Month Payment Collection],
    [Previous Month Payment Collection],
    BLANK()
)
```

MoM growth is displayed as a percentage with two decimal places.

When the previous month has no comparable data, the measure returns BLANK rather than an artificial growth value.

## 5. Dashboard Page 1 — Executive Overview

### Purpose

Provides a high-level overview of the institution's loan portfolio and financial performance.

### KPI Cards

| KPI | DAX Measure |
|---|---|
| Total Loan Applications | Total Loan Applications |
| Loan Approval Rate | Loan Approval Rate |
| Approved Loan Applications | Approved Loan Applications |
| Total Approved Amount | Total Approved Amount |
| Total Disbursed Amount | Total Disbursed Amount |
| Total Payment Collected | Total Payment Collected |

### Visualizations

| Visualization | Type | Fields |
|---|---|---|
| Loan Status Distribution | Donut Chart | Status, Total Loan Applications |
| Applications by Branch | Bar Chart | Branch, Total Loan Applications |
| Disbursement by Loan Product | Column Chart | Product, Total Disbursed Amount |

### Slicers

- Year
- Loan Product
- Branch
- Loan Status

### Business Questions

- How many loan applications have been received?
- What is the overall approval rate?
- Which branches receive the most applications?
- Which loan products contribute the most to disbursement?
- What is the current distribution of loan application statuses?

## 6. Dashboard Page 2 — Loan Portfolio Analysis

### Purpose

Analyzes loan application performance, requested amounts, approved amounts, loan products, and branch-level performance.

### KPI Cards

- Total Loan Applications
- Total Requested Amount
- Total Approved Amount
- Loan Approval Rate

### Visualizations

| Visualization | Type | Fields |
|---|---|---|
| Applications by Product | Clustered Column | Product, Applications |
| Requested vs Approved Amount by Product | Clustered Bar | Product, Requested Amount, Approved Amount |
| Applications by Branch | Clustered Bar | Branch, Applications |
| Approved Amount by Branch | Clustered Column | Branch, Approved Amount |
| Loan Status by Product | Stacked Column | Product, Applications, Status |

### Slicers

- Year
- Loan Product
- Branch
- Loan Status

### Business Questions

- Which loan products receive the most applications?
- Which products have the highest requested amounts?
- How do requested and approved amounts compare?
- Which branches contribute the most applications?
- How does application status vary by product?

## 7. Dashboard Page 3 — Disbursement & Collection

### Purpose

Monitors loan disbursement transactions and repayment collection performance.

### KPI Cards

| KPI | DAX Measure |
|---|---|
| Total Disbursement Count | Total Disbursement Count |
| Total Disbursed Amount | Total Disbursed Amount |
| Total Payment Count | Total Payment Count |
| Total Payment Collected | Total Payment Collected |
| Total Principal Collected | Total Principal Collected |
| Total Interest Collected | Total Interest Collected |

### Visualizations

| Visualization | Type | Fields |
|---|---|---|
| Disbursement by Product | Clustered Column | Product, Disbursed Amount |
| Disbursement by Branch | Clustered Bar | Branch, Disbursed Amount |
| Principal vs Interest Collection by Product | Stacked Column | Product, Principal, Interest |
| Payment Collection by Branch | Clustered Bar | Branch, Payment Collected |
| Payment Collection by Method | Donut | Payment Method, Payment Collected |
| Disbursement by Method | Donut | Disbursement Method, Disbursed Amount |
| Monthly Disbursement Trend | Line Chart | Year-Month, Disbursed Amount |
| Monthly Payment Collection Trend | Line Chart | Year-Month, Payment Collected |

### Slicers

- Year
- Loan Product
- Branch
- Payment Method

The Payment Method slicer should primarily affect payment-related visuals. Edit interactions should be configured to prevent it from filtering disbursement visuals.

### Business Questions

- How much money has been disbursed?
- Which products and branches have the highest disbursement amounts?
- How much principal and interest have been collected?
- Which payment methods are most commonly used?
- How do disbursement and collection trends change over time?

## 8. Dashboard Page 4 — Time Intelligence

### Purpose

Analyzes monthly trends and evaluates month-over-month changes in applications, disbursements, and collections.

### KPI Cards

- Total Loan Applications
- Previous Month Applications
- Application MoM Growth %
- Total Disbursed Amount
- Previous Month Disbursement
- Disbursement MoM Growth %

Additional collection KPIs can be included:

- Total Payment Collected
- Previous Month Payment Collection
- Payment Collection MoM Growth %

### Visualizations

| Visualization | Type | Fields |
|---|---|---|
| Monthly Loan Application Trend | Line Chart | Year-Month, Applications |
| Monthly Disbursement Trend | Line Chart | Year-Month, Disbursed Amount |
| Monthly Payment Collection Trend | Line Chart | Year-Month, Payment Collected |
| MoM Growth Comparison | Line Chart | Year-Month, Application, Disbursement and Payment MoM Growth |
| Monthly Disbursement by Product | Stacked Column | Year-Month, Product, Disbursed Amount |
| Monthly Collection by Branch | Stacked Column | Year-Month, Branch, Payment Collected |
| Monthly Performance Summary | Matrix | Year-Month and monthly KPI measures |

### Slicers

- Year
- Month
- Loan Product
- Branch

### Important Time Intelligence Considerations

- Use Year-Month rather than Month Name alone to avoid mixing different years.
- Ensure the Date dimension contains a continuous calendar.
- Use `dim_date[full_date]` for time-intelligence calculations.
- Previous-month measures may return BLANK when no comparable prior-month data exists.
- Avoid interpreting small synthetic datasets as long-term business trends.

### Business Questions

- Are loan applications increasing or decreasing?
- How does monthly disbursement performance change?
- Is repayment collection growing month over month?
- Which products contribute most to monthly disbursements?
- Which branches contribute most to monthly collections?

## 9. Dashboard Design Standards

The dashboard uses a consistent visual design across all four pages.

### Color Palette

| Purpose | Color | Hex |
|---|---|---|
| Primary | Navy | #17365D |
| Secondary | Blue | #2878B5 |
| Positive / Collection | Green | #20A486 |
| Highlight | Orange | #E9A23B |
| Negative / Rejected | Red | #D9534F |
| Background | Light Gray | #F3F6FA |
| Secondary Text | Slate | #526477 |

### Typography

- Font: Segoe UI
- Page titles: 20–24 pt
- Chart titles: 12–14 pt
- KPI values: 24–32 pt

### Layout

- Page ratio: 16:9.
- Consistent KPI card sizes.
- Consistent chart spacing and alignment.
- Standardized page navigation.
- Consistent slicer placement.
- Clear titles and visual labels.

### Page Navigation

The report contains four pages:

1. Executive Overview
2. Loan Portfolio Analysis
3. Disbursement & Collection
4. Time Intelligence

A Page Navigator allows users to move between pages.

Back-to-Overview buttons are provided on the analytical pages.

## 10. Report Interaction & Usability

The report supports:

- Cross-filtering between related visuals.
- Year, product, branch, and status filtering.
- Payment-method filtering.
- Page navigation.
- Tooltips for additional KPI context.
- Consistent slicer behavior across relevant pages.

Slicer synchronization and visual interactions should be checked before publishing.

## 11. Data Validation & Reconciliation

The Power BI dashboard is validated against Databricks Gold tables.

Key reference results from the sample dataset:

| Metric | Validated Result |
|---|---:|
| Total Loan Applications | 12 |
| Approved Loan Applications | 8 |
| Loan Approval Rate | 66.67% |
| Rejected Applications | 1 |
| Rejection Rate | 8.33% |
| Pending Applications | 2 |
| Disbursement Records | 8 |
| Payment Records | 12 |

Financial reconciliation checks:

- Total Disbursed Amount matches the Gold disbursement fact.
- Total Payment Collected matches the Gold payment fact.
- Principal Collected plus Interest Collected equals Payment Collected.
- Product-level totals reconcile to overall totals.
- Branch-level totals reconcile to overall totals.

These results represent the validated synthetic dataset at the time of testing.

## 12. Publishing & Refresh

### Power BI Publishing

The report is prepared for publication through Power BI Service.

Publishing steps:

1. Save the `.pbix` file.
2. Sign in to Power BI Service.
3. Select Home → Publish.
4. Choose the appropriate workspace.
5. Verify the published report.

Actual publishing status should be recorded separately after successful publication.

### Refresh Strategy

The report uses Import mode.

A refresh is required when Gold data changes.

After publishing, configure and validate the appropriate Databricks credentials and refresh settings supported by the workspace and licensing configuration.

## 13. Known Limitations & Future Improvements

### Current Limitations

- The dashboard uses a small synthetic dataset.
- Import mode requires data refresh after upstream changes.
- Month-over-month analysis is limited by the available date range.
- No loan due-date data is available for overdue or PAR30 analysis.
- Sharing and scheduled refresh capabilities depend on Power BI licensing and workspace configuration.

### Future Improvements

- Add additional portfolio risk metrics when the required data becomes available.
- Introduce repayment schedules and overdue tracking.
- Add drill-through customer and loan analysis.
- Implement Row-Level Security (RLS) for branch-specific access.
- Improve automated refresh and monitoring.
- Add additional analytical pages as business requirements grow.

## 14. Conclusion

The Farmer Microfinance Power BI Dashboard transforms Gold-layer analytical data into interactive business reporting.

It demonstrates the practical application of:

- Dimensional data modeling.
- DAX calculations.
- KPI development.
- Time intelligence.
- Interactive reporting.
- Financial reconciliation.
- Business-focused data visualization.

The dashboard provides a foundation for monitoring loan portfolio performance and supporting data-driven decision-making.