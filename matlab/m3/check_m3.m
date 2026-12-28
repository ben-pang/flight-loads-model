function check_m3(step)
%CHECK_M3 Milestone 3 checks. check_m3(1) to check_m3(5), or check_m3 for all.
% First: addpath matlab/m1 matlab/m2 matlab/m3 simulink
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

function step1   % Gust by hand: sudden gust, aircraft not moving
p = wing_params();  a = aero_params(p);  g = gust_params();
check_close('alleviation factor Fg', g.Fg, 0.752, 1e-3);
U = g.Uref*g.Fg;                        % H = 107 m
check_close('extra angle at H = 107 m [deg]', rad2deg(U/a.V), 4.33, 2e-3);
check_close('extra load factor at H = 107 m [g]', ...
    a.q*p.S*a.cla*(U/a.V)/(p.mtow*a.g), 0.870, 2e-3);
end

function step2   % Gust shape
g = gust_params();  V = 170;
[~, Uds] = gust_shape(0, 107, V, g);
check_close('peak speed, H = 107 m [m/s]', Uds, 12.84, 1e-3);
[~, Uds] = gust_shape(0, 9, V, g);
check_close('peak speed, H = 9 m [m/s]', Uds, 8.50, 1e-3);
H = 60;
[U, Uds] = gust_shape([0; 0.5; 1; 1.5; 2]*H/V, H, V, g);
check_close('start of the gust [m/s]', U(1), 0, 1e-9);
check_close('halfway up, half the peak [m/s]', U(2), Uds/2, 1e-9);
check_close('at s = H, the peak [m/s]', U(3), Uds, 1e-9);
check_close('halfway down, half the peak [m/s]', U(4), Uds/2, 1e-9);
check_close('end of the gust [m/s]', U(5), 0, 1e-9);
U = gust_shape([-0.5; 3]*H/V, H, V, g);
check_close('before the gust [m/s]', U(1), 0, 1e-12);
check_close('after the gust [m/s]', U(2), 0, 1e-12);
end

function step3   % Rigid aircraft in heave: heave_rigid.slx against the exact answer
p = wing_params();  a = aero_params(p);  g = gust_params();
tau = p.mtow*a.V / (a.q*p.S*a.cla);
check_close('time constant tau [s]', tau, 1.505, 1e-3);
for H = [107 9]
    [dn, t, Uds] = run_heave(H);
    exact = heave_exact(t, H, Uds, a.V, tau, a.g);
    check_close(sprintf('H = %d m: peak load factor [g]', H), max(dn), max(exact), 5e-3);
    check_close(sprintf('H = %d m: largest error at any time [g]', H), ...
        max(abs(dn - exact)), 0, 5e-3);
end
dn = run_heave(107, 0);
check_close('no gust, no load [g]', max(abs(dn)), 0, 1e-9);
% Lift lag: heave_lag.slx, and Pratt's formula at the gust length it was
% made for, H = 12.5 average chords
H = 12.5*p.S/p.span;
[dn, ~, Uds] = run_heave(H, 1, 'heave_lag');
check_close('Pratt load factor, H = 90 m [g]', pratt(p, a, Uds), 0.647, 2e-3);
check_close('lift lag, H = 90 m: peak load factor [g]', max(dn), 0.664, 3e-3);
check_close('lift lag against Pratt [g]', max(dn), pratt(p, a, Uds), 0.05);
dn = run_heave(9, 1, 'heave_lag');
check_close('lift lag, H = 9 m: peak load factor [g]', max(dn), 0.2915, 1e-2);
end

function step4   % Free root: modes with the fuselage able to move up and down
p = wing_params();
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
[f, Phi, ~, M] = free_modes(p);
w = Phi(1:3:end, 1);  phi = Phi(2:3:end, 1);  theta = Phi(3:3:end, 1);
check_close('mass at the root, half fuselage [kg]', ...
    M(1,1) - first_mass(p), 1.0924e5, 1e-3);
check_close('mode 1: frequency [Hz]', f(1), 0, 1e-9);
check_close('mode 1: root and tip move the same, tip/root', w(end)/w(1), 1, 1e-5);
check_close('mode 1: no bending or twist', ...
    max(abs([phi; theta]))/abs(w(1)), 0, 1e-5);
check_close('mode 1: gives half the aircraft mass [kg]', 1/w(1)^2, p.mtow/2, 1e-5);
check_close('mode 2: first bending [Hz]', f(2), 1.872, 1e-3);
check_close('mode 3 [Hz]', f(3), 4.085, 1e-3);
% A huge fuselage cannot move, so the wing is clamped again, as in M1
f = free_modes(p, 1e12);
check_close('huge fuselage: M1 clamped frequency [Hz]', f(2), 1.746, 1e-3);
end

function step5   % Flexible wing in a gust. Part A: the matrices
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
S = gust_matrices(p, a);
[~, Phi, ~, M, x] = free_modes(p);
tau = p.mtow*a.V / (a.q*p.S*a.cla);
check_close('mode 1: lift for 1 rad on one wing [N]', ...
    sum(S.G(1,:))/S.Phi(1,1), a.q*a.cla*p.S/2, 1e-3);
check_close('mode 1: rising makes no change of angle', ...
    max(abs(S.Aq(:,1))), 0, 1e-6);
check_close('mode 1: rising is slowed at 1/tau, as in Step 3', ...
    S.Ad(1,1), -1/tau, 1e-3);
check_close('mode 1: rising bends nothing at the root', ...
    abs(S.R(2,1))/max(abs(S.R(2,:))), 0, 1e-6);
% Root bending in mode 2, from mass x acceleration along the wing instead
F = (2*pi*S.f(2))^2 * M * Phi(:,2);
check_close('mode 2: root bending, two ways', ...
    S.R(2,2), x'*F(1:3:end) + sum(F(2:3:end)), 1e-3);
check_close('mode 2: bending up lowers its own push', ...
    S.Aq(2,2), -50.475, 5e-3);

% Part B: flex_gust.slx
r = run_flex(60, struct('scale', 0));
check_close('no gust, no load [N m]', max(abs(r.M)), 0, 1e-6);
% Very stiff wing, hit all at once: it must act like the Step 3 model
H = 12.5*p.S/p.span;
r = run_flex(H, struct('stiff', 100, 'delay', 0, 'nm', 5));
check_close('very stiff wing: Step 3 load factor, H = 90 m [g]', ...
    max(r.dn), max(run_heave(H, 1, 'heave_lag')), 5e-3);
% The real wing, against a separate solution without Simulink
r = run_flex(60);
check_close('H = 60 m: peak extra root bending [N m]', max(r.M), 12.00e6, 3e-3);
check_close('H = 60 m: peak extra root shear [N]', max(r.V), 0.607e6, 5e-3);
check_close('H = 60 m: peak extra load factor [g]', max(r.dn), 0.631, 3e-3);
end

function m = first_mass(p)
[~, M] = assemble_wing(p);  m = M(1,1);
end
