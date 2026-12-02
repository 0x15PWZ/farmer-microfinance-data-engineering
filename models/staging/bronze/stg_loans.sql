
{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loans') }}

),

cleaned AS (

    SELECT

        -- Loan identifier
        NULLIF(TRIM(loan_id), '') AS loan_id,

        -- Foreign keys
        NULLIF(TRIM(customer_id), '') AS customer_id,
        NULLIF(TRIM(product_id), '') AS product_id,
        NULLIF(TRIM(branch_id), '') AS branch_id,

        -- Application date
        TRY_TO_DATE(
            NULLIF(TRIM(application_date), ''),
            'yyyy-MM-dd'
        ) AS application_date,

        -- Disbursement date
        TRY_TO_DATE(
            NULLIF(TRIM(disbursement_date), ''),
            'yyyy-MM-dd'
        ) AS disbursement_date,

        -- Loan amounts
        TRY_CAST(
            NULLIF(TRIM(requested_amount), '') AS DECIMAL(18, 2)
        ) AS requested_amount,

        TRY_CAST(
            NULLIF(TRIM(approved_amount), '') AS DECIMAL(18, 2)
        ) AS approved_amount,

        -- Interest rate
        TRY_CAST(
            NULLIF(TRIM(annual_interest_rate), '') AS DECIMAL(8, 4)
        ) AS annual_interest_rate,

        -- Loan term
        TRY_CAST(
            NULLIF(TRIM(term_months), '') AS INT
        ) AS term_months,

        -- Loan status standardization
        UPPER(NULLIF(TRIM(loan_status), '')) AS loan_status,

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
            PARTITION BY loan_id
            ORDER BY
                ingestion_timestamp DESC,
                run_id DESC,
                file_fingerprint DESC
        ) AS row_num

    FROM cleaned
    WHERE loan_id IS NOT NULL

)

SELECT

    loan_id,
    customer_id,
    product_id,
    branch_id,
    application_date,
    disbursement_date,
    requested_amount,
    approved_amount,
    annual_interest_rate,
    term_months,
    loan_status,

    source_file,
    file_fingerprint,
    ingestion_timestamp,
    batch_id,
    run_id

FROM ranked
WHERE row_num = 1