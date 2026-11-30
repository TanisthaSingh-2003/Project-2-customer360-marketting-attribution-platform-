# Customer 360 & Marketing Attribution Platform (DA-02)

Combines website (GA4), mobile app (Segment), synthetic CRM, and paid ad-spend data into a unified Customer 360 identity graph and multi-touch marketing attribution engine.

## Project Structure
```text
customer360-attribution-da02/
├── README.md                                  # Setup instructions & project overview
├── index.html                                 # Interactive Working Demo (Executive BI & Simulator)
├── dbt_project.yml                            # dbt Core configuration for BigQuery
├── models/
│   ├── intermediate/
│   │   └── int_identity_map.sql               # Deterministic GA4 user_pseudo_id -> CRM stitching
│   └── marts/
│       ├── mart_multi_touch_attribution.sql   # First, Last, Linear & 7d Time-Decay SQL models
│       └── dim_customers_rfm.sql              # Quintile NTILE(5) RFM & 12-month CLV scoring
├── scripts/
│   ├── generate_synthetic_crm_ads.py          # Faker generator for CRM & Ad Spend tables
│   └── attribution_engine.py                  # Python validation & marginal ROAS simulator
├── docs/
│   ├── ARCHITECTURE_AND_DATA_DOCS.md          # End-to-end ERD, lineage & schema definitions
│   ├── TEST_RESULTS_AND_METRICS.md            # dbt schema tests & attribution accuracy benchmarks
│   └── FINAL_PRESENTATION_10MIN.md            # 10-minute slide-by-slide presentation script
└── REFLECTION.md                              # Individual intern reflection & ownership summary
```

## Quickstart & Setup Instructions
1. **Working Demo (Zero-Setup):** Open `index.html` directly in any modern browser or deploy to GitHub Pages / Vercel.
2. **Synthetic Data Generation:**
   ```bash
   pip install faker pandas numpy google-cloud-bigquery dbt-bigquery
   python scripts/generate_synthetic_crm_ads.py --rows 25000 --seed 42
   ```
3. **Run dbt Models & Quality Tests:**
   ```bash
   dbt deps && dbt run --target prod
   dbt test --target prod
   ```
