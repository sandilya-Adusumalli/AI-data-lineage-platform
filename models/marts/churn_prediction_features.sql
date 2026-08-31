-- depends_on: {{ ref('int_customer_support_load') }}
-- depends_on: {{ ref('int_session_attribution') }}
-- depends_on: {{ ref('int_product_performance') }}

SELECT
    *
FROM {{ ref('int_customer_support_load') }}
LEFT JOIN {{ ref('int_session_attribution') }} ON churn_prediction_features.id = int_session_attribution.id
LEFT JOIN {{ ref('int_product_performance') }} ON churn_prediction_features.id = int_product_performance.id
