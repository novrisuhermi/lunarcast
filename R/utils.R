.mat <- function(x) {
  matrix(as.numeric(x), nrow = NROW(x), dimnames = list(NULL, colnames(x)))
}
.trans <- function(y, lambda) if (is.null(lambda)) y else BoxCox(y, lambda)
.inv   <- function(z, lambda) if (is.null(lambda)) z else InvBoxCox(z, lambda)
.is_log <- function(lambda) !is.null(lambda) && lambda == 0
.const <- function(fit) any(c("intercept", "drift") %in% names(coef(fit)))
.sord  <- function(ord) if (length(ord) > 3) ord[4:6] else c(0, 0, 0)
`%||%` <- function(a, b) if (is.null(a)) b else a

# Expand a per-holiday setting into a named list
.per <- function(x, nm, default) {
  out <- setNames(rep(list(default), length(nm)), nm)
  if (is.list(x)) {
    k <- intersect(names(x), nm)
    out[k] <- x[k]
  } else {
    out[] <- list(x)
  }
  out
}

# Calendar component on the transformed scale and its derivative with respect
# to the effect. With share = "level" (log scale): if the full effect is
# exp(a) and a share w of the window falls in a period, the level of that
# period rises by 1 + (exp(a) - 1) w, so the component is
#   g(a, w) = log(1 + (exp(a) - 1) w),  dg/da = exp(a) w / (1 + (exp(a) - 1) w),
# equal to a * w when w is 0 or 1. Otherwise g(a, w) = a * w.
# W has one column per effect; returns the matrices G (values) and D
# (derivatives).
.cal_g <- function(W, alpha, share = "level") {
  alpha <- rep_len(as.numeric(alpha), ncol(W))
  G <- D <- W
  for (j in seq_len(ncol(W))) {
    a <- alpha[j]
    w <- W[, j]
    if (!is.finite(a)) a <- 0
    if (share == "level" && abs(a) > 1e-8) {
      den    <- 1 + expm1(a) * w
      G[, j] <- log(den)
      D[, j] <- exp(a) * w / den
    } else {
      G[, j] <- a * w
      D[, j] <- w
    }
  }
  list(G = G, D = D)
}

# Starting values for refitting a model: its ARMA coefficients; the regression
# coefficients (NA) are started by least squares
.arma_start <- function(fit) {
  b <- coef(fit)
  b[!grepl("^s?(ar|ma)[0-9]+$", names(b))] <- NA
  b
}

# Refit the regression part of a model to the series r and the regressors X with
# the ARMA coefficients of `fit`. The information criteria, the variance and the
# covariance matrix are those of a model in which all coefficients are estimated.
.refit_regression <- function(fit, r, X, ord, const) {
  b <- .arma_start(fit)
  f <- tryCatch(suppressWarnings(
    Arima(r, order = ord[1:3], seasonal = .sord(ord), xreg = X, include.constant = const,
          method = "ML", fixed = b, transform.pars = FALSE)), error = function(e) NULL)
  if (is.null(f) || !is.finite(f$loglik) || !identical(names(coef(f)), names(b))) return(NULL)
  k <- sum(fit$mask) + 1
  m <- length(r) - ord[[2]] - .sord(ord)[[2]] * frequency(r)
  f$sigma2 <- sum(f$residuals^2) / (m - k + 1)
  f$aic    <- -2 * f$loglik + 2 * k
  f$aicc   <- f$aic + 2 * k * (m / (m - k - 1) - 1)
  f$bic    <- f$aic + k * (log(m) - 2)
  V <- vcov(fit)
  V[rownames(f$var.coef), colnames(f$var.coef)] <- f$var.coef
  f$var.coef <- V
  f$mask <- fit$mask
  f
}

# Do some regressors depend linearly on the others or on the constant? For
# example, the dummy of a holiday that always falls in April is the April dummy
# of the seasonal pattern. auto.arima() rejects such regressors, and Arima()
# returns arbitrary coefficients.
.aliased <- function(X) !is.null(X) && ncol(X) > 0 && qr(cbind(1, X))$rank <= ncol(X)

# The same regressors without the dependent columns, which gives the same fit
.independent <- function(X) {
  if (!.aliased(X)) return(X)
  q <- qr(cbind(1, X))                 # dependent columns are moved to the end
  X[, sort(q$pivot[seq_len(q$rank)])[-1] - 1, drop = FALSE]
}

# Variance inflation factors: the factor by which the variance of every
# coefficient of X grows because of the other columns of X and Z (Inf if a
# coefficient is not identified)
.vif <- function(X, Z = NULL) {
  len <- colSums(X^2)
  if (!is.null(Z) && ncol(Z)) X <- qr.resid(qr(Z), X)
  S <- crossprod(X) / sqrt(outer(len, len))
  tryCatch(diag(solve(S, tol = 1e-12)), error = function(e) rep(Inf, ncol(X)))
}

