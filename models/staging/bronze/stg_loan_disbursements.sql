
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loan_disbursements') }}

),

cleaned AS (

    SELECT

        -- Disbursement identifier
        NULLIF(TRIM(disbursement_id), '') AS disbursement_id,

        -- Loan identifier
        NULLIF(TRIM(loan_id), '') AS loan_id,

        -- Disbursement date
        TRY_TO_DATE(
            NULLIF(TRIM(disbursement_date), ''),
            'yyyy-MM-dd'
        ) AS disbursement_date,

        -- Disbursed amount
        TRY_CAST(
            NULLIF(TRIM(disbursed_amount), '') AS DECIMAL(18, 2)
        ) AS disbursed_amount,

        -- Disbursement method standardization
        UPPER(NULLIF(TRIM(disbursement_method), '')) AS disbursement_method,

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
            PARTITION BY disbursement_id
            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC
        ) AS row_num

    FROM cleaned
    WHERE disbursement_id IS NOT NULL

)

SELECT

    disbursement_id,
    loan_id,
    disbursement_date,
    disbursed_amount,
    disbursement_method,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked
WHERE row_num = 1