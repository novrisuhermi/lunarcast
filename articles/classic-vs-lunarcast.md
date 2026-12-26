# From the classical model to lunarcast

This article reproduces the classical analysis of the `sapi` series (six
trend and seasonal structures crossed with three calendar designs, 18
models fitted to 2004–2024 and tested on 2025), adds lunarcast to it,
and then shows why a single test year is not enough to compare them. It
runs the fully automatic model selection and takes several minutes,
which is why it is an article of the package website and not a vignette
of the package.

``` r

library(lunarcast)
adha  <- holiday_dates("idul_adha")
fitri <- holiday_dates("idul_fitri")
train <- window(sapi, end = c(2024, 12))
test  <- window(sapi, start = c(2025, 1))
```

## Six structures and three calendar designs

Each model is a regression with ARIMA errors on the original scale, so
the holiday effects are additive and the same in every year. The six
structures combine a trend and a seasonal component:

| Name | Trend | Seasonality |
|:---|:---|:---|
| `linear_dummies` | linear (\beta_0 + \beta_1 t) | 11 monthly dummies |
| `linear_fourier` | linear | Fourier terms (number of harmonics chosen by AICc) |
| `stochastic_dummies` | stochastic (differencing) | 11 monthly dummies |
| `stochastic_fourier` | stochastic | Fourier terms (number of harmonics chosen by AICc) |
| `linear_sarima` | linear | seasonal ARIMA |
| `stochastic_sarima` | stochastic | seasonal ARIMA |

The calendar part C_t has three designs:

| Design | `design` | Calendar part C_t |
|:---|:---|:---|
| holiday-month dummy | `"month"` | \alpha V_t, with V_t = 1 if month t contains Eid al-Adha |
| lead and lag dummies | `"leadlag"` | \alpha\_{-1} V\_{t+1} + \alpha_0 V_t + \alpha\_{+1} V\_{t-1} |
| proportional windows | `"window"` | \alpha\_{\text{before}}\\\mathrm{PRE}\_t(w) + \alpha\_{\text{holiday}}\\\mathrm{HOL}\_t |

With proportional windows, \mathrm{PRE}\_t(w) is the share of the w days
before Eid al-Adha that falls in month t and \mathrm{HOL}\_t the share
of the holiday and the three tasyrik days (Bell and Hillmer, 1983). The
window length w is chosen from 7, 14, 21 and 28 days: every structure
ranks the four by AICc, and the length chosen most often is used for all
six.

