function prediction = knn_predict(X_train, y_train, X_test, A, k)
% Performs k-NN classification using the distance matrix A.
%
% Input
%   X_train, y_train : training data and labels
%   X_test           : test data
%   A                : distance matrix (identity gives the Euclidean distance)
%   k                : number of neighbors
% Output
%   prediction       : predicted labels for the test data by mahalanobis distance induced by A (column vector)
% adapted from the GMML code of Zadeh et al. (2016).

% After transforming the data by A^(1/2), the Euclidean distance equals
% the mahalanobis distance induced by A.
Z_train = X_train * sqrtm(A);
Z_test = X_test * sqrtm(A);

% distance(i, j) is the squared distance between training point i and
% test point j.
n_train = size(Z_train, 1);
n_test = size(Z_test, 1);
D = zeros(n_train, n_test);

for i = 1:n_train
    for j = 1:n_test
        % Squared distance between training point i and test point j
        difference = Z_train(i, :) - Z_test(j, :); 
        D(i, j) = sum(difference.^2);
    end
end
[~, order] = sort(D);

prediction = zeros(size(X_test, 1), 1);
for j = 1:size(X_test, 1)
    neighbors = order(1:k, j);
    prediction(j) = mode(y_train(neighbors));   % Choose the most frequent label among the k nearest neighbors. If same, choose smaller label.
end
end
