# Automatic two-level calendar variation model

Fits a regression with ARIMA errors in which moving holidays enter
through window regressors and may have a different effect at every
occurrence, and selects the whole specification automatically.

## Usage

``` r
lunarcast(
  y,
  holidays = "auto",
  country = NULL,
  effect = "auto",
  window = "auto",
  detect = 10,
  grid = list(pre = c(0, 3, 7, 14, 28), post = c(0, 3, 7, 14)),
  level2 = "auto",
  k = 3,
  lambda = 0,
  share = c("level", "linear"),
  trend = c("auto", "cv", "none", "deterministic", "stochastic"),
  season = c("auto", "none", "dummy", "fourier", "stochastic"),
  select = c("cv", "aicc"),
  cv_years = 5,
  cv_rule = c("1se", "min"),
  outliers = FALSE,
  cval = 3.5,
  xreg = NULL,
  min_events = 6,
  ...
)
```

## Arguments

- y:

  The series, without missing values and positive when `lambda = 0`: a
  monthly or quarterly `ts` covering at least three years, or a tsibble
  or data frame with a date or time column for monthly, weekly, daily or
  sub-daily data (see the section on data frequency).

- holidays:

  The holidays to consider. `"auto"` (default) lets lunarcast find them:
  it tries the moving holidays of `country` (see
  [`country_holidays()`](https://novrisuhermi.github.io/lunarcast/reference/country_holidays.md))
  or, without a country, one holiday of every calendar in
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
  (Islamic dates of the Umm al-Qura calendar), and keeps those with an
  effect. Alternatively a character vector of names from
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md),
  or a named list of `Date` vectors, e.g.
  `list(adha = holiday_dates("idul_adha"))`. The dates should cover the
  series and the period to be forecast; a warning is given otherwise.

- country:

  Country whose moving holidays are the candidates when
  `holidays = "auto"`, for example `"Indonesia"`, `"China"` or `"KR"`.
  Giving the country is recommended: it uses the official dates where
  the package has them (such as the Indonesian dates of Eid) and tries
  fewer candidates.

- effect:

  `"auto"`, `"constant"` or `"two-level"`, or a named list.

- window:

  `"auto"` or `c(pre, post)` in days, or a named list with one entry per
  holiday. An entry may itself be a named list of several windows, e.g.
  `list(adha = list(before = c(-14, -1), holiday = c(0, 3)))` for the
  days before the holiday and the holiday itself; the holiday is then
  split into parts (`adha_before`, `adha_holiday`) with one proportional
  window regressor and one effect each. Settings in `effect` and
  `level2` given for `adha` apply to every part. In monthly and
  quarterly data usually only one part can have a two-level effect,
  since the parts often fall in the same month.

- detect:

  Minimum decrease of the AICc for a holiday whose effect is chosen
  automatically to be kept (default 10, which guards against effects
  found by chance in the search over windows). The decrease is computed
  with a fixed seasonal pattern in both models. Holidays that do not
  reach it are reported as not found; with `Inf` every holiday is kept.
  When no holiday is found the model has no holiday regressors, and
  [`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md)
  compares it with standard models.

- grid:

  List with candidate `pre` and `post` offsets (days, \>= 0). The
  default suits monthly data; for daily data a finer grid, for example
  `list(pre = 0:14, post = 0:7)`, finds the window more precisely.

- level2:

  Rule that forecasts the effect of the next occurrence: `"auto"`
  (default, the best of the next five by cross-validation), `"mean"`,
  `"wmean"` (precision-weighted mean), `"rw"`, `"ses"`, `"holt"`
  (damped), `"local"` (local level model for the effects that accounts
  for their standard errors) or a fixed log effect, or a named list.

- k:

  Number of recent occurrences used by `"mean"` and `"wmean"`.

- lambda:

  Box-Cox parameter; `0` (default) gives multiplicative effects, `NULL`
  none.

- share:

  `"level"` maps window shares to the log scale (only for `lambda = 0`);
  `"linear"` uses them as they are.

- trend:

  `"auto"` (default): KPSS tests decide whether the series is
  trend-stationary; a deterministic trend is a candidate only if they
  do, a stochastic trend (differencing) always. `"cv"` compares
  deterministic and stochastic trends by cross-validation. `"none"`,
  `"deterministic"` or `"stochastic"` fix the trend.

- season:

  `"auto"`, `"none"`, `"dummy"`, `"fourier"` or `"stochastic"`.

- select:

  `"cv"` compares the candidate structures (the trends allowed by
  `trend`, each with no, Fourier, dummy or stochastic seasonality) by
  one-year-ahead forecasts from `cv_years` origins one year apart at the
  end of the sample; `"aicc"` chooses the trend by KPSS tests and the
  seasonality by AICc.

- cv_years:

  Number of forecast origins for `select = "cv"` (fewer if the series is
  short: the first origin needs four years of data).

- cv_rule:

  `"1se"` (default) takes the simplest structure whose CV-RMSE is within
  one standard error (across forecast origins) of the smallest; `"min"`
  takes the structure with the smallest CV-RMSE.

- outliers:

  If `TRUE`, additive outliers, level shifts and temporary changes are
  detected outside the periods of two-level holidays.

- cval:

  Critical \|t\| value for outliers.

- xreg:

  Optional extra regressors (a vector, matrix or data frame) with at
  least `length(y)` rows. To forecast `h` periods it needs
  `length(y) + h` rows: those beyond `length(y)` hold the future values.

- min_events:

  Minimum number of occurrences for a two-level effect.

- ...:

  Passed to
  [`forecast::auto.arima()`](https://pkg.robjhyndman.com/forecast/reference/auto.arima.html).

## Value

An object of class `"lunarcast"`: a list with, among others, the fitted
regression with ARIMA errors of the last Gauss-Newton step (`fit`), the
selected windows (`window`), effect types (`effect`) and structure
(`structure`), the occurrence effects (`effects`, see
[`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)),
the level-2 rules (`level2`), the cross-validation table (`cv`) and
whether the estimation converged (`converged`). Methods:
[`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) (the same
figure as
[autoplot()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-autoplot.md)),
[forecast()](https://novrisuhermi.github.io/lunarcast/reference/forecast.lunarcast.md),
[coef()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md),
[fitted()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md),
[residuals()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
and
[tidy()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md).

## Model

On the log scale (`lambda = 0`), with \\z_t = \log y_t\\, \$\$z_t =
\sum_h \sum_j \alpha\_{hj}\\\tilde w\_{hj,t} + \mathbf{x}\_t^\top
\boldsymbol\beta + N_t,\$\$ where \\w\_{hj,t}\\ is the share of the
window \\\[D\_{hj} + a_h, D\_{hj} + b_h\]\\ around occurrence \\j\\ of
holiday \\h\\ that falls in period \\t\\, mapped to the log scale by
\\\tilde w = \log\\1 + (e^{\alpha} - 1) w\\ / \alpha\\;
\\\mathbf{x}\_t\\ holds the trend, seasonal and outlier regressors and
\\N_t\\ is an ARIMA process. With a *constant* effect \\\alpha\_{hj} =
\alpha_h\\; with a *two-level* effect every occurrence has its own
\\\alpha\_{hj}\\ (level 1) and the effect of the next occurrence is
forecast from the sequence of past effects (level 2), in the spirit of
the two-level calendar variation models of Suhartono, Lee and Prastyo
(2015). See
[`vignette("theory", package = "lunarcast")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md).

