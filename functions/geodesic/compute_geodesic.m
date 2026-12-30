function [len, failed] = compute_geodesic(p, q, manifold)
% 두 점 p와 q를 잇는 측지선의 길이를 구합니다.
%
% Input
%   p, q     : 두 점 (벡터)
%   manifold : create_manifold로 만든 구조체
% Output
%   len      : 측지선의 길이
%   failed   : 계산이 수렴하지 않으면 true. 이때 len은 직선의 길이입니다.
%
% Copyright 2012 Soren Hauberg. GNU GPL version 3 이상 (http://www.gnu.org/licenses/).
% "A Geometric Take on Metric Learning" (NIPS 2012) 공개 코드에서
% 이 논문에 필요한 local Gaussian 부분만 남겨 정리한 것입니다.

p = p(:);   % 열벡터로 바꿉니다.
q = q(:);
d = length(p);

% 같은 점이면 거리는 0입니다.
if isequal(p, q)
    len = 0;
    failed = false;
    return
end

% 1. 풀 문제를 정합니다. state는 [위치; 속도]입니다.
start = bvpinit([0, 1], [p; q - p]);                         % 시작 추정값: 위치 p, 속도 q - p
options = bvpset('NMax', 500);                               % 계산에 쓰는 점은 최대 500개

% 2. 정확도가 부족하다는 경고를 오류로 바꿔, 아래 catch에서 실패로 처리합니다.
warning('off', 'MATLAB:illConditionedMatrix');
warning('error', 'MATLAB:bvp5c:RelTolNotMet');
warning('error', 'MATLAB:bvp4c:RelTolNotMet');

% 3. 맨 아래의 equation과 ends를 넘겨 bvp5c로 풀고, 실패하면 bvp4c로 다시 풉니다. 둘 다 실패하면 직선을 씁니다.
failed = false;
try
    solution = bvp5c(@equation, @ends, start, options);
    curve = solution.y(1:d, :);
catch
    try
        solution = bvp4c(@equation, @ends, start, options);
        curve = solution.y(1:d, :);
    catch
        failed = true;
        curve = [p, q];
    end
end

% 4. 구한 곡선의 길이를 잽니다.
len = curve_length(curve, manifold);

% 아래 두 함수는 이 함수 안에 있어서 p, q, d, manifold를 그대로 쓸 수 있습니다.

    function derivative = equation(s, state)
        % 미분방정식입니다. s는 bvp5c가 넘겨주지만 쓰지 않습니다.
        derivative = geodesic_equation(state, manifold);
    end

    function difference = ends(first, last)
        % 곡선의 시작점이 p, 끝점이 q와 얼마나 다른지 구합니다. 모두 0이면 됩니다.
        start_difference = first(1:d) - p;
        end_difference = last(1:d) - q;
        difference = [start_difference; end_difference];
    end
end
