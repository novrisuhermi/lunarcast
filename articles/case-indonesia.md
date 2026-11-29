# Case study: Ramadan and Eid in Indonesia

Indonesians search for different things in the weeks around Ramadan, Eid
al-Fitr (Lebaran) and Eid al-Adha. The data set `trends_id` holds the
monthly Google Trends index of seven such keywords from 2004 to 2026,
the same series as in the [calendar variation web
app](https://novrisuhermi.github.io/apps/calendar-variation/). This
article fits lunarcast to each of them. It uses the period since January
2015, when all seven keywords had enough searches to be positive,
because the model works on the log scale.

``` r

library(lunarcast)
library(ggplot2)
kw <- c(kurma = "kurma (dates)", peci = "peci (cap)", ketupat = "ketupat (rice cake)",
        sarung = "sarung (sarong)", sate = "sate (satay)",
        opor_ayam = "opor ayam (chicken curry)", lebaran = "lebaran (Eid al-Fitr)")
holiday_of <- c(kurma = "fitri", peci = "fitri", ketupat = "fitri", sarung = "fitri",
                sate = "adha", opor_ayam = "fitri", lebaran = "fitri")
hol <- list(fitri = holiday_dates("idul_fitri"), adha = holiday_dates("idul_adha"))
y   <- window(trends_id, start = c(2015, 1))

long <- data.frame(date = rep(ts_dates(y), ncol(y)), value = c(y),
                   keyword = factor(rep(kw, each = nrow(y)), kw))
marks <- do.call(rbind, lapply(names(kw), function(k) {
  d <- hol[[holiday_of[[k]]]]
  d <- d[d >= min(long$date) & d <= max(long$date)]
  data.frame(keyword = factor(kw[[k]], kw), date = d)
}))
ggplot(long, aes(date, value)) +
  geom_vline(data = marks, aes(xintercept = date), colour = "darkorange",
             alpha = 0.5, linewidth = 0.3) +
  geom_line(linewidth = 0.4) +
  facet_wrap(vars(keyword), ncol = 2, scales = "free_y") +
  labs(x = NULL, y = "Google Trends index",
       caption = "Orange lines: Eid al-Fitr (for sate: Eid al-Adha)")
```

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

``` r

fits <- lapply(names(kw), function(k) lunarcast(y[, k], hol[holiday_of[[k]]]))
names(fits) <- names(kw)

win_text <- function(w) sprintf("[%+d, %+d]", w[1], w[2])
summ <- do.call(rbind, lapply(names(fits), function(k) {
  f <- fits[[k]]
  h <- holiday_of[[k]]
  data.frame(keyword = kw[[k]], window = win_text(f$window[[h]]),
             effect = f$effect[[h]], structure = glance(f)$structure,
             ratio = round(tail(holiday_effects(f)$ratio, 1), 2))
}))
knitr::kable(summ, col.names = c("Keyword", "Window (days)", "Effect",
                                 "Trend + seasonality", "Latest effect (ratio)"))
```

| Keyword | Window (days) | Effect | Trend + seasonality | Latest effect (ratio) |
|:---|:---|:---|:---|---:|
| kurma (dates) | \[-28, +0\] | two-level | stochastic trend + seasonal ARMA(2,0,0) | 2.73 |
| peci (cap) | \[-28, +0\] | constant | stochastic trend + no seasonality | 2.29 |
| ketupat (rice cake) | \[-14, +7\] | two-level | stochastic trend + Fourier (K=5) | 3.53 |
| sarung (sarong) | \[-28, +0\] | constant | stochastic trend + no seasonality | 1.99 |
| sate (satay) | \[+0, +3\] | constant | stochastic trend + seasonal ARMA(2,0,1) | 1.87 |
| opor ayam (chicken curry) | \[-28, +14\] | constant | stochastic trend + no seasonality | 5.32 |
| lebaran (Eid al-Fitr) | \[-28, +7\] | constant | no trend + seasonal ARMA(2,1,1) | 9.85 |

The window is given in days relative to the holiday: `[-28, +0]` covers
the last four weeks of Ramadan and Eid itself. The ratio is the factor
by which the holiday multiplies the usual level of a month that contains
the whole window; for an effect that differs between occurrences it is
the effect of the latest one. The ratios range from 1.9 (sate (satay))
to 9.8 (lebaran (Eid al-Fitr)). For Eid al-Fitr the windows start two to
four weeks before the holiday: people search for what they need during
Ramadan.

Where the effect differs between occurrences,
[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
shows how it has changed and what lunarcast expects for the next Eid:

``` r

two_level <- names(fits)[vapply(fits, function(f) any(unlist(f$effect) == "two-level"),
                                logical(1))]
for (k in two_level) print(autoplot(fits[[k]]) + labs(title = kw[[k]]))
```

![](case-indonesia_files/figure-html/effects-1.png)![](case-indonesia_files/figure-html/effects-2.png)

The forecasts follow the holiday into the right month. For searches for
“lebaran”:

``` r

autoplot(forecast(fits$lebaran, h = 18), include = 60) +
  labs(y = "Google Trends index")
```

![](case-indonesia_files/figure-html/forecast-1.png)

## Forecasts for 2025 and 2026

The last 22 months, January 2025 to October 2026, contain two Eids of
each kind. The models are fitted to the data up to December 2024 and
forecast these months; the table gives the RMSE over all months and over
the months that contain the holiday or the four weeks before it. The
classical model is the classical model with a stochastic trend, seasonal
ARIMA errors and a holiday-month dummy, and the seasonal ARIMA model has
no holiday regressors.

``` r

res <- do.call(rbind, lapply(names(kw), function(k) {
  h <- holiday_of[[k]]
  cbind(keyword = kw[[k]], holdout(y[, k], hol[h], 22, c(-28, 0)))
}))
wide <- reshape(res, idvar = "keyword", timevar = "model", direction = "wide")
knitr::kable(wide, digits = 2, row.names = FALSE,
             col.names = c("Keyword", paste(rep(c("All:", "Holiday:"), 3),
                                            rep(unique(res$model), each = 2))))
```

| Keyword | All: lunarcast | Holiday: lunarcast | All: classical | Holiday: classical | All: seasonal ARIMA | Holiday: seasonal ARIMA |
|:---|---:|---:|---:|---:|---:|---:|
| kurma (dates) | 11.50 | 28.38 | 12.32 | 28.85 | 12.97 | 33.56 |
| peci (cap) | 8.17 | 17.37 | 6.56 | 12.95 | 6.42 | 10.88 |
| ketupat (rice cake) | 9.75 | 4.26 | 6.08 | 9.72 | 10.90 | 9.95 |
| sarung (sarong) | 4.20 | 4.84 | 7.53 | 11.08 | 7.90 | 16.09 |
| sate (satay) | 5.81 | 12.11 | 4.12 | 4.54 | 7.45 | 12.59 |
| opor ayam (chicken curry) | 3.57 | 5.63 | 5.37 | 13.52 | 7.69 | 15.52 |
| lebaran (Eid al-Fitr) | 14.32 | 4.71 | 13.53 | 31.38 | 18.43 | 44.41 |

``` r

best_all <- tapply(seq_len(nrow(res)), res$keyword, function(i) res$model[i][which.min(res$all[i])])
best_hol <- tapply(seq_len(nrow(res)), res$keyword, function(i) res$model[i][which.min(res$holiday[i])])
```

lunarcast has the smallest error over all months for 3 of the seven
keywords (kurma (dates), opor ayam (chicken curry), sarung (sarong)) and
the smallest error in the holiday months for 5 (ketupat (rice cake),
kurma (dates), lebaran (Eid al-Fitr), opor ayam (chicken curry), sarung
(sarong)). For the other keywords the classical or the seasonal ARIMA
model forecast better in this period. Two Eids are a small test, so
these numbers vary from period to period; the [rolling-origin evaluation
of
sapi](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.md)
over fourteen years is a more reliable comparison.
