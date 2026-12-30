% Plots the original data of the five synthetic datasets. The 3-D helices
% are shown in top and side views.

% Input  : data/Synthetic/shared_*_split_1.mat
% Output : results/figures/Synthetic/*_original*.png
clear; clc;

project_folder = fileparts(fileparts(mfilename('fullpath'))); 
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Synthetic');
figure_folder = fullfile(project_folder, 'results', 'figures', 'Synthetic');
data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};

for d = 1:length(data_keys)
    % All three splits contain the same data once training and test sets are combined.
    data = load(fullfile(data_folder, sprintf('shared_%s_split_1.mat', data_keys{d})));
    X = [data.X_train; data.X_test];
    labels = [data.y_train(:); data.y_test(:)];

    center = (min(X) + max(X)) / 2;
    half_span = (max(X) - min(X)) / 2;
    name = fullfile(figure_folder, [data_keys{d}, '_original']);

    if size(X, 2) == 2
        draw_points(X, labels, center, half_span, 0.05*max(half_span), ...
            {'x_1', 'x_2'}, 'Original', [name, '.png']);
    else
        % Use the same axis scale for both plots.
        span = [half_span(1), max(half_span(2:3))];
        draw_points(X(:, [1 2]), labels, center([1 2]), span, 0.05*max(span), ...
            {'x_1', 'x_2'}, 'Original', [name, '_top_view.png']);
        draw_points(X(:, [1 3]), labels, center([1 3]), span, 0.05*max(span), ...
            {'x_1', 'x_3'}, 'Original', [name, '_side_view.png']);
    end
end
