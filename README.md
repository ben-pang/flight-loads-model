# Flight loads model

A flexible wing model, sized to the A350-1000 class from public data, that produces illustrative load data: a 2.5 g pull-up, a 1-cos gust with and without load alleviation, and a load envelope.

**Status:** in progress. Milestones 1 (wing beam), 1b (Nastran cross-check), 2 (2.5 g pull-up), 3 (1-cos gust), 4 (gust load alleviation) and 5 (load envelope) are complete.

> This is not a model of the Airbus A350-1000. Span, area, sweep and weights are public figures; stiffness, mass distribution and layout are estimates made for this project. The results are not Airbus data, and not design or certification data. The project is not affiliated with Airbus. See [docs/inputs.md](docs/inputs.md) for the status of every input.

## Milestones

- [x] M1 Wing beam: mass, stiffness, vibration modes (MATLAB)
- [x] M1b Nastran cross-check: SOL 101 and SOL 103 (pyNastran, MYSTRAN)
- [x] M2 2.5 g pull-up: rigid and flexible (MATLAB)
- [x] M3 1-cos discrete gust (MATLAB, Simulink)
- [x] M4 Gust load alleviation (MATLAB, Simulink)
- [x] M5 Load envelope and correlated loads (Python)
- [ ] M6 Stretch: fatigue spectrum and Miner's rule

## Milestone 1 results

First five frequencies [Hz], root clamped:

| Mode | Bare wing | With engine | With engine and fuel |
| --- | --- | --- | --- |
| 1 | 2.22 | 2.12 | 1.75 |
| 2 | 6.55 | 4.18 | 3.97 |
| 3 | 11.64 | 6.88 | 5.37 |
| 4 | 14.16 | 13.21 | 10.16 |
| 5 | 20.31 | 16.58 | 12.55 |

- Fuel lowers mode 1 more per tonne than the engine, because part of it sits further out, where the wing moves more.
- Modes 2 and 3 of the loaded wing mix bending and twist, because the engine's centre of gravity is ahead of the elastic axis.

![First five mode shapes of the loaded wing](results/m1_mode_shapes.png)

The model is checked against beam formulas, not against test data. The hand calculations are in [docs](docs).

## Milestone 1b results

The same wing, written as a Nastran input file with pyNastran and solved with MYSTRAN (free, Nastran-format; MSC Nastran was not used).

Loaded wing, first five frequencies [Hz]:

| Mode | MATLAB | MYSTRAN | Difference |
| --- | --- | --- | --- |
| 1 | 1.746 | 1.745 | -0.1% |
| 2 | 3.966 | 3.964 | -0.1% |
| 3 | 5.366 | 5.357 | -0.2% |
| 4 | 10.163 | 10.138 | -0.2% |
| 5 | 12.555 | 12.529 | -0.2% |

- The bare wing and the wing with engine only agree within 0.4%.
- Tip deflection under 10 kN is 77.149 mm in both.
- MYSTRAN is slightly lower because its mass is lumped at the nodes.

Both models share the same estimated inputs, so this checks the maths, not the inputs.

## Milestone 2 results

Loads at the wing root in a steady 2.5 g pull-up, at 322 t with full wing tanks and an assumed 170 m/s equivalent airspeed:

| Wing | Shear [MN] | Bending [MN m] | Torque, nose-up + [MN m] | Bending against rigid |
| --- | --- | --- | --- | --- |
| Rigid | 2.68 | 47.2 | 0.64 | |
| Flexible, twist effect only | 2.68 | 48.0 | 0.61 | +1.7% |
| Flexible, swept | 2.68 | 42.7 | 0.81 | -9.5% |

- Bending a swept-back wing upwards lowers the angle of attack towards the tip. The lift moves inboard, so root bending falls.
- Twist alone does the opposite, but the effect is smaller.
- Root shear is the same in all three cases, because the total lift and weight are the same.
- Torque is a small difference between large terms, and depends on the assumed elastic axis and pitching moment. It is less reliable than the bending.

