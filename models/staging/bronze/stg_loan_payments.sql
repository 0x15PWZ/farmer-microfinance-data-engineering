
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loan_payments') }}

),

cleaned AS (

    SELECT

        -- Payment identifier
        NULLIF(TRIM(payment_id), '') AS payment_id,

        -- Loan identifier
        NULLIF(TRIM(loan_id), '') AS loan_id,

        -- Payment date
        TRY_TO_DATE(
            NULLIF(TRIM(payment_date), ''),
            'yyyy-MM-dd'
        ) AS payment_date,

        -- Payment amount
        TRY_CAST(
            NULLIF(TRIM(payment_amount), '') AS DECIMAL(18, 2)
        ) AS payment_amount,

        -- Principal amount
        TRY_CAST(
            NULLIF(TRIM(principal_amount), '') AS DECIMAL(18, 2)
        ) AS principal_amount,

        -- Interest amount
        TRY_CAST(
            NULLIF(TRIM(interest_amount), '') AS DECIMAL(18, 2)
        ) AS interest_amount,

        -- Payment method standardization
        UPPER(NULLIF(TRIM(payment_method), '')) AS payment_method,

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
            PARTITION BY payment_id
            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC
        ) AS row_num

    FROM cleaned
    WHERE payment_id IS NOT NULL

)

SELECT

    payment_id,
    loan_id,
    payment_date,
    payment_amount,
    principal_amount,
    interest_amount,
    payment_method,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked
WHERE row_num = 1