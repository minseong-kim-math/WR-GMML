function manifold = create_manifold(centers, metrics, lambda)
% 지역 중심과 지역별 거리 행렬을 묶어 하나의 다양체로 만듭니다.
%
% Input
%   centers  : 지역 중심 (1 x K 셀, 각 칸은 열벡터)
%   metrics  : 지역별 거리 행렬 (1 x K 셀)
%   lambda   : 가중치 설정. 클수록 가까운 지역의 행렬을 더 많이 따릅니다.
% Output
%   manifold : metric_tensor와 compute_geodesic에서 쓰는 구조체
%
% Copyright 2012 Soren Hauberg. GNU GPL version 3 이상 (http://www.gnu.org/licenses/).
% "A Geometric Take on Metric Learning" (NIPS 2012) 공개 코드에서
% 이 논문에 필요한 local Gaussian 부분만 남겨 정리한 것입니다.

manifold = struct();
manifold.centers = centers;
manifold.metrics = metrics;
manifold.lambda = lambda;
end
