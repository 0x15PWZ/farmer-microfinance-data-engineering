
{{ config(materialized='table') }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loan_products') }}

),

cleaned AS (

    SELECT
        -- 1. Product identifiers
        NULLIF(TRIM(product_id), '') AS product_id,

        -- 2. Product information
        NULLIF(TRIM(product_name), '') AS product_name,

        UPPER(
            NULLIF(TRIM(product_category), '')
        ) AS product_category,

        -- 3. Convert STRING to DECIMAL
        TRY_CAST(
            NULLIF(TRIM(annual_interest_rate), '')
            AS DECIMAL(10,4)
        ) AS annual_interest_rate,

        -- 4. Convert STRING to INTEGER
        TRY_CAST(
            NULLIF(TRIM(default_term_months), '')
            AS INT
        ) AS default_term_months,

        -- 5. Preserve ingestion metadata
        source_file,
        ingestion_timestamp,
        batch_id

    FROM source

)

SELECT *
FROM cleaned