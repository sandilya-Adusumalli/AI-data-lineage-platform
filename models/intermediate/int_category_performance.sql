-- depends_on: {{ ref('stg_payments_disputes') }}

SELECT
    *
FROM {{ ref('stg_payments_disputes') }}

