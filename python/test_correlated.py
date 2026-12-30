"""Milestone 5, Step 5 tests: loads that act together."""
import pandas as pd
import pytest
from scipy.spatial import ConvexHull

from correlated import loads_together, outline
from loads import read_loads


@pytest.fixture(scope="module")
def df():
    return read_loads()


@pytest.fixture
def tiny():
    """Five cases at the root: four corners of a diamond and one inside it,
    plus one row at another station that must be left out."""
    return pd.DataFrame({
        "case_id": ["right", "left", "top", "bottom", "inside", "elsewhere"],
        "eta": [0.0, 0.0, 0.0, 0.0, 0.0, 0.5],
        "shear_MN": [3.0, -1.0, 2.0, 1.0, 0.5, 9.0],
        "bending_MNm": [40.0, -20.0, 10.0, 12.0, 11.0, 99.0],
        "torque_MNm": [0.5, -1.0, 2.0, -5.0, 0.0, 99.0],
    })


def test_loads_together_by_eye(tiny):
    table = loads_together(tiny, 0.0)
    # highest bending is 40, and the torque at that moment is 0.5, not 2
    assert table.loc["max bending", "case_id"] == "right"
    assert table.loc["max bending", "torque_MNm"] == 0.5
    assert table.loc["min torque", "case_id"] == "bottom"
    assert table.loc["min torque", "bending_MNm"] == 12.0


def test_outline_by_eye(tiny):
    assert set(outline(tiny, 0.0)["case_id"]) == {"right", "left", "top", "bottom"}


@pytest.mark.parametrize("eta", [0.0, 0.5])
def test_every_point_is_inside_the_outline(df, eta):
    edge = outline(df, eta)[["bending_MNm", "torque_MNm"]].to_numpy()
    here = df.loc[df["eta"] == eta, ["bending_MNm", "torque_MNm"]].to_numpy()
    # each side of the outline is a line; inside means on or below all of them
    sides = ConvexHull(edge).equations
    assert (here @ sides[:, :2].T + sides[:, 2] <= 1e-6).all()
