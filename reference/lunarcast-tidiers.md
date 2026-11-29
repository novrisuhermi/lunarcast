# Tidy summaries of calendar variation models

Methods for the
[`generics::tidy()`](https://generics.r-lib.org/reference/tidy.html),
[`generics::glance()`](https://generics.r-lib.org/reference/glance.html)
and
[`generics::augment()`](https://generics.r-lib.org/reference/augment.html)
generics, which are also used by the 'broom' package. They return data
frames that work well with 'ggplot2' and the 'tidyverse'.

## Usage

``` r
# S3 method for class 'lunarcast'
tidy(x, conf.int = FALSE, conf.level = 0.95, ...)

# S3 method for class 'lunarcast'
glance(x, ...)

# S3 method for class 'lunarcast'
augment(x, ...)

# S3 method for class 'calvar_classic'
tidy(x, conf.int = FALSE, conf.level = 0.95, ...)

# S3 method for class 'calvar_classic'
glance(x, ...)

# S3 method for class 'calvar_classic'
augment(x, ...)
```

## Arguments

- x:

  A `lunarcast` or `calvar_classic` object.

- conf.int:

  If `TRUE`, add confidence intervals (`conf.low`, `conf.high`) for the
  coefficients.

- conf.level:

  Confidence level of the intervals.

- ...:

  Not used.

## Value

[`tidy()`](https://generics.r-lib.org/reference/tidy.html): one row per
coefficient of the regression with ARIMA errors, with the columns
`term`, `component` (`"holiday"`, `"trend"`, `"seasonal"`, `"arima"` or
`"regression"`), `holiday` and `event` (the holiday and, for an effect
that differs between occurrences, the date of the occurrence),
`estimate`, `std.error` and `statistic`. Holiday effects are on the
transformed scale (log effects when `lambda = 0`).

[`glance()`](https://generics.r-lib.org/reference/glance.html): one row
with the number of observations, the innovation variance, the
log-likelihood, AIC, AICc and BIC, the ARIMA model, the trend and
seasonal structure and the holidays.

[`augment()`](https://generics.r-lib.org/reference/augment.html): one
row per period with the first day of the period (`date`), the observed
values (`.observed`), the fitted values (`.fitted`), the residuals on
the original scale (`.resid`) and the innovation residuals on the
transformed scale (`.innov`).

## Examples

``` r
y   <- window(sapi, start = c(2012, 1))
fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
                 window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
head(tidy(fit))
#>            term component holiday      event   estimate  std.error  statistic
#> 1           ar1     arima    <NA>       <NA>  0.5352374 0.09729491   5.501187
#> 2           ma1     arima    <NA>       <NA> -0.8403768 0.05330044 -15.766788
#> 3 adha_20121026   holiday    adha 2012-10-26  0.8688431 0.10835525   8.018468
#> 4 adha_20131015   holiday    adha 2013-10-15  0.9225472 0.08937424  10.322294
#> 5 adha_20141005   holiday    adha 2014-10-05  0.8367569 0.08967380   9.331119
#> 6 adha_20150924   holiday    adha 2015-09-24  1.1021317 0.10083135  10.930446
glance(fit)
#>   nobs     sigma2   logLik       AIC      AICc       BIC
#> 1  167 0.01306746 132.7083 -231.4167 -227.2815 -178.5129
#>                                 model                         structure
#> 1 Regression with ARIMA(1,1,1) errors stochastic trend + no seasonality
#>   holidays lambda
#> 1     adha      0
head(augment(fit))
#>         date .observed  .fitted        .resid        .innov
#> 1 2012-01-01        17 16.95190  4.809643e-02  2.833212e-03
#> 2 2012-02-01        17 16.99999  1.065871e-05  6.269832e-07
#> 3 2012-03-01        17 16.99999  8.100787e-06  4.765170e-07
#> 4 2012-04-01        16 16.97363 -9.736313e-01 -5.907232e-02
#> 5 2012-05-01        16 16.25232 -2.523179e-01 -1.564682e-02
#> 6 2012-06-01        15 16.19307 -1.193073e+00 -7.653335e-02
```