# Occurrence date from a column name "holiday_YYYYMMDD"
.col_date <- function(cols) as.Date(sub(".*_", "", cols), format = "%Y%m%d")

# Largest modulus of the inverse roots of the polynomial 1 + c[1] z + ... +
# c[p] z^p, i.e. of the eigenvalues of its companion matrix (0 for a constant
# polynomial; trailing zero coefficients are dropped).
.inv_root_max <- function(cf) {
  p <- length(cf)
  while (p > 0 && abs(cf[p]) < 1e-10) p <- p - 1
  if (p == 0) return(0)
  if (p == 1) return(abs(cf[1]))
  comp <- rbind(-cf[seq_len(p)], cbind(diag(p - 1), 0))
  max(Mod(eigen(comp, only.values = TRUE)$values))
}

# TRUE if the ARMA part of a fitted model is stationary and invertible: the
# inverse roots of the AR polynomial 1 - phi_1 z - ... and of the MA
# polynomial 1 + theta_1 z + ... lie inside the unit circle, with a small
# margin (the roots lie outside a circle of radius `tol`).
.arma_ok <- function(fit, tol = 1.001) {
  max(.inv_root_max(-fit$model$phi), .inv_root_max(fit$model$theta)) < 1 / tol
}

# ---- input checks ----------------------------------------------------------

.check_y <- function(y, lambda = NULL, na_ok = FALSE) {
  if (!stats::is.ts(y) || is.matrix(y) || !is.numeric(y))
    stop("`y` must be a univariate time series: a monthly or quarterly ts, or a ",
         "tsibble or data frame with a date or time column.", call. = FALSE)
  if (.is_hf(y)) {
    if (length(y) < 30)
      stop("`y` must have at least 30 observations.", call. = FALSE)
  } else {
    if (!frequency(y) %in% c(4, 12))
      stop("A ts `y` must be monthly or quarterly. For weekly, daily or ",
           "sub-daily data use a tsibble or a data frame with a date or time ",
           "column.", call. = FALSE)
    if (length(y) < 3 * frequency(y))
      stop("`y` must cover at least three years.", call. = FALSE)
  }
  if (!na_ok && anyNA(y))
    stop("`y` contains missing values, which are not supported.", call. = FALSE)
  if (.is_log(lambda) && any(y <= 0, na.rm = TRUE))
    stop("`y` must be positive when `lambda = 0` (log scale). Use ",
         "`lambda = NULL` for additive effects or add a constant to `y`.",
         call. = FALSE)
  invisible(TRUE)
}

# Dates of one holiday: sorted, unique, no missing values
.check_dates <- function(dates, name = "dates") {
  d <- tryCatch(as.Date(dates), error = function(e) NULL)
  if (is.null(d) || !length(d) || anyNA(d))
    stop(sprintf("`%s` must be a vector of dates without missing values.", name),
         call. = FALSE)
  sort(unique(d))
}

# Settings of single holidays (a value for all or a named list): unknown names
# are reported, since such a setting would have no effect, and unknown values
# are an error. `parent` holds the names of the holidays, named by their parts
# if a holiday has several windows.
.check_setting <- function(x, arg, parent, values = NULL) {
  if (is.list(x)) {
    if (length(x) && (is.null(names(x)) || any(names(x) == "")))
      stop(sprintf("`%s` must be a single value or a list named by holiday.", arg),
           call. = FALSE)
    known <- unique(c(parent, names(parent)))
    bad   <- setdiff(names(x), known)
    if (length(bad))
      warning(sprintf("`%s` has a setting for %s, which is not a holiday of this model (%s).",
                      arg, paste0("'", bad, "'", collapse = ", "),
                      if (length(known)) paste(known, collapse = ", ") else "none"),
              call. = FALSE)
  }
  if (!is.null(values) &&
      !all(vapply(if (is.list(x)) x else list(x), function(v)
        is.character(v) && length(v) == 1 && v %in% values, logical(1))))
    stop(sprintf("`%s` must be one of %s, or a list of these named by holiday.", arg,
                 paste0("\"", values, "\"", collapse = ", ")), call. = FALSE)
  invisible(TRUE)
}

