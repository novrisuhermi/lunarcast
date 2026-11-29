# Get started with lunarcast

lunarcast forecasts monthly and quarterly series that react to **moving
holidays**: holidays such as Eid al-Fitr, Eid al-Adha, the Chinese New
Year or Easter, whose Gregorian date changes every year. This vignette
walks through a complete analysis. The method is explained in
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md),
and the article [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html)
on the package website compares it with the classical calendar variation
model.

## Installation

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"lunarcast"``)`\
\
`# development version`\
`# install.packages("pak")`\
`pak``::`[`pak`](https://rdrr.io/pkg/pak/man/pak.html)`(``"novrisuhermi/lunarcast"``)`

## The data

The package contains `sapi`, the monthly Google Trends index for “sapi”
(cattle) in Indonesia. Interest peaks before Eid al-Adha, when cattle
are bought for the sacrifice.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``sapi``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"Google Trends index"``, title ``=`` ``"Search interest in \"sapi\""``)`

![](lunarcast_files/figure-html/data-1.png)

Two features make this series hard: the peaks move to an earlier month
every few years, and their size changes, from almost nothing in 2004 to
more than three times the usual level in the late 2010s.

## Step 1: holiday dates

\
`adha`` ``<-`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)`\
[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``, years ``=`` ``2024``:``2028``, details ``=`` ``TRUE``)`\
`#>         date calendar_year    status source close_call`\
`#> 1 2024-06-17          1445  official    KMA      FALSE`\
`#> 2 2025-06-06          1446  official    KMA      FALSE`\
`#> 3 2026-05-27          1447  official    KMA      FALSE`\
`#> 4 2027-05-17          1448 scheduled    SKB      FALSE`\
`#> 5 2028-05-05          1449 projected MABIMS      FALSE`

[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
gives the Indonesian dates of Eid al-Adha (from 2004) and Eid al-Fitr
(from 1962) up to 2050. Past dates are the decisions of the government;
the next year follows the official holiday calendar and later years are
projections that can still move by one day (see
[`?holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
for the sources). The same function gives the dates of many other moving
holidays, in the Islamic, Chinese, Korean, Vietnamese, Hindu, Hebrew and
Christian calendars;
[`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
lists them, and the article [Holiday
calendars](https://novrisuhermi.github.io/lunarcast/articles/holiday-calendars.html)
shows how they move. Any other holiday is simply a vector of dates.

\
[`easter_dates`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)`(``2025``:``2026``, offset ``=`` ``-``2``)``   ``# Good Friday`\
`#> [1] "2025-04-18" "2026-04-03"`\
`my_holiday`` ``<-`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"2024-03-11"``, ``"2025-03-29"``, ``"2026-03-19"``)``)`

## Step 2: from dates to regressors

A holiday influences the days around it, not a calendar month.
[`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
computes the share of a window of days around each occurrence that falls
in each month.

\
`w`` ``<-`` `[`holiday_window`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)`(``adha``, window ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, y ``=`` ``sapi``)`\
[`window`](https://rdrr.io/r/stats/window.html)`(``w``, start ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``6``)``, end ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``9``)``)`\
`#>            Jun       Jul       Aug       Sep`\
`#> 2020 0.0000000 0.3636364 0.6363636 0.0000000`

Eid al-Adha fell on 31 July 2020. The window from three days before to
seven days after puts 36% of the holiday in July and 64% in August,
where the searches indeed peaked. A monthly dummy would have put
everything in July. You do not need to build these regressors yourself;
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
does it and chooses the window.

## Step 3: fit the model

The automatic model needs only the series and the holiday dates:

\
`hol`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha  ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)``,`\
`            fitri ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)``)`\
`fit`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, ``hol``)``   ``# fully automatic, about a minute`

It chooses the window and the type of effect of every holiday, the trend
and the seasonal structure. For `sapi` it selects a window from 3 days
before to 7 days after Eid al-Adha with a different effect at every
occurrence, a constant effect of Eid al-Fitr over the last four weeks of
Ramadan, and a stochastic trend without a seasonal component. To keep
this vignette fast, these choices are fixed here, which gives the same
model in a few seconds:

