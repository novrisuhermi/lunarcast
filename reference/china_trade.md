# Exports and imports of China

Monthly exports and imports of China from July 1983 to December 2013, in
units of 100 million US dollars. Both fall in the month of the Chinese
New Year, which moves between late January and the middle of February,
as factories and ports close for the Spring Festival.

## Usage

``` r
china_trade
```

## Format

A monthly `ts` matrix with the columns `imports` and `exports`.

## Source

China Customs. Distributed with the R package 'seasonal' (Sax and
Eddelbuettel, 2018; GPL-3), from which the series are taken.

## References

Sax, C. and Eddelbuettel, D. (2018). Seasonal adjustment by
X-13ARIMA-SEATS in R. *Journal of Statistical Software*, 87(11), 1-17.
[doi:10.18637/jss.v087.i11](https://doi.org/10.18637/jss.v087.i11)

## Examples

``` r
head(china_trade)
#>          imports exports
#> Jul 1983    16.6   18.14
#> Aug 1983    18.4   20.21
#> Sep 1983    20.0   18.71
#> Oct 1983    20.1   19.40
#> Nov 1983    20.2   19.71
#> Dec 1983    23.8   23.82
```
