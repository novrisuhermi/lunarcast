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

Every year trade drops in the month of the New Year and recovers in
March, but whether January or February drops depends on the date of the
holiday.

## The automatic model

``` r

fit_x <- lunarcast(china_trade[, "exports"], cny)
fit_m <- lunarcast(china_trade[, "imports"], cny)
fit_x
#> lunarcast: Regression with ARIMA(0,1,1)(2,0,1)[12] errors | AICc = -663.7 
#> Structure (cv, 1se): stochastic + SARMA(2,0,1), d = 1
#> Cross-validated RMSE of the candidate structures:
#>                  structure RMSE   SE
#>  stochastic + SARMA(2,0,1)  186 31.9
#>  stochastic + fourier(K=5)  191 28.8
#>         stochastic + dummy  194 25.9
#>          stochastic + none  241 46.6
#> 
#> cny: constant effect, window [-28, +14] days
#>   alpha     se ratio
#>  -0.127 0.0421 0.881
holiday_effects(fit_m)
#>   holiday     type event      alpha         se   ratio
#> 1     cny constant  <NA> -0.2512087 0.03782437 0.77786
```

For both series lunarcast chooses a constant effect: on the log scale
the drop has been stable since the 1980s, even though trade grew more
than a hundredfold. The window starts four weeks before the New Year,
when the factories wind down and workers leave, and ends one or two
weeks after it. A month that contains the whole window has exports 12%
and imports 22% below their usual level. In years with an early New Year
the window is split between January and February, so both months fall:

``` r

w <- holiday_window(cny$cny, fit_x$window$cny, china_trade)[, 1]
round(window(ts(w, start = start(china_trade), frequency = 12),
             start = c(2009, 1), end = c(2013, 3)), 2)
#>       Jan  Feb  Mar  Apr  May  Jun  Jul  Aug  Sep  Oct  Nov  Dec
#> 2009 0.72 0.21 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2010 0.35 0.65 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2011 0.60 0.40 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.14
#> 2012 0.72 0.14 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2013 0.44 0.56 0.00
```

The forecasts put the drop in the right month: the New Year falls on 31
January in 2014 and on 19 February in 2015.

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
| exports | lunarcast      |            329.2 |                244.4 |
| exports | classical m6   |             97.2 |                183.6 |
| exports | seasonal ARIMA |            238.1 |                 60.0 |
| imports | lunarcast      |            316.2 |                166.9 |
| imports | classical m6   |            261.1 |                293.4 |
| imports | seasonal ARIMA |            310.8 |                230.8 |

``` r

best <- function(s, col) {
  r <- res[res$series == s, ]
  r$model[which.min(r[[col]])]
}
```

The results are mixed. Over all months the smallest error is that of the
classical model m6 for exports and of the classical model m6 for
imports; in the New Year months it is that of the seasonal ARIMA model
for exports and of lunarcast for imports. With two New Years in the test
period such comparisons are noisy. The classical model is fitted on the
original scale and the other two on the log scale; for series with a
strong trend it is worth comparing both, for example with
`lambda = NULL` (additive effects on the original scale) in
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md).

For seasonal adjustment rather than forecasting, X-13ARIMA-SEATS offers
Chinese New Year regressors through `genhol()` in the R package seasonal
(Sax and Eddelbuettel, 2018), which also distributes these data.
