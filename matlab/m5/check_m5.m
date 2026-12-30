function check_m5(step)
%CHECK_M5 Milestone 5 checks in MATLAB. check_m5(1), check_m5(2), or check_m5.
% First: addpath matlab/m1 matlab/m2 matlab/m3 matlab/m4 matlab/m5
if nargin < 1, step = 1:2; end
steps = {@step1, @step2};
for k = step
    fprintf('\nStep %d\n', k);
    try
        steps{k}();
    catch err
        fprintf('FAIL  stopped: %s\n', err.message);
    end
end
end

function step1   % Limits by hand
c = flight_conditions();
[p, a] = set_condition(c(1));                        % A, 130 m/s
check_close('A at 130 m/s: stalls before 2.5 g', manoeuvre_n(p, a, 1.4), 2.13, 2e-3);
[p, a] = set_condition(c(2));                        % A, 150 m/s
check_close('A at 150 m/s: full 2.5 g', manoeuvre_n(p, a, 1.4), 2.5, 1e-9);
[p, a] = set_condition(c(9));                        % C, 170 m/s
g = gust_params();
check_close('C at 170 m/s: sudden gust [g]', ...
    a.q*p.S*a.cla*g.Uref*g.Fg/a.V/(p.mtow*a.g), 1.256, 2e-3);
end

function step2   % Loads for any flight condition
c = flight_conditions();  g = gust_params();
[p, a] = set_condition(c(3));                        % A, 170 m/s: M2 and M3
L = steady_loads(p, a, 2.5, [1 21]);
check_close('A170 pull-up: M2 root bending [N m]', L(2,1), 42.67e6, 1e-3);
check_close('A170 pull-up: M2 root torque [N m]', L(3,1), 0.81e6, 5e-3);
L1 = steady_loads(p, a, 1, 1);
check_close('A170 level flight: M3 root bending [N m]', L1(2), 16.35e6, 2e-3);
X = fast_gust(p, a, g, 60, 1, 2);
check_close('A170 gust, H = 60 m: M3 root bending [N m]', max(X(2,1,:)), 12.00e6, 2e-3);
[p, a] = set_condition(c(5));                        % B, 150 m/s
L = steady_loads(p, a, 2.5, 1);
check_close('B150 pull-up: root bending [N m]', L(2), 46.82e6, 1e-3);
check_close('B150 pull-up: root shear [N]', L(1), 2.99e6, 3e-3);
end
