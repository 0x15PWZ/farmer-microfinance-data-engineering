
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'branches') }}

),

cleaned AS (

    SELECT

        -- Branch identifier
        NULLIF(TRIM(branch_id), '') AS branch_id,

        -- Branch name
        NULLIF(TRIM(branch_name), '') AS branch_name,

        -- City
        NULLIF(TRIM(city), '') AS city,

        -- Region standardization
        UPPER(NULLIF(TRIM(region), '')) AS region,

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
            PARTITION BY branch_id
            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC
        ) AS row_num

    FROM cleaned
    WHERE branch_id IS NOT NULL

)

SELECT

    branch_id,
    branch_name,
    city,
    region,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked
WHERE row_num = 1