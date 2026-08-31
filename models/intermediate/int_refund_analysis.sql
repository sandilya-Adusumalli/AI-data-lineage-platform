-- depends_on: {{ ref('stg_web_events_funnels') }}
-- depends_on: {{ ref('stg_orders_returns') }}
-- depends_on: {{ ref('stg_orders_discounts') }}

SELECT
    *
FROM {{ ref('stg_web_events_funnels') }}
LEFT JOIN {{ ref('stg_orders_returns') }} ON int_refund_analysis.id = stg_orders_returns.id
LEFT JOIN {{ ref('stg_orders_discounts') }} ON int_refund_analysis.id = stg_orders_discounts.id
