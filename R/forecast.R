#' Forecasts from a calendar variation model
#'
#' Future calendar regressors are built from the holiday dates. Occurrences
#' that were estimated keep their effects; for a two-level effect, the effect
#' of every new occurrence comes from the level-2 rule.
#'
#' @details
#' The forecast variance on the transformed scale is the variance of the
#' regression with ARIMA errors plus the uncertainty of the holiday effects in
#' the forecast period, propagated through the calendar component with the
#' delta method: the variance of the forecast effect of every new occurrence
#' (the cross-validated mean squared error of the level-2 rule, net of the
#' estimation error of the effects it was evaluated on, growing linearly with
#' the occurrence index; or the variance given by the local level model for
#' `level2 = "local"`) and the estimation variance of two-level occurrences
#' whose window continues into the forecast period.
#'
#' @param object A `lunarcast` object.
#' @param h Forecast horizon in periods (default: two years of monthly or
#'   quarterly data, one year of weekly data, eight weeks of daily data, one
#'   week of hourly data and one day of minute data).
#' @param level Confidence levels of the prediction intervals (percent).
#' @param fan If `TRUE`, `level` is set to `seq(51, 99, by = 3)`, which is
#'   suitable for fan plots.
#' @param level2 Optional override of the level-2 rule: a rule name (see
#'   [lunarcast()]) or a fixed log effect (scenario), e.g.
#'   `list(adha = log(2.5))`. A constant effect can be replaced by a fixed one
#'   in the same way, if the list names the holiday.
#' @param biasadj If `FALSE` (default) the point forecasts are back-transformed
#'   directly, which gives the median of the forecast distribution when
#'   `lambda = 0`; if `TRUE` they are adjusted to the mean.
#' @param ... Not used.
#' @return An object of class `c("lunarcast_forecast", "forecast")` (see
#'   [forecast::forecast()]; `autoplot()` draws it with ggplot2) with
#'   the point forecasts (`mean`), the prediction intervals (`lower`,
#'   `upper`), the fitted values and the residuals of the model. The effects
#'   used for new occurrences, with their standard errors and the rule that
#'   produced them, are in `future_effects`.
#' @examples
#' y   <- window(sapi, start = c(2012, 1))
#' fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
#'                  window = c(-3, 7), effect = "two-level",
#'                  trend = "stochastic", season = "none")
#' fc <- forecast(fit, h = 12)
#' fc$future_effects
#' # scenario: the next Eid al-Adha doubles the level
#' forecast(fit, h = 12, level2 = list(adha = log(2)))$mean
#' @method forecast lunarcast
#' @export
forecast.lunarcast <- function(object, h = .default_h(object$y),
                               level = c(80, 95), fan = FALSE, level2 = NULL,
                               biasadj = FALSE, ...) {
  o <- object
  n <- length(o$y)
  h <- as.integer(h)[1]
  if (is.na(h) || h < 1) stop("`h` must be a positive number of periods.", call. = FALSE)
  if (isTRUE(fan)) level <- seq(51, 99, by = 3)
  if (!is.numeric(level) || anyNA(level) || any(level <= 0 | level >= 100))
    stop("`level` must be between 0 and 100 (percent).", call. = FALSE)
  level <- sort(unique(level))
  idx   <- n + seq_len(h)
  if (!is.null(o$xreg) && nrow(o$xreg) < n + h)
    stop("`xreg` must have at least length(y) + h rows.")
  .check_coverage(o$holidays[!duplicated(o$holidays)], o$y, h)
  named <- if (is.list(level2)) level2 else list()
  if (!is.null(level2)) {
    .check_setting(level2, "level2", names(o$holidays))
    level2 <- .per(level2, names(o$holidays), NULL)
  }

  # calendar component of the forecast period: mean and variance
  fut   <- list()
  cal_m <- cal_v <- numeric(h)
  for (nm in names(o$holidays)) {
    W <- .cal_block(o$holidays[[nm]], o$window[[nm]], o$y, nm, h = h)
    e <- o$effects[[nm]]
    if (o$effect[[nm]] == "constant") {
      w <- matrix(rowSums(W)[idx], ncol = 1)
      g <- .cal_g(w, e$alpha, o$share)$G[, 1]
      if (is.numeric(named[[nm]])) {
        # scenario: another effect for the occurrences that are still to come
        Wf  <- W[idx, , drop = FALSE]
        new <- .obs_frac(o$holidays[[nm]], o$window[[nm]], o$y) <= 0.5 & colSums(Wf) > 0
        g   <- rowSums(.cal_g(Wf, ifelse(new, named[[nm]], e$alpha), o$share)$G)
        if (any(new)) {
          fut[[nm]] <- data.frame(event = .col_date(colnames(W)[new]), alpha = named[[nm]],
                                  se = 0, method = "fixed")
          if (.is_log(o$lambda)) fut[[nm]]$ratio <- exp(named[[nm]])
        }
      } else if (is.character(named[[nm]])) {
        warning(sprintf("The effect of '%s' is constant; the rule \"%s\" is not used.",
                        nm, named[[nm]][1]), call. = FALSE)
      }
      cal_m <- cal_m + g
      next
    }
    cols <- o$cols[[nm]]
    cg   <- .cal_g(W[idx, cols, drop = FALSE], e$alpha, o$share)  # estimated occurrences
    s2   <- e$se^2
    s2[!is.finite(s2)] <- 0
    cal_m <- cal_m + rowSums(cg$G)
    cal_v <- cal_v + as.numeric(cg$D^2 %*% s2)
    new <- W[idx, setdiff(colnames(W), cols), drop = FALSE]
    new <- new[, colSums(new) > 0, drop = FALSE]
    if (ncol(new) == 0) next
    sel <- if (!is.null(level2[[nm]]))
      .level2_select(e$alpha, e$se, level2[[nm]], o$k) else o$level2[[nm]]
    m  <- ncol(new)
    af <- .l2_forecast(e$alpha, e$se, sel, o$k, m)
    vf <- .l2_var(e$alpha, e$se, sel, o$k, m)
    cg <- .cal_g(new, af, o$share)
    cal_m <- cal_m + rowSums(cg$G)
    cal_v <- cal_v + as.numeric(cg$D^2 %*% vf)
    fut[[nm]] <- data.frame(event = .col_date(colnames(new)), alpha = af,
                            se = sqrt(vf), method = sel$method)
    if (.is_log(o$lambda)) fut[[nm]]$ratio <- exp(af)
  }

  # the calendar component is added separately, so its columns are zero here
  cc <- unlist(o$cols, use.names = FALSE)
  xf <- if (is.null(o$xreg)) NULL else o$xreg[idx, , drop = FALSE]
  Xn <- cbind(matrix(0, h, length(cc), dimnames = list(NULL, cc)),
              .struct_X(o$structure, o$y, h), xf, .outlier_X(o$outliers, n, h))
  xr <- if (is.null(o$X) || !ncol(o$X)) NULL else Xn[, colnames(o$X), drop = FALSE]
  fc <- forecast(o$fit, xreg = xr, h = h, level = 95)
  zf <- as.numeric(fc$mean)
  zm <- zf + cal_m
  s2 <- ((as.numeric(fc$upper[, 1]) - zf) / qnorm(0.975))^2 + cal_v
  sd <- sqrt(s2)

  tsf <- function(v) ts(v, start = tsp(o$y)[2] + 1 / frequency(o$y),
                        frequency = frequency(o$y))
  lab <- paste0(level, "%")
  q   <- qnorm(0.5 + level / 200)
  band <- function(sgn) tsf(matrix(
    vapply(q, function(qq) as.numeric(.inv(zm + sgn * qq * sd, o$lambda)), numeric(h)),
    nrow = h, dimnames = list(NULL, lab)))
  mu <- if (isTRUE(biasadj) && !is.null(o$lambda))
    InvBoxCox(zm, o$lambda, biasadj = TRUE, fvar = s2) else .inv(zm, o$lambda)
  structure(list(
    method = .model_name(o), model = o,
    level = level, x = o$y, series = o$series %||% "y",
    mean  = tsf(as.numeric(mu)), lower = band(-1), upper = band(1),
    fitted = fitted(o), residuals = residuals(o$fit), future_effects = fut,
    holidays = o$holidays),
    class = c("lunarcast_forecast", "forecast"))
}

# A readable name of a fitted model: its holidays, its trend and seasonality
# and its ARIMA error model, e.g. "lunarcast: idul_adha (two-level),
# idul_fitri (constant); stochastic trend + no seasonality; ARIMA(5,1,1) errors"
.model_name <- function(o) {
  hol <- if (length(o$holidays))
    paste0(names(o$holidays), " (", unlist(o$effect[names(o$holidays)]), ")", collapse = ", ")
  else "no holiday effects"
  st <- sub("seasonal ARIMA\\([^)]*\\)", "seasonal ARIMA", .st_label(o$structure))
  paste0("lunarcast: ", hol, "; ", st, "; ", .arima_text(o$fit), " errors")
}
