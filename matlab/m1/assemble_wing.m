function [K, M, y] = assemble_wing(p)
%ASSEMBLE_WING Global matrices with every DOF still free.
% Node i (i = 1 at the root) has DOFs 3*i-2 (w), 3*i-1 (phi), 3*i (theta).

y    = linspace(0, p.L, p.N+1)';
h    = p.L / p.N;
nDof = 3*(p.N+1);
K = zeros(nDof);  M = zeros(nDof);

s = wing_properties(p, y(1:end-1) + h/2);   % evaluated at element midpoints

for i = 1:p.N
    [Ke, Me] = beam_element(s.EI(i), s.GJ(i), s.m(i), s.e(i), s.Icg(i), h);
    dof = NaN;     % TODO 1: the 6 global DOFs of nodes i and i+1
    % TODO 2: add Ke and Me into K and M at dof
end

if p.eng.mass > 0
    [~, k] = min(abs(y - p.eng.eta*p.L));   % engine node
    iw = 3*k-2;  it = 3*k;
    % TODO 3: add the point mass. Same kinetic energy as the element,
    %         with p.eng.mass, p.eng.e and p.eng.Icg. Four entries of M change.
end
end
