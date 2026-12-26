#' Automatic two-level calendar variation model
#'
#' Fits a regression with ARIMA errors in which moving holidays enter through
#' window regressors and may have a different effect at every occurrence, and
#' selects the whole specification automatically.
#'
#' @section Model:
#' On the log scale (`lambda = 0`), with \eqn{z_t = \log y_t},
#' \deqn{z_t = \sum_h \sum_j \alpha_{hj}\,\tilde w_{hj,t} +
#'   \mathbf{x}_t^\top \boldsymbol\beta + N_t,}
#' where \eqn{w_{hj,t}} is the share of the window
#' \eqn{[D_{hj} + a_h, D_{hj} + b_h]} around occurrence \eqn{j} of holiday
#' \eqn{h} that falls in period \eqn{t}, mapped to the log scale by
#' \eqn{\tilde w = \log\{1 + (e^{\alpha} - 1) w\} / \alpha}; \eqn{\mathbf{x}_t}
#' holds the trend, seasonal and outlier regressors and \eqn{N_t} is an ARIMA
#' process. With a *constant* effect \eqn{\alpha_{hj} = \alpha_h}; with a
#' *two-level* effect every occurrence has its own \eqn{\alpha_{hj}} (level 1)
#' and the effect of the next occurrence is forecast from the sequence of past
#' effects (level 2), in the spirit of the two-level calendar variation models
#' of Suhartono, Lee and Prastyo (2015). See
#' `vignette("theory", package = "lunarcast")`.
#'
#' @section Estimation:
#' With `share = "level"` the model is nonlinear in the effects, because the
#' mapped shares \eqn{\tilde w} depend on \eqn{\alpha}. It is estimated by
#' Gauss-Newton iterations: the calendar component
#' \eqn{g(\alpha, w) = \log\{1 + (e^{\alpha} - 1) w\}} is linearized around the
#' current effects, the linearized model is fitted as a regression with ARIMA
#' errors, and the steps are repeated until the effects no longer change. The
#' estimates are therefore maximum likelihood estimates of the model above,
#' and their standard errors take the mapping into account. A warning is given
#' if the steps do not settle. An occurrence at
#' the edge of the sample of which at most half of the window is observed
#' shares the effect of the nearest estimated occurrence.
#'
#' @section Data frequency:
#' Monthly and quarterly data can be a `ts`. Weekly, daily and sub-daily data
#' (hourly, minutes or any regular step) must be a tsibble, or a data frame
#' with one `Date` or `POSIXct` column and one numeric column, so that the
#' holidays can be placed in time. The rules: (1) a window regressor is the
#' share of the window in a period, relative to the window for monthly and
#' quarterly data (Bell and Hillmer, 1983) and relative to the shorter of the
#' window and the period for weekly and finer data, so that a day or an hour
#' inside the window gets the whole effect; (2) the seasonality of monthly
#' and quarterly data is none, Fourier terms, dummies or seasonal ARMA errors,
#' chosen by cross-validation; for weekly and finer data it is Fourier terms
#' for the periods of one day, one week and one year (those covered at least
#' twice), with harmonics chosen by AICc; (3) the holidays of weekly and
#' finer data are selected given a preliminary seasonal structure. The
#' article "Frequencies, automatic detection and fallbacks" on the package
#' website gives the details.
#'
#' @section Automatic specification:
#' (1) a preliminary trend type by KPSS tests; (2) constant versus two-level
#' effect and (3) the window of every holiday by AICc on a grid
#' (coordinate-wise, linear window shares, non-seasonal ARIMA errors). A
#' two-level effect is considered only if the effect of every occurrence can be
#' told apart from the other regressors (variance inflation factors of at most
#' 10), which is not the case, for example, when two holidays with two-level
#' effects fall in the same month of one year. A holiday that always falls in
#' the same month (or quarter) of the series has a constant effect;
#' (3b) which holidays have an effect at all: a holiday whose effect is
#' chosen automatically is kept only if it lowers the AICc by `detect`;
#' (4) optionally outliers outside two-level holiday periods; (5) the trend
#' and seasonal structure: the trend type follows KPSS tests (a deterministic
#' trend is considered only if they indicate trend stationarity) and the
#' seasonality is chosen by calendar-aware cross-validation with a
#' one-standard-error rule (`select = "cv"`), or by AICc
#' (`select = "aicc"`, and for series of less than five years, which are too
#' short for cross-validation); (6) the final ARIMA order by [forecast::auto.arima()]
#' (for stochastic seasonality the seasonal order comes from a small grid);
#' (7) the level-2 rule by one-step-ahead cross-validation on the sequence of
#' occurrence effects.
#'
#' @param y The series, without missing values and positive when
#'   `lambda = 0`: a monthly or quarterly `ts` covering at least three years,
#'   or a tsibble or data frame with a date or time column for monthly,
#'   weekly, daily or sub-daily data (see the section on data frequency).
#' @param holidays The holidays to consider. `"auto"` (default) lets
#'   lunarcast find them: it tries the moving holidays of `country` (see
#'   [country_holidays()]) or, without a country, one holiday of every
#'   calendar in [holiday_catalog()] (Islamic dates of the Umm al-Qura
#'   calendar), and keeps those with an effect. Alternatively a character
#'   vector of names from [holiday_catalog()], or a named list of `Date`
#'   vectors, e.g. `list(adha = holiday_dates("idul_adha"))`. The dates should cover the
#'   series and the period to be forecast; a warning is given otherwise.
#' @param country Country whose moving holidays are the candidates when
#'   `holidays = "auto"`, for example `"Indonesia"`, `"China"` or `"KR"`.
#'   Giving the country is recommended: it uses the official dates where the
#'   package has them (such as the Indonesian dates of Eid) and tries fewer
#'   candidates.
#' @param detect Minimum decrease of the AICc for a holiday whose effect is
#'   chosen automatically to be kept (default 10, which guards against
#'   effects found by chance in the search over windows). The decrease is
#'   computed with a fixed seasonal pattern in both models. Holidays that do not reach
#'   it are reported as not found; with `Inf` every holiday is kept. When no
#'   holiday is found the model has no holiday regressors, and
#'   [benchmark_models()] compares it with standard models.
#' @param effect `"auto"`, `"constant"` or `"two-level"`, or a named list.
#' @param window `"auto"` or `c(pre, post)` in days, or a named list with one
#'   entry per holiday. An entry may itself be a named list of several
#'   windows, e.g. `list(adha = list(before = c(-14, -1), holiday = c(0, 3)))`
#'   for the days before the holiday and the holiday itself; the holiday is
#'   then split into parts (`adha_before`, `adha_holiday`) with one
#'   proportional window regressor and one effect each. Settings in `effect`
#'   and `level2` given for `adha` apply to every part. In monthly and quarterly
#'   data usually only one part can have a two-level effect, since the parts
#'   often fall in the same month.
#' @param grid List with candidate `pre` and `post` offsets (days, >= 0). The
#'   default suits monthly data; for daily data a finer grid, for example
#'   `list(pre = 0:14, post = 0:7)`, finds the window more precisely.
#' @param level2 Rule that forecasts the effect of the next occurrence:
#'   `"auto"` (default, the best of the next five by cross-validation),
#'   `"mean"`, `"wmean"` (precision-weighted mean), `"rw"`, `"ses"`, `"holt"`
#'   (damped), `"local"` (local level model for the effects that accounts for
#'   their standard errors) or a fixed log effect, or a named list.
#' @param k Number of recent occurrences used by `"mean"` and `"wmean"`.
#' @param lambda Box-Cox parameter; `0` (default) gives multiplicative effects,
#'   `NULL` none.
#' @param share `"level"` maps window shares to the log scale (only for
#'   `lambda = 0`); `"linear"` uses them as they are.
#' @param trend `"auto"` (default): KPSS tests decide whether the series is
#'   trend-stationary; a deterministic trend is a candidate only if they do,
#'   a stochastic trend (differencing) always. `"cv"` compares deterministic
#'   and stochastic trends by cross-validation. `"none"`, `"deterministic"`
#'   or `"stochastic"` fix the trend.
#' @param season `"auto"`, `"none"`, `"dummy"`, `"fourier"` or `"stochastic"`.
#' @param select `"cv"` compares the candidate structures (the trends allowed
#'   by `trend`, each with no, Fourier, dummy or stochastic seasonality) by
#'   one-year-ahead forecasts from `cv_years` origins one year apart at the
#'   end of the sample; `"aicc"` chooses the trend by KPSS tests and the
#'   seasonality by AICc.
#' @param cv_years Number of forecast origins for `select = "cv"` (fewer if the
#'   series is short: the first origin needs four years of data).
#' @param cv_rule `"1se"` (default) takes the simplest structure whose
#'   CV-RMSE is within one standard error (across forecast origins) of the
#'   smallest; `"min"` takes the structure with the smallest CV-RMSE.
#' @param outliers If `TRUE`, additive outliers, level shifts and temporary
#'   changes are detected outside the periods of two-level holidays.
#' @param cval Critical |t| value for outliers.
#' @param xreg Optional extra regressors (a vector, matrix or data frame) with
#'   at least `length(y)` rows. To forecast `h` periods it needs `length(y) + h`
#'   rows: those beyond `length(y)` hold the future values.
#' @param min_events Minimum number of occurrences for a two-level effect.
#' @param ... Passed to [forecast::auto.arima()].
#' @return An object of class `"lunarcast"`: a list with, among others, the
#'   fitted regression with ARIMA errors of the last Gauss-Newton step (`fit`),
#'   the selected windows (`window`), effect types (`effect`) and structure
#'   (`structure`), the occurrence effects (`effects`, see
#'   [holiday_effects()]), the level-2 rules (`level2`), the
#'   cross-validation table (`cv`) and whether the estimation converged
#'   (`converged`). Methods: `print()`, `summary()`, `plot()` (the same figure as
#'   [autoplot()][autoplot.lunarcast]), [forecast()][forecast.lunarcast],
#'   [coef()][coef.lunarcast], [fitted()][fitted.lunarcast],
#'   [residuals()][residuals.lunarcast] and [tidy()][tidy.lunarcast].
#' @references
#' Bell, W. R. and Hillmer, S. C. (1983). Modeling time series with calendar
#' variation. *Journal of the American Statistical Association*, 78(383),
#' 526-534. \doi{10.1080/01621459.1983.10478005}
#'
#' Hyndman, R. J. and Khandakar, Y. (2008). Automatic time series forecasting:
#' the forecast package for R. *Journal of Statistical Software*, 27(3), 1-22.
#' \doi{10.18637/jss.v027.i03}
#'
#' Suhartono, Lee, M. H. and Prastyo, D. D. (2015). Two levels ARIMAX and
#' regression models for forecasting time series data with calendar variation
#' effects. *AIP Conference Proceedings*, 1691, 050026.
#' \doi{10.1063/1.4937108}
#' @seealso [forecast.lunarcast()], [holiday_effects()], [calvar_classic()]
#'   for the classical model and [rolling_origin()] for evaluation.
#' @examples
#' y   <- window(sapi, start = c(2012, 1))
#' hol <- list(adha = holiday_dates("idul_adha"))
#' # a fixed window and structure keep the example fast
#' fit <- lunarcast(y, hol, window = c(-3, 7), effect = "two-level",
#'                  trend = "stochastic", season = "none")
#' fit
#' plot(fit)
#' forecast(fit, h = 12)
#' \donttest{
#' # fully automatic specification with two holidays (about a minute)
#' hol2 <- list(adha  = holiday_dates("idul_adha"),
#'              fitri = holiday_dates("idul_fitri"))
#' auto <- lunarcast(sapi, hol2)
#' auto
#' # proportional windows before the holiday and for the holiday itself
#' split <- lunarcast(sapi, hol,
#'                    window = list(adha = list(before = c(-14, -1),
#'                                              holiday = c(0, 3))),
#'                    trend = "stochastic", season = "none")
#' holiday_effects(split)
#' }
#' @export
lunarcast <- function(y, holidays = "auto", country = NULL, effect = "auto",
                      window = "auto", detect = 10,
                   grid = list(pre = c(0, 3, 7, 14, 28), post = c(0, 3, 7, 14)),
                   level2 = "auto", k = 3, lambda = 0,
                   share = c("level", "linear"),
                   trend = c("auto", "cv", "none", "deterministic", "stochastic"),
                   season = c("auto", "none", "dummy", "fourier", "stochastic"),
                   select = c("cv", "aicc"), cv_years = 5,
                   cv_rule = c("1se", "min"),
                   outliers = FALSE, cval = 3.5,
                   xreg = NULL, min_events = 6, ...) {
  share  <- match.arg(share)
  trend  <- match.arg(trend)
  season <- match.arg(season)
  select <- match.arg(select)
  cv_rule <- match.arg(cv_rule)
  series <- deparse1(substitute(y))
  y <- .as_ts(y)
  .check_y(y, lambda)
  if (!is.numeric(detect) || length(detect) != 1 || is.na(detect))
    stop("`detect` must be a number; `Inf` keeps every holiday.", call. = FALSE)
  hf <- .is_hf(y)
  if (hf) select <- "aicc"          # cross-validation is for monthly and quarterly data
  candidates <- NULL
  if (is.character(holidays)) {
    if (identical(holidays, "auto")) {
      holidays   <- if (is.null(country)) .global_candidates else country_holidays(country)
      candidates <- if (is.null(country)) "one holiday of every calendar" else
        paste("the moving holidays of", country)
    }
    holidays <- stats::setNames(lapply(holidays, .dates_for, y = y),
                                ifelse(holidays == "imlek", "chinese_new_year", holidays))
  }
  if (is.null(holidays)) holidays <- stats::setNames(list(), character(0))
  if (inherits(holidays, "Date")) holidays <- list(holiday = holidays)
  if (!is.list(holidays) || (length(holidays) &&
                             (is.null(names(holidays)) || any(names(holidays) == ""))))
    stop("`holidays` must be \"auto\", holiday names or a named list of Date vectors.")
  if (anyDuplicated(names(holidays)))
    stop("Two holidays have the same name.", call. = FALSE)
  holidays <- Map(.check_dates, holidays, names(holidays))
  parts <- .split_windows(holidays, window, effect, level2)$parent
  .check_setting(effect, "effect", parts, c("auto", "constant", "two-level"))
  .check_setting(window, "window", parts)
  .check_setting(level2, "level2", parts)
  # holidays with no occurrence in the sample cannot be estimated
  none <- names(holidays)[vapply(names(holidays), function(nm)
    all(.obs_frac(holidays[[nm]], c(-28, 14), y) == 0), logical(1))]
  if (length(none)) {
    message("No occurrence in the sample, left out: ", paste(none, collapse = ", "))
    holidays <- holidays[setdiff(names(holidays), none)]
  }
  .check_coverage(holidays, y)
  sp <- .split_windows(holidays, window, effect, level2)
  holidays <- sp$holidays; window <- sp$window
  effect <- sp$effect; level2 <- sp$level2
  hn <- names(holidays)
  parent <- sp$parent[hn]
  if (!.is_log(lambda)) share <- "linear"
  n <- length(y)
  z <- .trans(y, lambda)
  xin <- NULL
  if (!is.null(xreg)) {
    xreg <- .mat(as.matrix(xreg))
    if (nrow(xreg) < n)
      stop(sprintf("`xreg` has %d rows, but `y` has %d observations.", nrow(xreg), n),
           call. = FALSE)
    if (is.null(colnames(xreg))) colnames(xreg) <- paste0("x", seq_len(ncol(xreg)))
    if (anyDuplicated(colnames(xreg)) ||
        any(colnames(xreg) %in% c(hn, "trend", "drift", "intercept")))
      stop("The columns of `xreg` must have different names, other than those of the ",
           "holidays and \"trend\", \"drift\" and \"intercept\".", call. = FALSE)
    xin <- xreg[seq_len(n), , drop = FALSE]
    if (anyNA(xin)) stop("`xreg` contains missing values.", call. = FALSE)
  }
  effect <- .per(effect, hn, "auto")
  window <- .per(window, hn, "auto")
  level2 <- .per(level2, hn, "auto")
  win  <- lapply(window, function(w) if (identical(w, "auto")) c(0, 0) else w)
  eff  <- lapply(effect, function(e) if (identical(e, "auto")) "constant" else e)
  calX <- function(win, eff) .cal_fit_X(holidays, win, eff, y)

  # weekly and finer data: the holidays are selected with a preliminary
  # seasonal structure (Fourier terms with up to three harmonics per period),
  # since day-of-week and time-of-day cycles dominate such data
  periods <- if (hf) .lc_time(y)$periods else NULL
  Xs0 <- if (hf) .fourier_X(periods, vapply(periods, function(p) min(3, floor((p - 1) / 2)),
                                            numeric(1)), n) else NULL
  meth <- if (hf) .sel_method(z) else "ML"

  # (1) preliminary trend, given dummy windows and constant effects
  st <- .select_trend(z, cbind(calX(win, eff)$X, xin, Xs0),
                      if (trend == "cv") "auto" else trend)
  Xt <- .struct_X(st, y)
  if (any(unlist(effect) == "auto") || any(unlist(window) == "auto") || outliers) {
    base <- auto.arima(z, xreg = .independent(cbind(calX(win, eff)$X, Xt, Xs0, xin)),
                       d = st$d, seasonal = FALSE, ...)
    ord <- arimaorder(base)
    cst <- .const(base)
    # monthly and quarterly data that are clearly seasonal (seasonal dummies
    # lower the AICc by 10 or more) keep seasonal dummies while the holidays
    # are selected, so that a holiday cannot stand in for the seasonal pattern
    if (!hf) {
      Xsd0 <- .mat(seasonaldummy(y))
      pre2 <- tryCatch(auto.arima(z, xreg = .independent(cbind(calX(win, eff)$X, Xt,
                                                               Xsd0, xin)),
                                  d = st$d, seasonal = FALSE, ...), error = function(e) NULL)
      if (!is.null(pre2) && is.finite(pre2$aicc) && pre2$aicc < base$aicc - 10) {
        Xs0 <- Xsd0
        ord <- arimaorder(pre2)
        cst <- .const(pre2)
      }
    }
  }
  crit_k <- function(keep, win, eff) .aicc_any(
    z, ord[1:3], cbind(if (length(keep)) .cal_fit_X(holidays[keep], win[keep],
                                                     eff[keep], y)$X, Xt, Xs0, xin),
    cst, meth)
  crit <- function(win, eff) crit_k(names(holidays), win, eff)
  # the same for a new window or type of effect of holiday `nm`, but only if its
  # effects can be told apart from the other regressors: effects of single
  # occurrences whose variance is inflated more than tenfold are not considered,
  # since two of them in the same month could take any values with the right sum
  crit_new <- function(nm, win, eff) {
    cb  <- calX(win, eff)
    own <- colnames(cb$X) %in% cb$cols[[nm]]
    v   <- .vif(cb$X[, own, drop = FALSE], cbind(cb$X[, !own, drop = FALSE], Xt, Xs0, xin))
    if (max(v) > if (eff[[nm]] == "two-level") 10 else 1e6) return(NA_real_)
    .aicc_any(z, ord[1:3], cbind(cb$X, Xt, Xs0, xin), cst, meth)
  }
  # detection compares models with and without a holiday given a fixed
  # seasonal pattern (seasonal dummies; Fourier terms for weekly and finer
  # data), so that a holiday cannot stand in for ordinary seasonality
  Xsd <- if (hf || !is.null(Xs0)) NULL else .mat(seasonaldummy(y))
  crit_det <- function(keep) .aicc_any(
    z, ord_d[1:3], cbind(if (length(keep)) .cal_fit_X(holidays[keep], win[keep],
                                                       eff[keep], y)$X, Xt, Xs0, Xsd, xin),
    cst_d, meth)

  # (2) constant vs two-level effect; of several windows of one holiday the one
  # that lowers the AICc most comes first. A holiday that always falls in the
  # same month or quarter stays constant: with an effect for every occurrence it
  # would stand in for a seasonal pattern that changes
  moves <- function(nm) hf || !.aliased(cbind(
    rowSums(.cal_block(holidays[[nm]], c(0, 0), y, nm)), .mat(seasonaldummy(y))))
  for (h in unique(parent)) {
    open <- hn[parent == h & vapply(effect, identical, logical(1), "auto")]
    open <- open[vapply(open, function(nm) moves(nm) &&
      sum(.obs_frac(holidays[[nm]], win[[nm]], y) > 0.5) >= min_events, logical(1))]
    best <- if (length(open)) crit(win, eff)
    while (length(open)) {
      a <- vapply(open, function(nm) {
        e2 <- eff
        e2[[nm]] <- "two-level"
        crit_new(nm, win, e2)
      }, numeric(1))
      b <- which.min(a)
      if (!length(b) || !isTRUE(a[[b]] < best)) break
      eff[[open[b]]] <- "two-level"
      best <- a[[b]]
      open <- open[-b]
    }
  }

  # (3) window of every holiday (coordinate-wise grid search)
  wtab <- list()
  for (nm in hn) if (identical(window[[nm]], "auto")) {
    g <- expand.grid(pre = -grid$pre, post = grid$post)
    g$AICc <- vapply(seq_len(nrow(g)), function(i) {
      w2 <- win
      w2[[nm]] <- c(g$pre[i], g$post[i])
      crit_new(nm, w2, eff)
    }, numeric(1))
    b <- which.min(g$AICc)
    if (length(b)) win[[nm]] <- c(g$pre[b], g$post[b])
    wtab[[nm]] <- g[order(g$AICc), ]
  }
  # (3b) detection: keep a holiday whose effect was chosen automatically only
  # if it lowers the AICc by at least `detect`; the weakest is dropped first
  detection <- data.frame(holiday = hn, effect = as.character(unlist(eff[hn])),
                          automatic = vapply(effect[hn], identical, logical(1), "auto"),
                          aicc_gain = rep(NA_real_, length(hn)),
                          found = rep(TRUE, length(hn)), stringsAsFactors = FALSE)
  keep <- hn
  if (is.finite(detect) && any(detection$automatic)) {
    # ARMA order of the comparison, chosen with the seasonal pattern included
    pre_d <- tryCatch(auto.arima(z, xreg = .independent(cbind(calX(win, eff)$X, Xt,
                                                              Xs0, Xsd, xin)),
                                 d = st$d, seasonal = FALSE, ...), error = function(e) NULL)
    ord_d <- if (is.null(pre_d)) ord else arimaorder(pre_d)
    cst_d <- if (is.null(pre_d)) cst else .const(pre_d)
  }
  if (is.finite(detect) && any(detection$automatic)) repeat {
    cand <- intersect(hn[detection$automatic], keep)
    if (!length(cand)) break
    full  <- crit_det(keep)
    gains <- vapply(cand, function(nm) crit_det(setdiff(keep, nm)) - full, numeric(1))
    detection$aicc_gain[match(cand, hn)] <- gains
    g <- ifelse(is.finite(gains), gains, -Inf)
    if (min(g) >= detect) break
    worst <- cand[which.min(g)]
    keep  <- setdiff(keep, worst)
    detection$found[hn == worst] <- FALSE
  }
  if (length(keep) < length(hn)) {
    holidays <- holidays[keep]; win <- win[keep]; eff <- eff[keep]
    level2 <- level2[keep]; window <- window[keep]; effect <- effect[keep]
    hn <- keep
  }
  cb <- calX(win, eff)
  .check_separable(cb, eff, xin)

  # (4) outliers outside the periods of two-level occurrences
  oinfo <- NULL
  if (outliers) {
    tl   <- unlist(cb$cols[unlist(eff) == "two-level"], use.names = FALSE)
    prot <- if (length(tl)) rowSums(cb$X[, tl, drop = FALSE] > 0) > 0
            else rep(FALSE, n)
    oinfo <- .detect_outliers(z, cbind(cb$X, Xt, Xs0, xin), ord[1:3], cst, prot, cval)
  }
  Xo <- .outlier_X(oinfo, n)

  # (5) trend and seasonal structure
  spec <- list(y = y, holidays = holidays, win = win, eff = eff, xreg = xreg,
               lambda = lambda, share = share, k = k, level2 = level2,
               outliers = oinfo)
  cvtab <- NULL
  if (hf) {
    st <- .select_season_hf(z, cbind(cb$X, Xt, xin, Xo), st, season, periods, ...)
  } else if (select == "aicc") {
    st <- .select_season(z, cbind(cb$X, Xt, xin, Xo), st, season, ...)
  } else {
    trends <- switch(trend,
      auto = unique(c(st$trend, "stochastic")),   # deterministic only if KPSS
      cv   = c("deterministic", "stochastic"),    # supports trend stationarity
      st$trend)
    cands <- .structure_candidates(z, cbind(cb$X, xin, Xo), trends, season, ...)
    # the first forecast origin needs four years of data
    if (length(cands) > 1 && n >= 5 * frequency(y))
      cvtab <- .cv_structure(y, cands, spec, cv_years)
    if (length(cands) < 2) {
      st <- if (length(cands)) cands[[1]] else NULL
    } else if (!is.null(cvtab) && any(is.finite(cvtab$RMSE))) {
      st <- cands[[.cv_pick(cvtab, cv_rule)]]
    } else {
      message("The series is too short for cross-validation; the seasonality is ",
              "chosen by AICc.")
      select <- "aicc"
      cvtab  <- NULL
      st <- .select_season(z, cbind(cb$X, Xt, xin, Xo), st, season, ...)
    }
  }

  if (is.null(st) || .aliased(cbind(cb$X, .struct_X(st, y), xin)))
    stop("The seasonal pattern cannot be separated from the effect of a holiday that ",
         "always falls in the same periods. Leave the holiday out or use ",
         "`season = \"none\"`.", call. = FALSE)

  # (6)-(7) final fit (ML), occurrence effects and level-2 rules
  obj <- do.call(.fit_spec, c(spec, list(st = st, search = TRUE,
                                          method = if (hf && n > 3000) "CSS-ML" else "ML"),
                              list(...)))
  if (!obj$converged)
    warning("The estimation of the holiday effects did not converge. Check ",
            "holiday_effects() for implausible values; a constant effect or a shorter ",
            "window is easier to estimate.", call. = FALSE)
  obj$series <- series
  obj$detection <- detection
  obj$detect <- detect
  obj$candidates <- candidates
  obj$window_aicc <- wtab
  obj$cv <- cvtab
  obj$select <- if (select == "aicc") "aicc" else
    if (is.null(cvtab)) "fixed" else paste0("cv, ", cv_rule)
  obj
}

