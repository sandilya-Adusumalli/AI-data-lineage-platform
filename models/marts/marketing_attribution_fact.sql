-- depends_on: {{ ref('int_dispute_resolution') }}
-- depends_on: {{ ref('int_customer_lifetime_value') }}
-- depends_on: {{ ref('int_payment_reconciliation') }}
-- depends_on: {{ ref('int_discount_effectiveness') }}

SELECT
    *
FROM {{ ref('int_dispute_resolution') }}
LEFT JOIN {{ ref('int_customer_lifetime_value') }} ON marketing_attribution_fact.id = int_customer_lifetime_value.id
LEFT JOIN {{ ref('int_payment_reconciliation') }} ON marketing_attribution_fact.id = int_payment_reconciliation.id
LEFT JOIN {{ ref('int_discount_effectiveness') }} ON marketing_attribution_fact.id = int_discount_effectiveness.id
