% PLOT_MODES First five mode shapes of the loaded wing
p = wing_params();
p.eng.mass  = p.eng.full;
p.fuel.mass = p.fuel.full;
[K, M, y] = assemble_wing(p);
[f, Phi]  = solve_modes(K, M, 4:size(K,1));
s = wing_properties(p, y);

figure('Position', [100 100 800 1000])
tiledlayout(5, 1)
for j = 1:5
    w     = Phi( 1:3:end , j);       % deflection at every node
    theta = Phi( 3:3:end , j);       % twist at every node
    edge  = theta .* s.c/2;          % edge movement caused by twist

    big = max(abs([w; edge]));       % scale so the largest value is 1
    nexttile
    plot(y, w/big, y, edge/big, '--', 'LineWidth', 1.5)
    yline(0, ':')
    title(sprintf('Mode %d: %.2f Hz', j, f(j)))
end
legend('Bending', 'Twist', 'Location', 'northwest')
xlabel('Distance along the wing [m]')
exportgraphics(gcf, 'results/m1_mode_shapes.png', 'Resolution', 200)