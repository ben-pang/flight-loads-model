function dn = pratt(p, a, Uds)
%PRATT Extra load factor from Pratt's gust formula [g].
c = p.S/p.span;                   % average chord [m]
rho = 1.225;                      % air density [kg/m^3]

% mass ratio mu [-] 
mu = 2 * p.mtow / (rho * p.S * c * a.cla);

% alleviation factor Kg [-]
Kg = 0.88 * mu / (5.3 + mu);

% Kg times the sudden-gust load factor[g]
dn = Kg * (Uds / a.V * a.q * a.cla * p.S / p.mtow / a.g);
end
