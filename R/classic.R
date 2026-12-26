#' Classical calendar variation model
#'
#' Regression with ARIMA errors in which a moving holiday has the same effect
#' in every year:
#' \deqn{Y_t = \beta_0 + \beta_1 t + S_t + C_t + N_t,}
#' where \eqn{S_t} is the seasonal component, \eqn{N_t} an ARIMA process and
#' \eqn{C_t} the holiday component given by `design`:
#' \describe{
#'   \item{`"month"` (holiday-month dummy)}{\eqn{C_t = \alpha V_t}, with
#'     \eqn{V_t = 1} if period \eqn{t} contains the holiday: the calendar
#'     variation model of Liu (1980) and of much applied work (e.g. Lee,
#'     Suhartono and Hamzah, 2010).}
#'   \item{`"leadlag"` (lead and lag dummies)}{\eqn{C_t = \alpha_{-1} V_{t+1} +
#'     \alpha_0 V_t + \alpha_{+1} V_{t-1}}: separate dummies for the period
#'     before, the period of and the period after the holiday.}
#'   \item{`"window"` (proportional windows)}{window regressors (Bell and
#'     Hillmer, 1983): for every window \eqn{[D + a, D + b]} in `window`, the
#'     share of its days that falls in period \eqn{t}, e.g.
#'     \eqn{C_t = \alpha_{\mathrm{before}}\,\mathrm{PRE}_t(w) +
#'     \alpha_{\mathrm{holiday}}\,\mathrm{HOL}_t}, where \eqn{\mathrm{PRE}_t(w)}
#'     is the share of the \eqn{w} days before the holiday and
#'     \eqn{\mathrm{HOL}_t} the share of the holiday window (by default the
#'     holiday and the three following days, the tasyrik days of Eid
#'     al-Adha).}
#' }
#' [lunarcast()] generalizes the window design: its window is chosen
#' automatically and its effect may change from one occurrence to the next.
#'
#' @details The trend and the seasonal component combine into six
#' structures, named by their parts:
#' \tabular{lll}{
#'   name \tab trend \tab seasonality \cr
#'   `linear_dummies` \tab linear \tab seasonal dummies \cr
#'   `linear_fourier` \tab linear \tab Fourier terms \cr
#'   `stochastic_dummies` \tab stochastic (differencing) \tab seasonal dummies \cr
#'   `stochastic_fourier` \tab stochastic \tab Fourier terms \cr
#'   `linear_sarima` \tab linear \tab seasonal ARIMA errors \cr
#'   `stochastic_sarima` \tab stochastic \tab seasonal ARIMA errors
#' }
#' A linear trend adds the regressor \eqn{\beta_1 t}; a stochastic trend is
#' left to differencing. In both cases the ARIMA orders, including the order
#' of differencing, are chosen by [forecast::auto.arima()]. Seasonal dummies
#' use the last season (December) as reference. Each part is standard:
#' regression with ARIMA errors for holiday effects (Bell and Hillmer, 1983;
#' Findley et al., 1998), seasonal dummies and Fourier terms in dynamic
#' regression (Hyndman and Athanasopoulos, 2021) and time series regression
#' with holiday dummies (Lee, Suhartono and Hamzah, 2010). The earlier
#' names of the arguments (`"deterministic"`, `"dummy"`, `"stochastic"` for
#' the seasonality) are still accepted.
#'
#' With `design = "window"`, a window given as `"auto"` (by default the
#' `before` window) is chosen by AICc among \eqn{[D - w, D - 1]} for \eqn{w}
#' in `window_grid`, with all other choices fixed.
#'
#' @param y Monthly or quarterly `ts` (or a tsibble with one series) covering
#'   at least three years.
#' @param dates `Date` vector of holiday occurrences. The dates should cover
#'   the series and the period to be forecast; a warning is given otherwise.
#' @param trend `"linear"` (a linear trend regressor) or `"stochastic"`
#'   (differencing).
#' @param season `"dummies"` (seasonal dummies), `"fourier"` (Fourier terms) or
#'   `"sarima"` (seasonal ARIMA errors).
#' @param K Number of Fourier harmonics (pairs of sine and cosine terms) for
#'   `season = "fourier"`, from 1 to \eqn{s/2 - 1} for a series with \eqn{s}
#'   periods per year; `"auto"` (default) chooses it by AICc.
#' @param lambda Box-Cox parameter; `NULL` (default) keeps the original scale,
#'   so the holiday effect is additive.
#' @param design Holiday design: `"month"` (holiday-month dummy, default),
#'   `"leadlag"` (lead and lag dummies) or `"window"` (proportional windows).
#' @param window For `design = "window"`: a named list of windows `c(a, b)` in
#'   days relative to the holiday, one regressor (and one effect) per window.
#'   The default, `list(before = "auto", holiday = c(0, 3))`, chooses the
#'   length of the window before the holiday by AICc.
#' @param window_grid Candidate lengths \eqn{w} (days) for a window given as
#'   `"auto"`, which then covers the \eqn{w} days before the holiday.
#' @param ... Passed to [forecast::auto.arima()].
#' @return An object of class `"calvar_classic"`: a list with the fitted
#'   regression with ARIMA errors (`fit`), the series, the holiday dates and
#'   the specification of the model (`trend`, `season`, `K`, `lambda`,
#'   `design`, `window`) and, for an automatic window, the AICc of the
#'   candidates (`window_aicc`). Methods: `print()`,
#'   [fitted()][fitted.calvar_classic], [residuals()][residuals.calvar_classic]
#'   and [forecast()][forecast.calvar_classic].
#' @references
#' Liu, L.-M. (1980). Analysis of time series with calendar effects.
#' *Management Science*, 26(1), 106-112. \doi{10.1287/mnsc.26.1.106}
#'
#' Cleveland, W. S. and Devlin, S. J. (1982). Calendar effects in monthly
#' time series: modeling and adjustment. *Journal of the American Statistical
#' Association*, 77(379), 520-528.
#'
#' Findley, D. F., Monsell, B. C., Bell, W. R., Otto, M. C. and Chen, B.-C.
#' (1998). New capabilities and methods of the X-12-ARIMA seasonal-adjustment
#' program. *Journal of Business & Economic Statistics*, 16(2), 127-152.
#' \doi{10.1080/07350015.1998.10524743}
#'
#' Hyndman, R. J. and Athanasopoulos, G. (2021). *Forecasting: Principles and
#' Practice* (3rd ed.). OTexts. <https://otexts.com/fpp3/>
#'
#' Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with calendar
#' variation. *Journal of the American Statistical Association*, 78(383),
#' 526-534. \doi{10.1080/01621459.1983.10478005}
#'
#' Lee, M. H., Suhartono and Hamzah, N. A. (2010). Calendar variation model
#' based on ARIMAX for forecasting sales data with Ramadhan effect.
#' *Proceedings of the Regional Conference on Statistical Sciences 2010*,
#' 349-361.
#' @seealso [calvar_classic_all()] for the six structures at once and
#'   [lunarcast()] for the proposed model.
#' @examples
#' hol <- holiday_dates("idul_adha")
#' y   <- window(sapi, start = c(2012, 1))
#' m <- calvar_classic(y, hol, trend = "stochastic", season = "dummies")
#' m
#' forecast(m, h = 12)
#' \donttest{
#' # lead and lag dummies and proportional windows (14 days before, holiday + 3)
#' calvar_classic(sapi, hol, "stochastic", "dummies", design = "leadlag")
#' calvar_classic(sapi, hol, "stochastic", "dummies", design = "window",
#'                window = list(before = c(-14, -1), holiday = c(0, 3)))
#' }
#' @export
calvar_classic <- function(y, dates, trend = c("linear", "stochastic"),
                           season = c("dummies", "fourier", "sarima"),
                           K = "auto", lambda = NULL,
                           design = c("month", "leadlag", "window"),
                           window = list(before = "auto", holiday = c(0, 3)),
                           window_grid = c(7, 14, 21, 28), ...) {
  a <- .classic_args(trend[1], season[1], design[1])
  trend <- a$trend
  season <- a$season
  design <- a$design
  y <- .as_ts(y)
  if (.is_hf(y))
    stop("The classical model is defined for monthly and quarterly data; use ",
         "lunarcast() for weekly, daily or sub-daily data.", call. = FALSE)
  .check_y(y, lambda, na_ok = TRUE)
  dates <- .check_dates(dates)
  .check_coverage(list(holiday = dates), y)
  window <- .classic_windows(design, window)
  kmax <- max(1, frequency(y) / 2 - 1)
  if (!identical(K, "auto") && !(is.numeric(K) && length(K) == 1 && K >= 1 && K <= kmax))
    stop(sprintf("`K` must be \"auto\" or a whole number from 1 to %d.", kmax), call. = FALSE)
  fit_w <- function(win, K) {
    X <- .classic_X(y, dates, trend, season, K, design = design, window = win)
    if (.aliased(X))
      stop("The holiday regressors cannot be separated from the trend and the ",
           "seasonality, because the holiday always falls in the same periods.",
           call. = FALSE)
    auto.arima(y, xreg = X, seasonal = season == "stochastic", lambda = lambda, ...)
  }
  # number of Fourier harmonics by AICc (with the starting windows)
  if (identical(K, "auto")) {
    K <- kmax
    if (season == "fourier" && kmax > 1) {
      w0 <- lapply(window, function(w) if (identical(w, "auto")) c(-window_grid[1], -1) else w)
      a  <- vapply(seq_len(kmax), function(k)
        tryCatch(fit_w(w0, k)$aicc, error = function(e) NA_real_), numeric(1))
      if (any(is.finite(a))) K <- which.min(a)
    }
  }
  auto <- names(window)[vapply(window, identical, logical(1), "auto")]
  wtab <- NULL
  if (length(auto)) {
    # coordinate-wise choice of every "auto" window among [D - w, D - 1]
    for (nm in auto) window[[nm]] <- c(-window_grid[1], -1)
    for (nm in auto) {
      aicc <- vapply(window_grid, function(w) {
        win <- window
        win[[nm]] <- c(-w, -1)
        tryCatch(fit_w(win, K)$aicc, error = function(e) NA_real_)
      }, numeric(1))
      window[[nm]] <- c(-window_grid[which.min(aicc)], -1)
      wtab <- rbind(wtab, data.frame(window = nm, w = window_grid, AICc = aicc))
    }
  }
  fit <- fit_w(window, K)
  structure(list(fit = fit, y = y, dates = dates, trend = trend,
                 season = season, K = K, lambda = lambda, design = design,
                 window = if (design == "window") window else NULL,
                 window_aicc = wtab),
            class = "calvar_classic")
}

