-- depends_on: {{ ref('stg_orders_discounts') }}
-- depends_on: {{ ref('int_funnel_dropoff') }}
-- depends_on: {{ ref('int_order_fulfillment') }}

SELECT
    *
FROM {{ ref('stg_orders_discounts') }}
LEFT JOIN {{ ref('int_funnel_dropoff') }} ON int_payment_reconciliation.id = int_funnel_dropoff.id
LEFT JOIN {{ ref('int_order_fulfillment') }} ON int_payment_reconciliation.id = int_order_fulfillment.id
