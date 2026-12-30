% Compares the errors of the five methods on the benchmark datasets using
% a bar chart.
% Input  : results/tables/benchmark_global_results.csv
% Output : results/figures/Benchmark/benchmark_comparison.png
clear; clc;

project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
results = readtable(fullfile(project_folder, 'results', 'tables', ...
    'benchmark_global_results.csv'), 'Delimiter', ',');

data_names = {'Wine', 'Vehicle', 'Australian', 'Iris', 'Breast-Cancer', 'Segment'};
method_names = {'Basic-GMML', 'R-GMML', 'WR-GMML', 'Euclidean', 'Logistic Regression'};

accuracy = NaN(6, 5, 3);     % Dataset x Method x Split
for d = 1:length(data_names)
    for m = 1:length(method_names)
        row = strcmp(results.DataName, data_names{d}) & strcmp(results.Method, method_names{m});
        accuracy(d, m, 1) = results.Split1Accuracy(row);
        accuracy(d, m, 2) = results.Split2Accuracy(row);
        accuracy(d, m, 3) = results.Split3Accuracy(row);
    end
end

colors = lines(5);   % MATLAB Base colors, 5x3 matrix
note = {'Bars show the mean error across three splits. Black lines span the minimum and maximum.'};
draw_error_bars(accuracy, data_names, method_names, colors, ...
    fullfile(project_folder, 'results', 'figures', 'Benchmark', 'benchmark_comparison.png'));
