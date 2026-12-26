# Case study: Chinese New Year in China's foreign trade

The Chinese New Year (Spring Festival) is the main holiday of the
Chinese calendar. Factories and ports close for a week or more, and many
workers travel home for several weeks. The holiday falls between 21
January and 20 February, so in monthly data it moves between January and
February. The data set `china_trade` holds the monthly exports and
imports of China from July 1983 to December 2013, in 100 million US
dollars (from the R package seasonal).

``` r

library(lunarcast)
library(ggplot2)
cny <- list(cny = holiday_dates("chinese_new_year"))
trade <- data.frame(date = rep(ts_dates(china_trade), 2), value = c(china_trade),
                    series = rep(c("imports", "exports"), each = nrow(china_trade)))
ggplot(subset(trade, date >= as.Date("2004-01-01")), aes(date, value, colour = series)) +
  geom_vline(xintercept = cny$cny[cny$cny >= as.Date("2004-01-01") &
                                    cny$cny <= as.Date("2013-12-31")],
             colour = "grey75", linetype = "dashed") +
  geom_line() +
  scale_colour_manual(values = c(exports = "#2c5d8f", imports = "#d95f02")) +
  labs(x = NULL, y = "100 million US dollars", colour = NULL,
       caption = "Dashed lines: Chinese New Year") +
  theme(legend.position = "bottom")
```

![](case-china_files/figure-html/data-1.png)

Trade usually falls around the New Year and recovers in March, but
whether January or February is lower depends on the date of the holiday.

## The automatic model

``` r

fit_x <- lunarcast(china_trade[, "exports"], cny)
fit_m <- lunarcast(china_trade[, "imports"], cny)
fit_m
#> lunarcast: automatic calendar variation model
#> Monthly data, 366 observations from 1983-07 to 2013-12
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   cny               constant  window [0, +7] days; effect x0.68 (-32%); AICc gain 17.1
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(0,1,2) (regression with ARIMA errors), AICc = -264.3
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE   SE
#>        stochastic trend + seasonal ARIMA(2,1,1)  139 25.2
#>               stochastic trend + no seasonality  149 13.8
#>  stochastic trend + Fourier terms (5 harmonics)  176 25.3
#>             stochastic trend + seasonal dummies  188 27.9
fit_x
#> lunarcast: automatic calendar variation model
#> Monthly data, 366 observations from 1983-07 to 2013-12
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   cny               two-level window [-28, 0] days; effects x0.42 to x1.49, next x1.27; AICc gain 103.7
#> 
#> Trend and seasonality: stochastic trend + seasonal ARIMA(2,1,1) (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(0,1,2)(2,1,1)[12] (regression with ARIMA errors), AICc = -715.9
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE   SE
#>  stochastic trend + Fourier terms (5 harmonics)  148 19.1
#>             stochastic trend + seasonal dummies  152 17.3
#>        stochastic trend + seasonal ARIMA(2,1,1)  155 23.1
#>               stochastic trend + no seasonality  253 46.4
#> 
#> Effect of every occurrence of cny; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event    alpha     se ratio
#>  1984-02-02 -0.30385 0.0751 0.738
#>  1985-02-20 -0.17311 0.0990 0.841
#>  1986-02-09 -0.09025 0.1006 0.914
#>  1987-01-29  0.00654 0.0643 1.007
#>  1988-02-17  0.36443 0.0909 1.440
#>  1989-02-06 -0.08676 0.0870 0.917
#>  1990-01-27 -0.35036 0.0722 0.704
#>  1991-02-15 -0.28439 0.1246 0.752
#>  1992-02-04 -0.33554 0.0865 0.715
#>  1993-01-23 -0.87857 0.1159 0.415
#>  1994-02-10 -0.53005 0.1344 0.589
#>  1995-01-31 -0.08297 0.0654 0.920
#>  1996-02-19  0.00625 0.0959 1.006
#>  1997-02-07  0.03625 0.0884 1.037
#>  1998-01-28 -0.01414 0.0666 0.986
#>  1999-02-16 -0.17971 0.1124 0.836
#>  2000-02-05  0.09536 0.0834 1.100
#>  2001-01-24 -0.13204 0.0850 0.876
#>  2002-02-12  0.14830 0.1026 1.160
#>  2003-02-01  0.15114 0.0710 1.163
#>  2004-01-22 -0.00770 0.0926 0.992
#>  2005-02-09  0.06338 0.0985 1.065
#>  2006-01-29  0.09768 0.0654 1.103
#>  2007-02-18  0.39618 0.0858 1.486
#>  2008-02-07  0.27193 0.0855 1.312
#>  2009-01-26  0.12534 0.0748 1.134
#>  2010-02-14  0.29958 0.0950 1.349
#>  2011-02-03  0.27218 0.0792 1.313
#>  2012-01-23  0.12271 0.0897 1.131
#>  2013-02-10  0.33029 0.1018 1.391
```

