-- models/marts/mart_multi_touch_attribution.sql
-- Compares First-Touch, Last-Touch, Linear, and 7-Day Time-Decay Attribution in BigQuery

WITH customer_touchpoints AS (
    SELECT
        o.order_id,
        o.unified_customer_id,
        o.order_revenue,
        o.order_ts,
        s.session_id,
        s.channel_grouping,
        s.session_start_ts,
        TIMESTAMP_DIFF(o.order_ts, s.session_start_ts, HOUR) / 24.0 AS days_before_purchase,
        ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY s.session_start_ts ASC) AS touch_asc,
        ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY s.session_start_ts DESC) AS touch_desc,
        COUNT(*) OVER (PARTITION BY o.order_id) AS total_touches
    FROM {{ ref('fct_orders') }} o
    JOIN {{ ref('stg_sessions') }} s
        ON o.unified_customer_id = s.unified_customer_id
        AND s.session_start_ts BETWEEN TIMESTAMP_SUB(o.order_ts, INTERVAL 30 DAY) AND o.order_ts
),

weighted_touches AS (
    SELECT
        *,
        POWER(0.5, days_before_purchase / 7.0) AS raw_decay_weight
    FROM customer_touchpoints
)

SELECT
    channel_grouping,
    SUM(CASE WHEN touch_asc = 1 THEN order_revenue ELSE 0 END) AS first_touch_rev,
    SUM(CASE WHEN touch_desc = 1 THEN order_revenue ELSE 0 END) AS last_touch_rev,
    SUM(order_revenue / total_touches) AS linear_rev,
    SUM(order_revenue * (raw_decay_weight / SUM(raw_decay_weight) OVER (PARTITION BY order_id))) AS time_decay_rev
FROM weighted_touches
GROUP BY 1
ORDER BY time_decay_rev DESC;