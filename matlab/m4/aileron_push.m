function [B, lift, torque, y] = aileron_push(p, a, d, S)
%AILERON_PUSH What 1 radian of aileron does. Trailing edge down is positive.
% B       push on each mode, one row per mode
% lift    lift on each element [N]     
% torque  torque on each element [N m]
N = p.N;  h = p.L/N;  b = h*cosd(p.sweep);
y = ((1:N)' - 0.5)*h;
s = wing_properties(p, y);
l = lift_shape(p, y/p.L);
arm = (a.x_ea - a.x_ac)*s.c;

% which elements have the aileron: true where y/p.L is between
% d.eta(1) and d.eta(2)
on = y/p.L >= d.eta(1) & y/p.L <= d.eta(2);

% lift on each element [N]
lift = on .* (a.cla .* a.q .* l .* b * d.tau);

% torque from that lift [N m]
fromLift = lift .* arm;

% The aileron's own nose-down moment (given)
fromFlap = a.q * d.cm * s.c.^2 * b .* on;
torque = fromLift + fromFlap;

% Each mode's movement at the middle of each element (given)
w     = (S.Phi(1:3:end-3, :) + S.Phi(4:3:end, :)) / 2;
theta = (S.Phi(3:3:end-3, :) + S.Phi(6:3:end, :)) / 2;

% push on each mode = force times movement, plus torque times twist.
B = w' * lift + theta' * torque;
end