``` r

classic <- calvar_classic_all(train, adha, design = c("month", "leadlag", "window"))
classic
#> 18 classical calendar variation models
#>  model                      trend      season         ARIMA              AICc   before     
#>  linear_dummies_month       linear     dummies        (3,0,2)            1783.9            
#>  linear_fourier_month       linear     Fourier        (3,0,2)            1760.3            
#>  stochastic_dummies_month   stochastic dummies        (2,1,2)            1774.4            
#>  stochastic_fourier_month   stochastic Fourier        (2,1,2)            1754.3            
#>  linear_sarima_month        linear     seasonal ARIMA (1,0,2)(2,0,0)[12] 1655.8            
#>  stochastic_sarima_month    stochastic seasonal ARIMA (1,1,1)(1,0,2)[12] 1647.5            
#>  linear_dummies_leadlag     linear     dummies        (5,0,2)            1755.0 2.80 (1.65)
#>  linear_fourier_leadlag     linear     Fourier        (4,0,2)            1741.7 2.80 (1.63)
#>  stochastic_dummies_leadlag stochastic dummies        (5,1,2)            1734.8 2.39 (1.67)
#>  stochastic_fourier_leadlag stochastic Fourier        (5,1,2)            1727.1 1.86 (1.72)
#>  linear_sarima_leadlag      linear     seasonal ARIMA (1,0,2)(2,0,0)[12] 1649.4 5.39 (1.88)
#>  stochastic_sarima_leadlag  stochastic seasonal ARIMA (2,1,2)(0,0,2)[12] 1640.9 7.10 (1.95)
#>  linear_dummies_window      linear     dummies        (5,0,4)            1738.4 7.81 (2.38)
#>  linear_fourier_window      linear     Fourier        (4,0,3)            1705.2 5.53 (2.41)
#>  stochastic_dummies_window  stochastic dummies        (3,1,3)            1701.6 5.62 (2.41)
#>  stochastic_fourier_window  stochastic Fourier        (3,1,3)            1686.7 5.56 (2.41)
#>  linear_sarima_window       linear     seasonal ARIMA (1,0,1)(2,0,0)[12] 1598.6 7.32 (2.33)
#>  stochastic_sarima_window   stochastic seasonal ARIMA (2,1,2)(2,0,0)[12] 1593.2 6.46 (2.31)
#>  holiday      after      
#>  29.83 (1.81)            
#>  29.25 (1.87)            
#>  29.69 (1.81)            
#>  29.16 (1.85)            
#>  17.53 (1.95)            
#>  18.90 (2.06)            
#>  29.39 (1.75) 6.44 (1.83)
#>  30.31 (1.65) 7.60 (1.69)
#>  28.15 (1.68) 3.98 (1.78)
#>  27.79 (1.77) 4.19 (1.87)
#>  20.52 (2.01) 4.67 (1.85)
#>  21.51 (1.97) 3.91 (1.80)
#>  26.07 (2.21)            
#>  25.63 (2.28)            
#>  25.58 (2.27)            
#>  25.56 (2.28)            
#>  21.10 (1.64)            
#>  21.83 (1.68)            
#> Windows: before [-14, -1] days, holiday [0, +3] days 
#> Holiday effects: estimate (s.e.); with proportional windows they are effects of a full window.
#> Note: AICc is comparable only between models with the same order of differencing.
```

The AICc of the window lengths:

``` r

aicc_w <- reshape(classic$window_aicc[, c("model", "w", "AICc")],
                  idvar = "model", timevar = "w", direction = "wide")
names(aicc_w) <- c("model", paste("w =", c(7, 14, 21, 28)))
aicc_w
#>                 model    w = 7   w = 14   w = 21   w = 28
#> 1      linear_dummies 1711.955 1738.359 1713.539 1740.679
#> 5      linear_fourier 1696.547 1705.164 1698.078 1707.842
#> 9  stochastic_dummies 1701.799 1701.624 1703.392 1704.419
#> 13 stochastic_fourier 1688.520 1686.691 1688.381 1689.373
#> 17      linear_sarima 1602.238 1598.647 1598.365 1599.603
#> 21  stochastic_sarima 1598.094 1593.170 1594.908 1596.227
```

The length chosen most often is 14 days, by 3 of the 6 structures; the
AICc values of the others differ little. In 6 of the 6 structures the
proportional windows give the smallest AICc of the three designs (only
models with the same order of differencing can be compared). The effect
of the days before the holiday is small compared with that of the
holiday window, which is spread correctly over two months when Eid
al-Adha falls at the end of a month. The lead and lag dummies show the
same thing more crudely: the months before and after the holiday month
have small positive effects. With seasonal ARIMA errors part of the
holiday effect is carried by the seasonal autoregression, so the
estimated effects tend to be smaller than with seasonal dummies or
Fourier terms.

## lunarcast on the same data

