function L = steady_loads(p, a, n, nodes)
%STEADY_LOADS Shear, bending, torque at each node in steady flight at n g.
% L is 3 x nodes [N, N m]. The wing is flexible.

% flight condition b: a copy of a, with load factor n and the lift
% coefficient that carries n times the weight
b = a;
b.n = n;
b.CL = n * p.mtow * a.g / a.q / p.S;

[xf, f, tq] = flex_wing(p, b);
x = linspace(0, p.L, p.N+1)';
[V, Mb, T] = cut_loads(x(nodes), xf, f, tq);
L = [V'; Mb'; T'];
end
