#' Moving-holiday window regressors
#'
#' Computes, for every period of a series, the share of
#' each holiday window `[date + window[1], date + window[2]]` (in days) that
#' falls in that period:
#' \deqn{w_{j,t} = |W_j \cap P_t| / |W_j|,}
#' where \eqn{W_j} is the window around occurrence \eqn{j} and \eqn{P_t} the
#' set of days of period \eqn{t}.
#' For monthly and quarterly data the share is relative to the length of the
#' window (Bell and Hillmer, 1983); for weekly and finer data it is relative
#' to the shorter of the window and the period, so that a day or an hour
#' inside the window gets the value 1.
#'
#' @param dates `Date` vector of holiday occurrences (sorted and without
#'   duplicates on return).
#' @param window Numeric `c(pre, post)` in days relative to each date, e.g.
#'   `c(-3, 7)` for three days before to seven days after. `c(0, 0)`
#'   reproduces the usual dummy for the period containing the holiday.
#' @param y The series that defines the periods: a monthly or quarterly `ts`,
#'   or a tsibble or data frame with a date or time column for weekly, daily
#'   or sub-daily data.
#' @param h Number of future periods to append.
#' @param per_event If `TRUE`, one column per occurrence; otherwise their sum
#'   (one column named `holiday`).
#' @return A `ts` matrix with `length(y) + h` rows.
#' @examples
#' w <- holiday_window(holiday_dates("idul_adha"), c(-3, 7), sapi)
#' # Eid al-Adha on 31 July 2020: most of the window falls in August
#' window(w, start = c(2020, 6), end = c(2020, 9))
#' @export
holiday_window <- function(dates, window = c(0, 0), y, h = 0, per_event = FALSE) {
  y <- .as_ts(y)
  if (!stats::is.ts(y)) stop("`y` must be a ts object, a tsibble or a data frame.",
                             call. = FALSE)
  f <- frequency(y)
  if (!.is_hf(y) && !f %in% c(4, 12))
    stop("A ts `y` must be monthly or quarterly; give weekly, daily or sub-daily ",
         "data as a tsibble or a data frame with a date or time column.", call. = FALSE)
  if (!(is.numeric(window) && length(window) == 2 && !anyNA(window) &&
        window[1] <= window[2]))
    stop("`window` must be c(a, b) with a <= b (days relative to the holiday).",
         call. = FALSE)
  dates <- .check_dates(dates)
  n <- length(y) + h
  if (.is_hf(y)) {
    # weekly and finer data: the share of the window in a period, relative to
    # the shorter of the window and the period (a period covered by the window,
    # or containing all of it, gets the full effect)
    tm  <- .lc_time(y)
    st0 <- .time_at(y, seq_len(n))
    en0 <- st0 + tm$step
    den <- min(window[2] - window[1] + 1, tm$step)
    X <- vapply(seq_along(dates), function(j) {
      a <- as.numeric(dates[j]) + window[1]
      b <- as.numeric(dates[j]) + window[2] + 1
      pmax(0, pmin(en0, b) - pmax(st0, a)) / den
    }, numeric(n))
    X <- matrix(X, nrow = n,
                dimnames = list(NULL, paste0("event_", format(dates, "%Y-%m-%d"))))
    if (!per_event) X <- matrix(rowSums(X), ncol = 1, dimnames = list(NULL, "holiday"))
    return(X)
  }
  s <- start(y)
  X <- vapply(seq_along(dates), function(j) {
    d   <- seq(dates[j] + window[1], dates[j] + window[2], by = "day")
    lt  <- as.POSIXlt(d)
    pos <- (lt$year + 1900 - s[1]) * f + (lt$mon %/% (12 / f) + 1 - s[2]) + 1
    tabulate(pos[pos >= 1 & pos <= n], nbins = n) / length(d)
  }, numeric(n))
  X <- matrix(X, nrow = n,
              dimnames = list(NULL, paste0("event_", format(dates, "%Y-%m-%d"))))
  if (!per_event) X <- matrix(rowSums(X), ncol = 1, dimnames = list(NULL, "holiday"))
  ts(X, start = s, frequency = f)
}

