# Changelog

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