For imports lunarcast chooses a constant effect in the week that starts
with the New Year. On the log scale the drop has been stable since the
1980s, even though trade grew more than a hundredfold: a month that
contains the whole window has imports 32% below their usual level.

Exports react differently. The window covers the four weeks before the
New Year, and the effect changes over the years:

``` r

autoplot(fit_x)
```

![](case-china_files/figure-html/effects-1.png)

Until 1999 exports in these weeks were below their usual level in 12 of
16 years. Since 2000 they have been above it in 12 of 14 years, which
fits with orders that are shipped before the factories close.

The date of the New Year decides which months the window covers. For an
early New Year it reaches back into December:

``` r

w <- holiday_window(cny$cny, fit_x$window$cny, china_trade)[, 1]
round(window(ts(w, start = start(china_trade), frequency = 12),
             start = c(2009, 1), end = c(2013, 3)), 2)
#>       Jan  Feb  Mar  Apr  May  Jun  Jul  Aug  Sep  Oct  Nov  Dec
#> 2009 0.90 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2010 0.52 0.48 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2011 0.90 0.10 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.21
#> 2012 0.79 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2013 0.66 0.34 0.00
```

The forecasts follow the holiday: the New Year falls on 31 January in
2014, so that the window lies in January, and on 19 February in 2015, so
that two thirds of it lie in February.

``` r

autoplot(forecast(fit_x, h = 24), include = 72) +
  labs(y = "Exports, 100 million US dollars")
```

![](case-china_files/figure-html/forecast-1.png)

## Forecasts for 2012 and 2013

The models are fitted to the data up to December 2011 and forecast the
next 24 months. The holiday months are the months that contain the New
Year.

``` r

res <- rbind(cbind(series = "exports", holdout(china_trade[, "exports"], cny, 24)),
             cbind(series = "imports", holdout(china_trade[, "imports"], cny, 24)))
knitr::kable(res, digits = 1, col.names = c("Series", "Model", "RMSE, all months",
                                            "RMSE, holiday months"))
```

| Series  | Model          | RMSE, all months | RMSE, holiday months |
|:--------|:---------------|-----------------:|---------------------:|
| exports | lunarcast      |            127.8 |                 34.3 |
| exports | classical      |             97.2 |                183.6 |
| exports | seasonal ARIMA |            238.1 |                 60.0 |
| imports | lunarcast      |            283.7 |                117.5 |
| imports | classical      |            261.1 |                293.4 |
| imports | seasonal ARIMA |            310.8 |                230.8 |

The results are mixed. Over all months the smallest error is that of the
classical model for both series; in the New Year months it is that of
lunarcast for both series. With two New Years in the test period such
comparisons are noisy. The classical model is fitted on the original
scale and the other two on the log scale; for series with a strong trend
it is worth comparing both, for example with `lambda = NULL` (additive
effects on the original scale) in
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md).

For seasonal adjustment rather than forecasting, X-13ARIMA-SEATS offers
Chinese New Year regressors through `genhol()` in the R package seasonal
(Sax and Eddelbuettel, 2018), which also distributes these data.
