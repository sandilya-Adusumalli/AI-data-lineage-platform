-- depends_on: {{ ref('stg_orders_returns') }}
-- depends_on: {{ ref('int_customer_orders') }}

SELECT
    *
FROM {{ ref('stg_orders_returns') }}
LEFT JOIN {{ ref('int_customer_orders') }} ON int_order_returns_analysis.id = int_customer_orders.id