# Occurrence columns named "holiday_YYYYMMDD"
.cal_block <- function(dates, win, y, nm, h = 0) {
  W <- .mat(holiday_window(dates, win, y, h = h, per_event = TRUE))
  colnames(W) <- paste0(nm, "_", format(dates, "%Y%m%d"))
  W
}

# In-sample calendar regressors: one column per occurrence that is more than
# half observed (two-level effect) or a single column (constant effect). The
# in-sample part of an occurrence at the edge of the sample that is at most
# half observed cannot carry an effect of its own; it shares the effect of the
# nearest estimated occurrence, so that its days are not left unexplained.
.cal_fit_X <- function(holidays, win, eff, y) {
  blocks <- lapply(names(holidays), function(nm) {
    W <- .cal_block(holidays[[nm]], win[[nm]], y, nm)
    if (eff[[nm]] != "two-level")
      return(matrix(rowSums(W), ncol = 1, dimnames = list(NULL, nm)))
    cs   <- if (.is_hf(y)) .obs_frac(holidays[[nm]], win[[nm]], y) else colSums(W)
    keep <- cs > 0.5
    Wk   <- W[, keep, drop = FALSE]
    if (any(keep)) for (j in which(cs > 0 & !keep)) {
      i <- which.min(abs(as.numeric(holidays[[nm]][keep] - holidays[[nm]][j])))
      Wk[, i] <- Wk[, i] + W[, j]
    }
    Wk
  })
  list(X = do.call(cbind, blocks),
       cols = setNames(lapply(blocks, colnames), names(holidays)))
}

# Several windows for one holiday, e.g.
#   window = list(adha = list(before = c(-14, -1), holiday = c(0, 3)))
# split the holiday into parts ("adha_before", "adha_holiday") with the same
# dates, one window each; per-holiday settings in `effect` and `level2` given
# for "adha" apply to every part unless a part is named explicitly. `parent`
# gives the holiday of every part.
.split_windows <- function(holidays, window, effect, level2) {
  same <- setNames(names(holidays), names(holidays))
  if (!is.list(window)) return(list(holidays = holidays, window = window, effect = effect,
                                    level2 = level2, parent = same))
  multi <- names(window)[vapply(window, function(w) is.list(w), logical(1))]
  multi <- intersect(multi, names(holidays))
  if (!length(multi)) return(list(holidays = holidays, window = window, effect = effect,
                                  level2 = level2, parent = same))
  spread <- function(x, nm, parts) {
    if (!is.list(x) || is.null(x[[nm]])) return(x)
    for (p in parts) if (is.null(x[[p]])) x[[p]] <- x[[nm]]
    x[[nm]] <- NULL
    x
  }
  h2 <- list(); w2 <- window[setdiff(names(window), multi)]; parent <- character(0)
  for (nm in names(holidays)) {
    if (!nm %in% multi) { h2[[nm]] <- holidays[[nm]]; parent[nm] <- nm; next }
    wl <- window[[nm]]
    if (is.null(names(wl)) || any(names(wl) == ""))
      stop("Several windows for one holiday must be named, e.g. list(before = c(-14, -1), holiday = c(0, 3)).")
    parts <- paste0(nm, "_", names(wl))
    for (i in seq_along(wl)) {
      w <- wl[[i]]
      if (!(is.numeric(w) && length(w) == 2 && w[1] <= w[2]))
        stop("Each window of a split holiday must be c(a, b) with a <= b (days).")
      h2[[parts[i]]] <- holidays[[nm]]
      w2[[parts[i]]] <- w
      parent[parts[i]] <- nm
    }
    effect <- spread(effect, nm, parts)
    level2 <- spread(level2, nm, parts)
  }
  list(holidays = h2, window = w2, effect = effect, level2 = level2, parent = parent)
}
