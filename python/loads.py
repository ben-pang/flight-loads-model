"""Read the loads table made by matlab/m5/export_loads.m, check it, and find
the load envelope. All loads are totals: level flight plus manoeuvre or gust.
"""
from pathlib import Path

import pandas as pd

CSV = Path(__file__).resolve().parents[1] / "results" / "raw" / "loads.csv"
LOADS = ["shear_MN", "bending_MNm", "torque_MNm"]
KEY = ["case_id", "time_s", "eta"]        # one row per case, time and station


def read_loads(path=CSV):
    """The loads table. eta is the station: 0 at the root, 1 at the tip."""
    return pd.read_csv(path)


def check_loads(df):
    """Data quality checks. Returns the number of problems of each kind."""
    problems = {}

    # rows with a missing value in any of the three LOADS columns.
    # n and gust_length_m are allowed to be empty.
    problems["missing loads"] = df[LOADS].isna().any(axis=1).sum()

    # rows that repeat the same case, time and station (KEY)
    problems["duplicate rows"] = df.duplicated(subset=KEY).sum()

    # case and time pairs that do not have exactly 10 stations
    rows = df.groupby(["case_id", "time_s"]).size()
    problems["incomplete stations"] = (rows != 10).sum()

    # rows at the root (eta == 0) in level flight where shear is not
    # positive. The wing holds the aircraft up, so there should be none.
    root = df[(df["kind"] == 'level') & (df["eta"] == 0)]
    problems["wrong sign"] = (root["shear_MN"] <= 0).sum()

    return problems


if __name__ == "__main__":
    df = read_loads()
    print(df.head())
    print(f"\n{len(df):,} rows, {df['case_id'].nunique()} cases")
    print(df.groupby("kind")["case_id"].nunique())
    for name, count in check_loads(df).items():
        print(f"{name}: {count}")
