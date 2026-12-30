function [D, num_failed] = geodesic_distances(X1, X2, manifold)
% X1의 모든 점과 X2의 모든 점 사이의 측지 거리를 구합니다.
%
% Input
%   X1, X2     : 데이터 (행 = 관측값)
%   manifold   : create_manifold로 만든 구조체
% Output
%   D          : 측지 거리. D(i, j)는 X1의 i번째 점과 X2의 j번째 점의 거리
%   num_failed : 계산이 수렴하지 않아 직선의 길이를 대신 쓴 쌍의 수
%
% parfor는 Parallel Computing Toolbox가 있으면 동시에 계산하고,
% 없으면 보통의 for처럼 동작합니다.

n1 = size(X1, 1);
n2 = size(X2, 1);
D = zeros(n1, n2);
failed = false(n1, n2);
for j = 1:n2
    target = X2(j, :);
    parfor i = 1:n1
        [D(i, j), failed(i, j)] = compute_geodesic(target, X1(i, :), manifold);
    end
end
num_failed = sum(failed(:));
end
