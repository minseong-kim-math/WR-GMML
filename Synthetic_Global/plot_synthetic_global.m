% % Plots the synthetic data transformed by global WR-GMML.  z = A^(1/2) x
%
% Input  : data/Synthetic/shared_*_split_*.mat
% Output : results/figures/Synthetic/*_global_wr_gmml*.png
clear; clc;

%% 1. Folders and settings (same settings as run_synthetic_global.m)
project_folder = fileparts(fileparts(mfilename('fullpath')));           % ... WR-GMML
addpath(genpath(fullfile(project_folder, 'functions')));               
data_folder = fullfile(project_folder, 'data', 'Synthetic');
figure_folder = fullfile(project_folder, 'results', 'figures', 'Synthetic');

data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};
splits = [3, 2, 3, 1, 2];    % Same splits as in the local GMML figures

params.pair_factor = 1000;
params.mu = 1e-6;
params.threshold = 1e-9;
params.k = 5;
params.num_folds = 5;

for d = 1:length(data_keys)
    %% 2. Train and transform
    split = splits(d);
    data = load(fullfile(data_folder, sprintf('shared_%s_split_%d.mat', data_keys{d}, split)));
    seed = 2000000 + 10000*d + 100*split;
    [A, best_t] = choose_t(data.X_train, data.y_train(:), params, seed);
    fprintf('%s split %d: t = %g\n', data_keys{d}, split, best_t);

    X = [data.X_train; data.X_test] - mean(data.X_train);
    labels = [data.y_train(:); data.y_test(:)];
    Z = X * sqrtm(A);

    %% 3. Save the figures
    name = fullfile(figure_folder, sprintf('%s_split%d_global_wr_gmml', data_keys{d}, split));
    if size(Z, 2) == 2
        span = max(abs(Z));
        draw_points(Z, labels, [0 0], span, 0.05*max(span), ...
            {'z_1', 'z_2'}, 'Global GMML', [name, '.png']);
    else
        % Align the helices with the original orientation (rotation only, so distances are unchanged).
        [U, ~, V] = svd(Z' * X);
        Z = Z * U * V';
        span = [max(abs(Z(:, 1))), max(max(abs(Z(:, 2:3))))];
        draw_points(Z(:, [1 2]), labels, [0 0], span, 0.05*max(span), ...
            {'z_1', 'z_2'}, 'Global GMML', [name, '_top_view.png']);
        draw_points(Z(:, [1 3]), labels, [0 0], span, 0.05*max(span), ...
            {'z_1', 'z_3'}, 'Global GMML', [name, '_side_view.png']);
    end
end
