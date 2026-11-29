# Compare standard forecasting models

Fits standard models to a series without its last `h` periods and
compares their forecasts of those periods. Use it when
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
finds no calendar variation, or as a benchmark for a calendar variation
model.

## Usage

``` r
benchmark_models(
  y,
  h = NULL,
  models = c("snaive", "arima", "ets", "stl", "theta")
)
```

## Arguments

- y:

  A monthly or quarterly `ts`, or a tsibble or data frame with a date or
  time column (see
  [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)).

- h:

  Number of periods held out (default: one year of monthly, quarterly or
  weekly data, four weeks of daily data, one week of hourly data and one
  day of minute data; at most a quarter of the series).

- models:

  Models to compare: `"snaive"` (seasonal naive), `"arima"` (automatic
  ARIMA; with Fourier terms for weekly and finer data), `"ets"`
  (exponential smoothing, for seasonal periods up to 24), `"stl"` (STL
  decomposition with exponential smoothing; multiple seasonality for
  weekly and finer data) and `"theta"` (Theta method), all from the
  'forecast' package.

## Value

A data frame with one row per model and the columns `model`, `RMSE`,
`MAE` and `MAPE`, sorted by RMSE. The forecasts are in the attribute
`"forecasts"`.

## Examples

``` r
benchmark_models(window(sapi, start = c(2015, 1)))
#>    model      RMSE      MAE      MAPE
#> 1 snaive  3.013857 2.250000  9.192503
#> 2  arima  3.361154 2.850123 12.009834
#> 3    ets  3.384417 2.868515 12.346074
#> 4    stl 11.465085 8.622234 35.412533
#> 5  theta 12.709830 8.490183 35.770578
```
