% 합성 데이터 5종에서 Local WR-GMML의 설정 24개를 모두 실험합니다.
% 데이터 5종 x split 3개 x 설정 24개 = 실험 360개
%
% Input  : data/Synthetic/shared_*_split_*.mat
% Output : results/tables/synthetic_local_results.csv  실험 360개의 결과
%          results/tables/synthetic_local_summary.csv  설정별 세 split 평균
%          results/tables/synthetic_local_best.csv     split별 가장 높은 정확도
clear; clc;

%% 1. 폴더와 설정
project_folder = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(fullfile(project_folder, 'functions')));
data_folder = fullfile(project_folder, 'data', 'Synthetic');
table_folder = fullfile(project_folder, 'results', 'tables');

data_keys = {'rings', 'sine', 'original_helix', 'regular_helix', 'l_symmetric'};
data_names = {'Concentric rings', 'Noisy sine curves', 'Irregular helix', ...
    'Regular double helix', 'Symmetric L-shape'};

center_list = [3, 5, 7];         % 지역의 수 K
lambda_list = [0.5, 1, 2, 4];    % 가중치 설정 lambda
size_list = [20, 30];            % 지역에서 처음 사용할 점의 수
min_per_class = 10;              % 지역마다 필요한 클래스별 최소 점의 수

params.pair_factor = 1000;       % Global 실험과 같은 설정
params.mu = 1e-6;
params.threshold = 1e-9;
params.k = 5;
params.num_folds = 5;

%% 2. 실험
results = struct();
row = 0;
for d = 1:length(data_keys)
    for split = 1:3
        data = load(fullfile(data_folder, sprintf('shared_%s_split_%d.mat', data_keys{d}, split)));
        y_train = data.y_train(:);
        y_test = data.y_test(:);
        seed = 2000000 + 10000*d + 100*split;
        kmeans_seed = 95000 + 10*d + split - 1;

        setting = 0;
        for K = center_list
            for lambda = lambda_list
                for start_size = size_list
                    setting = setting + 1;

                    % 지역별 행렬을 학습하고 측지 거리로 k-NN 분류를 합니다.
                    [centers, metrics, t, local_sizes] = fit_local_gmml(data.X_train, y_train, ...
                        K, start_size, min_per_class, params, kmeans_seed, seed);
                    manifold = create_manifold(centers, metrics, lambda);
                    [D, num_failed] = geodesic_distances(data.X_train, data.X_test, manifold);
                    [~, order] = sort(D);
                    neighbors = order(1:params.k, :);
                    prediction = mode(y_train(neighbors), 1)';

                    % 결과를 표에 한 줄씩 적습니다.
                    row = row + 1;
                    results.DataName{row, 1} = data_names{d};
                    results.Split(row, 1) = split;
                    results.Setting(row, 1) = setting;
                    results.NumCenters(row, 1) = K;
                    results.Lambda(row, 1) = lambda;
                    results.StartLocalSize(row, 1) = start_size;
                    results.AccuracyPercent(row, 1) = 100 * mean(prediction == y_test);
                    results.FailureCount(row, 1) = num_failed;
                    results.SelectedT{row, 1} = mat2str(t, 4);
                    results.LocalSizes{row, 1} = mat2str(local_sizes);
                    fprintf('%s, split %d, setting %d: %.2f%%\n', data_names{d}, split, ...
                        setting, results.AccuracyPercent(row));
                end
            end
        end
        % 중간에 멈춰도 결과가 남도록 split마다 저장합니다.
        writetable(struct2table(results), fullfile(table_folder, 'synthetic_local_results.csv'));
    end
end

%% 3. 요약 표 저장
make_local_tables(table_folder);
