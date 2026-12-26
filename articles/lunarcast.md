# Get started with lunarcast

lunarcast forecasts time series that react to **moving holidays**:
holidays such as Eid al-Fitr, Eid al-Adha, the Chinese New Year or
Easter, whose Gregorian date changes every year. This vignette walks
through a complete analysis of a monthly series; quarterly, weekly,
daily and sub-daily data work the same way (see the article
[Frequencies, automatic detection and
fallbacks](https://novrisuhermi.github.io/lunarcast/articles/frequencies.html)).
The method is explained in
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md),
and the article [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html)
on the package website compares it with the classical calendar variation
model.

## Installation

``` r

install.packages("lunarcast")

# or the development version
# install.packages("pak")
pak::pak("novrisuhermi/lunarcast")
```

## The data

The package contains `sapi`, the monthly Google Trends index for “sapi”
(cattle) in Indonesia. Interest peaks before Eid al-Adha, when cattle
are bought for the sacrifice.

``` r

library(lunarcast)
library(ggplot2)
autoplot(sapi) +
  labs(x = NULL, y = "Google Trends index", title = "Search interest in \"sapi\"")
```

![Line plot of the monthly search index for sapi from 2004 to 2025. One
peak every year, small until 2008 and highest between 2014 and
2020.](lunarcast-data-1.png)

Two features make this series hard: the peaks move to an earlier month
every few years, and their size changes, from almost nothing in 2004 to
more than three times the usual level in the late 2010s.

## Step 1: holiday dates

``` r

adha <- holiday_dates("idul_adha")
holiday_dates("idul_adha", years = 2024:2028, details = TRUE)
#>         date calendar_year    status source close_call
#> 1 2024-06-17          1445  official    KMA      FALSE
#> 2 2025-06-06          1446  official    KMA      FALSE
#> 3 2026-05-27          1447  official    KMA      FALSE
#> 4 2027-05-17          1448 scheduled    SKB      FALSE
#> 5 2028-05-05          1449 projected MABIMS      FALSE
```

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

``` r

easter_dates(2025:2026, offset = -2)   # Good Friday
#> [1] "2025-04-18" "2026-04-03"
my_holiday <- as.Date(c("2024-03-11", "2025-03-29", "2026-03-19"))
```

## Step 2: from dates to regressors

A holiday influences the days around it, not a calendar month.
[`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
computes the share of a window of days around each occurrence that falls
in each month.

``` r

w <- holiday_window(adha, window = c(-3, 7), y = sapi)
window(w, start = c(2020, 6), end = c(2020, 9))
#>            Jun       Jul       Aug       Sep
#> 2020 0.0000000 0.3636364 0.6363636 0.0000000
```

Eid al-Adha fell on 31 July 2020. The window from three days before to
seven days after puts 36% of the holiday in July and 64% in August,
where the searches indeed peaked. A monthly dummy would have put
everything in July. You do not need to build these regressors yourself;
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
does it and chooses the window.

## Step 3: fit the model

The automatic model needs the series and the country, whose moving
holidays become the candidates:

``` r

country_holidays("Indonesia")
#> [1] "idul_fitri"       "idul_adha"        "chinese_new_year" "easter"
fit <- lunarcast(sapi, country = "Indonesia")   # about a minute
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
#>        stochastic trend + seasonal ARIMA(2,0,0) 4.51 1.007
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

lunarcast chose everything in this model: which holidays matter, their
windows, whether their effects change over the years, the trend, the
seasonality and the ARIMA errors. Both Eids are found, and the Chinese
New Year and Easter are not. Eid al-Adha acts from 3 days before to 7
days after the holiday, with a different effect at every occurrence. Eid
al-Fitr has a constant effect over the four weeks before it, most of
Ramadan. The trend is stochastic, and no seasonal component is needed.

How to read the output:

- `Calendar effects` lists the holidays that were kept, with their type
  of effect (`constant`, or `two-level` if it differs between
  occurrences), their window in days around the holiday and the size of
  the effect. `x1.17` means that a month that contains the whole window
  reaches 1.17 times its usual level.
- The `AICc gain` is the amount by which the AICc rises when the holiday
  is left out of the model. A holiday is kept if its gain is at least
  10; the others are listed under `not found`.
- `Trend and seasonality` is the chosen structure. The table of
  cross-validated RMSEs shows the candidates with their standard errors:
  the default rule takes the simplest structure within one standard
  error of the best.
- The last table has the effect of every occurrence on the log scale
  (`alpha`), its standard error and the effect as a ratio to the usual
  level, `exp(alpha)`.

`lunarcast(sapi)` without a country tries one holiday of every calendar.
Giving the country is better when you know it: there are fewer
candidates, and the package uses the official dates where it has them
(the Indonesian dates of Eid, for example, differ from the Umm al-Qura
dates in some years).

Every choice can also be fixed. This gives the same model in a few
seconds:

``` r

hol <- list(idul_adha  = holiday_dates("idul_adha"),
            idul_fitri = holiday_dates("idul_fitri"))
fit_fixed <- lunarcast(sapi, hol,
                       window = list(idul_adha = c(-3, 7), idul_fitri = c(-28, 0)),
                       effect = list(idul_adha = "two-level", idul_fitri = "constant"),
                       trend = "stochastic", season = "none")
c(automatic = AIC(fit), fixed = AIC(fit_fixed))
#> automatic     fixed
#> -289.9897 -289.9897
```

## Step 4: inspect the holiday effects

``` r

eff <- holiday_effects(fit)
head(eff, 4)
#>      holiday      type      event      alpha         se     ratio
#> 1 idul_fitri  constant       <NA>  0.1527542 0.02848061 1.1650386
#> 2  idul_adha two-level 2004-02-01 -0.2416124 0.19248467 0.7853605
#> 3  idul_adha two-level 2005-01-21  0.1323098 0.11117255 1.1414619
#> 4  idul_adha two-level 2006-01-10 -0.1927606 0.10418786 0.8246793
autoplot(fit)
```

![Estimated effect of every Eid al-Adha from 2004 to 2025 with 95
percent intervals. The effect rises from about 1 to 3.7 times the usual
level in 2017 and falls to about 2.5; an open circle marks the forecast
for 2026.](lunarcast-effects-1.png)

Each point is the effect of one Eid al-Adha with its 95% confidence
interval; the open circle is the forecast for the next occurrence. The
effect grew until the late 2010s and has declined since, which a single
constant effect cannot represent.

## Step 5: forecast

``` r

fc <- forecast(fit, h = 13)
autoplot(fc, include = 60)
```

![The series since 2021 with forecasts to December 2026 and their 80 and
95 percent intervals. The forecast peak is in May 2026, the month of Eid
al-Adha.](lunarcast-forecast-1.png)

``` r

fc$future_effects
#> $idul_adha
#>        event     alpha         se method    ratio
#> 1 2026-05-27 0.9391679 0.06220283  wmean 2.557852
round(cbind(forecast = fc$mean, lower = fc$lower[, "95%"],
            upper = fc$upper[, "95%"]), 1)
#>          forecast lower upper
#> Dec 2025     20.8  16.1  26.9
#> Jan 2026     21.5  15.9  29.2
#> Feb 2026     22.6  16.2  31.5
#> Mar 2026     24.0  17.2  33.6
#> Apr 2026     21.3  15.1  30.1
#> May 2026     45.2  31.5  64.9
#> Jun 2026     30.0  21.0  42.9
#> Jul 2026     21.0  14.7  29.9
#> Aug 2026     21.0  14.6  30.2
#> Sep 2026     21.1  14.6  30.5
#> Oct 2026     21.1  14.5  30.8
#> Nov 2026     21.1  14.4  31.0
#> Dec 2026     21.2  14.3  31.3
```

The forecast is the median on the original scale (`biasadj = TRUE` gives
the mean) with 80% and 95% intervals that include the uncertainty about
the next holiday effect. `fc$future_effects` shows the effect used for
each new occurrence and the rule that produced it.

### Scenarios

To ask “what if the next Eid al-Adha doubles the level?”, fix its
effect:

``` r

sc <- forecast(fit, h = 13, level2 = list(idul_adha = log(2)))
window(round(cbind(model = fc$mean, scenario = sc$mean), 1), c(2026, 4), c(2026, 6))
#>          model scenario
#> Apr 2026  21.3     21.3
#> May 2026  45.2     36.6
#> Jun 2026  30.0     26.8
```

## Taking control of the automatic choices

These arguments of
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
replace automatic choices, which also makes fitting much faster.
Settings for single holidays are given in a list named by holiday.

| Argument | What it controls | Example |
|:---|:---|:---|
| `holidays` | the holidays, by name or with your own dates | `holidays = c("idul_adha", "easter")`, `holidays = list(mine = my_holiday)` |
| `detect` | AICc gain needed to keep a holiday | `detect = Inf` keeps every holiday |
| `window` | days around each holiday | `window = list(idul_adha = c(-3, 7))` |
| `window` | several windows for one holiday, one effect each | `window = list(idul_adha = list(before = c(-14, -1), holiday = c(0, 3)))` |
| `effect` | constant or two-level effect | `effect = list(idul_adha = "two-level")` |
| `trend`, `season` | trend and seasonal structure | `trend = "stochastic", season = "none"`; `trend = "cv"` compares both trend types |
| `select` | how the structure is chosen | `select = "aicc"` |
| `cv_rule`, `cv_years` | cross-validation rule and origins | `cv_rule = "min", cv_years = 3` |
| `level2` | rule for future effects | `level2 = list(idul_adha = "rw")`, `level2 = "local"` |
| `outliers` | detect outliers, level shifts and temporary changes | `outliers = TRUE` |
| `lambda` | transformation (`0` = log) | `lambda = NULL` for additive effects |

## The classical model

The classical calendar variation model, with a dummy for the holiday
month and the same effect every year, is available in six trend and
seasonal structures, for example with a stochastic trend and seasonal
ARIMA errors:

``` r

classic <- calvar_classic(sapi, adha, trend = "stochastic", season = "sarima")
classic
#> Classical calendar variation model: stochastic trend + seasonal ARIMA
#> Holiday design: holiday-month dummy
#> Errors: ARIMA(1,1,1)(1,0,2)[12] (regression with ARIMA errors), AICc = 1708.9
#> Holiday effects (same every year, original scale):
#>     term estimate   se
#>  holiday    18.92 2.01
```

Besides the holiday-month dummy, the classical model has two other
calendar designs: `design = "leadlag"` adds dummies for the months
before and after the holiday, and `design = "window"` uses proportional
windows (Bell and Hillmer, 1983), here the 14 days before the holiday
and the holiday with the three following days (by default the number of
days before the holiday is chosen by AICc):

``` r

calvar_classic(sapi, adha, trend = "stochastic", season = "sarima",
               design = "window",
               window = list(before = c(-14, -1), holiday = c(0, 3)))
#> Classical calendar variation model: stochastic trend + seasonal ARIMA
#> Holiday design: proportional windows: before [-14, -1] days, holiday [0, +3] days
#> Errors: ARIMA(2,1,2)(2,0,0)[12] (regression with ARIMA errors), AICc = 1654
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>   before    5.895 2.185
#>  holiday   22.082 1.651
```

[`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
fits all six structures at once, for one or several designs, and
[`forecast()`](https://generics.r-lib.org/reference/forecast.html) works
for both kinds of models. The approaches are compared in the article
[From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html),
and the case studies on the package website apply lunarcast to
Indonesian, Chinese and Indian data.

## ggplot2, tidy data and tsibbles

The plots above are ggplot2 objects, so they can be changed with the
usual ggplot2 functions.
[`tidy()`](https://generics.r-lib.org/reference/tidy.html),
[`glance()`](https://generics.r-lib.org/reference/glance.html) and
[`augment()`](https://generics.r-lib.org/reference/augment.html) turn a
fitted model into data frames, as the broom package does for other
models:

``` r

head(tidy(fit))
#>   term component holiday event    estimate  std.error   statistic
#> 1  ar1     arima    <NA>  <NA>  0.37950432 0.09265651   4.0958194
#> 2  ar2     arima    <NA>  <NA>  0.04317179 0.07797902   0.5536333
#> 3  ar3     arima    <NA>  <NA> -0.28279560 0.07286997  -3.8808250
#> 4  ar4     arima    <NA>  <NA>  0.15240395 0.07835989   1.9449230
#> 5  ar5     arima    <NA>  <NA> -0.18287122 0.07341269  -2.4910029
#> 6  ma1     arima    <NA>  <NA> -0.75517108 0.06757754 -11.1748823
glance(fit)[, c("nobs", "AICc", "errors", "structure")]
#>   nobs      AICc       errors                         structure
#> 1  263 -281.3637 ARIMA(5,1,1) stochastic trend + no seasonality
aug <- augment(fit)
head(aug)
#>         date .observed  .fitted      .resid       .innov
#> 1 2004-01-01        20 19.93897  0.06102773  0.003056052
#> 2 2004-02-01        16 17.64971 -1.64970726 -0.098130475
#> 3 2004-03-01        23 19.91968  3.08032112  0.143786085
#> 4 2004-04-01        12 20.51444 -8.51444074 -0.536222415
#> 5 2004-05-01        16 14.92653  1.07347369  0.069448803
#> 6 2004-06-01        15 14.74030  0.25969768  0.017464804
```

[`augment()`](https://generics.r-lib.org/reference/augment.html) makes
it easy to build your own plots, for example the observed and fitted
values of the last five years:

``` r

ggplot(subset(aug, date >= as.Date("2021-01-01")), aes(date)) +
  geom_line(aes(y = .observed, colour = "observed")) +
  geom_line(aes(y = .fitted, colour = "fitted"), linetype = "dashed") +
  scale_colour_manual(values = c(observed = "grey20", fitted = "#2c5d8f")) +
  labs(x = NULL, y = "Google Trends index", colour = NULL)
```

![Observed and fitted values since 2021. The two lines are close, also
in the peaks around Eid al-Adha.](lunarcast-augment-plot-1.png)

[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md),
[`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)
and the other functions also accept a tsibble with one monthly
(`yearmonth`) or quarterly (`yearquarter`) series:

``` r

sapi_tbl <- tsibble::as_tsibble(sapi)
sapi_tbl
#> # A tsibble: 263 x 2 [1M]
#>       index value
#>       <mth> <dbl>
#>  1 2004 Jan    20
#>  2 2004 Feb    16
#>  3 2004 Mar    23
#>  4 2004 Apr    12
#>  5 2004 May    16
#>  6 2004 Jun    15
#>  7 2004 Jul    14
#>  8 2004 Aug    16
#>  9 2004 Sep    12
#> 10 2004 Oct    17
#> # i 253 more rows
fit_tbl <- lunarcast(sapi_tbl, hol,
                     window = list(idul_adha = c(-3, 7), idul_fitri = c(-28, 0)),
                     effect = list(idul_adha = "two-level", idul_fitri = "constant"),
                     trend = "stochastic", season = "none")
all.equal(holiday_effects(fit_tbl), holiday_effects(fit_fixed))
#> [1] TRUE
```

## Evaluating forecasts

[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
refits models at the end of every year and forecasts the next year. Here
the classical model and the automatic model forecast each of the 14
years from 2012 to 2025 from the data before it:

``` r

models <- list(
  classical = function(y, h)
    forecast(calvar_classic(y, adha, "stochastic", "sarima"), h = h)$mean,
  lunarcast = function(y, h) forecast(lunarcast(y, hol), h = h)$mean
)
r <- rolling_origin(sapi, adha, models, first = 2012)   # about ten minutes
rolling_summary(r)
#>            all holiday other moving stable mean_year median_year
#> classical 7.92   20.24  5.57   8.80   7.39      6.98        5.71
#> lunarcast 5.49   11.70  4.52   6.92   4.50      5.16        5.35
```

[`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
reports the RMSE over all months, in the months that contain Eid
al-Adha, in the other months, in the years in which the holiday moved to
another month and in the other years, and the mean and median of the
yearly RMSEs. In the holiday months the error of lunarcast is little
more than half that of the classical model, and in the other months it
is smaller too. The article [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html)
does the same for 18 classical models.

[`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md)
gives the RMSE, MAE, MAPE and sMAPE for a single test period, for
example the last year:

``` r

last <- subset(r, year == 2025)
forecast_accuracy(last$actual[last$model == "lunarcast"],
                  classical = last$pred[last$model == "classical"],
                  lunarcast = last$pred[last$model == "lunarcast"])
#>       model     RMSE      MAE     MAPE    sMAPE
#> 1 classical 2.429472 1.718237 6.650842 7.152269
#> 2 lunarcast 2.531848 2.272798 9.951152 9.585571
```

In 2025 the two models are about equally accurate. Eid al-Adha fell in
June for the third year in a row, so that repeating the pattern of the
previous years was enough. A single test year says little; the
difference shows in the years in which the holiday moves.
