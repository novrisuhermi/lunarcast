fit_fixed <- function(...) {
  lunarcast(sapi, list(adha = holiday_dates("idul_adha")),
            window = c(-3, 7), effect = "two-level",
            trend = "stochastic", season = "none", ...)
}

test_that("lunarcast fits and forecasts the sapi data", {
  skip_on_cran()
  fit <- fit_fixed()
  expect_s3_class(fit, "lunarcast")
  expect_equal(nrow(fit$effects$adha), 23)
  fc <- forecast(fit, h = 12)
  expect_length(fc$mean, 12)
  expect_gt(fc$mean[6], 1.5 * fc$mean[3])     # May 2026 (Eid al-Adha) vs Feb
  expect_equal(fc$future_effects$adha$event, as.Date("2026-05-27"))
  sc <- forecast(fit, h = 12, level2 = list(adha = log(2)))
  expect_equal(sc$future_effects$adha$ratio, 2)
  eff <- holiday_effects(fit)
  expect_equal(nrow(eff), 23)
  expect_true(all(c("holiday", "type", "event", "alpha", "se", "ratio") %in% names(eff)))
  # prediction intervals, bias adjustment and methods
  expect_equal(colnames(fc$lower), c("80%", "95%"))
  expect_true(all(fc$lower[, "95%"] < fc$lower[, "80%"] & fc$upper[, "80%"] < fc$upper[, "95%"]))
  expect_true(all(forecast(fit, h = 12, biasadj = TRUE)$mean > fc$mean))
  expect_equal(dim(forecast(fit, h = 1, level = 90)$upper), c(1L, 1L))
  expect_equal(as.numeric(log(fitted(fit)) + residuals(fit)), as.numeric(log(sapi)))
  expect_equal(as.numeric(residuals(fit, "response")), as.numeric(sapi - fitted(fit)))
  # Gauss-Newton converged; linear shares need no iteration
  expect_true(fit$iterations >= 1 && fit$iterations < 8)
  lin <- fit_fixed(share = "linear")
  expect_equal(lin$iterations, 0)
  expect_true(all(lin$offset == 0))
  # level-2 rules
  loc <- forecast(fit, h = 12, level2 = "local")
  expect_equal(loc$future_effects$adha$method, "local")
  expect_gt(loc$future_effects$adha$se, 0)
  expect_error(forecast(fit, h = 12, level2 = "foo"), "level2")
  expect_error(forecast(fit, h = 12, level = 120), "level")
})

test_that("the effect of a split window is recovered on the log scale", {
  skip_on_cran()
  # occurrences in the middle of the series whose window (11 days) is split
  # between two months; the full effect triples the level
  dd <- as.Date(c("2011-06-30", "2012-08-29", "2013-10-30", "2015-01-29",
                  "2016-03-30", "2017-05-30", "2018-07-30", "2019-09-28"))
  y0 <- ts(rep(100, 108), start = c(2011, 1), frequency = 12)
  w  <- holiday_window(dd, c(-3, 7), y0)[, 1]
  set.seed(1)
  yy <- y0 * (1 + 2 * w) * exp(rnorm(108, sd = 0.01))
  fit <- lunarcast(yy, list(h = dd), window = c(-3, 7), effect = "constant",
                   trend = "none", season = "none")
  expect_equal(fit$effects$h$ratio, 3, tolerance = 0.02)
  # linear shares on the log scale cannot reproduce 1 + 2 w in split months
  lin <- lunarcast(yy, list(h = dd), window = c(-3, 7), effect = "constant",
                   trend = "none", season = "none", share = "linear")
  expect_lt(fit$fit$aicc, lin$fit$aicc)
})

test_that("the local level filter reduces to known cases", {
  a <- c(1, 2, 3, 2); s2 <- c(1, 0.5, 2, 1)
  f <- lunarcast:::.ll_filter(a, s2, 0)             # no evolution: weighted mean
  expect_equal(f$m, sum(a / s2) / sum(1 / s2))
  expect_equal(f$P, 1 / sum(1 / s2))
  expect_equal(lunarcast:::.ll_filter(a, s2, 1e8)$m, 2, tolerance = 1e-6)  # last effect
  sel <- list(method = "wmean", mse = 0.05, noise = 0.01)
  expect_equal(lunarcast:::.l2_var(a, sqrt(s2), sel, 3, 2), c(0.04, 0.08) * 0 +
                 pmax(0.04, mean(tail(s2, 3)) / 3) * 1:2)
  expect_equal(lunarcast:::.l2_var(a, sqrt(s2), list(method = "fixed"), 3, 2), c(0, 0))
})

