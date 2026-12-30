% Computes the accuracy of global GMML and the baseline methods on six
% benchmark datasets.
% Input  : data/Benchmark/*_split_*.mat
% Output : results/tables/benchmark_global_results.csv
clear; clc;

%% 1. Folders and settings
project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Benchmark');
table_folder = fullfile(project_folder, 'results', 'tables');

data_keys = {'wine', 'vehicle', 'australian', 'iris', 'breast-cancer', 'segment'};
data_names = {'Wine', 'Vehicle', 'Australian', 'Iris', 'Breast-Cancer', 'Segment'};
method_names = {'Basic-GMML', 'R-GMML', 'WR-GMML', 'Euclidean', 'Logistic Regression'};

params.pair_factor = 40;     % number of pairs = pair_factor * c * (c - 1), c: number of classes
params.mu = 0.1;             % regularization strength
params.threshold = 1e-9;     % regularize if rcond is below this value
params.k = 5;                % k in k-NN
params.num_folds = 5;        % number of cross-validation folds for selecting t

%% 2. Train and evaluate on each dataset and split
accuracy = NaN(5, 3, 6);     % methods x splits x datasets
t = NaN(5, 3, 6);
for d = 1:length(data_keys)
    % Basic-GMML cannot be computed on Segment because S is not invertible.
    use_basic = ~strcmp(data_keys{d}, 'segment');
    for split = 1:3
        data = load(fullfile(data_folder, sprintf('%s_split_%d.mat', data_keys{d}, split)));
        seed = 2000000 + 10000*d + 100*split;
        [accuracy(:, split, d), t(:, split, d)] = ...
            compare_global_methods(data, params, seed, use_basic);
    end
    fprintf('%s done\n', data_names{d});
end

%% 3. Save the table
results = make_result_table(data_names, method_names, accuracy, t);
disp(results);
writetable(results, fullfile(table_folder, 'benchmark_global_results.csv'));
