# Case study: Ramadan and Eid in Indonesia

Indonesians search for different things in the weeks around Ramadan, Eid
al-Fitr (Lebaran) and Eid al-Adha. The data set `trends_id` holds the
monthly Google Trends index of seven such keywords from 2004 to 2026,
the same series as in the [calendar variation web
app](https://novrisuhermi.github.io/apps/calendar-variation/). This
article fits lunarcast to each of them. It uses the period since January
2015, when all seven keywords had enough searches to be positive,
because the model works on the log scale.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
`kw`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``kurma ``=`` ``"kurma (dates)"``, peci ``=`` ``"peci (cap)"``, ketupat ``=`` ``"ketupat (rice cake)"``,`\
`        sarung ``=`` ``"sarung (sarong)"``, sate ``=`` ``"sate (satay)"``,`\
`        opor_ayam ``=`` ``"opor ayam (chicken curry)"``, lebaran ``=`` ``"lebaran (Eid al-Fitr)"``)`\
`holiday_of`` ``<-`` `[`c`](https://rdrr.io/r/base/c.html)`(``kurma ``=`` ``"fitri"``, peci ``=`` ``"fitri"``, ketupat ``=`` ``"fitri"``, sarung ``=`` ``"fitri"``,`\
`                sate ``=`` ``"adha"``, opor_ayam ``=`` ``"fitri"``, lebaran ``=`` ``"fitri"``)`\
`hol`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``fitri ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)``, adha ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)``)`\
`y``   ``<-`` `[`window`](https://rdrr.io/r/stats/window.html)`(``trends_id``, start ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2015``, ``1``)``)`\
\
`long`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``date ``=`` `[`rep`](https://rdrr.io/r/base/rep.html)`(``ts_dates``(``y``)``, `[`ncol`](https://rdrr.io/r/base/nrow.html)`(``y``)``)``, value ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``y``)``,`\
`                   keyword ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(``kw``, each ``=`` `[`nrow`](https://rdrr.io/r/base/nrow.html)`(``y``)``)``, ``kw``)``)`\
`marks`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``kw``)``, ``function``(``k``)`` ``{`\
`  ``d`` ``<-`` ``hol``[[``holiday_of``[[``k``]``]``]``]`\
`  ``d`` ``<-`` ``d``[``d`` ``>=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``long``$``date``)`` ``&`` ``d`` ``<=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``long``$``date``)``]`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``keyword ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``kw``[[``k``]``]``, ``kw``)``, date ``=`` ``d``)`\
`}``)``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``long``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``date``, ``value``)``)`` ``+`\
`  `[`geom_vline`](https://rdrr.io/pkg/ggplot2/man/geom_abline.html)`(``data ``=`` ``marks``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``xintercept ``=`` ``date``)``, colour ``=`` ``"darkorange"``,`\
`             alpha ``=`` ``0.5``, linewidth ``=`` ``0.3``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(``linewidth ``=`` ``0.4``)`` ``+`\
`  `[`facet_wrap`](https://rdrr.io/pkg/ggplot2/man/facet_wrap.html)`(`[`vars`](https://rdrr.io/pkg/ggplot2/man/vars.html)`(``keyword``)``, ncol ``=`` ``2``, scales ``=`` ``"free_y"``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"Google Trends index"``,`\
`       caption ``=`` ``"Orange lines: Eid al-Fitr (for sate: Eid al-Adha)"``)`

![](case-indonesia_files/figure-html/data-1.png)

| Keyword | Why it peaks | Holiday in the model |
|----|----|----|
| kurma | dates are eaten to break the fast | Eid al-Fitr |
| peci | the cap is bought for the Eid prayers | Eid al-Fitr |
| ketupat | rice cakes are served on Lebaran | Eid al-Fitr |
| sarung | sarongs are worn during Ramadan and on Lebaran | Eid al-Fitr |
| sate | satay is grilled from the sacrificial meat | Eid al-Adha |
| opor ayam | the classic Lebaran dish | Eid al-Fitr |
| lebaran | searches for the holiday itself | Eid al-Fitr |

## The automatic model for every keyword

Each model gets the dates of one holiday and chooses everything else:
the window around the holiday, whether its effect is the same every year
or different for every occurrence, and the trend and seasonal structure.

\
`fits`` ``<-`` `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``kw``)``, ``function``(``k``)`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``y``[``, ``k``]``, ``hol``[``holiday_of``[[``k``]``]``]``)``)`\
[`names`](https://rdrr.io/r/base/names.html)`(``fits``)`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``kw``)`\
\
`win_text`` ``<-`` ``function``(``w``)`` `[`sprintf`](https://rdrr.io/r/base/sprintf.html)`(``"[%+d, %+d]"``, ``w``[``1``]``, ``w``[``2``]``)`\
`summ`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``fits``)``, ``function``(``k``)`` ``{`\
`  ``f`` ``<-`` ``fits``[[``k``]``]`\
`  ``h`` ``<-`` ``holiday_of``[[``k``]``]`\
`  `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``keyword ``=`` ``kw``[[``k``]``]``, window ``=`` ``win_text``(``f``$``window``[[``h``]``]``)``,`\
`             effect ``=`` ``f``$``effect``[[``h``]``]``, structure ``=`` `[`glance`](https://rdrr.io/pkg/generics/man/glance.html)`(``f``)``$``structure``,`\
`             ratio ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(`[`tail`](https://rdrr.io/r/utils/head.html)`(`[`holiday_effects`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)`(``f``)``$``ratio``, ``1``)``, ``2``)``)`\
`}``)``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``summ``, col.names ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Keyword"``, ``"Window (days)"``, ``"Effect"``,`\
`                                 ``"Trend + seasonality"``, ``"Latest effect (ratio)"``)``)`

| Keyword | Window (days) | Effect | Trend + seasonality | Latest effect (ratio) |
|:---|:---|:---|:---|---:|
| kurma (dates) | \[-28, +0\] | two-level | stochastic + SARMA(2,0,0) | 2.42 |
| peci (cap) | \[-28, +0\] | constant | stochastic + none | 2.29 |
| ketupat (rice cake) | \[-14, +14\] | constant | stochastic + SARMA(2,1,1) | 3.11 |
| sarung (sarong) | \[-28, +0\] | two-level | stochastic + none | 2.09 |
| sate (satay) | \[+0, +3\] | constant | stochastic + SARMA(2,0,1) | 1.87 |
| opor ayam (chicken curry) | \[-28, +14\] | constant | stochastic + none | 5.32 |
| lebaran (Eid al-Fitr) | \[-28, +7\] | constant | none + SARMA(2,1,1) | 8.65 |

The window is given in days relative to the holiday: `[-28, +0]` covers
the last four weeks of Ramadan and Eid itself. The ratio is the factor
by which the holiday multiplies the usual level of a month that contains
the whole window; for an effect that differs between occurrences it is
the effect of the latest one. The ratios range from 1.9 (sate (satay))
to 8.7 (lebaran (Eid al-Fitr)). For Eid al-Fitr the windows start two to
four weeks before the holiday: people search for what they need during
Ramadan.

Where the effect differs between occurrences,
[`autoplot()`](https://rdrr.io/pkg/ggplot2/man/autoplot.html) shows how
it has changed and what lunarcast expects for the next Eid:

\
`two_level`` ``<-`` `[`names`](https://rdrr.io/r/base/names.html)`(``fits``)``[`[`vapply`](https://rdrr.io/r/base/lapply.html)`(``fits``, ``function``(``f``)`` `[`any`](https://rdrr.io/r/base/any.html)`(`[`unlist`](https://rdrr.io/r/base/unlist.html)`(``f``$``effect``)`` ``==`` ``"two-level"``)``,`\
`                                `[`logical`](https://rdrr.io/r/base/logical.html)`(``1``)``)``]`\
`for`` ``(``k`` ``in`` ``two_level``)`` `[`print`](https://rdrr.io/r/base/print.html)`(`[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(``fits``[[``k``]``]``)`` ``+`` `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``title ``=`` ``kw``[[``k``]``]``)``)`

![](case-indonesia_files/figure-html/effects-1.png)![](case-indonesia_files/figure-html/effects-2.png)

The forecasts follow the holiday into the right month. For searches for
“lebaran”:

\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(`[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fits``$``lebaran``, h ``=`` ``18``)``, include ``=`` ``60``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``y ``=`` ``"Google Trends index"``)`

![](case-indonesia_files/figure-html/forecast-1.png)

## Forecasts for 2025 and 2026

The last 22 months, January 2025 to October 2026, contain two Eids of
each kind. The models are fitted to the data up to December 2024 and
forecast these months; the table gives the RMSE over all months and over
the months that contain the holiday or the four weeks before it. The
classical model is m6 (stochastic trend and seasonality with a
holiday-month dummy), and the seasonal ARIMA model has no holiday
regressors.

\
`res`` ``<-`` `[`do.call`](https://rdrr.io/r/base/do.call.html)`(``rbind``, `[`lapply`](https://rdrr.io/r/base/lapply.html)`(`[`names`](https://rdrr.io/r/base/names.html)`(``kw``)``, ``function``(``k``)`` ``{`\
`  ``h`` ``<-`` ``holiday_of``[[``k``]``]`\
`  `[`cbind`](https://rdrr.io/r/base/cbind.html)`(``keyword ``=`` ``kw``[[``k``]``]``, ``holdout``(``y``[``, ``k``]``, ``hol``[``h``]``, ``22``, `[`c`](https://rdrr.io/r/base/c.html)`(``-``28``, ``0``)``)``)`\
`}``)``)`\
`wide`` ``<-`` `[`reshape`](https://rdrr.io/r/stats/reshape.html)`(``res``, idvar ``=`` ``"keyword"``, timevar ``=`` ``"model"``, direction ``=`` ``"wide"``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``wide``, digits ``=`` ``2``, row.names ``=`` ``FALSE``,`\
`             col.names ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Keyword"``, `[`paste`](https://rdrr.io/r/base/paste.html)`(`[`rep`](https://rdrr.io/r/base/rep.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"All:"``, ``"Holiday:"``)``, ``3``)``,`\
`                                            `[`rep`](https://rdrr.io/r/base/rep.html)`(`[`unique`](https://rdrr.io/r/base/unique.html)`(``res``$``model``)``, each ``=`` ``2``)``)``)``)`

| Keyword | All: lunarcast | Holiday: lunarcast | All: classical m6 | Holiday: classical m6 | All: seasonal ARIMA | Holiday: seasonal ARIMA |
|:---|---:|---:|---:|---:|---:|---:|
| kurma (dates) | 11.57 | 28.54 | 12.32 | 28.85 | 12.97 | 33.56 |
| peci (cap) | 8.17 | 17.37 | 6.56 | 12.95 | 6.42 | 10.88 |
| ketupat (rice cake) | 10.53 | 18.00 | 6.08 | 9.72 | 10.90 | 9.95 |
| sarung (sarong) | 4.24 | 4.76 | 7.53 | 11.08 | 7.90 | 16.09 |
| sate (satay) | 5.81 | 12.11 | 4.12 | 4.54 | 7.45 | 12.59 |
| opor ayam (chicken curry) | 3.57 | 5.63 | 5.37 | 13.52 | 7.69 | 15.52 |
| lebaran (Eid al-Fitr) | 14.32 | 4.71 | 13.53 | 31.38 | 18.43 | 44.41 |

\
`best_all`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``res``)``)``, ``res``$``keyword``, ``function``(``i``)`` ``res``$``model``[``i``]``[`[`which.min`](https://rdrr.io/r/base/which.min.html)`(``res``$``all``[``i``]``)``]``)`\
`best_hol`` ``<-`` `[`tapply`](https://rdrr.io/r/base/tapply.html)`(`[`seq_len`](https://rdrr.io/r/base/seq.html)`(`[`nrow`](https://rdrr.io/r/base/nrow.html)`(``res``)``)``, ``res``$``keyword``, ``function``(``i``)`` ``res``$``model``[``i``]``[`[`which.min`](https://rdrr.io/r/base/which.min.html)`(``res``$``holiday``[``i``]``)``]``)`

lunarcast has the smallest error over all months for 3 of the seven
keywords (kurma (dates), opor ayam (chicken curry), sarung (sarong)) and
the smallest error in the holiday months for 4 (kurma (dates), lebaran
(Eid al-Fitr), opor ayam (chicken curry), sarung (sarong)). For the
other keywords the classical or the seasonal ARIMA model forecast better
in this period. Two Eids are a small test, so these numbers vary from
period to period; the [rolling-origin evaluation of
sapi](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.md)
over fourteen years is a more reliable comparison.