# Windows of the "window" design: a named list of c(a, b) or "auto"
.classic_windows <- function(design, window) {
  if (design != "window") return(NULL)
  if (!is.list(window) || is.null(names(window)) || any(names(window) == ""))
    stop("`window` must be a named list, e.g. list(before = c(-14, -1), holiday = c(0, 3)).")
  for (nm in names(window)) {
    w <- window[[nm]]
    if (!identical(w, "auto") && !(is.numeric(w) && length(w) == 2 && w[1] <= w[2]))
      stop("Every window must be \"auto\" or c(a, b) with a <= b (days).")
  }
  window
}

# Period of every holiday occurrence, counted from the start of y (1 = first)
.hol_pos <- function(dates, y) {
  f  <- frequency(y)
  s  <- start(y)
  lt <- as.POSIXlt(dates)
  (lt$year + 1900 - s[1]) * f + (lt$mon %/% (12 / f) + 1 - s[2]) + 1
}

# Calendar regressors of the classical model for rows 1..n + h
.classic_cal <- function(y, dates, design, window, h = 0) {
  N   <- length(y) + h
  ind <- function(p) {
    v <- numeric(N)
    p <- p[p >= 1 & p <= N]
    v[p] <- 1
    v
  }
  switch(design,
    dummy   = cbind(holiday = ind(.hol_pos(dates, y))),
    leadlag = {
      p <- .hol_pos(dates, y)
      cbind(before = ind(p - 1), holiday = ind(p), after = ind(p + 1))
    },
    window  = {
      X <- vapply(names(window), function(nm)
        .mat(holiday_window(dates, window[[nm]], y, h = h))[, 1], numeric(N))
      matrix(X, nrow = N, dimnames = list(NULL, names(window)))
    })
}

