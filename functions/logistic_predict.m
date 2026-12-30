function prediction = logistic_predict(X_train, y_train, X_test)
% Classifies the test data with logistic regression as a baseline
% (ridge, one-vs-all).
%
% Input
%   X_train, y_train : training data and labels
%   X_test           : test data
% Output
%   prediction       : predicted labels of the test data

% Standardize both datasets using the mean and standard deviation of
% the training data.

center = mean(X_train, 1);
scale = std(X_train, 0, 1);
scale(scale < 1e-12) = 1;   % Avoid division by zero for constant variables.
Z_train = (X_train - center) ./ scale;
Z_test = (X_test - center) ./ scale;

learner = templateLinear('Learner', 'logistic', 'Regularization', 'ridge');
model = fitcecoc(Z_train, y_train, 'Learners', learner, 'Coding', 'onevsall');
prediction = predict(model, Z_test);
end
