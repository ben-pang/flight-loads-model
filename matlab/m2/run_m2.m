%RUN_M2 Loads along the rigid wing in the 2.5 g pull-up, as numbers and plots.
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;

x = linspace(0, p.L, p.N+1)';
[xf, f, tq] = wing_loads(p, a);
[V, Mb, T]  = cut_loads(x, xf, f, tq);

fprintf('Root shear   %7.3f MN\n',   V(1)/1e6);
fprintf('Root bending %7.2f MN m\n', Mb(1)/1e6);
fprintf('Root torque  %7.2f MN m\n', T(1)/1e6);

data = {V/1e6, Mb/1e6, T/1e6};
name = {'Shear [MN]', 'Bending moment [MN m]', 'Torque, nose-up + [MN m]'};
figure;
for k = 1:3
    subplot(3, 1, k);
    plot(x, data{k}, '-o', 'MarkerSize', 3);  grid on;  ylabel(name{k});
end
xlabel('Distance along the elastic axis [m]');
