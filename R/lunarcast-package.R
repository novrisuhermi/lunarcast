#' lunarcast: Calendar Variation Models for Time Series with Moving Holidays
#'
#' Moving holidays such as Eid al-Fitr, Eid al-Adha, the Chinese New Year and
#' Easter fall on a different Gregorian date every year, so their effect on
#' monthly, weekly or daily data moves between periods. lunarcast finds which
#' holidays affect a series, models their effects with window regressors,
#' allows them to differ between occurrences (a two-level model) and selects
#' the trend and seasonal structure of a regression with ARIMA errors.
#'
#' Main functions:
#' * [lunarcast()]: automatic calendar variation model, which also finds the
#'   holidays; [forecast.lunarcast()] for forecasts and scenarios;
#'   [holiday_effects()] for the effect of every occurrence.
#' * [holiday_dates()], [holiday_catalog()], [country_holidays()],
#'   [easter_dates()] and [holiday_window()]: dates of moving holidays in seven
#'   calendars, the candidates of a country, and window regressors.
#' * [calvar_classic()] and [calvar_classic_all()]: the classical model with
#'   a constant effect (six trend and seasonal structures, three holiday
#'   designs).
#' * [benchmark_models()], [rolling_origin()], [rolling_summary()] and
#'   [forecast_accuracy()]: comparison with standard models and evaluation.
#' * `autoplot()`, `tidy()`, `glance()` and `augment()`: ggplot2 graphics and
#'   tidy data frames.
#'
#' Start with `vignette("lunarcast")`; the method is explained in
#' `vignette("theory")`.
#'
#' @references
#' Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with calendar
#' variation. *Journal of the American Statistical Association*, 78(383),
#' 526-534. \doi{10.1080/01621459.1983.10478005}
#'
#' Suhartono, Lee, M. H. and Prastyo, D. D. (2015). Two levels ARIMAX and
#' regression models for forecasting time series data with calendar variation
#' effects. *AIP Conference Proceedings*, 1691, 050026.
#' \doi{10.1063/1.4937108}
#'
#' @keywords internal
"_PACKAGE"

#' @importFrom forecast auto.arima Arima arimaorder fourier ndiffs nsdiffs
#'   BoxCox InvBoxCox ses holt seasonaldummy
#' @importFrom stats coef vcov residuals fitted lm qnorm var ts tsp frequency
#'   start end window setNames complete.cases mad time sd median
#' @importFrom utils head tail
#' @importFrom graphics plot segments abline points
NULL

#' @importFrom forecast forecast
#' @export
forecast::forecast
