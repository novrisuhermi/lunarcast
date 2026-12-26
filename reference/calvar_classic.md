# Classical calendar variation model

Regression with ARIMA errors in which a moving holiday has the same
effect in every year: \$\$Y_t = \beta_0 + \beta_1 t + S_t + C_t +
N_t,\$\$ where \\S_t\\ is the seasonal component, \\N_t\\ an ARIMA
process and \\C_t\\ the holiday component given by `design`:

- `"month"` (holiday-month dummy):

  \\C_t = \alpha V_t\\, with \\V_t = 1\\ if period \\t\\ contains the
  holiday: the calendar variation model of Liu (1980) and of much
  applied work (e.g. Lee, Suhartono and Hamzah, 2010).

- `"leadlag"` (lead and lag dummies):

  \\C_t = \alpha\_{-1} V\_{t+1} + \alpha_0 V_t + \alpha\_{+1}
  V\_{t-1}\\: separate dummies for the period before, the period of and
  the period after the holiday.

- `"window"` (proportional windows):

  window regressors (Bell and Hillmer, 1983): for every window \\\[D +
  a, D + b\]\\ in `window`, the share of its days that falls in period
  \\t\\, e.g. \\C_t = \alpha\_{\mathrm{before}}\\\mathrm{PRE}\_t(w) +
  \alpha\_{\mathrm{holiday}}\\\mathrm{HOL}\_t\\, where
  \\\mathrm{PRE}\_t(w)\\ is the share of the \\w\\ days before the
  holiday and \\\mathrm{HOL}\_t\\ the share of the holiday window (by
  default the holiday and the three following days, the tasyrik days of
  Eid al-Adha).

[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
generalizes the window design: its window is chosen automatically and
its effect may change from one occurrence to the next.

## Usage

``` r
calvar_classic(
  y,
  dates,
  trend = c("linear", "stochastic"),
  season = c("dummies", "fourier", "sarima"),
  K = "auto",
  lambda = NULL,
  design = c("month", "leadlag", "window"),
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

  `"linear"` (a linear trend regressor) or `"stochastic"`
  (differencing).

- season:

  `"dummies"` (seasonal dummies), `"fourier"` (Fourier terms) or
  `"sarima"` (seasonal ARIMA errors).

- K:

  Number of Fourier harmonics (pairs of sine and cosine terms) for
  `season = "fourier"`, from 1 to \\s/2 - 1\\ for a series with \\s\\
  periods per year; `"auto"` (default) chooses it by AICc.

- lambda:

  Box-Cox parameter; `NULL` (default) keeps the original scale, so the
  holiday effect is additive.

- design:

  Holiday design: `"month"` (holiday-month dummy, default), `"leadlag"`
  (lead and lag dummies) or `"window"` (proportional windows).

- window:

  For `design = "window"`: a named list of windows `c(a, b)` in days
  relative to the holiday, one regressor (and one effect) per window.
  The default, `list(before = "auto", holiday = c(0, 3))`, chooses the
  length of the window before the holiday by AICc.

- window_grid:

  Candidate lengths \\w\\ (days) for a window given as `"auto"`, which
  then covers the \\w\\ days before the holiday.

- ...:

  Passed to
  [`forecast::auto.arima()`](https://pkg.robjhyndman.com/forecast/reference/auto.arima.html).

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

The trend and the seasonal component combine into six structures, named
by their parts:

|                      |                           |                       |
|----------------------|---------------------------|-----------------------|
| name                 | trend                     | seasonality           |
| `linear_dummies`     | linear                    | seasonal dummies      |
| `linear_fourier`     | linear                    | Fourier terms         |
| `stochastic_dummies` | stochastic (differencing) | seasonal dummies      |
| `stochastic_fourier` | stochastic                | Fourier terms         |
| `linear_sarima`      | linear                    | seasonal ARIMA errors |
| `stochastic_sarima`  | stochastic                | seasonal ARIMA errors |

A linear trend adds the regressor \\\beta_1 t\\; a stochastic trend is
left to differencing. In both cases the ARIMA orders, including the
order of differencing, are chosen by
[`forecast::auto.arima()`](https://pkg.robjhyndman.com/forecast/reference/auto.arima.html).
Seasonal dummies use the last season (December) as reference. Each part
is standard: regression with ARIMA errors for holiday effects (Bell and
Hillmer, 1983; Findley et al., 1998), seasonal dummies and Fourier terms
in dynamic regression (Hyndman and Athanasopoulos, 2021) and time series
regression with holiday dummies (Lee, Suhartono and Hamzah, 2010). The
earlier names of the arguments (`"deterministic"`, `"dummy"`,
`"stochastic"` for the seasonality) are still accepted.

With `design = "window"`, a window given as `"auto"` (by default the
`before` window) is chosen by AICc among \\\[D - w, D - 1\]\\ for \\w\\
in `window_grid`, with all other choices fixed.

## References

Liu, L.-M. (1980). Analysis of time series with calendar effects.
*Management Science*, 26(1), 106-112.
[doi:10.1287/mnsc.26.1.106](https://doi.org/10.1287/mnsc.26.1.106)

Cleveland, W. S. and Devlin, S. J. (1982). Calendar effects in monthly
time series: modeling and adjustment. *Journal of the American
Statistical Association*, 77(379), 520-528.

Findley, D. F., Monsell, B. C., Bell, W. R., Otto, M. C. and Chen, B.-C.
(1998). New capabilities and methods of the X-12-ARIMA
seasonal-adjustment program. *Journal of Business & Economic
Statistics*, 16(2), 127-152.
[doi:10.1080/07350015.1998.10524743](https://doi.org/10.1080/07350015.1998.10524743)

Hyndman, R. J. and Athanasopoulos, G. (2021). *Forecasting: Principles
and Practice* (3rd ed.). OTexts. <https://otexts.com/fpp3/>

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
m <- calvar_classic(y, hol, trend = "stochastic", season = "dummies")
m
#> Classical calendar variation model: stochastic trend + seasonal dummies 
#> Holiday design: holiday-month dummy 
#> Errors: ARIMA(0,1,2) (regression with ARIMA errors), AICc = 1119
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>  holiday     43.3 1.848
forecast(m, h = 12)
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
# lead and lag dummies and proportional windows (14 days before, holiday + 3)
calvar_classic(sapi, hol, "stochastic", "dummies", design = "leadlag")
#> Classical calendar variation model: stochastic trend + seasonal dummies 
#> Holiday design: lead and lag dummies (period before, of and after the holiday) 
#> Errors: ARIMA(2,1,1) (regression with ARIMA errors), AICc = 1825.3
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>   before    3.273 1.551
#>  holiday   30.305 1.549
#>    after    6.661 1.550
calvar_classic(sapi, hol, "stochastic", "dummies", design = "window",
               window = list(before = c(-14, -1), holiday = c(0, 3)))
#> Classical calendar variation model: stochastic trend + seasonal dummies 
#> Holiday design: proportional windows: before [-14, -1] days, holiday [0, +3] days 
#> Errors: ARIMA(3,1,3) (regression with ARIMA errors), AICc = 1767.8
#> Holiday effects (same every year, original scale):
#>     term estimate    se
#>   before    5.338 2.296
#>  holiday   25.927 2.142
# }
```
