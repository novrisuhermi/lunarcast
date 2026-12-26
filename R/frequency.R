# ---- Series with a time index: weekly, daily and sub-daily data ----------------
#
# Rules (see the article "Frequencies, automatic detection and fallbacks"):
# * Monthly and quarterly data are ts objects on the calendar.
# * Weekly, daily and sub-daily data (and other regular steps) are given as a
#   tsibble or a data frame with a Date or POSIXct column. They become a ts
#   with the attribute "lc_time": the length of a period in days (`step`), the
#   start of the first period in local days since 1970-01-01 (`origin`), the
#   unit and the seasonal periods.
# * Seasonal periods are one day, one week and one year expressed in periods,
#   kept when they are longer than two periods and the series covers at least
#   two full cycles: weekly data 52.18; daily data 7 and 365.25; hourly data
#   24, 168 and 8766; minute data 1440 and 10080.

.series_from_times <- function(times, values) {
  if (length(times) < 2 || length(times) != length(values))
    stop("The time index and the values must have the same length (at least 2).",
         call. = FALSE)
  if (inherits(times, "POSIXt")) {
    tz <- attr(times, "tzone")
    tz <- if (is.null(tz) || !nzchar(tz[1])) "" else tz[1]
    # local clock time in days since 1970-01-01 (no jumps at daylight saving)
    loc <- as.numeric(as.POSIXct(format(times, "%Y-%m-%d %H:%M:%S", tz = tz),
                                 tz = "UTC")) / 86400
  } else if (inherits(times, "Date")) {
    loc <- as.numeric(times)
  } else {
    stop("The time index must be of class Date or POSIXct.", call. = FALSE)
  }
  o <- order(loc)
  loc <- loc[o]
  values <- as.numeric(values)[o]
  if (anyDuplicated(loc)) stop("The time index has duplicated values.", call. = FALSE)
  if (inherits(times, "Date")) {            # first days of months or quarters
    d <- as.Date(loc, origin = "1970-01-01")
    if (all(format(d, "%d") == "01")) {
      k  <- as.integer(format(d, "%Y")) * 12 + as.integer(format(d, "%m")) - 1
      dk <- unique(diff(k))
      if (length(dk) == 1 && dk %in% c(1, 3))
        return(stats::ts(values, start = c(k[1] %/% 12, (k[1] %% 12) %/% dk + 1),
                         frequency = 12 / dk))
    }
  }
  dl   <- diff(loc)
  step <- stats::median(dl)
  if (any(abs(dl - step) > 1e-6 * max(1, step)))
    stop("`y` must be regular without gaps: all periods must have the same length.",
         call. = FALSE)
  step <- round(step * 1440) / 1440
  unit <- if (abs(step - 7) < 1e-9) "week" else if (abs(step - 1) < 1e-9) "day" else
    if (abs(step - 1 / 24) < 1e-9) "hour" else
      if (abs(step - 1 / 1440) < 1e-9) "minute" else "other"
  n    <- length(values)
  cand <- if (step >= 7) 365.25 / step else if (step >= 1) c(7, 365.25) / step else
    c(1, 7, 365.25) / step
  y <- stats::ts(values, start = 1, frequency = 1)
  attr(y, "lc_time") <- list(unit = unit, calendar = FALSE, step = step,
                             origin = loc[1], periods = cand[cand > 2 & n >= 2 * cand])
  y
}

.lc_time <- function(y) {
  tm <- attr(y, "lc_time")
  if (!is.null(tm)) return(tm)
  list(unit = if (frequency(y) == 12) "month" else "quarter", calendar = TRUE,
       step = 365.25 / frequency(y), periods = frequency(y))
}
.is_hf <- function(y) !is.null(attr(y, "lc_time"))

# Start of period i (i may exceed length(y)) in local days since 1970-01-01
.time_at <- function(y, i) {
  tm <- .lc_time(y)
  if (isTRUE(tm$calendar)) as.numeric(.period_start(y, i)) else tm$origin + (i - 1) * tm$step
}

# Start of period i as a Date, or as a POSIXct (local clock time) for
# sub-daily data
.time_label <- function(y, i) {
  tm <- .lc_time(y)
  if (isTRUE(tm$calendar)) return(.period_start(y, i))
  t <- .time_at(y, i)
  if (tm$step >= 1) as.Date(floor(t + 1e-9), origin = "1970-01-01")
  else as.POSIXct(round(t * 86400), origin = "1970-01-01", tz = "UTC")
}

# Share of the window of every occurrence that falls inside the sample
.obs_frac <- function(dates, window, y) {
  t0 <- .time_at(y, 1)
  t1 <- .time_at(y, length(y) + 1)
  a  <- as.numeric(dates) + window[1]
  b  <- as.numeric(dates) + window[2] + 1
  pmax(0, pmin(b, t1) - pmax(a, t0)) / (b - a)
}

