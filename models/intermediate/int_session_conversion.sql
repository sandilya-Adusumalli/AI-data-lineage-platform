-- depends_on: {{ ref('stg_payments') }}

SELECT
    *
FROM {{ ref('stg_payments') }}

