-- depends_on: {{ ref('raw_orders') }}

SELECT
    *
FROM {{ ref('raw_orders') }}

