function dn = heave_exact(t, H, Uds, V, tau, g)
%HEAVE_EXACT Exact extra load factor of a rigid aircraft in a 1-cos gust [g].
% Solves dv/dt = (U - v)/tau by hand. Used only to check the Simulink model.
w = pi*V/H;  x = w*tau;  T = 2*H/V;                % T = time the gust ends
v   = @(t) Uds/2*(1 - (cos(w*t) + x*sin(w*t))/(1+x^2) - x^2/(1+x^2)*exp(-t/tau));
U   = Uds/2*(1 - cos(w*t)) .* (t <= T);
vel = v(t) .* (t <= T) + v(T)*exp(-(t-T)/tau) .* (t > T);
dn  = (U - vel)/tau/g;
end
