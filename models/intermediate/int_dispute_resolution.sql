-- depends_on: {{ ref('stg_orders_returns') }}
-- depends_on: {{ ref('stg_orders_discounts') }}

SELECT
    *
FROM {{ ref('stg_orders_returns') }}
LEFT JOIN {{ ref('stg_orders_discounts') }} ON int_dispute_resolution.id = stg_orders_discounts.id
