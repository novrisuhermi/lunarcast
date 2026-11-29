#' Fitted values and residuals of calendar variation models
#'
#' @param object A `lunarcast` or `calvar_classic` object.
#' @param type `"innovation"` (default) for the residuals of the regression
#'   with ARIMA errors on the transformed scale, or `"response"` for the
#'   observed minus the fitted values on the original scale.
#' @param ... Not used.
#' @return A `ts` object: the one-step fitted values on the original scale of
#'   the series, or the residuals.
#' @examples
#' y <- window(sapi, start = c(2012, 1))
#' m <- calvar_classic(y, holiday_dates("idul_adha"), "stochastic", "dummy")
#' head(fitted(m))
#' head(residuals(m, type = "response"))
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
