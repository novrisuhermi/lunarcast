## Submission

This is a new submission.

## Test environments

* local: Ubuntu 24.04, R 4.5.3
* GitHub Actions, `R CMD check --as-cran` with the remote incoming checks:
  macOS (R 4.6.2), Windows (R 4.6.2 and R-devel 2026-11-17 r90926), Ubuntu
  (R 4.5.3 and R-devel 2026-11-28 r91005)
* TODO before submission: add the win-builder (R-devel) result, then delete
  this line

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE: New submission.

  Possibly misspelled words in DESCRIPTION are names of holidays (Adha, Eid,
  Fitr), names of authors (Hillmer, Khandakar, Prastyo, Suhartono) and
  ARIMA, which is spelled out in the text.

## Comments

* The data sets `china_trade` and `india_iip`, and the dates of Diwali in the
  internal holiday table, are taken from the CRAN package 'seasonal' (GPL-3);
  their help pages name that package and the original sources.

* The fully automatic model selection of `lunarcast()` takes about a minute,
  so it is shown inside `\donttest{}`; every help page also has a fast example
  that is run.
