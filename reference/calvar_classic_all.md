# The six classical calendar variation models

Fits the six combinations of trend (linear or stochastic) and
seasonality (dummies, Fourier terms or seasonal ARIMA errors) that are
listed in the table of
[`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md),
for one or several holiday designs.

## Usage

``` r
calvar_classic_all(
  y,
  dates,
  K = "auto",
  lambda = NULL,
  design = "month",
  window = list(before = "auto", holiday = c(0, 3)),
  window_grid = c(7, 14, 21, 28),
  ...
)
```

## Arguments

- y:

  Monthly or quarterly `ts` (or a tsibble with one series) covering at
  least three years.

- dates:

  `Date` vector of holiday occurrences. The dates should cover the
  series and the period to be forecast; a warning is given otherwise.

- K:

  Number of Fourier harmonics (pairs of sine and cosine terms) for
  `season = "fourier"`, from 1 to \\s/2 - 1\\ for a series with \\s\\
  periods per year; `"auto"` (default) chooses it by AICc.

- lambda:

  Box-Cox parameter; `NULL` (default) keeps the original scale, so the
  holiday effect is additive.

- design:

  One or more of `"month"`, `"leadlag"` and `"window"`. With several
  designs the names of the models get the design as suffix, e.g.
  `stochastic_sarima_month` and `stochastic_sarima_window`.

- window:

  For `design = "window"`: a named list of windows `c(a, b)` in days
  relative to the holiday, one regressor (and one effect) per window.
  The default, `list(before = "auto", holiday = c(0, 3))`, chooses the
  length of the window before the holiday by AICc.

- window_grid:

  Candidate lengths \\w\\ (days) for a window given as `"auto"`, which
  then covers the \\w\\ days before the holiday.

- ...:

  Passed to
  [`forecast::auto.arima()`](https://pkg.robjhyndman.com/forecast/reference/auto.arima.html).

## Value

An object of class `"calvar_classic_set"`: a list with the fitted models
(`models`), their specification (`spec`) and, for an automatic window,
the AICc of every structure and candidate (`window_aicc`).

## Details

With `design = "window"` and a window given as `"auto"`, every structure
ranks the candidate windows by AICc, and the window chosen by most
structures (the shorter one in a tie) is used for all six, so that their
calendar regressors are the same.

## Examples

``` r
# \donttest{
set <- calvar_classic_all(sapi, holiday_dates("idul_adha"))
set
#> 6 classical calendar variation models; holiday-month dummy
#>  model              trend      season         ARIMA              AICc  
#>  linear_dummies     linear     dummies        (3,0,1)            1851.4
#>  linear_fourier     linear     Fourier        (3,0,1)            1836.4
#>  stochastic_dummies stochastic dummies        (2,1,2)            1843.1
#>  stochastic_fourier stochastic Fourier        (2,1,2)            1822.4
#>  linear_sarima      linear     seasonal ARIMA (1,0,2)(2,0,0)[12] 1718.2
#>  stochastic_sarima  stochastic seasonal ARIMA (1,1,1)(1,0,2)[12] 1708.9
#>  holiday     
#>  29.78 (1.72)
#>  29.68 (1.72)
#>  29.78 (1.72)
#>  29.05 (1.75)
#>  17.61 (1.91)
#>  18.92 (2.01)
#> Holiday effects: estimate (s.e.); with proportional windows they are effects of a full window.
#> Note: AICc is comparable only between models with the same order of differencing.
fc <- forecast(set, h = 12)
names(fc)
#> [1] "linear_dummies"     "linear_fourier"     "stochastic_dummies"
#> [4] "stochastic_fourier" "linear_sarima"      "stochastic_sarima" 
# }
```
