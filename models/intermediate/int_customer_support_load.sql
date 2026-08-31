-- depends_on: {{ ref('stg_customers') }}

SELECT
    *
FROM {{ ref('stg_customers') }}

