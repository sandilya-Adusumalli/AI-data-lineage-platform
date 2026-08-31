-- depends_on: {{ ref('stg_customers_segments') }}
-- depends_on: {{ ref('stg_web_events_sessions') }}

SELECT
    *
FROM {{ ref('stg_customers_segments') }}
LEFT JOIN {{ ref('stg_web_events_sessions') }} ON int_order_line_items.id = stg_web_events_sessions.id
