-- depends_on: {{ ref('int_discount_effectiveness') }}
-- depends_on: {{ ref('int_customer_support_load') }}
-- depends_on: {{ ref('int_order_fulfillment') }}

SELECT
    *
FROM {{ ref('int_discount_effectiveness') }}
LEFT JOIN {{ ref('int_customer_support_load') }} ON customer_dim.id = int_customer_support_load.id
LEFT JOIN {{ ref('int_order_fulfillment') }} ON customer_dim.id = int_order_fulfillment.id
