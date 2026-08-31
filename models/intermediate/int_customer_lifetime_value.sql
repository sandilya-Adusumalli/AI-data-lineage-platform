-- depends_on: {{ ref('stg_products') }}
-- depends_on: {{ ref('stg_customers_geo') }}
-- depends_on: {{ ref('stg_web_events_sessions') }}

SELECT
    *
FROM {{ ref('stg_products') }}
LEFT JOIN {{ ref('stg_customers_geo') }} ON int_customer_lifetime_value.id = stg_customers_geo.id
LEFT JOIN {{ ref('stg_web_events_sessions') }} ON int_customer_lifetime_value.id = stg_web_events_sessions.id
