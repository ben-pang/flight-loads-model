# Flight loads model

A flexible wing model, sized to the A350-1000 class from public data, that produces illustrative load data: a 2.5 g pull-up, a 1-cos gust with and without load alleviation, and a load envelope.

**Status:** in progress. Milestones 1 (wing beam) and 1b (Nastran cross-check) are complete.

> This is not a model of the Airbus A350-1000. Span, area, sweep and weights are public figures; stiffness, mass distribution and layout are estimates made for this project. The results are not Airbus data, and not design or certification data. The project is not affiliated with Airbus. See [docs/inputs.md](docs/inputs.md) for the status of every input.

## Milestones

- [x] M1 Wing beam: mass, stiffness, vibration modes (MATLAB)
- [x] M1b Nastran cross-check: SOL 101 and SOL 103 (pyNastran, MYSTRAN)
- [ ] M2 Trimmed 2.5 g pull-up: rigid and flexible
- [ ] M3 1-cos discrete gust (Simulink)
- [ ] M4 Gust load alleviation (Simulink)
- [ ] M5 Load envelope and correlated loads (Python)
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

## Run the Milestone 1 checks

In MATLAB, from the repo folder:

```matlab
addpath matlab/m1
check_m1        % all steps
check_m1(0)     % one step, 0 to 6
run_m1          % frequency table
plot_modes      % mode shape plot
```

## Assumptions and limits

See [docs/assumptions.md](docs/assumptions.md).

## Use of AI

I used Claude (Anthropic) to help plan the project and review my work. It wrote the function templates, the parameter file, including the estimated inputs, and the check script. I wrote the code inside the templates and checked it against hand calculations.

## Related project

[Landing gear drop-test model](https://github.com/ben-pang/landing-gear-drop-test)
