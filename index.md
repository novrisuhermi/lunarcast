# lunarcast

**lunarcast** forecasts monthly, quarterly, weekly and daily time series
that react to **moving holidays**: holidays whose Gregorian date changes
every year, such as Eid al-Fitr, Eid al-Adha, the Chinese New Year and
Easter. Most of them follow the moon, hence the name.

The classical *calendar variation model* puts a dummy for the holiday
month into a regression with ARIMA errors and assumes the same effect
every year. lunarcast relaxes each of its assumptions:

- **Window regressors.** A holiday affects the days around it, so the
  effect is spread over the months in proportion to the days of a window
  around the holiday that fall in each month. The window is selected
  from the data, and a holiday can also have several windows with their
  own effects, such as the days before it and the holiday itself.
- **Two-level effects.** Every occurrence of a holiday gets its own
  effect (level 1), and the effect of the next occurrence is forecast
  from the sequence of past effects (level 2), with its uncertainty.
- **Calendar-aware selection.** After the calendar part has been
  specified, so that the seasonal part cannot absorb the holiday effect,
  the trend type is chosen by KPSS tests and the seasonality (none,
  Fourier terms, dummies or seasonal ARIMA, the building blocks of the
  six classical structures) by cross-validated forecasts with a
  one-standard-error rule.

