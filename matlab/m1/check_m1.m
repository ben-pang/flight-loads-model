function check_m1(step)
%CHECK_M1 Milestone 1 checks. check_m1(0) to check_m1(6), or check_m1 for all.
% Derive each target on paper before running the step.
if nargin < 1, step = 0:6; end
steps = {@step0, @step1, @step2, @step3, @step4, @step5, @step6};
for k = step
    fprintf('\nStep %d\n', k);
    try
        steps{k+1}();
    catch err
        fprintf('FAIL  stopped: %s\n', err.message);
    end
end
end

function step0   % Box sizing
p = wing_params();
[EI0, M] = size_box(p);
check_close('root bending moment at 2.5 g [N m]', M, 4.98055e7, 5e-3);
check_close('root bending stiffness [N m^2]', EI0, 1.19046e10, 5e-3);
check_close('rounded value used in wing_params', EI0, p.EI0, 2e-2);
end

function step1   % One element
[Ke, Me] = beam_element(3, 5, 7, 0.2, 0.9, 2);
heave = [1 0 0 1 0 0]';  roll = [0 1 0 2 1 0]';  pitch = [0 0 1 0 0 1]';
check_close('stiffness: rigid heave force', norm(Ke*heave), 0, 1e-12);
check_close('stiffness: rigid rotation force', norm(Ke*roll), 0, 1e-12);
check_close('stiffness: rigid pitch force', norm(Ke*pitch), 0, 1e-12);
Kr = Ke([4 5 6],[4 5 6]);
u  = Kr \ [1 0 0]';
check_close('cantilever tip deflection h^3/(3EI)', u(1), 2^3/(3*3), 1e-10);
u  = Kr \ [0 0 1]';
check_close('cantilever tip twist h/GJ', u(3), 2/5, 1e-10);
check_close('mass: heave', heave'*Me*heave, 7*2, 1e-12);
check_close('mass: rotation about node 1, m h^3/3', roll'*Me*roll, 7*2^3/3, 1e-12);
check_close('mass: pitch, Iea h', pitch'*Me*pitch, (0.9 + 7*0.2^2)*2, 1e-12);
check_close('mass: heave-pitch, -m e h', heave'*Me*pitch, -7*0.2*2, 1e-12);
check_close('mass: rotation-pitch, -m e h^2/2', roll'*Me*pitch, -7*0.2*2^2/2, 1e-12);
end

function step2   % Uniform beam, static
p = uniform_wing();
[d, th] = tip_response(p);
check_close('tip deflection P L^3/(3 EI) [m]', d, 0.0154045, 1e-4);
check_close('tip twist T L/GJ [rad]', th, 6.35573e-5, 1e-4);
end

function step3   % Uniform beam, modes, no c.g. offset
p = uniform_wing();
f = clamped_modes(p);
target = [1.2596 5.0786 7.8935 15.2357 22.1021];
label  = {'bending 1','torsion 1','bending 2','torsion 2','bending 3'};
for i = 1:5
    check_close([label{i} ' [Hz]'], f(i), target(i), 1e-3);
end
end

function step4   % Tapered wing
p = wing_params();
p.N = 80;   % the sharp taper needs a finer mesh for tip twist
[d, th] = tip_response(p);
check_close('tip deflection [m]', d, 0.0770224, 2e-3);
check_close('tip twist [rad]', th, 3.28379e-3, 3e-3);
[~, M] = assemble_wing(p);
check_close('structural mass [kg]', heave_mass(M), 17653.7, 1e-3);
f80 = clamped_modes(p);  p.N = 40;  f40 = clamped_modes(p);
for i = 1:5
    check_close(sprintf('mode %d: 40 against 80 elements [Hz]', i), f40(i), f80(i), 3e-3);
end
end

function step5   % Point masses
p = uniform_wing();
p.eng.mass = p.m0*p.L;  p.eng.eta = 1;  p.eng.e = 0;
f = clamped_modes(p);
check_close('tip mass = beam mass, first mode [Hz]', f(1), 0.557879, 1e-3);
p = loaded_wing();
[~, M] = assemble_wing(p);
check_close('total mass [kg]', heave_mass(M), 51761.7, 1e-3);
n = size(M,1)/3;
heave = repmat([1 0 0]', n, 1);  pitch = repmat([0 0 1]', n, 1);
check_close('heave-pitch moment, engine only [kg m]', ...
            engine_only(p, heave, pitch), 49500, 1e-9);
end

function step6   % Full wing: coupling and mode quality
p = loaded_wing();
[K, M] = assemble_wing(p);
free = 4:size(K,1);
[f, Phi] = solve_modes(K, M, free);
A = Phi'*M*Phi - eye(numel(free));
check_close('modes are mass-orthonormal', norm(A(1:10,1:10)), 0, 1e-8);
B = Phi'*K*Phi;
check_close('Phi''*K*Phi gives omega^2 for mode 1', B(1,1), (2*pi*f(1))^2, 1e-6);
x = K(free,free) \ (M(free,free) * repmat([1 0 0]', numel(free)/3, 1));
fR = sqrt((x'*K(free,free)*x)/(x'*M(free,free)*x))/(2*pi);
fprintf('      Rayleigh estimate %.4f Hz, FE mode 1 %.4f Hz\n', fR, f(1));
check_close('Rayleigh is never below mode 1 (1 = true)', double(fR >= f(1)*(1-1e-9)), 1, 0);
fprintf('      first five frequencies [Hz]: %s\n', sprintf('%.3f  ', f(1:5)));
end

% Helpers -------------------------------------------------------------------
function p = uniform_wing()
p = wing_params();
p.lambda = 1;  p.e_c = 0;
end

function p = loaded_wing()
p = wing_params();
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
end

function f = clamped_modes(p)
[K, M] = assemble_wing(p);
f = solve_modes(K, M, 4:size(K,1));
end

function [d, th] = tip_response(p)
K = assemble_wing(p);
n = size(K,1);  free = 4:n;
F = zeros(n,2);  F(n-2,1) = 1e4;  F(n,2) = 1e4;   % 10 kN up; 10 kN m nose-up
U = zeros(n,2);  U(free,:) = K(free,free) \ F(free,:);
d = U(n-2,1);  th = U(n,2);
end

function mt = heave_mass(M)
r = repmat([1 0 0]', size(M,1)/3, 1);
mt = r'*M*r;
end

function S = engine_only(p, heave, pitch)
[~, M1] = assemble_wing(p);
p.eng.mass = 0;
[~, M0] = assemble_wing(p);
S = heave'*(M1 - M0)*pitch;
end
