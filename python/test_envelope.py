"""Milestone 5, Step 4 tests: the load envelope."""
import pandas as pd
import pytest

from envelope import critical_cases, envelope, gust_ratio
from loads import LOADS, read_loads


@pytest.fixture(scope="module")
def df():
    return read_loads()


@pytest.fixture
def tiny():
    """Three cases at two stations, small enough to check by eye."""
    return pd.DataFrame({
        "case_id": ["a", "a", "b", "b", "c", "c"],
        "kind": ["pull_up", "pull_up", "gust_up", "gust_up", "push_over", "push_over"],
        "time_s": [0.0] * 6,
        "eta": [0.0, 0.5] * 3,
        "shear_MN": [3.0, 1.0, 2.0, 1.5, -1.0, -0.5],
        "bending_MNm": [40.0, 10.0, 30.0, 12.0, -20.0, -5.0],
        "torque_MNm": [0.8, 0.2, -1.0, 0.1, -5.0, -2.0],
    })


def pick(env, load, side):
    one = env[(env["load"] == load) & (env["side"] == side)]
    return one.set_index("eta")


def test_envelope_by_eye(tiny):
    top = pick(envelope(tiny), "bending_MNm", "max")
    assert list(top["value"]) == [40.0, 12.0]
    assert list(top["case_id"]) == ["a", "b"]
    bottom = pick(envelope(tiny), "torque_MNm", "min")
    assert list(bottom["value"]) == [-5.0, -2.0]
    assert list(bottom["case_id"]) == ["c", "c"]


def test_critical_cases_by_eye(tiny):
    # 3 loads x max and min x 2 stations = 12 envelope rows in total
    count = critical_cases(envelope(tiny))
    assert count.to_dict() == {"c": 6, "a": 4, "b": 2}
    assert count.index[0] == "c"


def test_gust_ratio_by_eye(tiny):
    assert list(gust_ratio(tiny)) == pytest.approx([30 / 40, 12 / 12])


def test_size(df):
    # 3 loads x max and min x 10 stations
    assert len(envelope(df)) == 3 * 2 * 10


def test_nothing_is_outside_the_envelope(df):
    env = envelope(df)
    for load in LOADS:
        high = df["eta"].map(pick(env, load, "max")["value"])
        low = df["eta"].map(pick(env, load, "min")["value"])
        assert (df[load] <= high).all()
        assert (df[load] >= low).all()
