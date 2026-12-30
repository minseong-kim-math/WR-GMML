% Computes the accuracy of global GMML and the baseline methods on five
% synthetic datasets.
% Input  : data/Synthetic/shared_*_split_*.mat
% Output : results/tables/synthetic_global_results.csv
clear; clc;

%% 1. Folders and settings
project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Synthetic');
table_folder = fullfile(project_folder, 'results', 'tables');

data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};
data_names = {'Concentric rings', 'Noisy sine curves', 'Irregular helix', ...
    'Regular double helix', 'Symmetric L-shape'};
method_names = {'Basic-GMML', 'R-GMML', 'WR-GMML', 'Euclidean', 'Logistic Regression'};

params.pair_factor = 1000;   % number of pairs = pair_factor * c * (c - 1), c: number of classes
params.mu = 1e-6;            % regularization strength
params.threshold = 1e-9;     % regularize if rcond is below this value
params.k = 5;                % k in k-NN
params.num_folds = 5;        % number of cross-validation folds for selecting t

%% 2. Train and evaluate on each dataset and split
accuracy = NaN(5, 3, 5);     % methods x splits x datasets
t = NaN(5, 3, 5);
for d = 1:length(data_keys)
    for split = 1:3
        data = load(fullfile(data_folder, sprintf('shared_%s_split_%d.mat', data_keys{d}, split)));
        seed = 2000000 + 10000*d + 100*split;
        [accuracy(:, split, d), t(:, split, d)] = ...
            compare_global_methods(data, params, seed, true);
    end
    fprintf('%s done\n', data_names{d});
end

%% 3. Save the table
results = make_result_table(data_names, method_names, accuracy, t);
disp(results);
writetable(results, fullfile(table_folder, 'synthetic_global_results.csv'));
