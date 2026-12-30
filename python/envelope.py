"""The load envelope: the highest and lowest load at each station, and the
case that causes it. All loads are totals.
"""
import pandas as pd

from loads import LOADS, read_loads


def envelope(df):
    """One row per load, side (max or min) and station."""
    parts = []
    for load in LOADS:
        by_station = df.groupby("eta")[load]

        # the row label (index) of the highest load at each station,
        # and of the lowest
        high = by_station.idxmax()
        low = by_station.idxmin()

        for side, labels in [("max", high), ("min", low)]:
            part = df.loc[labels, ["eta", "case_id", "kind", "time_s"]].copy()
            part["value"] = df.loc[labels, load]
            part["load"] = load
            part["side"] = side
            parts.append(part)
    return pd.concat(parts, ignore_index=True)


def critical_cases(env):
    """How many times each case appears in the envelope, most often first."""
    # count the rows of env for each case_id
    return env["case_id"].value_counts()


def gust_ratio(df, load="bending_MNm"):
    """Highest gust load / highest load of any case, at each station.
    1 means that a gust sets the envelope there."""
    # keep only the gust rows
    gust = df[df["kind"].isin(["gust_up", "gust_down"])]

    # highest load at each station: gust rows / all rows
    return gust.groupby("eta")[load].max() / df.groupby("eta")[load].max()


if __name__ == "__main__":
    df = read_loads()
    env = envelope(df)
    for load in LOADS:
        print(f"\n{load}")
        one = env[env["load"] == load]
        print(one[["side", "eta", "value", "case_id", "time_s"]].to_string(index=False))
    print("\nCritical cases")
    print(critical_cases(env))
    print("\nHighest gust bending / highest bending")
    print(gust_ratio(df).round(2))