test_that("inputs are checked", {
  hol <- list(adha = holiday_dates("idul_adha"))
  expect_error(lunarcast(sapi - 100, hol), "positive")
  expect_error(lunarcast(window(sapi, end = c(2005, 12)), hol), "three years")
  y <- sapi; y[10] <- NA
  expect_error(lunarcast(y, hol), "missing")
  expect_error(lunarcast(as.numeric(sapi), hol), "ts")
  expect_error(lunarcast(sapi, list(holiday_dates("idul_adha"))), "named list")
  expect_error(lunarcast(sapi, list(adha = c("2020-07-31", "not a date"))), "dates")
  expect_error(lunarcast(sapi, hol, effect = "twolevel"), "effect")
  expect_error(lunarcast(sapi, hol, effect = list(adha = "twolevel")), "effect")
  expect_error(lunarcast(sapi, c(hol, hol)), "same name")
  expect_error(lunarcast(sapi, hol, detect = "all"), "detect")
  expect_error(lunarcast(sapi, hol, xreg = rnorm(20)), "20 rows")
  expect_error(lunarcast(sapi, hol, xreg = data.frame(trend = rnorm(263))), "names")
  # settings for a holiday that is not in the model are reported
  expect_warning(lunarcast(sapi, hol, window = c(-3, 7), effect = list(idul_adha = "two-level",
                                                                       adha = "constant"),
                           trend = "stochastic", season = "none"), "'idul_adha'")
})

test_that("holiday dates that do not span the period give a warning", {
  skip_on_cran()
  short <- list(adha = holiday_dates("idul_adha", years = 2004:2025))
  fit <- lunarcast(sapi, short, window = c(-3, 7), effect = "constant",
                   trend = "stochastic", season = "none")
  expect_warning(forecast(fit, h = 12), "forecast period")
  expect_warning(lunarcast(sapi, list(adha = holiday_dates("idul_adha", years = 2004:2015)),
                           window = c(-3, 7), effect = "constant",
                           trend = "stochastic", season = "none"), "end on")
})

test_that("select = 'aicc' with a fixed structure runs", {
  skip_on_cran()
  fit <- fit_fixed(select = "aicc")
  expect_equal(fit$structure$season, "none")
  expect_length(forecast(fit, h = 6)$mean, 6)
})

test_that("scenarios work for constant effects and unknown names are reported", {
  hol <- list(adha = holiday_dates("idul_adha"))
  fit <- lunarcast(window(sapi, start = c(2012, 1)), hol, window = c(-3, 7),
                   effect = "constant", trend = "stochastic", season = "none")
  fc <- forecast(fit, h = 12)
  expect_length(fc$future_effects, 0)
  sc <- forecast(fit, h = 12, level2 = list(adha = log(2)))
  expect_equal(sc$future_effects$adha$ratio, 2)
  # the window of Eid al-Adha 2026 lies in May (8 of 11 days) and June
  w <- c(8, 3) / 11
  a <- fit$effects$adha$ratio
  expect_equal(as.numeric(sc$mean / fc$mean)[6:7], (1 + w) / (1 + (a - 1) * w))
  expect_equal(as.numeric(sc$mean)[-(6:7)], as.numeric(fc$mean)[-(6:7)])
  expect_equal(forecast(fit, h = 12, level2 = list(adha = fit$effects$adha$alpha))$mean, fc$mean)
  expect_warning(forecast(fit, h = 12, level2 = list(adha = "ses")), "constant")
  expect_warning(forecast(fit, h = 12, level2 = list(eid = log(2))), "'eid'")
})

test_that("short series choose the structure by AICc", {
  y <- window(sapi, start = c(2021, 12))
  expect_message(fit <- lunarcast(y, list(adha = holiday_dates("idul_adha")),
                                  window = c(-3, 7)), "too short")
  expect_equal(fit$select, "aicc")
  expect_null(fit$cv)
})

test_that("a second maximum of the likelihood does not stop the estimation", {
  skip_on_cran()
  # the fits of this model alternate between two maxima
  y   <- window(trends_id[, "ketupat"], start = c(2015, 1))
  fit <- lunarcast(y, "idul_fitri", effect = "constant",
                   window = list(idul_fitri = list(before = c(-28, -1), holiday = c(0, 3))),
                   trend = "stochastic", season = "none")
  expect_true(fit$converged)
  expect_true(is.finite(fit$fit$aicc))
})

