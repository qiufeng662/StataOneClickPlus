# oneclickplus

[![version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/qiufeng662/StataOneClickPlus) [![Stata](https://img.shields.io/badge/Stata-%3E%3D%2015-orange.svg)](https://www.stata.com/) [![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

[中文](README.md) · English

Jump to: [`install`](#install) · [`manual install`](#manual-install) · [`quick start`](#quick-start) · [`citation`](#citation) · [`description`](#description) · [`authors`](#authors)

## Release notes

### oneclickplus 1.0.4 (2026-12-23)

#### New features

- `always(varlist)`: controls that must appear in every regression. These are held fixed while the remaining controls are screened:

  ```stata
  oneclickplus y c1 c2 c3, core(x) always(size) p(0.05)
  ```

  Multiple variables are allowed (`always(size lev)`), and it combines with `fe()`, `cluster()`, `transform()`, and `winsor()`.

- `direction(positive|negative)`: restrict results to the expected sign and, with `tail(one)`, compute the one-sided p-value in that direction. Default is `either`.

- `save(filename)`: set the output dataset filename, default `subset.dta`, avoiding overwriting existing files in the working directory.

- `r()` now also returns `r(best_b)`, `r(best_se)`, and `r(best_g)`, alongside `r(best_p)`, `r(best_t)`, and `r(best_subset)`.

#### Improvements

- Precompute the full Gram matrix once and index subsets from it. With N=5000, 10 controls, and `transform(basic)` (9216 specifications), runtime dropped from 8.28s to 1.17s; with `always()` (2304 specifications), from 7.40s to 0.34s.
- Print an estimate of the number of specifications before running, for planning (informational only; no cap imposed).

#### Bug fixes

- Store `N` as `long`, so samples above 32,740 no longer overflow to missing.
- Cluster-robust p-values use t(G-1), matching Stata `regress, vce(cluster)`; non-clustered p-values use t(N-K).
- Wrap execution in `preserve` / `restore`, leaving the caller's in-memory data unchanged.
- Exclude observations with missing core, weight, cluster, or FE identifier values, and with non-positive weights.
- Reject cluster variables with a single category instead of returning invalid results.
- Use numbered internal temporaries, supporting variable names up to Stata's 32-character limit.
- Clear temporary variables separately across transform loops, avoiding `_ocp_v1 already defined`.
- Add a regression test suite with 19 cases (`test/run_tests.do`).

### oneclickplus 1.0.3 (2026-12-22)

- Listed on SSC; install with `ssc install oneclickplus, replace`.

### oneclickplus 1.0.0 (2026-12-19)

- First release: control-variable screening, fixed effects, WLS, cluster-robust SE, transformations, winsorization, one-sided tests, automatic best-specification selection, and reproducible code generation.

## Citation

If you use `oneclickplus` in published work, please cite this repository:

```
eStata (2026). oneclickplus: Stata module for multi-dimensional specification search.
https://github.com/qiufeng662/StataOneClickPlus
```

The implementation is inspired by Shutter Zor's `oneclick` ([RePEc s459075](https://ideas.repec.org/c/boc/bocode/s459075.html)), but was written independently in Mata.

## Install

The package is on SSC. Install it in Stata with:

```stata
ssc install oneclickplus, replace
```

This is the easiest option and makes the command available from any directory.

Alternatively, download this repository (Code → Download ZIP), unzip it, and open `examples/deliver.do` in Stata. The do-file finds `oneclickplus.ado` in the same repository automatically, so nothing else needs to be installed.

To install manually into your personal directory, see [Manual install](#manual-install). It takes about a minute.

> Updates are released on GitHub first and then synced to SSC. Watch this repository to get new versions first.

## Manual install

For a firewalled machine, or to use the command from any directory, download the zip, extract it, and copy these two files into your personal ado directory (type `personal` in Stata to see the path, or `personal dir` to open it):

- `oneclickplus.ado`
- `oneclickplus.sthlp`

Restart Stata. To uninstall, delete those two files. To check the installation, run `help oneclickplus`.

## Description

`oneclickplus` runs regressions over combinations of control variables and other specification choices, and reports the specifications in which a core explanatory variable reaches a target significance level. All options change the specification; none change the sample size.

Features:

- All true subsets of the control variables (as in `oneclick`)
- Individual, time, and two-way fixed effects
- Transformations of the dependent and core variables: raw, ln, asinh, sqrt, inverse
- Winsorization at 1% or 5%, pulling values back to bounds rather than dropping observations
- WLS weights and cluster-robust standard errors
- One-sided or two-sided tests
- Automatic selection of the best specification and generation of reproducible do-file code

The engine computes t statistics from the Gram matrix in Mata instead of calling `regress` once per subset. All subsets share the same cross-product matrices; each needs only a small matrix inversion. Results match Stata's regression commands to machine precision (OLS 8.88e-16, cluster robust 8.88e-15, WLS 3.44e-15, individual FE vs `xtreg, fe` 7.11e-14). 144 specifications run in under 0.1 seconds, with no subset skipped.

## Quick start

After installation, run the built-in dataset first to confirm the command works:

```stata
sysuse auto, clear
oneclickplus price headroom trunk weight, core(mpg) p(0.05)
```

With your own data, change four things:

```stata
use "yourdata.dta", clear
oneclickplus depvar ctrl1 ctrl2 ctrl3, core(corevar) p(0.05)
```

- The dependent variable goes first, right after the command.
- `core()` holds the explanatory variable you want significant.
- The variables in between are candidate controls, separated by spaces; any number is fine.
- `p()` is the target significance level; 0.05 means 5%.

The command reports three things: how many specifications it searched, how many reached significance, and the t and p values of the best one.

If nothing is significant, add `transform(basic)` to try ln, asinh, and other function forms:

```stata
oneclickplus price headroom trunk weight, core(mpg) p(0.05) transform(basic)
```

Other options: winsor(5) to winsorize, cluster(var) for cluster-robust SE, aw(var) for WLS weights, tail(one) for a one-sided test, fe(individual) feid(var) for individual fixed effects, direction(positive|negative) to keep only the expected sign, always(size lev) for controls that must appear in every regression, save("results.dta") to set the output filename (default subset.dta).

The run writes two files to the current directory: `subset.dta` with all specifications (coefficients, standard errors, t and p values), and `best_spec.do` with reproducible code for the best specification.

The command does not distinguish the sign of significance; positive and negative results both count. The `positive` field in subset.dta marks direction: 1 for positive, 0 for negative. To keep only positive results:

```stata
use subset.dta, clear
keep if positive == 1
```

## Syntax

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var) ///
     direction(either|positive|negative) always(varlist) save(filename)]
```

`core()` is required and names the variable held fixed in every regression. See `help oneclickplus` for all options.

Stored results in `r()`: `r(nspecs)`, `r(nsig)`, `r(best_p)`, `r(best_t)`, `r(best_subset)`, `r(best_ytr)`, `r(best_xtr)`, `r(best_ws)`.

## Examples

- [`examples/deliver.do`](examples/deliver.do): edit the parameter block and run to generate reproducible code for the best specification
- [`examples/demo_panel.do`](examples/demo_panel.do): panel data with individual fixed effects and cluster-robust standard errors
- [`examples/best_spec_example.do`](examples/best_spec_example.do): sample of generated reproducible code

## Getting help

If you find a bug, open an issue on [GitHub](https://github.com/qiufeng662/StataOneClickPlus/issues) with a minimal reproducible example.

## Authors

eStata

## Acknowledgments

Thanks to Shutter Zor, whose `oneclick` motivated this command, and to the Stata community for `reghdfe` and related tools.

## License

MIT. See [LICENSE](LICENSE).
