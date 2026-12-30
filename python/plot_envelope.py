"""Plot the load envelope along the wing: the highest and lowest total shear,
bending and torque of all cases, and of the gust cases alone.
"""
from pathlib import Path

import matplotlib.pyplot as plt

from loads import LOADS, read_loads

FIGURE = Path(__file__).resolve().parents[1] / "results" / "m5_envelope.png"
LABELS = ["shear [MN]", "bending [MN m]", "torque, nose-up positive [MN m]"]


def limits(df, load):
    """Highest and lowest value of one load at each station."""
    by_station = df.groupby("eta")[load]
    # the values this time, not the row labels
    high = by_station.max()
    low = by_station.min()
    return high, low


if __name__ == "__main__":
    df = read_loads()

    # keep only the gust rows
    gust = df[df["kind"].isin(["gust_up", "gust_down"])]

    fig, axes = plt.subplots(1, 3, figsize=(13, 4.3))
    for ax, load, label in zip(axes, LOADS, LABELS):
        high, low = limits(df, load)
        ax.fill_between(high.index, low, high, color="tab:red", alpha=0.15)
        ax.plot(high.index, high, "-", color="tab:red", label="all cases")
        ax.plot(low.index, low, "-", color="tab:red")

        # the same two limits, for the gust rows
        high, low = limits(gust, load)

        ax.plot(high.index, high, "--", color="tab:orange", label="gusts only")
        ax.plot(low.index, low, "--", color="tab:orange")
        ax.axhline(0, color="black", linewidth=0.8)
        ax.set_xlabel("station (0 = root, 1 = tip)")
        ax.set_ylabel(label)
        ax.grid(alpha=0.3)
    axes[0].legend()
    fig.suptitle("Load envelope: manoeuvres and gusts (illustrative wing, total loads)")
    fig.tight_layout()
    fig.savefig(FIGURE, dpi=150)
    print(f"Saved {FIGURE.name}")