# Regressors of the classical model: trend, seasonal dummies or Fourier terms
# and the calendar regressors; rows n + 1, ..., n + h when h > 0
.classic_X <- function(y, dates, trend, season, K, h = 0, design = "dummy",
                       window = NULL) {
  n   <- length(y)
  idx <- if (h == 0) seq_len(n) else n + seq_len(h)
  X   <- NULL
  if (trend == "deterministic") X <- cbind(X, trend = idx)
  if (season == "dummy")
    X <- cbind(X, .mat(if (h == 0) seasonaldummy(y) else seasonaldummy(y, h)))
  if (season == "fourier")
    X <- cbind(X, .mat(if (h == 0) fourier(y, K = K) else fourier(y, K = K, h = h)))
  cbind(X, .classic_cal(y, dates, design, window, h)[idx, , drop = FALSE])
}

.classic_label <- function(trend, season, K) {
  paste0(c(deterministic = "linear", stochastic = "stochastic")[[trend]], " trend + ",
         switch(season,
                dummy      = "seasonal dummies",
                fourier    = paste0("Fourier terms (", K, if (K == 1) " harmonic)" else " harmonics)"),
                stochastic = "seasonal ARIMA"))
}

# Short names of the classical structures and calendar designs
.classic_key <- function(trend, season) {
  paste(c(deterministic = "linear", stochastic = "stochastic")[[trend]],
        c(dummy = "dummies", fourier = "fourier", stochastic = "sarima")[[season]], sep = "_")
}
.design_key <- function(design) c(dummy = "month", leadlag = "leadlag", window = "window")[[design]]

