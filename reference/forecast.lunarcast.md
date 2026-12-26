# Forecasts from a calendar variation model

Future calendar regressors are built from the holiday dates. Occurrences
that were estimated keep their effects; for a two-level effect, the
effect of every new occurrence comes from the level-2 rule.

## Usage

``` r
# S3 method for class 'lunarcast'
forecast(
  object,
  h = .default_h(object$y),
  level = c(80, 95),
  fan = FALSE,
  level2 = NULL,
  biasadj = FALSE,
  ...
)
```

## Arguments

- object:

  A `lunarcast` object.

- h:

  Forecast horizon in periods (default: two years of monthly or
  quarterly data, one year of weekly data, eight weeks of daily data,
  one week of hourly data and one day of minute data).

- level:

  Confidence levels of the prediction intervals (percent).

- fan:

  If `TRUE`, `level` is set to `seq(51, 99, by = 3)`, which is suitable
  for fan plots.

- level2:

  Optional override of the level-2 rule: a rule name (see
  [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md))
  or a fixed log effect (scenario), e.g. `list(adha = log(2.5))`. A
  constant effect can be replaced by a fixed one in the same way, if the
  list names the holiday.

- biasadj:

  If `FALSE` (default) the point forecasts are back-transformed
  directly, which gives the median of the forecast distribution when
  `lambda = 0`; if `TRUE` they are adjusted to the mean.

- ...:

  Not used.

## Value

An object of class `c("lunarcast_forecast", "forecast")` (see
[`forecast::forecast()`](https://generics.r-lib.org/reference/forecast.html);
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
draws it with ggplot2) with the point forecasts (`mean`), the prediction
intervals (`lower`, `upper`), the fitted values and the residuals of the
model. The effects used for new occurrences, with their standard errors
and the rule that produced them, are in `future_effects`.

## Details

The forecast variance on the transformed scale is the variance of the
regression with ARIMA errors plus the uncertainty of the holiday effects
in the forecast period, propagated through the calendar component with
the delta method: the variance of the forecast effect of every new
occurrence (the cross-validated mean squared error of the level-2 rule,
net of the estimation error of the effects it was evaluated on, growing
linearly with the occurrence index; or the variance given by the local
level model for `level2 = "local"`) and the estimation variance of
two-level occurrences whose window continues into the forecast period.

## Examples

``` r
y   <- window(sapi, start = c(2012, 1))
fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
                 window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
fc <- forecast(fit, h = 12)
fc$future_effects
#> $adha
#>        event     alpha         se method    ratio
#> 1 2026-05-27 0.9321438 0.05940481  wmean 2.539948
#> 
# scenario: the next Eid al-Adha doubles the level
forecast(fit, h = 12, level2 = list(adha = log(2)))$mean
#>           Jan      Feb      Mar      Apr      May      Jun      Jul      Aug
#> 2025                                                                        
#> 2026 20.75696 20.90135 20.97904 21.02075 36.34718 26.79737 21.06149 21.06492
#>           Sep      Oct      Nov      Dec
#> 2025                            20.48986
#> 2026 21.06676 21.06774 21.06827         
```
