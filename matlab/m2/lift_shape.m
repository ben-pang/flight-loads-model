function l = lift_shape(p, eta)
%LIFT_SHAPE How the lift is spread along the wing, by Schrenk's method.
% eta is the span fraction: 0 at the centreline, 1 at the tip.
% l is an "effective chord" [m]. Lift per metre of span = q * CL * l.
% Schrenk: the real lift lies about halfway between the shape of the wing
% itself and an ellipse, so take the average of the two.

% the wing's own chord at eta [m]
chord = p.c0 * p.lambda + (1 - eta)*(1 - p.lambda)*p.c0;

% an ellipse with the same area as the wing [m].
% Its height at the centreline is 4*S/(pi*span).
% Towards the tip it falls as the square root of (1 - eta^2).
ellipse = 4*p.S / (pi*p.span) * sqrt(1 - eta.^2);

% the average of the two
l = (chord + ellipse)/2;
end
