-- depends_on: {{ ref('int_refund_analysis') }}
-- depends_on: {{ ref('int_order_returns_analysis') }}
-- depends_on: {{ ref('int_dispute_resolution') }}

SELECT
    *
FROM {{ ref('int_refund_analysis') }}
LEFT JOIN {{ ref('int_order_returns_analysis') }} ON executive_kpi_mart.id = int_order_returns_analysis.id
LEFT JOIN {{ ref('int_dispute_resolution') }} ON executive_kpi_mart.id = int_dispute_resolution.id
