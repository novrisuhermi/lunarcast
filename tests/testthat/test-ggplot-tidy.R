fit_small <- function() {
  y <- window(sapi, start = c(2012, 1))
  lunarcast(y, list(adha = holiday_dates("idul_adha")), window = c(-3, 7),
            effect = "two-level", trend = "stochastic", season = "none")
}

test_that("autoplot returns ggplot objects", {
  fit <- fit_small()
  expect_s3_class(autoplot(fit), "ggplot")
  fc <- forecast(fit, h = 12)
  expect_s3_class(fc, c("lunarcast_forecast", "forecast"))
  expect_s3_class(autoplot(fc, include = 24), "ggplot")
  m <- calvar_classic(window(sapi, start = c(2012, 1)), holiday_dates("idul_adha"),
                      "stochastic", "dummy")
  fm <- forecast(m, h = 12)
  expect_s3_class(fm, "lunarcast_forecast")
  expect_s3_class(autoplot(fm), "ggplot")
  const <- lunarcast(window(sapi, start = c(2012, 1)),
                     list(adha = holiday_dates("idul_adha")), window = c(-3, 7),
                     effect = "constant", trend = "stochastic", season = "none")
  # a constant effect is drawn for every occurrence and the next one
  p <- autoplot(const)
  expect_s3_class(p, "ggplot")
  expect_equal(nrow(p$data), 15)
  expect_length(unique(round(p$data$value, 10)), 1)
  expect_error(autoplot(const, holiday = "easter"), "no effect of")
})

test_that("tidy, glance and augment describe the fit", {
  fit <- fit_small()
  td <- tidy(fit, conf.int = TRUE)
  hol <- td[td$component == "holiday", ]
  expect_equal(nrow(hol), nrow(holiday_effects(fit)))
  expect_equal(hol$estimate, holiday_effects(fit)$alpha)
  expect_equal(hol$event, holiday_effects(fit)$event)
  expect_true(all(td$conf.low < td$estimate & td$estimate < td$conf.high, na.rm = TRUE))
  gl <- glance(fit)
  expect_equal(nrow(gl), 1)
  expect_equal(gl$AICc, fit$fit$aicc)
  au <- augment(fit)
  expect_equal(nrow(au), length(fit$y))
  expect_equal(au$.observed - au$.fitted, au$.resid)
  expect_s3_class(au$date, "Date")
  m <- calvar_classic(window(sapi, start = c(2012, 1)), holiday_dates("idul_adha"),
                      "stochastic", "dummy")
  expect_equal(tidy(m)$term[tidy(m)$component == "holiday"], "holiday")
  expect_equal(nrow(augment(m)), length(m$y))
})

test_that("the usual extractor functions work", {
  fit <- fit_small()
  expect_equal(coef(fit), coef(fit$fit))
  expect_equal(dim(vcov(fit)), rep(length(coef(fit)), 2))
  expect_equal(AIC(fit), fit$fit$aic)
  expect_equal(BIC(fit), fit$fit$bic)
  expect_equal(nobs(fit), length(fit$y) - 1)         # one difference
  expect_output(print(summary(fit)), "Coefficients")
  m <- calvar_classic(window(sapi, start = c(2012, 1)), holiday_dates("idul_adha"),
                      "stochastic", "dummies")
  expect_equal(AIC(m), m$fit$aic)
  expect_true("holiday" %in% names(coef(m)))
  expect_output(print(summary(m)), "log-likelihood")
})

test_that("Fourier terms with a period such as 365.25 are seasonal terms", {
  X  <- lunarcast:::.fourier_X(c(7, 365.25), c(1, 1), 800)
  z  <- ts(as.numeric(X %*% c(1, 2, 3, 4)) + sin(seq_len(800)))
  f  <- forecast::Arima(z, order = c(0, 0, 0), xreg = X)
  td <- lunarcast:::.coef_table(f, character(0), FALSE, 0.95)
  expect_equal(td$component[td$term %in% colnames(X)], rep("seasonal", 4))
})

test_that("a tsibble gives the same model as a ts", {
  skip_if_not_installed("tsibble")
  y <- window(sapi, start = c(2012, 1))
  hol <- list(adha = holiday_dates("idul_adha"))
  a <- lunarcast(y, hol, window = c(-3, 7), effect = "two-level",
                 trend = "stochastic", season = "none")
  b <- lunarcast(tsibble::as_tsibble(y), hol, window = c(-3, 7),
                 effect = "two-level", trend = "stochastic", season = "none")
  expect_equal(holiday_effects(a), holiday_effects(b))
  tb <- tsibble::as_tsibble(y)[-5, ]
  expect_error(lunarcast(tb, hol), "gaps")
})
