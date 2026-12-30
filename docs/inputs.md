# Inputs: public or estimated

This is an A350-1000-class wing, not a model of the A350-1000. Its size and weights are public. The stiffness, mass distribution and layout are estimates made for this project. No confidential data is used.

## Public

| Input | Value | Source |
| --- | --- | --- |
| Span | 64.75 m | [Airbus A350 Facts and Figures, April 2025](https://www.airbus.com/sites/default/files/2025-04/Airbus-A350-Family-Facts-and-Figures-April-2025.pdf) |
| Maximum take-off mass | 322 t | [EASA data sheet A.151, issue 33](https://www.easa.europa.eu/sites/default/files/dfu/TCDS_EASA__A_151_Airbus350_Iss33.pdf) |
| Maximum zero fuel mass | 223 t | EASA data sheet A.151, issue 33 |
| Maximum landing mass | 236 t | EASA data sheet A.151, issue 33 |
| Maximum operating altitude | 41,450 ft | EASA data sheet A.151, issue 33 |
| Usable fuel, each wing tank | 23,108 kg | EASA data sheet A.151, issue 33 |
| Trent XWB-97 dry mass, without fluids, nacelle or aircraft interface parts | 7,549 kg | [EASA data sheet E.111](https://www.easa.europa.eu/en/downloads/7635/en) |
| Wing area | 464.3 m² | [Wikiwand, secondary source](https://wikiwand.com/simple/Airbus_A350_XWB) |
| Sweep | 31.9° | Secondary sources, which give it as quarter-chord sweep. [FlightGlobal](https://www.flightglobal.com/as-airbus-a350-takes-shape-can-it-avoid-the-a380s-troubles/81285.article) gives 35° at the leading edge |

## Estimated

| Input | Value | Basis |
| --- | --- | --- |
| Planform | Straight taper, ratio 0.2 | Same span and area as the public figures; the real wing has a more complex shape |
| Sweep of the elastic axis | 31.9° | Taken equal to the quarter-chord sweep |
| Box depth / chord | 0.12 | Assumed constant along the span |
| Strain at limit load | 3,000 microstrain | Round assumption for a carbon-fibre wing box |
| Root bending stiffness | 1.2 × 10¹⁰ N m² | `size_box.m`, 2.5 g pull-up, rounded |
| Root torsional stiffness | 6.0 × 10⁹ N m² | Half the bending stiffness |
| Structural mass | 17.7 t per side | About 11% of maximum take-off mass for both wings |
| Wing tank extent | Root to 70% of span | Not given in the data sheet |
| Engine, nacelle and pylon | 11,000 kg | Dry engine plus an allowance |
| Engine position | 32.5% of half-span, 4.5 m forward | Assumed |
| Centre of gravity offset, radius of gyration | 5% and 25% of chord | Assumed |
| Equivalent airspeed, Milestones 2 to 4 | 170 m/s | Assumed; not an A350 limit speed |
| Lift curve slope | 4.42 per radian | Textbook formula for a swept wing, no compressibility |
| Elastic axis | 40% of chord | Assumed |
| Aerofoil pitching moment coefficient | -0.10 | Assumed |
| Structural damping, Milestone 3 | 2% of critical | Assumed, the same in every mode |
| Aileron position and chord, Milestone 4 | 70% to 95% of the wing, 25% of chord | Assumed |
| Aileron lift effectiveness and moment | 0.61, and -0.65 per radian | Thin aerofoil theory for a 25% chord flap |
| Actuator | 0.05 s lag, 40 deg/s, 20 deg each way | Assumed |
| Gust sensor | 25 m ahead of the wing root | Assumed |
| Equivalent airspeeds, Milestone 5 | 130, 150 and 170 m/s | Assumed; not A350 speeds |
| Wing fuel, weight B | 10,300 kg in each wing | Least wing fuel at 322 t, with the zero fuel mass at its limit and the centre tank full |
| Highest lift coefficient | 1.4 | Assumed, flaps up |
