-- depends_on: {{ ref('int_refund_analysis') }}
-- depends_on: {{ ref('int_payment_fraud_signals') }}
-- depends_on: {{ ref('int_customer_lifetime_value') }}

SELECT
    *
FROM {{ ref('int_refund_analysis') }}
LEFT JOIN {{ ref('int_payment_fraud_signals') }} ON product_dim.id = int_payment_fraud_signals.id
LEFT JOIN {{ ref('int_customer_lifetime_value') }} ON product_dim.id = int_customer_lifetime_value.id