.default_h <- function(y) {
  tm <- .lc_time(y)
  switch(tm$unit, month = 24, quarter = 8, week = 52, day = 56, hour = 168,
         minute = 1440, max(10, round(2 * max(c(1, tm$periods)))))
}

.describe_data <- function(y) {
  tm  <- .lc_time(y)
  n   <- length(y)
  lab <- function(i) {
    t <- .time_label(y, i)
    if (inherits(t, "POSIXt")) return(format(t, "%Y-%m-%d %H:%M"))
    if (tm$unit == "month") return(format(t, "%Y-%m"))
    if (tm$unit == "quarter")
      return(paste0(format(t, "%Y"), " Q", (as.integer(format(t, "%m")) - 1) %/% 3 + 1))
    format(t)
  }
  kind <- switch(tm$unit, month = "Monthly", quarter = "Quarterly", week = "Weekly",
                 day = "Daily", hour = "Hourly", minute = "Minute",
                 paste("Regular", format(tm$step * 24, digits = 3), "hour"))
  per <- if (!isTRUE(tm$calendar) && length(tm$periods))
    paste0("; seasonal periods ", paste(.fmt_period(tm$periods), collapse = ", "))
  else ""
  sprintf("%s data, %d observations from %s to %s%s", kind, n, lab(1), lab(n), per)
}

# Fourier terms for several seasonal periods (K harmonics each)
.fourier_X <- function(periods, K, n, h = 0) {
  tt   <- if (h == 0) seq_len(n) else n + seq_len(h)
  cols <- list()
  for (j in seq_along(periods)) for (k in seq_len(K[j])) {
    a <- 2 * pi * k * tt / periods[j]
    p <- format(round(periods[j], 2))
    cols[[paste0("S", k, "-", p)]] <- sin(a)
    cols[[paste0("C", k, "-", p)]] <- cos(a)
  }
  if (!length(cols)) return(NULL)
  do.call(cbind, cols)
}

.Kgrid <- function(p) {
  g <- c(0, 1, 2, 3, 5, 8, 10, 15, 20)
  g[g <= floor((p - 1) / 2)]
}

.sel_method <- function(z) if (length(z) > 3000) "CSS" else "ML"

# AICc of a regression with ARIMA errors; for a CSS fit it is computed from
# the Gaussian likelihood with the residual variance (Hurvich and Tsai, 1989)
.aicc_any <- function(z, order, X, const, method = "ML") {
  X   <- .independent(X)
  fit <- tryCatch(suppressWarnings(Arima(z, order = order, xreg = X,
                                         include.constant = const, method = method)),
                  error = function(e) NULL)
  if (is.null(fit)) return(NA_real_)
  if (method != "CSS") return(fit$aicc)
  if (!is.finite(fit$sigma2) || fit$sigma2 <= 0) return(NA_real_)
  m <- length(z) - order[2]
  k <- length(coef(fit)) + 1
  m * (log(2 * pi * fit$sigma2) + 1) + 2 * k + 2 * k * (k + 1) / (m - k - 1)
}

# Seasonality of weekly, daily and sub-daily data: Fourier terms for every
# seasonal period, the number of harmonics chosen coordinate-wise by AICc
.select_season_hf <- function(z, X, st, season, periods, ...) {
  st$periods <- periods
  st$K <- rep(0, length(periods))
  st$season <- "none"
  if (season == "none" || !length(periods)) return(st)
  if (!season %in% c("auto", "fourier"))
    stop("For weekly, daily and sub-daily data `season` must be \"auto\", ",
         "\"fourier\" or \"none\".", call. = FALSE)
  K0  <- vapply(periods, function(p) min(3, floor((p - 1) / 2)), numeric(1))
  pre <- tryCatch(auto.arima(z, xreg = cbind(X, .fourier_X(periods, K0, length(z))),
                             d = st$d, seasonal = FALSE, ...), error = function(e) NULL)
  st$order <- if (is.null(pre)) c(1, st$d, 0) else arimaorder(pre)[1:3]
  st$const <- if (is.null(pre)) st$d == 0 else .const(pre)
  meth <- .sel_method(z)
  K    <- K0
  rows <- list()
  for (j in order(periods)) {
    g <- .Kgrid(periods[j])
    a <- vapply(g, function(k) {
      K2 <- K
      K2[j] <- k
      .aicc_any(z, st$order, cbind(X, .fourier_X(periods, K2, length(z))), st$const, meth)
    }, numeric(1))
    if (all(is.na(a))) next
    K[j] <- g[which.min(a)]
    rows[[length(rows) + 1]] <- data.frame(period = periods[j], K = g, AICc = a)
  }
  st$K <- K
  st$season <- if (any(K > 0)) "fourier" else "none"
  st$table <- do.call(rbind, rows)
  st
}

.fmt_period <- function(p) sub("\\.?0+$", "", sprintf("%.2f", p))
