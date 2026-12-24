function [EI0, Mroot] = size_box(p)
%SIZE_BOX Root bending stiffness from a 2.5 g pull-up and a strain limit.
% First estimate only: elliptic lift, no tail load, rigid wing, all lift on
% the wing. Case: maximum take-off mass, full wing tanks, engine fitted.
g = 9.81;  n = 2.5;  s = p.span/2;

% TODO 1: lift on one half-wing at load factor n [N]
Lift = NaN;

% TODO 2: distance of the elliptic lift resultant from the centreline [m]
%         Hint: centroid of a quarter ellipse.
yLift = NaN;

% TODO 3: mass and arm of structure and fuel. Both follow t^2, where
%         t = 1 - (1 - lambda)*eta. Structure runs from eta = 0 to 1, fuel
%         from 0 to p.fuel.eta. Do the integrals by hand, or use integral().
%         Structural mass per side: p.m0 * p.L * integral(t^2) from 0 to 1.
mStruct = NaN;  yStruct = NaN;
yFuel   = NaN;

% TODO 4: arm of the engine [m]
yEng = NaN;

% TODO 5: bending moment about the aircraft centreline: lift minus the
%         inertia relief at load factor n [N m]
Mc = NaN;

% TODO 6: moment about the axis normal to the swept beam. The arm runs along
%         the beam, so it is longer than the spanwise arm.
Mroot = NaN;

% TODO 7: EI0 from strain = M*z/EI, with z = half the box depth at the root
EI0 = NaN;
end
