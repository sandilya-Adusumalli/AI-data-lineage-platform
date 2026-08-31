-- depends_on: {{ ref('stg_products') }}
-- depends_on: {{ ref('stg_payments_disputes') }}
-- depends_on: {{ ref('stg_payments_refunds') }}

SELECT
    *
FROM {{ ref('stg_products') }}
LEFT JOIN {{ ref('stg_payments_disputes') }} ON int_customer_churn_signals.id = stg_payments_disputes.id
LEFT JOIN {{ ref('stg_payments_refunds') }} ON int_customer_churn_signals.id = stg_payments_refunds.id
