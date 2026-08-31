-- depends_on: {{ ref('raw_web_events') }}

SELECT
    *
FROM {{ ref('raw_web_events') }}

