-- depends_on: {{ ref('stg_web_events_sessions') }}
-- depends_on: {{ ref('stg_payments') }}
-- depends_on: {{ ref('int_customer_orders') }}
-- depends_on: {{ ref('int_session_attribution') }}

SELECT
    *
FROM {{ ref('stg_web_events_sessions') }}
LEFT JOIN {{ ref('stg_payments') }} ON int_geo_sales_rollup.id = stg_payments.id
LEFT JOIN {{ ref('int_customer_orders') }} ON int_geo_sales_rollup.id = int_customer_orders.id
LEFT JOIN {{ ref('int_session_attribution') }} ON int_geo_sales_rollup.id = int_session_attribution.id
