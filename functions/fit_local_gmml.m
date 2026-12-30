function [centers, metrics, t, local_sizes] = fit_local_gmml( ...
    X, y, num_centers, start_size, min_per_class, params, kmeans_seed, seed)
% 데이터를 여러 지역으로 나누고 지역마다 WR-GMML 행렬을 학습합니다.
%
% Input
%   X, y          : 훈련 데이터와 라벨
%   num_centers   : 지역의 수 K (k-means 중심의 수)
%   start_size    : 한 지역에서 처음 사용할 점의 수
%   min_per_class : 한 지역에 클래스마다 필요한 최소 점의 수
%   params        : choose_t의 설정
%   kmeans_seed   : k-means의 난수 번호
%   seed          : WR-GMML의 난수 번호
% Output
%   centers       : 지역 중심 (1 x K 셀, 각 칸은 열벡터)
%   metrics       : 지역별 거리 행렬 (1 x K 셀)
%   t             : 지역별로 선택된 t
%   local_sizes   : 지역별로 실제 사용한 점의 수

% 1. k-means로 지역 중심을 찾습니다.
rng(kmeans_seed, 'twister');
[~, center_rows] = kmeans(X, num_centers, 'Replicates', 20);

n = size(X, 1);
classes = unique(y);
centers = cell(1, num_centers);
metrics = cell(1, num_centers);
t = zeros(1, num_centers);
local_sizes = zeros(1, num_centers);

for r = 1:num_centers
    centers{r} = center_rows(r, :)';

    % 2. 중심에서 가까운 순서로 점을 정렬합니다.
    distance = sum((X - center_rows(r, :)).^2, 2);
    [~, order] = sort(distance);

    % 3. 모든 클래스가 min_per_class개 이상 될 때까지 10개씩 늘립니다.
    local_size = min(start_size, n);
    while local_size < n && ...
            smallest_class_count(y(order(1:local_size)), classes) < min_per_class
        local_size = min(local_size + 10, n);
    end

    % 4. 이 지역의 점만 사용해 WR-GMML을 학습합니다.
    rows = order(1:local_size);
    [metrics{r}, t(r)] = choose_t(X(rows, :), y(rows), params, seed + 1000*r);
    local_sizes(r) = local_size;
end
end


function smallest = smallest_class_count(labels, classes)
% 가장 적은 클래스의 점 개수를 셉니다.
count = zeros(1, length(classes));
for c = 1:length(classes)
    count(c) = sum(labels == classes(c));
end
smallest = min(count);
end
