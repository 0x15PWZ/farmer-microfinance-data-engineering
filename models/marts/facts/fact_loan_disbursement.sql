
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT

    -- Transaction identifier
    d.disbursement_id,

    -- Related loan identifier
    d.loan_id,

    -- Dimension keys
    MD5(CAST(l.customer_id AS STRING)) AS customer_key,

    MD5(CAST(l.product_id AS STRING)) AS product_key,

    MD5(CAST(l.branch_id AS STRING)) AS branch_key,

    MD5(CAST(l.loan_status AS STRING)) AS loan_status_key,

    CAST(
        DATE_FORMAT(d.disbursement_date, 'yyyyMMdd')
        AS INT
    ) AS disbursement_date_key,

    -- Measures
    d.disbursed_amount,

    1 AS disbursement_count,

    -- Descriptive attribute
    d.disbursement_method

FROM {{ ref('stg_loan_disbursements') }} d

LEFT JOIN {{ ref('int_loan_details') }} l
    ON d.loan_id = l.loan_id