# Accepted spellings of the arguments of the classical model
.classic_args <- function(trend, season, design) {
  trend  <- c(linear = "deterministic", deterministic = "deterministic",
              stochastic = "stochastic")[trend]
  season <- c(dummy = "dummy", dummies = "dummy", fourier = "fourier",
              stochastic = "stochastic", sarima = "stochastic")[season]
  design <- c(month = "dummy", dummy = "dummy", leadlag = "leadlag",
              window = "window")[design]
  if (anyNA(c(trend, season, design)))
    stop("Unknown trend, seasonality or design; see ?calvar_classic.", call. = FALSE)
  list(trend = unname(trend), season = unname(season), design = unname(design))
}

# "[-14, -1] days", "[0, +3] days"
.fmt_day <- function(d) ifelse(d > 0, paste0("+", d), as.character(d))
.fmt_win <- function(w) paste0("[", .fmt_day(w[1]), ", ", .fmt_day(w[2]), "] days")

.design_label <- function(x) {
  switch(x$design %||% "dummy",
    dummy   = "holiday-month dummy",
    leadlag = "lead and lag dummies (period before, of and after the holiday)",
    window  = paste0("proportional windows: ", paste(names(x$window),
              vapply(x$window, .fmt_win, ""), collapse = ", ")))
}


# Names of the calendar regressors of a fitted classical model
.classic_terms <- function(x) {
  switch(x$design %||% "dummy",
         dummy = "holiday", leadlag = c("before", "holiday", "after"),
         window = names(x$window))
}

# Calendar coefficients and standard errors
.classic_effect <- function(x) {
  k  <- .classic_terms(x)
  cf <- coef(x$fit)
  v  <- diag(vcov(x$fit))
  data.frame(term = k, estimate = unname(cf[k]),
             se = unname(sqrt(ifelse(v[k] > 0, v[k], NA_real_))))
}

