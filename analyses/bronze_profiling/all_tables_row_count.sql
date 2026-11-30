-- All tables row count
SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows
FROM {{ source('bronze', 'customers') }}

UNION ALL

SELECT
    'branches',
    COUNT(*)
FROM {{ source('bronze', 'branches') }}

UNION ALL

SELECT
    'loan_products',
    COUNT(*)
FROM {{ source('bronze', 'loan_products') }}

UNION ALL

SELECT
    'loans',
    COUNT(*)
FROM {{ source('bronze', 'loans') }}

UNION ALL

SELECT
    'loan_disbursements',
    COUNT(*)
FROM {{ source('bronze', 'loan_disbursements') }}

UNION ALL

SELECT
    'loan_payments',
    COUNT(*)
FROM {{ source('bronze', 'loan_payments') }};