-- depends_on: {{ ref('stg_customers_segments') }}
-- depends_on: {{ ref('int_customer_churn_signals') }}
-- depends_on: {{ ref('int_order_fulfillment') }}

SELECT
    *
FROM {{ ref('stg_customers_segments') }}
LEFT JOIN {{ ref('int_customer_churn_signals') }} ON int_session_attribution.id = int_customer_churn_signals.id
LEFT JOIN {{ ref('int_order_fulfillment') }} ON int_session_attribution.id = int_order_fulfillment.id
