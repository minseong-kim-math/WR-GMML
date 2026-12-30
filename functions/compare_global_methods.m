function [accuracy, t] = compare_global_methods(data, params, seed, use_basic)
% Computes the test accuracy of five methods on one split.
% Order: Basic-GMML, R-GMML, WR-GMML, Euclidean, Logistic Regression
%
% Input
%   data      : struct containing X_train, y_train, X_test, and y_test
%   params    : experiment settings (pair_factor, mu, threshold, k,
%               num_folds)
%   seed      : random seed
%   use_basic : if false, Basic-GMML is skipped (its result is NaN)
% Output
%   accuracy  : accuracy of the five methods (%), 5 x 1
%   t         : t used by each of the five methods, 5 x 1
%               (NaN for methods without t)

X_train = data.X_train;
y_train = data.y_train(:);
X_test = data.X_test;
y_test = data.y_test(:);
accuracy = NaN(5, 1); % column
t = NaN(5, 1);

% 1. Basic-GMML: no regularization (mu = 0), t = 0.5
if use_basic
    basic_params = params;
    basic_params.mu = 0;
    rng(seed + 900000, 'twister');
    A = fit_gmml(X_train, y_train, 0.5, basic_params);
    prediction = knn_predict(X_train, y_train, X_test, A, params.k);
    accuracy(1) = 100 * mean(prediction == y_test);
    t(1) = 0.5;
end

% 2. R-GMML: t = 0.5
rng(seed + 900000, 'twister');
A = fit_gmml(X_train, y_train, 0.5, params);
prediction = knn_predict(X_train, y_train, X_test, A, params.k);
accuracy(2) = 100 * mean(prediction == y_test);
t(2) = 0.5;

% 3. WR-GMML: t is selected by cross-validation
[A, t(3)] = choose_t(X_train, y_train, params, seed);
prediction = knn_predict(X_train, y_train, X_test, A, params.k);
accuracy(3) = 100 * mean(prediction == y_test);

% 4. Euclidean: A = I
A = eye(size(X_train, 2));
prediction = knn_predict(X_train, y_train, X_test, A, params.k);
accuracy(4) = 100 * mean(prediction == y_test);

% 5. Logistic Regression
rng(seed, 'twister');
prediction = logistic_predict(X_train, y_train, X_test);
accuracy(5) = 100 * mean(prediction == y_test);
end
