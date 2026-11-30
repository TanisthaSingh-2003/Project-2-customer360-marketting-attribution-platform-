-- models/marts/dim_customers_rfm.sql
-- Calculates Recency, Frequency, Monetary (RFM) quintiles and Customer Lifetime Value (CLV)

WITH customer_metrics AS (
    SELECT
        c.unified_customer_id,
        c.email,
        DATE_DIFF(CURRENT_DATE(), MAX(DATE(o.order_ts)), DAY) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency_orders,
        SUM(o.order_revenue) AS monetary_clv
    FROM {{ ref('dim_customers') }} c
    LEFT JOIN {{ ref('fct_orders') }} o
        ON c.unified_customer_id = o.unified_customer_id
    GROUP BY 1, 2
),

rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency_orders ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary_clv ASC) AS m_score
    FROM customer_metrics
)

SELECT
    *,
    CONCAT(r_score, '-', f_score, '-', m_score) AS rfm_cell,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN f_score >= 4 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score BETWEEN 2 AND 3 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
        ELSE 'Hibernating'
    END AS rfm_segment
FROM rfm_scores;