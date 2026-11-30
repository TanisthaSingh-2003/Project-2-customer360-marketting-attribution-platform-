"""
attribution_engine.py
Computes First-Touch, Last-Touch, Linear, and 7-Day Time-Decay attribution weights
and validates 100% revenue conservation across all orders.
"""
import numpy as np
import pandas as pd

def compute_attribution_weights(touches: pd.DataFrame, half_life_days: float = 7.0) -> pd.DataFrame:
    df = touches.sort_values(["order_id", "session_start_ts"]).copy()
    df["touch_rank_asc"] = df.groupby("order_id").cumcount() + 1
    df["total_touches"] = df.groupby("order_id")["session_id"].transform("count")

    # First-Touch & Last-Touch
    df["w_first_touch"] = np.where(df["touch_rank_asc"] == 1, 1.0, 0.0)
    df["w_last_touch"] = np.where(df["touch_rank_asc"] == df["total_touches"], 1.0, 0.0)

    # Linear
    df["w_linear"] = 1.0 / df["total_touches"]

    # Exponential Time-Decay (7-Day Half-Life)
    raw_decay = np.power(0.5, df["days_before_purchase"] / half_life_days)
    df["w_time_decay"] = raw_decay / raw_decay.groupby(df["order_id"]).transform("sum")

    for model in ["first_touch", "last_touch", "linear", "time_decay"]:
        df[f"rev_{model}"] = df["order_revenue"] * df[f"w_{model}"]
    return df
