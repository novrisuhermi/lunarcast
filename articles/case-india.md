# Case study: Diwali in India's industrial production

Diwali, the festival of lights, follows the Hindu lunisolar calendar and
falls in October or November. Many factories close for several days, so
industrial production dips. The data set `india_iip` holds the monthly
index of industrial production of India from April 2005 to November 2014
(from the R package seasonal).

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
`diwali`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``diwali ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"diwali"``)``)`\
`iip`` ``<-`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``date ``=`` ``ts_dates``(``india_iip``)``, value ``=`` `[`as.numeric`](https://rdrr.io/r/base/numeric.html)`(``india_iip``)``)`\
[`ggplot`](https://rdrr.io/pkg/ggplot2/man/ggplot.html)`(``iip``, `[`aes`](https://rdrr.io/pkg/ggplot2/man/aes.html)`(``date``, ``value``)``)`` ``+`\
`  `[`geom_vline`](https://rdrr.io/pkg/ggplot2/man/geom_abline.html)`(``xintercept ``=`` ``diwali``$``diwali``[``diwali``$``diwali`` ``>=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``iip``$``date``)`` ``&`\
`                                          ``diwali``$``diwali`` ``<=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``iip``$``date``)``]``,`\
`             colour ``=`` ``"darkorange"``, linetype ``=`` ``"dashed"``)`` ``+`\
`  `[`geom_line`](https://rdrr.io/pkg/ggplot2/man/geom_path.html)`(``)`` ``+`\
`  `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``x ``=`` ``NULL``, y ``=`` ``"Index"``, caption ``=`` ``"Dashed lines: Diwali"``)`

![](case-india_files/figure-html/data-1.png)

## The automatic model

\
`fit`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``india_iip``, ``diwali``)`\
`fit`\
`#> lunarcast: Regression with ARIMA(0,1,4)(2,1,1)[12] errors | AICc = -467.1 `\
`#> Structure (cv, 1se): stochastic + SARMA(2,1,1), d = 1`\
`#> Cross-validated RMSE of the candidate structures:`\
`#>                  structure  RMSE   SE`\
`#>  stochastic + SARMA(2,1,1)  6.29 0.75`\
`#>         stochastic + dummy  7.26 1.10`\
`#>  stochastic + fourier(K=5)  7.56 1.25`\
`#>          stochastic + none 11.44 1.10`\
`#> `\
`#> diwali: constant effect, window [-3, +7] days`\
`#>    alpha      se ratio`\
`#>  -0.0411 0.00702  0.96`

The window chosen by lunarcast runs from three days before to a week
after Diwali, and the effect is the same every year: a month that
contains the whole window has production about 4% below its usual level.
The effect is small next to the other movements of the series, but it is
estimated precisely (standard error 0.007 on the log scale).

\
[`autoplot`](https://rdrr.io/pkg/ggplot2/man/autoplot.html)`(`[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``24``)``, include ``=`` ``72``)`` ``+`` `[`labs`](https://rdrr.io/pkg/ggplot2/man/labs.html)`(``y ``=`` ``"Index"``)`

![](case-india_files/figure-html/forecast-1.png)

## Forecasts for the last two years

The models are fitted to the data up to November 2012 and forecast the
next 24 months. The holiday months are the months that contain Diwali.

\
`res`` ``<-`` ``holdout``(``india_iip``, ``diwali``, ``24``)`\
`knitr``::`[`kable`](https://rdrr.io/pkg/knitr/man/kable.html)`(``res``, digits ``=`` ``2``, col.names ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Model"``, ``"RMSE, all months"``,`\
`                                            ``"RMSE, holiday months"``)``)`

| Model          | RMSE, all months | RMSE, holiday months |
|:---------------|-----------------:|---------------------:|
| lunarcast      |            16.93 |                23.80 |
| classical m6   |            10.29 |                17.08 |
| seasonal ARIMA |             7.82 |                13.36 |

Here the seasonal ARIMA has the smallest error over all months and the
seasonal ARIMA in the Diwali months. The series is short (less than
eight years before the test period) and the Diwali effect is small, so
the gain from modelling the holiday is probably smaller than the cost of
choosing a richer model from few data. lunarcast is most useful when the
holiday effect is large or changes over time, as in the [Indonesian case
study](https://novrisuhermi.github.io/lunarcast/articles/case-indonesia.md);
for a small and stable effect, a simpler model can be enough.
