function r = run_gla(H, opt)
%RUN_GLA Run gla.slx for a gust of length H [m]. (Given.)
% r.t time [s]   r.V, r.M, r.T extra root loads [N, N m]   r.dn extra g
% r.delta aileron angle [deg]
% opt fields, all optional:
%   K 0      controller strength: degrees of aileron per degree of gust angle
%   wait 0   how long the controller waits before acting [s]
%   scale 1  multiplies the gust       T 2.5  how long to run [s]
%   rate 40  fastest aileron movement [deg/s], lower for a worn actuator
o = struct('K', 0, 'wait', 0, 'scale', 1, 'T', 2.5, 'rate', 40);
if nargin > 1
    for name = fieldnames(opt)', o.(name{1}) = opt.(name{1}); end
end
p = wing_params();  a = aero_params(p);  g = gust_params();  d = gla_params();
d.rate = deg2rad(o.rate);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
S = gust_matrices(p, a);
[push, sense, r] = gla_inputs(p, a, g, S, d, H, o.T);
push(:, 2:end) = o.scale*push(:, 2:end);
sense(:, 2)    = o.scale*sense(:, 2);

in = Simulink.SimulationInput('gla');
in = in.setVariable('push', push);
in = in.setVariable('sense', sense);
in = in.setVariable('S', S);
in = in.setVariable('W', motion_lag(lift_lag(p, a.V), numel(S.f)));
in = in.setVariable('B', aileron_push(p, a, d, S));
in = in.setVariable('d', d);
in = in.setVariable('Kgla', o.K);
in = in.setVariable('hold_s', o.wait);
in = in.setVariable('g0', a.g);
in = in.setModelParameter('StopTime', num2str(o.T), 'MaxStep', '0.002');
out = sim(in);
r.t = out.loads.Time;
Y   = rows_in_time(out.loads.Data, r.t);
r.V = Y(:,1);  r.M = Y(:,2);  r.T = Y(:,3);
r.dn    = rows_in_time(out.dn.Data, out.dn.Time);
r.delta = rad2deg(rows_in_time(out.delta.Data, out.delta.Time));
end

function Y = rows_in_time(Y, t)
Y = squeeze(Y);
if size(Y,1) ~= numel(t), Y = Y.'; end
end
