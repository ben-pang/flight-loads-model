function [L, t] = fast_gust(p, a, g, H, nodes, T)
%FAST_GUST Extra loads along the wing in a gust, without Simulink. (Given.)
% Same equations as flex_gust.slx. The model is linear, so each time step can
% be solved exactly with a matrix exponential, which is much faster.
% L  shear, bending, torque at each node [N, N m]: size 3 x nodes x times
nm = 20;
S = gust_matrices(p, a, nm);
[Fg, t] = gust_push(p, a, g, S, H, 1, T);
W = motion_lag(lift_lag(p, a.V), nm);
A = [zeros(nm), eye(nm), zeros(nm, 2*nm);
     W.D*S.Aq - S.K, W.D*S.Ad - S.D, W.C;
     W.B*S.Aq, W.B*S.Ad, W.A];
B = [zeros(nm); eye(nm); zeros(2*nm, nm)];
n = 4*nm;  dt = t(2) - t(1);
E = expm([A*dt, B*dt, zeros(n, nm); zeros(nm, n+nm), eye(nm); zeros(nm, n+2*nm)]);
Ad = E(1:n, 1:n);  G1 = E(1:n, n+1:n+nm);  G2 = E(1:n, n+nm+1:end);
X = zeros(n, numel(t));
for k = 1:numel(t)-1
    X(:,k+1) = Ad*X(:,k) + (G1 - G2)*Fg(k,:)' + G2*Fg(k+1,:)';
end

% Load just outboard of each node, from the bend and twist of that element
h = p.L/p.N;  s = wing_properties(p, ((1:p.N)' - 0.5)*h);
L = zeros(3, numel(nodes), numel(t));
for j = 1:numel(nodes)
    i  = nodes(j);
    ke = beam_element(s.EI(i), s.GJ(i), s.m(i), s.e(i), s.Icg(i), h);
    L(:,j,:) = -ke(1:3,:) * S.Phi(3*i-2:3*i+3, :) * X(1:nm, :);
end
end
