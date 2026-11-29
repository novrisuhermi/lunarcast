# Forecasts from the classical calendar variation model

Builds the future trend, seasonal and holiday regressors and forecasts
with the fitted regression with ARIMA errors.

## Usage

``` r
# S3 method for class 'calvar_classic'
forecast(object, h = 2 * frequency(object$y), level = c(80, 95), ...)

# S3 method for class 'calvar_classic_set'
forecast(
  object,
  h = 2 * frequency(object$models[[1]]$y),
  level = c(80, 95),
  ...
)
```

## Arguments

- object:

  A `calvar_classic` or `calvar_classic_set` object.

- h:

  Forecast horizon (periods).

- level:

  Confidence levels (percent).

- ...:

  Passed to
  [`forecast::forecast()`](https://generics.r-lib.org/reference/forecast.html).

## Value

A `forecast` object, or a named list of `forecast` objects for a
`calvar_classic_set`.

## Examples

``` r
y  <- window(sapi, start = c(2012, 1))
m3 <- calvar_classic(y, holiday_dates("idul_adha"),
                     trend = "stochastic", season = "dummy")
forecast(m3, h = 12)
#>          Point Forecast     Lo 80    Hi 80     Lo 95    Hi 95
#> Dec 2025       16.52018  8.023316 25.01705  3.525347 29.51501
#> Jan 2026       17.15413  8.656859 25.65139  4.158677 30.14958
#> Feb 2026       17.56800  8.915151 26.22085  4.334609 30.80139
#> Mar 2026       18.55302  9.747335 27.35870  5.085890 32.02014
#> Apr 2026       19.68164 10.725734 28.63754  5.984764 33.37851
#> May 2026       65.25149 56.147842 74.35514 51.328661 79.17432
#> Jun 2026       18.65905  9.410011 27.90808  4.513868 32.80423
#> Jul 2026       22.42997 13.037804 31.82215  8.065889 36.79406
#> Aug 2026       26.00777 16.474613 35.54093 11.428064 40.58748
#> Sep 2026       22.25767 12.585579 31.92976  7.465484 37.04985
#> Oct 2026       16.24349  6.434436 26.05254  1.241837 31.24514
#> Nov 2026       18.79215  8.848019 28.73628  3.583914 34.00039
```
