# How lunarcast works

This vignette explains the ideas behind lunarcast: why moving holidays
are hard to model, what the classical calendar variation model assumes,
where those assumptions break down, and how the proposed model repairs
them. The mathematics is kept to what is needed; every formula is
followed by its meaning in words.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`

## 1. Holidays that move

The Gregorian year has about 365.24 days, the Islamic (Hijri) year about
354.37. Every Islamic holiday therefore comes about **10.9 days
earlier** each Gregorian year, and in monthly data it moves to the
previous month roughly every **2.8 years**. Lunisolar holidays such as
the Chinese New Year and Easter also move, but within a band of about a
month.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
`adha``  ``<-`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``, years ``=`` ``2004``:``2027``)`\
`drift`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``date ``=`` ``adha``, day ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`format`](https://rdrr.io/r/base/format.html)`(``adha``, ``"%j"``)``)``)`\
`first`` ``<-`` `[`cumsum`](https://rdrr.io/r/base/cumsum.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``31``, ``28``, ``31``, ``30``, ``31``, ``30``, ``31``, ``31``, ``30``, ``31``, ``30``)``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``drift``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``date``, ``day``)``)`` ``+`\
`  `[`geom_hline`](https://rdrr.io/pkg/ggplot2/man/geom_abline.html)`(``yintercept ``=`` ``first``, colour ``=`` ``"grey85"``)`` ``+`\
`  `[`geom_point`](https://rdrr.io/pkg/ggplot2/man/geom_point.html)`(``colour ``=`` ``"darkorange"``, size ``=`` ``2``)`` ``+`\
`  `[`scale_y_continuous`](https://rdrr.io/pkg/ggplot2/man/scale_continuous.html)`(``breaks ``=`` ``first`` ``+`` ``14``, labels ``=`` ``month.abb``, limits ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``1``, ``366``)``,`\
`                     expand ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``0``)``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``NULL``, title ``=`` ``"Eid al-Adha drifts through the Gregorian year"``)`` ``+`\
`  `[`theme`](https://rdrr.io/pkg/ggplot2/man/theme.html)`(``panel.grid.major.y ``=`` `[`element_blank`](https://rdrr.io/pkg/ggplot2/man/element.html)`(``)``, panel.grid.minor ``=`` `[`element_blank`](https://rdrr.io/pkg/ggplot2/man/element.html)`(``)``)`

![](theory_files/figure-html/drift-1.png)

Each grey line is the start of a month. A point that crosses a line
means the holiday has moved to another month, which is exactly what a
monthly model has to cope with. In 2006 the holiday occurred twice (10
January and 31 December).

The dates come from
[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md).
For Indonesia the past dates are the decisions of the Minister of
Religious Affairs after the moon sighting session, the coming year
follows the official holiday calendar, and later years (up to 2050) are
projected with the crescent visibility criteria that the Ministry uses,
so they can still move by one day;
[`?holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
gives the sources.

## 2. The classical calendar variation model

The usual approach is a regression with ARIMA errors with a dummy for
the month that contains the holiday:

Y_t = \underbrace{\beta_0 + \beta_1 t}\_{\text{trend}} +
\underbrace{S_t}\_{\text{seasonality}} + \underbrace{\alpha
V_t}\_{\text{holiday}} + \underbrace{N_t}\_{\text{ARIMA error}}, \qquad
V_t = \begin{cases} 1 & \text{if month } t \text{ contains the
holiday,}\\\\ 0 & \text{otherwise.} \end{cases}

The trend is either *deterministic* (the regressor \beta_1 t) or
*stochastic* (differencing in N_t). The seasonality is a set of monthly
dummies, Fourier terms \sum\_{k=1}^{K}\\{a_k \sin(2\pi k t/12) + b_k
\cos(2\pi k t/12)\\}, or a seasonal ARIMA error. Crossing the two
choices gives six structures, m1 to m6, available in
[`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
and
[`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md).

Two other calendar designs are common in applied work and are available
through the argument `design`:

- **Lead–lag dummies** (`design = "leadlag"`): separate dummies for the
  month before, the month of and the month after the holiday,
  \alpha\_{-1} V\_{t+1} + \alpha_0 V_t + \alpha\_{+1} V\_{t-1}.
- **Proportional windows** (`design = "window"`; Bell and Hillmer, 1983;
  Lin and Liu, 2003): the share of the days of a window that falls in
  month t. For Eid al-Adha the default uses a window for the w days
  before the holiday, when the sacrificial animals are bought, and one
  for the holiday and the three tasyrik days:

\alpha\_{\text{before}}\\,\mathrm{PRE}\_t(w) +
\alpha\_{\text{holiday}}\\,\mathrm{HOL}\_t, \qquad \mathrm{PRE}\_t(w) =
\frac{\\#\\{\text{days of } \[D - w,\\, D - 1\] \text{ in month }
t\\}}{w}, \qquad \mathrm{HOL}\_t = \frac{\\#\\{\text{days of } \[D,\\,
D + 3\] \text{ in month } t\\}}{4}.

The length w is chosen by AICc from 7, 14, 21 and 28 days. The three
designs crossed with the six structures give 18 models:
`calvar_classic_all(y, dates, design = c("dummy", "leadlag", "window"))`.

The holiday part makes three assumptions:

1.  **Timing**: the holiday affects the month that contains it, fully,
    and no other month.
2.  **Stability**: the effect \alpha is the same in every year.
3.  **Additivity**: the holiday adds \alpha units, whatever the level of
    the series.

## 3. Where the classical assumptions break

The `sapi` series (Google Trends interest in “cattle”, which peaks
before Eid al-Adha) shows all three problems.

**Timing.** Eid al-Adha fell on 31 July 2020, but the search peak was in
August (79) rather than July (58): people search in the days *before*
and *after* the holiday, and here most of those days were in August.

**Stability.** The size of the peak changed a lot. A simple descriptive
measure is the highest month around the holiday divided by the median of
the other months of the same year:

\
`y``     ``<-`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``sapi``)`\
`yr``    ``<-`` `[`floor`](https://rdrr.io/r/base/Round.html)`(`[`time`](https://rdrr.io/r/stats/time.html)`(``sapi``)`` ``+`` ``1e-6``)`\
`hmon``  ``<-`` `[`holiday_window`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)`(``adha``, `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, ``sapi``)``[``, ``1``]`` ``>`` ``0``   ``# months touched by the holiday`\
`ratio`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`[`seq_along`](https://rdrr.io/r/base/seq.html)`(``y``)``, ``yr``, ``function``(``i``)`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``y``[``i``]``[``hmon``[``i``]``]``)`` ``/`` `[`median`](https://rdrr.io/r/stats/median.html)`(``y``[``i``]``[``!``hmon``[``i``]``]``)``)`\
`rt``    ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``year ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``ratio``)``)``, ratio ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``ratio``)``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``rt``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``year``, ``ratio``)``)`` ``+`\
`  `[`geom_hline`](https://rdrr.io/pkg/ggplot2/man/geom_abline.html)`(``yintercept ``=`` ``1``, linetype ``=`` ``"dotted"``, colour ``=`` ``"grey40"``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(``colour ``=`` ``"grey65"``)`` ``+`\
`  `[`geom_point`](https://rdrr.io/pkg/ggplot2/man/geom_point.html)`(``colour ``=`` ``"#2c5d8f"``, size ``=`` ``2``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"Holiday month / median month"``,`\
`       title ``=`` ``"The holiday effect changes over time"``)`

![](theory_files/figure-html/ratio-1.png)

The effect is almost absent in 2004 to 2006, grows to more than three
times the usual level in 2014 to 2019 and is smaller afterwards. A
single \alpha averages these years and is wrong for most of them.

**Leakage into seasonality (“ghost peaks”).** Whatever the holiday dummy
does not explain stays in the residuals of the holiday month. A seasonal
autoregression such as N_t = \Phi N\_{t-12} + \varepsilon_t then
predicts a part of that residual again twelve months later. When the
holiday has moved to the previous month in the meantime, the model
forecasts a peak in a month that no longer contains the holiday, and too
small a peak in the month that does. Seasonal dummies suffer in the same
way: they absorb part of the holiday effect into the “normal” level of
the month.

## 4. Window regressors

lunarcast replaces the dummy by the **share of a holiday window** that
falls in each month. For occurrence j of holiday h on date D\_{hj}, the
window is W\_{hj} = \[D\_{hj} + a_h,\\ D\_{hj} + b_h\] and

w\_{hj,t} = \frac{\|W\_{hj} \cap P_t\|}{\|W\_{hj}\|},

where P_t is the set of days in month t. In words: count how many days
of the window fall in month t and divide by the length of the window.
The shares of an occurrence add up to one, and the window (a_h, b_h) =
(0, 0) gives back the classical dummy.

\
`w`` ``<-`` `[`holiday_window`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)`(``adha``, window ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, y ``=`` ``sapi``)`\
[`window`](https://rdrr.io/r/stats/window.html)`(``w``, start ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``6``)``, end ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``9``)``)`\
`#>            Jun       Jul       Aug       Sep`\
`#> 2020 0.0000000 0.3636364 0.6363636 0.0000000`

For 31 July 2020 the window runs from 28 July to 7 August: 4 of its 11
days are in July (share 0.36) and 7 in August (0.64). The window is
chosen automatically from a grid of days before and after the holiday by
AICc; for Eid al-Adha in `sapi` it is (-3, +7), for Eid al-Fitr (-28,
+3), the last four weeks of Ramadan.

**Several windows per holiday.** One window gives one effect per
occurrence. As in the proportional window design of the classical model,
a holiday can also be described by several windows with their own
effects, for example the days before Eid al-Adha and the holiday itself:

\
[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``adha``)``,`\
`          window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``before ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``14``, ``-``1``)``, holiday ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``3``)``)``)``)`

The holiday is then split into the parts `adha_before` and
`adha_holiday`. Each part has its own window regressor, its own choice
between a constant and a two-level effect and, if two-level, its own
level-2 rule. The windows of a split holiday are given by the user; the
automatic window search applies to holidays with a single window.

## 5. Multiplicative effects

lunarcast models z_t = \log y_t by default, so a holiday **multiplies**
the level by e^{\alpha} instead of adding a fixed number. This matters
when the level of the series changes: three times a low level and three
times a high level are very different numbers of searches.

When only a share w of the window falls in a month, the natural
assumption is that a share w of the extra activity falls there, so the
level of the month is multiplied by 1 + (e^{\alpha} - 1)\\,w. On the log
scale this is achieved with the regressor

\tilde w = \frac{\log\\{1 + (e^{\alpha} - 1)\\,w\\}}{\alpha}, \qquad
\alpha\\,\tilde w = \log\\{1 + (e^{\alpha} - 1)\\,w\\}.

For example, if the full effect triples the level (e^{\alpha} = 3) and
64% of the window is in August, August rises by 1 + 2 \times 0.64 = 2.28
times, not by 3^{0.64} = 2.02 times, which is what plugging w itself
into a log model would give. With `lambda = NULL` the model stays on the
original scale and the shares are used directly.

Because \tilde w depends on \alpha, the model is nonlinear in the
effects. lunarcast estimates it by **Gauss–Newton iterations**. Write
g(\alpha, w) = \log\\{1 + (e^{\alpha} - 1)\\,w\\} for the calendar
component and d(\alpha, w) = \partial g / \partial\alpha = e^{\alpha} w
/ \\{1 + (e^{\alpha} - 1)\\,w\\} for its derivative. Around the current
value a of an effect, g(\alpha, w) \approx g(a, w) + d(a, w)(\alpha -
a), so the next value is the coefficient of the regressor d(a, w) in a
regression with ARIMA errors of z_t - \\{g(a, w_t) - a\\,d(a, w_t)\\}.
Starting from a = 0 the first step is the model with the plain shares,
and a few steps are enough for the effects to stop changing. The result
is the maximum likelihood estimate of the model, and the standard errors
of the last step are the right ones: they use d(\alpha, w), the actual
sensitivity of each month to the effect.

## 6. Two-level holiday effects

To let the effect change over time, every occurrence gets its own
effect.

**Level 1** (estimation):

z_t = \sum_h \sum_j \alpha\_{hj}\\,\tilde w\_{hj,t} +
\mathbf{x}\_t^\top\boldsymbol\beta + N_t .

The occurrence effects \alpha\_{hj} are estimated jointly with the
trend, the seasonality and the ARIMA error by maximum likelihood. A
*constant* effect is the special case \alpha\_{hj} = \alpha_h; lunarcast
chooses between the two by AICc and requires at least six occurrences
for a two-level effect.

**Level 2** (forecasting the next effect). The effect of a future
occurrence is not observed, so it is forecast from the sequence of past
effects:

\hat\alpha\_{h,J+1} = g(\hat\alpha\_{h1}, \ldots, \hat\alpha\_{hJ}).

Five rules g are compared:

| Rule | Forecast of the next effect |
|:---|:---|
| `mean` | average of the last k effects |
| `wmean` | average of the last k effects weighted by 1/\mathrm{se}^2 (precise estimates count more) |
| `rw` | the last effect (random walk) |
| `ses` | simple exponential smoothing of the effects |
| `holt` | damped Holt (a damped trend in the effects) |

Each rule forecasts every past effect from the effects before it, and
the rule with the smallest mean squared one-step error is used:

\mathrm{CV}(g) = \frac{1}{\|\mathcal J\|}\sum\_{j \in \mathcal J}
\big\\{\hat\alpha\_{hj} - g(\hat\alpha\_{h1}, \ldots,
\hat\alpha\_{h,j-1})\big\\}^2 .

This error also tells how uncertain the next effect is (Section 9).
[`autoplot()`](https://rdrr.io/pkg/ggplot2/man/autoplot.html) on a
fitted model shows the estimated effects and the forecast for the next
occurrence.

A sixth rule, `level2 = "local"`, is not part of the automatic
comparison. It treats the two levels as one model: the estimated effect
is the true effect plus an estimation error with the standard error from
level 1, and the true effect follows a random walk,

\hat\alpha\_{hj} = \alpha\_{hj} + e\_{hj}, \quad e\_{hj} \sim N(0,
\mathrm{se}\_{hj}^2), \qquad \alpha\_{hj} = \alpha\_{h,j-1} +
\eta\_{hj}, \quad \eta\_{hj} \sim N(0, q_h).

The Kalman filter gives the forecast of the next effect, in which
precisely estimated occurrences count more, and its variance; q_h is
estimated by maximum likelihood (Harvey, 1989).

The idea of two levels goes back to Suhartono, Lee and Prastyo (2015),
who estimate the effect of every Eid al-Fitr at a first level and model
these effects at a second level. lunarcast combines the two levels with
window regressors and lets a forecasting rule extrapolate the sequence
of effects.

## 7. Trend and seasonal structure

The rest of the model, \mathbf{x}\_t^\top\boldsymbol\beta + N_t, uses
the same building blocks as the classical model: a deterministic or
stochastic trend and no seasonality, Fourier terms, seasonal dummies or
seasonal ARIMA errors. Three design choices matter.

- **Dummies are Fourier terms.** With K = s/2 (six for monthly data) the
  Fourier terms span exactly the same space as s - 1 seasonal dummies,
  so the dummy and Fourier models are nested. This is why m1 and m2 (or
  m3 and m4) of the classical approach give almost the same fit with K =
  5.
- **The calendar comes first.** The windows and effect types are
  selected before the seasonal structure. With a poor calendar
  component, a seasonal ARMA error absorbs the holiday misfit and looks
  far better than it is: in `sapi`, the advantage of seasonal ARMA
  errors over the best deterministic seasonality falls from 67 AICc
  points with a dummy calendar to 14 with the selected calendar.
- **Tests choose the trend, cross-validation chooses the seasonality.**
  Information criteria cannot compare models with different orders of
  differencing. lunarcast therefore lets KPSS tests decide the trend, as
  `auto.arima()` does: a stochastic trend (differencing) is always a
  candidate, and a deterministic linear trend only when the tests
  indicate that the series is trend-stationary, because extrapolating a
  straight line is risky when the slope of the series has changed (as in
  `sapi`, which rose until 2019 and fell afterwards). The seasonal
  structure is then chosen by forecasting, since a good in-sample fit is
  not a good forecast: lunarcast refits every candidate at the end of
  each of the last `cv_years` years (five by default), forecasts the
  next year with the full calendar machinery and computes the RMSE. By
  default it applies the **one-standard-error rule**: among the
  structures whose cross-validated RMSE is within one standard error of
  the best, it takes the simplest,

c^\ast = \arg\min_c \\{\kappa_c : \mathrm{CV}\_c \le
\mathrm{CV}\_{\min} + \mathrm{SE}\_{\min}\\},

where \kappa_c counts the structural parameters (trend slope, Fourier or
dummy columns, seasonal ARMA terms). Simple structures are less likely
to repeat last year’s anomalies. With `trend = "cv"` the deterministic
and stochastic trends are compared by cross-validation as well. Every
model, including those refitted during cross-validation, is required to
be stationary and invertible; a fit that is not is re-estimated by
maximum likelihood.

## 8. Outliers

With `outliers = TRUE`, lunarcast looks for additive outliers
(\omega\\,I(t = \tau)), level shifts (\omega\\,I(t \ge \tau)) and
temporary changes (\omega\\,0.7^{t-\tau} I(t \ge \tau)) among the
largest robustly standardised residuals, and keeps them while \|t\| \>
3.5. Months covered by a two-level holiday are excluded, because an
outlier there would be indistinguishable from that year’s holiday
effect.

## 9. Forecasting

Future holiday regressors are built from the holiday dates. Past
occurrences keep their estimated effects (this matters when a forecast
starts in the middle of a holiday window), and new occurrences receive
the level-2 forecast \hat\alpha\_{h,J+1}. The point forecast is \hat
y\_{T+\ell} = \exp(\hat z\_{T+\ell}), which is the median of the
forecast distribution, and the forecast variance on the log scale is

\mathrm{Var}(\hat z\_{T+\ell}) = \sigma^2\_{\ell} + \sum\_{m} m\\,v_g\\;
d(\hat\alpha\_{h,J+m}, w\_{h,J+m,T+\ell})^2, \qquad v_g =
\widehat{\mathrm{MSE}}\_g - \overline{\mathrm{se}^2},

the ARIMA variance plus the uncertainty of the effect of each new
occurrence m in that month, carried to the month by the derivative d of
Section 5 (the delta method). The cross-validated error of the rule,
\widehat{\mathrm{MSE}}\_g, measures how well the rule predicts the
*estimated* effects; subtracting their average squared standard error
leaves the uncertainty about the effect itself (v_g is not allowed to
fall below the variance of a mean of k estimated effects). With
`level2 = "local"` the variance comes from the local level model. When
the forecast starts inside a holiday window, the estimation variance of
that occurrence is added in the same way. Several interval levels can be
requested (`level = c(80, 95)` by default), and `biasadj = TRUE` returns
the mean instead of the median. Scenarios fix the next effect instead of
forecasting it, for example
`forecast(fit, level2 = list(adha = log(2)))` for an Eid al-Adha that
doubles the level.

## 10. The classical model is a special case

lunarcast reduces exactly to the classical model when

- the series is modelled on its original scale (`lambda = NULL`),
- the window is the holiday month itself (`window = c(0, 0)`),
- the effect is constant (`effect = "constant"`),
- only one holiday is used, and
- the trend and seasonal structure are fixed.

Every difference between the two models is therefore a choice that
lunarcast makes from the data instead of assuming it. In the same way,
lunarcast with the windows of the classical window design, e.g.
`window = list(adha = list(before = c(-14, -1), holiday = c(0, 3)))`,
constant effects and `lambda = NULL` has the calendar regressors of
`calvar_classic(design = "window")`.

## 11. The algorithm in one list

[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
runs these steps:

1.  Choose a preliminary trend type with KPSS tests on the series
    adjusted for a simple calendar.
2.  For every holiday, choose a constant or two-level effect by AICc.
3.  For every holiday, choose the window (a_h, b_h) on a grid by AICc.
4.  Optionally, detect outliers outside the two-level holiday periods.
5.  Choose the trend type with KPSS tests and the seasonal structure by
    calendar-aware cross-validation with the one-standard-error rule.
6.  Fit the final model by maximum likelihood, with the ARIMA order
    chosen by `auto.arima()` and Gauss–Newton iterations for the
    log-scale mapping of the window shares.
7.  Choose the level-2 rule for every two-level holiday.

## References

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526–534.

Bergmeir, C., Hyndman, R. J. and Koo, B. (2018). A note on the validity
of cross-validation for evaluating autoregressive time series
prediction. *Computational Statistics & Data Analysis*, 120, 70–83.

Chen, C. and Liu, L.-M. (1993). Joint estimation of model parameters and
outlier effects in time series. *Journal of the American Statistical
Association*, 88(421), 284–297.

Harvey, A. C. (1989). *Forecasting, Structural Time Series Models and
the Kalman Filter*. Cambridge University Press.

Hastie, T., Tibshirani, R. and Friedman, J. (2009). *The Elements of
Statistical Learning* (2nd ed.). Springer.

Hyndman, R. J. and Khandakar, Y. (2008). Automatic time series
forecasting: the forecast package for R. *Journal of Statistical
Software*, 27(3).

Lin, J.-L. and Liu, T.-S. (2003). Modeling lunar calendar holiday
effects in Taiwan. *Taiwan Economic Forecast and Policy*, 33(2). Earlier
version: U.S. Census Bureau working paper, 2002.

Suhartono, Lee, M. H. and Prastyo, D. D. (2015). Two levels ARIMAX and
regression models for forecasting time series data with calendar
variation effects. *AIP Conference Proceedings*, 1691, 050026.
