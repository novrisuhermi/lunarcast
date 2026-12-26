#' Plot calendar variation models with ggplot2
#'
#' `autoplot()` methods that return ggplot2 plots, which can be modified with
#' the usual ggplot2 functions. For a fitted [lunarcast()] model the plot
#' shows the estimated effect of every occurrence of each holiday with a
#' two-level effect, with its interval, and the forecast of the effect of the
#' next occurrence. If all effects are constant, these are shown, the same for
#' every occurrence. For a forecast from [forecast.lunarcast()] or
#' [forecast.calvar_classic()] it shows the series, the point forecasts and
#' the prediction intervals on a time axis in dates, with the dates of the
#' holidays as dashed vertical lines.
#'
#' @param object A `lunarcast` object or a forecast from a calendar variation
#'   model.
#' @param holiday Names of the holidays to show (default: every holiday with
#'   a two-level effect or, if there is none, every holiday).
#' @param level Confidence level (percent) of the intervals of the effects.
#' @param include Number of past observations to show (default: all).
#' @param show_holidays If `TRUE` (default), the dates of the holidays are
#'   drawn as dashed vertical lines.
#' @param ... Not used.
#' @return A `ggplot` object.
#' @examples
#' y   <- window(sapi, start = c(2012, 1))
#' fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
#'                  window = c(-3, 7), effect = "two-level",
#'                  trend = "stochastic", season = "none")
#' autoplot(fit)
#' autoplot(forecast(fit, h = 12), include = 48)
#' @name lunarcast-autoplot
#' @importFrom ggplot2 autoplot .data
NULL

.lc_theme <- function() {
  ggplot2::theme(legend.position = "bottom",
                 panel.grid.minor = ggplot2::element_blank())
}

#' @rdname lunarcast-autoplot
#' @export
autoplot.lunarcast <- function(object, holiday = NULL, level = 95, ...) {
  all <- names(object$effect)
  if (!length(all)) stop("The model has no holiday effect to plot.", call. = FALSE)
  if (is.null(holiday)) {
    holiday <- all[unlist(object$effect) == "two-level"]
    if (!length(holiday)) holiday <- all
  }
  bad <- setdiff(holiday, all)
  if (length(bad))
    stop("The model has no effect of: ", paste(bad, collapse = ", "), call. = FALSE)
  q  <- stats::qnorm(0.5 + level / 200)
  lg <- .is_log(object$lambda)
  g  <- if (lg) exp else identity
  df <- do.call(rbind, lapply(holiday, function(nm) {
    e     <- object$effects[[nm]]
    const <- object$effect[[nm]] == "constant"
    if (const) {        # the same effect at every occurrence in the sample
      ob <- .obs_frac(object$holidays[[nm]], object$window[[nm]], object$y) > 0.5
      e  <- data.frame(event = object$holidays[[nm]][ob], alpha = e$alpha, se = e$se)
    }
    out <- data.frame(holiday = nm, event = e$event, value = g(e$alpha),
                      lower = g(e$alpha - q * e$se), upper = g(e$alpha + q * e$se),
                      type = "estimated effect")
    nx <- object$holidays[[nm]][object$holidays[[nm]] > max(e$event)][1]
    if (!is.na(nx)) {
      af <- if (const) e$alpha[1] else
        .l2_forecast(e$alpha, e$se, object$level2[[nm]], object$k, 1)
      sf <- if (const) e$se[1] else
        sqrt(.l2_var(e$alpha, e$se, object$level2[[nm]], object$k, 1))
      out <- rbind(out, data.frame(holiday = nm, event = nx, value = g(af),
                                   lower = g(af - q * sf), upper = g(af + q * sf),
                                   type = "forecast of the next effect"))
    }
    out
  }))
  df$type <- factor(df$type, c("estimated effect", "forecast of the next effect"))
  pal <- c("estimated effect" = "#2c5d8f", "forecast of the next effect" = "#d95f02")
  p <- ggplot2::ggplot(df, ggplot2::aes(.data$event, .data$value)) +
    ggplot2::geom_hline(yintercept = g(0), linetype = "dotted", colour = "grey45") +
    ggplot2::geom_line(data = df[df$type == "estimated effect", ], colour = "grey70",
                       na.rm = TRUE) +
    ggplot2::geom_linerange(ggplot2::aes(ymin = .data$lower, ymax = .data$upper,
                                         colour = .data$type), na.rm = TRUE) +
    ggplot2::geom_point(ggplot2::aes(colour = .data$type, shape = .data$type),
                        size = 2.2, fill = "white", stroke = 1, na.rm = TRUE) +
    ggplot2::scale_colour_manual(values = pal, drop = FALSE) +
    ggplot2::scale_shape_manual(values = c(16, 21), drop = FALSE) +
    ggplot2::labs(x = NULL, y = if (lg) "Effect (ratio to the usual level)" else "Effect",
                  colour = NULL, shape = NULL,
                  caption = sprintf("Vertical bars: %g%% intervals", level))
  p <- if (length(holiday) > 1) {
    p + ggplot2::facet_wrap(ggplot2::vars(.data$holiday), ncol = 1, scales = "free_y")
  } else {
    p + ggplot2::labs(title = paste0("Effect of every occurrence",
                                     if (object$effect[[holiday]] == "constant") " (constant)",
                                     ": ", holiday))
  }
  p + .lc_theme()
}

