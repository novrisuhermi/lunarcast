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
#> Dec 2025       16.52016  8.023296 25.01703  3.525328 29.51499
#> Jan 2026       17.15412  8.656851 25.65139  4.158669 30.14957
#> Feb 2026       17.56799  8.915139 26.22083  4.334598 30.80137
#> Mar 2026       18.55299  9.747310 27.35867  5.085865 32.02011
#> Apr 2026       19.68161 10.725705 28.63751  5.984737 33.37848
#> May 2026       65.25154 56.147896 74.35519 51.328716 79.17437
#> Jun 2026       18.65891  9.409876 27.90794  4.513734 32.80408
#> Jul 2026       22.42987 13.037699 31.82203  8.065786 36.79395
#> Aug 2026       26.00767 16.474522 35.54083 11.427975 40.58737
#> Sep 2026       22.25793 12.585850 31.93002  7.465758 37.05011
#> Oct 2026       16.24338  6.434335 26.05243  1.241739 31.24503
#> Nov 2026       18.79221  8.848084 28.73633  3.583982 34.00044
```
