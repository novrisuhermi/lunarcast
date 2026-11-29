# Holiday effects of a fitted model

Collects the estimated holiday effects of a
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
fit in one data frame: one row per occurrence for two-level effects and
one row per holiday for constant effects.

## Usage

``` r
holiday_effects(object)
```

## Arguments

- object:

  A `lunarcast` object.

## Value

A data frame with columns `holiday`, `type` (`"two-level"` or
`"constant"`), `event` (occurrence date), `alpha` (effect on the
transformed scale), `se` and, when `lambda = 0`, `ratio` (multiplicative
effect \\(e^{\alpha}\\)).

## Examples

``` r
y   <- window(sapi, start = c(2012, 1))
fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
                 window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
head(holiday_effects(fit))
#>   holiday      type      event     alpha         se    ratio
#> 1    adha two-level 2012-10-26 0.8688431 0.10835525 2.384151
#> 2    adha two-level 2013-10-15 0.9225472 0.08937424 2.515690
#> 3    adha two-level 2014-10-05 0.8367569 0.08967380 2.308867
#> 4    adha two-level 2015-09-24 1.1021317 0.10083135 3.010577
#> 5    adha two-level 2016-09-12 1.1488830 0.08913408 3.154667
#> 6    adha two-level 2017-09-01 1.3035840 0.10661340 3.682471
```
