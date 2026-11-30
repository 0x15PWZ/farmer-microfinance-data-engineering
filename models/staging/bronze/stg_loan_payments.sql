
{{ config(materialized='table') }}

WITH source AS (
    SELECT *
    FROM {{ source('bronze', 'loan_payments') }}
),

cleaned AS (
    SELECT
        NULLIF(TRIM(payment_id), '') AS payment_id,
        NULLIF(TRIM(loan_id), '') AS loan_id,

        TRY_TO_DATE(
            NULLIF(TRIM(payment_date), ''),
            'yyyy-MM-dd'
        ) AS payment_date,

        TRY_CAST(
            NULLIF(TRIM(payment_amount), '')
            AS DECIMAL(18,2)
        ) AS payment_amount,

        TRY_CAST(
            NULLIF(TRIM(principal_amount), '')
            AS DECIMAL(18,2)
        ) AS principal_amount,

        TRY_CAST(
            NULLIF(TRIM(interest_amount), '')
            AS DECIMAL(18,2)
        ) AS interest_amount,

        UPPER(NULLIF(TRIM(payment_method), '')) AS payment_method,

        source_file,
        ingestion_timestamp,
        batch_id

    FROM source
)

SELECT *
FROM cleaned