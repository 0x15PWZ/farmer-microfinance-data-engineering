
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT
    MD5(CAST(product_id AS STRING)) AS product_key,

    product_id,
    product_name,
    product_category,
    annual_interest_rate,
    default_term_months

FROM {{ ref('stg_loan_products') }}