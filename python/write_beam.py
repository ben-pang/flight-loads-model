"""Write the uniform test beam as a Nastran input file, using pyNastran.

It should give the same answer as install_test.bdf: 15.40 mm at the tip.
"""
import math
from pathlib import Path

from pyNastran.bdf.bdf import BDF
from pyNastran.bdf.case_control_deck import CaseControlDeck

# Same values as wing_params.m
L = 64.75/2 / math.cos(math.radians(31.9))   # length along the elastic axis [m]
EI0 = 1.2e10                                 # bending stiffness [N m^2]
GJ0 = 6.0e9                                  # torsional stiffness [N m^2]

N = 10                                       # number of elements
h = L / N                                    # length of one element [m]

# Nastran wants E, I, G and J separately, so choose E and G
E = 7.0e10
G = 2.7e10

model = BDF(debug=False)
model.sol = 101                              # static solution

# Nodes 1 to N+1, along y, with the root at y = 0.
for i in range(N + 1):
    y = i * h                                # position of this node [m]
    model.add_grid(i + 1, [0.0, y, 0.0])

# Elements 1 to N. [0, 0, 1] tells Nastran which way is up.
for i in range(N):
    nodes = [i + 1, i + 2]                   # the two nodes it joins
    model.add_cbar(i + 1, 1, nodes, [0.0, 0.0, 1.0], None)

# Material and cross-section
model.add_mat1(1, E, G, None)
I = EI0 / E                                  # from EI0
J = GJ0 / G                                  # from GJ0
model.add_pbar(1, 1, A=1.0, i1=I, i2=I, j=J)

# Clamp node 1 in all six directions
model.add_spc1(1, '123456', [1])

# Push the tip up with 10 kN
tip = N + 1                                  # number of the tip node
model.add_force(2, tip, 1.0e4, [0.0, 0.0, 1.0])

# Which support and load to use, and what to print
model.case_control_deck = CaseControlDeck(
    ['SPC = 1', 'LOAD = 2', 'DISPLACEMENT(PRINT) = ALL'])

out = Path(__file__).resolve().parent.parent / 'nastran' / 'uniform_beam.bdf'
model.write_bdf(out, enddata=True)
print('Wrote', out)
