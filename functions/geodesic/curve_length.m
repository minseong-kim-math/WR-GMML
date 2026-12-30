function len = curve_length(curve, manifold)
% 점들을 이은 곡선의 길이를 구합니다.
%
% Input
%   curve    : 곡선 위의 점 (변수의 수 d x 점의 수 N, 한 열이 한 점)
%   manifold : create_manifold로 만든 구조체
% Output
%   len      : 곡선의 길이
%
% Copyright 2012 Soren Hauberg. GNU GPL version 3 이상 (http://www.gnu.org/licenses/).
% "A Geometric Take on Metric Learning" (NIPS 2012) 공개 코드에서
% 이 논문에 필요한 local Gaussian 부분만 남겨 정리한 것입니다.

len = 0;
for n = 1:size(curve, 2) - 1
    point1 = curve(:, n);
    point2 = curve(:, n+1);
    M1 = metric_tensor(point1, manifold);
    M2 = metric_tensor(point2, manifold);

    % 한 구간의 앞 절반은 앞 점의 행렬로, 뒤 절반은 뒤 점의 행렬로 잽니다.
    half_step = (point2 - point1) / 2;
    len = len + sqrt(half_step' * M1 * half_step);
    len = len + sqrt(half_step' * M2 * half_step);
end
end