\
`hol`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha  ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)``,`\
`            fitri ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)``)`\
`fit`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, ``hol``,`\
`                 window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, fitri ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``28``, ``3``)``)``,`\
`                 effect ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``"two-level"``, fitri ``=`` ``"constant"``)``,`\
`                 trend ``=`` ``"stochastic"``, season ``=`` ``"none"``)`\
`fit`\
`#> lunarcast: Regression with ARIMA(5,1,1) errors | AICc = -281.2 `\
`#> Structure (fixed): stochastic + none, d = 1`\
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

How to read the output:

- The first line is the fitted regression with ARIMA errors and its
  AICc.
- `Structure` is the trend and seasonal structure. In the automatic
  model the trend type comes from KPSS tests, and a table lists the
  candidate seasonal structures with their cross-validated RMSE and its
  standard error; the default one-SE rule takes the simplest structure
  within one standard error of the best.
- For each holiday you see whether its effect is `constant` or
  `two-level`, the window in days around the holiday and, for two-level
  effects, the level-2 rule used to forecast the next effect.
- `ratio` is the multiplicative effect e^{\alpha}: 2.5 means that the
  holiday (when its whole window falls in one month) multiplies the
  level of that month by 2.5.

## Step 4: inspect the holiday effects

\
`eff`` ``<-`` `[`holiday_effects`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)`(``fit``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``eff``, ``4``)`\
`#>   holiday      type      event      alpha        se     ratio`\
`#> 1    adha two-level 2004-02-01 -0.2281102 0.1923418 0.7960366`\
`#> 2    adha two-level 2005-01-21  0.1387159 0.1117846 1.1487977`\
`#> 3    adha two-level 2006-01-10 -0.1880671 0.1044641 0.8285591`\
`#> 4    adha two-level 2006-12-31 -0.4217229 0.2083846 0.6559158`\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``fit``)`

![](lunarcast_files/figure-html/effects-1.png)

Each point is the effect of one Eid al-Adha with its 95% confidence
interval; the open circle is the forecast for the next occurrence. The
effect grew until the late 2010s and has declined since, which a single
constant effect cannot represent.

## Step 5: forecast

\
`fc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``)`\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``fc``, include ``=`` ``60``)`

![](lunarcast_files/figure-html/forecast-1.png)

\
`fc``$``future_effects`\
`#> $adha`\
`#>        event    alpha         se method    ratio`\
`#> 1 2026-05-27 0.943301 0.06229079  wmean 2.568446`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``forecast ``=`` ``fc``$``mean``, lower ``=`` ``fc``$``lower``[``, ``"95%"``]``,`\
`            upper ``=`` ``fc``$``upper``[``, ``"95%"``]``)``, ``1``)`\
`#>          forecast lower upper`\
`#> Dec 2025     20.8  16.1  26.9`\
`#> Jan 2026     21.5  15.9  29.0`\
`#> Feb 2026     22.5  16.2  31.3`\
`#> Mar 2026     24.2  17.3  33.8`\
`#> Apr 2026     21.3  15.1  30.0`\
`#> May 2026     45.3  31.5  65.0`\
`#> Jun 2026     30.0  21.1  42.9`\
`#> Jul 2026     21.0  14.7  29.9`\
`#> Aug 2026     21.0  14.6  30.2`\
`#> Sep 2026     21.0  14.6  30.4`\
`#> Oct 2026     21.1  14.5  30.7`\
`#> Nov 2026     21.1  14.4  31.0`\
`#> Dec 2026     21.1  14.3  31.2`

The forecast is the median on the original scale (`biasadj = TRUE` gives
the mean) with 80% and 95% intervals that include the uncertainty about
the next holiday effect. `fc$future_effects` shows the effect used for
each new occurrence and the rule that produced it.

### Scenarios

To ask “what if the next Eid al-Adha doubles the level?”, fix its
effect:

\
`sc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``, level2 ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`log`](https://rdrr.io/r/base/Log.html)`(``2``)``)``)`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``model ``=`` ``fc``$``mean``, scenario ``=`` ``sc``$``mean``)``[``5``:``7``, ``]``, ``1``)`\
`#>      model scenario`\
`#> [1,]  21.3     21.3`\
`#> [2,]  45.3     36.5`\
`#> [3,]  30.0     26.8`

## Taking control of the automatic choices

Every automatic choice can be fixed, as above, which also makes fitting
much faster.

