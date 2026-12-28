function [Fg, t, Uds] = gust_push(p, a, g, S, H, sweepDelay, T)
%GUST_PUSH Push of the gust on each mode against time. (Given.)
% The tip of a swept wing is further back, so it meets the gust later.
% Fg  one row per time, one column per mode
% sweepDelay  1 for the real delay, 0 to hit the whole wing at once
N = p.N;  h = p.L/N;
y = ((1:N)' - 0.5)*h;
delay = sweepDelay * y*sind(p.sweep)/a.V;           % [s], one per element
dt = 0.001;  t = (0:dt:T)';
U = zeros(numel(t), N);
for i = 1:N
    [U(:,i), Uds] = gust_shape(t - delay(i), H, a.V, g);
end

% Kussner's lift lag, the same as in lift_lag: two slow parts, half each
tc = p.S/p.span/(2*a.V);
Ulag = zeros(size(U));
for rate = [0.13 1]
    e = exp(-dt*rate/tc);  m = (1 - e)*tc/(rate*dt);
    z = zeros(1, N);
    for n = 2:numel(t)
        z = e*z + (m - e)*U(n-1,:) + (1 - m)*U(n,:);
        Ulag(n,:) = Ulag(n,:) + 0.5*z;
    end
end
Fg = (Ulag/a.V) * S.G';
end
