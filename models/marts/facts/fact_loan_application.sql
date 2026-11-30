
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT

    -- Degenerate business identifier
    loan_id,

    -- Dimension keys
    MD5(CAST(customer_id AS STRING)) AS customer_key,

    MD5(CAST(product_id AS STRING)) AS product_key,

    MD5(CAST(branch_id AS STRING)) AS branch_key,

    MD5(CAST(loan_status AS STRING)) AS loan_status_key,

    CAST(
        DATE_FORMAT(application_date, 'yyyyMMdd')
        AS INT
    ) AS application_date_key,

    CAST(
        DATE_FORMAT(disbursement_date, 'yyyyMMdd')
        AS INT
    ) AS disbursement_date_key,

    -- Loan measures
    requested_amount,
    approved_amount,

    loan_interest_rate AS annual_interest_rate,

    term_months,

    -- Additive count measure
    1 AS application_count

FROM {{ ref('int_loan_details') }}