test_that("the regression can be refitted with given ARMA coefficients", {
  skip_on_cran()
  f <- fit_fixed()$fit
  g <- lunarcast:::.refit_regression(f, f$x, f$xreg, forecast::arimaorder(f), FALSE)
  # at the maximum of the likelihood nothing changes
  expect_equal(g[c("loglik", "aic", "aicc", "bic", "sigma2")],
               f[c("loglik", "aic", "aicc", "bic", "sigma2")], tolerance = 1e-3)
  expect_equal(coef(g), coef(f), tolerance = 0.01)
  expect_equal(dimnames(vcov(g)), dimnames(vcov(f)))
  # a model for which arima() cannot improve the coefficients any more
  y   <- window(sapi, end = c(2017, 12))
  hol <- list(adha = holiday_dates("idul_adha"), fitri = holiday_dates("idul_fitri"))
  fit <- lunarcast(y, hol, window = list(adha = c(-3, 7), fitri = c(-14, 0)),
                   effect = "two-level", trend = "stochastic", season = "stochastic")
  expect_true(fit$converged)
  expect_true(is.finite(fit$fit$aicc))
})

test_that("effects that cannot be told apart are not estimated", {
  # variance inflation factors: 1 for orthogonal columns, 4/3 for a cosine of 1/2
  expect_equal(lunarcast:::.vif(diag(3)), rep(1, 3))
  expect_equal(lunarcast:::.vif(cbind(c(1, 0), c(1, sqrt(3)))), rep(4 / 3, 2))
  expect_gt(lunarcast:::.vif(cbind(1:3), cbind(1:3)), 1e6)
  # Qingming always falls in April and is the April dummy
  y <- ts(rep(1, 120), start = c(2010, 1), frequency = 12)
  X <- cbind(q = holiday_window(holiday_dates("qingming"), c(0, 0), y)[, 1],
             forecast::seasonaldummy(y))
  expect_true(lunarcast:::.aliased(X))
  expect_equal(ncol(lunarcast:::.independent(X)), 11)
  expect_identical(lunarcast:::.independent(X[, -1]), X[, -1])
  # one holiday under two names
  hol <- list(a = holiday_dates("idul_adha"), b = holiday_dates("idul_adha"))
  expect_error(lunarcast(sapi, hol, window = c(-3, 7), effect = "constant",
                         trend = "stochastic", season = "none"), "cannot be separated")
  # two windows of one holiday with an effect for every occurrence
  expect_error(lunarcast(sapi, hol["a"], effect = "two-level",
                         window = list(a = list(before = c(-14, -1), holiday = c(0, 3))),
                         trend = "stochastic", season = "none"), "constant effect")
})

test_that("an automatic effect of a split holiday stays identified", {
  skip_on_cran()
  fit <- lunarcast(china_trade[, "exports"], "chinese_new_year",
                   window = list(chinese_new_year = list(before = c(-28, -1),
                                                         holiday = c(0, 3))),
                   trend = "stochastic", season = "none")
  expect_lte(sum(unlist(fit$effect) == "two-level"), 1)
  expect_true(fit$converged)
  expect_lt(max(abs(holiday_effects(fit)$alpha)), 3)
})

test_that("the moving holidays of China include one that does not move", {
  skip_on_cran()
  y <- window(china_trade[, "exports"], start = c(2000, 1))
  fit <- lunarcast(y, country = "China", trend = "stochastic", season = "dummy")
  expect_equal(names(fit$holidays), "chinese_new_year")
  expect_true(all(is.finite(fit$detection$aicc_gain)))
  expect_gt(fit$detection$aicc_gain[1], 10)
  # as a constant effect it cannot be told apart from seasonal dummies
  expect_error(lunarcast(y, "qingming", window = c(0, 0), effect = "constant",
                         trend = "stochastic", season = "dummy"), "seasonal pattern")
})

test_that("a linear trend with seasonal differencing has no second trend", {
  fit <- lunarcast(window(AirPassengers, start = c(1954, 1)), holidays = NULL,
                   trend = "deterministic", season = "stochastic")
  expect_equal(fit$structure$D, 1)
  expect_true("trend" %in% names(coef(fit)))
  expect_false("drift" %in% names(coef(fit)))
})

test_that("a holiday can have several proportional windows", {
  skip_on_cran()
  hol <- list(adha = holiday_dates("idul_adha"))
  fit <- lunarcast(sapi, hol,
                   window = list(adha = list(before = c(-14, -1), holiday = c(0, 3))),
                   effect = "constant", trend = "stochastic", season = "none")
  expect_equal(names(fit$holidays), c("adha_before", "adha_holiday"))
  expect_equal(fit$window$adha_before, c(-14, -1))
  expect_equal(nrow(holiday_effects(fit)), 2)
  fc <- forecast(fit, h = 12)
  expect_length(fc$mean, 12)
  expect_gt(fc$mean[6], fc$mean[3])     # May 2026 contains Eid al-Adha
  expect_error(lunarcast(sapi, hol, window = list(adha = list(c(-14, -1)))),
               "must be named")
})
