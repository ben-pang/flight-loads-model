/%RUN_M3 Peak root loads for every gust length, and the worst one.
% First: addpath matlab/m1 matlab/m2 matlab/m3 simulink
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;

H = [9 20 30 40 50 60 70 80 90 107];    % gust lengths [m]
n = numel(H);
peakM = NaN(1, n);  peakN = NaN(1, n);
runs = cell(1, n);                      % keeps every run for the plot
for i = 1:n
    r = run_flex(H(i));
    runs{i} = r;
    %largest extra root bending and largest extra load factor of this run
    peakM(i) = max(r.M);
    peakN(i) = max(r.dn);
end

% the worst gust for root bending
[worstM, iWorst] = max(peakM);
worstH = H(iWorst);

% root bending in steady level flight, on the flexible wing. The gust
% loads come ON TOP of this. a1 is the 1 g flight condition; get the
% loads as in run_m2 and cut at the root only, x = 0.
a1 = a;  a1.n = 1;  a1.CL = a.CL/a.n;
[xf, f, tq] = flex_wing(p, a1);
[~, M1g] = cut_loads(0, xf, f, tq);

% total root bending in the worst gust [N m]
Mgust = M1g + worstM;

% The 2.5 g pull-up from Milestone 2 (given)
[xf, f, tq] = flex_wing(p, a);
[~, Mpull] = cut_loads(0, xf, f, tq);

fprintf('Worst gust length            %6.0f m\n', worstH);
fprintf('Level flight, 1 g            %6.1f MN m\n', M1g/1e6);
fprintf('Worst gust adds              %6.1f MN m\n', worstM/1e6);
fprintf('Total in the gust            %6.1f MN m\n', Mgust/1e6);
fprintf('2.5 g pull-up, Milestone 2   %6.1f MN m\n', Mpull/1e6);

% Plots (given)
fig = figure('Color', 'w', 'Position', [100 100 800 800]);
subplot(2, 1, 1);  hold on;  grid on;  box on;
pick = [1 6 10];  col = [0.45 0.45 0.45; 0.00 0.35 0.70; 0.85 0.45 0.10];
sty = {':', '-', '--'};
for j = 1:3
    r = runs{pick(j)};
    plot(r.t, r.M/1e6, sty{j}, 'Color', col(j,:), 'LineWidth', 1.6);
end
legend('H = 9 m', 'H = 60 m', 'H = 107 m');  xlim([0 2.5]);
xlabel('Time [s]');  ylabel('Extra root bending [MN m]');
title('1-cos gust, illustrative A350-1000 class wing');
subplot(2, 1, 2);
plot(H, peakM/1e6, '-o', 'Color', col(2,:), 'LineWidth', 1.6);  grid on;
xlabel('Gust length H [m]');  ylabel('Peak extra root bending [MN m]');
ylim([0 14]);

folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'results');
drawnow;  pause(2);
print(fig, fullfile(folder, 'm3_gust.png'), '-dpng', '-r150');