# lunarcast 0.3.0

* `lunarcast()` now finds the holidays that affect a series. By default it
  tries the moving holidays of `country`, or one holiday of each calendar if
  no country is given, and keeps those that lower the AICc by at least
  `detect`.
* Weekly, daily, hourly and other regular series can be modelled. Give them
  as a tsibble or as a data frame with a date or time column.
* `holiday_dates()` covers Islamic, Chinese, Korean, Vietnamese, Hindu,
  Hebrew and Christian holidays. New `holiday_catalog()` and
  `country_holidays()`.
* The Indonesian dates of Eid al-Fitr and Eid al-Adha follow the decisions of
  the Ministry of Religious Affairs, with projections up to 2050.
* New `benchmark_models()` to compare standard forecasting methods, for
  example when a series has no calendar effect.
* Holiday effects on the log scale are estimated by maximum likelihood, and
  prediction intervals include the uncertainty of future holiday effects.
  `forecast()` gives 80% and 95% intervals and gains `fan` and `biasadj`.
* New level-2 rule `"local"`, a local level model for the holiday effects.
* `calvar_classic()` takes descriptive values: `trend = "linear"` or
  `"stochastic"`, `season = "dummies"`, `"fourier"` or `"sarima"`, and
  `design = "month"`, `"leadlag"` or `"window"`. The old values still work.
  The number of Fourier harmonics is chosen by AICc.
* `autoplot()`, `tidy()`, `glance()` and `augment()` methods.
* New data sets `trends_id`, `china_trade` and `india_iip`.
* New articles on holiday calendars, data frequencies and case studies.
* Suhartono, Andra Eka Wijayanti and Dimas Wahyu Saputra are now authors.

# lunarcast 0.2.0

* `calvar_classic()` gains `design`: a holiday-month dummy, lead and lag
  dummies, or proportional windows.
* `calvar_classic_all()` can fit several designs at once.
* `lunarcast()` accepts several windows per holiday.
* `rolling_summary()` reports the mean of the yearly RMSEs.

# lunarcast 0.1.1

* The trend type is chosen by KPSS tests by default.
* Every fitted ARIMA model is checked for stationarity and invertibility.
* The precision-weighted level-2 rule ignores occurrences without a standard
  error.

# lunarcast 0.1.0

* First version.
