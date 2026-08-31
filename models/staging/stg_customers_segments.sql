-- depends_on: {{ ref('raw_customers') }}

SELECT
    *
FROM {{ ref('raw_customers') }}

