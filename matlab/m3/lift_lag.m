function L = lift_lag(p, V)
%LIFT_LAG Transfer functions for how slowly lift builds up. (Given.)
% Standard two-term fits, with time measured in half-chords travelled:
%   gust:   1 - 0.5*exp(-0.13*s) - 0.5*exp(-s)            (Kussner)
%   motion: 1 - 0.165*exp(-0.0455*s) - 0.335*exp(-0.3*s)  (Wagner)
c  = p.S/p.span;                  % average chord [m]
tc = c/(2*V);                     % time to fly half a chord [s]
T1 = tc/0.13;    T2 = tc/1;
L.gustNum = [0.5*(T1+T2), 1];
L.gustDen = [T1*T2, T1+T2, 1];
Ta = tc/0.0455;  Tb = tc/0.3;
L.moveNum = [0.5*Ta*Tb, 0.5*(Ta+Tb) + 0.165*Tb + 0.335*Ta, 1];
L.moveDen = [Ta*Tb, Ta+Tb, 1];
end
