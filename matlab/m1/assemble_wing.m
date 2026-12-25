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
    dof = 3*i-2:3*(i+1);
    K(dof, dof) = K(dof, dof) + Ke;
    M(dof, dof) = M(dof, dof) + Me;
end

if p.eng.mass > 0
    [~, idx] = min(abs(y - p.eng.eta*p.L));   % engine node
    iw = 3*idx-2;  it = 3*idx;
    M(iw, iw) = M(iw, iw) + p.eng.mass;
    M(iw, it) = M(iw, it) - p.eng.mass * p.eng.e;
    M(it, iw) = M(it, iw) - p.eng.mass * p.eng.e;
    M(it, it) = M(it, it) + (p.eng.Icg + p.eng.mass * p.eng.e^2);
end
end