#' @rdname lunarcast-autoplot
#' @export
autoplot.lunarcast_forecast <- function(object, include = NULL,
                                        show_holidays = TRUE, ...) {
  x    <- object$x
  yref <- if (inherits(object$model, "lunarcast")) object$model$y else x
  n    <- length(x)
  idx  <- if (!is.null(include) && include < n) seq.int(n - include + 1, n) else seq_len(n)
  hist <- data.frame(date = .time_label(yref, idx), value = as.numeric(x)[idx])
  fd   <- .time_label(yref, n + seq_along(object$mean))
  lev  <- object$level
  low  <- matrix(object$lower, ncol = length(lev))
  upp  <- matrix(object$upper, ncol = length(lev))
  band <- do.call(rbind, lapply(seq_along(lev), function(i)
    data.frame(date = fd, lower = low[, i], upper = upp[, i],
               level = paste0(lev[i], "%"))))
  band$level <- factor(band$level, paste0(rev(lev), "%"))
  fills <- stats::setNames(
    grDevices::colorRampPalette(c("#c9dcef", "#7fa7cf"))(length(lev)),
    paste0(rev(lev), "%"))
  p <- ggplot2::ggplot()
  if (show_holidays && length(object$holidays)) {
    hd <- sort(unique(do.call(c, unname(object$holidays))))
    hd <- hd[as.numeric(hd) >= as.numeric(as.Date(min(hist$date))) &
             as.numeric(hd) <= as.numeric(as.Date(max(fd))) + 31]
    if (inherits(fd, "POSIXt")) hd <- as.POSIXct(hd)
    if (length(hd))
      p <- p + ggplot2::geom_vline(xintercept = hd, colour = "grey75",
                                   linetype = "dashed", linewidth = 0.4)
  }
  p + ggplot2::geom_ribbon(data = band, ggplot2::aes(.data$date, ymin = .data$lower,
                                                     ymax = .data$upper, fill = .data$level)) +
    ggplot2::geom_line(data = hist, ggplot2::aes(.data$date, .data$value),
                       colour = "grey20") +
    ggplot2::geom_line(data = data.frame(date = fd, value = as.numeric(object$mean)),
                       ggplot2::aes(.data$date, .data$value), colour = "#1d4f80",
                       linewidth = 0.8) +
    ggplot2::scale_fill_manual(values = fills) +
    ggplot2::labs(x = NULL, y = object$series %||% NULL, fill = "Prediction interval",
                  title = if (grepl("^classical", object$method))
                    "Forecasts from the classical model" else "Forecasts from lunarcast",
                  subtitle = paste(strwrap(sub("^[^:]*: ", "", object$method), 70),
                                   collapse = "\n")) +
    .lc_theme()
}
