function [push, sense, r] = gla_inputs(p, a, g, S, d, H, T)
%GLA_INPUTS Gust signals for gla.slx, in Simulink's [time, value] form. (Given.)
% Time zero is when the NOSE meets the gust. The wing root meets it
% d.lead/V later.
% push   push of the gust on each mode      sense  gust angle at the nose [rad]
[Fg, t, r.Uds] = gust_push(p, a, g, S, H, 1, T);
early = d.lead/a.V;
Fg = interp1(t + early, Fg, t, 'linear', 0);
push  = [t, Fg];
sense = [t, gust_shape(t, H, a.V, g)/a.V];
end
