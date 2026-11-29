# Changelog

## lunarcast 0.3.0

### Authors

- Suhartono, Andra Eka Wijayanti and Dimas Wahyu Saputra join as
  authors.

### Method

- With `share = "level"` the model is now estimated by Gauss-Newton
  iterations instead of two fixed-point updates of the mapped window
  shares. The effects are the maximum likelihood estimates of the stated
  model and their standard errors account for the mapping; the standard
  errors of occurrences whose window is split between two periods were
  too large before. Estimates and forecasts change slightly.
- Prediction intervals: the uncertainty of the holiday effects is
  propagated with the delta method; the variance of a future effect is
  the cross-validated error of the level-2 rule net of the estimation
  error of the effects it was evaluated on; the estimation error of an
  occurrence whose window continues into the forecast period is
  included.
- New level-2 rule `level2 = "local"`: a local level model for the
  effects that weights every effect by its standard error and gives a
  model-based variance for future effects. It is not among the
  candidates of `"auto"`.
- A two-level occurrence at the edge of the sample of which at most half
  of the window is observed now shares the effect of the nearest
  estimated occurrence; its observed days were left unexplained before.
- [`forecast()`](https://generics.r-lib.org/reference/forecast.html) for
  `lunarcast` objects accepts several `level`s (default 80 and 95
  percent, as in ‘forecast’; it was 95), `fan = TRUE` and
  `biasadj = TRUE` for mean instead of median forecasts.

### Automatic detection, other frequencies and fallbacks

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  finds out which holidays affect a series. By default
  (`holidays = "auto"`) it tries the moving holidays of `country`
  ([`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md),
  about 45 countries) or, without a country, one holiday of every
  calendar; holiday names from
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
  or a list of dates work as before. A holiday whose effect is chosen
  automatically is kept only if it lowers the AICc by at least `detect`
  (10), with a fixed seasonal pattern in both models. The printed
  summary starts with the holidays found, their windows, effects and
  AICc gains, and the holidays not found.
- Weekly, daily, hourly and other regular data, given as a tsibble or a
  data frame with a date or time column: window regressors relative to
  the shorter of the window and the period, Fourier seasonality for the
  day, the week and the year, selection by AICc. See the article
  “Frequencies, automatic detection and fallbacks”.
- When no holiday is found the model has no holiday regressors, and the
  new
  [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md)
  compares standard models (seasonal naive, ARIMA, exponential
  smoothing, STL, Theta) on held-out data.
- Clearly seasonal monthly and quarterly series keep seasonal dummies
  while the holidays are selected, so that a holiday cannot stand in for
  the seasonal pattern.

### Classical model

- The number of Fourier harmonics (`K`) is chosen by AICc by default
  (`K = "auto"`); a fixed number from 1 to s/2 - 1 can still be given.

- The structures and designs have descriptive names instead of m1 to m6
  and D1 to D3: `trend = "linear"` or `"stochastic"`,
  `season = "dummies"`, `"fourier"` or `"sarima"`, `design = "month"`,
  `"leadlag"` or `"window"` (the earlier names are still accepted). The
  documentation gives references for every part, and an article section
  checks the regressors against
  [`seasonal::genhol()`](https://rdrr.io/pkg/seasonal/man/genhol.html)
  and the fit against
  [`stats::arima()`](https://rdrr.io/r/stats/arima.html).

### Holiday dates

- New database of moving holidays:
  [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
  now also gives the Islamic holidays of the Umm al-Qura calendar (Eid
  al-Fitr, Eid al-Adha, the first day of Ramadan, the Islamic New Year,
  Mawlid, Isra and Mi’raj), the Chinese New Year, Lantern Festival,
  Qingming, Dragon Boat and Mid-Autumn Festivals, the Korean Seollal and
  Chuseok, the Vietnamese Tet, Diwali, the main Hebrew holidays and
  Easter, Good Friday, Ascension Day, Pentecost and Orthodox Easter.
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
  lists them with the years covered and the sources. The Chinese, Korean
  and Vietnamese dates are computed from astronomical new moons and
  solar terms and agree with the published tables for 1950 to 2050.

- [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
  gains `type = "orthodox"`.

- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
  now documents the source of every date and has the arguments `years`
  and `details`. Official dates are the decisions of the Minister of
  Religious Affairs after the isbat session (Eid al-Fitr since 1962, Eid
  al-Adha since 2004); 2027 follows the joint ministerial decree; 2028
  to 2050 are projected with the Neo-MABIMS visibility criteria, which
  reproduce all official dates since 2022. Chinese New Year dates run
  from 1962 to 2050. All dates of 0.2.0 were confirmed.

- A warning is given when the holiday dates do not span the series or
  the forecast period; such occurrences were silently left out before.

### Graphics, tidy data and other packages

- Forecasts are named after the model, e.g. “lunarcast: idul_adha
  (two-level), idul_fitri (constant); stochastic trend + no seasonality;
  ARIMA(5,1,1) errors”, and
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  shows this description below the title. Printed models report the
  error model as “Errors: ARIMA(5,1,1) (regression with ARIMA errors)”,
  [`glance()`](https://generics.r-lib.org/reference/glance.html) has a
  column `errors`, and the level-2 rule is described in words.
- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  methods (ggplot2): the effect of every occurrence of a holiday for a
  fitted model, and forecasts with prediction intervals on a date axis
  with the holidays marked. Forecasts now have the class
  `c("lunarcast_forecast", "forecast")`.
- [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html) and
  [`augment()`](https://generics.r-lib.org/reference/augment.html)
  methods (generics, as used by broom) for `lunarcast` and
  `calvar_classic` models.
- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md),
  [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md),
  [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md),
  [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
  and
  [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
  accept a tsibble with one monthly or quarterly series.

### Data and case studies

- New data sets `trends_id` (Google Trends index of seven Indonesian
  keywords), `china_trade` (exports and imports of China) and
  `india_iip` (industrial production of India).
- New articles on the package website: case studies for Indonesia, China
  and India, and an overview of the holiday calendars. All figures of
  the vignettes, articles and README are drawn with ggplot2.
- The guide in Bahasa Indonesia was removed.

### Other changes

- Inputs are checked:
  [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  stops with a clear message for series with missing values, fewer than
  three years, or non-positive values on the log scale, and for invalid
  dates and windows.
- New methods [`fitted()`](https://rdrr.io/r/stats/fitted.values.html)
  and [`residuals()`](https://rdrr.io/r/stats/residuals.html) for
  `lunarcast` and `calvar_classic` objects.
- The help pages are now rendered from Markdown (code and links were
  shown as plain text before) and every exported function has an example
  that runs in a few seconds.
- The comparison with the classical model moved from a vignette to an
  article on the package website, because it takes several minutes to
  run. The other vignettes use fixed specifications and build in
  seconds.
- The stored rolling-origin forecasts of the lunarcast models were
  recomputed with this version. Over the test years 2012 to 2025 the
  RMSE of the default model is 4.93 (4.94 with version 0.2.0) and 8.54
  in holiday months (8.30). \# lunarcast 0.2.0

### Proportional windows and lead-lag dummies

- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  has a new argument `design` for the calendar part of the classical
  model: `"dummy"` (the holiday-month dummy, as before), `"leadlag"`
  (dummies for the period before, of and after the holiday) and
  `"window"` (proportional window regressors, Bell and Hillmer, 1983:
  the share of the days of each window that falls in a period, one
  effect per window). The default windows are the `w` days before the
  holiday, with `w` chosen by AICc from 7, 14, 21 and 28
  (`window_grid`), and the holiday with the three following days.
- [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
  fits the six structures for one or several designs;
  `design = c("dummy", "leadlag", "window")` gives 18 models. With an
  automatic window, the length chosen by most structures is used for all
  six. The results reproduce the analysis of
  `calendar_variation_model_all_v2.Rmd` exactly.
- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  accepts several windows for one holiday, e.g.
  `window = list(adha = list(before = c(-14, -1), holiday = c(0, 3)))`.
  The holiday is split into parts with their own window regressor,
  effect type and level-2 rule.
- [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  also reports the mean of the yearly RMSEs (`mean_year`).
- Windows are printed with their signs, e.g. `[-14, -1] days`.
- Rolling-origin results for `sapi` (14 test years) now include the
  lead-lag and window designs and a lunarcast model with the two
  classical windows. Proportional windows improve every classical
  structure (m6: RMSE 7.30 instead of 7.95) but remain far from
  lunarcast (4.94). Splitting Eid al-Adha into the two classical windows
  inside lunarcast is less accurate (7.76) than the single window it
  chooses by AICc, so the default is unchanged.

## lunarcast 0.1.1

- The trend type now follows KPSS tests by default (`trend = "auto"`): a
  stochastic trend is always a candidate and a deterministic linear
  trend only when the tests indicate trend stationarity. This avoids
  extrapolating a straight line when the slope of a series has changed.
  `trend = "cv"` compares both trend types by cross-validation, as in
  0.1.0.
- Every ARIMA model, including those refitted during cross-validation,
  must be stationary and invertible; a fit that is not is re-estimated
  by maximum likelihood. Fitting no longer produces “NaNs produced” or
  “MA part of model is not invertible” warnings.
- The precision-weighted level-2 rule (`wmean`) ignores occurrences
  without a standard error.
- The vignettes are published already run and rendered, as on CRAN, at
  <https://novrisuhermi.github.io/lunarcast/vignettes/>.
- Rolling-origin results for `sapi` updated: RMSE 4.94 (was 5.00); the
  2025 forecast error drops from 4.40 to 1.83.

## lunarcast 0.1.0

First release.

### Models

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
  fits the automatic two-level calendar variation model: window
  regressors for moving holidays, multiplicative effects with a
  log-scale mapping of window shares, occurrence-specific (two-level) or
  constant effects, and a regression with ARIMA errors whose trend and
  seasonal structure is chosen by calendar-aware cross-validation with a
  one-standard-error rule. Outliers (AO, LS, TC) can be detected outside
  holiday periods.
- [`forecast()`](https://generics.r-lib.org/reference/forecast.html)
  builds future holiday regressors from the dates, forecasts the effect
  of new occurrences with the selected level-2 rule and supports
  scenarios through `level2`.
- [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)
  returns the effect of every holiday occurrence.
- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  and
  [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
  fit the classical calendar variation model (holiday-month dummy,
  constant effect) with the six structures m1 to m6.

### Holidays and regressors

- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
  gives Indonesian dates of Eid al-Adha, Eid al-Fitr and the Chinese New
  Year (2004 to 2027);
  [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
  computes Easter-based holidays;
  [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
  turns any dates into window regressors.

### Evaluation

- [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md),
  [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  and
  [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md).

### Data and documentation

- Data set `sapi` (Google Trends interest in “sapi”, 2004 to 2025).
- Vignettes: getting started, theory, classical model versus lunarcast,
  and a guide in Indonesian.
