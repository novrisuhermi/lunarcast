# Plot calendar variation models with ggplot2

[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
methods that return ggplot2 plots, which can be modified with the usual
ggplot2 functions. For a fitted
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
model the plot shows the estimated effect of every occurrence of each
holiday with a two-level effect, with its interval, and the forecast of
the effect of the next occurrence. If all effects are constant, these
are shown, the same for every occurrence. For a forecast from
[`forecast.lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/forecast.lunarcast.md)
or
[`forecast.calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/forecast.calvar_classic.md)
it shows the series, the point forecasts and the prediction intervals on
a time axis in dates, with the dates of the holidays as dashed vertical
lines.

## Usage

``` r
# S3 method for class 'lunarcast'
autoplot(object, holiday = NULL, level = 95, ...)

# S3 method for class 'lunarcast_forecast'
autoplot(object, include = NULL, show_holidays = TRUE, ...)
```

## Arguments

- object:

  A `lunarcast` object or a forecast from a calendar variation model.

- holiday:

  Names of the holidays to show (default: every holiday with a two-level
  effect or, if there is none, every holiday).

- level:

  Confidence level (percent) of the intervals of the effects.

- ...:

  Not used.

- include:

  Number of past observations to show (default: all).

- show_holidays:

  If `TRUE` (default), the dates of the holidays are drawn as dashed
  vertical lines.

## Value

A `ggplot` object.

## Examples

``` r
y   <- window(sapi, start = c(2012, 1))
fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
                 window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
autoplot(fit)

autoplot(forecast(fit, h = 12), include = 48)
```
