function [dn, t, Uds] = run_heave(H, scale, model)
%RUN_HEAVE Run a heave model for a gust of length H [m]. (Given.)
% dn  extra load factor [g]    t  time [s]    Uds  peak gust speed [m/s]
% scale  multiplies the gust; use 0 for no gust. Default 1.
% model  'heave_rigid' (default) or 'heave_lag'
if nargin < 2, scale = 1; end
if nargin < 3, model = 'heave_rigid'; end
p = wing_params();  a = aero_params(p);  g = gust_params();
L = lift_lag(p, a.V);

time = (0:0.001:4)';
[U, Uds] = gust_shape(time, H, a.V, g);

in = Simulink.SimulationInput(model);
in = in.setVariable('gust', [time, scale*U]);   % for the From Workspace block
in = in.setVariable('tau', p.mtow*a.V / (a.q*p.S*a.cla));
in = in.setVariable('g0', a.g);
in = in.setVariable('L', L);                    % for the Transfer Fcn blocks
in = in.setModelParameter('StopTime', '4', 'MaxStep', '0.002');
out = sim(in);
t  = out.dn.Time;
dn = squeeze(out.dn.Data);
end
