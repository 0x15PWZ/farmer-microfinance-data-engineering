-- Basic Profiling
SELECT
    COUNT(*) AS total_rows,
    COUNT(branch_id) AS non_null_branch_ids,
    COUNT(DISTINCT branch_id) AS unique_branch_ids,
    COUNT(*) - COUNT(branch_id) AS null_branch_ids,
    COUNT(DISTINCT branch_name) AS unique_branch_names,
    COUNT(DISTINCT city) AS unique_cities,
    COUNT(DISTINCT region) AS unique_regions
FROM {{ ref('stg_branches') }};

-- Nulls & Blank Checking
SELECT
    COUNT(*) AS total_rows,

    SUM(CASE
        WHEN branch_id IS NULL THEN 1 ELSE 0
    END) AS null_branch_id,

    SUM(CASE
        WHEN branch_id IS NOT NULL
         AND TRIM(branch_id) = ''
        THEN 1 ELSE 0
    END) AS blank_branch_id,

    SUM(CASE
        WHEN branch_name IS NULL THEN 1 ELSE 0
    END) AS null_branch_name,

    SUM(CASE
        WHEN branch_name IS NOT NULL
         AND TRIM(branch_name) = ''
        THEN 1 ELSE 0
    END) AS blank_branch_name,

    SUM(CASE
        WHEN city IS NULL THEN 1 ELSE 0
    END) AS null_city,

    SUM(CASE
        WHEN city IS NOT NULL
         AND TRIM(city) = ''
        THEN 1 ELSE 0
    END) AS blank_city,

    SUM(CASE
        WHEN region IS NULL THEN 1 ELSE 0
    END) AS null_region,

    SUM(CASE
        WHEN region IS NOT NULL
         AND TRIM(region) = ''
        THEN 1 ELSE 0
    END) AS blank_region

FROM {{ ref('stg_branches') }};

-- Duplicate Branche IDs
SELECT
    branch_id,
    COUNT(*) AS duplicate_count

FROM  {{ ref('stg_branches') }}
WHERE branch_id IS NOT NULL
    AND TRIM(branch_id) != ''
GROUP BY branch_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Branch name duplicate profiling
SELECT
    LOWER(TRIM(branch_name)) AS normalized_branch_name,
    COUNT(*) AS total_records,
    COUNT(DISTINCT branch_id) AS distinct_branch_ids

FROM {{ ref('stg_branches') }}
WHERE branch_name IS NOT NULL
    AND TRIM(branch_name) != ''
GROUP BY LOWER(TRIM(branch_name))
HAVING COUNT(*) > 1;

-- City & Region Distribution
SELECT
    region,
    city,
    COUNT(*) AS total_branches
FROM {{ ref('stg_branches') }}
GROUP BY
    region,
    city
ORDER BY
    region,
    city;

-- Ingestion Meta data Profiling
SELECT
    source_file,
    batch_id,
    COUNT(*) AS total_rows,
    MIN(ingestion_timestamp) AS first_ingested_at,
    MAX(ingestion_timestamp) AS last_ingested_at
FROM {{ ref('stg_branches')}}
GROUP BY
    source_file,
    batch_id
ORDER BY
    last_ingested_at DESC;