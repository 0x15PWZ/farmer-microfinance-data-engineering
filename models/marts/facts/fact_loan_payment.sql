
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT

    -- Transaction identifiers
    payment_id,
    loan_id,

    -- Dimension keys
    MD5(CAST(customer_id AS STRING)) AS customer_key,

    MD5(CAST(product_id AS STRING)) AS product_key,

    MD5(CAST(branch_id AS STRING)) AS branch_key,

    MD5(CAST(loan_status AS STRING)) AS loan_status_key,

    CAST(
        DATE_FORMAT(payment_date, 'yyyyMMdd')
        AS INT
    ) AS payment_date_key,

    -- Payment measures
    payment_amount,
    principal_amount,
    interest_amount,

    1 AS payment_count,

    -- Descriptive attribute
    payment_method

FROM {{ ref('int_payment_details') }}