-- depends_on: {{ ref('stg_products_categories') }}
-- depends_on: {{ ref('stg_payments_refunds') }}
-- depends_on: {{ ref('stg_payments_disputes') }}

SELECT
    *
FROM {{ ref('stg_products_categories') }}
LEFT JOIN {{ ref('stg_payments_refunds') }} ON int_payment_fraud_signals.id = stg_payments_refunds.id
LEFT JOIN {{ ref('stg_payments_disputes') }} ON int_payment_fraud_signals.id = stg_payments_disputes.id
