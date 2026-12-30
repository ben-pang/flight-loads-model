%RUN_M4 Root loads for every gust length, with the controller off and on.
% First: addpath matlab/m1 matlab/m2 matlab/m3 matlab/m4 simulink
warning('off', 'all');                  % hides the zero-delay warning
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
H  = [9 20 30 40 50 60 70 80 90 107];   % gust lengths [m]
gla = struct('K', 2, 'wait', 0.2);      % findings from step 5
n = numel(H);
off = cell(1, n);  on = cell(1, n);     % keep every run for the plots
Moff = NaN(1, n);  Mon = NaN(1, n);     % peak extra bending [N m]
Voff = NaN(1, n);  Von = NaN(1, n);     % peak extra shear [N]
Toff = NaN(1, n);  Ton = NaN(1, n);     % largest extra torque, either way [N m]
for i = 1:n
    off{i} = run_gla(H(i));
    Moff(i) = max(off{i}.M);
    Voff(i) = max(off{i}.V);
    Toff(i) = max(abs(off{i}.T));
    on{i} = run_gla(H(i), gla);
    Mon(i) = max(on{i}.M);
    Von(i) = max(on{i}.V);
    Ton(i) = max(abs(on{i}.T));
end

% the worst case over all ten gusts, controller off and on. For each
% of M, V and T: the largest value in the list.
worstOff = [max(Moff) max(Voff) max(Toff)];
worstOn  = [max(Mon) max(Von) max(Ton)];

% change in percent, for all three at once
change = (worstOn - worstOff) ./ worstOff * 100;

% Level flight, as in run_m3 (given)
a1 = a;  a1.n = 1;  a1.CL = a.CL/a.n;
[xf, f, tq] = flex_wing(p, a1);
[~, M1g] = cut_loads(0, xf, f, tq);

names = {'Bending [MN m]', 'Shear [MN]', 'Torque [MN m]'};
fprintf('\nWorst extra root load over all gusts\n');
fprintf('%-16s %8s %8s %9s\n', '', 'Off', 'On', 'Change');
for k = 1:3
    fprintf('%-16s %8.2f %8.2f %+8.0f %%\n', names{k}, worstOff(k)/1e6, ...
        worstOn(k)/1e6, change(k));
end
fprintf('\nTotal root bending with level flight [MN m]\n');
fprintf('Controller on      %5.1f\nController failed  %5.1f\n', ...
    (M1g + worstOn(1))/1e6, (M1g + worstOff(1))/1e6);

% Plots (given)
fig = figure('Color', 'w', 'Position', [100 100 800 900]);
grey = [0.45 0.45 0.45];  blue = [0.00 0.35 0.70];
pick = [3 6];
for j = 1:2
    i = pick(j);
    subplot(3, 1, j);  hold on;  grid on;  box on;
    plot(off{i}.t, off{i}.M/1e6, '--', 'Color', grey, 'LineWidth', 1.6);
    plot(on{i}.t,  on{i}.M/1e6,  '-',  'Color', blue, 'LineWidth', 1.6);
    title(sprintf('Gust length H = %d m', H(i)));  xlim([0 2]);
    ylabel('Root bending [MN m]');
    if j == 1, legend('Controller off', 'Controller on'); end
end
xlabel('Time since the nose met the gust [s]');
subplot(3, 1, 3);  hold on;  grid on;  box on;
plot(H, Moff/1e6, '--o', 'Color', grey, 'LineWidth', 1.6);
plot(H, Mon/1e6,  '-o',  'Color', blue, 'LineWidth', 1.6);
xlabel('Gust length H [m]');  ylabel('Peak root bending [MN m]');  ylim([0 14]);
drawnow;  pause(2);
folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'results');
print(fig, fullfile(folder, 'm4_gla.png'), '-dpng', '-r150');
warning('on', 'all');
