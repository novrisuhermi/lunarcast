## Submission

This is an update of the package to version 0.3.1. It corrects errors that were
found after the first release:

* `lunarcast()` ended with an error for monthly and quarterly series in which no
  holiday has an effect, for example `lunarcast(AirPassengers)`, and for some
  series with `country = "China"`.
* The estimates of holiday effects could be arbitrary when a model had two
  effects for the same month.

I know that version 0.3.0 was published only recently. I submit the update now
because the first error concerns the main function with its default arguments.

## Test environments

* local: Linux, R 4.6.2

## R CMD check results

0 errors | 0 warnings | 0 notes

## Comments

* The vignettes are computed beforehand, since the comparison of forecasts that
  they show takes about ten minutes. Their sources and the script are in the
  repository (`vignettes/*.Rmd.orig`, `vignettes/precompile.R`).

* The package has no reverse dependencies.
