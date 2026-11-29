# Changelog

## lunarcast 0.3.0

### Authors

- Suhartono, Andra Eka Wijayanti and Dimas Wahyu Saputra join as
  authors. Rob Hyndman is listed as contributor for two internal helpers
  adapted from the ‘forecast’ package.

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
- [`forecast()`](https://rdrr.io/pkg/generics/man/forecast.html) for
  `lunarcast` objects accepts several `level`s (default 80 and 95
  percent, as in ‘forecast’; it was 95), `fan = TRUE` and
  `biasadj = TRUE` for mean instead of median forecasts.

### Holiday dates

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
- [`forecast()`](https://rdrr.io/pkg/generics/man/forecast.html) builds
  future holiday regressors from the dates, forecasts the effect of new
  occurrences with the selected level-2 rule and supports scenarios
  through `level2`.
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
