
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loan_products') }}

),

cleaned AS (

    SELECT

        -- Product identifier
        NULLIF(TRIM(product_id), '') AS product_id,

        -- Product name
        NULLIF(TRIM(product_name), '') AS product_name,

        -- Product category standardization
        UPPER(NULLIF(TRIM(product_category), '')) AS product_category,

        -- Annual interest rate
        TRY_CAST(
            NULLIF(TRIM(annual_interest_rate), '') AS DECIMAL(8, 4)
        ) AS annual_interest_rate,

        -- Default loan term
        TRY_CAST(
            NULLIF(TRIM(default_term_months), '') AS INT
        ) AS default_term_months,

        -- Ingestion metadata
        source_file,
        file_fingerprint,
        ingestion_timestamp,
        batch_id,
        run_id

    FROM source

),

ranked AS (

    SELECT

        *,

        ROW_NUMBER() OVER (
            PARTITION BY product_id
            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC
        ) AS row_num

    FROM cleaned
    WHERE product_id IS NOT NULL

)

SELECT

    product_id,
    product_name,
    product_category,
    annual_interest_rate,
    default_term_months,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked
WHERE row_num = 1