| Argument | What it controls | Example |
|:---|:---|:---|
| `window` | days around each holiday | `window = list(adha = c(-3, 7), fitri = c(-28, 3))` |
| `window` | several windows for one holiday, one effect each | `window = list(adha = list(before = c(-14, -1), holiday = c(0, 3)))` |
| `effect` | constant or two-level effect | `effect = list(adha = "two-level", fitri = "constant")` |
| `trend`, `season` | trend and seasonal structure | `trend = "stochastic", season = "none"`; `trend = "cv"` compares both trend types |
| `select` | how the structure is chosen | `select = "aicc"` |
| `cv_rule`, `cv_years` | cross-validation rule and origins | `cv_rule = "min", cv_years = 3` |
| `level2` | rule for future effects | `level2 = list(adha = "rw")`, `level2 = "local"` |
| `outliers` | detect AO, LS and TC outliers | `outliers = TRUE` |
| `lambda` | transformation (`0` = log) | `lambda = NULL` for additive effects |

## The classical model

The classical calendar variation model, with a dummy for the holiday
month and the same effect every year, is available in the six structures
m1 to m6:

\
`m6`` ``<-`` `[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``sapi``, ``adha``, trend ``=`` ``"stochastic"``, season ``=`` ``"stochastic"``)`\
`m6`\
`#> Classical calendar variation model: stochastic trend + stochastic seasonality `\
`#> Calendar design: holiday dummy `\
`#> Regression with ARIMA(1,1,1)(1,0,2)[12] errors | AICc = 1708.9 `\
`#> Holiday effects (same every year, original scale):`\
`#>     term estimate   se`\
`#>  holiday    18.92 2.01`

Besides the holiday-month dummy, the classical model has two other
calendar designs: `design = "leadlag"` adds dummies for the months
before and after the holiday, and `design = "window"` uses proportional
windows (Bell and Hillmer, 1983), here the 14 days before the holiday
and the holiday with the three following days (by default the number of
days before the holiday is chosen by AICc):

\
[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``sapi``, ``adha``, trend ``=`` ``"stochastic"``, season ``=`` ``"stochastic"``,`\
`               design ``=`` ``"window"``,`\
`               window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``before ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``14``, ``-``1``)``, holiday ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``3``)``)``)`\
`#> Classical calendar variation model: stochastic trend + stochastic seasonality `\
`#> Calendar design: proportional windows: before [-14, -1] days, holiday [0, +3] days `\
`#> Regression with ARIMA(2,1,2)(2,0,0)[12] errors | AICc = 1654 `\
`#> Holiday effects (same every year, original scale):`\
`#>     term estimate    se`\
`#>   before    5.895 2.185`\
`#>  holiday   22.082 1.651`

