function [M, weights] = metric_tensor(x, manifold)
% 위치 x의 거리 행렬 M(x)를 구합니다.
%   M(x) = w_1(x) M_1 + ... + w_K(x) M_K
%   w_r(x)는 exp(-lambda/2 * (x - c_r)' M_r (x - c_r))를 합이 1이 되게 나눈 값입니다.
%
% Input
%   x        : 위치 (d x 1 열벡터)
%   manifold : create_manifold로 만든 구조체
% Output
%   M        : x의 거리 행렬 (d x d)
%   weights  : 각 지역의 가중치 (K x 1)
%
% Copyright 2012 Soren Hauberg. GNU GPL version 3 이상 (http://www.gnu.org/licenses/).
% "A Geometric Take on Metric Learning" (NIPS 2012) 공개 코드에서
% 이 논문에 필요한 local Gaussian 부분만 남겨 정리한 것입니다.

d = length(x);
K = length(manifold.centers);

% 1. 지역별 가중치를 구합니다. 가까운 지역일수록 큽니다.
weights = zeros(K, 1);
for r = 1:K
    difference = x - manifold.centers{r};
    squared_distance = difference' * manifold.metrics{r} * difference;
    weights(r) = exp(-0.5 * manifold.lambda * squared_distance);
end
weights = weights / sum(weights);

% 2. 지역 행렬의 가중 평균을 구합니다.
M = zeros(d, d);
for r = 1:K
    M = M + weights(r) * manifold.metrics{r};
end
end
