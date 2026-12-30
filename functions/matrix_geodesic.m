function G = matrix_geodesic(A, B, t)
% Computes the point at t on the geodesic joining two positive definite
% matrices A and B.  G = A #_t B
%
% Input
%   A, B : positive definite matrices
%   t    : value between 0 and 1
% Output
%   G    : A #_t B

% Method: B. Iannazzo, The geometric mean of two matrices from a
%   computational viewpoint, arXiv preprint arXiv:1201.0101, 2011.
% Code: adapted from the GMML code of Zadeh et al. (2016).

% Use the better-conditioned matrix as A for numerical stability.
if cond(A) > cond(B)  % cond(A) = Largest eigenvalue / Smallest eigenvalue
    temp = A;
    A = B;
    B = temp;
    t = 1 - t;
end

RA = chol(A);
RB = chol(B);
Z = RB / RA;
[U, V] = eig(Z' * Z);   % U V U' = inv(chol(A)) B inv(chol(A))
T = diag(diag(V) .^ (t/2)) * U' * RA;
G = T' * T; 
end
