## Submission

This is a new submission.

## Test environments

* local: Ubuntu 24.04, R 4.5.3 (`R CMD check --as-cran`)
* GitHub Actions: macOS (R release), Windows (R release), Ubuntu (R devel,
  release and oldrel-1)
* TODO before submission: add the results of win-builder (R-devel) and of the
  macOS builder, then delete this line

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
