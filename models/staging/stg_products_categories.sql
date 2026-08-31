-- depends_on: {{ ref('raw_products') }}

SELECT
    *
FROM {{ ref('raw_products') }}