# Fit with every choice fixed (calendar, structure, outliers); `search = TRUE`
# re-selects the non-seasonal ARIMA order with auto.arima.
#
# With share = "level" the calendar component g(alpha, w) is nonlinear in the
# effects (see .cal_g). Gauss-Newton: around the current effects a,
#   g(alpha, w) ~ g(a, w) + D (alpha - a),  D = dg/dalpha at a,
# so regressing z - {g(a, w) - D a} on D (and the other regressors) with ARIMA
# errors gives the next effects. Starting from a = 0 the first step is the fit
# with linear shares. At convergence the estimates are maximum likelihood
# estimates and the covariance matrix of the last step is their covariance.
.fit_spec <- function(y, holidays, win, eff, st, xreg = NULL, lambda = 0,
                      share = "level", k = 3, level2 = NULL, outliers = NULL,
                      method = "ML", search = FALSE, maxit = 8, tol = 1e-4, ...) {
  if (is.null(level2)) level2 <- .per("auto", names(holidays), "auto")
  n   <- length(y)
  z   <- .trans(y, lambda)
  xin <- if (is.null(xreg)) NULL else xreg[seq_len(n), , drop = FALSE]
  cb  <- .cal_fit_X(holidays, win, eff, y)
  cc  <- colnames(cb$X)
  Xo  <- cbind(.struct_X(st, y), xin, .outlier_X(outliers, n))
  arma <- function(r, X, ord, sord, cst, init = NULL) {
    # try the requested method first; a fit that fails or is not stationary
    # and invertible is re-estimated with full maximum likelihood, also without
    # the transformation of the AR coefficients ("ML raw"), which is more
    # reliable close to the maximum and therefore used with starting values
    best <- NULL
    for (m in unique(c(method, "CSS-ML", "ML", "ML raw", "CSS"))) {
      fit <- tryCatch(suppressWarnings(Arima(r, order = ord, seasonal = sord,
                                             xreg = X, include.constant = cst,
                                             method = sub(" raw", "", m), init = init,
                                             transform.pars = is.null(init) && m != "ML raw")),
                      error = function(e) NULL)
      if (is.null(fit)) next
      if (.arma_ok(fit)) return(fit)
      if (is.null(best)) best <- fit
    }
    if (is.null(best)) stop("ARIMA estimation failed.")
    best
  }
  lin <- function(a) {
    if (!length(cc)) return(list(X = Xo, offset = numeric(n)))
    cg <- .cal_g(cb$X, a, share)
    list(X = cbind(cg$D, Xo), offset = rowSums(cg$G) - as.numeric(cg$D %*% a))
  }
  a   <- setNames(numeric(length(cc)), cc)
  cur <- lin(a)
  fit <- if (search && st$season != "stochastic")
    auto.arima(z, xreg = cur$X, d = st$d, seasonal = FALSE, ...)
  else arma(z, cur$X, st$order,
            if (st$season == "stochastic") st$sord else c(0, 0, 0), st$const)
  iter <- 0L
  converged <- TRUE
  if (share == "level" && length(cc)) {
    ord  <- arimaorder(fit)
    cst  <- .const(fit)
    # one step from the state s = (effects a, regressors cur, fit)
    step <- function(s) {
      d <- coef(s$fit)[cc] - s$a
      d[!is.finite(d)] <- 0
      d
    }
    move <- function(s, init = NULL, keep_arma = FALSE) {
      a     <- s$a + pmax(pmin(step(s), 1), -1)  # at most one log unit per step
      cur   <- lin(a)
      r     <- z - cur$offset
      refit <- function(init) tryCatch(arma(r, cur$X, ord[1:3], .sord(ord), cst, init),
                                       error = function(e) NULL)
      ml    <- function(f) !is.null(f) && is.finite(f$aicc)
      fit   <- if (keep_arma) .refit_regression(s$fit, r, cur$X, ord, cst) else refit(init)
      # if the likelihood cannot be maximized, arma() falls back on conditional
      # least squares with other estimates; start from the last fit instead
      if (ml(s$fit) && !ml(fit) && !keep_arma) {
        fit <- refit(.arma_start(s$fit))
        if (!ml(fit)) return(NULL)
      }
      if (is.null(fit)) NULL else list(a = a, cur = cur, fit = fit)
    }
    settled <- function(s) max(abs(step(s))) < tol
    s <- old <- list(a = a, cur = cur, fit = fit)
    while (iter < maxit && !settled(s) && !is.null(nxt <- move(s))) {
      old  <- s
      s    <- nxt
      iter <- iter + 1L
    }
    # Without convergence the fits usually alternate between two local maxima
    # of the likelihood. The final fit then continues from the better one, and
    # every fit starts at the ARMA coefficients of the previous one. If the
    # likelihood of a large model is too flat even for that, its ARMA
    # coefficients are kept and only the effects are iterated.
    if (search && !settled(s)) {
      if (isTRUE(old$fit$loglik > s$fit$loglik)) s <- old
      for (keep in c(FALSE, TRUE)) {
        last <- iter + if (n > 3000) 5 else 25
        while (iter < last && !settled(s) &&
               !is.null(nxt <- move(s, .arma_start(s$fit), keep))) {
          s    <- nxt
          iter <- iter + 1L
        }
      }
    }
    converged <- max(abs(step(s))) < 0.01      # one percent of an effect
    cur <- s$cur
    fit <- s$fit
  }
  # without regressors: predict() would look for the variable named in the call
  if (is.null(cur$X)) fit$call$xreg <- NULL
  v  <- diag(vcov(fit))
  se <- sqrt(ifelse(is.finite(v) & v > 0, v, NA_real_))
  effects <- l2 <- list()
  for (nm in names(holidays)) {
    cn <- cb$cols[[nm]]
    e  <- data.frame(
      event = if (eff[[nm]] == "two-level") .col_date(cn) else as.Date(NA),
      alpha = unname(coef(fit)[cn]), se = unname(se[cn]))
    if (.is_log(lambda)) e$ratio <- exp(e$alpha)
    effects[[nm]] <- e
    if (eff[[nm]] == "two-level")
      l2[[nm]] <- .level2_select(e$alpha, e$se, level2[[nm]], k)
  }
  structure(list(fit = fit, y = y, X = cur$X, offset = cur$offset,
                 iterations = iter, converged = converged,
                 holidays = holidays, effect = eff,
                 window = win, structure = st, effects = effects, level2 = l2,
                 cols = cb$cols, k = k, lambda = lambda, share = share,
                 xreg = xreg, outliers = outliers), class = "lunarcast")
}

