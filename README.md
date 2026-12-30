# WR-GMML 논문 실험 코드

논문에 필요한 실험 세 가지의 코드, 데이터, 표, 그림입니다.

1. 합성 데이터 + Global GMML
2. 합성 데이터 + Local GMML (그림은 MDS)
3. 벤치마크 데이터 + Global GMML

## 실행 방법

MATLAB에서 파일을 열고 **실행(F5)** 을 누르면 됩니다. 경로는 코드가 알아서 찾습니다.
코드 일부만 선택해서 실행하면 경로를 찾지 못하니 파일 전체를 실행하세요.

필요한 것: 이전 그림 코드를 실행하던 MATLAB 버전, Statistics and Machine Learning Toolbox.
Parallel Computing Toolbox가 있으면 Local 실험이 더 빠릅니다.

| 실험 | 실행 파일 | 하는 일 | 결과 (`results/` 안) |
|---|---|---|---|
| 합성 Global | `Synthetic_Global/run_synthetic_global.m` | 다섯 방법의 정확도 | `tables/synthetic_global_results.csv` |
| | `Synthetic_Global/plot_synthetic_original.m` | 원본 데이터 그림 | `figures/Synthetic/*_original*.png` |
| | `Synthetic_Global/plot_synthetic_global.m` | Global GMML 변환 그림 | `figures/Synthetic/*_global_wr_gmml*.png` |
| 합성 Local | `Synthetic_Local/run_synthetic_local.m` | 설정 24개의 정확도 (실험 360개) | `tables/synthetic_local_*.csv` |
| | `Synthetic_Local/plot_synthetic_local_mds.m` | **Local GMML의 MDS 그림** | `figures/Synthetic/*_local_wr_gmml_mds*.png` |
| | `Synthetic_Local/plot_synthetic_comparison.m` | Global, Local 오차 비교 막대그래프 | `figures/Synthetic/synthetic_comparison.png` |
| 벤치마크 Global | `Benchmark_Global/run_benchmark_global.m` | 다섯 방법의 정확도와 t | `tables/benchmark_global_results.csv` |
| | `Benchmark_Global/plot_benchmark_comparison.m` | 오차 비교 막대그래프 | `figures/Benchmark/benchmark_comparison.png` |
| | `Benchmark_Global/plot_benchmark_pca.m` | 변환 전후의 PCA 그림 | `figures/Benchmark/*_four_methods.png` |

`run_`은 실험해서 표를 만들고, `plot_`은 그림을 만듭니다. 표와 그림이 이미 들어 있으므로
`plot_`만 따로 실행해도 됩니다. 다시 실행하면 같은 이름의 파일을 덮어씁니다.

## 폴더

```text
Synthetic_Global/   합성 Global GMML 실행 파일
Synthetic_Local/    합성 Local GMML 실행 파일
Benchmark_Global/   벤치마크 Global GMML 실행 파일
functions/          실행 파일이 함께 쓰는 함수
  geodesic/         Local GMML의 측지 거리 계산
data/               훈련·테스트 데이터 (split 3개씩)
results/tables/     표 (CSV)
results/figures/    그림 (PNG)
results/mds/        이전 코드로 구한 MDS용 측지 거리 (MAT, 지금 코드는 쓰지 않음)
```

모든 코드의 맨 위에 Input과 Output이 적혀 있습니다.

## 코드 읽는 순서

**Global GMML**

1. `run_synthetic_global.m` : 설정과 전체 흐름
2. `compare_global_methods.m` : 다섯 방법을 한 split에서 비교
3. `choose_t.m` : 교차검증으로 t 선택 (WR-GMML)
4. `fit_gmml.m` : 쌍을 뽑아 S, D를 만들고 A = S⁻¹ #ₜ D 계산
5. `knn_predict.m` : A^(1/2)로 변환한 뒤 5-NN 분류

**Local GMML**

1. `run_synthetic_local.m` : 설정과 전체 흐름
2. `fit_local_gmml.m` : k-means로 지역을 나누고 지역마다 WR-GMML 학습
3. `metric_tensor.m` : 지역 행렬을 가중 평균해 위치별 거리 행렬 M(x) 계산
4. `compute_geodesic.m` : 두 점 사이의 측지 거리 계산
5. `plot_synthetic_local_mds.m` : 모든 점 사이의 측지 거리를 MDS로 표현

## 방법과 설정

| 방법 | t | 정규화 |
|---|---|---|
| Basic-GMML | 0.5 | 없음 |
| R-GMML | 0.5 | S나 D의 역행렬이 불안정할 때 mu * I를 더함 |
| WR-GMML | 5-fold 교차검증으로 선택 | R-GMML과 같음 |
| Euclidean | 없음 (A = I) | 없음 |
| Logistic Regression | 없음 | ridge |

| 설정 | 합성 | 벤치마크 |
|---|---|---|
| 뽑는 쌍의 수 (c = 클래스 수) | 1000 c(c-1) | 40 c(c-1) |
| mu | 0.000001 | 0.1 |
| k-NN의 k | 5 | 5 |

Local GMML은 K = 3, 5, 7, lambda = 0.5, 1, 2, 4, 시작 지역 크기 = 20, 30을 모두 조합합니다.

## 표를 읽을 때 알아둘 점

- `synthetic_local_best.csv`와 비교 막대그래프의 Local 정확도는 split마다 **테스트 정확도가 가장
  높은 설정**을 고른 값입니다. Global은 훈련 데이터만으로 t를 골랐으므로 Local이 유리한
  비교입니다. 설정 하나를 고정한 평균은 `synthetic_local_summary.csv`에 있습니다.
- `FailureCount`는 측지선 계산이 수렴하지 않아 직선의 길이를 대신 쓴 쌍의 수입니다. 저장된 값은
  이전 코드의 것입니다. 이전 코드는 멀리 있는 점의 계산을 건너뛰었고 지금은 모든 쌍을 계산하므로,
  다시 실행하면 이 수가 커질 수 있습니다.
- Segment 데이터는 S의 역행렬이 없어 Basic-GMML이 N/A(NaN)입니다.
- Australian split 1의 WR-GMML은 여러 t의 교차검증 정확도가 같습니다. 컴퓨터의 반올림 차이에
  따라 t와 정확도(83.17% 또는 82.21%)가 달라질 수 있습니다.
- 들어 있는 MDS 그림은 이전 코드로 구한 `results/mds/`의 거리로 그린 것입니다. 지금의
  `plot_synthetic_local_mds.m`은 실행할 때마다 거리를 처음부터 계산하므로 오래 걸리고, 그림이
  조금 달라질 수 있습니다.

## 출처

- GMML: Zadeh, Hosseini, Sra, "Geometric Mean Metric Learning", ICML 2016의 공개 코드
- `functions/geodesic/`: Hauberg, Freifeld, Black, "A Geometric Take on Metric Learning",
  NIPS 2012의 공개 코드 (GNU GPL v3 이상)
