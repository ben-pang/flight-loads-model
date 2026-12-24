function s = wing_properties(p, y)
%WING_PROPERTIES Section properties at spanwise positions y (0 at the root).
% Scaling: similar sections, so length ~ c, area ~ c^2, second moment ~ c^4.

t = NaN(size(y));      % TODO 1: chord ratio c/c0. It is 1 at the root and
                       %         lambda at the tip, and linear between.
s.c  = p.c0 * t;

s.EI = NaN(size(y));   % TODO 2: which power of t? See the scaling note.
s.GJ = NaN(size(y));   % TODO 3

mStruct = NaN(size(y)); % TODO 4: structural mass per length

% Fuel mass per length follows t^2 inside the tank and is zero outside it.
% TODO 5: J = integral of t^2 dy from 0 to eta*L. Do it by hand first.
%         Hint: substitute t for y. tEnd is t at the end of the tank.
tEnd  = 1 - (1 - p.lambda)*p.fuel.eta;
J     = NaN;           % TODO 5 (use tEnd)
mFuel = (p.fuel.mass / J) * t.^2 .* (y < p.fuel.eta*p.L);

s.m   = mStruct + mFuel;
s.e   = p.e_c * s.c;               % c.g. aft of the elastic axis [m]
s.Icg = s.m .* (p.r_c * s.c).^2;   % pitch inertia per length about the c.g.
end
