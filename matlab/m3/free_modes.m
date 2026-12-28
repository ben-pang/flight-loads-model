function [f, Phi, K, M, x] = free_modes(p, mBody)
%FREE_MODES Modes of the wing with the aircraft free to move up and down.
% Half the aircraft: one wing, with half the fuselage as a lump at the root.
% f    frequencies [Hz], first one is the whole aircraft moving (0 Hz)
% Phi  mode shapes, one column per mode, mass-normalised
% mBody  mass at the root [kg]. Leave it out for the real value.
[K, M, x] = assemble_wing(p);
nd = size(K, 1);

% mass of one wing with its fuel and engine [kg].
% Move every node up by 1 with no rotation: r has 1 at each w and 0
% at each phi and theta. Then r'*M*r is the total mass.
r = zeros(nd, 1);
r(1:3:end) = 1;

mWing = r' * M * r;

% the rest of half the aircraft [kg]. Half the take-off mass is
% p.mtow/2.
if nargin < 2
    mBody = p.mtow / 2 - mWing;
end

% add mBody to the mass matrix at the root's up-and-down DOF.
M(1,1) = M(1,1) + mBody;

% the DOFs that can move. In M1 the root was clamped: 4:nd. Now the
% root can also move up and down, but still not rotate.
free = [1, 4:nd];

[f, Phi] = solve_modes(K, M, free);     % your M1 function
f(abs(f) < 1e-2) = 0;                   % rounding: 0 Hz comes out as ~1e-5
end
