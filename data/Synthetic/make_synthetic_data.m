% Generates five synthetic datasets and splits each into 70% training and
% 30% test data three times.
% The split files already exist, so this script usually does not need to be
% run. Running it overwrites them.
%
% Input  : none
% Output : data/Synthetic/shared_*_split_1.mat ~ shared_*_split_3.mat
clear; clc;

data_folder = fileparts(mfilename('fullpath')); % data -> Synthetic
addpath(fullfile(data_folder, '..', '..', 'functions'));
data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};
data_seeds = [93010, 93010, 93010, 95010, 93010];
split_seeds = [94010, 94011, 94012;    % Each row holds the three splits of one dataset.
               94020, 94021, 94022;
               94030, 94031, 94032;
               96010, 96011, 96012;
               94050, 94051, 94052];

for d = 1:length(data_keys)
    [X, y] = make_points(data_keys{d}, 80, data_seeds(d));
    for split = 1:3
        train = split_train_test(y, 0.70, split_seeds(d, split));
        X_train = X(train, :);
        y_train = y(train);
        X_test = X(~train, :);
        y_test = y(~train);
        file = fullfile(data_folder, sprintf('shared_%s_split_%d.mat', data_keys{d}, split));
        save(file, 'X_train', 'y_train', 'X_test', 'y_test');
    end
end

fprintf('Done.\n');

function [X, y] = make_points(name, N, seed)
% Generate N points per class. Each row of X is one point, and y is 1 or 2.
rng(seed, 'twister');

switch name
    case 'rings'            % Two circles with different radii
        angle1 = 2*pi*rand(1, N);
        angle2 = 2*pi*rand(1, N);
        radius1 = 1.00 + 0.025*randn(1, N);
        radius2 = 1.18 + 0.025*randn(1, N);
        X1 = [radius1 .* cos(angle1); radius1 .* sin(angle1)];
        X2 = [radius2 .* cos(angle2); radius2 .* sin(angle2)];

    case 'sine'             % Two sine curves separated vertically
        u1 = -3 + 6*rand(1, N);
        u2 = -3 + 6*rand(1, N);
        X1 = [u1; 1.4*sin(1.7*u1) - 0.14 + 0.035*randn(1, N)];
        X2 = [u2; 1.4*sin(1.7*u2) + 0.14 + 0.035*randn(1, N)];

    case 'original_helix'   % Two irregular spirals
        u1 = 4*pi*rand(1, N);
        u2 = 4*pi*rand(1, N);
        X1 = [cos(u1); sin(u1); u1/(2*pi) + 0.6*sin(2*u1)];
        X2 = [cos(u2); sin(u2); u2/(2*pi) + 0.6*sin(2*u2) + 1];
        X1 = X1 + 0.04*randn(size(X1));
        X2 = X2 + 0.04*randn(size(X2));

    case 'regular_helix'    % Two regular spirals with different radii
        angle = (0:N-1) * (4*pi/N);
        u1 = angle + 0.018*randn(1, N);
        u2 = angle + 0.018*randn(1, N);
        X1 = [0.85*cos(u1); 0.85*sin(u1); 0.20*u1];
        X2 = [1.15*cos(u2); 1.15*sin(u2); 0.20*u2];
        X1 = X1 + 0.018*randn(size(X1));
        X2 = X2 + 0.018*randn(size(X2));

    case 'l_symmetric'      % L shape where a horizontal arm and a vertical arm meet
        half = N / 2;
        gap = 0.04;
        noise = 0.018;
        xh1 = linspace(-1.60 - gap, -gap, half) + noise*randn(1, half);
        yh1 = -gap + noise*randn(1, half);
        xv1 = -gap + noise*randn(1, half);
        yv1 = linspace(-gap, 1.40 - gap, half) + noise*randn(1, half);
        xh2 = linspace(-1.60 + gap, gap, half) + noise*randn(1, half);
        yh2 = gap + noise*randn(1, half);
        xv2 = gap + noise*randn(1, half);
        yv2 = linspace(gap, 1.40 + gap, half) + noise*randn(1, half);
        X1 = [xh1, xv1; yh1, yv1];
        X2 = [xh2, xv2; yh2, yv2];
end

% Combine the two classes and shuffle the order.
X = [X1, X2]';        % 2N x 2 matrix
y = [ones(N, 1); 2*ones(N, 1)];
order = randperm(2*N);
X = X(order, :);
y = y(order);
end
