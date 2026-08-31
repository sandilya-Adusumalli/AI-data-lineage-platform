-- depends_on: {{ ref('stg_web_events') }}
-- depends_on: {{ ref('stg_payments_refunds') }}

SELECT
    *
FROM {{ ref('stg_web_events') }}
LEFT JOIN {{ ref('stg_payments_refunds') }} ON int_product_inventory.id = stg_payments_refunds.id
