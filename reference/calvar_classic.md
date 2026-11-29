# Classical calendar variation model

Regression with ARIMA errors in which a moving holiday has the same
effect in every year: \$\$Y_t = \beta_0 + \beta_1 t + S_t + C_t +
N_t,\$\$ where \\(S_t\\) is the seasonal component, \\(N_t\\) an ARIMA
process and \\(C_t\\) the calendar component given by `design`:

- `"dummy"` (D1):

  \\(C_t = \alpha V_t\\), with \\(V_t = 1\\) if period \\(t\\) contains
  the holiday. This is the calendar variation model commonly used in
  applied work.

- `"leadlag"` (D2):

  \\(C_t = \alpha\_{-1} V\_{t+1} + \alpha_0 V_t + \alpha\_{+1}
  V\_{t-1}\\): separate dummies for the period before, the period of and
  the period after the holiday.

- `"window"` (D3):

  proportional window regressors (Bell and Hillmer, 1983): for every
  window \\(\[D + a, D + b\]\\) in `window`, the share of its days that
  falls in period \\(t\\), e.g. \\(C_t =
  \alpha\_{\mathrm{before}}\\,\mathrm{PRE}\_t(w) +
  \alpha\_{\mathrm{holiday}}\\,\mathrm{HOL}\_t\\), where
  \\(\mathrm{PRE}\_t(w)\\) is the share of the \\(w\\) days before the
  holiday and \\(\mathrm{HOL}\_t\\) the share of the holiday window (by
  default the holiday and the three following days, the tasyrik days of
  Eid al-Adha).

