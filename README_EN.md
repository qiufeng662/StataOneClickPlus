<div align="center">

# oneclickplus

A Stata command for specification search. It runs regressions over combinations of control variables and other specification choices, and reports the ones in which a core explanatory variable reaches a target significance level.

[![version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/qiufeng662/StataOneClickPlus)
[![license](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![stata](https://img.shields.io/badge/Stata-15%2B-orange.svg)](https://www.stata.com/)
[![stars](https://img.shields.io/github/stars/qiufeng662/StataOneClickPlus?style=social)](https://github.com/qiufeng662/StataOneClickPlus)

[中文](README.md) · [English](README_EN.md)

</div>

---

## Contents

- [Features](#features)
- [Installation](#installation)
- [Getting started](#getting-started)
- [Syntax](#syntax)
- [How it works](#how-it-works)
- [Accuracy and speed](#accuracy-and-speed)
- [Stored results](#stored-results)
- [Examples](#examples)
- [Reference and license](#reference-and-license)

## Features

`oneclickplus` searches over the following dimensions for specifications in which the core variable reaches the target significance level (`p()`). All options change the specification; none change the sample size.

| Dimension | Option | Description |
| :--- | :--- | :--- |
| Control variables | default | all true subsets |
| Fixed effects | `fe(individual/time/both)` | individual, time, or two-way FE |
| Transformations | `transform(none/basic/all)` | raw / ln / asinh / sqrt / inv crossed for Y and X |
| Winsorization | `winsor(1/5)` | 1% or 5%, pull values back to bounds |
| Weights | `aw(var)` | WLS weights |
| Clustering | `cluster(var)` | cluster-robust standard errors |
| One-sided test | `tail(two/one)` | one- or two-sided |
| Target level | `p(0.05)` | target p-value |

The control-variable screening and fixed effects of the community command `oneclick` are covered. Transformations, winsorization, weights, clustering, and one-sided tests are added, along with automatic best-specification selection and reproducible code generation. The Mata engine is 20 to 75 times faster than a loop of regressions.

## Installation

Copy `oneclickplus.ado` into a directory on Stata's ado path, then restart Stata. The personal directory (`ado/personal`, see `personal`) or the current working directory both work.

The command is a single file with no dependencies beyond Stata itself.

Once SSC approval is complete, it can also be installed with:

```stata
ssc install oneclickplus, replace
```

## Getting started

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

The command prints the number of specifications searched, the number that reached the target level, and the best specification. It writes `subset.dta` with all results in the current directory.

## Syntax

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

`core()` is required. It names the explanatory variable held fixed in every regression and is not screened.

| Option | Description |
| :--- | :--- |
| `p()` | target two-sided p-value, default 0.05 |
| `transform()` | function forms for Y and X; `basic` is raw / ln / asinh, `all` adds sqrt / inv |
| `winsor()` | winsorize Y and X at 1% or 5% |
| `aw()` | WLS weight variable; `aw` avoids Stata's reserved `weight` keyword |
| `cluster()` | cluster-robust standard errors |
| `tail()` | one-sided or two-sided test, default two-sided |
| `fe()` | individual, time, or two-way fixed effects; use `feid()` / `fetid()` for panel IDs |

## How it works

For each subset of controls, the t statistic on the core variable is computed from the Gram matrix in Mata rather than by calling `regress` once per subset. All subsets share the same cross-product matrices; each needs only a small matrix inversion.

Variance calculations support WLS and cluster-robust sandwich estimators. Fixed effects use the dummy-variable (LSDV) estimator. Results match Stata's regression commands to machine precision:

| Case | Difference |
| :--- | --- |
| OLS | 8.88e-16 |
| cluster robust | 8.88e-15 |
| WLS | 3.44e-15 |
| individual FE vs `xtreg, fe` | 7.11e-14 |

144 specifications run in under 0.1 seconds. No subset is skipped.

## Stored results

The following are stored in `r()`:

| Result | Meaning |
| :--- | :--- |
| `r(nspecs)` | number of specifications searched |
| `r(nsig)` | number of significant specifications |
| `r(best_p)`, `r(best_t)` | p-value and t statistic of the best specification |
| `r(best_subset)`, `r(best_ytr)`, `r(best_xtr)`, `r(best_ws)` | control variables and settings of the best specification |

## Examples

- [`examples/deliver.do`](examples/deliver.do): edit the parameter block and run to generate reproducible code for the best specification
- [`examples/demo_panel.do`](examples/demo_panel.do): panel data with individual fixed effects and cluster-robust standard errors
- [`examples/best_spec_example.do`](examples/best_spec_example.do): sample of generated reproducible code

## Reference and license

The implementation is inspired by Shutter Zor's [`oneclick`](https://github.com/ShutterZor/StataOneClick) and was written independently. Please cite this software if you use it in published work.

MIT license. See [LICENSE](LICENSE).

Author: eStata
