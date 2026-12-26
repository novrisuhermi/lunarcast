daily_sim <- function(years = 2019:2022, effect = 0.6) {
  set.seed(3)
  d <- seq(as.Date(paste0(min(years), "-01-01")), as.Date(paste0(max(years), "-12-31")), by = "day")
  w <- holiday_window(holiday_dates("idul_fitri"), c(-7, 2), data.frame(date = d, v = 1))[, 1]
  v <- 50 * exp(0.15 * sin(2 * pi * as.numeric(format(d, "%u")) / 7) + effect * w +
                  stats::rnorm(length(d), sd = 0.05))
  data.frame(date = d, sales = v)
}

test_that("time indices are read from data frames and tsibbles", {
  d <- daily_sim(2020)
  y <- lunarcast:::.as_ts(d)
  tm <- attr(y, "lc_time")
  expect_equal(tm$unit, "day")
  expect_equal(tm$periods, 7)                   # one year is not covered twice
  expect_equal(lunarcast:::.time_label(y, 1:2), as.Date(c("2020-01-01", "2020-01-02")))
  m <- data.frame(month = seq(as.Date("2015-01-01"), by = "month", length.out = 48), v = 1:48)
  ym <- lunarcast:::.as_ts(m)
  expect_equal(c(frequency(ym), start(ym)), c(12, 2015, 1))
  h <- data.frame(time = seq(as.POSIXct("2024-01-01", tz = "UTC"), by = "hour", length.out = 72),
                  v = 1:72)
  expect_equal(attr(lunarcast:::.as_ts(h), "lc_time")$unit, "hour")
  expect_error(lunarcast:::.as_ts(d[-5, ]), "regular")
  skip_if_not_installed("tsibble")
  tb <- tsibble::as_tsibble(d, index = date)
  expect_equal(as.numeric(lunarcast:::.as_ts(tb)), d$sales)
})

test_that("window regressors follow the rules of each frequency", {
  d <- data.frame(date = seq(as.Date("2024-03-25"), as.Date("2024-04-20"), by = "day"), v = 1)
  w <- holiday_window(as.Date("2024-04-10"), c(-3, 1), d)[, 1]
  expect_equal(sum(w), 5)                     # every day inside the window counts fully
  expect_true(all(w %in% c(0, 1)))
  wk <- data.frame(date = seq(as.Date("2024-03-04"), by = "week", length.out = 8), v = 1)
  ww <- holiday_window(as.Date("2024-04-10"), c(-14, -1), wk)[, 1]
  expect_equal(max(ww), 1)                    # a week inside a 14-day window
  expect_equal(sum(ww), 2)
})

test_that("a daily holiday effect is found and forecast", {
  skip_on_cran()
  d <- daily_sim()
  fit <- lunarcast(d, holidays = c("idul_fitri", "idul_adha"))
  expect_true("idul_fitri" %in% names(fit$holidays))
  expect_false("idul_adha" %in% names(fit$holidays))
  expect_equal(fit$effects$idul_fitri$ratio, exp(0.6), tolerance = 0.15)
  fc <- forecast(fit, h = 60)
  expect_length(fc$mean, 60)
  expect_s3_class(autoplot(fc, include = 90), "ggplot")
  expect_output(print(fit), "Daily data")
})

test_that("weekly and hourly data are supported", {
  skip_on_cran()
  d <- daily_sim()
  wk <- cut(d$date, "week")
  weekly <- data.frame(date = as.Date(levels(wk)), sales = as.numeric(tapply(d$sales, wk, sum)))
  weekly <- weekly[-c(1, nrow(weekly)), ]
  fw <- lunarcast(weekly, holidays = "idul_fitri")
  expect_equal(attr(fw$y, "lc_time")$unit, "week")
  expect_true("idul_fitri" %in% names(fw$holidays))
  set.seed(1)
  h <- data.frame(time = seq(as.POSIXct("2024-03-01", tz = "UTC"), by = "hour", length.out = 336),
                  load = 100 + 20 * sin(2 * pi * (1:336) / 24) + stats::rnorm(336, sd = 3))
  fh <- lunarcast(h, holidays = NULL)
  expect_equal(fh$structure$season, "fourier")
  expect_length(forecast(fh)$mean, 168)
})

test_that("without calendar variation no holiday is kept", {
  set.seed(2)
  y <- ts(100 + 8 * sin(2 * pi * (1:180) / 12) + arima.sim(list(ar = 0.5), 180, sd = 3),
          start = c(2010, 1), frequency = 12)
  fit <- lunarcast(y, country = "Indonesia", select = "aicc")
  expect_length(fit$holidays, 0)
  expect_true(all(!fit$detection$found))
  expect_output(print(fit), "benchmark_models")
  expect_length(forecast(fit, h = 6)$mean, 6)
  expect_equal(nrow(holiday_effects(fit)), 0)
  b <- benchmark_models(y)
  expect_true(all(c("model", "RMSE", "MAE", "MAPE") %in% names(b)))
  expect_false(is.unsorted(b$RMSE))
})

test_that("series without holidays are fitted for every frequency", {
  # nothing to adjust for: the residuals are the centered series
  z <- ts(c(3, 5, 10), start = c(2020, 1), frequency = 12)
  expect_equal(lunarcast:::.adjust(z, NULL), z - 6)
  expect_equal(lunarcast:::.adjust(z, matrix(0, 3, 0)), z - 6)
  q <- lunarcast(window(UKgas, start = c(1975, 1)), holidays = NULL, select = "aicc")
  expect_length(q$holidays, 0)
  expect_output(print(q), "Quarterly data")
  expect_length(forecast(q)$mean, 8)
  skip_on_cran()
  fit <- lunarcast(window(AirPassengers, start = c(1954, 1)), holidays = NULL)
  expect_length(forecast(fit, h = 12)$mean, 12)
  expect_false(anyNA(fit$cv$RMSE))
  # all structures without any holiday regressors
  y <- window(sapi, start = c(2015, 1))
  for (tr in c("none", "deterministic", "stochastic")) {
    for (se in c("none", "fourier", "dummy", "stochastic")) {
      f <- lunarcast(y, holidays = NULL, trend = tr, season = se)
      expect_true(all(is.finite(forecast(f, h = 3)$mean)))
    }
  }
})

test_that("the dates of Easter cover series before 1950", {
  y <- ts(1:240, start = c(1920, 1), frequency = 12)
  d <- lunarcast:::.dates_for("easter", y)
  expect_equal(range(as.integer(format(d, "%Y"))), c(1919, 2050))
  expect_equal(lunarcast:::.dates_for("easter", sapi), holiday_dates("easter"))
})

test_that("country candidates", {
  expect_true(all(c("idul_fitri", "idul_adha") %in% country_holidays("Indonesia")))
  expect_equal(country_holidays("kr"), c("seollal", "chuseok"))
  expect_error(country_holidays("Atlantis"), "Supported")
  expect_true(all(c("eid_al_fitr", "chinese_new_year", "diwali") %in% lunarcast:::.global_candidates))
  expect_s3_class(country_holidays(), "data.frame")
})
