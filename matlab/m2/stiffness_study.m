% How much the 2.5 g results depend on the estimated stiffness
p = wing_params();  a = aero_params(p);
p.fuel.mass = p.fuel.full;  p.eng.mass = p.eng.full;
[xf, f, tq] = wing_loads(p, a);
[~, Mrigid] = cut_loads(0, xf, f, tq);

for k = [0.75 1 1.5 2 4]
    q = p;
    q.EI0 = k * p.EI0;
    q.GJ0 = k * p.GJ0;
    [~, ~, ~, u, r] = flex_wing(q, a);
    fprintf('%.2f x: tip %.2f m, bending %+.1f %%\n', ...
        k, u(end-2), (r(end)/Mrigid - 1)*100);
end