# Fitted values and residuals of calendar variation models

Fitted values and residuals of calendar variation models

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

A `ts` object: the one-step fitted values on the original scale of the
series, or the residuals.

## Examples

``` r
y <- window(sapi, start = c(2012, 1))
m <- calvar_classic(y, holiday_dates("idul_adha"), "stochastic", "dummy")
head(fitted(m))
#>           Jan      Feb      Mar      Apr      May      Jun
#> 2012 16.98317 17.29163 18.06156 18.86702 20.68085 16.74130
head(residuals(m, type = "response"))
#>             Jan        Feb        Mar        Apr        May        Jun
#> 2012  0.0168253 -0.2916253 -1.0615560 -2.8670232 -4.6808471 -1.7412998
```