![Shear, bending moment and torque along the wing](results/m2_loads.png)

How it was checked:

- With elliptic lift, the root bending moment matches the Milestone 1 hand calculation within 0.2%.
- A wing made 10,000 times stiffer gives the rigid result.
- Twist-only divergence of a uniform wing matches the textbook formula within 0.1%.
- The flexible root bending matches a separate direct solution within 0.1%. Claude wrote that solution, and it is not in this repo.

The wing carries all the lift. There is no tail load, so lift is balanced but pitching moment is not, and this is not a full CS 25.331 balanced manoeuvre.

## Milestone 3 results

Root bending when the aircraft flies through an upward 1-cos gust (CS 25.341) at 322 t, 170 m/s and sea level, with full wing tanks:

| Case | Root bending [MN m] |
| --- | --- |
| Level flight, 1 g | 16.4 |
| Worst gust adds, H = 60 m | 12.0 |
| Total in the worst gust | 28.4 |
| 2.5 g pull-up, Milestone 2 | 42.7 |

- In this one flight condition, the pull-up gives more root bending than the gust. Milestone 5 covers other speeds, weights and wing stations.
- Of the ten gust lengths tried, 60 m is the worst, although the 107 m gust has a stronger peak wind. Short gusts are over before the lift builds up. Long gusts give the aircraft time to rise with the air.
- The air damps the first bending mode about 15 times more than the assumed 2% structural damping.

![Root bending against time, and peak root bending against gust length](results/m3_gust.png)

How it was checked:

- The rigid aircraft in Simulink matches the exact solution, and with lift lag it is within 3% of Pratt's formula.
- With a very heavy fuselage, the free-root modes return to the Milestone 1 clamped frequency.
- With the wing made 100 times stiffer, the flexible model returns the rigid aircraft's load factor within 0.1%.
- The peak loads match a separate solution without Simulink within 0.1%. Claude wrote that solution, and it is not in this repo.

The aircraft moves up and down but does not pitch, and there is no tail.

## Milestone 4 results

A sensor in the nose measures the gust, and both ailerons move up together to shed lift near the wing tips. Worst extra root load over ten gust lengths:

| Root load | Controller off | Controller on | Change |
| --- | --- | --- | --- |
| Bending [MN m] | 12.0 | 7.6 | -37% |
| Shear [MN] | 0.62 | 0.52 | -16% |
| Torque, either direction [MN m] | 0.99 | 1.19 | +20% |

- The extra root torque grows by 20%. In level flight the root torque is already 1.7 MN m nose-down, so for an upward gust the total is no larger. For a downward gust the total grows by about 7%, to 2.9 MN m nose-down, which is still below the -1 g push-over (5.0 MN m).
- Timing matters more than strength. With no delay, the controller made the 30 m gust 22% worse. With a 0.2 s delay it cut it by 44%.
- The wing's flexibility takes away almost half of the aileron's effect on root bending at 170 m/s.
- With level flight included, root bending is 24.0 MN m with the controller working and 28.4 MN m with it failed.
- The 2.5 g pull-up gives 42.7 MN m, so in this one flight condition the gust does not size the wing root, and the controller would not make the root lighter.

![Root bending with the controller off and on](results/m4_gla.png)

How it was checked:

- The aileron's lift and root bending match a hand calculation within 0.5%.
- The actuator matches a first-order lag, its speed limit and its travel limit within 0.2%.
- With the controller off, the model gives the Milestone 3 result.
- The controlled loads match a separate solution without Simulink within 0.1%. Claude wrote that solution, and it is not in this repo.

The sensor is perfect, and every system value is an estimate. Nothing here describes the A350's real system.

## Milestone 5 results

MATLAB writes 171 load cases to one table, and Python finds the worst ones. The cases are three weights at three speeds (130, 150 and 170 m/s). Each has level flight, a pull-up to 2.5 g or stall, a -1 g push-over, and eight gust lengths up and down. All loads include level flight.

