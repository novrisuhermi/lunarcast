#' Fitted values, residuals and coefficients of calendar variation models
#'
#' The usual extractor functions of R for fitted models. With `logLik()` the
#' functions [AIC()] and [BIC()] work as well.
#'
#' @param object A `lunarcast` or `calvar_classic` object.
#' @param type `"innovation"` (default) for the residuals of the regression
#'   with ARIMA errors on the transformed scale, or `"response"` for the
#'   observed minus the fitted values on the original scale.
#' @param ... Not used.
#' @return `fitted()` and `residuals()`: a `ts` object with the one-step fitted
#'   values on the original scale of the series, or the residuals. `coef()` and
#'   `vcov()`: the coefficients of the regression with ARIMA errors and their
#'   covariance matrix, with the holiday effects on the transformed scale (see
#'   [holiday_effects()] and [tidy()][tidy.lunarcast] for data frames).
#'   `logLik()`: the log-likelihood; `nobs()`: the number of observations used
#'   in it, that is, after differencing. `summary()`: an object that prints the
#'   model with its coefficients and information criteria.
#' @examples
#' y <- window(sapi, start = c(2012, 1))
#' m <- calvar_classic(y, holiday_dates("idul_adha"), "stochastic", "dummies")
#' head(fitted(m))
#' head(residuals(m, type = "response"))
#' coef(m)["holiday"]
#' AIC(m)
#' @name lunarcast-methods
NULL

#' @rdname lunarcast-methods
#' @export
fitted.lunarcast <- function(object, ...) {
  .inv(fitted(object$fit) + (object$offset %||% 0), object$lambda)
}

#' @rdname lunarcast-methods
#' @export
residuals.lunarcast <- function(object, type = c("innovation", "response"), ...) {
  type <- match.arg(type)
  if (type == "innovation") residuals(object$fit) else object$y - fitted(object)
}

#' @rdname lunarcast-methods
#' @export
fitted.calvar_classic <- function(object, ...) fitted(object$fit)

#' @rdname lunarcast-methods
#' @export
residuals.calvar_classic <- function(object, type = c("innovation", "response"), ...) {
  type <- match.arg(type)
  if (type == "innovation") residuals(object$fit) else object$y - fitted(object$fit)
}

#' @rdname lunarcast-methods
#' @export
coef.lunarcast <- function(object, ...) coef(object$fit)

#' @rdname lunarcast-methods
#' @export
coef.calvar_classic <- coef.lunarcast

#' @rdname lunarcast-methods
#' @export
vcov.lunarcast <- function(object, ...) vcov(object$fit)

#' @rdname lunarcast-methods
#' @export
vcov.calvar_classic <- vcov.lunarcast

#' @rdname lunarcast-methods
#' @export
logLik.lunarcast <- function(object, ...) logLik(object$fit)

#' @rdname lunarcast-methods
#' @export
logLik.calvar_classic <- logLik.lunarcast

#' @rdname lunarcast-methods
#' @export
nobs.lunarcast <- function(object, ...) nobs(object$fit)

#' @rdname lunarcast-methods
#' @export
nobs.calvar_classic <- nobs.lunarcast

#' @rdname lunarcast-methods
#' @export
summary.lunarcast <- function(object, ...) {
  structure(list(model = object, coefficients = tidy(object), glance = glance(object)),
            class = "summary.lunarcast")
}

#' @rdname lunarcast-methods
#' @export
summary.calvar_classic <- summary.lunarcast

#' @export
print.summary.lunarcast <- function(x, digits = 3, ...) {
  print(x$model)
  # the effects of single occurrences are in the printed model
  cf <- x$coefficients[is.na(x$coefficients$event), c("term", "component", "estimate",
                                                      "std.error", "statistic")]
  if (nrow(cf)) {
    cat("\nCoefficients (holiday effects on the ",
        if (is.na(x$glance$lambda)) "original" else "transformed", " scale):\n", sep = "")
    print(cf, digits = digits, row.names = FALSE)
  }
  g <- x$glance
  cat(sprintf("\nResidual variance %s, log-likelihood %.1f, AIC %.1f, AICc %.1f, BIC %.1f\n",
              format(signif(g$sigma2, digits)), g$logLik, g$AIC, g$AICc, g$BIC))
  invisible(x)
}
