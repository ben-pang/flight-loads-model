function check_m3(step)
%CHECK_M3 Milestone 3 checks. check_m3(1), check_m3(2), or check_m3 for all.
% First: addpath matlab/m1 matlab/m2 matlab/m3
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
