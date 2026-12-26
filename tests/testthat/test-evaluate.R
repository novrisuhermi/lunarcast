test_that("forecast_accuracy computes the usual measures", {
  a <- forecast_accuracy(c(10, 20), naive = c(12, 18))
  expect_equal(a$RMSE, 2)
  expect_equal(a$MAE, 2)
  expect_equal(a$MAPE, 15)
  expect_error(forecast_accuracy(1:3, c(1, 2, 3)))
})

test_that("rolling_origin flags holiday months and moving years", {
  hol <- holiday_dates("idul_adha")
  r <- rolling_origin(sapi, hol, list(naive = function(y, h) rep(tail(y, 1), h)),
                      first = 2022)
  expect_equal(sort(unique(r$year)), 2022:2025)
  expect_equal(r$month[r$holiday], c(7, 6, 6, 6))
  expect_equal(unique(r$moving[r$year == 2023]), TRUE)
  expect_equal(unique(r$moving[r$year == 2024]), FALSE)
  s <- rolling_summary(r)
  expect_equal(colnames(s), c("all", "holiday", "other", "moving", "stable",
                             "mean_year", "median_year"))
})

test_that("models that fail in some years are reported", {
  hol <- holiday_dates("idul_adha")
  models <- list(
    naive = function(y, h) rep(tail(y, 1), h),
    fails = function(y, h) if (end(y)[1] == 2023) stop("too bad") else rep(mean(y), h))
  expect_warning(r <- rolling_origin(sapi, hol, models, first = 2023),
                 "'fails' for 2024: too bad")
  expect_equal(unique(r$year[is.na(r$pred)]), 2024)
  expect_warning(s <- rolling_summary(r), "fails \\(2024\\)")
  expect_true(all(is.finite(s)))
  expect_error(rolling_origin(sapi, hol, models["naive"], first = 2030), "2005 to 2025")
  expect_error(rolling_origin(sapi, hol, list(long = function(y, h) rep(1, 24)), first = 2025),
               "24 forecasts for 2025 instead of 11")
  expect_error(forecast_accuracy(1:3, short = 1:2), "shorter")
})
