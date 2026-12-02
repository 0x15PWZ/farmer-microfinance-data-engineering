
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

            PARTITION BY customer_id

            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC

        ) AS row_num

    FROM cleaned

    WHERE customer_id IS NOT NULL

)

SELECT

    customer_id,
    customer_name,
    date_of_birth,
    gender,
    phone_number,
    branch_id,
    registration_date,
    customer_status,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked

WHERE row_num = 1