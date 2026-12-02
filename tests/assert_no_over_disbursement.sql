WITH approved_loans AS (

    SELECT
        loan_id,
        approved_amount

    FROM {{ ref('fact_loan_application') }}

),

disbursement_summary AS (

    SELECT
        loan_id,
        SUM(disbursed_amount) AS total_disbursed_amount

    FROM {{ ref('fact_loan_disbursement') }}

    GROUP BY loan_id

)

SELECT
    a.loan_id,
    a.approved_amount,
    d.total_disbursed_amount

FROM approved_loans a

INNER JOIN disbursement_summary d
    ON a.loan_id = d.loan_id

WHERE
    a.approved_amount IS NULL
    OR d.total_disbursed_amount > a.approved_amount + 0.01