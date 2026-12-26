# Package index

## Automatic calendar variation model

The proposed two-level model with automatic specification.

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  : Automatic two-level calendar variation model
- [`forecast(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/forecast.lunarcast.md)
  : Forecasts from a calendar variation model
- [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)
  : Holiday effects of a fitted model
- [`fitted(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`residuals(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`fitted(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`residuals(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`coef(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`coef(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`vcov(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`vcov(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`logLik(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`logLik(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`nobs(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`nobs(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`summary(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  [`summary(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
  : Fitted values, residuals and coefficients of calendar variation
  models

## Classical calendar variation model

Constant holiday effect (six trend and seasonal structures, three
calendar designs).

- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  : Classical calendar variation model
- [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
  : The six classical calendar variation models
- [`forecast(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/forecast.calvar_classic.md)
  [`forecast(`*`<calvar_classic_set>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/forecast.calvar_classic.md)
  : Forecasts from the classical calendar variation model

## Holiday dates and regressors

- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
  : Dates of moving holidays
- [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
  : Catalog of the available moving holidays
- [`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md)
  : Candidate moving holidays of a country
- [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
  : Dates of Easter and related movable feasts
- [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
  : Moving-holiday window regressors

## Graphics and tidy summaries

- [`autoplot(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-autoplot.md)
  [`autoplot(`*`<lunarcast_forecast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-autoplot.md)
  : Plot calendar variation models with ggplot2
- [`tidy(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  [`glance(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  [`augment(`*`<lunarcast>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  [`tidy(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  [`glance(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  [`augment(`*`<calvar_classic>`*`)`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
  : Tidy summaries of calendar variation models

## Evaluation and benchmarks

- [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md)
  : Compare standard forecasting models
- [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
  : Calendar-aware rolling-origin evaluation
- [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  : Summarize a rolling-origin evaluation
- [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md)
  : Forecast accuracy measures

## Data

- [`sapi`](https://novrisuhermi.github.io/lunarcast/reference/sapi.md) :
  Google Trends search interest for "sapi"
- [`trends_id`](https://novrisuhermi.github.io/lunarcast/reference/trends_id.md)
  : Google Trends index of seven Indonesian keywords
- [`china_trade`](https://novrisuhermi.github.io/lunarcast/reference/china_trade.md)
  : Exports and imports of China
- [`india_iip`](https://novrisuhermi.github.io/lunarcast/reference/india_iip.md)
  : Index of industrial production of India

## Re-exported

- [`reexports`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  [`forecast`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  [`autoplot`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  [`tidy`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  [`glance`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  [`augment`](https://novrisuhermi.github.io/lunarcast/reference/reexports.md)
  : Objects exported from other packages