## Estimation

With `share = "level"` the model is nonlinear in the effects, because
the mapped shares \\\tilde w\\ depend on \\\alpha\\. It is estimated by
Gauss-Newton iterations: the calendar component \\g(\alpha, w) =
\log\\1 + (e^{\alpha} - 1) w\\\\ is linearized around the current
effects, the linearized model is fitted as a regression with ARIMA
errors, and the steps are repeated until the effects no longer change.
The estimates are therefore maximum likelihood estimates of the model
above, and their standard errors take the mapping into account. A
warning is given if the steps do not settle. An occurrence at the edge
of the sample of which at most half of the window is observed shares the
effect of the nearest estimated occurrence.

## Data frequency

Monthly and quarterly data can be a `ts`. Weekly, daily and sub-daily
data (hourly, minutes or any regular step) must be a tsibble, or a data
frame with one `Date` or `POSIXct` column and one numeric column, so
that the holidays can be placed in time. The rules: (1) a window
regressor is the share of the window in a period, relative to the window
for monthly and quarterly data (Bell and Hillmer, 1983) and relative to
the shorter of the window and the period for weekly and finer data, so
that a day or an hour inside the window gets the whole effect; (2) the
seasonality of monthly and quarterly data is none, Fourier terms,
dummies or seasonal ARMA errors, chosen by cross-validation; for weekly
and finer data it is Fourier terms for the periods of one day, one week
and one year (those covered at least twice), with harmonics chosen by
AICc; (3) the holidays of weekly and finer data are selected given a
preliminary seasonal structure. The article "Frequencies, automatic
detection and fallbacks" on the package website gives the details.

## Automatic specification

