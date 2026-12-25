function s = wing_properties(p, y)
%WING_PROPERTIES Section properties at spanwise positions y (0 at the root).
% Scaling: similar sections, so length ~ c, area ~ c^2, second moment ~ c^4.

t = 1 - (1 - p.lambda)*(y/p.L);
                       
s.c  = p.c0 * t;

s.EI = p.EI0 * t.^4;
s.GJ = p.GJ0 * t.^4;

mStruct = p.m0 * t.^2;

% J = integral of t^2 dy from the root to the end of the tank [m]
J     = p.L * integral(@(eta) (1 - (1 - p.lambda)*eta).^2, 0, p.fuel.eta);
mFuel = (p.fuel.mass / J) * t.^2 .* (y < p.fuel.eta*p.L);

s.m   = mStruct + mFuel;
s.e   = p.e_c * s.c;               % c.g. aft of the elastic axis [m]
s.Icg = s.m .* (p.r_c * s.c).^2;   % pitch inertia per length about the c.g.
end
