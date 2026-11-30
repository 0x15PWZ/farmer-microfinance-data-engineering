
{{ config(
    materialized='table',
    schema='gold'
) }}

WITH all_dates AS (

    SELECT application_date AS event_date
    FROM {{ ref('stg_loans') }}

    UNION ALL

    SELECT disbursement_date AS event_date
    FROM {{ ref('stg_loan_disbursements') }}

    UNION ALL

    SELECT payment_date AS event_date
    FROM {{ ref('stg_loan_payments') }}

),

date_range AS (

    SELECT
        MIN(event_date) AS min_date,
        MAX(event_date) AS max_date
    FROM all_dates
    WHERE event_date IS NOT NULL

),

calendar AS (

    SELECT
        EXPLODE(
            SEQUENCE(
                min_date,
                max_date,
                INTERVAL 1 DAY
            )
        ) AS full_date

    FROM date_range
    WHERE min_date IS NOT NULL
      AND max_date IS NOT NULL

)

SELECT
    CAST(
        DATE_FORMAT(full_date, 'yyyyMMdd')
        AS INT
    ) AS date_key,

    full_date,

    YEAR(full_date) AS year,

    QUARTER(full_date) AS quarter,

    MONTH(full_date) AS month,

    DATE_FORMAT(full_date, 'MMMM') AS month_name,

    DAY(full_date) AS day_of_month,

    DAYOFWEEK(full_date) AS day_of_week,

    DATE_FORMAT(full_date, 'EEEE') AS day_name,

    WEEKOFYEAR(full_date) AS week_of_year,

    CASE
        WHEN DAYOFWEEK(full_date) IN (1, 7)
            THEN TRUE
        ELSE FALSE
    END AS is_weekend

FROM calendar