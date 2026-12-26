function [qD, R] = wing_divergence(p, a, sweepAero, shape)
%WING_DIVERGENCE Dynamic pressure at which the wing's twist runs away.
% Give the wing a small change of angle. That makes extra lift, which moves
% the wing, which gives a new change of angle. R is new / old.
%   R below 1: each loop is smaller, so the wing settles.
%   R above 1: each loop is bigger, so the wing diverges.
% The root angle is held fixed here: no pilot correction, unlike flex_wing.
if nargin < 3, sweepAero = p.sweep; end
if nargin < 4, shape = @lift_shape; end

[K, ~, x] = assemble_wing(p);
free = 4:numel(x)*3;
N = p.N;  h = p.L/N;  b = h*cosd(p.sweep);
y = ((1:N)' - 0.5)*h;
s = wing_properties(p, y);
l = shape(p, y/p.L);

da = ones(N, 1);                        % any small starting change will do
for k = 1:100
    % extra lift from da [N]. Like flex_wing, but with no dAlpha.
    extra = a.cla .* da .* a.q .* l .* b;

    % torque from that lift [N m]. Same as flex_wing.
    tqExtra = extra .* (a.x_ea - a.x_ac) .* s.c;

    % How the wing moves, and the new change of angle (given)
    F = node_loads(x, y, extra, tqExtra);
    u = zeros(size(F));
    u(free) = K(free,free) \ F(free);
    phi   = (u(2:3:end-3) + u(5:3:end)) / 2;
    theta = (u(3:3:end-3) + u(6:3:end)) / 2;
    daNew = theta*cosd(sweepAero) - phi*sind(sweepAero);

    R  = sum(daNew .* da) / sum(da.^2);  % growth in this loop: new / old
    da = daNew / max(abs(daNew));        % same shape, scaled back to size 1
end

% R is proportional to q. At the present q = a.q it is R.
qD = a.q / R;

if R <= 0, qD = Inf; end                % the change fights itself: no runaway
end
