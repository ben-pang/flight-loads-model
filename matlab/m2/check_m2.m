function check_m2(step)
%CHECK_M2 Milestone 2 checks. check_m2(1) to check_m2(5), or check_m2 for all.
% Needs matlab/m1 on the path as well: addpath matlab/m1 matlab/m2
if nargin < 1, step = 1:5; end
steps = {@step1, @step2, @step3, @step4, @step5};
for k = step
    fprintf('\nStep %d\n', k);
    try
        steps{k}();
    catch err
        fprintf('FAIL  stopped: %s\n', err.message);
    end
end
end

function step1   % Hand trim
p = wing_params();  a = aero_params(p);
check_close('dynamic pressure [Pa]', a.q, 17701, 1e-3);
check_close('lift coefficient', a.CL, 0.961, 1e-3);
check_close('angle of attack from zero lift [deg]', rad2deg(a.CL/a.cla), 12.44, 1e-3);
end

function step2   % Lift along the span
p = wing_params();  a = aero_params(p);
s = p.span/2;  N = 2000;  d = 1/N;
eta = ((1:N)' - 0.5)*d;
l = lift_shape(p, eta);
check_close('at the centreline [m]', lift_shape(p, 0), 10.541, 1e-3);
check_close('at the tip, half the tip chord [m]', lift_shape(p, 1), 1.195, 1e-3);
check_close('area under the curve, S/2 [m^2]', sum(l)*d*s, p.S/2, 1e-3);
check_close('total lift on one wing [N]', a.q*a.CL*sum(l)*d*s, 3.9485e6, 1e-3);
check_close('centre of lift / half-span', sum(l.*eta)/sum(l), 0.4066, 2e-3);
end

function step3   % Adding up loads
% 10 m beam under 1 kN/m, as ten 1 kN loads at the middle of each metre
x = (0:10)';  xf = (0.5:9.5)';  f = 1000*ones(10,1);  tq = 300*ones(10,1);
[V, Mb, T] = cut_loads(x, xf, f, tq);
check_close('even load: shear at 8 m [N]', V(9), 2000, 1e-12);
check_close('even load: bending at 8 m [N m]', Mb(9), 2000, 1e-12);
check_close('even load: shear at the root [N]', V(1), 10000, 1e-12);
check_close('even load: bending at the root [N m]', Mb(1), 50000, 1e-12);
check_close('even load: torque at the root [N m]', T(1), 3000, 1e-12);
check_close('even load: bending at the tip [N m]', Mb(11), 0, 1e-12);
% One 5 kN load at 4 m, on a node, like the engine
[V, Mb] = cut_loads(x, 4, 5000, 0);
check_close('one load at 4 m: shear at 4 m [N]', V(5), 5000, 1e-12);
check_close('one load at 4 m: shear at 5 m [N]', V(6), 0, 1e-12);
check_close('one load at 4 m: bending at the root [N m]', Mb(1), 20000, 1e-12);
end

function step4   % Rigid wing, full tanks and engine fitted
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
x = linspace(0, p.L, p.N+1)';  N = p.N;
[xf, f, tq] = wing_loads(p, a);
check_close('total lift, 2.5 g x half the aircraft [N]', sum(f(1:N)), ...
    a.n*a.g*p.mtow/2, 2e-3);
check_close('wing, fuel and engine at 2.5 g [N]', sum(f(N+1:end)), -1.2694e6, 2e-3);
[V, Mb, T] = cut_loads(x, xf, f, tq);
check_close('root shear [N]', V(1), 2.680e6, 3e-3);
check_close('root bending moment [N m]', Mb(1), 47.17e6, 3e-3);
check_close('root torque [N m]', T(1), 0.641e6, 1e-2);
check_close('bending at the tip [N m]', Mb(end), 0, 1e-6);
% Same lift shape as Step 0, so it should give the Step 0 moment
ell = @(p, eta) 4*p.S/(pi*p.span) * sqrt(1 - eta.^2);
[xf, f, tq] = wing_loads(p, a, ell);
[~, Mb] = cut_loads(x, xf, f, tq);
check_close('elliptic lift: Step 0 root moment [N m]', Mb(1), 49.81e6, 2e-3);
end

function step5   % Flexible wing, full tanks and engine fitted
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
N = p.N;
[xf, f, tq] = wing_loads(p, a);
[~, Mrigid] = cut_loads(0, xf, f, tq);
% A very stiff wing hardly moves, so it must give the rigid answer
ps = p;  ps.EI0 = 1e4*p.EI0;  ps.GJ0 = 1e4*p.GJ0;
[~, ~, ~, ~, r] = flex_wing(ps, a);
check_close('very stiff wing: rigid root moment [N m]', r(end), Mrigid, 1e-4);
% The real stiffness, against a separate one-shot solution with no loop
[xf, f, tq, u, r] = flex_wing(p, a);
[~, ~, T] = cut_loads(0, xf, f, tq);
check_close('total lift, still 2.5 g x half the aircraft [N]', sum(f(1:N)), ...
    a.n*a.g*p.mtow/2, 2e-3);
check_close('loop has settled (last change / moment)', ...
    abs(r(end) - r(end-1))/r(end), 0, 1e-6);
check_close('swept: root bending moment [N m]', r(end), 42.65e6, 2e-3);
check_close('swept: root torque [N m]', T, 0.81e6, 1e-2);
check_close('swept: tip moves up [m]', u(end-2), 3.35, 5e-3);
[~, ~, ~, ~, r] = flex_wing(p, a, 0);
check_close('bending effect off: root moment [N m]', r(end), 47.98e6, 2e-3);
% Divergence. Uniform wing, twist only: this one has a textbook formula
pu = p;  pu.lambda = 1;  pu.e_c = 0;  pu.c0 = p.S/p.span;
strip = @(p, eta) p.c0*ones(size(eta));
e = (a.x_ea - a.x_ac)*pu.c0;            % lift to elastic axis [m]
formula = pi^2*pu.GJ0 / (4*pu.L^2 * e * pu.c0 * a.cla * cosd(p.sweep));
check_close('divergence, uniform wing: textbook q [Pa]', ...
    wing_divergence(pu, a, 0, strip), formula, 1e-3);
check_close('divergence, real taper, twist only: q [Pa]', ...
    wing_divergence(p, a, 0), 1.350e5, 2e-3);
[~, R] = wing_divergence(p, a);
check_close('swept: growth per loop at 170 m/s', R, -0.322, 5e-3);
end
