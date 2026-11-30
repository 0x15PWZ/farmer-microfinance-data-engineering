
{{ config(materialized='table') }}

WITH loans AS (

    SELECT *
    FROM {{ ref('stg_loans') }}

),

customers AS (

    SELECT *
    FROM {{ ref('stg_customers') }}

),

loan_products AS (

    SELECT *
    FROM {{ ref('stg_loan_products') }}

),

branches AS (

    SELECT *
    FROM {{ ref('stg_branches') }}

),

disbursement_summary AS (

    SELECT
        loan_id,

        COUNT(disbursement_id) AS total_disbursements,

        SUM(disbursed_amount) AS total_disbursed_amount,

        MIN(disbursement_date) AS first_disbursement_date,

        MAX(disbursement_date) AS latest_disbursement_date

    FROM {{ ref('stg_loan_disbursements') }}

    GROUP BY loan_id

),

loan_details AS (

    SELECT

        -- Loan information
        l.loan_id,
        l.application_date,
        l.disbursement_date,
        l.loan_status,

        l.requested_amount,
        l.approved_amount,
        l.annual_interest_rate AS loan_interest_rate,
        l.term_months,

        -- Customer information
        c.customer_id,
        c.customer_name,
        c.date_of_birth,
        c.gender,
        c.phone_number,
        c.registration_date,
        c.customer_status,

        -- Product information
        lp.product_id,
        lp.product_name,
        lp.product_category,
        lp.annual_interest_rate AS product_interest_rate,
        lp.default_term_months,

        -- Branch information
        b.branch_id,
        b.branch_name,
        b.city,
        b.region,

        -- Disbursement summary
        COALESCE(
            ds.total_disbursements,
            0
        ) AS total_disbursements,

        COALESCE(
            ds.total_disbursed_amount,
            CAST(0 AS DECIMAL(18,2))
        ) AS total_disbursed_amount,

        ds.first_disbursement_date,
        ds.latest_disbursement_date,

        -- Metadata
        l.source_file,
        l.ingestion_timestamp,
        l.batch_id

    FROM loans l

    LEFT JOIN customers c
        ON l.customer_id = c.customer_id

    LEFT JOIN loan_products lp
        ON l.product_id = lp.product_id

    LEFT JOIN branches b
        ON l.branch_id = b.branch_id

    LEFT JOIN disbursement_summary ds
        ON l.loan_id = ds.loan_id

)

SELECT *
FROM loan_details