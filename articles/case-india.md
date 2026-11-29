# Case study: Diwali in India's industrial production

Diwali, the festival of lights, follows the Hindu lunisolar calendar and
falls in October or November. Many factories close for several days, so
industrial production dips. The data set `india_iip` holds the monthly
index of industrial production of India from April 2005 to November 2014
(from the R package seasonal).

``` r

library(lunarcast)
library(ggplot2)
diwali <- list(diwali = holiday_dates("diwali"))
iip <- data.frame(date = ts_dates(india_iip), value = as.numeric(india_iip))
ggplot(iip, aes(date, value)) +
  geom_vline(xintercept = diwali$diwali[diwali$diwali >= min(iip$date) &
                                          diwali$diwali <= max(iip$date)],
             colour = "darkorange", linetype = "dashed") +
  geom_line() +
  labs(x = NULL, y = "Index", caption = "Dashed lines: Diwali")
```

![](case-india_files/figure-html/data-1.png)

## The automatic model

``` r

fit <- lunarcast(india_iip, diwali)
fit
#> lunarcast: automatic calendar variation model
#> Monthly data, 116 observations from 2005-04 to 2014-11
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   diwali            constant  window [0, +7] days; effect x0.96 (-4%); AICc gain 24.3
#> 
#> Trend and seasonality: stochastic trend + seasonal ARIMA(2,1,1) (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(2,1,3)(2,1,1)[12] (regression with ARIMA errors), AICc = -470.3
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure  RMSE    SE
#>  stochastic trend + Fourier terms (5 harmonics)  7.16 1.069
#>             stochastic trend + seasonal dummies  7.43 1.099
#>        stochastic trend + seasonal ARIMA(2,1,1)  7.49 0.980
#>               stochastic trend + no seasonality 10.84 0.849
```

The window chosen by lunarcast runs from three days before to a week
after Diwali, and the effect is the same every year: a month that
contains the whole window has production about 3.8% below its usual
level. The effect is small next to the other movements of the series,
but it is estimated precisely (standard error 0.0061 on the log scale).

``` r

autoplot(forecast(fit, h = 24), include = 72) + labs(y = "Index")
```

![](case-india_files/figure-html/forecast-1.png)

## Forecasts for the last two years

The models are fitted to the data up to November 2012 and forecast the
next 24 months. The holiday months are the months that contain Diwali.

``` r

res <- holdout(india_iip, diwali, 24)
knitr::kable(res, digits = 2, col.names = c("Model", "RMSE, all months",
                                            "RMSE, holiday months"))
```

| Model          | RMSE, all months | RMSE, holiday months |
|:---------------|-----------------:|---------------------:|
| lunarcast      |            16.93 |                23.80 |
| classical      |            10.29 |                17.08 |
| seasonal ARIMA |             7.82 |                13.36 |

Here the seasonal ARIMA model has the smallest error over all months and
also in the Diwali months. The series is short (less than eight years
before the test period) and the Diwali effect is small, so the gain from
modelling the holiday is probably smaller than the cost of choosing a
richer model from few data. lunarcast is most useful when the holiday
effect is large or changes over time, as in the [Indonesian case
study](https://novrisuhermi.github.io/lunarcast/articles/case-indonesia.md);
for a small and stable effect, a simpler model can be enough.
