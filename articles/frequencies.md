# Frequencies, automatic detection and fallbacks

lunarcast is built for monthly data, where moving holidays matter most,
but the same model works for data of any regular frequency. This article
gives the rules that lunarcast follows for each frequency, shows how it
finds out which holidays affect a series, and what it does when none
does.

## Rules for each frequency

| Data | Give `y` as | Holiday regressor of a period | Seasonality | Structure chosen by |
|----|----|----|----|----|
| Monthly, quarterly | `ts`, tsibble or data frame | share of the holiday window in the period | none, Fourier terms, seasonal dummies or seasonal ARMA errors | rolling-origin cross-validation, one-standard-error rule |
| Weekly | tsibble (`yearweek`) or data frame with dates | share of the window, relative to the shorter of the window and the week | Fourier terms for the year (52.18 weeks) | AICc |
| Daily | tsibble or data frame with `Date` | 1 for every day inside the window | Fourier terms for the week and the year | AICc |
| Hourly, minutes, other regular steps | tsibble or data frame with `POSIXct` | 1 for every period on a day inside the window | Fourier terms for the day, the week and the year | AICc |
| Yearly | not supported: every year contains each holiday, so there is no calendar variation |  |  |  |

The rules behind the table:

- **Placing the holidays in time.** A `ts` only knows the calendar for
  monthly and quarterly data, so weekly and finer data must carry their
  dates. Sub-daily data are read in the local clock time of their time
  zone, and the holidays are whole local days.
- **Window regressors.** For monthly and quarterly data the regressor is
  the share of the window that falls in the period (Bell and Hillmer,
  1983), so the effect is that of a period containing the whole window.
  For weekly and finer data the share is taken relative to the shorter
  of the window and the period: a day or an hour inside the window gets
  the whole effect, and so does a week inside a long window.
- **Seasonal periods.** For weekly and finer data the seasonal periods
  are one day, one week and one year, expressed in periods, kept when
  they are longer than two periods and the series covers them at least
  twice. Their Fourier terms are chosen one period at a time by AICc.
  Seasonal ARMA errors are not used, because their periods (7, 52.18,
  168, …) are long or not whole numbers.
- **Selection.** Cross-validation refits the full model many times,
  which is affordable for monthly data; for weekly and finer data the
  structure is chosen by AICc, and with more than 3000 observations the
  candidates are ranked with fast conditional-sum-of-squares fits. The
  holidays of weekly and finer data are selected with a preliminary
  seasonal structure, because the cycles of the week and the day
  dominate such data.
- **Very long series.** Holiday effects are day-level effects. For data
  of minutes over many months, aggregating to hours or days first loses
  nothing about the holidays and makes the model much faster.

## Automatic detection

By default (`holidays = "auto"`) lunarcast finds the holidays itself.
With a `country` it tries the moving holidays of that country; without
one it tries one holiday of every calendar (Eid al-Fitr and Eid al-Adha
of the Umm al-Qura calendar, the Chinese New Year, the Mid-Autumn
Festival, Diwali, Easter, Orthodox Easter, Passover and Rosh Hashanah):

``` r

library(lunarcast)
library(ggplot2)
country_holidays("Indonesia")
#> [1] "idul_fitri"       "idul_adha"        "chinese_new_year" "easter"
head(country_holidays(), 8)
#>     country                                                    holidays
#> 1 Indonesia             idul_fitri, idul_adha, chinese_new_year, easter
#> 2  Malaysia          eid_al_fitr, eid_al_adha, chinese_new_year, diwali
#> 3 Singapore  chinese_new_year, eid_al_fitr, eid_al_adha, diwali, easter
#> 4    Brunei                  eid_al_fitr, eid_al_adha, chinese_new_year
#> 5     China         chinese_new_year, qingming, dragon_boat, mid_autumn
#> 6    Taiwan         chinese_new_year, qingming, dragon_boat, mid_autumn
#> 7 Hong Kong chinese_new_year, qingming, dragon_boat, mid_autumn, easter
#> 8     Macau chinese_new_year, qingming, dragon_boat, mid_autumn, easter
```

