## Submission

This is a new submission.

## Test environments

* local: Ubuntu 24.04, R 4.5.3 and R 4.3.3
* win-builder: R-devel, R-release and R-oldrelease
* macOS builder: R-release

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE: New submission.

  Possibly misspelled words in DESCRIPTION: Adha, Eid, Fitr (names of
  holidays), Hillmer, Khandakar, Prastyo, Suhartono (author names) and ARIMA
  (explained in the text).

## Comments

* The fully automatic model selection of `lunarcast()` takes about a minute,
  so it is shown inside `\donttest{}`; every help page also has a fast example
  that is run.
* Two internal helpers (a check of the roots of a fitted ARIMA model and an
  approximate information criterion from a conditional-sum-of-squares fit)
  follow code of the 'forecast' package. Its author is therefore listed as a
  contributor and copyright holder in `Authors@R`, and the source files say
  where the code comes from.
