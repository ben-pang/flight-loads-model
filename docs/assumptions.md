# Assumptions and limits

## Milestone 1

- A350-1000-class wing: public size and weights, estimated stiffness and mass. See [inputs.md](inputs.md).
- Straight-tapered planform with the public span and area. The real planform is more complex.
- Stiffness sized from one 2.5 g case with elliptic lift, a rigid wing and no tail load.
- The beam starts at the aircraft centreline. The unswept centre section inside the fuselage is not modelled.
- Linear Euler-Bernoulli bending and St Venant torsion. No shear flexibility, warping, or in-plane (fore-aft) bending.
- Straight elastic axis. Sweep sets the beam length and the sizing moment now; its effect on the aerodynamics is added in Milestone 2.
- Centre of gravity offsets are measured normal to the elastic axis.
- Root clamped. Heave is freed in Milestone 3.
- Section properties are constant within each element and taken at its midpoint.
- Fuel is treated as fixed mass with the same offset and radius of gyration, relative to chord, as the structure. No sloshing.
- Engine and pylon are a rigid mass attached at one node.
- No structural damping.

## Milestone 2

- One steady case: 2.5 g, 322 t, full wing tanks, 170 m/s equivalent airspeed.
- The wing carries all the lift. There is no tail load, so pitching moment is not balanced.
- Lift is spread along the span with Schrenk's method. Lift under the fuselage is treated as ordinary wing lift.
- Lift is linear with angle of attack: no stall and no compressibility. The angles needed are above 12 degrees from zero lift, so this matters.
- Changes in angle act on each strip separately. A change at one place does not affect the lift elsewhere.
- Lift acts at 25% of chord, and distances from the elastic axis are taken along the chord.
- Small deflections. The tip moves up about 3.4 m, about 9% of the beam length.
- Loads are placed at the middle of each element, and shared between its two nodes.
- The swept wing does not diverge in this model at any speed. The twist-only divergence results are checks on the code, not predictions.

## Milestone 3

- One speed (170 m/s), one weight (322 t) and sea level only. 170 m/s stands in for the design cruise speed.
- Upward 1-cos gusts only. No downward or lateral gusts, and no continuous turbulence.
- Half the aircraft is modelled: one wing, with half the fuselage as a lump at the root. The fuselage is rigid.
- The aircraft moves up and down but does not pitch. There is no tail and no flight control system.
- The swept wing meets the gust later towards the tip. The delay uses the elastic axis position.
- Lift builds up following the Kussner (gust) and Wagner (motion) functions, with one average chord for the whole wing.
- 20 modes, with 2% structural damping assumed in each.
- Gust loads are extra to level flight, and the two are added together. The model is linear.

## Milestone 4

- Same aircraft, flight condition and upward gusts as Milestone 3. The 0.2 s delay suits this airspeed only.
- The sensor measures the gust exactly, with no noise, and does not see the aircraft's own movement.
- The controller gets no feedback from the wing, so it cannot make the wing unstable. A real system also needs stability margins.
- Both ailerons move together. Rolling, and any aileron already in use for roll, are not covered.
- Aileron lift and moment come from thin aerofoil theory, with no losses from the hinge gap or from high speed.
- The aileron's lift builds up with the same lag as the wing's own movement.
- The actuator is a first-order lag with a speed limit and a travel limit. Hinge moment is not checked.
- The failed case is the controller switched off. Ailerons stuck, or moving the wrong way, are not covered.
- Only root loads are reported. Local loads near the aileron are not checked.

## Milestone 5

- Three weights and three speeds, all at sea level. The same gust speeds are used at every weight and speed.
- Weight B puts as much fuel as possible in the centre tank. Wing tanks are normally filled first, so this is a deliberately severe loading.
- The pull-up stops at 2.5 g, or at stall with an assumed highest lift coefficient of 1.4. The push-over is -1 g at every speed.
- Stall is not checked in the gust cases.
- Gust loads and level flight are added together. The gust load alleviation of Milestone 4 is switched off.
- Loads are saved at ten stations, from the root to 90% of the wing, every 0.01 s for 2 s.
- The bending-torque outline is the smallest convex shape around all the points. A corner is a case to check, not proof that it sizes the structure.
- Not covered: rolling, sideslip, landing and ground loads, continuous turbulence, dive speed, altitude, flaps and failure cases.
