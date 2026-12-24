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

% TODO 1: 4x4 Euler-Bernoulli stiffness. Factor EI/h^3.
%         Check: a rigid heave [1 0 1 0]' and a rigid rotation [0 1 h 1]'
%         must both give zero force.
Kb = NaN(4);

% TODO 2: 2x2 torsion stiffness, like an axial bar.
Kt = NaN(2);

% TODO 3: 4x4 consistent bending mass. Factor m*h/420.
%         Check: [1 0 1 0]*Mb*[1 0 1 0]' = m*h.
Mb = NaN(4);

% TODO 4: inertia per length about the ELASTIC AXIS (parallel axis theorem).
Iea = NaN;

% TODO 5: 2x2 consistent torsion mass.
Mt = NaN(2);

% TODO 6: 4x2 coupling block. Start from the kinetic energy per length
%           0.5*m*(wdot - e*thetadot)^2 + 0.5*Icg*thetadot^2
%         Its cross term gives C = -m*e * integral(Hw' * Ht) dy, where
%         Hw holds the 4 cubic shape functions and Ht the 2 linear ones.
%         The Symbolic Math Toolbox does the integral in a few lines.
%         Check: [1 0 1 0]*C*[1 1]' = -m*e*h.
C = NaN(4,2);

Ke(b,b) = Kb;   Ke(t,t) = Kt;
Me(b,b) = Mb;   Me(t,t) = Mt;
Me(b,t) = C;    Me(t,b) = C';
end
