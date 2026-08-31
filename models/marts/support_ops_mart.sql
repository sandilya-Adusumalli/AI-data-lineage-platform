-- depends_on: {{ ref('int_order_returns_analysis') }}
-- depends_on: {{ ref('int_customer_support_load') }}

SELECT
    *
FROM {{ ref('int_order_returns_analysis') }}
LEFT JOIN {{ ref('int_customer_support_load') }} ON support_ops_mart.id = int_customer_support_load.id