For every candidate it chooses the window and the type of effect
(constant or different for every occurrence). It then keeps a holiday
only if it lowers the AICc by at least `detect` (10 by default) compared
with the same model without it. In that comparison a fixed seasonal
pattern (seasonal dummies, or Fourier terms for weekly and finer data)
is included in both models, so that a holiday cannot stand in for
ordinary seasonality, and the threshold is high enough to guard against
effects found by chance in the search over windows. For the same reason
a holiday that always falls in the same month or quarter of the series,
such as Qingming in April, is never given an effect for every
occurrence. The output lists the holidays that were found, with their
windows, effects and AICc gains, and those that were not:

``` r

fit <- lunarcast(sapi, country = "Indonesia")
fit
#> lunarcast: automatic calendar variation model
#> Monthly data, 263 observations from 2004-01 to 2025-11
#> Candidates: the moving holidays of Indonesia
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   idul_fitri        constant  window [-28, 0] days; effect x1.17 (+17%); AICc gain 21.8
#>   idul_adha         two-level window [-3, +7] days; effects x0.66 to x3.74, next x2.56; AICc gain 390.2
#>   not found: chinese_new_year (AICc gain -1.6), easter (AICc gain  1.5)
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -281.4
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE    SE
#>        stochastic trend + seasonal ARIMA(2,0,0) 4.52 1.003
#>  stochastic trend + Fourier terms (2 harmonics) 4.75 0.717
#>               stochastic trend + no seasonality 4.83 0.686
#>             stochastic trend + seasonal dummies 5.06 0.785
#> 
#> Effect of every occurrence of idul_adha; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event  alpha     se ratio
#>  2004-02-01 -0.242 0.1925 0.785
#>  2005-01-21  0.132 0.1112 1.141
#>  2006-01-10 -0.193 0.1042 0.825
#>  2006-12-31 -0.419 0.2082 0.658
#>  2007-12-20  0.217 0.0991 1.242
#>  2008-12-08  0.265 0.0991 1.303
#>  2009-11-27  0.535 0.1413 1.707
#>  2010-11-17  0.519 0.1000 1.680
#>  2011-11-06  0.600 0.1002 1.822
#>  2012-10-26  0.857 0.1205 2.357
#>  2013-10-15  0.968 0.0996 2.632
#>  2014-10-05  0.885 0.0998 2.422
#>  2015-09-24  1.084 0.1122 2.957
#>  2016-09-12  1.137 0.0992 3.116
#>  2017-09-01  1.319 0.1179 3.741
#>  2018-08-22  1.120 0.0991 3.064
#>  2019-08-11  1.149 0.1000 3.155
#>  2020-07-31  1.026 0.1280 2.791
#>  2021-07-20  0.998 0.0991 2.712
#>  2022-07-10  0.952 0.0994 2.592
#>  2023-06-29  1.150 0.1218 3.158
#>  2024-06-17  0.887 0.0992 2.427
#>  2025-06-06  0.849 0.1008 2.337
```

For the searches for “sapi”, lunarcast finds both Eids and neither the
Chinese New Year nor Easter.

## A daily series

The same call works for daily data. Here a simulated series of five
years of daily sales has a weekly and a yearly pattern, and sales rise
by 65% from a week before Eid al-Fitr to two days after it:

``` r

set.seed(1)
day <- seq(as.Date("2020-01-01"), as.Date("2024-12-31"), by = "day")
eid <- holiday_window(holiday_dates("idul_fitri"), c(-7, 2),
                      data.frame(date = day, value = 1))[, 1]
sales <- 100 * exp(0.15 * sin(2 * pi * as.numeric(format(day, "%u")) / 7) +
                   0.2 * sin(2 * pi * as.numeric(format(day, "%j")) / 365.25) +
                   0.5 * eid + arima.sim(list(ar = 0.6), length(day), sd = 0.05))
daily <- data.frame(date = day, sales = as.numeric(sales))
```

