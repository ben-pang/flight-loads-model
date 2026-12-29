function check_m4(step)
%CHECK_M4 Milestone 4 checks. check_m4(1) to check_m4(4), or check_m4 for all.
% First: addpath matlab/m1 matlab/m2 matlab/m3 matlab/m4 simulink
if nargin < 1, step = 1:4; end
steps = {@step1, @step2, @step3, @step4};
for k = step
    fprintf('\nStep %d\n', k);
    try
        steps{k}();
    catch err
        fprintf('FAIL  stopped: %s\n', err.message);
    end
end
end

function step1   % Aileron by hand
p = wing_params();  a = aero_params(p);  d = gla_params();
one = pi/180;
L = a.q*36.7*a.cla*d.tau*one;
check_close('lift from 1 deg of aileron [N]', L, 30570, 3e-3);
check_close('root bending from 1 deg, rigid wing [N m]', L*30.95, 0.946e6, 3e-3);
check_close('angle to cancel 12.0 MN m, rigid wing [deg]', ...
    12.0e6/(L*30.95), 12.68, 3e-3);
check_close('warning time [s]', d.lead/a.V, 0.147, 1e-2);
end

function step2   % Aileron on the flexible wing
p = wing_params();  a = aero_params(p);  d = gla_params();
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
S = gust_matrices(p, a);
[B, lift, torque, y] = aileron_push(p, a, d, S);
one = pi/180;
check_close('elements with the aileron', sum(lift > 0), 10, 1e-9);
check_close('lift from 1 deg, as by hand [N]', sum(lift)*one, 30570, 5e-3);
check_close('distance of that lift from the root [m]', ...
    sum(lift.*y)/sum(lift), 30.95, 1e-3);
check_close('mode 1: heave push matches the lift [N/rad]', ...
    B(1)/S.Phi(1,1), sum(lift), 1e-6);
check_close('torque from 1 deg [N m]', sum(torque)*one, -8350, 5e-3);
% Steady root bending from the aileron, bending and twisting modes only:
% without and with the lift that the wing's own change of shape makes
i = 2:numel(B);
stays  = S.R(2,i) * (S.K(i,i) \ B(i));
bends  = S.R(2,i) * ((S.K(i,i) - S.Aq(i,i)) \ B(i));
check_close('share of the aileron effect that is left', bends/stays, 0.562, 5e-3);
end

function step3   % Actuator: actuator.slx
at = @(t, x, when) interp1(t, x, when);
[x, t] = run_actuator(1, 1);
check_close('1 deg: after 0.05 s, 63% of the way [deg]', at(t, x, 0.05), ...
    1 - exp(-1), 2e-3);
check_close('1 deg: gets there in the end [deg]', x(end), 1, 1e-3);
[x, t] = run_actuator(15, 1);
check_close('15 deg: after 0.2 s, limited to 40 deg/s [deg]', at(t, x, 0.2), 8, 2e-3);
check_close('15 deg: fastest movement [deg/s]', max(diff(x)./diff(t)), 40, 2e-3);
[x, ~] = run_actuator(-30, 2);
check_close('-30 deg asked: stops at the limit [deg]', x(end), -20, 1e-3);
end

function step4   % Controller in the gust model: gla.slx
r = run_gla(60, struct('K', 2, 'scale', 0));
check_close('no gust: aileron and wing stay still', ...
    max(abs(r.delta)) + max(abs(r.M)), 0, 1e-6);
r = run_gla(60);
check_close('controller off: Milestone 3 root bending [N m]', max(r.M), 12.00e6, 3e-3);
r = run_gla(60, struct('K', 2, 'wait', 0.2));
check_close('controller on: aileron goes UP, largest angle [deg]', ...
    min(r.delta), -7.52, 5e-3);
check_close('controller on: peak extra root bending [N m]', max(r.M), 7.50e6, 5e-3);
check_close('controller on: peak extra load factor [g]', max(r.dn), 0.527, 5e-3);
end
