# lunarcast

**lunarcast** forecasts monthly and quarterly time series that react to
**moving holidays**: holidays whose Gregorian date changes every year,
such as Eid al-Fitr, Eid al-Adha, the Chinese New Year and Easter. Most
of them follow the moon, hence the name.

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
designs: a holiday-month dummy, lead–lag dummies for the months before
and after, and proportional windows (Bell and Hillmer, 1983).

## Installation

lunarcast is not on CRAN yet. Install the development version from
GitHub:

\
`# install.packages("pak")`\
`pak``::`[`pak`](https://rdrr.io/pkg/pak/man/pak.html)`(``"novrisuhermi/lunarcast"``)`

[`pak::pak()`](https://rdrr.io/pkg/pak/man/pak.html) does not build the
vignettes; read them online at
<https://novrisuhermi.github.io/lunarcast/articles/> or install with:

\
`# install.packages("remotes")`\
`remotes``::`[`install_github`](https://rdrr.io/pkg/remotes/man/install_github.html)`(``"novrisuhermi/lunarcast"``, build_vignettes ``=`` ``TRUE``)`\
[`browseVignettes`](https://rdrr.io/r/utils/browseVignettes.html)`(``"lunarcast"``)`

lunarcast needs R 4.1 or later and builds on the
[forecast](https://pkg.robjhyndman.com/forecast/) and
[ggplot2](https://ggplot2.tidyverse.org) packages.

## Example

`sapi` is the monthly Google Trends index for “sapi” (cattle) in
Indonesia. Searches peak before Eid al-Adha, when cattle are bought for
the sacrifice.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
\
`hol`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha  ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)``,`\
`            fitri ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)``)`\
\
`fit`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, ``hol``)``   ``# fully automatic, about a minute`\
`fit`\
`#> lunarcast: Regression with ARIMA(5,1,1) errors | AICc = -281.2 `\
`#> Structure (cv, 1se): stochastic + none, d = 1`\
`#> Cross-validated RMSE of the candidate structures:`\
`#>                  structure RMSE    SE`\
`#>  stochastic + SARMA(2,0,0) 4.53 1.029`\
`#>  stochastic + fourier(K=4) 5.02 0.801`\
`#>         stochastic + dummy 5.04 0.778`\
`#>          stochastic + none 5.56 0.811`\
`#> `\
`#> adha: two-level effect, window [-3, +7] days, level 2 = wmean (CV-RMSE 0.12)`\
`#>       event  alpha     se ratio`\
`#>  2004-02-01 -0.228 0.1923 0.796`\
`#>  2005-01-21  0.139 0.1118 1.149`\
`#>  2006-01-10 -0.188 0.1045 0.829`\
`#>  2006-12-31 -0.422 0.2084 0.656`\
`#>  2007-12-20  0.220 0.0995 1.246`\
`#>  2008-12-08  0.269 0.0995 1.309`\
`#>  2009-11-27  0.536 0.1411 1.709`\
`#>  2010-11-17  0.524 0.1005 1.689`\
`#>  2011-11-06  0.606 0.1005 1.832`\
`#>  2012-10-26  0.861 0.1206 2.366`\
`#>  2013-10-15  0.973 0.0999 2.645`\
`#>  2014-10-05  0.886 0.1002 2.424`\
`#>  2015-09-24  1.089 0.1124 2.970`\
`#>  2016-09-12  1.141 0.0995 3.129`\
`#>  2017-09-01  1.317 0.1177 3.733`\
`#>  2018-08-22  1.123 0.0994 3.073`\
`#>  2019-08-11  1.152 0.1003 3.164`\
`#>  2020-07-31  1.025 0.1278 2.787`\
`#>  2021-07-20  1.000 0.0994 2.718`\
`#>  2022-07-10  0.957 0.0998 2.604`\
`#>  2023-06-29  1.149 0.1215 3.155`\
`#>  2024-06-17  0.891 0.0995 2.438`\
`#>  2025-06-06  0.855 0.1012 2.350`\
`#> `\
`#> fitri: constant effect, window [-28, +3] days`\
`#>  alpha     se ratio`\
`#>   0.16 0.0298  1.17`

The selected model spreads Eid al-Adha over a window from 3 days before
to 7 days after the holiday, lets its effect differ every year, and adds
a constant Eid al-Fitr effect over the last four weeks of Ramadan.

\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``fit``)`

![Estimated Eid al-Adha effect for every occurrence with 95% intervals
and the forecast for 2026](reference/figures/README-effects-1.png)

The effect of Eid al-Adha grew from almost nothing in 2004 to more than
three times the usual level and has declined since; the open circle is
the forecast for the next occurrence.

\
`fc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``)`\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``fc``, include ``=`` ``60``)`

![Forecast of the sapi series with a 95%
interval](reference/figures/README-forecast-1.png)

\
`fc``$``future_effects`\
`#> $adha`\
`#>        event    alpha         se method    ratio`\
`#> 1 2026-05-27 0.943301 0.06229079  wmean 2.568446`

Scenarios fix the effect of the next occurrence:

\
`sc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``, level2 ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`log`](https://rdrr.io/r/base/Log.html)`(``2``)``)``)``   ``# doubles the level`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``model ``=`` ``fc``$``mean``, scenario ``=`` ``sc``$``mean``)``[``5``:``7``, ``]``, ``1``)`\
`#>      model scenario`\
`#> [1,]  21.3     21.3`\
`#> [2,]  45.3     36.5`\
`#> [3,]  30.0     26.8`

