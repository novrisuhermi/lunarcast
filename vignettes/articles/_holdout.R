# shared by the case-study articles (not part of the package)
ts_dates <- function(x) as.Date(sprintf("%d-%02d-01", floor(time(x) + 1e-6), cycle(x)))
holdout <- function(y, hol, n_test, hwin = c(0, 0)) {
  n  <- length(y)
  tr <- window(y, end = time(y)[n - n_test])
  te <- window(y, start = time(y)[n - n_test + 1])
  fc <- list(lunarcast = forecast(lunarcast(tr, hol), h = n_test)$mean,
             "classical m6" = forecast(calvar_classic(tr, hol[[1]], "stochastic",
                                                      "stochastic"), h = n_test)$mean,
             "seasonal ARIMA" = forecast(forecast::auto.arima(tr, lambda = 0),
                                         h = n_test)$mean)
  hm <- holiday_window(hol[[1]], hwin, te)[, 1] > 0
  rmse <- function(e) sqrt(mean(e^2))
  data.frame(model = names(fc),
             all = vapply(fc, function(f) rmse(te - f), numeric(1)),
             holiday = vapply(fc, function(f) rmse((te - f)[hm]), numeric(1)),
             row.names = NULL)
}

# name of a model in a sentence
model_name <- function(m) c("lunarcast" = "lunarcast", "classical m6" = "the classical model m6",
                            "seasonal ARIMA" = "the seasonal ARIMA model")[[m]]