# The effects of the chosen specification must be identified: two holidays, or
# two windows of one holiday, that always fall in the same months do not have
# separate effects
.check_separable <- function(cb, eff, xin) {
  for (nm in names(cb$cols)) {
    own <- colnames(cb$X) %in% cb$cols[[nm]]
    if (!any(own) || (all(own) && is.null(xin))) next
    v <- .vif(cb$X[, own, drop = FALSE], cbind(cb$X[, !own, drop = FALSE], xin))
    if (max(v) > 1e6)
      stop("The effect of '", nm, "' cannot be separated from the other regressors, ",
           "because they cover the same periods",
           if (eff[[nm]] == "two-level") " in some years. Give one of them a constant effect."
           else ". Leave one of them out.", call. = FALSE)
    if (eff[[nm]] == "two-level" && max(v) > 10)
      warning("The effects of single occurrences of '", nm, "' are hard to separate from ",
              "the other regressors, which cover almost the same periods in some years; ",
              "a constant effect for one of them is safer.", call. = FALSE)
  }
  invisible(TRUE)
}

# First day of period i of a monthly or quarterly series (i may exceed
# length(y))
.period_start <- function(y, i) {
  f <- frequency(y)
  s <- start(y)
  k <- s[1] * f + s[2] - 1 + (i - 1)
  as.Date(sprintf("%04d-%02d-01", k %/% f, (k %% f) * (12 / f) + 1))
}

# Warn when the dates of a holiday do not span the sample (h = 0) or the
# sample and the forecast period: the occurrences outside the dates would be
# left out silently.
.check_coverage <- function(holidays, y, h = 0) {
  t0 <- as.Date(floor(.time_at(y, 1) + 1e-9), origin = "1970-01-01")
  t1 <- as.Date(ceiling(.time_at(y, length(y) + h + 1) - 1e-9) - 1, origin = "1970-01-01")
  for (nm in names(holidays)) {
    d <- holidays[[nm]]
    if (length(d) < 2) next
    gap <- stats::median(as.numeric(diff(d)))
    if (as.numeric(min(d) - t0) > gap)
      warning(sprintf(paste("The dates of '%s' start on %s, after the start of",
                            "the series (%s); earlier occurrences are not modeled."),
                      nm, format(min(d)), format(t0)), call. = FALSE)
    if (as.numeric(t1 - max(d)) > gap)
      warning(sprintf(paste("The dates of '%s' end on %s, before the end of the",
                            "%s (%s); later occurrences are not included."),
                      nm, format(max(d)), if (h > 0) "forecast period" else "series",
                      format(t1)), call. = FALSE)
  }
  invisible(TRUE)
}

# A tsibble, or a data frame with one Date or POSIXct column and one numeric
# column, is converted: monthly and quarterly data to a ts on the calendar;
# weekly, daily and sub-daily data with .series_from_times()
.as_ts <- function(y) {
  if (inherits(y, "tbl_ts")) {
    if (!requireNamespace("tsibble", quietly = TRUE))
      stop("Package 'tsibble' is needed to use a tsibble.", call. = FALSE)
    if (length(tsibble::key_vars(y)))
      stop("`y` must hold a single series; filter the tsibble to one key first.",
           call. = FALSE)
    mv <- tsibble::measured_vars(y)
    if (length(mv) != 1)
      stop("`y` must have one measured variable; select it first, for example ",
           "with dplyr::select().", call. = FALSE)
    idx <- y[[tsibble::index_var(y)]]
    val <- as.numeric(y[[mv]])
    if (inherits(idx, "yearmonth") || inherits(idx, "yearquarter")) {
      f <- if (inherits(idx, "yearmonth")) 12 else 4
      o <- order(idx)
      d <- as.Date(idx[o])
      k <- as.integer(format(d, "%Y")) * 12 + as.integer(format(d, "%m")) - 1
      if (any(diff(k) != 12 / f))
        stop("`y` must be regular without gaps (see tsibble::fill_gaps()).",
             call. = FALSE)
      return(stats::ts(val[o], start = c(k[1] %/% 12, (k[1] %% 12) %/% (12 / f) + 1),
                       frequency = f))
    }
    if (inherits(idx, "yearweek")) idx <- as.Date(idx)
    return(.series_from_times(idx, val))
  }
  if (is.data.frame(y)) {
    tcol <- names(y)[vapply(y, function(v) inherits(v, c("Date", "POSIXt")), logical(1))]
    vcol <- setdiff(names(y)[vapply(y, is.numeric, logical(1))], tcol)
    if (length(tcol) != 1 || length(vcol) != 1)
      stop("A data frame `y` must have one Date or date-time column and one ",
           "numeric column.", call. = FALSE)
    return(.series_from_times(y[[tcol]], y[[vcol]]))
  }
  y
}

# First day of every period of a monthly or quarterly ts
.ts_dates <- function(y) .time_label(y, seq_along(y))
