
SELECT
    COUNT(*) AS total_loans,
    COUNT(DISTINCT loan_id) AS unique_loans,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(DISTINCT branch_id) AS unique_branches,
    SUM(requested_amount) AS total_requested_amount,
    SUM(approved_amount) AS total_approved_amount,
    AVG(annual_interest_rate) AS average_interest_rate,
    AVG(term_months) AS average_term_months
FROM {{ ref('stg_loans') }};

SELECT
    loan_status,
    COUNT(*) AS total_loans,
    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER (), 0),
        2
    ) AS percentage
FROM {{ ref('stg_loans') }}
GROUP BY loan_status
ORDER BY total_loans DESC;

SELECT
    product_id,
    COUNT(*) AS total_loans,
    SUM(requested_amount) AS total_requested_amount,
    SUM(approved_amount) AS total_approved_amount,
    AVG(annual_interest_rate) AS average_interest_rate,
    AVG(term_months) AS average_term_months
FROM {{ ref('stg_loans') }}
GROUP BY product_id
ORDER BY total_loans DESC;

SELECT
    COUNT(*) AS total_rows,
    SUM(
        CASE WHEN loan_id IS NULL
        THEN 1 ELSE 0 END
    ) AS null_loan_ids,
    SUM(
        CASE WHEN customer_id IS NULL
        THEN 1 ELSE 0 END
    ) AS null_customer_ids,
    SUM(
        CASE WHEN product_id IS NULL
        THEN 1 ELSE 0 END
    ) AS null_product_ids,
    SUM(
        CASE WHEN branch_id IS NULL
        THEN 1 ELSE 0 END
    ) AS null_branch_ids,
    SUM(
        CASE WHEN application_date IS NULL
        THEN 1 ELSE 0 END
    ) AS null_application_dates,
    SUM(
        CASE WHEN requested_amount IS NULL
        THEN 1 ELSE 0 END
    ) AS null_requested_amounts,
    SUM(
        CASE WHEN loan_status IS NULL
        THEN 1 ELSE 0 END
    ) AS null_loan_statuses
FROM {{ ref('stg_loans') }};