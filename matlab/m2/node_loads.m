function F = node_loads(x, xf, f, tq)
%NODE_LOADS Put a list of loads onto the beam's nodes, ready for K*u = F.
% Each load is shared between the two nodes either side of it. A load halfway
% between two nodes gives half to each. (Given: nothing to fill in.)
n = numel(x);
F = zeros(3*n, 1);                       % order at each node: w, phi, theta
for k = 1:numel(xf)
    i     = min(sum(x <= xf(k)), n-1);         % node just inboard of the load
    outer = (xf(k) - x(i)) / (x(i+1) - x(i));  % share for the outboard node
    share = [1 - outer, outer];
    for j = 0:1
        w  = 3*(i+j) - 2;
        th = 3*(i+j);
        F(w)  = F(w)  + share(j+1)*f(k);
        F(th) = F(th) + share(j+1)*tq(k);
    end
end
end