``` r

lc <- lunarcast(train, list(adha = adha, fitri = fitri))
lc
#> lunarcast: automatic calendar variation model
#> Monthly data, 252 observations from 2004-01 to 2024-12
#> 
#> Calendar effects found automatically (kept when they lower the AICc by 10 or more):
#>   adha              two-level window [-3, +7] days; effects x0.66 to x3.74, next x2.55; AICc gain 381.9
#>   fitri             constant  window [-28, +3] days; effect x1.18 (+18%); AICc gain 26.2
#> 
#> Trend and seasonality: stochastic trend + no seasonality (chosen by cross-validation, one-standard-error rule)
#> Errors: ARIMA(5,1,1) (regression with ARIMA errors), AICc = -264.4
#> 
#> Cross-validated RMSE of the candidate structures:
#>                                       structure RMSE   SE
#>               stochastic trend + no seasonality 6.50 1.05
#>             stochastic trend + seasonal dummies 6.59 1.17
#>  stochastic trend + Fourier terms (2 harmonics) 6.67 1.27
#>        stochastic trend + seasonal ARIMA(2,0,0) 7.58 1.98
#> 
#> Effect of every occurrence of adha; the next effect is forecast by the simple exponential smoothing of the effects:
#>       event  alpha     se ratio
#>  2004-02-01 -0.222 0.1937 0.801
#>  2005-01-21  0.148 0.1123 1.160
#>  2006-01-10 -0.191 0.1049 0.826
#>  2006-12-31 -0.418 0.2091 0.658
#>  2007-12-20  0.221 0.0999 1.247
#>  2008-12-08  0.269 0.0999 1.309
#>  2009-11-27  0.536 0.1417 1.709
#>  2010-11-17  0.524 0.1009 1.690
#>  2011-11-06  0.603 0.1009 1.828
#>  2012-10-26  0.862 0.1212 2.368
#>  2013-10-15  0.973 0.1003 2.647
#>  2014-10-05  0.885 0.1006 2.424
#>  2015-09-24  1.087 0.1130 2.966
#>  2016-09-12  1.140 0.0999 3.126
#>  2017-09-01  1.318 0.1182 3.737
#>  2018-08-22  1.123 0.0998 3.075
#>  2019-08-11  1.152 0.1007 3.164
#>  2020-07-31  1.027 0.1284 2.792
#>  2021-07-20  0.999 0.0998 2.716
#>  2022-07-10  0.956 0.1003 2.601
#>  2023-06-29  1.149 0.1221 3.155
#>  2024-06-17  0.890 0.1003 2.434
```

## One test year: 2025

``` r

fc_classic <- forecast(classic, h = length(test))
fc_lc      <- forecast(lc, h = length(test))
acc <- do.call(forecast_accuracy,
               c(list(actual = test), fc_classic, list(lunarcast = fc_lc)))
acc[, -1] <- round(acc[, -1], 2)
acc[order(acc$RMSE), ]
#>                         model RMSE  MAE  MAPE sMAPE
#> 6     stochastic_sarima_month 2.43 1.72  6.65  7.15
#> 19                  lunarcast 2.53 2.27  9.95  9.59
#> 12  stochastic_sarima_leadlag 2.63 1.86  7.92  7.90
#> 18   stochastic_sarima_window 3.14 2.64 10.46 10.59
#> 5         linear_sarima_month 3.55 2.68 12.70 11.49
#> 4    stochastic_fourier_month 3.76 3.27 14.34 14.45
#> 11      linear_sarima_leadlag 3.85 3.07 14.40 12.98
#> 16  stochastic_fourier_window 3.89 3.26 14.96 13.67
#> 15  stochastic_dummies_window 3.91 3.29 14.92 13.69
#> 10 stochastic_fourier_leadlag 4.07 3.17 14.65 13.30
#> 17       linear_sarima_window 4.39 3.69 16.64 14.94
#> 9  stochastic_dummies_leadlag 4.40 3.48 15.92 14.21
#> 3    stochastic_dummies_month 4.67 3.57 17.25 15.19
#> 14      linear_fourier_window 5.00 3.98 19.08 16.50
#> 2        linear_fourier_month 5.69 4.70 22.24 19.44
#> 13      linear_dummies_window 5.79 4.77 22.74 19.53
#> 1        linear_dummies_month 6.13 4.54 22.07 18.25
#> 7      linear_dummies_leadlag 7.05 5.29 25.92 21.34
#> 8      linear_fourier_leadlag 7.15 5.60 26.83 22.38
```

