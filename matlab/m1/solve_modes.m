function [f, Phi] = solve_modes(K, M, free)
%SOLVE_MODES Natural frequencies [Hz] and mass-normalised mode shapes.
% free lists the DOFs that can move. For a clamped root that is 4:size(K,1).
% Rows of Phi cover all DOFs, with zeros at the fixed ones.

Kf = K(free, free);
Mf = M(free, free);

% 1: Symmetrise
Kf = 0.5 * (Kf + Kf');
Mf = 0.5 * (Mf + Mf');

% Solve generalised eigenvalue problem Kf*X = Mf*X*D
[X, D] = eig(Kf, Mf);

% Extract eigenvalues, sort ascending, reorder eigenvectors
[omega2, idx] = sort(diag(D));
X = X(:,idx);

% Convert to natural frequencies
f = sqrt(omega2) / (2*pi);

% 2: scale each column so that X'*Mf*X = I.
for j = 1:size(X,2)
    modalMass = X(:,j)' * Mf * X(:,j);
    X(:,j) = X(:,j) / sqrt(modalMass);
end

Phi = zeros(size(K,1), numel(free));
Phi(free, :) = X;
end
