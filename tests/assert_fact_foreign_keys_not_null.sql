SELECT
    'fact_loan_application' AS fact_name,
    loan_id AS record_id

FROM {{ ref('fact_loan_application') }}

WHERE
    customer_key IS NULL
    OR product_key IS NULL
    OR branch_key IS NULL
    OR loan_status_key IS NULL

UNION ALL

SELECT
    'fact_loan_disbursement',
    disbursement_id

FROM {{ ref('fact_loan_disbursement') }}

WHERE
    loan_id IS NULL
    OR customer_key IS NULL
    OR product_key IS NULL
    OR branch_key IS NULL
    OR loan_status_key IS NULL

UNION ALL

SELECT
    'fact_loan_payment',
    payment_id

FROM {{ ref('fact_loan_payment') }}

WHERE
    loan_id IS NULL
    OR customer_key IS NULL
    OR product_key IS NULL
    OR branch_key IS NULL
    OR loan_status_key IS NULL