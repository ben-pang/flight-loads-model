function [U, Uds] = gust_shape(t, H, V, g)
%GUST_SHAPE Speed of the rising air met at time t in a 1-cos gust [m/s].
% t  time since the aircraft reached the gust [s], a list
% H  distance from the start of the gust to its peak [m]
% V  airspeed [m/s]      g  from gust_params

% peak gust speed [m/s], the formula you did by hand.
Uds = g.Uref * g.Fg * (H/107)^(1/6);

% how far the aircraft has flown into the gust [m]
s = V * t;

% the 1-cos shape [m/s]. It is 0 at s = 0, Uds at s = H and 0 again
% at s = 2*H.
U = (1 - cosd(180*s/H)) * Uds / 2;

% no gust before s = 0 or after s = 2*H. Set those entries of U to 0.
% A comparison picks them, as in cut_loads. "or" is the | symbol.
U(s < 0 | s > 2*H) = 0;

end
