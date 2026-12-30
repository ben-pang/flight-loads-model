"""Milestone 5 tests. Run from the repo folder with: pytest python -v"""
import pandas as pd
import pytest

from loads import KEY, LOADS, check_loads, read_loads


@pytest.fixture(scope="module")
def df():
    return read_loads()


# Step 3: the table is complete and holds the known results
def test_every_case_is_there(df):
    # 9 flight conditions x (3 steady cases + 8 gust lengths up and down)
    assert df["case_id"].nunique() == 9 * (3 + 16)
    # steady: 10 stations; gust: 10 stations x 201 times
    assert len(df) == 9 * (3 * 10 + 16 * 10 * 201)


def test_no_problems_in_the_table(df):
    assert check_loads(df) == {
        "missing loads": 0,
        "duplicate rows": 0,
        "incomplete stations": 0,
        "wrong sign": 0,
    }


def test_checks_find_broken_data(df):
    """A check that never fails is no use, so break the data on purpose."""
    small = df[df["case_id"].isin(["A170_level", "A170_pull_up"])].reset_index(drop=True)
    bad = small.copy()
    bad.loc[3, "torque_MNm"] = None
    assert check_loads(bad)["missing loads"] == 1
    bad = pd.concat([small, small.iloc[[5]]])
    assert check_loads(bad)["duplicate rows"] == 1
    assert check_loads(small.drop(index=4))["incomplete stations"] == 1
    bad = small.copy()
    bad["shear_MN"] = -bad["shear_MN"]
    assert check_loads(bad)["wrong sign"] == 1


def test_known_results(df):
    root = df[df["eta"] == 0].groupby("case_id")["bending_MNm"].max()
    assert root["A170_pull_up"] == pytest.approx(42.67, rel=1e-3)     # M2
    assert root["A170_gust_up_060"] == pytest.approx(28.35, rel=2e-3)  # M3
