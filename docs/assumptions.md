# Assumptions and limits

## Milestone 1

- A350-1000-class wing: public size and weights, estimated stiffness and mass. See [inputs.md](inputs.md).
- Straight-tapered planform with the public span and area. The real planform is more complex.
- Stiffness sized from one 2.5 g case with elliptic lift, a rigid wing and no tail load.
- The beam starts at the aircraft centreline. The unswept centre section inside the fuselage is not modelled.
- Linear Euler-Bernoulli bending and St Venant torsion. No shear flexibility, warping, or in-plane (fore-aft) bending.
- Straight elastic axis. Sweep sets the beam length and the sizing moment now; its effect on the aerodynamics comes in Milestone 2.
- Centre of gravity offsets are measured normal to the elastic axis.
- Root clamped. Heave is freed in Milestone 3.
- Section properties are constant within each element and taken at its midpoint.
- Fuel is treated as fixed mass with the same offset and radius of gyration, relative to chord, as the structure. No sloshing.
- Engine and pylon are a rigid mass attached at one node.
- No structural damping.
