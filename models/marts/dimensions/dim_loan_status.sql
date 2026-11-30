
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT DISTINCT
    MD5(CAST(loan_status AS STRING)) AS loan_status_key,
    loan_status

FROM {{ ref('int_loan_details') }}

WHERE loan_status IS NOT NULL