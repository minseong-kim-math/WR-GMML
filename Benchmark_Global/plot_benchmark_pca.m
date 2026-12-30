% Plots the benchmark data in 2-D using PCA, before and after the GMML
% transformation.
% Input  : data/Benchmark/*_split_1.mat
% Output : results/figures/Benchmark/*_four_methods.png (about split_1 Datasets)
clear; clc;

%% 1. Folders and settings (same settings as run_benchmark_global.m)
project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Benchmark');
figure_folder = fullfile(project_folder, 'results', 'figures', 'Benchmark');

data_keys = {'wine', 'vehicle', 'australian', 'iris', 'breast-cancer', 'segment'};
data_names = {'Wine', 'Vehicle', 'Australian', 'Iris', 'Breast-Cancer', 'Segment'};
method_names = {'Original data', 'Basic-GMML', 'R-GMML', 'WR-GMML'};

params.pair_factor = 40;
params.mu = 0.1;
params.threshold = 1e-9;
params.k = 5;
params.num_folds = 5;
basic_params = params;
basic_params.mu = 0;         % Basic-GMML uses no regularization.

for d = 1:length(data_keys)
    %% 2. Learn four distance matrices
    data = load(fullfile(data_folder, sprintf('%s_split_1.mat', data_keys{d})));
    X_train = data.X_train;
    y_train = data.y_train(:);
    labels = [y_train; data.y_test(:)];
    seed = 2000000 + 10000*d + 100;

    metrics = cell(1, 4);
    metrics{1} = eye(size(X_train, 2));
    if ~strcmp(data_keys{d}, 'segment')   % Basic-GMML cannot be computed on Segment.
        rng(seed + 900000, 'twister');
        metrics{2} = fit_gmml(X_train, y_train, 0.5, basic_params);
    end
    rng(seed + 900000, 'twister');
    metrics{3} = fit_gmml(X_train, y_train, 0.5, params);
    metrics{4} = choose_t(X_train, y_train, params, seed);

    %% 3. Plot the four panels
    fig = figure('Color', 'w', 'Position', [100 100 1100 800]);
    layout = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    for m = 1:4
        ax = nexttile(layout);
        if isempty(metrics{m})
            text(ax, 0.5, 0.5, 'N/A', 'FontSize', 20, 'Color', 'r', ...
                'FontWeight', 'bold', 'HorizontalAlignment', 'center');
            axis(ax, 'off');
        else
            % Compute the PCA axes from the training data and use the same axes for the test data.
            A_half = real(sqrtm(metrics{m}));
            Z_train = X_train * A_half;
            Z_test = data.X_test * A_half;
            center = mean(Z_train);
            [~, S, V] = svd(Z_train - center, 'econ');
            scores = ([Z_train; Z_test] - center) * V(:, 1:2);
            explained = 100 * diag(S).^2 / sum(diag(S).^2);

            gscatter(ax, scores(:, 1), scores(:, 2), labels);
            legend(ax, 'off');
            grid(ax, 'on');
            box(ax, 'on');
            xlabel(ax, sprintf('PC1 (%.1f%%)', explained(1)));
            ylabel(ax, sprintf('PC2 (%.1f%%)', explained(2)));
        end
        title(ax, method_names{m}, 'FontSize', 15, 'FontWeight', 'bold');
    end
    title(layout, data_names{d}, 'FontSize', 18, 'FontWeight', 'bold');

    file = fullfile(figure_folder, [data_keys{d}, '_four_methods.png']);
    exportgraphics(fig, file, 'Resolution', 300);
    close(fig);
    fprintf('Saved %s\n', file);
end
