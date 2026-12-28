function S = gust_matrices(p, a, nm)
%GUST_MATRICES Everything the flexible gust model needs, one row or column
% per mode. q is how much of each mode there is, qd is how fast it changes.
if nargin < 3, nm = 20; end

[f, Phi, K] = free_modes(p);
S.f   = f(1:nm);
S.Phi = Phi(:, 1:nm);
N = p.N;  h = p.L/N;  b = h*cosd(p.sweep);
y = ((1:N)' - 0.5)*h;
s = wing_properties(p, y);
l = lift_shape(p, y/p.L);
arm = (a.x_ea - a.x_ac)*s.c;            % lift ahead of the elastic axis [m]

% Each mode's movement at the middle of each element (given). N rows, nm columns
w     = (S.Phi(1:3:end-3, :) + S.Phi(4:3:end, :)) / 2;
phi   = (S.Phi(2:3:end-3, :) + S.Phi(5:3:end, :)) / 2;
theta = (S.Phi(3:3:end-3, :) + S.Phi(6:3:end, :)) / 2;

% change of angle that each mode makes [rad]
da = theta * cosd(p.sweep) - phi * sind(p.sweep);

% lift on each element for 1 radian of angle [N/rad]
k = a.cla .* a.q .* l .* b;

% How hard 1 radian on each element pushes each mode (given): force times
% movement, plus torque times twist. nm rows, N columns
% w + arm.*theta is the rise of the point where lift acts
S.G = ((w + arm.*theta) .* k)';

% push on each mode from the wing's own bending and twist. The angle is
% da, and S.G turns angles into pushes (a matrix product).
S.Aq = S.G * da;

% push on each mode from the wing's own up-and-down speed. Moving up at
% w metres per second LOWERS the angle by w/V.
S.Ad = S.G * (-w / a.V);

% Root loads for 1 unit of each mode (given): shear, bending, torque
S.R = -K(1:3, :) * S.Phi;

% Stiffness and 2% structural damping of each mode (given)
om = 2*pi*S.f;
S.K = diag(om.^2);
S.D = diag(2*0.02*om);
end
