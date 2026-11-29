# Summarise a rolling-origin evaluation

Summarise a rolling-origin evaluation

## Usage

``` r
rolling_summary(r)
```

## Arguments

- r:

  Output of
  [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
  (columns `year`, `model`, `actual`, `pred`, `holiday`, `moving`).

## Value

A matrix of RMSEs per model: all periods, holiday months, other months,
moving years, other (stable) years, and the mean and the median of the
yearly RMSEs.

## Examples

``` r
hol <- holiday_dates("idul_adha")
r <- rolling_origin(sapi, hol, list(naive = function(y, h) rep(tail(y, 1), h)),
                    first = 2022)
rolling_summary(r)
#>        all holiday other moving stable mean_year median_year
#> naive 13.3    42.2  5.27   13.2  13.34     12.97       12.19
```
