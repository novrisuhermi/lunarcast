# From the classical model to lunarcast

This article reproduces the classical analysis of the `sapi` series (six
trend and seasonal structures crossed with three calendar designs, 18
models fitted to 2004–2024 and tested on 2025), adds lunarcast to it,
and then shows why a single test year is not enough to compare them. It
runs the fully automatic model selection and takes several minutes,
which is why it is an article of the package website and not a vignette
of the package.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
`adha``  ``<-`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)`\
`fitri`` ``<-`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)`\
`train`` ``<-`` `[`window`](https://rdrr.io/r/stats/window.html)`(``sapi``, end ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2024``, ``12``)``)`\
`test``  ``<-`` `[`window`](https://rdrr.io/r/stats/window.html)`(``sapi``, start ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2025``, ``1``)``)`

## Six structures and three calendar designs

Each model is a regression with ARIMA errors on the original scale, so
the holiday effects are additive and the same in every year. The six
structures combine a trend and a seasonal component:

| Model | Trend                               | Seasonality          |
|:------|:------------------------------------|:---------------------|
| m1    | deterministic (\beta_0 + \beta_1 t) | 11 monthly dummies   |
| m2    | deterministic                       | Fourier terms, K = 5 |
| m3    | stochastic (differencing)           | 11 monthly dummies   |
| m4    | stochastic                          | Fourier terms, K = 5 |
| m5    | deterministic                       | seasonal ARIMA       |
| m6    | stochastic                          | seasonal ARIMA       |

The calendar part C_t has three designs:

| Design | `design` | Calendar part C_t |
|:---|:---|:---|
| D1, month dummy | `"dummy"` | \alpha V_t, with V_t = 1 if month t contains Eid al-Adha |
| D2, lead–lag dummies | `"leadlag"` | \alpha\_{-1} V\_{t+1} + \alpha_0 V_t + \alpha\_{+1} V\_{t-1} |
| D3, proportional windows | `"window"` | \alpha\_{\text{before}}\\,\mathrm{PRE}\_t(w) + \alpha\_{\text{holiday}}\\,\mathrm{HOL}\_t |

In D3, \mathrm{PRE}\_t(w) is the share of the w days before Eid al-Adha
that falls in month t and \mathrm{HOL}\_t the share of the holiday and
the three tasyrik days (Bell and Hillmer, 1983). The window length w is
chosen from 7, 14, 21 and 28 days: every structure ranks the four by
AICc, and the length chosen by most structures is used for all six.

\
`classic`` ``<-`` `[`calvar_classic_all`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)`(``train``, ``adha``, design ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"dummy"``, ``"leadlag"``, ``"window"``)``)`\
`classic`\
`#> 18 classical calendar variation models`\
`#>  model      trend  season  ARIMA              AICc   before      holiday      after      `\
`#>  m1_dummy   det.   dummy   (3,0,2)            1783.9             29.83 (1.81)            `\
`#>  m2_dummy   det.   Fourier (3,0,2)            1781.5             29.68 (1.80)            `\
`#>  m3_dummy   stoch. dummy   (2,1,2)            1774.4             29.69 (1.81)            `\
`#>  m4_dummy   stoch. Fourier (2,1,2)            1772.2             29.70 (1.82)            `\
`#>  m5_dummy   det.   stoch.  (1,0,2)(2,0,0)[12] 1655.8             17.53 (1.95)            `\
`#>  m6_dummy   stoch. stoch.  (1,1,1)(1,0,2)[12] 1647.5             18.90 (2.06)            `\
`#>  m1_leadlag det.   dummy   (5,0,2)            1755.0 2.80 (1.65) 29.39 (1.75) 6.44 (1.83)`\
`#>  m2_leadlag det.   Fourier (5,0,2)            1768.7 3.24 (1.60) 30.51 (1.64) 7.67 (1.67)`\
`#>  m3_leadlag stoch. dummy   (5,1,2)            1734.8 2.39 (1.67) 28.15 (1.68) 3.98 (1.78)`\
`#>  m4_leadlag stoch. Fourier (5,1,2)            1732.6 2.39 (1.68) 28.15 (1.68) 3.98 (1.78)`\
`#>  m5_leadlag det.   stoch.  (1,0,2)(2,0,0)[12] 1649.4 5.39 (1.88) 20.52 (2.01) 4.67 (1.85)`\
`#>  m6_leadlag stoch. stoch.  (2,1,2)(0,0,2)[12] 1640.9 7.10 (1.95) 21.51 (1.97) 3.91 (1.80)`\
`#>  m1_window  det.   dummy   (5,0,4)            1738.4 7.81 (2.38) 26.07 (2.21)            `\
`#>  m2_window  det.   Fourier (4,0,3)            1709.4 5.60 (2.41) 25.60 (2.27)            `\
`#>  m3_window  stoch. dummy   (3,1,3)            1701.6 5.62 (2.41) 25.58 (2.27)            `\
`#>  m4_window  stoch. Fourier (3,1,3)            1699.3 5.60 (2.41) 25.60 (2.27)            `\
`#>  m5_window  det.   stoch.  (1,0,1)(2,0,0)[12] 1598.6 7.32 (2.33) 21.10 (1.64)            `\
`#>  m6_window  stoch. stoch.  (2,1,2)(2,0,0)[12] 1593.2 6.46 (2.31) 21.83 (1.68)            `\
`#> Windows: before [-14, -1] days, holiday [0, +3] days `\
`#> Trend: det. = deterministic, stoch. = stochastic; seasonality: stoch. = seasonal ARIMA.`\
`#> Holiday effects: estimate (s.e.); with the window design they are effects of a full window.`\
`#> Note: AICc is comparable only between models with the same order of differencing.`

The AICc of the window lengths:

\
`aicc_w`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``classic``$``window_aicc``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"model"``, ``"w"``, ``"AICc"``)``]``,`\
`                  idvar ``=`` ``"model"``, timevar ``=`` ``"w"``, direction ``=`` ``"wide"``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``aicc_w``)`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"model"``, `[`paste`](https://rdrr.io/r/base/paste.html)`(``"w ="``, `[`c`](https://rdrr.io/r/base/c.html)`(``7``, ``14``, ``21``, ``28``)``)``)`\
`aicc_w`\
`#>    model    w = 7   w = 14   w = 21   w = 28`\
`#> 1     m1 1711.955 1738.359 1713.540 1740.679`\
`#> 5     m2 1746.501 1709.425 1711.181 1712.199`\
`#> 9     m3 1701.799 1701.624 1703.405 1704.419`\
`#> 13    m4 1699.495 1699.327 1701.089 1702.117`\
`#> 17    m5 1602.238 1598.647 1598.365 1599.603`\
`#> 21    m6 1598.094 1593.170 1594.908 1596.227`

Most structures prefer w = 14 days, and within every structure the
proportional windows give the smallest AICc of the three designs. The
effect of the days before the holiday is small compared with that of the
holiday window, which is spread correctly over two months when Eid
al-Adha falls at the end of a month. The lead–lag dummies show the same
thing more crudely: the months before and after the holiday month have
small positive effects. With seasonal ARIMA errors (m5, m6) part of the
holiday effect is carried by the seasonal autoregression, so the
estimated effects are smaller than in m1 to m4.

## lunarcast on the same data

\
`lc`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``train``, `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``adha``, fitri ``=`` ``fitri``)``)`\
`lc`\
`#> lunarcast: Regression with ARIMA(5,1,1) errors | AICc = -264.4 `\
`#> Structure (cv, 1se): stochastic + none, d = 1`\
`#> Cross-validated RMSE of the candidate structures:`\
`#>                  structure RMSE   SE`\
`#>          stochastic + none 6.50 1.05`\
`#>         stochastic + dummy 6.59 1.17`\
`#>  stochastic + fourier(K=2) 6.67 1.27`\
`#>  stochastic + SARMA(2,0,0) 7.58 1.98`\
`#> `\
`#> adha: two-level effect, window [-3, +7] days, level 2 = ses (CV-RMSE 0.15)`\
`#>       event  alpha     se ratio`\
`#>  2004-02-01 -0.222 0.1937 0.801`\
`#>  2005-01-21  0.148 0.1123 1.160`\
`#>  2006-01-10 -0.191 0.1049 0.826`\
`#>  2006-12-31 -0.418 0.2091 0.658`\
`#>  2007-12-20  0.221 0.0999 1.247`\
`#>  2008-12-08  0.269 0.0999 1.309`\
`#>  2009-11-27  0.536 0.1417 1.709`\
`#>  2010-11-17  0.524 0.1009 1.690`\
`#>  2011-11-06  0.603 0.1009 1.828`\
`#>  2012-10-26  0.862 0.1212 2.368`\
`#>  2013-10-15  0.973 0.1003 2.647`\
`#>  2014-10-05  0.885 0.1006 2.424`\
`#>  2015-09-24  1.087 0.1130 2.966`\
`#>  2016-09-12  1.140 0.0999 3.126`\
`#>  2017-09-01  1.318 0.1182 3.737`\
`#>  2018-08-22  1.123 0.0998 3.075`\
`#>  2019-08-11  1.152 0.1007 3.164`\
`#>  2020-07-31  1.027 0.1284 2.792`\
`#>  2021-07-20  0.999 0.0998 2.716`\
`#>  2022-07-10  0.956 0.1003 2.601`\
`#>  2023-06-29  1.149 0.1221 3.155`\
`#>  2024-06-17  0.890 0.1003 2.434`\
`#> `\
`#> fitri: constant effect, window [-28, +3] days`\
`#>  alpha    se ratio`\
`#>  0.163 0.031  1.18`

## One test year: 2025

\
`fc_classic`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``classic``, h ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``test``)``)`\
`fc_lc``      ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``lc``, h ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``test``)``)`\
`acc`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``forecast_accuracy``,`\
`               `[`c`](https://rdrr.io/r/base/c.html)`(`[`list`](https://rdrr.io/r/base/list.html)`(``actual ``=`` ``test``)``, ``fc_classic``, `[`list`](https://rdrr.io/r/base/list.html)`(``lunarcast ``=`` ``fc_lc``)``)``)`\
`acc``[``, ``-``1``]`` ``<-`` `[`round`](https://rdrr.io/r/base/Round.html)`(``acc``[``, ``-``1``]``, ``2``)`\
`acc``[`[`order`](https://rdrr.io/r/base/order.html)`(``acc``$``RMSE``)``, ``]`\
`#>         model RMSE  MAE  MAPE sMAPE`\
`#> 6    m6_dummy 2.43 1.72  6.65  7.15`\
`#> 19  lunarcast 2.53 2.27  9.95  9.59`\
`#> 12 m6_leadlag 2.63 1.86  7.92  7.90`\
`#> 18  m6_window 3.14 2.64 10.46 10.59`\
`#> 5    m5_dummy 3.55 2.68 12.70 11.49`\
`#> 11 m5_leadlag 3.85 3.07 14.40 12.98`\
`#> 16  m4_window 3.90 3.27 14.86 13.65`\
`#> 15  m3_window 3.91 3.29 14.92 13.69`\
`#> 10 m4_leadlag 4.36 3.48 15.94 14.27`\
`#> 17  m5_window 4.39 3.69 16.64 14.94`\
`#> 9  m3_leadlag 4.40 3.48 15.91 14.20`\
`#> 3    m3_dummy 4.67 3.57 17.25 15.19`\
`#> 4    m4_dummy 4.67 3.58 17.34 15.29`\
`#> 14  m2_window 4.99 4.02 19.13 16.60`\
`#> 13  m1_window 5.79 4.77 22.74 19.53`\
`#> 1    m1_dummy 6.13 4.54 22.07 18.25`\
`#> 2    m2_dummy 6.64 4.95 23.91 19.48`\
`#> 8  m2_leadlag 6.91 5.34 25.34 20.95`\
`#> 7  m1_leadlag 7.05 5.29 25.92 21.34`

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
`ts_dates`` ``<-`` ``function``(``x``)`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(`[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"%d-%02d-01"``, `[`floor`](https://rdrr.io/r/base/Round.html)`(`[`time`](https://rdrr.io/r/stats/time.html)`(``x``)`` ``+`` ``1e-6``)``, `[`cycle`](https://rdrr.io/r/stats/time.html)`(``x``)``)``)`\
`lab`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``"observed"``, ``"classical m6, month dummy"``,`\
`         ``"classical m6, proportional windows"``, ``"lunarcast"``)`\
`d25`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(`\
`  date   ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``ts_dates``(``test``)``, ``4``)``,`\
`  value  ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``test``, ``fc_classic``$``m6_dummy``$``mean``, ``fc_classic``$``m6_window``$``mean``, ``fc_lc``$``mean``)``,`\
`  series ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``lab``, each ``=`` `[`length`](https://rdrr.io/r/base/length.html)`(``test``)``)``, ``lab``)``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``d25``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``date``, ``value``, colour ``=`` ``series``, linetype ``=`` ``series``)``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(``linewidth ``=`` ``0.8``)`` ``+`\
`  `[`geom_point`](https://rdrr.io/pkg/ggplot2/man/geom_point.html)`(``size ``=`` ``1.6``)`` ``+`\
`  `[`scale_colour_manual`](https://rdrr.io/pkg/ggplot2/man/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"grey15"``, ``"#d95f02"``, ``"#d95f02"``, ``"#2c5d8f"``)``)`` ``+`\
`  `[`scale_linetype_manual`](https://rdrr.io/pkg/ggplot2/man/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"solid"``, ``"solid"``, ``"dashed"``, ``"solid"``)``)`` ``+`\
`  `[`scale_x_date`](https://rdrr.io/pkg/ggplot2/man/scale_date.html)`(``date_breaks ``=`` ``"1 month"``, date_labels ``=`` ``"%b"``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``"2025"``, y ``=`` ``"Google Trends index"``, colour ``=`` ``NULL``, linetype ``=`` ``NULL``,`\
`       title ``=`` ``"Observed values and forecasts for 2025"``)`` ``+`\
`  `[`guides`](https://rdrr.io/pkg/ggplot2/man/guides.html)`(``colour ``=`` `[`guide_legend`](https://rdrr.io/pkg/ggplot2/man/guide_legend.html)`(``nrow ``=`` ``2``)``)`` ``+`\
`  `[`theme`](https://rdrr.io/pkg/ggplot2/man/theme.html)`(``legend.position ``=`` ``"bottom"``, panel.grid.minor ``=`` `[`element_blank`](https://rdrr.io/pkg/ggplot2/man/element.html)`(``)``)`

![](classic-vs-lunarcast_files/figure-html/test-plot-1.png)

A single test year is a fragile basis for comparison. In 2025 Eid
al-Adha fell in June for the third year in a row, the ideal situation
for a seasonal ARIMA model, which simply repeats last year’s June. The
difficult years are those in which the holiday moves to another month,
and they do not occur every year.

## Fourteen test years: rolling origin

[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
refits every model at the end of each year from 2011 to 2024 and
forecasts the following year, so that 14 test years (2012 to 2025, 167
months) are used. With proportional windows, the length of the window
before the holiday is chosen again by AICc at every origin. Running it
for all models takes about an hour and a half, so the forecasts for
`sapi` are stored in the package. The forecasts of the lunarcast models
were computed with version 0.3.0; those of the classical models, whose
code has not changed, date from version 0.2.0.

\
`r`` ``<-`` `[`read.csv`](https://rdrr.io/r/utils/read.table.html)`(`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"extdata"``, ``"rolling_sapi.csv"``, package ``=`` ``"lunarcast"``)``)`\
`r``$``model`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``r``$``model``, levels ``=`` `[`unique`](https://rdrr.io/r/base/unique.html)`(``r``$``model``)``)`\
`s`` ``<-`` `[`rolling_summary`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)`(``r``)`\
`s``[`[`order`](https://rdrr.io/r/base/order.html)`(``s``[``, ``"all"``]``)``, ``]`\
`#>                      all holiday other moving stable mean_year median_year`\
`#> lunarcast           4.93    8.54  4.46   6.04   4.19      4.52        4.61`\
`#> lunarcast_none      4.98    9.02  4.43   5.70   4.52      4.71        4.89`\
`#> lunarcast_aicc      5.68   12.00  4.70   6.08   5.44      5.21        4.57`\
`#> classic_m6_window   7.30   19.66  4.77   9.10   6.06      6.61        5.11`\
`#> classic_m5_window   7.31   20.04  4.64   8.89   6.25      6.80        5.94`\
`#> classic_m6          7.95   20.25  5.61   8.82   7.42      7.00        5.75`\
`#> classic_m5_leadlag  8.01   20.27  5.69   8.80   7.52      7.19        5.59`\
`#> classic_m5          8.04   20.54  5.65   8.75   7.61      7.20        5.68`\
`#> classic_m6_leadlag  8.05   21.09  5.48   9.00   7.47      7.25        5.97`\
`#> lunarcast_split     8.07   20.23  5.80   8.79   7.64      7.31        6.35`\
`#> classic_m3_window   9.26   25.25  5.93   9.33   9.22      8.87        9.20`\
`#> classic_m4_window   9.27   25.16  5.98   9.28   9.26      8.87        9.23`\
`#> classic_m4_leadlag  9.41   24.56  6.43   9.55   9.33      8.89        9.40`\
`#> classic_m3_leadlag  9.43   24.65  6.44   9.61   9.33      8.92        9.32`\
`#> classic_m2_window   9.68   27.27  5.85  10.16   9.39      9.27        9.57`\
`#> classic_m4          9.73   25.83  6.50  10.38   9.34      9.31       10.31`\
`#> classic_m3          9.75   25.91  6.50  10.43   9.34      9.33       10.27`\
`#> classic_m1_window   9.82   27.26  6.11  10.27   9.56      9.43        9.47`\
`#> classic_m1_leadlag  9.92   26.00  6.75  10.31   9.69      9.57        9.81`\
`#> classic_m2_leadlag 10.06   26.46  6.81  10.36   9.88      9.67       10.25`\
`#> classic_m2         10.27   26.55  7.12  11.18   9.73      9.86        9.94`\
`#> classic_m1         10.42   27.12  7.15  11.29   9.90      9.98       10.30`

The lunarcast rows differ only in how the seasonal structure is chosen:
by AICc (`lunarcast_aicc`), fixed without seasonality (`lunarcast_none`)
or by cross-validation with the one-standard-error rule (`lunarcast`,
the default). `lunarcast_split` gives Eid al-Adha the two windows of the
classical window design, the 14 days before the holiday and the holiday
with the tasyrik days, each with its own effect. The code that produced
the file is shown at the end of this vignette.

\
`yearly`` ``<-`` `[`aggregate`](https://rdrr.io/r/stats/aggregate.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``se ``=`` ``(``pred`` ``-`` ``actual``)``^``2``)`` ``~`` ``year`` ``+`` ``model``, data ``=`` ``r``, FUN ``=`` ``mean``)`\
`yearly``$``rmse`` ``<-`` `[`sqrt`](https://rdrr.io/r/base/MathFun.html)`(``yearly``$``se``)`\
`show`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``classic_m6 ``=`` ``"classical m6, month dummy"``,`\
`          classic_m6_window ``=`` ``"classical m6, proportional windows"``,`\
`          lunarcast ``=`` ``"lunarcast"``)`\
`yearly`` ``<-`` `[`subset`](https://rdrr.io/r/base/subset.html)`(``yearly``, ``model`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`names`](https://rdrr.io/r/base/names.html)`(``show``)``)`\
`yearly``$``model`` ``<-`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``show``[`[`as.character`](https://rdrr.io/r/base/character.html)`(``yearly``$``model``)``]``, ``show``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``yearly``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``year``, ``rmse``, colour ``=`` ``model``, linetype ``=`` ``model``)``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(``linewidth ``=`` ``0.7``)`` ``+`\
`  `[`geom_point`](https://rdrr.io/pkg/ggplot2/man/geom_point.html)`(``size ``=`` ``2``)`` ``+`\
`  `[`scale_colour_manual`](https://rdrr.io/pkg/ggplot2/man/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"#d95f02"``, ``"#d95f02"``, ``"#2c5d8f"``)``)`` ``+`\
`  `[`scale_linetype_manual`](https://rdrr.io/pkg/ggplot2/man/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"solid"``, ``"dashed"``, ``"solid"``)``)`` ``+`\
`  `[`scale_x_continuous`](https://rdrr.io/pkg/ggplot2/man/scale_continuous.html)`(``breaks ``=`` ``2012``:``2025``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"RMSE"``, colour ``=`` ``NULL``, linetype ``=`` ``NULL``,`\
`       title ``=`` ``"RMSE of the forecasts per test year"``)`` ``+`\
`  `[`theme`](https://rdrr.io/pkg/ggplot2/man/theme.html)`(``legend.position ``=`` ``"bottom"``, panel.grid.minor ``=`` `[`element_blank`](https://rdrr.io/pkg/ggplot2/man/element.html)`(``)``)`

![](classic-vs-lunarcast_files/figure-html/rolling-plot-1.png)

What the table shows:

- Proportional windows improve every classical structure. The best
  classical model is m6 with proportional windows, with an RMSE of 7.30
  instead of 7.95 for the month dummy. Lead–lag dummies hardly help
  (8.05 for m6).
- The gain stays small in the months that matter: in holiday months the
  RMSE of m6 only changes from 20.25 to 19.66, because the effect is
  still the same in every year. lunarcast has an overall RMSE of 4.93
  and an RMSE of 8.54 in holiday months.
- Giving Eid al-Adha the two classical windows inside lunarcast
  (`lunarcast_split`) leads to an RMSE of 8.07, against 4.93 for the
  single window that lunarcast chooses by AICc. The option is there to
  reproduce a chosen window design, not as a default.
- Choosing the structure by AICc (`lunarcast_aicc`) gives an RMSE of
  5.68 and no seasonal structure at all (`lunarcast_none`) 4.98, against
  4.93 for cross-validation with the one-standard-error rule: a good
  in-sample fit is not the same as a good forecast.

The same comparison on the test years 2019 to 2025 only, with the mean
of the yearly RMSEs next to the pooled RMSE:

\
`r19`` ``<-`` ``r``[``r``$``year`` ``>=`` ``2019``, ``]`\
`r19``$``model`` ``<-`` `[`droplevels`](https://rdrr.io/r/base/droplevels.html)`(``r19``$``model``)`\
[`rolling_summary`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)`(``r19``)``[`[`c`](https://rdrr.io/r/base/c.html)`(``"classic_m6"``, ``"classic_m6_leadlag"``, ``"classic_m6_window"``,`\
`                       ``"lunarcast"``)``, `[`c`](https://rdrr.io/r/base/c.html)`(``"all"``, ``"mean_year"``)``]`\
`#>                     all mean_year`\
`#> classic_m6         8.31      7.06`\
`#> classic_m6_leadlag 8.23      7.20`\
`#> classic_m6_window  6.94      6.24`\
`#> lunarcast          5.70      5.27`

## How the rolling-origin results were produced

\
`hol``  ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``adha``, fitri ``=`` ``fitri``)`\
`spec`` ``<-`` ``classic``$``spec``[``classic``$``spec``$``design`` ``==`` ``"dummy"``, ``]`\
`classic_design`` ``<-`` ``function``(``design``, ``suffix``)`` ``{`\
`  ``m`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(``6``)``, ``function``(``i``)`` ``{`\
`    `[`force`](https://rdrr.io/r/base/force.html)`(``i``)`\
`    ``function``(``y``, ``h``)`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(`[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``y``, ``adha``, ``spec``$``trend``[``i``]``, ``spec``$``season``[``i``]``,`\
`                                           design ``=`` ``design``)``, h ``=`` ``h``)``$``mean`\
`  ``}``)`\
`  `[`setNames`](https://rdrr.io/r/stats/setNames.html)`(``m``, `[`paste0`](https://rdrr.io/r/base/paste.html)`(``"classic_m"``, ``1``:``6``, ``suffix``)``)`\
`}`\
`classic_models`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``classic_design``(``"dummy"``, ``""``)``,`\
`                    ``classic_design``(``"leadlag"``, ``"_leadlag"``)``,`\
`                    ``classic_design``(``"window"``, ``"_window"``)``)`\
\
`# the lunarcast variants share the calendar selected at each origin`\
`lunarcast_variant`` ``<-`` ``function``(``...``)`` ``{`\
`  ``function``(``y``, ``h``)`` ``{`\
`    ``base`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``, ``hol``, select ``=`` ``"aicc"``)`\
`    ``fit``  ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``, ``hol``, window ``=`` ``base``$``window``, effect ``=`` ``base``$``effect``, ``...``)`\
`    `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``h``)``$``mean`\
`  ``}`\
`}`\
`lunarcast_models`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  lunarcast_aicc  ``=`` ``function``(``y``, ``h``)`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``, ``hol``, select ``=`` ``"aicc"``)``, h ``=`` ``h``)``$``mean``,`\
`  lunarcast_none  ``=`` ``lunarcast_variant``(``season ``=`` ``"none"``, select ``=`` ``"aicc"``)``,`\
`  lunarcast       ``=`` ``lunarcast_variant``(``)``,`\
`  lunarcast_split ``=`` ``function``(``y``, ``h``)`\
`    `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``, ``hol``, window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``before ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``14``, ``-``1``)``,`\
`                                                        holiday ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``3``)``)``)``)``,`\
`             h ``=`` ``h``)``$``mean`\
`)`\
`r`` ``<-`` `[`rolling_origin`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)`(``sapi``, ``adha``, `[`c`](https://rdrr.io/r/base/c.html)`(``classic_models``, ``lunarcast_models``)``, first ``=`` ``2012``)`\
[`rolling_summary`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)`(``r``)`

The script `data-raw/rolling_sapi.R` in the package repository does the
same and computes the calendar selection of every origin only once.

## Reference

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526–534.
