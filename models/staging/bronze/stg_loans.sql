{{ config(
    materialized='table'
) }}

WITH source AS (

    SELECT *
    FROM {{ source('bronze', 'loans') }}

),

cleaned AS (

    SELECT

        -- Primary Key
        NULLIF(TRIM(loan_id), '') AS loan_id,

        -- Foreign Keys
        NULLIF(TRIM(customer_id), '') AS customer_id,

        NULLIF(TRIM(product_id), '') AS product_id,

        NULLIF(TRIM(branch_id), '') AS branch_id,

        -- Date Conversion
        TRY_CAST(
            NULLIF(TRIM(application_date), '')
            AS DATE
        ) AS application_date,

        TRY_CAST(
            NULLIF(TRIM(disbursement_date), '')
            AS DATE
        ) AS disbursement_date,

        -- Financial Amount Conversion
        TRY_CAST(
            NULLIF(TRIM(requested_amount), '')
            AS DECIMAL(18,2)
        ) AS requested_amount,

        TRY_CAST(
            NULLIF(TRIM(approved_amount), '')
            AS DECIMAL(18,2)
        ) AS approved_amount,

        TRY_CAST(
            NULLIF(TRIM(annual_interest_rate), '')
            AS DECIMAL(10,4)
        ) AS annual_interest_rate,

        -- Loan Term Conversion
        TRY_CAST(
            NULLIF(TRIM(term_months), '')
            AS INT
        ) AS term_months,

        -- Standardize Loan Status
        UPPER(
            NULLIF(TRIM(loan_status), '')
        ) AS loan_status,

        -- Preserve Ingestion Metadata
        source_file,

        ingestion_timestamp,

        batch_id

    FROM source

)

SELECT *
FROM cleaned