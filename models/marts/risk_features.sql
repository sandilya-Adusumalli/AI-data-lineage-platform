-- depends_on: {{ ref('int_customer_orders') }}
-- depends_on: {{ ref('int_order_line_items') }}
-- depends_on: {{ ref('int_order_fulfillment') }}

SELECT
    *
FROM {{ ref('int_customer_orders') }}
LEFT JOIN {{ ref('int_order_line_items') }} ON risk_features.id = int_order_line_items.id
LEFT JOIN {{ ref('int_order_fulfillment') }} ON risk_features.id = int_order_fulfillment.id
