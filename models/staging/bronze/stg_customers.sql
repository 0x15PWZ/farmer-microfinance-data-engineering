
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'customers') }}

),

cleaned AS (

    SELECT

        -- Customer identifier
        NULLIF(TRIM(customer_id), '') AS customer_id,

        -- Customer name
        NULLIF(TRIM(customer_name), '') AS customer_name,

        -- Date of birth conversion
        TRY_TO_DATE(
            NULLIF(TRIM(date_of_birth), ''),
            'yyyy-MM-dd'
        ) AS date_of_birth,

        -- Gender standardization
        UPPER(NULLIF(TRIM(gender), '')) AS gender,

        -- Keep phone number as STRING
        NULLIF(TRIM(phone_number), '') AS phone_number,

        -- Branch identifier
        NULLIF(TRIM(branch_id), '') AS branch_id,

        -- Registration date conversion
        TRY_TO_DATE(
            NULLIF(TRIM(registration_date), ''),
            'yyyy-MM-dd'
        ) AS registration_date,

        -- Customer status standardization
        UPPER(NULLIF(TRIM(customer_status), '')) AS customer_status,

        -- Ingestion metadata
        source_file,
        ingestion_timestamp,
        batch_id

    FROM source

)

SELECT *
FROM cleaned