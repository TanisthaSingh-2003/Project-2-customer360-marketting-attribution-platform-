"""
generate_synthetic_crm_ads.py
Generates synthetic CRM customer profiles and daily paid ad-spend tables
to join with the BigQuery GA4 Obfuscated E-Commerce sample dataset.
"""
import argparse
import random
from datetime import datetime, timedelta
import pandas as pd
from faker import Faker

fake = Faker("en_IN")

def generate_crm_customers(n_customers: int = 24810, seed: int = 42) -> pd.DataFrame:
    Faker.seed(seed)
    random.seed(seed)
    tiers = ["Standard", "Silver", "Gold", "Platinum"]
    records = []
    for i in range(1, n_customers + 1):
        signup_date = datetime(2026, 1, 1) + timedelta(days=random.randint(0, 320))
        records.append({
            "crm_customer_id": f"CRM-{10000 + i}",
            "full_name": fake.name(),
            "email": fake.unique.email(),
            "city": fake.city(),
            "loyalty_tier": random.choices(tiers, weights=[0.50, 0.27, 0.16, 0.07])[0],
            "created_at": signup_date.isoformat()
        })
    return pd.DataFrame(records)

def generate_ad_spend(days: int = 30) -> pd.DataFrame:
    channels = {
        "Paid Search": 112000 / days,
        "Paid Social": 94500 / days,
        "Organic Search": 28000 / days,
        "Email Marketing": 19200 / days,
        "Affiliate": 54500 / days,
        "Direct": 35000 / days,
    }
    rows = []
    start = datetime(2026, 11, 1)
    for d in range(days):
        day_str = (start + timedelta(days=d)).strftime("%Y-%m-%d")
        for ch, daily_budget in channels.items():
            spend = round(daily_budget * random.uniform(0.92, 1.08), 2)
            rows.append({"spend_date": day_str, "channel_grouping": ch, "ad_spend_usd": spend})
    return pd.DataFrame(rows)

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--rows", type=int, default=24810)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    crm_df = generate_crm_customers(args.rows, args.seed)
    spend_df = generate_ad_spend(30)
    crm_df.to_csv("synthetic_crm_customers.csv", index=False)
    spend_df.to_csv("synthetic_ad_spend.csv", index=False)
    print(f"Generated {len(crm_df)} CRM profiles and {len(spend_df)} daily ad-spend rows.")
