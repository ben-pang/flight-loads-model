%TIMING_STUDY When should the controller act, and how strongly?
% First: addpath matlab/m1 matlab/m2 matlab/m3 matlab/m4 simulink
warning('off', 'all');                  % hides the zero-delay warning
H = [30 60 107];                        % a short, a middle and a long gust [m]

% Part 1: timing, at strength K = 2
waits = 0:0.05:0.3;                     % [s]
M_off = NaN(1, 3);                      % controller off, one per gust
M_on  = NaN(numel(waits), 3);           % one row per wait, one column per gust
for j = 1:3
    r = run_gla(H(j));
    M_off(j) = max(r.M);
    for i = 1:numel(waits)
        % run gust H(j) with K = 2
        r = run_gla(H(j), struct('K', 2, 'wait', waits(i)));
        M_on(i, j) = max(r.M);
    end
end

% change against controller off, in percent. Negative is good.
change = (M_on - M_off) ./ M_off * 100;

fprintf('\nK = 2. Change in peak root bending [%%]\n');
fprintf('  wait [s]   H = 30 m   H = 60 m   H = 107 m\n');
fprintf('%9.2f %10.0f %10.0f %10.0f\n', [waits', change]');

% Part 2: strength, at the wait of 0.2 sec
best = 0.2;
K = 0:4;
fprintf('\nWait = %.2f s, H = 60 m\n', best);
fprintf('  K    bending    torque   aileron   fastest\n');
fprintf('      [MN m]    [MN m]     [deg]   [deg/s]\n');
for k = K
    r = run_gla(60, struct('K', k, 'wait', best));
    speed = max(abs(diff(r.delta)./diff(r.t)));
    fprintf('%3d %9.1f %9.2f %9.1f %9.0f\n', k, max(r.M)/1e6, ...
        max(abs(r.T))/1e6, max(abs(r.delta)), speed);
end
warning('on', 'all');
