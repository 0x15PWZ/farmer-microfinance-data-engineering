-- Basic profiling

SELECT
    COUNT(*) AS total_disbursements,

    COUNT(DISTINCT disbursement_id)
        AS unique_disbursement_ids,

    COUNT(DISTINCT loan_id)
        AS unique_loans,

    SUM(disbursed_amount)
        AS total_disbursed_amount,

    ROUND(AVG(disbursed_amount), 2)
        AS average_disbursed_amount,

    MIN(disbursed_amount)
        AS minimum_disbursed_amount,

    MAX(disbursed_amount)
        AS maximum_disbursed_amount,

    MIN(disbursement_date)
        AS first_disbursement_date,

    MAX(disbursement_date)
        AS last_disbursement_date

FROM {{ ref('stg_loan_disbursements') }};

-- Disbursement methods analysis

SELECT
    disbursement_method,

    COUNT(*) AS total_disbursements,

    COUNT(DISTINCT loan_id) AS unique_loans,

    SUM(disbursed_amount) AS total_disbursed_amount,

    ROUND(
        AVG(disbursed_amount),
        2
    ) AS average_disbursed_amount,

    ROUND(
        SUM(disbursed_amount) * 100.0
        / NULLIF(
            SUM(SUM(disbursed_amount)) OVER (),
            0
        ),
        2
    ) AS percentage_of_total_amount

FROM {{ ref('stg_loan_disbursements') }}
GROUP BY disbursement_method
ORDER BY total_disbursed_amount DESC;

-- Disbursement by loans analysis

SELECT
    d.loan_id,

    COUNT(*) AS disbursement_count,

    SUM(d.disbursed_amount) AS total_disbursed_amount,

    MIN(d.disbursement_date) AS first_disbursement_date,

    MAX(d.disbursement_date) AS last_disbursement_date,

    l.customer_id,

    l.product_id,

    l.branch_id,

    l.loan_status,

    l.approved_amount

FROM {{ ref('stg_loan_disbursements') }} d

LEFT JOIN {{ ref('stg_loans') }} l
    ON TRIM(d.loan_id) = TRIM(l.loan_id)

GROUP BY
    d.loan_id,
    l.customer_id,
    l.product_id,
    l.branch_id,
    l.loan_status,
    l.approved_amount

ORDER BY total_disbursed_amount DESC;