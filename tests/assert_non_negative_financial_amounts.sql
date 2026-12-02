SELECT
    'fact_loan_application' AS fact_name,
    loan_id AS record_id

FROM {{ ref('fact_loan_application') }}

WHERE
    requested_amount IS NULL
    OR approved_amount IS NULL
    OR requested_amount < 0
    OR approved_amount < 0

UNION ALL

SELECT
    'fact_loan_disbursement',
    disbursement_id

FROM {{ ref('fact_loan_disbursement') }}

WHERE
    disbursed_amount IS NULL
    OR disbursed_amount < 0

UNION ALL

SELECT
    'fact_loan_payment',
    payment_id

FROM {{ ref('fact_loan_payment') }}

WHERE
    payment_amount IS NULL
    OR principal_amount IS NULL
    OR interest_amount IS NULL
    OR payment_amount < 0
    OR principal_amount < 0
    OR interest_amount < 0