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

``` r

install.packages("lunarcast")

# development version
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

![](lunarcast_files/figure-html/data-1.png)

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

The automatic model needs only the series; lunarcast also finds the
holidays:

``` r

fit <- lunarcast(sapi)                          # tries one holiday of every calendar
fit <- lunarcast(sapi, country = "Indonesia")   # the moving holidays of Indonesia
```

Giving the country is better when you know it: lunarcast then tries the
moving holidays of that country, given by
`country_holidays("Indonesia")`, with their official dates where the
package has them (the Indonesian dates of Eid, for example, differ from
the Umm al-Qura dates in some years). It keeps a holiday only if it
lowers the AICc by at least 10 compared with the same model without it;
the printed summary lists the holidays that were found and those that
were not. With the trend and seasonality fixed this step takes seconds:

``` r

country_holidays("Indonesia")
#> [1] "idul_fitri"       "idul_adha"        "chinese_new_year" "easter"
found <- lunarcast(sapi, country = "Indonesia", trend = "stochastic", season = "none")
found
#> lunarcast: automatic calendar variation model
#> Monthly data, 263 observations from 2004-01 to 2025-11
#> Candidates: the moving holidays of Indonesia
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   idul_fitri        constant  window [-28, 0] days; effect x1.17 (+17%); AICc gain 21.8
#>   idul_adha         two-level window [-3, +7] days; effects x0.66 to x3.74, next x2.56; AICc gain 390.2
#>   not found: chinese_new_year (AICc gain -1.6), easter (AICc gain  1.5)
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by the user)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -281.4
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

For `sapi` both Eids are found, and the Chinese New Year and Easter are
not.

It chooses the window and the type of effect of every holiday, the trend
and the seasonal structure. For `sapi` it selects a window from 3 days
before to 7 days after Eid al-Adha with a different effect at every
occurrence, a constant effect of Eid al-Fitr over the last four weeks of
Ramadan, and a stochastic trend without a seasonal component. To keep
this vignette fast, these choices are fixed here, which gives the same
model in a few seconds:

``` r

hol <- list(adha  = holiday_dates("idul_adha"),
            fitri = holiday_dates("idul_fitri"))
fit <- lunarcast(sapi, hol,
                 window = list(adha = c(-3, 7), fitri = c(-28, 3)),
                 effect = list(adha = "two-level", fitri = "constant"),
                 trend = "stochastic", season = "none")
fit
#> lunarcast: automatic calendar variation model
#> Monthly data, 263 observations from 2004-01 to 2025-11
#> 
#> Calendar effects:
#>   adha              two-level window [-3, +7] days; effects x0.66 to x3.73, next x2.57
#>   fitri             constant  window [-28, +3] days; effect x1.17 (+17%)
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by the user)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -281.2
#> 
#> Effect of every occurrence of adha; the next effect is forecast by the precision-weighted mean of the last 3 effects:
#>       event  alpha     se ratio
#>  2004-02-01 -0.228 0.1923 0.796
#>  2005-01-21  0.139 0.1118 1.149
#>  2006-01-10 -0.188 0.1045 0.829
#>  2006-12-31 -0.422 0.2084 0.656
#>  2007-12-20  0.220 0.0995 1.246
#>  2008-12-08  0.269 0.0995 1.309
#>  2009-11-27  0.536 0.1411 1.709
#>  2010-11-17  0.524 0.1005 1.689
#>  2011-11-06  0.606 0.1005 1.832
#>  2012-10-26  0.861 0.1206 2.366
#>  2013-10-15  0.973 0.0999 2.645
#>  2014-10-05  0.886 0.1002 2.424
#>  2015-09-24  1.089 0.1124 2.970
#>  2016-09-12  1.141 0.0995 3.129
#>  2017-09-01  1.317 0.1177 3.733
#>  2018-08-22  1.123 0.0994 3.073
#>  2019-08-11  1.152 0.1003 3.164
#>  2020-07-31  1.025 0.1278 2.787
#>  2021-07-20  1.000 0.0994 2.718
#>  2022-07-10  0.957 0.0998 2.604
#>  2023-06-29  1.149 0.1215 3.155
#>  2024-06-17  0.891 0.0995 2.438
#>  2025-06-06  0.855 0.1012 2.350
```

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

``` r

eff <- holiday_effects(fit)
head(eff, 4)
#>   holiday      type      event      alpha        se     ratio
#> 1    adha two-level 2004-02-01 -0.2281102 0.1923418 0.7960366
#> 2    adha two-level 2005-01-21  0.1387159 0.1117846 1.1487977
#> 3    adha two-level 2006-01-10 -0.1880671 0.1044641 0.8285591
#> 4    adha two-level 2006-12-31 -0.4217229 0.2083846 0.6559158
autoplot(fit)
```