\(1\) a preliminary trend type by KPSS tests; (2) constant versus
two-level effect and (3) the window of every holiday by AICc on a grid
(coordinate-wise, linear window shares, non-seasonal ARIMA errors). A
two-level effect is considered only if the effect of every occurrence
can be told apart from the other regressors (variance inflation factors
of at most 10), which is not the case, for example, when two holidays
with two-level effects fall in the same month of one year. A holiday
that always falls in the same month (or quarter) of the series has a
constant effect; (3b) which holidays have an effect at all: a holiday
whose effect is chosen automatically is kept only if it lowers the AICc
by `detect`; (4) optionally outliers outside two-level holiday periods;
(5) the trend and seasonal structure: the trend type follows KPSS tests
(a deterministic trend is considered only if they indicate trend
stationarity) and the seasonality is chosen by calendar-aware
cross-validation with a one-standard-error rule (`select = "cv"`), or by
AICc (`select = "aicc"`, and for series of less than five years, which
are too short for cross-validation); (6) the final ARIMA order by
[`forecast::auto.arima()`](https://pkg.robjhyndman.com/forecast/reference/auto.arima.html)
(for stochastic seasonality the seasonal order comes from a small grid);
(7) the level-2 rule by one-step-ahead cross-validation on the sequence
of occurrence effects.

## References

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526-534.
[doi:10.1080/01621459.1983.10478005](https://doi.org/10.1080/01621459.1983.10478005)

Hyndman, R. J. and Khandakar, Y. (2008). Automatic time series
forecasting: the forecast package for R. *Journal of Statistical
Software*, 27(3), 1-22.
[doi:10.18637/jss.v027.i03](https://doi.org/10.18637/jss.v027.i03)

Suhartono, Lee, M. H. and Prastyo, D. D. (2015). Two levels ARIMAX and
regression models for forecasting time series data with calendar
variation effects. *AIP Conference Proceedings*, 1691, 050026.
[doi:10.1063/1.4937108](https://doi.org/10.1063/1.4937108)

## See also

[`forecast.lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/forecast.lunarcast.md),
[`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md),
[`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
for the classical model and
[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
for evaluation.

## Examples

``` r
y   <- window(sapi, start = c(2012, 1))
hol <- list(adha = holiday_dates("idul_adha"))
# a fixed window and structure keep the example fast
fit <- lunarcast(y, hol, window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
fit
#> lunarcast: automatic calendar variation model
#> Monthly data, 167 observations from 2012-01 to 2025-11
#> 
#> Calendar effects:
#>   adha              two-level window [-3, +7] days; effects x2.31 to x3.68, next x2.54
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by the user)
#> Errors: ARIMA(1,1,1) (regression with ARIMA errors), AICc = -227.3
#> 
#> Effect of every occurrence of adha; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event alpha     se ratio
#>  2012-10-26 0.869 0.1084  2.38
#>  2013-10-15 0.923 0.0894  2.52
#>  2014-10-05 0.837 0.0897  2.31
#>  2015-09-24 1.102 0.1008  3.01
#>  2016-09-12 1.149 0.0891  3.15
#>  2017-09-01 1.304 0.1066  3.68
#>  2018-08-22 1.079 0.0892  2.94
#>  2019-08-11 1.134 0.0891  3.11
#>  2020-07-31 0.998 0.1143  2.71
#>  2021-07-20 1.031 0.0890  2.80
#>  2022-07-10 0.973 0.0891  2.65
#>  2023-06-29 1.130 0.1112  3.10
#>  2024-06-17 0.867 0.0893  2.38
#>  2025-06-06 0.870 0.0892  2.39
plot(fit)

forecast(fit, h = 12)
#>          Point Forecast    Lo 80    Hi 80    Lo 95    Hi 95
#> Dec 2025       20.48986 17.69765 23.72259 16.37705 25.63553
#> Jan 2026       20.75696 17.36555 24.81068 15.80068 27.26789
#> Feb 2026       20.90135 17.20442 25.39269 15.51995 28.14870
#> Mar 2026       20.97904 17.08653 25.75832 15.32746 28.71449
#> Apr 2026       21.02075 16.98246 26.01930 15.16897 29.12998
#> May 2026       44.61059 35.44583 56.14496 31.38308 63.41329
#> Jun 2026       29.89791 23.76900 37.60718 21.05087 42.46310
#> Jul 2026       21.06149 16.69779 26.56557 14.76668 30.03969
#> Aug 2026       21.06492 16.60845 26.71718 14.64476 30.29965
#> Sep 2026       21.06676 16.52146 26.86254 14.52694 30.55073
#> Oct 2026       21.06774 16.43668 27.00362 14.41273 30.79568
#> Nov 2026       21.06827 16.35401 27.14149 14.30181 31.03607
# \donttest{
# fully automatic specification with two holidays (about a minute)
hol2 <- list(adha  = holiday_dates("idul_adha"),
             fitri = holiday_dates("idul_fitri"))
auto <- lunarcast(sapi, hol2)
auto
#> lunarcast: automatic calendar variation model
#> Monthly data, 263 observations from 2004-01 to 2025-11
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   adha              two-level window [-3, +7] days; effects x0.66 to x3.73, next x2.57; AICc gain 388.2
#>   fitri             constant  window [-28, +3] days; effect x1.17 (+17%); AICc gain 23.0
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -281.2
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE    SE
#>        stochastic trend + seasonal ARIMA(2,0,0) 4.53 1.029
#>  stochastic trend + Fourier terms (4 harmonics) 5.02 0.801
#>             stochastic trend + seasonal dummies 5.04 0.778
#>               stochastic trend + no seasonality 5.56 0.811
#> 
#> Effect of every occurrence of adha; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event  alpha     se ratio
#>  2004-02-01 -0.228 0.1923 0.796
#>  2005-01-21  0.139 0.1118 1.149
#>  2006-01-10 -0.188 0.1045 0.829
#>  2006-12-31 -0.422 0.2084 0.656
#>  2007-12-20  0.220 0.0995 1.246
#>  2008-12-08  0.269 0.0995 1.309
#>  2009-11-27  0.536 0.1411 1.709
#>  2010-11-17  0.524 0.1005 1.689
#>  2011-11-06  0.606 0.1005 1.832
#>  2012-10-26  0.861 0.1206 2.366
#>  2013-10-15  0.973 0.0999 2.645
#>  2014-10-05  0.886 0.1002 2.424
#>  2015-09-24  1.089 0.1124 2.970
#>  2016-09-12  1.141 0.0995 3.129
#>  2017-09-01  1.317 0.1177 3.733
#>  2018-08-22  1.123 0.0994 3.073
#>  2019-08-11  1.152 0.1003 3.164
#>  2020-07-31  1.025 0.1278 2.787
#>  2021-07-20  1.000 0.0994 2.718
#>  2022-07-10  0.957 0.0998 2.604
#>  2023-06-29  1.149 0.1215 3.155
#>  2024-06-17  0.891 0.0995 2.438
#>  2025-06-06  0.855 0.1012 2.350
# proportional windows before the holiday and for the holiday itself
split <- lunarcast(sapi, hol,
                   window = list(adha = list(before = c(-14, -1),
                                             holiday = c(0, 3))),
                   trend = "stochastic", season = "none")
holiday_effects(split)
#>         holiday      type      event       alpha         se     ratio
#> 1   adha_before  constant       <NA>  0.16768599 0.04760118 1.1825652
#> 2  adha_holiday two-level 2004-02-01 -0.08794637 0.12178171 0.9158100
#> 3  adha_holiday two-level 2005-01-21 -0.05572226 0.13428757 0.9458018
#> 4  adha_holiday two-level 2006-01-10 -0.23085368 0.11453639 0.7938556
#> 5  adha_holiday two-level 2006-12-31 -0.32930082 0.17953626 0.7194266
#> 6  adha_holiday two-level 2007-12-20  0.05494418 0.11784447 1.0564816
#> 7  adha_holiday two-level 2008-12-08  0.23593455 0.11024470 1.2660914
#> 8  adha_holiday two-level 2009-11-27  0.18303207 0.11926024 1.2008529
#> 9  adha_holiday two-level 2010-11-17  0.36862556 0.11935587 1.4457462
#> 10 adha_holiday two-level 2011-11-06  0.62045477 0.10854221 1.8597736
#> 11 adha_holiday two-level 2012-10-26  0.49235400 0.11970524 1.6361632
#> 12 adha_holiday two-level 2013-10-15  0.81785190 0.11893052 2.2656278
#> 13 adha_holiday two-level 2014-10-05  0.91160787 0.10936166 2.4883202
#> 14 adha_holiday two-level 2015-09-24  0.78601805 0.11968597 2.1946401
#> 15 adha_holiday two-level 2016-09-12  1.03845365 0.11311927 2.8248454
#> 16 adha_holiday two-level 2017-09-01  1.07365071 0.11101907 2.9260422
#> 17 adha_holiday two-level 2018-08-22  0.95347299 0.11722023 2.5947054
#> 18 adha_holiday two-level 2019-08-11  1.06159847 0.11310807 2.8909884
#> 19 adha_holiday two-level 2020-07-31  0.94544994 0.13844572 2.5739713
#> 20 adha_holiday two-level 2021-07-20  0.84121849 0.11726543 2.3191912
#> 21 adha_holiday two-level 2022-07-10  0.89822008 0.11126639 2.4552291
#> 22 adha_holiday two-level 2023-06-29  1.05639926 0.13649528 2.8759966
#> 23 adha_holiday two-level 2024-06-17  0.73570423 0.11783500 2.0869512
#> 24 adha_holiday two-level 2025-06-06  0.86503313 0.11001914 2.3750848
# }
```
