# oneclickplus

A Stata command for specification search. It runs regressions over combinations of control variables and other specification choices, and reports the ones in which a core explanatory variable reaches a target significance level.

It extends the community command `oneclick` with more search dimensions and a Mata-based engine. The implementation is independent and does not reuse the source of `oneclick`.

## Installation

Copy `oneclickplus.ado` into a directory on Stata's ado path, then restart Stata. The personal directory (`ado/personal`, see `personal`) or the current working directory both work.

The command is a single file and has no dependencies beyond Stata itself.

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

See [`examples/deliver.do`](examples/deliver.do) for a template that also generates a reproducible do-file for the best specification. Other examples are in [`examples/`](examples/).

## Syntax

```stata
oneclickplus depvar controls, core(varname) ///
    [p(0.05) transform(none|basic|all) winsor(1|5) ///
     aw(var) cluster(var) tail(two|one) ///
     fe(none|individual|time|both) feid(var) fetid(var)]
```

`core()` is required and names the explanatory variable that is held fixed in every regression. It is not screened.

Options:

- `p()` sets the target two-sided p-value. Default is 0.05.
- `transform()` sets the function forms tried for the dependent and core variables. `basic` tries raw, ln, and inverse hyperbolic sine; `all` adds square root and inverse.
- `winsor()` winsorizes the dependent and core variables at the 1 or 5 percent level.
- `aw()` specifies analytic weights for WLS. The name avoids Stata's reserved `weight` keyword.
- `cluster()` requests cluster-robust standard errors.
- `tail()` selects a one-sided or two-sided test. Default is two-sided.
- `fe()` adds individual, time, or two-way fixed effects. Supply `feid()` and/or `fetid()` for the panel identifiers.

All options change the specification. None of them change the sample size. Winsorization pulls values back to percentile bounds rather than dropping observations.

## How it works

For each subset of controls, the t statistic on the core variable is computed from the Gram matrix in Mata instead of by calling `regress` once per subset. All subsets share the same cross-product matrices; each one needs only a small matrix inversion.

Variance calculations support WLS and cluster-robust sandwich estimators. Fixed effects use the dummy-variable (LSDV) estimator. Results match Stata's regression commands to machine precision:

| Case | Difference |
|---|---|
| OLS | 8.88e-16 |
| cluster robust | 8.88e-15 |
| WLS | 3.44e-15 |
| individual FE vs `xtreg, fe` | 7.11e-14 |

144 specifications run in under 0.1 seconds. No subset is skipped.

## Stored results

`oneclickplus` stores the following in `r()`:

- `r(nspecs)`: number of specifications searched
- `r(nsig)`: number of significant specifications
- `r(best_p)`, `r(best_t)`: p-value and t statistic of the best specification
- `r(best_subset)`, `r(best_ytr)`, `r(best_xtr)`, `r(best_ws)`: control variables and settings of the best specification

## Reference

This command was inspired by Shutter Zor's [`oneclick`](https://github.com/ShutterZor/StataOneClick).

## License

MIT. See [LICENSE](LICENSE).

## Author

eStata
