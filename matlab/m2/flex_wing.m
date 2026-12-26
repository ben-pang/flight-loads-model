function [xf, f, tq, u, r] = flex_wing(p, a, sweepAero)
%FLEX_WING Loads on a wing that bends and twists, at the same load factor.
% Loop: loads -> bending and twist -> new angles -> new lift -> loads ...
% sweepAero  sweep used in the change of angle [deg]. Leave it out for the
%            real sweep, or use 0 to switch the bending effect off.
% u  movement of every DOF.   r  root bending moment after each loop [N m]
if nargin < 3, sweepAero = p.sweep; end

[K, ~, x] = assemble_wing(p);
free = 4:numel(x)*3;                    % root clamped
N = p.N;  h = p.L/N;  b = h*cosd(p.sweep);
y = ((1:N)' - 0.5)*h;
s = wing_properties(p, y);
l = lift_shape(p, y/p.L);

[xf, f0, tq0] = wing_loads(p, a);       % rigid wing: the starting point
f = f0;  tq = tq0;
r = zeros(50, 1);

for k = 1:50
    F = node_loads(x, xf, f, tq);

    % movement of the free DOFs. Solve K*u = F with the backslash,
    % using only the free rows and columns.
    u = zeros(size(F));
    u(free) = K(free,free) \ F(free);
    
    % Slope and twist at the middle of each element (given)
    phi   = (u(2:3:end-3) + u(5:3:end)) / 2;
    theta = (u(3:3:end-3) + u(6:3:end)) / 2;

    % change of angle on each element [rad], the formula you did by
    % hand. Use cosd and sind with sweepAero.
    da = theta * cosd(sweepAero) - phi * sind(sweepAero);

    % The pilot adds the same angle everywhere, so that the total lift stays
    % at 2.5 g: the average change, weighted by the lift shape, is zero (given)
    dAlpha = -sum(l .* da) / sum(l);

    % extra lift on each element [N]. Like your lift line in
    % wing_loads, but with slope * (dAlpha + da) in place of CL.
    extra = a.cla .* (dAlpha + da) .* a.q .* l .* b;

    % torque from that extra lift [N m]. Same distance as tqLift.
    tqExtra = extra .* (a.x_ea - a.x_ac) .* s.c;

    % Rigid loads plus the change. Only the N lift entries change (given)
    f(1:N)  = f0(1:N)  + extra;
    tq(1:N) = tq0(1:N) + tqExtra;

    [~, Mb] = cut_loads(0, xf, f, tq);
    r(k) = Mb;
    if k > 1 && abs(r(k) - r(k-1)) < 1e-8*abs(r(k)), break; end
end
r = r(1:k);
end
