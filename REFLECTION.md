# Individual Intern Reflection — Project DA-02

## What I Owned
- Designed and implemented the end-to-end BigQuery + dbt transformation pipeline (`int_identity_map`, `mart_multi_touch_attribution`, and `dim_customers_rfm`).
- Built the synthetic CRM and ad-spend data generator in Python using Faker and validated revenue conservation across all four attribution models.
- Developed the interactive Customer 360 & Marketing Attribution web application to visualize multi-touch shifts, RFM cohorts, and budget reallocation scenarios.

## Key Technical & Analytical Learnings
- **Identity Stitching Complexity:** Learned how backfilling `crm_user_id` onto historical anonymous GA4 `user_pseudo_id` sessions fundamentally changes upper-funnel attribution accuracy.
- **Attribution Model Trade-Offs:** Observed firsthand how Last-Touch penalizes awareness channels like Paid Social, whereas Time-Decay and Linear attribution reveal true multi-touch assist value.
- **Actionable BI Storytelling:** Translated raw SQL metrics (CPA, ROAS, NTILE RFM scores) into concrete dollar-denominated budget reallocation recommendations for marketing stakeholders.