#' @export
print.lunarcast <- function(x, ...) {
  st  <- x$structure
  det <- x$detection
  auto <- !is.null(det) && any(det$automatic)
  cat("lunarcast: automatic calendar variation model\n")
  cat(.describe_data(x$y), "\n", sep = "")
  if (!is.null(x$candidates)) cat("Candidates: ", x$candidates, "\n", sep = "")
  cat("\n")
  cat(if (auto) "Calendar effects found automatically" else "Calendar effects",
      if (auto && is.finite(x$detect %||% Inf))
        sprintf(" (kept when they lower the AICc by %g or more)", x$detect), ":\n", sep = "")
  if (!length(x$holidays))
    cat("  none. No candidate holiday improves the model, so it has no holiday\n",
        "  regressors (trend, seasonality and ARIMA errors only). For a series\n",
        "  without calendar variation, compare standard models with benchmark_models().\n",
        sep = "")
  for (nm in names(x$holidays)) {
    g <- if (!is.null(det)) det$aicc_gain[det$holiday == nm] else NA
    cat(sprintf("  %-17s %-9s window %s; %s%s\n", nm, x$effect[[nm]],
                .fmt_win(x$window[[nm]]), .effect_text(x, nm),
                if (length(g) && is.finite(g)) sprintf("; AICc gain %.1f", g) else ""))
  }
  if (auto && any(!det$found)) {
    nf <- det[!det$found, ]
    cat("  not found: ", paste0(nf$holiday, " (AICc gain ",
                                format(round(nf$aicc_gain, 1)), ")", collapse = ", "),
        "\n", sep = "")
  }
  sel <- switch(sub(",.*", "", x$select %||% ""),
                cv = if (grepl("1se", x$select)) "cross-validation, one-standard-error rule"
                     else "cross-validation",
                aicc = "AICc", fixed = "the user", x$select)
  cat("\nTrend and seasonality: ", .st_label(st), " (chosen by ", sel, ")\n", sep = "")
  cat("Errors: ", .arima_text(x$fit), " (regression with ARIMA errors), AICc = ",
      format(round(x$fit$aicc, 1)), "\n", sep = "")
  if (!is.null(x$outliers) && nrow(x$outliers))
    cat("Outliers:", paste0(x$outliers$name, " (t = ",
                            format(x$outliers$tstat, digits = 2), ")",
                            collapse = ", "), "\n")
  if (!is.null(x$cv)) {
    cv <- x$cv[order(x$cv$RMSE), c("structure", "RMSE", "SE")]
    cat("\nCross-validated RMSE of the candidate structures:\n")
    print(cv, digits = 3, row.names = FALSE)
  }
  for (nm in names(x$holidays)) if (x$effect[[nm]] == "two-level") {
    cat("\nEffect of every occurrence of ", nm, "; the next effect is forecast by the ",
        .l2_label(x$level2[[nm]]$method, x$k), ":\n", sep = "")
    print(x$effects[[nm]], digits = 3, row.names = FALSE)
  }
  invisible(x)
}

