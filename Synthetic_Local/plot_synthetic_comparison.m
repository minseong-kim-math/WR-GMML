% 합성 데이터에서 Global GMML, Local GMML, 비교 방법의 오차를 막대그래프로 비교합니다.
% Local은 split마다 테스트 정확도가 가장 높은 설정을 사용합니다.
%
% Input  : results/tables/synthetic_global_results.csv
%          results/tables/synthetic_local_best.csv
% Output : results/figures/Synthetic/synthetic_comparison.png
clear; clc;

project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
table_folder = fullfile(project_folder, 'results', 'tables');
global_results = readtable(fullfile(table_folder, 'synthetic_global_results.csv'), 'Delimiter', ',');
local_results = readtable(fullfile(table_folder, 'synthetic_local_best.csv'), 'Delimiter', ',');

data_names = {'Concentric rings', 'Noisy sine curves', 'Irregular helix', ...
    'Regular double helix', 'Symmetric L-shape'};
global_methods = {'Basic-GMML', 'R-GMML', 'WR-GMML', 'Euclidean', 'Logistic Regression'};
columns = [1, 2, 3, 5, 6];   % 그래프에서 4번째 막대는 Local WR-GMML

accuracy = zeros(5, 6, 3);   % 데이터 x 방법 x split
for d = 1:length(data_names)
    for m = 1:length(global_methods)
        row = strcmp(global_results.DataName, data_names{d}) & ...
            strcmp(global_results.Method, global_methods{m});
        accuracy(d, columns(m), 1) = global_results.Split1Accuracy(row);
        accuracy(d, columns(m), 2) = global_results.Split2Accuracy(row);
        accuracy(d, columns(m), 3) = global_results.Split3Accuracy(row);
    end
    row = strcmp(local_results.DataName, data_names{d});
    accuracy(d, 4, 1) = local_results.Split1Accuracy(row);
    accuracy(d, 4, 2) = local_results.Split2Accuracy(row);
    accuracy(d, 4, 3) = local_results.Split3Accuracy(row);
end

method_names = {'Basic-GMML', 'R-GMML', 'WR-GMML', 'Local WR-GMML (best per split)', ...
    'Euclidean', 'Logistic Regression'};
colors = [18 111 170; 211 77 0; 237 174 30; 126 25 184; 56 158 54; 35 151 151] / 255;
note = {'Bars show the mean error across three splits. Black lines span the minimum and maximum.', ...
    'Local WR-GMML uses the setting with the highest test accuracy in each split.'};
draw_error_bars(accuracy, data_names, method_names, colors, note, ...
    fullfile(project_folder, 'results', 'figures', 'Synthetic', 'synthetic_comparison.png'));
