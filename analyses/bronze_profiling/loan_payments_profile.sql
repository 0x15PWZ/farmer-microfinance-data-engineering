-- Basic loan payments profiling
SELECT
    COUNT(*) AS total_payments,
    COUNT(DISTINCT payment_id) AS unique_payment_ids,
    COUNT(DISTINCT loan_id) AS unique_loans,

    SUM(payment_amount) AS total_payment_amount,
    SUM(principal_amount) AS total_principal_amount,
    SUM(interest_amount) AS total_interest_amount,

    ROUND(AVG(payment_amount), 2) AS average_payment_amount,
    MIN(payment_date) AS first_payment_date,
    MAX(payment_date) AS latest_payment_date

FROM {{ ref('stg_loan_payments') }};

-- Loan payment methods analysis

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    SUM(payment_amount) AS total_payment_amount,
    SUM(principal_amount) AS total_principal_amount,
    SUM(interest_amount) AS total_interest_amount,
    ROUND(AVG(payment_amount), 2) AS average_payment_amount
FROM {{ ref('stg_loan_payments') }}
GROUP BY payment_method
ORDER BY total_payment_amount DESC;

-- Loan payments and loans analysis

SELECT
    p.loan_id,
    l.customer_id,
    l.product_id,
    l.branch_id,
    l.loan_status,
    COUNT(p.payment_id) AS total_payments,
    SUM(p.payment_amount) AS total_payment_amount,
    SUM(p.principal_amount) AS total_principal_paid,
    SUM(p.interest_amount) AS total_interest_paid,
    MIN(p.payment_date) AS first_payment_date,
    MAX(p.payment_date) AS latest_payment_date
FROM {{ ref('stg_loan_payments') }} p
LEFT JOIN {{ ref('stg_loans') }} l
    ON p.loan_id = l.loan_id
GROUP BY
    p.loan_id,
    l.customer_id,
    l.product_id,
    l.branch_id,
    l.loan_status
ORDER BY total_payment_amount DESC;

-- Monthly loan payments analysis

SELECT
    DATE_TRUNC('MONTH', payment_date) AS payment_month,
    COUNT(*) AS total_payments,
    SUM(payment_amount) AS total_payment_amount,
    SUM(principal_amount) AS total_principal_paid,
    SUM(interest_amount) AS total_interest_collected
FROM {{ ref('stg_loan_payments') }}
GROUP BY DATE_TRUNC('MONTH', payment_date)
ORDER BY payment_month;