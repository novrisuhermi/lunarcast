#' Tidy summaries of calendar variation models
#'
#' Methods for the [generics::tidy()], [generics::glance()] and
#' [generics::augment()] generics, which are also used by the 'broom'
#' package. They return data frames that work well with 'ggplot2' and the
#' 'tidyverse'.
#'
#' @param x A `lunarcast` or `calvar_classic` object.
#' @param conf.int If `TRUE`, add confidence intervals (`conf.low`,
#'   `conf.high`) for the coefficients.
#' @param conf.level Confidence level of the intervals.
#' @param ... Not used.
#' @return `tidy()`: one row per coefficient of the regression with ARIMA
#'   errors, with the columns `term`, `component` (`"holiday"`, `"trend"`,
#'   `"seasonal"`, `"arima"` or `"regression"`), `holiday` and `event` (the
#'   holiday and, for an effect that differs between occurrences, the date of
#'   the occurrence), `estimate`, `std.error` and `statistic`. Holiday
#'   effects are on the transformed scale (log effects when `lambda = 0`).
#'
#'   `glance()`: one row with the number of observations, the innovation
#'   variance, the log-likelihood, AIC, AICc and BIC, the ARIMA model of the
#'   errors (`errors`), the trend and seasonal structure and the holidays.
#'
#'   `augment()`: one row per period with the first day of the period
#'   (`date`), the observed values (`.observed`), the fitted values
#'   (`.fitted`), the residuals on the original scale (`.resid`) and the
#'   innovation residuals on the transformed scale (`.innov`).
#' @examples
#' y   <- window(sapi, start = c(2012, 1))
#' fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
#'                  window = c(-3, 7), effect = "two-level",
#'                  trend = "stochastic", season = "none")
#' head(tidy(fit))
#' glance(fit)
#' head(augment(fit))
#' @name lunarcast-tidiers
#' @importFrom generics tidy glance augment
NULL

.coef_table <- function(fit, holiday_terms, conf.int, conf.level) {
  b  <- stats::coef(fit)
  v  <- diag(stats::vcov(fit))
  se <- rep(NA_real_, length(b))
  names(se) <- names(b)
  se[names(v)] <- sqrt(pmax(v, 0))
  nm <- names(b)
  comp <- ifelse(nm %in% holiday_terms, "holiday",
          ifelse(grepl("^s?(ar|ma)[0-9]+$", nm), "arima",
          ifelse(nm %in% c("intercept", "drift", "trend"), "trend",
          ifelse(grepl("^(S|C)[0-9]+-[0-9.]+$", nm) | nm %in% c(month.abb, paste0("Q", 1:4)),
                 "seasonal", "regression"))))
  out <- data.frame(term = nm, component = comp, estimate = unname(b),
                    std.error = unname(se), statistic = unname(b / se),
                    stringsAsFactors = FALSE)
  if (conf.int) {
    q <- stats::qnorm(0.5 + conf.level / 2)
    out$conf.low  <- out$estimate - q * out$std.error
    out$conf.high <- out$estimate + q * out$std.error
  }
  out
}

#' @rdname lunarcast-tidiers
#' @export
tidy.lunarcast <- function(x, conf.int = FALSE, conf.level = 0.95, ...) {
  out <- .coef_table(x$fit, unlist(x$cols, use.names = FALSE), conf.int, conf.level)
  hol <- rep(NA_character_, nrow(out))
  ev  <- rep(as.Date(NA), nrow(out))
  for (nm in names(x$cols)) {
    k <- out$term %in% x$cols[[nm]]
    hol[k] <- nm
    if (x$effect[[nm]] == "two-level") ev[k] <- .col_date(out$term[k])
  }
  out$holiday <- hol
  out$event   <- ev
  out[, c("term", "component", "holiday", "event", setdiff(names(out),
          c("term", "component", "holiday", "event")))]
}

#' @rdname lunarcast-tidiers
#' @export
glance.lunarcast <- function(x, ...) {
  f <- x$fit
  data.frame(nobs = length(x$y), sigma2 = f$sigma2, logLik = f$loglik,
             AIC = f$aic, AICc = f$aicc, BIC = f$bic,
             errors = .arima_text(f), structure = .st_label(x$structure),
             holidays = paste(names(x$holidays), collapse = ", "),
             lambda = x$lambda %||% NA_real_, stringsAsFactors = FALSE)
}

#' @rdname lunarcast-tidiers
#' @export
augment.lunarcast <- function(x, ...) {
  data.frame(date = .ts_dates(x$y), .observed = as.numeric(x$y),
             .fitted = as.numeric(fitted(x)),
             .resid = as.numeric(residuals(x, type = "response")),
             .innov = as.numeric(residuals(x, type = "innovation")))
}

#' @rdname lunarcast-tidiers
#' @export
tidy.calvar_classic <- function(x, conf.int = FALSE, conf.level = 0.95, ...) {
  cal <- colnames(.classic_cal(x$y, x$dates, x$design %||% "dummy", x$window, 0))
  out <- .coef_table(x$fit, cal, conf.int, conf.level)
  out$holiday <- ifelse(out$component == "holiday", out$term, NA_character_)
  out$event   <- as.Date(NA)
  out[, c("term", "component", "holiday", "event", setdiff(names(out),
          c("term", "component", "holiday", "event")))]
}

#' @rdname lunarcast-tidiers
#' @export
glance.calvar_classic <- function(x, ...) {
  f <- x$fit
  data.frame(nobs = length(x$y), sigma2 = f$sigma2, logLik = f$loglik,
             AIC = f$aic, AICc = f$aicc, BIC = f$bic,
             errors = .arima_text(f),
             structure = .classic_label(x$trend, x$season, x$K),
             holidays = sub(":.*", "", .design_label(x)),
             lambda = x$lambda %||% NA_real_, stringsAsFactors = FALSE)
}

#' @rdname lunarcast-tidiers
#' @export
augment.calvar_classic <- function(x, ...) {
  data.frame(date = .ts_dates(x$y), .observed = as.numeric(x$y),
             .fitted = as.numeric(fitted(x)),
             .resid = as.numeric(residuals(x, type = "response")),
             .innov = as.numeric(residuals(x, type = "innovation")))
}
