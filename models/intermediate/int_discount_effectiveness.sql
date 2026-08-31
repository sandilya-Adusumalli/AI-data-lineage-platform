-- depends_on: {{ ref('stg_products_categories') }}
-- depends_on: {{ ref('int_order_line_items') }}
-- depends_on: {{ ref('int_customer_segments_enriched') }}

SELECT
    *
FROM {{ ref('stg_products_categories') }}
LEFT JOIN {{ ref('int_order_line_items') }} ON int_discount_effectiveness.id = int_order_line_items.id
LEFT JOIN {{ ref('int_customer_segments_enriched') }} ON int_discount_effectiveness.id = int_customer_segments_enriched.id
