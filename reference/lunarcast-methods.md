# Fitted values, residuals and coefficients of calendar variation models

The usual extractor functions of R for fitted models. With
[`logLik()`](https://rdrr.io/r/stats/logLik.html) the functions
[`AIC()`](https://rdrr.io/r/stats/AIC.html) and
[`BIC()`](https://rdrr.io/r/stats/AIC.html) work as well.

## Usage

``` r
# S3 method for class 'lunarcast'
fitted(object, ...)

# S3 method for class 'lunarcast'
residuals(object, type = c("innovation", "response"), ...)

# S3 method for class 'calvar_classic'
fitted(object, ...)

# S3 method for class 'calvar_classic'
residuals(object, type = c("innovation", "response"), ...)

# S3 method for class 'lunarcast'
coef(object, ...)

# S3 method for class 'calvar_classic'
coef(object, ...)

# S3 method for class 'lunarcast'
vcov(object, ...)

# S3 method for class 'calvar_classic'
vcov(object, ...)

# S3 method for class 'lunarcast'
logLik(object, ...)

# S3 method for class 'calvar_classic'
logLik(object, ...)

# S3 method for class 'lunarcast'
nobs(object, ...)

# S3 method for class 'calvar_classic'
nobs(object, ...)

# S3 method for class 'lunarcast'
summary(object, ...)

# S3 method for class 'calvar_classic'
summary(object, ...)
```

## Arguments

- object:

  A `lunarcast` or `calvar_classic` object.

- ...:

  Not used.

- type:

  `"innovation"` (default) for the residuals of the regression with
  ARIMA errors on the transformed scale, or `"response"` for the
  observed minus the fitted values on the original scale.

## Value

[`fitted()`](https://rdrr.io/r/stats/fitted.values.html) and
[`residuals()`](https://rdrr.io/r/stats/residuals.html): a `ts` object
with the one-step fitted values on the original scale of the series, or
the residuals. [`coef()`](https://rdrr.io/r/stats/coef.html) and
[`vcov()`](https://rdrr.io/r/stats/vcov.html): the coefficients of the
regression with ARIMA errors and their covariance matrix, with the
holiday effects on the transformed scale (see
[`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md)
and
[tidy()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-tidiers.md)
for data frames). [`logLik()`](https://rdrr.io/r/stats/logLik.html): the
log-likelihood; [`nobs()`](https://rdrr.io/r/stats/nobs.html): the
number of observations used in it, that is, after differencing.
[`summary()`](https://rdrr.io/r/base/summary.html): an object that
prints the model with its coefficients and information criteria.

## Examples

``` r
y <- window(sapi, start = c(2012, 1))
m <- calvar_classic(y, holiday_dates("idul_adha"), "stochastic", "dummies")
head(fitted(m))
#>           Jan      Feb      Mar      Apr      May      Jun
#> 2012 16.98317 17.29163 18.06156 18.86702 20.68085 16.74130
head(residuals(m, type = "response"))
#>             Jan        Feb        Mar        Apr        May        Jun
#> 2012  0.0168253 -0.2916253 -1.0615560 -2.8670232 -4.6808471 -1.7412998
coef(m)["holiday"]
#>  holiday 
#> 43.29947 
AIC(m)
#> [1] 1115.758
```
