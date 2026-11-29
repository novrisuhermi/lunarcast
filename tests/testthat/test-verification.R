test_that("window regressors agree with seasonal::genhol()", {
  skip_if_not_installed("seasonal")
  adha <- holiday_dates("idul_adha")
  for (w in list(c(-14, -1), c(0, 3), c(-3, 7))) {
    a <- holiday_window(adha, w, sapi)[, 1]
    b <- seasonal::genhol(adha, start = w[1], end = w[2], frequency = 12, center = "none")
    b <- window(b, start = start(sapi), end = end(sapi))
    expect_equal(as.numeric(a), as.numeric(b))
  }
})

test_that("the classical model is a regression with ARIMA errors", {
  adha <- holiday_dates("idul_adha")
  y <- window(sapi, start = c(2012, 1))
  m <- calvar_classic(y, adha, trend = "stochastic", season = "dummies")
  months <- format(seq(as.Date("2012-01-01"), by = "month", length.out = length(y)), "%Y-%m")
  X <- cbind(forecast::seasonaldummy(y), holiday = as.numeric(months %in% format(adha, "%Y-%m")))
  ord <- forecast::arimaorder(m$fit)
  refit <- stats::arima(y, order = ord[1:3], xreg = X, method = "ML")
  expect_equal(unname(coef(m$fit)), unname(coef(refit)[names(coef(m$fit))]), tolerance = 1e-3)
  expect_equal(calvar_classic(y, adha, "deterministic", "dummy")$trend, "deterministic")
  expect_equal(calvar_classic(y, adha, "linear", "dummies", design = "month")$design, "dummy")
})
