# Calendar-aware rolling-origin evaluation

Refits forecasting models at the end of every year and forecasts the
following calendar year (monthly series), keeping track of the periods
that contain the holiday and of the years in which the holiday moved to
a different month than in the previous year ("moving years").

## Usage

``` r
rolling_origin(y, dates, models, first = start(y)[1] + 8)
```

## Arguments

- y:

  Monthly `ts`.

- dates:

  `Date` vector of the holiday used to flag periods.

- models:

  Named list of functions `f(y_train, h)` that return point forecasts
  for the next `h` periods. If a model fails in some year, a warning
  gives the reason and its forecasts for that year are missing.

- first:

  First test year (default: after eight years of data).

## Value

A data frame with columns `year`, `month`, `actual`, `model`, `pred`,
`holiday` (the month contains the holiday) and `moving` (the holiday
fell in a different month than in the previous year).

## See also

[`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)

## Examples

``` r
hol <- holiday_dates("idul_adha")
# a naive forecast: the last observation
r <- rolling_origin(sapi, hol, list(naive = function(y, h) rep(tail(y, 1), h)),
                    first = 2022)
head(r)
#>   year month actual model pred holiday moving
#> 1 2022     1     27 naive   28   FALSE  FALSE
#> 2 2022     2     31 naive   28   FALSE  FALSE
#> 3 2022     3     32 naive   28   FALSE  FALSE
#> 4 2022     4     37 naive   28   FALSE  FALSE
#> 5 2022     5     32 naive   28   FALSE  FALSE
#> 6 2022     6     36 naive   28   FALSE  FALSE
# \donttest{
models <- list(
  classic = function(y, h)
    forecast(calvar_classic(y, hol, "stochastic", "sarima"), h = h)$mean,
  snaive = function(y, h) forecast::snaive(y, h = h)$mean)
r <- rolling_origin(sapi, hol, models, first = 2023)
rolling_summary(r)
#>          all holiday other moving stable mean_year median_year
#> classic 4.43    6.02  4.25   4.17   4.56      4.16        4.17
#> snaive  9.24   14.84  8.53  12.60   6.86      8.25        9.00
# }
```
