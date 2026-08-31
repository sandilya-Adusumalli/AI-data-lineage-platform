-- depends_on: {{ ref('stg_products_categories') }}
-- depends_on: {{ ref('stg_products') }}
-- depends_on: {{ ref('stg_customers_geo') }}

SELECT
    *
FROM {{ ref('stg_products_categories') }}
LEFT JOIN {{ ref('stg_products') }} ON int_funnel_dropoff.id = stg_products.id
LEFT JOIN {{ ref('stg_customers_geo') }} ON int_funnel_dropoff.id = stg_customers_geo.id
