function make_local_tables(table_folder)
% Local 실험 360개의 결과로 요약 표 두 개를 만듭니다.
%
% Input
%   table_folder : synthetic_local_results.csv가 있는 폴더
% Output (같은 폴더에 저장)
%   synthetic_local_summary.csv : 설정별 세 split의 평균 정확도와 표준편차
%   synthetic_local_best.csv    : split마다 테스트 정확도가 가장 높은 설정의 정확도

T = readtable(fullfile(table_folder, 'synthetic_local_results.csv'), 'Delimiter', ',');
data_names = unique(T.DataName, 'stable');
settings = unique(T.Setting);

%% 1. 설정별 평균 (모든 split에 같은 설정을 쓴 경우)
summary = struct();
row = 0;
for d = 1:length(data_names)
    for s = 1:length(settings)
        rows = find(strcmp(T.DataName, data_names{d}) & T.Setting == settings(s));
        accuracy = T.AccuracyPercent(rows);
        row = row + 1;
        summary.DataName{row, 1} = data_names{d};
        summary.Setting(row, 1) = settings(s);
        summary.NumCenters(row, 1) = T.NumCenters(rows(1));
        summary.Lambda(row, 1) = T.Lambda(rows(1));
        summary.StartLocalSize(row, 1) = T.StartLocalSize(rows(1));
        summary.MeanAccuracy(row, 1) = mean(accuracy);
        summary.StdAccuracy(row, 1) = std(accuracy);
    end
end
writetable(struct2table(summary), fullfile(table_folder, 'synthetic_local_summary.csv'));

%% 2. split별 최고 정확도
best = zeros(length(data_names), 3);
for d = 1:length(data_names)
    for split = 1:3
        rows = strcmp(T.DataName, data_names{d}) & T.Split == split;
        best(d, split) = max(T.AccuracyPercent(rows));
    end
end
result = table();
result.DataName = data_names;
result.Split1Accuracy = best(:, 1);
result.Split2Accuracy = best(:, 2);
result.Split3Accuracy = best(:, 3);
result.MeanAccuracy = mean(best, 2);
result.MeanError = 100 - mean(best, 2);
disp(result);
writetable(result, fullfile(table_folder, 'synthetic_local_best.csv'));
end
