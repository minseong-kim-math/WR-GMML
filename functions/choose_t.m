function [A, best_t] = choose_t(X, y, params, seed)
% Selects t by cross-validation on the training data and learns the
% GMML matrix.
%
% Input
%   X, y   : training data and labels
%   params : settings for fit_gmml, k (number of neighbors),
%            num_folds (number of cross-validation folds)
%   seed   : random seed (the same seed gives the same result)
% Output
%   A      : final GMML distance matrix learned with best_t
%   best_t : t with the highest cross-validation accuracy
% adapted from the GMML code of Zadeh et al. (2016).

% 1. Split the training data into folds while preserving class proportions.
rng(seed + 11, 'twister');
fold = zeros(size(y));
classes = unique(y);
for c = 1:length(classes)
    rows = find(y == classes(c));
    rows = rows(randperm(length(rows)));
    fold(rows) = mod(0:length(rows)-1, params.num_folds) + 1;
end

% 2. Search for t on a coarse grid.
coarse_t = 0.1:0.2:0.9; 
accuracy = cv_accuracy(X, y, coarse_t, fold, params, seed);
[~, best] = max(accuracy); % best = index of highest accuracy

% 3. Search again around the selected value with a step of 0.02.
if best == 1
    fine_t = [0:0.02:0.24, 0.00001, 0.001];
elseif best == length(coarse_t)
    fine_t = [0.76:0.02:1, 0.995, 0.9999];
else
    fine_t = coarse_t(best)-0.14 : 0.02 : coarse_t(best)+0.14;
end
fine_t = sort(fine_t);
accuracy = cv_accuracy(X, y, fine_t, fold, params, seed);
[~, best] = max(accuracy); 
best_t = fine_t(best); 

% 4. Learn the matrix from all training data using the selected t.
rng(seed + 900000, 'twister');
A = fit_gmml(X, y, best_t, params);
end


function accuracy = cv_accuracy(X, y, t_values, fold, params, seed)
% Computes the cross-validation accuracy for each t in t_values.
accuracy = zeros(size(t_values));
for i = 1:length(t_values)
    prediction = zeros(size(y));
    for f = 1:params.num_folds
        test = (fold == f);
        train = ~test;
        rng(seed + 1000 + f, 'twister');   % Use the same pairs for every t.
        A = fit_gmml(X(train, :), y(train), t_values(i), params);
        prediction(test) = knn_predict(X(train, :), y(train), X(test, :), A, params.k);
    end
    accuracy(i) = mean(prediction == y);
end
end
