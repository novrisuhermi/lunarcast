# lunarcast: Calendar Variation Models for Time Series with Moving Holidays

Moving holidays such as Eid al-Fitr, Eid al-Adha, the Chinese New Year
and Easter fall on a different Gregorian date every year, so their
effect on monthly, weekly or daily data moves between periods. lunarcast
finds which holidays affect a series, models their effects with window
regressors, allows them to differ between occurrences (a two-level
model) and selects the trend and seasonal structure of a regression with
ARIMA errors.

## Details

Main functions:

- [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md):
  automatic calendar variation model, which also finds the holidays;
  [`forecast.lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/forecast.lunarcast.md)
  for forecasts and scenarios;
  [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)
  for the effect of every occurrence.

- [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md),
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md),
  [`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md),
  [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
  and
  [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md):
  dates of moving holidays in seven calendars, the candidates of a
  country, and window regressors.

- [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
  and
  [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md):
  the classical model with a constant effect (six trend and seasonal
  structures, three holiday designs).

- [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md),
  [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md),
  [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
  and
  [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md):
  comparison with standard models and evaluation.

- [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html),
  [`tidy()`](https://generics.r-lib.org/reference/tidy.html),
  [`glance()`](https://generics.r-lib.org/reference/glance.html) and
  [`augment()`](https://generics.r-lib.org/reference/augment.html):
  ggplot2 graphics and tidy data frames.

Start with
[`vignette("lunarcast")`](https://novrisuhermi.github.io/lunarcast/articles/lunarcast.md);
the method is explained in
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md).

## References

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526-534.
[doi:10.1080/01621459.1983.10478005](https://doi.org/10.1080/01621459.1983.10478005)

Suhartono, Lee, M. H. and Prastyo, D. D. (2015). Two levels ARIMAX and
regression models for forecasting time series data with calendar
variation effects. *AIP Conference Proceedings*, 1691, 050026.
[doi:10.1063/1.4937108](https://doi.org/10.1063/1.4937108)

## See also

Useful links:

- <https://novrisuhermi.github.io/lunarcast/>

- <https://github.com/novrisuhermi/lunarcast>

- Report bugs at <https://github.com/novrisuhermi/lunarcast/issues>

## Author

**Maintainer**: Novri Suhermi <novri.suhermi@its.ac.id>
([ORCID](https://orcid.org/0000-0002-8016-5803)) \[copyright holder\]

Authors:

- Novri Suhermi <novri.suhermi@its.ac.id>
  ([ORCID](https://orcid.org/0000-0002-8016-5803)) \[copyright holder\]

- Suhartono ([ORCID](https://orcid.org/0000-0002-4194-7220))

- Andra Eka Wijayanti

- Dimas Wahyu Saputra
