function A = fit_gmml(X, y, t, params)
% Learns the GMML distance matrix A.  A = S^(-1) #_t D
%
% Input
%   X      : training data (rows = observations, columns = variables)
%   y      : training labels (column vector)
%   t      : value between 0 and 1 (0 gives S^(-1), 1 gives D)
%   params : pair_factor (controls the number of sampled pairs),
%            mu (regularization strength),
%            threshold (criterion for applying regularization)
% Output
%   A      : point at t on the geodesic between inv(S) and D
%
% adapted from the GMML code of Zadeh et al. (2016).

% 1. Randomly sample pairs of points.
n = size(X, 1);
num_classes = length(unique(y));
num_pairs = params.pair_factor * num_classes * (num_classes - 1);
first = randi(n, [num_pairs, 1]);
second = randi(n, [num_pairs, 1]);

% 2. Define S from same-class pairs and D from different-class pairs.
difference = X(first, :)' - X(second, :)';
same_class = (y(first) == y(second));
S = difference(:, same_class) * difference(:, same_class)';
D = difference(:, ~same_class) * difference(:, ~same_class)';

% 3. Add mu * I if S or D is ill-conditioned.
if rcond(S) < params.threshold || rcond(D) < params.threshold
    I = eye(size(X, 2));
    S = S + params.mu * I;
    D = D + params.mu * I;
end

% 4. Compute the matrix at t on the geodesic from S^(-1) to D.
A = real(matrix_geodesic(inv(S), D, t)); 
end