| Weight | Aircraft mass | Fuel in each wing |
| --- | --- | --- |
| A | 322 t | 23.1 t |
| B | 322 t | 10.3 t |
| C | 223 t | 0 |

Critical cases at the wing root, with the loads that act at the same moment:

| Worst | Case | Shear [MN] | Bending [MN m] | Torque, nose-up + [MN m] |
| --- | --- | --- | --- | --- |
| Highest shear and bending | Pull-up, weight B, 150 m/s | 2.99 | **46.8** | 1.37 |
| Lowest shear | Push-over, weight B, 130 m/s | **-1.20** | -19.7 | -3.54 |
| Lowest bending | Push-over, weight B, 170 m/s | -1.20 | **-19.9** | -4.94 |
| Highest torque | Pull-up, weight A, 130 m/s (2.13 g, stall limit) | 2.28 | 38.0 | **1.53** |
| Lowest torque | Push-over, weight A, 170 m/s | -1.07 | -18.7 | **-5.00** |

- Weight B gives the highest root bending. It needs as much lift as weight A, but has less fuel in the wings to hold them down. It is a deliberately severe loading, because it puts as much fuel as possible in the centre tank.
- In these cases, a manoeuvre sets the highest and lowest shear, bending and torque at all ten stations. The highest gust bending is 61% to 63% of the highest pull-up bending all along the wing.
- Gusts still matter. At the root and at mid-span, some gusts are corners of the bending-torque outline: they combine bending and torque in a way that no manoeuvre here does.
- Just inboard of the engine (30% of the wing), the gust torque is within about 3% of the manoeuvre torque.

![Highest and lowest shear, bending and torque along the wing](results/m5_envelope.png)

![Bending and torque acting together at the root and at mid-span](results/m5_bending_torque.png)

How it was checked:

- The load factors match a hand calculation.
- At 322 t with full wing tanks and 170 m/s, the table gives the Milestone 2 pull-up and Milestone 3 gust loads within 0.1%.
- 13 pytest tests cover the table, the envelope and the outline. They include small examples checked by eye, and data broken on purpose to show that the checks notice.

These are loads, not stresses, so the results do not show which case sizes a given part. Only the cases listed here were run.

## Run the checks

In MATLAB, from the repo folder:

```matlab
addpath matlab/m1
check_m1        % all steps
check_m1(0)     % one step, 0 to 6
run_m1          % frequency table
plot_modes      % mode shape plot

addpath matlab/m2
check_m2        % all steps
check_m2(5)     % one step, 1 to 5
run_m2          % root loads table and plot

addpath matlab/m3 simulink
check_m3        % all steps, needs Simulink
check_m3(3)     % one step, 1 to 5
run_m3          % ten gust lengths, table and plot

addpath matlab/m4
check_m4        % all steps, needs Simulink
check_m4(4)     % one step, 1 to 4
timing_study    % delay and strength of the controller
run_m4          % controller off and on, table and plot

addpath matlab/m5
check_m5        % all steps
export_loads    % writes results/raw/loads.csv, 25 MB, not in this repo
```

Then in Python, from the repo folder:

```
pip install "numpy<2" "pandas<3" scipy matplotlib pytest
python python/loads.py
python python/envelope.py
python python/correlated.py
python python/plot_envelope.py
pytest python
```

## Assumptions and limits

See [docs/assumptions.md](docs/assumptions.md).

## Use of AI

I used Claude (Anthropic) to help plan the project and review my work. It wrote the function templates, the parameter files, including the estimated inputs, the check scripts, and these helper files: `node_loads.m`, `heave_exact.m`, `lift_lag.m`, `motion_lag.m`, `gust_push.m`, `run_heave.m`, `run_flex.m`, `gla_inputs.m`, `run_actuator.m`, `run_gla.m`, `flight_conditions.m`, `set_condition.m` and `fast_gust.m`. In Milestone 5 it also wrote the tests and the plotting code. I wrote the code inside the templates, built the Simulink models, and checked them against hand calculations.

## Related project

[Landing gear drop-test model](https://github.com/ben-pang/landing-gear-drop-test)