![](lunarcast_files/figure-html/effects-1.png)

Each point is the effect of one Eid al-Adha with its 95% confidence
interval; the open circle is the forecast for the next occurrence. The
effect grew until the late 2010s and has declined since, which a single
constant effect cannot represent.

## Step 5: forecast

``` r

fc <- forecast(fit, h = 13)
autoplot(fc, include = 60)
```

![](lunarcast_files/figure-html/forecast-1.png)

``` r

fc$future_effects
#> $adha
#>        event    alpha         se method    ratio
#> 1 2026-05-27 0.943301 0.06229079  wmean 2.568446
round(cbind(forecast = fc$mean, lower = fc$lower[, "95%"],
            upper = fc$upper[, "95%"]), 1)
#>          forecast lower upper
#> Dec 2025     20.8  16.1  26.9
#> Jan 2026     21.5  15.9  29.0
#> Feb 2026     22.5  16.2  31.3
#> Mar 2026     24.2  17.3  33.8
#> Apr 2026     21.3  15.1  30.0
#> May 2026     45.3  31.5  65.0
#> Jun 2026     30.0  21.1  42.9
#> Jul 2026     21.0  14.7  29.9
#> Aug 2026     21.0  14.6  30.2
#> Sep 2026     21.0  14.6  30.4
#> Oct 2026     21.1  14.5  30.7
#> Nov 2026     21.1  14.4  31.0
#> Dec 2026     21.1  14.3  31.2
```

The forecast is the median on the original scale (`biasadj = TRUE` gives
the mean) with 80% and 95% intervals that include the uncertainty about
the next holiday effect. `fc$future_effects` shows the effect used for
each new occurrence and the rule that produced it.

### Scenarios

To ask “what if the next Eid al-Adha doubles the level?”, fix its
effect:

``` r

sc <- forecast(fit, h = 13, level2 = list(adha = log(2)))
round(cbind(model = fc$mean, scenario = sc$mean)[5:7, ], 1)
#>      model scenario
#> [1,]  21.3     21.3
#> [2,]  45.3     36.5
#> [3,]  30.0     26.8
```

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

calvar_classic(sapi, adha, trend = "stochastic", season = "stochastic",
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
#> 1  ar1     arima    <NA>  <NA>  0.36926977 0.09320713   3.9618189
#> 2  ar2     arima    <NA>  <NA>  0.05311742 0.07826525   0.6786846
#> 3  ar3     arima    <NA>  <NA> -0.28484288 0.07234104  -3.9375003
#> 4  ar4     arima    <NA>  <NA>  0.15139589 0.07826335   1.9344418
#> 5  ar5     arima    <NA>  <NA> -0.17917941 0.07406541  -2.4192050
#> 6  ma1     arima    <NA>  <NA> -0.75513411 0.06800839 -11.1035435
glance(fit)[, c("nobs", "AICc", "errors", "structure")]
#>   nobs      AICc       errors                         structure
#> 1  263 -281.2127 ARIMA(5,1,1) stochastic trend + no seasonality
aug <- augment(fit)
head(aug)
#>         date .observed  .fitted      .resid       .innov
#> 1 2004-01-01        20 19.93903  0.06096616  0.003052964
#> 2 2004-02-01        16 17.73432 -1.73431543 -0.102912765
#> 3 2004-03-01        23 19.81772  3.18228222  0.148917841
#> 4 2004-04-01        12 20.40875 -8.40875063 -0.531057111
#> 5 2004-05-01        16 15.04851  0.95149232  0.061309893
#> 6 2004-06-01        15 14.63941  0.36059233  0.024333153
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

![](lunarcast_files/figure-html/augment-plot-1.png)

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
#> # ℹ 253 more rows
fit_tbl <- lunarcast(sapi_tbl, hol,
                     window = list(adha = c(-3, 7), fitri = c(-28, 3)),
                     effect = list(adha = "two-level", fitri = "constant"),
                     trend = "stochastic", season = "none")
all.equal(holiday_effects(fit_tbl), holiday_effects(fit))
#> [1] TRUE
```

## Evaluating forecasts

[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
refits models at the end of every year and forecasts the next year;
[`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md)
reports the RMSE overall, in holiday months, in years in which the
holiday moved to another month, and the mean and median of the yearly
RMSEs.

``` r

models <- list(
  classic = function(y, h)
    forecast(calvar_classic(y, adha, "stochastic", "stochastic"), h = h)$mean,
  lunarcast  = function(y, h) forecast(lunarcast(y, hol), h = h)$mean
)
r <- rolling_origin(sapi, adha, models, first = 2012)
rolling_summary(r)
```

[`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md)
gives RMSE, MAE, MAPE and sMAPE for a single test period.
