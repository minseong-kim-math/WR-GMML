% Local WR-GMML의 측지 거리를 MDS로 그립니다.
% 데이터마다 정확도가 가장 높은 설정 하나를 사용합니다.
%
% Input  : data/Synthetic/shared_*_split_*.mat
%          results/tables/synthetic_local_results.csv
% Output : results/figures/Synthetic/*_local_wr_gmml_mds*.png
clear; clc;

%% 1. 폴더와 설정 (run_synthetic_local.m과 같은 설정)
project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Synthetic');
figure_folder = fullfile(project_folder, 'results', 'figures', 'Synthetic');
results = readtable(fullfile(project_folder, 'results', 'tables', ...
    'synthetic_local_results.csv'), 'Delimiter', ',');

data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};
data_names = {'Concentric rings', 'Noisy sine curves', 'Irregular helix', ...
    'Regular double helix', 'Symmetric L-shape'};

min_per_class = 10;
params.pair_factor = 1000;
params.mu = 1e-6;
params.threshold = 1e-9;
params.k = 5;
params.num_folds = 5;

for d = 1:length(data_keys)
    %% 2. 정확도가 가장 높은 설정 찾기
    % 정확도가 같으면 계산 실패가 적은 것, 그다음 설정 번호가 작은 것을 고릅니다.
    rows = find(strcmp(results.DataName, data_names{d}));
    order = sortrows([-results.AccuracyPercent(rows), results.FailureCount(rows), ...
        results.Setting(rows), results.Split(rows), rows]);
    best = order(1, 5);
    split = results.Split(best);
    setting = results.Setting(best);
    fprintf('%s: split %d, setting %d, accuracy %.2f%%\n', data_names{d}, ...
        split, setting, results.AccuracyPercent(best));

    data = load(fullfile(data_folder, sprintf('shared_%s_split_%d.mat', data_keys{d}, split)));
    X = [data.X_train; data.X_test];
    labels = [data.y_train(:); data.y_test(:)];
    seed = 2000000 + 10000*d + 100*split;
    name = sprintf('%s_split%d_setting%d', data_keys{d}, split, setting);

    %% 3. 모든 점 사이의 측지 거리 D
    kmeans_seed = 95000 + 10*d + split - 1;
    [centers, metrics] = fit_local_gmml(data.X_train, data.y_train(:), ...
        results.NumCenters(best), results.StartLocalSize(best), ...
        min_per_class, params, kmeans_seed, seed);
    manifold = create_manifold(centers, metrics, results.Lambda(best));
    [D, num_failed] = geodesic_distances(X, X, manifold);
    fprintf('Failed pairs: %d\n', num_failed);

    % 다른 점을 거쳐 가는 길이 더 짧으면 그 길이를 사용합니다.
    D = min(D, D');
    D = distances(graph(D));

    %% 4. MDS로 2차원에 그리기
    [Z, stress] = run_mds(D, 2, seed);
    fprintf('2D stress: %.4f\n', stress);
    file = fullfile(figure_folder, [name, '_local_wr_gmml_mds']);
    draw_points(Z, labels, [0 0], max(abs(Z)), 0.028, ...
        {'MDS1', 'MDS2'}, 'Local GMML', [file, '.png']);

    %% 5. 나선은 3차원 MDS를 위와 옆에서 본 그림도 그리기
    if size(X, 2) == 3
        [Z, stress] = run_mds(D, 3, seed);
        fprintf('3D stress: %.4f\n', stress);

        % 방향을 원본과 맞춥니다 (회전만 하므로 거리는 그대로입니다).
        Z = Z - mean(Z);
        [U, ~, V] = svd(Z' * (X - mean(X)));
        Z = Z * U * V';
        span = [max(abs(Z(:, 1))), max(max(abs(Z(:, 2:3))))];
        draw_points(Z(:, [1 2]), labels, [0 0], span, 0.028, ...
            {'MDS1', 'MDS2'}, 'Local GMML', [file, '_top_view.png']);
        draw_points(Z(:, [1 3]), labels, [0 0], span, 0.028, ...
            {'MDS1', 'MDS3'}, 'Local GMML', [file, '_side_view.png']);
    end
end


function [Z, stress] = run_mds(D, dimension, seed)
% 거리 행렬 D를 가장 잘 보존하는 좌표 Z를 찾습니다. stress가 작을수록 좋습니다.
rng(seed, 'twister');
options = statset('MaxIter', 1000, 'TolFun', 1e-10);
[Z, stress] = mdscale(D, dimension, 'Criterion', 'metricstress', 'Options', options);

% 무작위 시작점 5개도 시도해 더 좋은 결과를 고릅니다.
[Z2, stress2] = mdscale(D, dimension, 'Criterion', 'metricstress', ...
    'Start', 'random', 'Replicates', 5, 'Options', options);
if stress2 < stress
    Z = Z2;
    stress = stress2;
end
end
