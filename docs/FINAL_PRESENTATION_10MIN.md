# 10-Minute Final Presentation Outline (DA-02)

1. **Slide 1 — Problem Statement (1.5 min):** Siloed GA4 web sessions, CRM orders, and ad-spend tables obscured cross-device journeys, causing Last-Touch reporting to undervalue Paid Social and over-credit last-minute Affiliate coupons.
2. **Slide 2 — Solution Architecture & Identity Graph (2.0 min):** BigQuery + dbt pipeline stitching anonymous `user_pseudo_id` cookies to CRM IDs at a 94.6% resolution rate.
3. **Slide 3 — Technical Challenges Solved (1.5 min):** Handling pre-login anonymous session backfills via window functions and normalizing exponential Time-Decay weights (`half_life = 7d`) in SQL.
4. **Slide 4 — Multi-Touch Attribution & RFM Results (3.0 min):** Live walkthrough of the interactive dashboard comparing First-Touch, Last-Touch, Linear, and Time-Decay ROAS alongside the 5 RFM cohorts (Champions = 17% of users, $542.80 CLV).
5. **Slide 5 — Budget Recommendations & Next Steps (2.0 min):** Reallocate $13.6k/mo from Affiliate to Paid Social & Email (+$48.6k est. lift); roadmap for Markov-chain algorithmic attribution and automated reverse-ETL syncs.
