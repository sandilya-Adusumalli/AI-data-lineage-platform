-- depends_on: {{ ref('raw_payments') }}

SELECT
    *
FROM {{ ref('raw_payments') }}

