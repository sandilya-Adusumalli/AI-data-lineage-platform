-- depends_on: {{ ref('int_customer_lifetime_value') }}
-- depends_on: {{ ref('int_customer_churn_signals') }}
-- depends_on: {{ ref('int_funnel_dropoff') }}
-- depends_on: {{ ref('int_customer_segments_enriched') }}

SELECT
    *
FROM {{ ref('int_customer_lifetime_value') }}
LEFT JOIN {{ ref('int_customer_churn_signals') }} ON finance_reconciliation_mart.id = int_customer_churn_signals.id
LEFT JOIN {{ ref('int_funnel_dropoff') }} ON finance_reconciliation_mart.id = int_funnel_dropoff.id
LEFT JOIN {{ ref('int_customer_segments_enriched') }} ON finance_reconciliation_mart.id = int_customer_segments_enriched.id
