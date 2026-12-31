# WR-GMML: Experiment Code

This repository contains the code, data, tables, and figures for the following experiments in the thesis.

1. Global GMML on synthetic data
2. Local GMML on synthetic data (visualized with MDS)
3. Global GMML on benchmark data

In the code, "Global GMML" is the WR-GMML method with a single matrix, and "Local WR-GMML" is the method called Local GMML in the thesis.

## Requirements

- MATLAB R2025a or later (`draw_points.m` uses the `Padding` option of `exportgraphics`)
- Statistics and Machine Learning Toolbox
- Parallel Computing Toolbox (optional; speeds up the Local GMML experiments)

## How to run

Open a script in MATLAB and press **Run (F5)**. The scripts find the project folder automatically. Run the whole file, because the paths are not found when only a selected part is run.

| Experiment | Script | Purpose | Output (in `results/`) |
|---|---|---|---|
| Synthetic, Global | `Synthetic_Global/run_synthetic_global.m` | Accuracy of five methods | `tables/synthetic_global_results.csv` |
| | `Synthetic_Global/plot_synthetic_original.m` | Plots of the original data | `figures/Synthetic/*_original*.png` |
| | `Synthetic_Global/plot_synthetic_global.m` | Data transformed by Global GMML | `figures/Synthetic/*_global_wr_gmml*.png` |
| Synthetic, Local | `Synthetic_Local/run_synthetic_local.m` | Accuracy of 24 settings (360 runs) | `tables/synthetic_local_*.csv` |
| | `Synthetic_Local/plot_synthetic_local_mds.m` | MDS plots of the Local GMML distances | `figures/Synthetic/*_local_wr_gmml_mds*.png` |
| | `Synthetic_Local/plot_synthetic_comparison.m` | Bar chart of the errors of all methods | `figures/Synthetic/synthetic_comparison.png` |
| Benchmark, Global | `Benchmark_Global/run_benchmark_global.m` | Accuracy of five methods and the selected t | `tables/benchmark_global_results.csv` |
| | `Benchmark_Global/plot_benchmark_comparison.m` | Bar chart of the errors | `figures/Benchmark/benchmark_comparison.png` |
| | `Benchmark_Global/plot_benchmark_pca.m` | PCA plots before and after the transformation (Split 1) | `figures/Benchmark/*_four_methods.png` |

Scripts starting with `run_` run the experiments and save tables. Scripts starting with `plot_` save figures. The tables are already included, so the `plot_` scripts can be run on their own. `plot_synthetic_local_mds.m` recomputes all pairwise geodesic distances, so it takes a long time. Running a script again overwrites the files with the same names.

## Folders

```text
Synthetic_Global/   Global GMML on synthetic data
Synthetic_Local/    Local GMML on synthetic data
Benchmark_Global/   Global GMML on benchmark data
functions/          Shared functions
  geodesic/         Geodesic distances for Local GMML
data/Synthetic/     Synthetic data (three splits each) and make_synthetic_data.m
data/Benchmark/     Benchmark data (three splits each) and make_benchmark_splits.m
results/tables/     Tables (CSV)
results/figures/    Figures (PNG)
```

The split files are already included. Running a `make_` script overwrites them.

## Reading the code

**Global GMML**

1. `run_synthetic_global.m`: settings and overall procedure
2. `compare_global_methods.m`: compares five methods on one split
3. `choose_t.m`: selects t by cross-validation (WR-GMML)
4. `fit_gmml.m`: samples pairs, forms S and D, and computes A = S^(-1) #_t D
5. `matrix_geodesic.m`: computes the point at t on the geodesic between two matrices
6. `knn_predict.m`: transforms the data by A^(1/2) and applies 5-NN

**Local GMML**

1. `run_synthetic_local.m`: settings and overall procedure
2. `fit_local_gmml.m`: finds centers by k-means and learns a WR-GMML matrix near each center
3. `metric_tensor.m`: computes the position-dependent matrix M(x) as a weighted average of the local matrices
4. `geodesic_equation.m`: the geodesic differential equation
5. `compute_geodesic.m`: computes the geodesic distance between two points
6. `plot_synthetic_local_mds.m`: visualizes the pairwise geodesic distances with MDS

## Methods and settings

| Method | t | Regularization |
|---|---|---|
| Basic-GMML | 0.5 | None |
| R-GMML | 0.5 | Adds mu * I to S and D if either has a reciprocal condition number below 1e-9 |
| WR-GMML | Selected by 5-fold cross-validation on the training data | Same as R-GMML |
| Euclidean | None (A = I) | None |
| Logistic Regression | None | Ridge |

| Setting | Synthetic | Benchmark |
|---|---|---|
| Number of sampled pairs (c = number of classes) | 1000 c(c-1) | 40 c(c-1) |
| mu | 1e-6 | 0.1 |
| k in k-NN | 5 | 5 |

To select t, a coarse grid (0.1, 0.3, ..., 0.9) is searched first, followed by a finer grid with step 0.02 around the best value. If several values have the same accuracy, the smallest one is chosen at each stage.

Local GMML uses all combinations of K = 3, 5, 7, lambda = 0.5, 1, 2, 4, and initial local sample size = 20, 30. The local sample grows by 10 points at a time until it contains at least 10 points from each class.

## Notes on the results

- The Local GMML accuracies in `synthetic_local_best.csv` and in the bar chart use the setting with the **highest test accuracy** in each split. Global GMML selects t using only the training data, so this comparison favors Local GMML. These values are best-case results and may overestimate the accuracy on unseen data. Mean accuracies for each fixed setting are in `synthetic_local_summary.csv`.
- `FailureCount` is the number of pairs for which neither `bvp5c` nor `bvp4c` converged. For these pairs, the straight line segment is used instead, and its length is approximated with the learned metric at the two endpoints. This happened for 11,437 of the 1,935,360 training-test pairs (about 0.6%) over all 360 runs.
- The stored Local GMML tables and MDS figures were produced by the current code, which computes the geodesic distance for every pair of points.
- For each dataset, the MDS figure uses the split and setting with the highest test accuracy. Ties are broken by the smaller `FailureCount`, then by the smaller setting number. Before MDS is applied, each distance is replaced by the length of the shortest path through the other points if that path is shorter.
- Basic-GMML is N/A (NaN) on Segment because S is singular.
- On Split 1 of Australian, several values of t have the same cross-validation accuracy for WR-GMML. The selected t and the test accuracy (83.17% or 82.21%) may depend on rounding differences between computers.

## Sources

- `fit_gmml.m`, `choose_t.m`, `knn_predict.m`, and `matrix_geodesic.m` are adapted from the [GMML code](https://github.com/PouriaZ/GMML) of P. Zadeh, R. Hosseini, and S. Sra, "Geometric Mean Metric Learning," ICML 2016.
- `functions/geodesic/` is adapted from the code of S. Hauberg, O. Freifeld, and M. J. Black, "A Geometric Take on Metric Learning," NIPS 2012 (GNU GPL v3 or later). Only the parts needed for this thesis were kept, and the geodesic equation was corrected.
- The benchmark datasets are from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/).

## License

This repository is distributed under the GNU General Public License v3.0. See `LICENSE`.