#' @export
print.calvar_classic <- function(x, ...) {
  e <- .classic_effect(x)
  cat("Classical calendar variation model:", .classic_label(x$trend, x$season, x$K), "\n")
  cat("Holiday design:", .design_label(x), "\n")
  cat("Errors: ", .arima_text(x$fit), " (regression with ARIMA errors), AICc = ",
      format(round(x$fit$aicc, 1)), "\n", sep = "")
  cat("Holiday effects (same every year, ",
      if (is.null(x$lambda)) "original scale" else "transformed scale", "):\n",
      sep = "")
  print(e, digits = 4, row.names = FALSE)
  if (!is.null(x$window_aicc)) {
    cat("AICc of the candidate windows:\n")
    print(x$window_aicc, digits = 6, row.names = FALSE)
  }
  invisible(x)
}

#' The six classical calendar variation models
#'
#' Fits the six combinations of trend (linear or stochastic) and seasonality
#' (dummies, Fourier terms or seasonal ARIMA errors) that are listed in the
#' table of [calvar_classic()], for one or several holiday designs.
#'
#' @inheritParams calvar_classic
#' @param design One or more of `"month"`, `"leadlag"` and `"window"`. With
#'   several designs the names of the models get the design as suffix, e.g.
#'   `stochastic_sarima_month` and `stochastic_sarima_window`.
#' @details With `design = "window"` and a window given as `"auto"`, every
#'   structure ranks the candidate windows by AICc, and the window chosen by
#'   most structures (the shorter one in a tie) is used for all six, so that
#'   their calendar regressors are the same.
#' @return An object of class `"calvar_classic_set"`: a list with the fitted
#'   models (`models`), their specification (`spec`) and, for an automatic
#'   window, the AICc of every structure and candidate (`window_aicc`).
#' @examples
#' \donttest{
#' set <- calvar_classic_all(sapi, holiday_dates("idul_adha"))
#' set
#' fc <- forecast(set, h = 12)
#' names(fc)
#' }
#' @export
calvar_classic_all <- function(y, dates, K = "auto",
                               lambda = NULL, design = "month",
                               window = list(before = "auto", holiday = c(0, 3)),
                               window_grid = c(7, 14, 21, 28), ...) {
  design <- unique(vapply(design, function(d) .classic_args("linear", "dummies", d)$design,
                          character(1)))
  y <- .as_ts(y)
  st <- data.frame(
    trend  = c("deterministic", "deterministic", "stochastic", "stochastic",
               "deterministic", "stochastic"),
    season = c("dummy", "fourier", "dummy", "fourier", "stochastic",
               "stochastic"))
  st$model <- mapply(.classic_key, st$trend, st$season)
  models <- list()
  wtab <- NULL
  for (d in design) {
    win <- .classic_windows(d, window)
    auto <- names(win)[vapply(win, identical, logical(1), "auto")]
    if (length(auto)) {
      # every structure ranks the candidates; the majority choice is used
      for (nm in auto) win[[nm]] <- c(-window_grid[1], -1)
      for (nm in auto) {
        tab <- do.call(rbind, lapply(seq_len(6), function(i) {
          aicc <- vapply(window_grid, function(w) {
            ww <- win
            ww[[nm]] <- c(-w, -1)
            tryCatch(calvar_classic(y, dates, st$trend[i], st$season[i], K = K,
                                    lambda = lambda, design = "window",
                                    window = ww, ...)$fit$aicc,
                     error = function(e) NA_real_)
          }, numeric(1))
          data.frame(model = st$model[i], window = nm, w = window_grid, AICc = aicc)
        }))
        best <- vapply(split(tab, tab$model), function(t) t$w[which.min(t$AICc)], numeric(1))
        votes <- table(factor(best, levels = window_grid))
        win[[nm]] <- c(-window_grid[which.max(votes)], -1)
        wtab <- rbind(wtab, tab)
      }
    }
    for (i in seq_len(6)) {
      nm <- if (length(design) > 1) paste0(st$model[i], "_", .design_key(d)) else st$model[i]
      models[[nm]] <- calvar_classic(y, dates, st$trend[i], st$season[i], K = K,
                                     lambda = lambda, design = d, window = win, ...)
    }
  }
  spec <- data.frame(model = names(models),
                     trend = vapply(models, `[[`, "", "trend"),
                     season = vapply(models, `[[`, "", "season"),
                     design = vapply(models, function(m) .design_key(m$design), ""),
                     label = vapply(models, function(m) paste0(
                       .classic_label(m$trend, m$season, m$K), ", ",
                       sub(":.*", "", .design_label(m))), ""), row.names = NULL)
  structure(list(models = models, spec = spec, window_aicc = wtab),
            class = "calvar_classic_set")
}