``` r

fit_d <- lunarcast(daily, country = "Indonesia")
fit_d
#> lunarcast: automatic calendar variation model
#> Daily data, 1827 observations from 2020-01-01 to 2024-12-31; seasonal periods 7, 365.25
#> Candidates: the moving holidays of Indonesia
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   idul_fitri        constant  window [-7, +3] days; effect x1.47 (+47%); AICc gain 376.1
#>   not found: idul_adha (AICc gain 2.8), chinese_new_year (AICc gain 0.5), easter (AICc gain 4.6)
#> 
#> Trend and seasonality: no trend + Fourier terms (period 7: 3 harmonics; period 365.25: 1 harmonic) (chosen by AICc)
#> Errors: ARIMA(1,0,1) (regression with ARIMA errors), AICc = -5173.4
```

lunarcast finds Eid al-Fitr and none of the other holidays. The default
grid of windows was chosen for monthly data, though: its windows end 0,
3, 7 or 14 days after the holiday. The best of them is one day too long
here, so the estimated effect of 47% is too small. With a finer grid
both the window and the size of the effect are recovered, and the
forecasts carry the effect to the Eid of 2025:

``` r

fit_d <- lunarcast(daily, country = "Indonesia",
                   grid = list(pre = c(0, 3, 5, 7, 10, 14), post = 0:7))
fit_d$window
#> $idul_fitri
#> [1] -7  2
holiday_effects(fit_d)
#>      holiday     type event     alpha        se    ratio
#> 1 idul_fitri constant  <NA> 0.4983402 0.0139041 1.645987
autoplot(forecast(fit_d, h = 120), include = 240) + labs(y = "Sales")
```

![](frequencies_files/figure-html/daily-grid-1.png)

## When there is no calendar variation

A monthly series with a seasonal pattern but no holiday effect:

``` r

set.seed(2)
y0 <- ts(100 + 8 * sin(2 * pi * (1:180) / 12) + arima.sim(list(ar = 0.5), 180, sd = 3),
         start = c(2010, 1), frequency = 12)
fit0 <- lunarcast(y0, country = "Indonesia", select = "aicc")
fit0
#> lunarcast: automatic calendar variation model
#> Monthly data, 180 observations from 2010-01 to 2024-12
#> Candidates: the moving holidays of Indonesia
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   none. No candidate holiday improves the model, so it has no holiday
#>   regressors (trend, seasonality and ARIMA errors only). For a series
#>   without calendar variation, compare standard models with benchmark_models().
#>   not found: idul_fitri (AICc gain -2.4), idul_adha (AICc gain  0.9), chinese_new_year (AICc gain -0.2), easter (AICc gain  3.7)
#> 
#> Trend and seasonality: no trend + seasonal ARIMA(0,1,1) (chosen by AICc)
#> Errors: ARIMA(2,0,2)(0,1,1)[12] (regression with ARIMA errors), AICc = -625.4
```

No holiday is kept, so the model has no holiday regressors: it is a
regression with ARIMA errors with the trend and seasonality chosen as
usual, and
[`forecast()`](https://generics.r-lib.org/reference/forecast.html) works
as before. For such a series a standard model may be just as good.
[`benchmark_models()`](https://novrisuhermi.github.io/lunarcast/reference/benchmark_models.md)
holds out the last year and compares the seasonal naive method,
automatic ARIMA, exponential smoothing, STL with exponential smoothing
and the Theta method:

``` r

benchmark_models(y0)
#>    model     RMSE      MAE     MAPE
#> 1    ets 2.947667 2.539442 2.564500
#> 2  theta 3.142421 2.804061 2.857538
#> 3    stl 3.216878 2.876291 2.916980
#> 4  arima 3.264567 2.793263 2.816849
#> 5 snaive 4.397211 3.639124 3.702925
```