``` r

library(ggplot2)
ts_dates <- function(x) as.Date(sprintf("%d-%02d-01", as.integer(floor(time(x) + 1e-6)), cycle(x)))
lab <- c("observed", "classical, holiday-month dummy",
         "classical, proportional windows", "lunarcast")
d25 <- data.frame(
  date   = rep(ts_dates(test), 4),
  value  = c(test, fc_classic$stochastic_sarima_month$mean,
                 fc_classic$stochastic_sarima_window$mean, fc_lc$mean),
  series = factor(rep(lab, each = length(test)), lab))
ggplot(d25, aes(date, value, colour = series, linetype = series)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.6) +
  scale_colour_manual(values = c("grey15", "#d95f02", "#d95f02", "#2c5d8f")) +
  scale_linetype_manual(values = c("solid", "solid", "dashed", "solid")) +
  scale_x_date(date_breaks = "1 month", date_labels = "%b") +
  labs(x = "2025", y = "Google Trends index", colour = NULL, linetype = NULL,
       title = "Observed values and forecasts for 2025") +
  guides(colour = guide_legend(nrow = 2)) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
```

![](classic-vs-lunarcast_files/figure-html/test-plot-1.png)

A single test year is a fragile basis for comparison. In 2025 Eid
al-Adha fell in June for the third year in a row, the ideal situation
for a seasonal ARIMA model, which simply repeats last year’s June. The
difficult years are those in which the holiday moves to another month,
and they do not occur every year.

## Fourteen test years: rolling origin

