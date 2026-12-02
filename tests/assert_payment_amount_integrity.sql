SELECT
    payment_id,
    loan_id,
    payment_amount,
    principal_amount,
    interest_amount

FROM {{ ref('fact_loan_payment') }}

WHERE
    payment_amount IS NULL
    OR principal_amount IS NULL
    OR interest_amount IS NULL

    OR ABS(
        payment_amount
        - (principal_amount + interest_amount)
    ) > 0.01