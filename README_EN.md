# oneclickplus

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) [![Stata 15+](https://img.shields.io/badge/Stata-15%2B-orange.svg)](https://www.stata.com/)

[中文](README.md)

## Overview

`oneclickplus` is a Stata command that runs regressions over combinations of control variables and other specification choices, and reports the specifications in which a core explanatory variable reaches a target significance level. It extends the community command [`oneclick`](https://github.com/ShutterZor/StataOneClick) with more search dimensions and a Mata-based engine. The implementation is independent and does not reuse the source of `oneclick`.

It searches over:

- `controls`: all true subsets of the control variables
- `transform()`: function forms for the dependent and core variables (raw, ln, asinh, sqrt, inv)
- `winsor()`: 1% or 5% winsorization
- `fe()`: individual, time, or two-way fixed effects
- `aw()` and `cluster()`: WLS weights and cluster-robust standard errors
- `tail()`: one-sided or two-sided tests

The control-variable screening and fixed effects of `oneclick` are covered. The other dimensions are additions. All options change the specification; none change the sample size.

## Installation

Download this repository (green Code button → Download ZIP) and unzip it into a folder. No separate Stata installation step is needed.

Open `examples/deliver.do` in Stata, edit the marked parameters, and run the whole file. The do-file finds `oneclickplus.ado` in the same repository automatically.

To use the `oneclickplus` command in your own do-files, put `oneclickplus.ado` in the same folder as your do-file.

### Manual installation (optional)

To make the command available from any directory, install it into Stata's personal ado directory:

1. In the Stata command window, type `personal` and press Enter. Stata prints your personal ado directory, for example `C:\Users\yourname\ado\personal\`.
2. Open that folder in your file manager (or type `personal dir` in Stata to open it directly).
3. Copy `oneclickplus.ado` and `oneclickplus.sthlp` from this repository into it.
4. Restart Stata.

You can now use `oneclickplus` from any directory, and `help oneclickplus` shows the help file. To uninstall, delete those two files.

## Usage

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

Example output:

```
------------------------------------------------------------
  oneclickplus v1.0 | 72 specs | N=74 | p<.05 | transform=basic | fe=none | tail=two
------------------------------------------------------------
  significant specs: 44 / 72
  ----------------------------------------------------------
  BEST: y=raw x=raw controls=( headroom)
        b=   -.3984  se=    .0603  t=   -6.606  p= 3.95e-11
  ----------------------------------------------------------
  full results -> subset.dta
------------------------------------------------------------
```

It writes `subset.dta` to the current directory, with coefficients, standard errors, t and p values, sample size, and the settings of every specification.

## Syntax

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

`core()` is required. It names the explanatory variable held fixed in every regression and is not screened. The other options:

- `p()`: target two-sided p-value, default 0.05
- `transform()`: function forms for Y and X; `basic` is raw / ln / asinh, `all` adds sqrt / inv
- `winsor()`: winsorize Y and X at 1% or 5%, pulling values back to percentile bounds without dropping observations
- `aw()`: WLS weight variable. The name `aw` avoids Stata's reserved `weight` keyword
- `cluster()`: cluster-robust standard errors
- `tail()`: one-sided or two-sided test, default two-sided
- `fe()`: individual, time, or two-way fixed effects; use `feid()` / `fetid()` for panel IDs

## Implementation

For each subset of controls, the t statistic on the core variable is computed from the Gram matrix in Mata rather than by calling `regress` once per subset. All subsets share the same cross-product matrices; each needs only a small matrix inversion. Variance calculations support WLS and cluster-robust sandwich estimators. Fixed effects use the dummy-variable (LSDV) estimator.

Results match Stata's regression commands to machine precision:

| Case | Difference |
| :--- | --- |
| OLS | 8.88e-16 |
| cluster robust | 8.88e-15 |
| WLS | 3.44e-15 |
| individual FE vs `xtreg, fe` | 7.11e-14 |

144 specifications run in under 0.1 seconds. No subset is skipped.

## Stored results

The following are stored in `r()`:

- `r(nspecs)`: number of specifications searched
- `r(nsig)`: number of significant specifications
- `r(best_p)`, `r(best_t)`: p-value and t statistic of the best specification
- `r(best_subset)`, `r(best_ytr)`, `r(best_xtr)`, `r(best_ws)`: control variables and settings of the best specification

## Examples

- [`examples/deliver.do`](examples/deliver.do): edit the parameter block and run to generate reproducible code for the best specification
- [`examples/demo_panel.do`](examples/demo_panel.do): panel data with individual fixed effects and cluster-robust standard errors
- [`examples/best_spec_example.do`](examples/best_spec_example.do): sample of generated reproducible code

## Getting help

If you find a bug, open an issue on [GitHub](https://github.com/qiufeng662/StataOneClickPlus/issues) with a minimal reproducible example. For command usage, see `help oneclickplus`.

## License

MIT. See [LICENSE](LICENSE).

Author: eStata