The classical model in one line, here m6 (stochastic trend and
seasonality):

\
[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``sapi``, ``hol``$``adha``, trend ``=`` ``"stochastic"``, season ``=`` ``"stochastic"``)`\
`#> Classical calendar variation model: stochastic trend + stochastic seasonality `\
`#> Calendar design: holiday dummy `\
`#> Regression with ARIMA(1,1,1)(1,0,2)[12] errors | AICc = 1708.9 `\
`#> Holiday effects (same every year, original scale):`\
`#>     term estimate   se`\
`#>  holiday    18.92 2.01`

## How it works

![The lunarcast modelling pipeline: series and holiday dates, window
regressors, holiday effects, trend and seasonality, regression with
ARIMA errors and forecasts of the next
effects](reference/figures/README-pipeline-1.png)

On the log scale, with z_t = \log y_t,

z_t = \sum_h \sum_j \alpha\_{hj}\\,\tilde w\_{hj,t} +
\mathbf{x}\_t^\top\boldsymbol\beta + N_t, \qquad w\_{hj,t} =
\frac{\|\[D\_{hj} + a_h,\\ D\_{hj} + b_h\] \cap P_t\|}{b_h - a_h + 1},

where D\_{hj} is the date of occurrence j of holiday h, P_t the days of
month t, \tilde w = \log\\{1 + (e^{\alpha} - 1) w\\}/\alpha maps the
window shares to the log scale, \mathbf{x}\_t holds the trend, seasonal
and outlier regressors and N_t is an ARIMA error. The model is estimated
by maximum likelihood (Gauss–Newton iterations). The next effect is
forecast as \hat\alpha\_{h,J+1} = g(\hat\alpha\_{h1}, \ldots,
\hat\alpha\_{hJ}), with g chosen by cross-validation among the mean, a
precision-weighted mean, a random walk, exponential smoothing and damped
Holt.

The full explanation, written to be read without prior knowledge of
calendar effects, is in
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md).

## Does it forecast better?

Fourteen test years (2012 to 2025) of rolling-origin forecasts of `sapi`
(see the article [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html)):

| Model | RMSE | RMSE in holiday months |
|:---|---:|---:|
| Classical m1 (deterministic trend, dummies), month dummy | 10.42 | 27.12 |
| Classical m6 (stochastic trend and seasonality), month dummy | 7.95 | 20.25 |
| Classical m6, proportional windows | 7.30 | 19.66 |
| lunarcast, structure chosen by AICc | 5.68 | 12.00 |
| **lunarcast (default)** | 4.93 | 8.54 |

These results come from a single series; they show what the method can
do, not a general ranking.

## Functions

| Function | Purpose |
|:---|:---|
| [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md) | automatic two-level calendar variation model |
| [`forecast()`](https://rdrr.io/pkg/generics/man/forecast.html), [`fitted()`](https://rdrr.io/r/stats/fitted.values.html), [`residuals()`](https://rdrr.io/r/stats/residuals.html) | forecasts with prediction intervals, scenarios, fitted values and residuals |
| [`autoplot()`](https://rdrr.io/pkg/ggplot2/man/autoplot.html), [`tidy()`](https://rdrr.io/pkg/generics/man/tidy.html), [`glance()`](https://rdrr.io/pkg/generics/man/glance.html), [`augment()`](https://rdrr.io/pkg/generics/man/augment.html) | ggplot2 graphics and tidy data frames |
| [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md) | effect of every holiday occurrence |
| [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md), [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md) | classical model: structures m1 to m6, month dummy, lead–lag dummies or proportional windows |
| [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md), [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md), [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md) | dates of moving holidays in the Islamic, Chinese, Korean, Vietnamese, Hindu, Hebrew and Christian calendars, with their sources |
| [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md) | window regressors from any vector of dates |
| [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md), [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md) | calendar-aware rolling-origin evaluation |
| [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md) | RMSE, MAE, MAPE and sMAPE |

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
  the classical models m1 to m6 and the rolling-origin evaluation.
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
Calendar Variation Models for Time Series with Moving Holidays_. R
package version 0.3.0, <https://github.com/novrisuhermi/lunarcast>.
```

## Code of Conduct

Please note that the lunarcast project is released with a [Contributor
Code of
Conduct](https://novrisuhermi.github.io/lunarcast/CODE_OF_CONDUCT.html).
By contributing to this project, you agree to abide by its terms.
