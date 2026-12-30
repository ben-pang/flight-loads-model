"""Correlated loads: the shear, bending and torque that act together, at the
same station, in the same case, at the same moment. All loads are totals.
"""
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from scipy.spatial import ConvexHull

from loads import LOADS, read_loads

FIGURE = Path(__file__).resolve().parents[1] / "results" / "m5_bending_torque.png"
STYLE = {
    "level": ("1 g level flight", "black"),
    "pull_up": ("pull-up", "tab:red"),
    "push_over": ("-1 g push-over", "tab:blue"),
    "gust_up": ("upward gust", "tab:orange"),
    "gust_down": ("downward gust", "tab:green"),
}


def loads_together(df, eta):
    """For the highest and lowest of each load at one station: the case, and
    all three loads at that moment."""
    # keep only the rows at this station
    here = df[df["eta"] == eta]

    rows = []
    for load in LOADS:
        for side in ["max", "min"]:
            # the row label of the highest (or lowest) value of load
            label = here[load].idxmax() if side == "max" else here[load].idxmin()

            row = here.loc[label, ["case_id"] + LOADS].copy()
            row["picked for"] = f"{side} {load.split('_')[0]}"
            rows.append(row)
    return pd.DataFrame(rows).set_index("picked for")


def outline(df, eta):
    """The rows at one station that are corners of the bending-torque outline.
    Every other combination lies inside the outline."""
    here = df[df["eta"] == eta]

    # the two columns of the diagram: bending first, then torque
    points = here[["bending_MNm", "torque_MNm"]]

    hull = ConvexHull(points.to_numpy())
    return here.iloc[hull.vertices]


def plot_station(ax, df, eta):
    """All combinations at one station, with the outline around them."""
    here = df[df["eta"] == eta]
    for kind, (label, colour) in STYLE.items():
        one = here[here["kind"] == kind]
        big = kind in ("level", "pull_up", "push_over")
        ax.plot(one["bending_MNm"], one["torque_MNm"], "o", color=colour,
                markersize=6 if big else 1, zorder=3 if big else 2, label=label)
    edge = outline(df, eta)
    edge = pd.concat([edge, edge.iloc[[0]]])          # back to the first corner
    ax.plot(edge["bending_MNm"], edge["torque_MNm"], "-", color="grey",
            zorder=1, label="outline")
    ax.set_title("Wing root" if eta == 0 else f"{eta:.0%} of the way to the tip")
    ax.set_xlabel("bending [MN m]")
    ax.set_ylabel("torque, nose-up positive [MN m]")
    ax.grid(alpha=0.3)


if __name__ == "__main__":
    df = read_loads()
    for eta in [0.0, 0.5]:
        print(f"\nStation {eta}: loads that act together")
        print(loads_together(df, eta).round(3).to_string())
        print(f"Corners of the outline: {sorted(outline(df, eta)['case_id'].unique())}")

    fig, axes = plt.subplots(1, 2, figsize=(11, 4.8))
    for ax, eta in zip(axes, [0.0, 0.5]):
        plot_station(ax, df, eta)
    axes[0].legend(fontsize=8, markerscale=1)
    fig.suptitle("Bending and torque acting together (illustrative wing, total loads)")
    fig.tight_layout()
    fig.savefig(FIGURE, dpi=150)
    print(f"\nSaved {FIGURE.name}")
