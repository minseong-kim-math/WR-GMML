function derivative = geodesic_equation(state, manifold)
% 측지선의 미분방정식입니다. compute_geodesic에서 사용합니다.
%
% Input
%   state      : [위치; 속도] (2d x 1)
%   manifold   : create_manifold로 만든 구조체
% Output
%   derivative : [속도; 가속도] (2d x 1)
%
% Copyright 2012 Soren Hauberg. GNU GPL version 3 이상 (http://www.gnu.org/licenses/).
% "A Geometric Take on Metric Learning" (NIPS 2012) 공개 코드에서
% 이 논문에 필요한 local Gaussian 부분만 남겨 정리한 것입니다.

d = length(state) / 2;
position = state(1:d);
velocity = state(d+1:end);

[M, weights] = metric_tensor(position, manifold);
K = length(weights);

% 1. M_r * (위치 - 중심 r)의 가중 평균을 구합니다.
average = zeros(d, 1);
for r = 1:K
    M_r = manifold.metrics{r};
    average = average + weights(r) * M_r * (position - manifold.centers{r});
end

% 2. 지역마다 곡선을 휘게 하는 힘을 구해 더합니다.
force = zeros(d, 1);
for r = 1:K
    M_r = manifold.metrics{r};
    pull = M_r * (position - manifold.centers{r});
    gradient = manifold.lambda * weights(r) * (average - pull);   % 가중치 w_r의 기울기
    speed = velocity' * M_r * velocity;                           % M_r로 잰 속력의 제곱
    rate = gradient' * velocity;                                  % 움직일 때 w_r이 변하는 속도
    force = force + 0.5 * speed * gradient - rate * M_r * velocity;
end

% 3. M * 가속도 = 힘을 풉니다.
acceleration = M \ force;
derivative = [velocity; acceleration];
end