#' @export
print.calvar_classic_set <- function(x, ...) {
  eff <- lapply(x$models, .classic_effect)
  terms <- unique(unlist(lapply(eff, `[[`, "term")))
  terms <- c(intersect(c("before", "holiday", "after"), terms),
             setdiff(terms, c("before", "holiday", "after")))
  tab <- do.call(rbind, lapply(names(x$models), function(nm) {
    m <- x$models[[nm]]
    e <- eff[[nm]]
    cell <- vapply(terms, function(k) {
      i <- match(k, e$term)
      if (is.na(i)) "" else sprintf("%.2f (%.2f)", e$estimate[i], e$se[i])
    }, "")
    data.frame(model = nm,
               trend = c(deterministic = "linear", stochastic = "stochastic")[[m$trend]],
               season = c(dummy = "dummies", fourier = "Fourier",
                          stochastic = "seasonal ARIMA")[[m$season]],
               ARIMA = sub(" errors", "", sub("Regression with ARIMA", "",
                                               as.character(m$fit))),
               AICc = round(m$fit$aicc, 1), t(cell), check.names = FALSE)
  }))
  designs <- unique(vapply(x$models, `[[`, "", "design"))
  cat(nrow(tab), "classical calendar variation models")
  if (length(designs) == 1) cat(";", .design_label(x$models[[1]]))
  cat("\n")
  print(tab, row.names = FALSE, right = FALSE)
  if (any(designs == "window")) {
    w <- x$models[[which(vapply(x$models, `[[`, "", "design") == "window")[1]]]$window
    cat("Windows:", paste(names(w), vapply(w, .fmt_win, ""), collapse = ", "), "\n")
  }
  cat("Holiday effects: estimate (s.e.); with proportional windows they are",
      "effects of a full window.\n")
  cat("Note: AICc is comparable only between models with the same order of",
      "differencing.\n")
  invisible(x)
}

#' Forecasts from the classical calendar variation model
#'
#' Builds the future trend, seasonal and holiday regressors and forecasts
#' with the fitted regression with ARIMA errors.
#'
#' @param object A `calvar_classic` or `calvar_classic_set` object.
#' @param h Forecast horizon (periods).
#' @param level Confidence levels (percent).
#' @param ... Passed to [forecast::forecast()].
#' @return A `forecast` object, or a named list of `forecast` objects for a
#'   `calvar_classic_set`.
#' @examples
#' y  <- window(sapi, start = c(2012, 1))
#' m <- calvar_classic(y, holiday_dates("idul_adha"),
#'                      trend = "stochastic", season = "dummies")
#' forecast(m, h = 12)
#' @method forecast calvar_classic
#' @export
forecast.calvar_classic <- function(object, h = 2 * frequency(object$y),
                                    level = c(80, 95), ...) {
  .check_coverage(list(holiday = object$dates), object$y, h)
  Xf <- .classic_X(object$y, object$dates, object$trend, object$season,
                   object$K, h, design = object$design %||% "dummy",
                   window = object$window)
  fc <- forecast(object$fit, xreg = Xf, level = level, ...)
  fc$holidays <- list(holiday = object$dates)
  fc$method <- paste0("classical calendar variation model: ",
                      .classic_label(object$trend, object$season, object$K), ", ",
                      sub(":.*", "", .design_label(object)), "; ",
                      .arima_text(object$fit), " errors")
  class(fc) <- c("lunarcast_forecast", class(fc))
  fc
}

#' @rdname forecast.calvar_classic
#' @method forecast calvar_classic_set
#' @export
forecast.calvar_classic_set <- function(object,
                                        h = 2 * frequency(object$models[[1]]$y),
                                        level = c(80, 95), ...) {
  lapply(object$models, forecast, h = h, level = level, ...)
}
