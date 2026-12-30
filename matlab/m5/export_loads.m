%EXPORT_LOADS Write every load case to results/raw/loads.csv for Python.
% First: addpath matlab/m1 matlab/m2 matlab/m3 matlab/m4 matlab/m5
CLmax = 1.4;                            % highest lift coefficient  ESTIMATE
H     = [9 20 30 45 60 75 90 107];      % gust lengths [m]
nodes = 1:4:37;                         % 0, 10, ... 90% of the wing
eta   = (nodes - 1)/40;
c = flight_conditions();  g = gust_params();

folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'results', 'raw');
if ~exist(folder, 'dir'), mkdir(folder); end
fid = fopen(fullfile(folder, 'loads.csv'), 'w');
fprintf(fid, ['case_id,kind,weight,mass_t,wing_fuel_t,speed_ms,n,gust_length_m,' ...
    'time_s,eta,shear_MN,bending_MNm,torque_MNm\n']);

for k = 1:numel(c)
    [p, a] = set_condition(c(k));
    id   = sprintf('%s%d', c(k).weight, c(k).V);
    info = sprintf('%s,%.1f,%.1f,%d', c(k).weight, c(k).mass/1e3, c(k).fuel/1e3, c(k).V);

    % Steady cases: level flight, pull-up and push-over
    level = steady_loads(p, a, 1, nodes);
    nUp   = manoeuvre_n(p, a, CLmax);
    up    = steady_loads(p, a, nUp, nodes);
    down  = steady_loads(p, a, -1, nodes);
    steady = {'level', 1, level; 'pull_up', nUp, up; 'push_over', -1, down};
    for i = 1:3
        head = sprintf('%s_%s,%s,%s,%.4f,,0', id, steady{i,1}, steady{i,1}, ...
            info, steady{i,2});
        fprintf(fid, [head ',%.2f,%.6f,%.6f,%.6f\n'], [eta; steady{i,3}/1e6]);
    end

    % Gusts, upward and downward. Loads kept every 0.01 s
    for h = H
        [extra, t] = fast_gust(p, a, g, h, nodes, 2);
        for sgn = [1 -1]
            % total load = level flight plus the extra from the gust. A
            % downward gust gives the same extra with the opposite sign.
            % extra is 3 x nodes x times; level is 3 x nodes.
            total = level + sgn * extra;

            if sgn > 0, name = 'gust_up'; else, name = 'gust_down'; end
            head = sprintf('%s_%s_%03d,%s,%s,,%d', id, name, h, name, info, h);
            for j = 1:10:numel(t)
                fprintf(fid, [head sprintf(',%.2f', t(j)) ',%.2f,%.6f,%.6f,%.6f\n'], ...
                    [eta; total(:,:,j)/1e6]);
            end
        end
    end
    fprintf('%s done\n', id);
end
fclose(fid);
