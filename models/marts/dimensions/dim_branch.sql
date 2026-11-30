
{{ config(
    materialized='table',
    schema='gold'
) }}

SELECT
    MD5(CAST(branch_id AS STRING)) AS branch_key,

    branch_id,
    branch_name,
    city,
    region

FROM {{ ref('stg_branches') }}