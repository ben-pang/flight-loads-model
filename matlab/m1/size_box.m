function [EI0, Mroot] = size_box(p)
%SIZE_BOX Root bending stiffness from a 2.5 g pull-up and a strain limit.
% First estimate only: elliptic lift, no tail load, rigid wing, all lift on
% the wing. Case: maximum take-off mass, full wing tanks, engine fitted.
g = 9.81;  n = 2.5;  s = p.span/2;

% 1: lift on one half-wing at load factor n [N]
Lift = p.mtow * g * n / 2;

% 2: distance of the elliptic lift resultant from the centreline [m]
yLift = 4*s / (3*pi);

% 3: mass and arm of structure and fuel.
t = @(eta) 1 - (1 - p.lambda)*eta;          % the ratio of chord
mStruct = p.m0 * p.L * integral(@(eta) t(eta).^2, 0, 1);
yStruct = (p.m0 * p.L * integral(@(eta) t(eta).^2.*eta, 0, 1) * s)/mStruct;
yFuel   = (integral(@(eta) t(eta).^2.*eta, 0, p.fuel.eta) * s)/...
    (integral(@(eta) t(eta).^2, 0, p.fuel.eta));

% 4: arm of the engine [m]
yEng = p.eng.eta * s;

% 5: bending moment about the aircraft centreline: lift minus the
%    inertia relief at load factor n [N m]
Mc = Lift*yLift - n*g*(mStruct*yStruct + p.fuel.full*yFuel + p.eng.full*yEng);

% 6: moment about the axis normal to the swept beam. The arm runs along
%    the beam, so it is longer than the spanwise arm.
Mroot = Mc / cosd(p.sweep);

% 7: EI0 from strain = M*z/EI, with z = half the box depth at the root
EI0 = Mroot * p.tc * p.c0 / 2 / p.strain;
end
