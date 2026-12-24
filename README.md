# Flight loads model

A flexible wing model, sized to the A350-1000 class from public data, that produces illustrative load data: a 2.5 g pull-up, a 1-cos gust with and without load alleviation, and a load envelope.

**Status:** in progress. Milestone 1 (wing beam) has started; there are no results yet.

> This is not a model of the Airbus A350-1000. Span, area, sweep and weights are public figures; stiffness, mass distribution and layout are estimates made for this project. The results are not Airbus data, and not design or certification data. The project is not affiliated with Airbus. See [docs/inputs.md](docs/inputs.md) for the status of every input.

## Milestones

- [ ] M1 Wing beam: mass, stiffness, vibration modes (MATLAB)
- [ ] M1b Nastran cross-check: SOL 101 and SOL 103 (pyNastran, MYSTRAN)
- [ ] M2 Trimmed 2.5 g pull-up: rigid and flexible
- [ ] M3 1-cos discrete gust (Simulink)
- [ ] M4 Gust load alleviation (Simulink)
- [ ] M5 Load envelope and correlated loads (Python)
- [ ] M6 Stretch: fatigue spectrum and Miner's rule

## Run the Milestone 1 checks

In MATLAB, from the repo folder:

```matlab
addpath matlab/m1
check_m1        % all steps
check_m1(0)     % one step, 0 to 6
```

## Assumptions and limits

See [docs/assumptions.md](docs/assumptions.md).

## Use of AI

I used Claude (Anthropic) to help plan the project and review my work. It wrote the function templates, the parameter file, including the estimated inputs, and the check script. I wrote the code inside the templates and checked it against hand calculations.

## Related project

[Landing gear drop-test model](https://github.com/ben-pang/landing-gear-drop-test)
