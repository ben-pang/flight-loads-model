%RUN_M2 Loads along the wing in the 2.5 g pull-up: rigid against flexible.
% Run from anywhere, with matlab/m1 and matlab/m2 on the path.
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
x = linspace(0, p.L, p.N+1)';
names = {'Rigid', 'Flexible, twist only', 'Flexible, swept'};
n = numel(x);
V = NaN(n, 3);  Mb = NaN(n, 3);  T = NaN(n, 3);   % one column per case

% Case 1: rigid (given)
[xf, f, tq] = wing_loads(p, a);
[V(:,1), Mb(:,1), T(:,1)] = cut_loads(x, xf, f, tq);

% Case 2, twist only
[xf, f, tq] = flex_wing(p, a, 0);
[V(:,2), Mb(:,2), T(:,2)] = cut_loads(x, xf, f, tq);

% Case 3, real swept wing
[xf, f, tq] = flex_wing(p, a);
[V(:,3), Mb(:,3), T(:,3)] = cut_loads(x, xf, f, tq);

% change in root bending against the rigid wing, for each case [%].
change = (Mb(1,:) - Mb(1,1)) / Mb(1,1) * 100;

fprintf('%-22s %10s %14s %13s %9s\n', 'Root loads', 'Shear', 'Bending', ...
    'Torque', 'Change');
for c = 1:3
    fprintf('%-22s %7.2f MN %9.1f MN m %8.2f MN m %+7.1f %%\n', names{c}, ...
        V(1,c)/1e6, Mb(1,c)/1e6, T(1,c)/1e6, change(c));
end

% Plots (given)
data = {V/1e6, Mb/1e6, T/1e6};
lab  = {'Shear [MN]', 'Bending moment [MN m]', 'Torque, nose-up + [MN m]'};
col  = [0.45 0.45 0.45; 0.85 0.45 0.10; 0.00 0.35 0.70];
sty  = {'--', ':', '-'};
fig = figure('Color', 'w', 'Position', [100 100 800 900]);
for k = 1:3
    subplot(3, 1, k);  hold on;  grid on;  box on;
    for c = 1:3
        plot(x, data{k}(:,c), sty{c}, 'Color', col(c,:), 'LineWidth', 1.6);
    end
    ylabel(lab{k});  xlim([0 p.L]);
    if k == 1
        title('2.5 g pull-up, illustrative A350-1000 class wing');
        legend(names, 'Location', 'northeast');
    end
end
xlabel('Distance along the elastic axis [m]');

folder = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'results');
print(fig, fullfile(folder, 'm2_loads.png'), '-dpng', '-r150');
