y <- ts(1:36, start = c(2020, 1), frequency = 12)
d <- as.Date(c("2020-07-31", "2021-07-20", "2022-07-10"))

test_that("window c(0, 0) reproduces the monthly dummy", {
  expect_equal(which(holiday_window(d, c(0, 0), y) == 1), c(7, 19, 31))
})

test_that("a fully observed window sums to one and splits by days", {
  W <- holiday_window(d[1], c(-3, 7), y, per_event = TRUE)
  expect_equal(sum(W), 1)
  expect_equal(round(as.numeric(W[7:8]), 3), c(0.364, 0.636))
})

test_that("future periods and quarterly series work", {
  expect_equal(nrow(holiday_window(d, c(0, 0), y, h = 12)), 48)
  yq <- ts(1:12, start = c(2020, 1), frequency = 4)
  expect_equal(which(holiday_window(d, c(0, 0), yq) == 1), c(3, 7, 11))
})

test_that("the log-scale calendar component keeps 0 and 1 and is monotone", {
  W <- matrix(c(0, 0.25, 0.5, 1), ncol = 1)
  g <- lunarcast:::.cal_g(W, log(3))
  expect_equal(g$G[c(1, 4), 1], c(0, log(3)))
  expect_true(all(diff(g$G[, 1]) > 0))
  # a quarter of a window that triples the level raises it by 1 + 2 * 0.25
  expect_equal(exp(g$G[2, 1]), 1.5)
  # the derivative agrees with a numerical derivative
  h <- 1e-6
  num <- (lunarcast:::.cal_g(W, log(3) + h)$G - lunarcast:::.cal_g(W, log(3) - h)$G) / (2 * h)
  expect_equal(g$D, num, tolerance = 1e-6)
  # linear shares and a zero effect
  expect_equal(lunarcast:::.cal_g(W, 0.7, "linear")$G[, 1], 0.7 * W[, 1])
  expect_equal(lunarcast:::.cal_g(W, 0)$D, W)
})

test_that("invalid windows, dates and series are rejected", {
  expect_error(holiday_window(d, c(3, -3), y), "a <= b")
  expect_error(holiday_window(c(d, NA), c(0, 0), y), "dates")
  expect_error(holiday_window(d, c(0, 0), 1:36), "ts")
})

test_that("an occurrence at the edge of the sample shares the nearest effect", {
  # the window of the last occurrence (28 December to 7 January) is 4/11 observed
  dd <- as.Date(c("2020-07-31", "2021-07-20", "2022-07-10", "2022-12-31"))
  cb <- lunarcast:::.cal_fit_X(list(h = dd), list(h = c(-3, 7)),
                               list(h = "two-level"), y)
  expect_equal(ncol(cb$X), 3)
  expect_equal(unname(cb$X[36, 3]), 4 / 11)      # December 2022, tied to July 2022
  expect_equal(unname(colSums(cb$X)), c(1, 1, 1 + 4 / 11))
})

test_that("the root check accepts stationary and rejects explosive ARMA parts", {
  ok <- function(phi, theta) lunarcast:::.arma_ok(list(model = list(phi = phi, theta = theta)))
  expect_true(ok(numeric(0), numeric(0)))
  expect_true(ok(c(0.5, 0.3), c(0.4, 0)))
  expect_false(ok(1.01, numeric(0)))
  expect_false(ok(c(0.5, 0.6), numeric(0)))      # AR(2) with a root inside the unit circle
  expect_false(ok(numeric(0), -1))               # unit MA root
  expect_true(ok(c(rep(0, 11), 0.9), c(0.3, rep(0, 10), -0.5)))
})