.effect_text <- function(x, nm) {
  e  <- x$effects[[nm]]
  lg <- "ratio" %in% names(e)
  f  <- function(a) if (lg) sprintf("x%.2f", exp(a)) else format(signif(a, 3))
  if (x$effect[[nm]] == "constant") {
    return(if (lg) sprintf("effect %s (%+.0f%%)", f(e$alpha), 100 * (exp(e$alpha) - 1))
           else paste("effect", f(e$alpha)))
  }
  nxt <- .l2_forecast(e$alpha, e$se, x$level2[[nm]], x$k, 1)
  sprintf("effects %s to %s, next %s", f(min(e$alpha)), f(max(e$alpha)), f(nxt))
}

#' @export
plot.lunarcast <- function(x, holiday = NULL, ...) {
  p <- autoplot(x, holiday = holiday, ...)
  print(p)
  invisible(p)
}


#' Holiday effects of a fitted model
#'
#' Collects the estimated holiday effects of a [lunarcast()] fit in one data
#' frame: one row per occurrence for two-level effects and one row per
#' holiday for constant effects.
#'
#' @param object A `lunarcast` object.
#' @return A data frame with columns `holiday`, `type` (`"two-level"` or
#'   `"constant"`), `event` (occurrence date), `alpha` (effect on the
#'   transformed scale), `se` and, when `lambda = 0`, `ratio` (multiplicative
#'   effect \eqn{e^{\alpha}}).
#' @examples
#' y   <- window(sapi, start = c(2012, 1))
#' fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
#'                  window = c(-3, 7), effect = "two-level",
#'                  trend = "stochastic", season = "none")
#' head(holiday_effects(fit))
#' @export
holiday_effects <- function(object) {
  if (!inherits(object, "lunarcast")) stop("`object` must be a lunarcast fit.")
  if (!length(object$effects)) {
    out <- data.frame(holiday = character(), type = character(),
                      event = as.Date(character()), alpha = numeric(), se = numeric())
    if (.is_log(object$lambda)) out$ratio <- numeric()
    return(out)
  }
  out <- lapply(names(object$effects), function(nm)
    data.frame(holiday = nm, type = object$effect[[nm]], object$effects[[nm]]))
  do.call(rbind, out)
}
