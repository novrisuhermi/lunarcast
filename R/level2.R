# Level 2: rules that forecast the effect of the next occurrences from the
# sequence of estimated effects a (with standard errors se).
.l2_methods <- c("mean", "wmean", "rw", "ses", "holt")   # candidates of "auto"
.l2_all     <- c(.l2_methods, "local")

# Local level model for the effects with known measurement variances:
#   a_j = mu_j + e_j,  e_j ~ N(0, se_j^2)   (level 1: estimation error)
#   mu_j = mu_{j-1} + eta_j,  eta_j ~ N(0, q)   (level 2: evolution)
# Kalman filter started at the first effect; returns the filtered level, its
# variance and the log-likelihood.
.ll_filter <- function(a, s2, q) {
  m <- a[1]
  P <- s2[1]
  ll <- 0
  for (j in seq_along(a)[-1]) {
    P  <- P + q
    Fj <- P + s2[j]
    v  <- a[j] - m
    ll <- ll - 0.5 * (log(Fj) + v^2 / Fj)
    K  <- P / Fj
    m  <- m + K * v
    P  <- (1 - K) * P
  }
  list(m = m, P = P, loglik = ll)
}

# Maximum likelihood estimate of the evolution variance q
.ll_fit <- function(a, se) {
  if (length(a) < 3) return(NULL)
  s2 <- se^2
  s2[!is.finite(s2)] <- if (any(is.finite(s2))) mean(s2[is.finite(s2)]) else var(a) / 2
  s2 <- pmax(s2, 1e-10)
  up <- log(max(var(diff(a)), 1e-8)) + 2
  op <- stats::optimize(function(lq) -.ll_filter(a, s2, exp(lq))$loglik,
                        c(log(1e-10), up))
  q  <- exp(op$minimum)
  c(.ll_filter(a, s2, q), q = q)
}

# Forecast the effects of the next m occurrences from past effects a
.l2_path <- function(a, se, method, k, m = 1) {
  switch(method,
    mean  = rep(mean(tail(a, k)), m),
    wmean = {                                   # precision-weighted mean
      w <- 1 / tail(se, k)^2
      ok <- is.finite(w)
      rep(if (any(ok)) sum(w[ok] * tail(a, k)[ok]) / sum(w[ok])
          else mean(tail(a, k)), m)
    },
    rw    = rep(tail(a, 1), m),
    ses   = as.numeric(ses(a, h = m)$mean),
    holt  = as.numeric(holt(a, h = m, damped = TRUE)$mean),
    local = {
      f <- .ll_fit(a, se)
      rep(if (is.null(f)) mean(tail(a, k)) else f$m, m)
    },
    stop("Unknown level-2 rule: ", method, call. = FALSE))
}

# One-step-ahead errors over the last n_test occurrences
.l2_errors <- function(a, se, methods, k, n_test = 8, n_min = 5) {
  J <- length(a)
  if (J <= n_min) return(NULL)
  js <- seq(max(n_min + 1, J - n_test + 1), J)
  E <- vapply(methods, function(m) vapply(js, function(j) tryCatch(
    suppressWarnings(a[j] - .l2_path(a[seq_len(j - 1)], se[seq_len(j - 1)], m, k)),
    error = function(e) NA_real_), numeric(1)), numeric(length(js)))
  structure(matrix(E, nrow = length(js), dimnames = list(NULL, methods)), js = js)
}

# Choose the level-2 rule by one-step-ahead cross-validation on the effect
# sequence; a numeric `method` fixes the future effect (scenario). `mse` is
# the mean squared error of predicting the estimated effects; `noise` is the
# mean squared standard error of the predicted effects, the part of `mse` that
# is estimation error of the target and not uncertainty about the effect.
.level2_select <- function(a, se, method, k) {
  if (is.numeric(method))
    return(list(method = "fixed", value = method, mse = 0, noise = 0, cv = NULL))
  if (!is.character(method) || !all(method %in% c("auto", .l2_all)))
    stop("`level2` must be \"auto\", one of ",
         paste0("\"", .l2_all, "\"", collapse = ", "), " or a number.",
         call. = FALSE)
  methods  <- if (identical(method, "auto")) .l2_methods else method
  fallback <- list(method = if (length(methods) == 1) methods else "mean",
                   mse = if (length(a) > 1) var(a) else NA_real_, noise = 0,
                   cv = NULL)
  E <- .l2_errors(a, se, methods, k)
  if (is.null(E)) return(fallback)
  js <- attr(E, "js")
  ok <- colSums(!is.na(E)) >= 3
  if (!any(ok)) return(fallback)
  keep <- complete.cases(E[, ok, drop = FALSE])
  E  <- E[keep, ok, drop = FALSE]
  cv <- colMeans(E^2)
  best <- names(cv)[which.min(cv)]
  s2 <- se[js[keep]]^2
  s2 <- s2[is.finite(s2)]
  list(method = best, mse = cv[[best]], noise = if (length(s2)) mean(s2) else 0,
       cv = cv)
}

.l2_forecast <- function(a, se, sel, k, m) {
  if (sel$method == "fixed") return(rep(sel$value, m))
  tryCatch(suppressWarnings(.l2_path(a, se, sel$method, k, m)),
           error = function(e) rep(mean(tail(a, k)), m))
}

# Variance of the error in the effect of the i-th new occurrence, i = 1..m.
# "local": from the local level model. Other rules: the cross-validated mean
# squared error of the rule minus the estimation noise of the predicted
# effects (not below the variance of a mean of k estimated effects), growing
# linearly with the occurrence index. A fixed effect (scenario) has none.
.l2_var <- function(a, se, sel, k, m) {
  if (sel$method == "fixed") return(numeric(m))
  if (sel$method == "local") {
    f <- .ll_fit(a, se)
    if (!is.null(f)) return(f$P + seq_len(m) * f$q)
  }
  s2 <- tail(se, k)^2
  s2 <- s2[is.finite(s2)]
  lo <- if (length(s2)) mean(s2) / length(s2) else 0
  v1 <- max((sel$mse %||% NA_real_) - (sel$noise %||% 0), lo, na.rm = TRUE)
  if (!is.finite(v1)) v1 <- 0
  v1 * seq_len(m)
}

.l2_label <- function(method, k = 3) {
  switch(method,
    mean  = sprintf("mean of the last %d effects", k),
    wmean = sprintf("precision-weighted mean of the last %d effects", k),
    rw    = "last effect (random walk)",
    ses   = "simple exponential smoothing of the effects",
    holt  = "damped trend of the effects (Holt)",
    local = "local level model of the effects",
    fixed = "value fixed by the user",
    method)
}
