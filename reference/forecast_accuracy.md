# Forecast accuracy measures

Forecast accuracy measures

## Usage

``` r
forecast_accuracy(actual, ...)
```

## Arguments

- actual:

  Observed values.

- ...:

  Named point forecasts: numeric vectors or `forecast` objects (their
  `mean` is used), each at least as long as `actual`.

## Value

A data frame with one row per forecast and the RMSE, MAE, MAPE and sMAPE
(the last two in percent).

## Examples

``` r
forecast_accuracy(c(10, 20, 30), naive = c(12, 18, 33), mean = c(20, 20, 20))
#>   model     RMSE      MAE     MAPE    sMAPE
#> 1 naive 2.380476 2.333333 13.33333 12.74398
#> 2  mean 8.164966 6.666667 44.44444 35.55556
```
