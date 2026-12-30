% Randomly splits each original benchmark dataset into 70% training and
% 30% test data within each class, and repeats this three times.
% Input  : six original datasets, e.g. data/Benchmark/wine.mat
%          (X = data, y = labels)
% Output : data/Benchmark/*_split_1.mat ~ *_split_3.mat
clear; clc;

data_folder = fileparts(mfilename('fullpath'));
addpath(fullfile(data_folder, '..', '..', 'functions'));
data_keys = {'wine', 'vehicle', 'australian', 'iris', 'breast-cancer', 'segment'};
split_seeds = [94010, 94020, 94030];

for d = 1:length(data_keys)
    data = load(fullfile(data_folder, [data_keys{d}, '.mat']));
    X = data.X;
    y = data.y(:);
    for split = 1:3
        train = split_train_test(y, 0.70, split_seeds(split));
        X_train = X(train, :);
        y_train = y(train);
        X_test = X(~train, :);
        y_test = y(~train);
        file = fullfile(data_folder, sprintf('%s_split_%d.mat', data_keys{d}, split));
        save(file, 'X_train', 'y_train', 'X_test', 'y_test');
    end
end
