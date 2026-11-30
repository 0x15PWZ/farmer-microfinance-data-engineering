
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT
    MD5(CAST(customer_id AS STRING)) AS customer_key,

    customer_id,
    customer_name,
    date_of_birth,
    gender,
    phone_number,
    branch_id AS home_branch_id,
    registration_date,
    customer_status

FROM {{ ref('stg_customers') }}