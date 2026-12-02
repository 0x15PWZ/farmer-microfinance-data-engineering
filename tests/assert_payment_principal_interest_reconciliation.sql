SELECT
    SUM(payment_amount) AS total_payment_amount,
    SUM(principal_amount) AS total_principal_amount,
    SUM(interest_amount) AS total_interest_amount

FROM {{ ref('fact_loan_payment') }}

HAVING
    ABS(
        SUM(payment_amount)
        - SUM(principal_amount)
        - SUM(interest_amount)
    ) > 0.01