[`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md)
refits every model at the end of each year from 2011 to 2024 and
forecasts the following year, so that 14 test years (2012 to 2025, 167
months) are used. With proportional windows, the length of the window
before the holiday is chosen again by AICc at every origin. Running it
for all models takes about two hours, so the forecasts for `sapi`,
computed with version 0.3.1, are stored in the package.

``` r

r <- read.csv(system.file("extdata", "rolling_sapi.csv", package = "lunarcast"))
r$model <- factor(r$model, levels = unique(r$model))
s <- rolling_summary(r)
s[order(s[, "all"]), ]
#>                                      all holiday other moving stable mean_year median_year
#> lunarcast_keep                      5.01    8.94  4.49   6.03   4.34      4.66        4.59
#> lunarcast_split                     5.31   11.70  4.28   6.36   4.63      4.96        4.92
#> lunarcast                           5.49   11.70  4.52   6.92   4.50      5.16        5.35
#> lunarcast_aicc                      5.65   11.51  4.77   6.53   5.09      5.13        4.73
#> lunarcast_none                      5.81   11.12  5.05   7.69   4.41      5.37        5.58
#> classic_stochastic_sarima_window    7.30   19.66  4.77   9.10   6.06      6.61        5.11
#> classic_linear_sarima_window        7.31   20.04  4.64   8.89   6.25      6.80        5.94
#> classic_stochastic_sarima_month     7.92   20.24  5.57   8.80   7.39      6.98        5.71
#> classic_linear_sarima_month         8.04   20.56  5.64   8.74   7.62      7.20        5.68
#> classic_linear_sarima_leadlag       8.05   20.33  5.73   8.86   7.56      7.22        5.59
#> classic_stochastic_sarima_leadlag   8.08   21.15  5.51   9.01   7.51      7.28        5.97
#> classic_stochastic_fourier_window   8.87   24.95  5.38   8.54   9.05      8.36        8.66
#> classic_stochastic_fourier_leadlag  9.04   24.62  5.82   9.22   8.94      8.53        9.31
#> classic_stochastic_dummies_window   9.32   25.60  5.90   9.33   9.31      8.90        9.20
#> classic_stochastic_dummies_leadlag  9.43   24.65  6.44   9.61   9.33      8.92        9.32
#> classic_stochastic_fourier_month    9.54   25.41  6.34  10.27   9.10      9.07        9.98
#> classic_linear_fourier_window       9.60   26.11  6.18   9.98   9.38      9.24        9.68
#> classic_stochastic_dummies_month    9.75   25.91  6.50  10.43   9.34      9.33       10.27
#> classic_linear_dummies_window       9.82   27.26  6.11  10.27   9.56      9.43        9.47
#> classic_linear_fourier_leadlag      9.89   24.53  7.19  10.24   9.68      9.53        9.35
#> classic_linear_dummies_leadlag      9.93   25.97  6.77  10.31   9.71      9.58        9.86
#> classic_linear_fourier_month       10.05   25.80  7.03  11.03   9.46      9.63        9.51
#> classic_linear_dummies_month       10.42   27.12  7.15  11.29   9.90      9.98       10.30
```

Three of the lunarcast rows differ in how the seasonal structure is
chosen: by AICc (`lunarcast_aicc`), fixed without seasonality
(`lunarcast_none`) or by cross-validation with the one-standard-error
rule (`lunarcast`, the default). `lunarcast_keep` is the default without
the test whether a holiday has an effect (`detect = Inf`), so that both
Eids are in the model of every year. `lunarcast_split` gives Eid al-Adha
the two windows of the classical window design, the 14 days before the
holiday and the holiday with the tasyrik days, each with its own effect.
The code that produced the file is shown at the end of this article.

``` r

yearly <- aggregate(cbind(se = (pred - actual)^2) ~ year + model, data = r, FUN = mean)
yearly$rmse <- sqrt(yearly$se)
show <- c(classic_stochastic_sarima_month = "classical, holiday-month dummy",
          classic_stochastic_sarima_window = "classical, proportional windows",
          lunarcast = "lunarcast")
yearly <- subset(yearly, model %in% names(show))
yearly$model <- factor(show[as.character(yearly$model)], show)
ggplot(yearly, aes(year, rmse, colour = model, linetype = model)) +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  scale_colour_manual(values = c("#d95f02", "#d95f02", "#2c5d8f")) +
  scale_linetype_manual(values = c("solid", "dashed", "solid")) +
  scale_x_continuous(breaks = 2012:2025) +
  labs(x = NULL, y = "RMSE", colour = NULL, linetype = NULL,
       title = "RMSE of the forecasts per test year") +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
```

![](classic-vs-lunarcast_files/figure-html/rolling-plot-1.png)

What the table shows:

- Proportional windows improve every classical structure. The best
  classical model has a stochastic trend, seasonal ARIMA errors and
  proportional windows, with an RMSE of 7.30 instead of 7.92 with the
  holiday-month dummy. Lead and lag dummies hardly help (8.08).
- The gain stays small in the months that matter: in holiday months the
  RMSE of this model only changes from 20.24 to 19.66, because the
  effect is still the same in every year. lunarcast has an overall RMSE
  of 5.49 and an RMSE of 11.70 in holiday months.
- Both Eids matter for this series, and with few years of data the test
  for their effects can miss them. Without the test (`lunarcast_keep`)
  the RMSE is 5.01, and 8.94 in holiday months. For holidays that are
  known to matter, `detect = Inf` is the better choice; the default
  guards against spurious effects when many holidays are tried.
- Giving Eid al-Adha the two classical windows inside lunarcast
  (`lunarcast_split`) leads to an RMSE of 5.31, close to the 5.49 of the
  single window that lunarcast chooses by AICc.
- The way in which the seasonal structure is chosen matters less for
  this series: the RMSE is 5.49 with cross-validation, 5.65 with the
  AICc (`lunarcast_aicc`) and 5.81 without a seasonal component
  (`lunarcast_none`).

The same comparison on the test years 2019 to 2025 only, with the mean
of the yearly RMSEs next to the pooled RMSE:

``` r

r19 <- r[r$year >= 2019, ]
r19$model <- droplevels(r19$model)
rolling_summary(r19)[c("classic_stochastic_sarima_month",
                       "classic_stochastic_sarima_leadlag",
                       "classic_stochastic_sarima_window",
                       "lunarcast"), c("all", "mean_year")]
#>                                    all mean_year
#> classic_stochastic_sarima_month   8.26      7.00
#> classic_stochastic_sarima_leadlag 8.30      7.26
#> classic_stochastic_sarima_window  6.94      6.24
#> lunarcast                         5.92      5.60
```

## How the rolling-origin results were produced

This code takes about two hours and is not run here:

``` r

hol  <- list(adha = adha, fitri = fitri)
spec <- classic$spec[classic$spec$design == "month", ]
classic_design <- function(design) {
  m <- lapply(seq_len(6), function(i) {
    force(i)
    function(y, h) forecast(calvar_classic(y, adha, spec$trend[i], spec$season[i],
                                           design = design), h = h)$mean
  })
  setNames(m, paste0("classic_", sub("_month$", "", spec$model), "_", design))
}
classic_models <- c(classic_design("month"), classic_design("leadlag"),
                    classic_design("window"))

lunarcast_models <- list(
  lunarcast_aicc  = function(y, h) forecast(lunarcast(y, hol, select = "aicc"), h = h)$mean,
  lunarcast_none  = function(y, h)
    forecast(lunarcast(y, hol, season = "none", select = "aicc"), h = h)$mean,
  lunarcast       = function(y, h) forecast(lunarcast(y, hol), h = h)$mean,
  lunarcast_keep  = function(y, h) forecast(lunarcast(y, hol, detect = Inf), h = h)$mean,
  lunarcast_split = function(y, h)
    forecast(lunarcast(y, hol, window = list(adha = list(before = c(-14, -1),
                                                        holiday = c(0, 3)))),
             h = h)$mean
)
r <- rolling_origin(sapi, adha, c(classic_models, lunarcast_models), first = 2012)
rolling_summary(r)
```

The script `data-raw/rolling_sapi.R` in the package repository does the
same.

## Reference

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526–534.

## Checks against other software

The classical model uses standard pieces, and they can be checked
against independent implementations. The proportional window regressors
agree with `genhol()` of the seasonal package, which prepares holiday
regressors for X-13ARIMA-SEATS:

``` r

w_lc <- holiday_window(adha, c(-14, -1), sapi)[, 1]
w_gh <- seasonal::genhol(adha, start = -14, end = -1, frequency = 12, center = "none")
w_gh <- window(w_gh, start = start(sapi), end = end(sapi))
all.equal(as.numeric(w_lc), as.numeric(w_gh))
#> [1] TRUE
```

The holiday-month dummy is the indicator of the months that contain the
holiday, and the whole classical model is a regression with ARIMA
errors: refitting it with
[`stats::arima()`](https://rdrr.io/r/stats/arima.html) and regressors
built by hand gives the same estimates.

``` r

m <- calvar_classic(sapi, adha, trend = "stochastic", season = "dummies")
months <- format(seq(as.Date("2004-01-01"), by = "month", length.out = length(sapi)), "%Y-%m")
holiday <- as.numeric(months %in% format(adha, "%Y-%m"))
X <- cbind(forecast::seasonaldummy(sapi), holiday = holiday)
ord <- forecast::arimaorder(m$fit)
refit <- stats::arima(sapi, order = ord[1:3], xreg = X, method = "ML")
round(cbind(lunarcast = coef(m$fit), stats = coef(refit)[names(coef(m$fit))]), 4)
#>         lunarcast   stats
#> ar1       -0.2220 -0.2218
#> ar2       -0.0459 -0.0458
#> ma1       -0.7549 -0.7550
#> ma2       -0.0815 -0.0814
#> Jan        0.6559  0.6554
#> Feb        2.0672  2.0670
#> Mar        4.7493  4.7487
#> Apr        4.9862  4.9863
#> May        6.5886  6.5878
#> Jun        5.6288  5.6284
#> Jul        7.3663  7.3662
#> Aug        9.2306  9.2300
#> Sep        7.9330  7.9322
#> Oct        4.8123  4.8120
#> Nov        2.0722  2.0719
#> holiday   29.7789 29.7783
```
