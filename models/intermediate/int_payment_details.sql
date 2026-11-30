
{{ config(materialized='table') }}

WITH payments AS (

    SELECT *
    FROM {{ ref('stg_loan_payments') }}

),

loan_details AS (

    SELECT *
    FROM {{ ref('int_loan_details') }}

),

payment_details AS (

    SELECT

        -- Payment information
        p.payment_id,
        p.loan_id,
        p.payment_date,
        p.payment_amount,
        p.principal_amount,
        p.interest_amount,
        p.payment_method,

        -- Loan information
        l.loan_status,
        l.application_date,
        l.disbursement_date,
        l.requested_amount,
        l.approved_amount,
        l.loan_interest_rate,
        l.term_months,

        -- Customer information
        l.customer_id,
        l.customer_name,
        l.gender,
        l.customer_status,

        -- Product information
        l.product_id,
        l.product_name,
        l.product_category,

        -- Branch information
        l.branch_id,
        l.branch_name,
        l.city,
        l.region,

        -- Metadata
        p.source_file,
        p.ingestion_timestamp,
        p.batch_id

    FROM payments p

    LEFT JOIN loan_details l
        ON p.loan_id = l.loan_id

)

SELECT *
FROM payment_details