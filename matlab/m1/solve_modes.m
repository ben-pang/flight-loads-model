function [f, Phi] = solve_modes(K, M, free)
%SOLVE_MODES Natural frequencies [Hz] and mass-normalised mode shapes.
% free lists the DOFs that can move. For a clamped root that is 4:size(K,1).
% Rows of Phi cover all DOFs, with zeros at the fixed ones.

Kf = K(free, free);
Mf = M(free, free);

% TODO 1: solve Kf*x = omega^2*Mf*x with eig, sort ascending, convert to Hz.
%         Symmetrise first, (A+A')/2, so that eig returns real values.
f = NaN;
X = NaN(numel(free));

% TODO 2: scale each column so that X'*Mf*X = I.

Phi = zeros(size(K,1), numel(free));
Phi(free, :) = X;
end
