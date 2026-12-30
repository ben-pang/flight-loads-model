function n = manoeuvre_n(p, a, CLmax)
%MANOEUVRE_N Load factor of the pull-up: 2.5, or less if the wing stalls first.
% p.mtow is the mass in this flight condition.

% highest load factor before stall
nStall = CLmax * a.q * p.S / (p.mtow * a.g);

% the smaller of 2.5 and nStall
n = min(2.5, nStall);
end
