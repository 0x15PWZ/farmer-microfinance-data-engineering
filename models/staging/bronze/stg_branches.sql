{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'branches') }}

),

cleaned AS (

    SELECT
        NULLIF(TRIM(branch_id), '') AS branch_id,

        NULLIF(TRIM(branch_name), '') AS branch_name,

        NULLIF(TRIM(city), '') AS city,

        NULLIF(TRIM(region), '') AS region,

        source_file,

        ingestion_timestamp,

        batch_id

    FROM source

)

SELECT *
FROM cleaned