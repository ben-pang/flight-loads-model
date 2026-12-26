function [V, Mb, T] = cut_loads(x, xf, f, tq)
%CUT_LOADS Shear, bending moment and torque along a beam clamped at x = 0.
% x   places where you want the answer (the nodes) [m]
% xf  position of each load along the beam [m]
% f   size of each load, up positive [N]
% tq  torque that comes with each load, nose-up positive [N m]

V  = zeros(size(x));
Mb = zeros(size(x));
T  = zeros(size(x));

for i = 1:numel(x)
    out = xf >= x(i);                           % which loads are at x(i) or further

    V(i)  = sum(f(out));                        % sum of the forces that are out
    Mb(i) = sum(f(out) .* (xf(out) - x(i)));    % sum of force * distance from the cut
    T(i)  = sum(tq(out));                       % sum of the torques that are out
end
end
