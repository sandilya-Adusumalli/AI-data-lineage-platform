-- depends_on: {{ ref('stg_orders_discounts') }}
-- depends_on: {{ ref('stg_customers') }}

SELECT
    *
FROM {{ ref('stg_orders_discounts') }}
LEFT JOIN {{ ref('stg_customers') }} ON int_customer_segments_enriched.id = stg_customers.id
