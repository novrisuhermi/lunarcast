#' Compare standard forecasting models
#'
#' Fits standard models to a series without its last `h` periods and
#' compares their forecasts of those periods. Use it when [lunarcast()] finds
#' no calendar variation, or as a benchmark for a calendar variation model.
#'
#' @param y A monthly or quarterly `ts`, or a tsibble or data frame with a date
#'   or time column (see [lunarcast()]).
#' @param h Number of periods held out (default: one year of monthly,
#'   quarterly or weekly data, four weeks of daily data, one week of hourly
#'   data and one day of minute data; at most a quarter of the series).
#' @param models Models to compare: `"snaive"` (seasonal naive), `"arima"`
#'   (automatic ARIMA; with Fourier terms for weekly and finer data), `"ets"`
#'   (exponential smoothing, for seasonal periods up to 24), `"stl"` (STL
#'   decomposition with exponential smoothing; multiple seasonality for
#'   weekly and finer data) and `"theta"` (Theta method), all from the
#'   'forecast' package.
#' @return A data frame with one row per model and the columns `model`, `RMSE`,
#'   `MAE` and `MAPE`, sorted by RMSE. The forecasts are in the attribute
#'   `"forecasts"`.
#' @examples
#' benchmark_models(window(sapi, start = c(2015, 1)))
#' @export
benchmark_models <- function(y, h = NULL,
                             models = c("snaive", "arima", "ets", "stl", "theta")) {
  models <- match.arg(models, several.ok = TRUE)
  y  <- .as_ts(y)
  .check_y(y)
  tm <- .lc_time(y)
  n  <- length(y)
  if (is.null(h)) h <- switch(tm$unit, month = 12, quarter = 4, week = 52, day = 28,
                              hour = 168, minute = 1440, 10)
  h  <- as.integer(min(h, floor(n / 4)))
  v  <- as.numeric(y)
  test <- v[n - h + seq_len(h)]
  hf <- .is_hf(y)
  p  <- if (hf) tm$periods else frequency(y)
  mk <- function(x) {
    if (!hf) return(stats::ts(x, start = start(y), frequency = frequency(y)))
    if (length(p)) forecast::msts(x, seasonal.periods = p) else stats::ts(x)
  }
  train <- mk(v[seq_len(n - h)])
  K <- if (hf && length(p)) vapply(p, function(q) min(5, floor((q - 1) / 2)), numeric(1)) else 0
  run <- list(
    snaive = function() forecast::snaive(train, h = h)$mean,
    arima  = function() {
      if (hf && length(p)) {
        f <- forecast::auto.arima(train, xreg = forecast::fourier(train, K = K), seasonal = FALSE)
        forecast(f, xreg = forecast::fourier(train, K = K, h = h))$mean
      } else forecast(forecast::auto.arima(train), h = h)$mean
    },
    ets    = function() {
      if (max(c(1, p)) > 24) stop("ETS supports seasonal periods up to 24.")
      forecast(forecast::ets(train), h = h)$mean
    },
    stl    = function() {
      if (max(c(1, p)) < 2 || n - h < 2 * max(p)) stop("too short for STL")
      forecast::stlf(train, h = h)$mean
    },
    theta  = function() forecast::thetaf(train, h = h)$mean)
  fc <- lapply(stats::setNames(models, models), function(m)
    tryCatch(as.numeric(run[[m]]()), error = function(e) NULL))
  fc <- fc[!vapply(fc, is.null, logical(1))]
  if (!length(fc)) stop("None of the models could be fitted.", call. = FALSE)
  acc <- do.call(rbind, lapply(names(fc), function(m) {
    e <- test - fc[[m]]
    data.frame(model = m, RMSE = sqrt(mean(e^2)), MAE = mean(abs(e)),
               MAPE = if (all(test != 0)) 100 * mean(abs(e / test)) else NA_real_)
  }))
  acc <- acc[order(acc$RMSE), ]
  rownames(acc) <- NULL
  attr(acc, "forecasts") <- fc
  acc
}
