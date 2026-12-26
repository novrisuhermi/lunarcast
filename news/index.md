# Changelog

## lunarcast 0.3.1

Corrections:

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  ended with an error (“invalid type (NULL) for variable ‘X’”) for
  monthly and quarterly series in which no holiday has an effect, and
  with `holidays = NULL`. It now returns the model without holidays, and
  [`forecast()`](https://generics.r-lib.org/reference/forecast.html)
  works for each of its structures.
- A candidate holiday that always falls in the same month or quarter,
  such as Qingming in April, disturbed the selection of the other
  holidays, so that `country = "China"` could end with an error.
  Regressors that coincide with the seasonal pattern are now left out of
  the comparisons, and such a holiday can only have a constant effect.
- Two-level effects of several windows of one holiday, or of two
  holidays, that fall in the same month cannot be told apart, and their
  estimates could take any size.
  [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  now chooses a two-level effect only if every occurrence can be
  separated from the other regressors (variance inflation factors of at
  most 10). Fixed settings that lead to such a model give an error or a
  warning.
- The estimation of the holiday effects stopped after eight steps, also
  when it had not settled, and could end with a fit by conditional least
  squares, which has no AICc. It now continues on the likelihood until
  the effects settle. A warning is given if they do not, and the element
  `converged` reports it.
- Models with seasonal differencing had a drift in addition to the
  linear trend, or although no trend was chosen.
- Series of less than five years are too short for cross-validation;
  their seasonality is now chosen by AICc, with a message.
- `outliers = TRUE` used a threshold that was too high by a factor of
  1.5 and did not account for the seasonal pattern.
- [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
  gives a warning if a model fails in some year, and
  [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  if forecasts are missing; before, these years were left out without
  notice.
- Settings in `effect`, `window` and `level2` for a holiday that is not
  in the model give a warning, and an unknown type of effect is an
  error; before, both were ignored. `xreg` is checked as well.
- Scenarios in `forecast(level2 = )` also work for a holiday with a
  constant effect.
- [`tidy()`](https://generics.r-lib.org/reference/tidy.html) recognizes
  the Fourier terms of weekly and daily data, and the dates of Easter
  cover series that start before 1950.

New:

- [`summary()`](https://rdrr.io/r/base/summary.html),
  [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`logLik()`](https://rdrr.io/r/stats/logLik.html) and
  [`nobs()`](https://rdrr.io/r/stats/nobs.html) methods;
  [`AIC()`](https://rdrr.io/r/stats/AIC.html) and
  [`BIC()`](https://rdrr.io/r/stats/AIC.html) work as well.
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  show the effects of a model with constant effects only, instead of an
  error.

Documentation:

- The vignettes show the output of all examples, including the
  comparison of forecasts over 14 years.
- The stored forecasts for `sapi` were computed before the automatic
  detection of holidays was added. They are now those of the current
  version: the RMSE is 5.49 with the default settings (before 4.93) and
  5.01 with `detect = Inf`.
- The article on China described both effects as constant, but that of
  the exports changes over the years.

## lunarcast 0.3.0

CRAN release: 2026-12-24

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  now finds the holidays that affect a series. By default it tries the
  moving holidays of `country`, or one holiday of each calendar if no
  country is given, and keeps those that lower the AICc by at least
  `detect`.
- Weekly, daily, hourly and other regular series can be modeled. Give
  them as a tsibble or as a data frame with a date or time column.
- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
  covers Islamic, Chinese, Korean, Vietnamese, Hindu, Hebrew and
  Christian holidays. New
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
  and
  [`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md).
- The Indonesian dates of Eid al-Fitr and Eid al-Adha follow the
  decisions of the Ministry of Religious Affairs, with projections up to
  2050.
- New
  [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md)
  to compare standard forecasting methods, for example when a series has
  no calendar effect.
- Holiday effects on the log scale are estimated by maximum likelihood,
  and prediction intervals include the uncertainty of future holiday
  effects.
  [`forecast()`](https://generics.r-lib.org/reference/forecast.html)
  gives 80% and 95% intervals and gains `fan` and `biasadj`.
- New level-2 rule `"local"`, a local level model for the holiday
  effects.
- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  takes descriptive values: `trend = "linear"` or `"stochastic"`,
  `season = "dummies"`, `"fourier"` or `"sarima"`, and
  `design = "month"`, `"leadlag"` or `"window"`. The old values still
  work. The number of Fourier harmonics is chosen by AICc.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html) and
  [`augment()`](https://generics.r-lib.org/reference/augment.html)
  methods.
- New data sets `trends_id`, `china_trade` and `india_iip`.
- New articles on holiday calendars, data frequencies and case studies.
- Suhartono, Andra Eka Wijayanti and Dimas Wahyu Saputra are now
  authors.

## lunarcast 0.2.0

- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  gains `design`: a holiday-month dummy, lead and lag dummies, or
  proportional windows.
- [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
  can fit several designs at once.
- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  accepts several windows per holiday.
- [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  reports the mean of the yearly RMSEs.

## lunarcast 0.1.1

- The trend type is chosen by KPSS tests by default.
- Every fitted ARIMA model is checked for stationarity and
  invertibility.
- The precision-weighted level-2 rule ignores occurrences without a
  standard error.

## lunarcast 0.1.0

- First version.
