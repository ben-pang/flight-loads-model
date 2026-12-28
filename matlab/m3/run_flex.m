function r = run_flex(H, opt)
%RUN_FLEX Run flex_gust.slx for a gust of length H [m]. (Given.)
% r.t time [s]   r.V, r.M, r.T extra root loads [N, N m]   r.dn extra g
% opt fields, all optional:
%   scale 1  multiplies the gust     stiff 1  multiplies EI and GJ
%   delay 1  sweep delay on or off   nm 20    number of modes     T 3  [s]
o = struct('scale', 1, 'stiff', 1, 'delay', 1, 'nm', 20, 'T', 3);
if nargin > 1
    for name = fieldnames(opt)', o.(name{1}) = opt.(name{1}); end
end
p = wing_params();  a = aero_params(p);  g = gust_params();
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
p.EI0 = o.stiff*p.EI0;  p.GJ0 = o.stiff*p.GJ0;
S = gust_matrices(p, a, o.nm);
[Fg, t, r.Uds] = gust_push(p, a, g, S, H, o.delay, o.T);

in = Simulink.SimulationInput('flex_gust');
in = in.setVariable('push', [t, o.scale*Fg]);
in = in.setVariable('S', S);
in = in.setVariable('W', motion_lag(lift_lag(p, a.V), o.nm));
in = in.setVariable('g0', a.g);
in = in.setModelParameter('StopTime', num2str(o.T), 'MaxStep', '0.002');
out = sim(in);
r.t = out.loads.Time;
Y   = rows_in_time(out.loads.Data, r.t);
r.V = Y(:,1);  r.M = Y(:,2);  r.T = Y(:,3);
r.dn = rows_in_time(out.dn.Data, out.dn.Time);
end

function Y = rows_in_time(Y, t)
Y = squeeze(Y);
if size(Y,1) ~= numel(t), Y = Y.'; end
end
