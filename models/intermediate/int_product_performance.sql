-- depends_on: {{ ref('stg_orders_returns') }}
-- depends_on: {{ ref('stg_payments_refunds') }}
-- depends_on: {{ ref('int_customer_support_load') }}
-- depends_on: {{ ref('int_order_returns_analysis') }}

SELECT
    *
FROM {{ ref('stg_orders_returns') }}
LEFT JOIN {{ ref('stg_payments_refunds') }} ON int_product_performance.id = stg_payments_refunds.id
LEFT JOIN {{ ref('int_customer_support_load') }} ON int_product_performance.id = int_customer_support_load.id
LEFT JOIN {{ ref('int_order_returns_analysis') }} ON int_product_performance.id = int_order_returns_analysis.id
