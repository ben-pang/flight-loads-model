function W = motion_lag(L, nm)
%MOTION_LAG Wagner's lift lag for nm signals at once, as matrices. (Given.)
n = L.moveNum/L.moveDen(1);  d = L.moveDen/L.moveDen(1);  D = n(1);
I = eye(nm);
W.A = kron(I, [-d(2) -d(3); 1 0]);
W.B = kron(I, [1; 0]);
W.C = kron(I, [n(2) - D*d(2), n(3) - D*d(3)]);
W.D = D*I;
end