The classical model is included too
([`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)),
as a benchmark and as a special case of lunarcast, with three calendar
designs: a holiday-month dummy, lead and lag dummies for the months
before and after, and proportional windows (Bell and Hillmer, 1983).

## Installation

Install lunarcast from
[CRAN](https://CRAN.R-project.org/package=lunarcast):

``` r

install.packages("lunarcast")
```

or the development version from GitHub:

``` r

# install.packages("pak")
pak::pak("novrisuhermi/lunarcast")
```

The version on CRAN comes with the vignettes
(`browseVignettes("lunarcast")`), which are also online at
<https://novrisuhermi.github.io/lunarcast/articles/>.

lunarcast needs R 4.2 or later and builds on the
[forecast](https://pkg.robjhyndman.com/forecast/) and
[ggplot2](https://ggplot2.tidyverse.org) packages.

## Example

`sapi` is the monthly Google Trends index for “sapi” (cattle) in
Indonesia. Searches peak before Eid al-Adha, when cattle are bought for
the sacrifice.

The fully automatic model needs only the series: lunarcast also finds
the holidays. Without a country it tries one holiday of every calendar;
with `country` it tries the moving holidays of that country, with their
official dates where the package has them. It keeps the holidays that
have an effect, chooses their windows and types of effect, and then the
trend and the seasonality:

``` r

library(lunarcast)
fit <- lunarcast(sapi, country = "Indonesia")   # fully automatic, about a minute
fit
#> lunarcast: automatic calendar variation model
#> Monthly data, 263 observations from 2004-01 to 2025-11
#> Candidates: the moving holidays of Indonesia
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   idul_fitri        constant  window [-28, 0] days; effect x1.17 (+17%); AICc gain 21.8
#>   idul_adha         two-level window [-3, +7] days; effects x0.66 to x3.74, next x2.56; AICc gain 394.0
#>   not found: chinese_new_year (AICc gain -1.6), easter (AICc gain  1.5)
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -281.4
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE    SE
#>        stochastic trend + seasonal ARIMA(2,0,0) 4.52 1.003
#>  stochastic trend + Fourier terms (2 harmonics) 4.75 0.717
#>               stochastic trend + no seasonality 4.83 0.686
#>             stochastic trend + seasonal dummies 5.06 0.785
#> 
#> Effect of every occurrence of idul_adha; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event  alpha     se ratio
#>  2004-02-01 -0.242 0.1925 0.785
#>  2005-01-21  0.132 0.1112 1.141
#>  2006-01-10 -0.193 0.1042 0.825
#>  2006-12-31 -0.419 0.2082 0.658
#>  2007-12-20  0.217 0.0991 1.242
#>  2008-12-08  0.265 0.0991 1.303
#>  2009-11-27  0.535 0.1413 1.707
#>  2010-11-17  0.519 0.1000 1.680
#>  2011-11-06  0.600 0.1002 1.822
#>  2012-10-26  0.857 0.1205 2.357
#>  2013-10-15  0.968 0.0996 2.632
#>  2014-10-05  0.885 0.0998 2.422
#>  2015-09-24  1.084 0.1122 2.957
#>  2016-09-12  1.137 0.0992 3.116
#>  2017-09-01  1.319 0.1179 3.741
#>  2018-08-22  1.120 0.0991 3.064
#>  2019-08-11  1.149 0.1000 3.155
#>  2020-07-31  1.026 0.1280 2.791
#>  2021-07-20  0.998 0.0991 2.712
#>  2022-07-10  0.952 0.0994 2.592
#>  2023-06-29  1.150 0.1218 3.158
#>  2024-06-17  0.887 0.0992 2.427
#>  2025-06-06  0.849 0.1008 2.337
```

lunarcast found both Eids and no effect of the Chinese New Year or
Easter. Eid al-Adha is spread over a window from 3 days before to 7 days
after the holiday, with an effect that differs every year; Eid al-Fitr
has a constant effect over the last four weeks of Ramadan. Data of other
frequencies (weekly, daily, hourly, …) work the same way; see the
article [Frequencies, automatic detection and
fallbacks](https://novrisuhermi.github.io/lunarcast/articles/frequencies.html).

``` r

autoplot(fit)
```

![Estimated Eid al-Adha effect for every occurrence with 95% intervals
and the forecast for
2026](https://raw.githubusercontent.com/novrisuhermi/lunarcast/main/man/figures/README-effects-1.png)

The effect of Eid al-Adha grew from almost nothing in 2004 to more than
three times the usual level and has declined since; the open circle is
the forecast for the next occurrence.

``` r

fc <- forecast(fit, h = 13)
autoplot(fc, include = 60)
```

![Forecast of the sapi series with a 95%
interval](https://raw.githubusercontent.com/novrisuhermi/lunarcast/main/man/figures/README-forecast-1.png)

``` r

fc$future_effects
#> $idul_adha
#>        event     alpha         se method    ratio
#> 1 2026-05-27 0.9391679 0.06220283  wmean 2.557852
```

Scenarios fix the effect of the next occurrence:

``` r

sc <- forecast(fit, h = 13, level2 = list(idul_adha = log(2)))   # doubles the level
round(cbind(model = fc$mean, scenario = sc$mean)[5:7, ], 1)
#>      model scenario
#> [1,]  21.3     21.3
#> [2,]  45.2     36.6
#> [3,]  30.0     26.8
```

The classical model in one line, here with a stochastic trend and
seasonal ARIMA errors:

``` r

calvar_classic(sapi, holiday_dates("idul_adha"), trend = "stochastic", season = "sarima")
#> Classical calendar variation model: stochastic trend + seasonal ARIMA 
#> Holiday design: holiday-month dummy 
#> Errors: ARIMA(1,1,1)(1,0,2)[12] (regression with ARIMA errors), AICc = 1708.9
#> Holiday effects (same every year, original scale):
#>     term estimate   se
#>  holiday    18.92 2.01
```

## How it works

[![Five steps of lunarcast on glass cards: the dates of Eid al-Adha
drift through the year; a window around the holiday is split between
July and August; the effect of every occurrence is estimated and the
next one forecast; the trend and seasonality are chosen by
cross-validation; the forecasts follow the holiday into the right
month.](https://raw.githubusercontent.com/novrisuhermi/lunarcast/main/man/figures/README-pipeline-1.svg)](https://novrisuhermi.github.io/lunarcast/how-it-works.png)

On the log scale the model is a regression with ARIMA errors:

``` text
log(series) = holiday effects x window shares
              + trend, seasonality and outliers
              + ARIMA error
```

The window share of a period is the fraction of the days of a holiday
window that fall in that period, mapped to the log scale. Every
occurrence of a holiday has its own effect, and the model is estimated
by maximum likelihood (Gauss–Newton iterations). The next effect is
forecast from the past effects, with a rule chosen by cross-validation
among the mean, a precision-weighted mean, a random walk, exponential
smoothing and damped Holt.

The full explanation, with the equations and written to be read without
prior knowledge of calendar effects, is in the article [How lunarcast
works](https://novrisuhermi.github.io/lunarcast/articles/theory.html)
and in
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md).

## Does it forecast better?

Fourteen test years (2012 to 2025) of rolling-origin forecasts of `sapi`
(see the article [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html)):

``` R
Model                                                                 RMSE   RMSE, holiday months
------------------------------------------------------------------  ------  ---------------------
Classical: linear trend, seasonal dummies, holiday-month dummy       10.42                  27.12
Classical: stochastic trend, seasonal ARIMA, holiday-month dummy      7.92                  20.24
Classical: stochastic trend, seasonal ARIMA, proportional windows     7.30                  19.66
lunarcast (default)                                                   5.49                  11.70
lunarcast, structure chosen by AICc                                   5.65                  11.51
lunarcast, both Eids always in the model (detect = Inf)               5.01                   8.94
```

These results come from a single series; they show what the method can
do, not a general ranking.

## Functions

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md):
  automatic two-level calendar variation model
- [`forecast()`](https://generics.r-lib.org/reference/forecast.html):
  forecasts with prediction intervals, and scenarios
- [`summary()`](https://rdrr.io/r/base/summary.html),
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`fitted()`](https://rdrr.io/r/stats/fitted.values.html),
  [`residuals()`](https://rdrr.io/r/stats/residuals.html),
  [`AIC()`](https://rdrr.io/r/stats/AIC.html) and the other extractor
  functions of R
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html),
  [`augment()`](https://generics.r-lib.org/reference/augment.html):
  ggplot2 graphics and tidy data frames
- [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md):
  effect of every holiday occurrence
- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md),
  [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md):
  classical model: six trend and seasonal structures with a
  holiday-month dummy, lead and lag dummies or proportional windows
- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md),
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md),
  [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md):
  dates of moving holidays in the Islamic, Chinese, Korean, Vietnamese,
  Hindu, Hebrew and Christian calendars, with their sources
- [`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md):
  the candidate holidays of a country for the automatic detection
- [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md):
  standard models (seasonal naive, ARIMA, ETS, STL, Theta) for
  comparison or when there is no calendar variation
- [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md):
  window regressors from any vector of dates
- [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md),
  [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md):
  calendar-aware rolling-origin evaluation
- [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md):
  RMSE, MAE, MAPE and sMAPE

## Learn more

The articles of the package website,
<https://novrisuhermi.github.io/lunarcast/>:

- [Get started with
  lunarcast](https://novrisuhermi.github.io/lunarcast/articles/lunarcast.html):
  a complete analysis step by step, with ggplot2 graphics, tidy
  summaries and tsibbles.
- [How lunarcast
  works](https://novrisuhermi.github.io/lunarcast/articles/theory.html):
  the theory, with equations.
- [Holiday
  calendars](https://novrisuhermi.github.io/lunarcast/articles/holiday-calendars.html):
  the moving holidays in the package and how they move through the
  Gregorian year.
- [From the classical model to
  lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html):
  the classical models and the rolling-origin evaluation.
- Case studies: [Ramadan and Eid in
  Indonesia](https://novrisuhermi.github.io/lunarcast/articles/case-indonesia.html),
  [Chinese New Year in China’s foreign
  trade](https://novrisuhermi.github.io/lunarcast/articles/case-china.html)
  and [Diwali in India’s industrial
  production](https://novrisuhermi.github.io/lunarcast/articles/case-india.html).

The first two are also vignettes of the package
(`browseVignettes("lunarcast")`); the website has the reference of every
function as well.

## Citation

``` R
Suhermi N, Suhartono, Wijayanti A, Saputra D (2026). _lunarcast:
Calendar Variation Models for Time Series with Moving Holidays_.
doi:10.32614/CRAN.package.lunarcast
<https://doi.org/10.32614/CRAN.package.lunarcast>, R package version
0.3.1, <https://github.com/novrisuhermi/lunarcast>.
```

## Code of Conduct

Please note that the lunarcast project is released with a [Contributor
Code of
Conduct](https://novrisuhermi.github.io/lunarcast/CODE_OF_CONDUCT.html).
By contributing to this project, you agree to abide by its terms.

## License

This package is free and open source software, licensed under GPL (\>=
3).
