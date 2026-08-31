-- depends_on: {{ ref('stg_web_events_sessions') }}

SELECT
    *
FROM {{ ref('stg_web_events_sessions') }}

