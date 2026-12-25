function [Ke, Me] = beam_element(EI, GJ, m, e, Icg, h)
%BEAM_ELEMENT Bending-torsion element of length h, constant properties.
% DOF order: [w1 phi1 theta1 w2 phi2 theta2]
%   w      deflection, up positive
%   phi    slope dw/dy
%   theta  twist, nose-up positive
% e is the c.g. position aft of the elastic axis, so w_cg = w - e*theta.

b = [1 2 4 5];     % bending DOFs
t = [3 6];         % torsion DOFs
Ke = zeros(6);  Me = zeros(6);

% 1: 4x4 Euler-Bernoulli stiffness.
Kb = EI/h^3 * [    12      6*h     -12     6*h;
                  6*h    4*h^2    -6*h   2*h^2;
                  -12     -6*h      12    -6*h;
                  6*h    2*h^2    -6*h   4*h^2];

% 2: 2x2 torsion stiffness, like an axial bar.
Kt = GJ/h * [1 -1; -1 1];

% 3: 4x4 consistent bending mass.
Mb = m*h/420 * [  156     22*h      54    -13*h;
                 22*h    4*h^2    13*h   -3*h^2;
                   54     13*h     156    -22*h;
                -13*h   -3*h^2   -22*h    4*h^2];

% 4: inertia per length about the ELASTIC AXIS (parallel axis theorem).
Iea = Icg + m*e^2;

% 5: 2x2 consistent torsion mass.
Mt = Iea*h/6 * [2 1; 1 2];

% 6: 4x2 coupling block. Start from the kinetic energy per length
%    0.5*m*(wdot - e*thetadot)^2 + 0.5*Icg*thetadot^2
%    Its cross term gives C = -m*e * integral(Hw' * Ht) dy, where
%    Hw holds the 4 cubic shape functions and Ht the 2 linear ones.
%    The Symbolic Math Toolbox does the integral in a few lines.
%    Check: [1 0 1 0]*C*[1 1]' = -m*e*h.
C = -m*e*h/60 * [  21      9;
                  3*h    2*h;
                    9     21;
                 -2*h   -3*h];

Ke(b,b) = Kb;   Ke(t,t) = Kt;
Me(b,b) = Mb;   Me(t,t) = Mt;
Me(b,t) = C;    Me(t,b) = C';
end