[`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
fits all six structures at once, for one or several designs, and
[`forecast()`](https://rdrr.io/pkg/generics/man/forecast.html) works for
both kinds of models. The approaches are compared in the article [From
the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html),
and the case studies on the package website apply lunarcast to
Indonesian, Chinese and Indian data.

## ggplot2, tidy data and tsibbles

The plots above are ggplot2 objects, so they can be changed with the
usual ggplot2 functions.
[`tidy()`](https://rdrr.io/pkg/generics/man/tidy.html),
[`glance()`](https://rdrr.io/pkg/generics/man/glance.html) and
[`augment()`](https://rdrr.io/pkg/generics/man/augment.html) turn a
fitted model into data frames, as the broom package does for other
models:

\
[`head`](https://rdrr.io/r/utils/head.html)`(`[`tidy`](https://rdrr.io/pkg/generics/man/tidy.html)`(``fit``)``)`\
`#>   term component holiday event    estimate  std.error   statistic`\
`#> 1  ar1     arima    <NA>  <NA>  0.36926977 0.09320713   3.9618189`\
`#> 2  ar2     arima    <NA>  <NA>  0.05311742 0.07826525   0.6786846`\
`#> 3  ar3     arima    <NA>  <NA> -0.28484288 0.07234104  -3.9375003`\
`#> 4  ar4     arima    <NA>  <NA>  0.15139589 0.07826335   1.9344418`\
`#> 5  ar5     arima    <NA>  <NA> -0.17917941 0.07406541  -2.4192050`\
`#> 6  ma1     arima    <NA>  <NA> -0.75513411 0.06800839 -11.1035435`\
[`glance`](https://rdrr.io/pkg/generics/man/glance.html)`(``fit``)``[``, `[`c`](https://rdrr.io/r/base/c.html)`(``"nobs"``, ``"AICc"``, ``"model"``, ``"structure"``)``]`\
`#>   nobs      AICc                               model         structure`\
`#> 1  263 -281.2127 Regression with ARIMA(5,1,1) errors stochastic + none`\
`aug`` ``<-`` `[`augment`](https://rdrr.io/pkg/generics/man/augment.html)`(``fit``)`\
[`head`](https://rdrr.io/r/utils/head.html)`(``aug``)`\
`#>         date .observed  .fitted      .resid       .innov`\
`#> 1 2004-01-01        20 19.93903  0.06096616  0.003052964`\
`#> 2 2004-02-01        16 17.73432 -1.73431543 -0.102912765`\
`#> 3 2004-03-01        23 19.81772  3.18228222  0.148917841`\
`#> 4 2004-04-01        12 20.40875 -8.40875063 -0.531057111`\
`#> 5 2004-05-01        16 15.04851  0.95149232  0.061309893`\
`#> 6 2004-06-01        15 14.63941  0.36059233  0.024333153`

[`augment()`](https://rdrr.io/pkg/generics/man/augment.html) makes it
easy to build your own plots, for example the observed and fitted values
of the last five years:

\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(`[`subset`](https://rdrr.io/r/base/subset.html)`(``aug``, ``date`` ``>=`` `[`as.Date`](https://rdrr.io/r/base/as.Date.html)`(``"2021-01-01"``)``)``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``date``)``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(`[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``y ``=`` ``.observed``, colour ``=`` ``"observed"``)``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(`[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``y ``=`` ``.fitted``, colour ``=`` ``"fitted"``)``, linetype ``=`` ``"dashed"``)`` ``+`\
`  `[`scale_colour_manual`](https://rdrr.io/pkg/ggplot2/man/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``observed ``=`` ``"grey20"``, fitted ``=`` ``"#2c5d8f"``)``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"Google Trends index"``, colour ``=`` ``NULL``)`

![](lunarcast_files/figure-html/augment-plot-1.png)

[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md),
[`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
and the other functions also accept a tsibble with one monthly
(`yearmonth`) or quarterly (`yearquarter`) series:

\
`sapi_tbl`` ``<-`` ``tsibble``::`[`as_tsibble`](https://rdrr.io/pkg/tsibble/man/as-tsibble.html)`(``sapi``)`\
`sapi_tbl`\
`#> ``# A tsibble: 263 x 2 [1M]`\
`#>       index value`\
`#>       ``<mth>`` ``<dbl>`\
`#> `` 1`` 2004 Jan    20`\
`#> `` 2`` 2004 Feb    16`\
`#> `` 3`` 2004 Mar    23`\
`#> `` 4`` 2004 Apr    12`\
`#> `` 5`` 2004 May    16`\
`#> `` 6`` 2004 Jun    15`\
`#> `` 7`` 2004 Jul    14`\
`#> `` 8`` 2004 Aug    16`\
`#> `` 9`` 2004 Sep    12`\
`#> ``10`` 2004 Oct    17`\
`#> ``# ℹ 253 more rows`\
`fit_tbl`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi_tbl``, ``hol``,`\
`                     window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, fitri ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``28``, ``3``)``)``,`\
`                     effect ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``"two-level"``, fitri ``=`` ``"constant"``)``,`\
`                     trend ``=`` ``"stochastic"``, season ``=`` ``"none"``)`\
[`all.equal`](https://rdrr.io/r/base/all.equal.html)`(`[`holiday_effects`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)`(``fit_tbl``)``, `[`holiday_effects`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)`(``fit``)``)`\
`#> [1] TRUE`

## Evaluating forecasts

[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
refits models at the end of every year and forecasts the next year;
[`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
reports the RMSE overall, in holiday months, in years in which the
holiday moved to another month, and the mean and median of the yearly
RMSEs.

\
`models`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(`\
`  classic_m6 ``=`` ``function``(``y``, ``h``)`\
`    `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(`[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``y``, ``adha``, ``"stochastic"``, ``"stochastic"``)``, h ``=`` ``h``)``$``mean``,`\
`  lunarcast  ``=`` ``function``(``y``, ``h``)`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``, ``hol``)``, h ``=`` ``h``)``$``mean`\
`)`\
`r`` ``<-`` `[`rolling_origin`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)`(``sapi``, ``adha``, ``models``, first ``=`` ``2012``)`\
[`rolling_summary`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)`(``r``)`

[`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md)
gives RMSE, MAE, MAPE and sMAPE for a single test period.
