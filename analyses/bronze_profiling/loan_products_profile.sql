
-- Basis profiling
SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    COUNT(*) - COUNT(product_id) AS null_product_ids,
    COUNT(DISTINCT product_name) AS unique_product_names,
    COUNT(DISTINCT product_category) AS unique_product_categories,
    MIN(annual_interest_rate) AS min_interest_rate,
    MAX(annual_interest_rate) AS max_interest_rate,
    ROUND(AVG(annual_interest_rate), 2) AS avg_interest_rate,
    MIN(default_term_months) AS min_default_term,
    MAX(default_term_months) AS max_default_term,
    ROUND(AVG(default_term_months), 2) AS avg_default_term
FROM {{ ref('stg_loan_products') }}

-- Product category analysis

SELECT
    product_category,
    COUNT(*) AS total_products,
    ROUND(
        AVG(annual_interest_rate),
        2
    ) AS avg_interest_rate,
    ROUND(
        AVG(default_term_months),
        2
    ) AS avg_default_term_months,
    MIN(annual_interest_rate) AS min_interest_rate,
    MAX(annual_interest_rate) AS max_interest_rate
FROM {{ ref('stg_loan_products') }}
GROUP BY product_category
ORDER BY total_products DESC;

-- Product detail report

SELECT
    product_id,
    product_name,
    product_category,
    annual_interest_rate,
    default_term_months,
    CASE
        WHEN annual_interest_rate IS NULL
            THEN 'MISSING INTEREST RATE'
        WHEN annual_interest_rate < 0
            THEN 'INVALID INTEREST RATE'
        ELSE 'VALID'
    END AS interest_rate_status,
    CASE
        WHEN default_term_months IS NULL
            THEN 'MISSING TERM'
        WHEN default_term_months <= 0
            THEN 'INVALID TERM'
        ELSE 'VALID'
    END AS term_status,
    source_file,
    ingestion_timestamp,
    batch_id
FROM {{ ref('stg_loan_products') }}
ORDER BY product_id;