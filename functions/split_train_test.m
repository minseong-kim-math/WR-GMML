function train = split_train_test(y, train_ratio, seed)
% Randomly selects training data while preserving class proportions.
%
% Input
%   y           : labels (column vector)
%   train_ratio : fraction of data used for training, e.g. 0.70
%   seed        : random seed
% Output
%   train       : true for training data, false for test data (column vector)

rng(seed, 'twister');
train = false(size(y));
classes = unique(y);
for c = 1:length(classes)
    rows = find(y == classes(c));
    rows = rows(randperm(length(rows)));
    num_train = floor(train_ratio * length(rows));
    train(rows(1:num_train)) = true;
end
end
