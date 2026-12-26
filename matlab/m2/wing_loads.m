function [xf, f, tq] = wing_loads(p, a, shape)
%WING_LOADS Every load on the rigid wing at load factor a.n, as three lists.
% xf  where each load acts along the elastic axis [m]
% f   force, up positive [N]
% tq  torque about the elastic axis, nose-up positive [N m]
% shape(p, eta) gives the effective chord; lift_shape is used if left out.
if nargin < 3, shape = @lift_shape; end

h = p.L / p.N;                          % length of one element [m]
y = ((1:p.N)' - 0.5) * h;               % middle of each element [m]
s = wing_properties(p, y);              % chord s.c, mass per metre s.m, ...
l = shape(p, y/p.L);                    % effective chord [m]
b = h * cosd(p.sweep);                  % span covered by one element [m]

% lift on each element [N] = q * CL * effective chord * span covered
lift = a.q * a.CL * l * b;

% weight of each element at n g [N]. Down, so it must be NEGATIVE.
% Mass of an element = s.m * h. Then times n and g.
weight = -s.m * h * a.n * a.g;

% torque from the lift [N m] = lift * how far it acts AHEAD of the
% elastic axis. That distance is (a.x_ea - a.x_ac) chords.
tqLift = lift .* (a.x_ea - a.x_ac) .* s.c;

% torque from the weight [N m]. The c.g. is s.e BEHIND the elastic
% axis, so a downward force there turns the nose UP: positive.
tqWeight = -weight .* s.e;

% Pitching moment of the aerofoil itself, nose-down (given)
tqAero = a.q * a.cm0 * s.c.^2 * b;

% Engine: one load, on the node where assemble_wing puts it (given)
nodes = linspace(0, p.L, p.N+1)';
[~, idx] = min(abs(nodes - p.eng.eta*p.L));
engine   = -a.n * a.g * p.eng.mass;
tqEngine = -engine * p.eng.e;

% Join everything into one list of loads
xf = [y;               y;        nodes(idx)];
f  = [lift;            weight;   engine];
tq = [tqLift + tqAero; tqWeight; tqEngine];
end