[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
generalises the window design: its window is chosen automatically and
its effect may change from one occurrence to the next.

## Usage

``` r
calvar_classic(
  y,
  dates,
  trend = c("deterministic", "stochastic"),
  season = c("dummy", "fourier", "stochastic"),
  K = frequency(y)/2 - 1,
  lambda = NULL,
  design = c("dummy", "leadlag", "window"),
  window = list(before = "auto", holiday = c(0, 3)),
  window_grid = c(7, 14, 21, 28),
  ...
)
```

## Arguments

- y:

  Monthly or quarterly `ts` (or a tsibble with one series) covering at
  least three years.

- dates:

  `Date` vector of holiday occurrences. The dates should cover the
  series and the period to be forecast; a warning is given otherwise.

- trend:

  `"deterministic"` or `"stochastic"`.

- season:

  `"dummy"`, `"fourier"` or `"stochastic"`.

- K:

  Number of Fourier pairs for `season = "fourier"` (default 5 for
  monthly data).

- lambda:

  Box-Cox parameter; `NULL` (default) keeps the original scale, so the
  holiday effect is additive.

- design:

  Calendar design: `"dummy"` (default), `"leadlag"` or `"window"`.

- window:

  For `design = "window"`: a named list of windows `c(a, b)` in days
  relative to the holiday, one regressor (and one effect) per window.
  The default, `list(before = "auto", holiday = c(0, 3))`, chooses the
  length of the window before the holiday by AICc.

- window_grid:

  Candidate lengths \\(w\\) (days) for a window given as `"auto"`, which
  then covers the \\(w\\) days before the holiday.

- ...:

  Passed to
  [`forecast::auto.arima()`](https://rdrr.io/pkg/forecast/man/auto.arima.html).

## Value

An object of class `"calvar_classic"`: a list with the fitted regression
with ARIMA errors (`fit`), the series, the holiday dates and the
specification of the model (`trend`, `season`, `K`, `lambda`, `design`,
`window`) and, for an automatic window, the AICc of the candidates
(`window_aicc`). Methods:
[`print()`](https://rdrr.io/r/base/print.html),
[fitted()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md),
[residuals()](https://novrisuhermi.github.io/lunarcast/reference/lunarcast-methods.md)
and
[forecast()](https://novrisuhermi.github.io/lunarcast/reference/forecast.calvar_classic.md).

## Details

The six structures of the classical approach combine a trend and a
seasonal component:

|       |               |                             |
|-------|---------------|-----------------------------|
| model | trend         | seasonality                 |
| m1    | deterministic | dummy                       |
| m2    | deterministic | Fourier                     |
| m3    | stochastic    | dummy                       |
| m4    | stochastic    | Fourier                     |
| m5    | deterministic | stochastic (seasonal ARIMA) |
| m6    | stochastic    | stochastic (seasonal ARIMA) |

"Deterministic" adds the linear trend regressor \\(\beta_1 t\\);
"stochastic" leaves the trend to differencing. In both cases the ARIMA
orders, including the order of differencing, are chosen by
[`forecast::auto.arima()`](https://rdrr.io/pkg/forecast/man/auto.arima.html).
Seasonal dummies use the last season (December) as reference.

With `design = "window"`, a window given as `"auto"` (by default the
`before` window) is chosen by AICc among \\(\[D - w, D - 1\]\\) for
\\(w\\) in `window_grid`, with all other choices fixed.

## References

Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with
calendar variation. *Journal of the American Statistical Association*,
78(383), 526-534.
[doi:10.1080/01621459.1983.10478005](https://doi.org/10.1080/01621459.1983.10478005)

Lee, M. H., Suhartono and Hamzah, N. A. (2010). Calendar variation model
based on ARIMAX for forecasting sales data with Ramadhan effect.
*Proceedings of the Regional Conference on Statistical Sciences 2010*,
349-361.

## See also

[`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md)
for the six structures at once and
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
for the proposed model.

## Examples

``` r
hol <- holiday_dates("idul_adha")
y   <- window(sapi, start = c(2012, 1))
m3  <- calvar_classic(y, hol, trend = "stochastic", season = "dummy")
m3
#> Classical calendar variation model: stochastic trend + dummy seasonality 
#> Calendar design: holiday dummy 
#> Regression with ARIMA(0,1,2) errors | AICc = 1119 
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>  holiday     43.3 1.848
forecast(m3, h = 12)
#>          Point Forecast     Lo 80    Hi 80     Lo 95    Hi 95
#> Dec 2025       16.52018  8.023316 25.01705  3.525347 29.51501
#> Jan 2026       17.15413  8.656859 25.65139  4.158677 30.14958
#> Feb 2026       17.56800  8.915151 26.22085  4.334609 30.80139
#> Mar 2026       18.55302  9.747335 27.35870  5.085890 32.02014
#> Apr 2026       19.68164 10.725734 28.63754  5.984764 33.37851
#> May 2026       65.25149 56.147842 74.35514 51.328661 79.17432
#> Jun 2026       18.65905  9.410011 27.90808  4.513868 32.80423
#> Jul 2026       22.42997 13.037804 31.82215  8.065889 36.79406
#> Aug 2026       26.00777 16.474613 35.54093 11.428064 40.58748
#> Sep 2026       22.25767 12.585579 31.92976  7.465484 37.04985
#> Oct 2026       16.24349  6.434436 26.05254  1.241837 31.24514
#> Nov 2026       18.79215  8.848019 28.73628  3.583914 34.00039
# \donttest{
# lead-lag dummies and proportional windows (14 days before, holiday + 3)
calvar_classic(sapi, hol, "stochastic", "dummy", design = "leadlag")
#> Classical calendar variation model: stochastic trend + dummy seasonality 
#> Calendar design: lead-lag dummies (period before, of and after the holiday) 
#> Regression with ARIMA(2,1,1) errors | AICc = 1825.3 
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>   before    3.273 1.551
#>  holiday   30.305 1.549
#>    after    6.661 1.550
calvar_classic(sapi, hol, "stochastic", "dummy", design = "window",
               window = list(before = c(-14, -1), holiday = c(0, 3)))
#> Classical calendar variation model: stochastic trend + dummy seasonality 
#> Calendar design: proportional windows: before [-14, -1] days, holiday [0, +3] days 
#> Regression with ARIMA(3,1,3) errors | AICc = 1767.8 
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>   before    5.338 2.296
#>  holiday   25.927 2.142
# }
```
