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
