-- models/intermediate/int_identity_map.sql
-- Deterministic Identity Resolution linking anonymous GA4 user_pseudo_id to CRM customer_id

WITH raw_events AS (
    SELECT
        user_pseudo_id,
        (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'crm_user_id') AS crm_user_id,
        TIMESTAMP_MICROS(event_timestamp) AS event_ts
    FROM {{ source('ga4_obfuscated', 'events_*') }}
),

verified_links AS (
    SELECT
        user_pseudo_id,
        crm_user_id,
        MIN(event_ts) AS first_linked_at,
        COUNT(*) AS stitched_event_count
    FROM raw_events
    WHERE crm_user_id IS NOT NULL
    GROUP BY 1, 2
)

SELECT
    e.user_pseudo_id,
    COALESCE(v.crm_user_id, CONCAT('ANON_', e.user_pseudo_id)) AS unified_customer_id,
    CASE WHEN v.crm_user_id IS NOT NULL THEN TRUE ELSE FALSE END AS is_resolved_profile,
    v.first_linked_at
FROM (SELECT DISTINCT user_pseudo_id FROM raw_events) e
LEFT JOIN verified_links v
    ON e.user_pseudo_id = v.user_pseudo_id;