
{{ config(materialized='table') }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loan_disbursements') }}

),

cleaned AS (

    SELECT
        -- 1. Disbursement identifier
        NULLIF(TRIM(disbursement_id), '') AS disbursement_id,

        -- 2. Loan reference
        NULLIF(TRIM(loan_id), '') AS loan_id,

        -- 3. Convert STRING to DATE
        TRY_TO_DATE(
            NULLIF(TRIM(disbursement_date), ''),
            'yyyy-MM-dd'
        ) AS disbursement_date,

        -- 4. Convert STRING to DECIMAL
        TRY_CAST(
            NULLIF(TRIM(disbursed_amount), '')
            AS DECIMAL(18,2)
        ) AS disbursed_amount,

        -- 5. Standardize disbursement method
        UPPER(
            NULLIF(TRIM(disbursement_method), '')
        ) AS disbursement_method,

        -- 6. Preserve ingestion metadata
        source_file,
        ingestion_timestamp,
        batch_id

    FROM source

)

SELECT *
FROM cleaned