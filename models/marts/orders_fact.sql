-- depends_on: {{ ref('int_customer_support_load') }}
-- depends_on: {{ ref('int_customer_lifetime_value') }}

SELECT
    *
FROM {{ ref('int_customer_support_load') }}
LEFT JOIN {{ ref('int_customer_lifetime_value') }} ON orders_fact.id = int_customer_lifetime_value.id
