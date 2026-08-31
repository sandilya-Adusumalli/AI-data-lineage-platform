-- depends_on: {{ ref('int_funnel_dropoff') }}
-- depends_on: {{ ref('int_customer_churn_signals') }}
-- depends_on: {{ ref('int_dispute_resolution') }}

SELECT
    *
FROM {{ ref('int_funnel_dropoff') }}
LEFT JOIN {{ ref('int_customer_churn_signals') }} ON revenue_fact.id = int_customer_churn_signals.id
LEFT JOIN {{ ref('int_dispute_resolution') }} ON revenue_fact.id = int_dispute_resolution.id
