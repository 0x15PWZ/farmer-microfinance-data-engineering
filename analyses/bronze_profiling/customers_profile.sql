
-- Customer table basic profile
SELECT
    COUNT(*) AS total_rows,
    COUNT(customer_id) AS non_null_customer_ids,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(*) - COUNT(customer_id) AS null_customer_ids,
    COUNT(customer_name) AS non_null_customer_names,
    COUNT(DISTINCT gender) AS distinct_genders,
    COUNT(DISTINCT customer_status) AS distinct_customer_statuses
FROM {{ ref('stg_customers') }};

-- Dupicate customer id profiling
SELECT
    customer_id,
    COUNT(*) AS duplicate_count

FROM {{ ref('stg_customers') }}
WHERE customer_id IS NOT NULL
  AND TRIM(customer_id) != ''
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Nulls, Blank & Whitespace Profiling
SELECT
    COUNT(*) AS total_rows,

    SUM(CASE
        WHEN customer_id IS NULL THEN 1 ELSE 0
    END) AS null_customer_id,

    SUM(CASE
        WHEN TRIM(customer_id) = '' THEN 1 ELSE 0
    END) AS blank_customer_id,

    SUM(CASE
        WHEN customer_name IS NULL THEN 1 ELSE 0
    END) AS null_customer_name,

    SUM(CASE
        WHEN customer_name IS NOT NULL
         AND TRIM(customer_name) = ''
        THEN 1 ELSE 0
    END) AS blank_customer_name,

    SUM(CASE
        WHEN phone_number IS NULL THEN 1 ELSE 0
    END) AS null_phone_number,

    SUM(CASE
        WHEN phone_number IS NOT NULL
         AND TRIM(phone_number) = ''
        THEN 1 ELSE 0
    END) AS blank_phone_number,

    SUM(CASE
        WHEN branch_id IS NULL THEN 1 ELSE 0
    END) AS null_branch_id

FROM {{ ref ('stg_customers')}};

-- Customers gender and  status profiling
SELECT
    gender,
    COUNT(*) AS total_customers
FROM {{ ref('stg_customers') }}
GROUP BY gender
ORDER BY total_customers DESC;

SELECT
    customer_status,
    COUNT(*) AS total_customers
FROM {{ ref('stg_customers') }}
GROUP BY customer_status
ORDER BY total_customers DESC;

-- Date format profiling
SELECT
    COUNT(*) AS total_rows,

    SUM(CASE
        WHEN date_of_birth IS NULL THEN 1 ELSE 0
    END) AS null_dob,

    SUM(CASE
        WHEN date_of_birth IS NOT NULL
            AND TRIM(date_of_birth) = ''
        THEN 1 ELSE 0
    END) AS blank_dob,

    SUM(CASE
        WHEN date_of_birth IS NOT NULL
            AND TRIM(date_of_birth) != ''
            AND TRY_TO_DATE(TRIM(date_of_birth), 'yyyy-MM-dd') IS NULL
        THEN 1 ELSE 0
    END) AS invalid_dob,

    SUM(CASE
        WHEN registration_date IS NOT NULL
            AND TRIM(registration_date) != ''
            AND TRY_TO_DATE(TRIM(registration_date), 'yyyy-MM-dd') IS NULL
        THEN 1 ELSE 0
    END) AS invalid_registration_date

FROM {{ ref('stg_customers') }};

-- Branch relationship profiling
SELECT
    c.customer_id,
    c.branch_id
FROM {{ ref('stg_customers') }} c
LEFT JOIN {{ ref('stg_branches') }} b
    ON TRIM(c.branch_id) = TRIM(b.branch_id)
WHERE c.branch_id IS NOT NULL
    AND TRIM(c.branch_id) != ''
    AND b.branch_id IS NULL;

-- Ingestion Metadata Profiling
SELECT
    source_file,
    batch_id,
    COUNT(*) AS total_rows,
    MIN(ingestion_timestamp) AS first_ingested_at,
    MAX(ingestion_timestamp) AS last_ingested_at
FROM {{ ref('stg_customers') }}
GROUP BY
    source_file,
    batch_id
ORDER BY
    last_ingested_at DESC;