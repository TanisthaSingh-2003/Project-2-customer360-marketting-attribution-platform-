# Architecture Diagram & Data Dictionary

## 1. End-to-End Pipeline Architecture
```text
+--------------------------+     +---------------------------+     +--------------------------+
|   RAW LAYER (BigQuery)   |     |   IDENTITY & STAGING      |     |   ANALYTICS MARTS (dbt)  |
|                          |     |                           |     |                          |
| - ga4_obfuscated.events  |---->| - int_identity_map        |---->| - dim_customers_rfm      |
| - synthetic_crm.users    |     |   (94.6% stitch rate)     |     | - fct_orders             |
| - synthetic_ads.spend    |     | - stg_sessions            |     | - mart_attribution       |
+--------------------------+     +---------------------------+     +--------------------------+
                                                                               |
                                                                               v
                                                                   +--------------------------+
                                                                   |  BI & ACTIVATION LAYER   |
                                                                   |  - Interactive Web BI    |
                                                                   |  - Budget Simulator      |
                                                                   +--------------------------+
```

## 2. Data Dictionary (Key Mart Tables)
### `analytics_marts.dim_customers_rfm`
| Column | Type | Description |
| :--- | :--- | :--- |
| `unified_customer_id` | STRING (PK) | Resolved `CRM-XXXXX` ID or `ANON_<pseudo_id>` fallback |
| `rfm_cell` | STRING | Quintile concatenation (`R-F-M`, e.g., `5-5-5`) |
| `rfm_segment` | STRING | Business cohort (`Champions`, `Loyal Customers`, `At Risk`, etc.) |
| `monetary_clv` | FLOAT64 | 12-month realized customer lifetime revenue (USD) |

### `analytics_marts.mart_multi_touch_attribution`
| Column | Type | Description |
| :--- | :--- | :--- |
| `channel_grouping` | STRING (PK) | Normalized channel (`Paid Search`, `Paid Social`, `Email`, etc.) |
| `first_touch_rev` | FLOAT64 | 100% credit assigned to initial 30-day session |
| `last_touch_rev` | FLOAT64 | 100% credit assigned to final session prior to checkout |
| `linear_rev` | FLOAT64 | Equal `1/N` split across all stitched pre-order sessions |
| `time_decay_rev` | FLOAT64 | Exponential `2^(-days/7)` weighted attribution revenue |
