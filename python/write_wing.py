"""Write the tapered wing, with fuel and engine, as a Nastran input file.

Axes: x points aft, y along the elastic axis, z up.
So in Nastran, w is T3, the slope is R1 and the twist (nose-up) is R2.
"""
import math
from pathlib import Path

from pyNastran.bdf.bdf import BDF
from pyNastran.bdf.case_control_deck import CaseControlDeck

# ---- Choose the case -----------------------------------------------------
SOL    = 103        # 101 = static with 10 kN at the tip, 103 = modes
ENGINE = True
FUEL   = True
NAME   = 'wing_loaded'

# ---- Same values as wing_params.m ----------------------------------------
span, S, sweep, lam = 64.75, 464.3, 31.9, 0.2
L  = span/2 / math.cos(math.radians(sweep))   # length along elastic axis [m]
c0 = 2*S / (span*(1 + lam))                   # root chord [m]
EI0, GJ0, m0 = 1.2e10, 6.0e9, 1120.0
e_c, r_c = 0.05, 0.25                         # c.g. offset and gyration / chord
fuel_mass, fuel_eta = 23108.0, 0.7
eng_mass, eng_eta, eng_e, eng_Icg = 11000.0, 0.325, -4.5, 30000.0

N = 40
h = L / N
E, G = 7.0e10, 2.7e10

# Integral of t^2 along the tank [m], as in wing_properties.m
t_end = 1 - (1 - lam)*fuel_eta
J_fuel = fuel_eta*L * (1 + t_end + t_end**2)/3

model = BDF(debug=False)
model.sol = SOL
model.add_mat1(1, E, G, None)

# ---- Nodes ---------------------------------------------------------------
for i in range(N + 1):
    model.add_grid(i + 1, [0.0, i*h, 0.0])

# ---- Elements: each one has its own cross-section and its own mass --------
mass_id = 1000
for i in range(N):
    y = i*h + h/2                  # MIDDLE of this element [m]
    t = 1 - (1-lam)*(y/L)          # chord ratio there
    c = c0 * t

    EI = EI0 * t**4
    GJ = GJ0 * t**4
    model.add_pbar(i + 1, 1, A=1.0, i1=EI/E, i2=EI/E, j=GJ/G)
    model.add_cbar(i + 1, i + 1, [i + 1, i + 2], [0.0, 0.0, 1.0], None)

    m = m0 * t**2
    if FUEL and y < fuel_eta*L:
        m = m + fuel_mass/J_fuel * t**2

    # Nastran's CONM2 is a lump at a node, so split the element in two:
    # half its mass goes to each of its nodes.
    lump = m*h/2
    x_cg = e_c * c                 # aft of the elastic axis
    I_cg = lump * (r_c * c)**2     # lump * (radius of gyration)^2
    for node in (i + 1, i + 2):
        mass_id += 1
        model.add_conm2(mass_id, node, lump, X=[x_cg, 0.0, 0.0],
                        I=[0.0, 0.0, I_cg, 0.0, 0.0, 0.0])

# ---- Engine --------------------------------------------------------------
if ENGINE:
    eng_node = round(eng_eta * L / h) + 1
    model.add_conm2(9999, eng_node, eng_mass, X=[eng_e, 0.0, 0.0],
                    I=[0.0, 0.0, eng_Icg, 0.0, 0.0, 0.0])

# ---- Supports: clamp the root; elsewhere allow only w, slope and twist ----
model.add_spc1(1, '123456', [1])
model.add_spc1(1, '126', list(range(2, N + 2)))

# ---- What to solve -------------------------------------------------------
if SOL == 101:
    model.add_force(2, N + 1, 1.0e4, [0.0, 0.0, 1.0])
    case = ['SPC = 1', 'LOAD = 2', 'DISPLACEMENT(PRINT) = ALL']
else:
    model.add_eigrl(10, nd=5)      # the first five modes
    case = ['SPC = 1', 'METHOD = 10', 'DISPLACEMENT(PRINT) = ALL']
model.case_control_deck = CaseControlDeck(case)

out = Path(__file__).resolve().parent.parent / 'nastran' / (NAME + '.bdf')
model.write_bdf(out, enddata=True)
print('Wrote', out)
