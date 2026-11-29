## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>",
                      fig.width = 7, fig.height = 3.6)
ggplot2::theme_set(ggplot2::theme_minimal(base_size = 11))

## ----data, message = FALSE----------------------------------------------------
library(lunarcast)
library(ggplot2)
autoplot(sapi) +
  labs(x = NULL, y = "Google Trends index", title = "Search interest in \"sapi\"")

## ----dates--------------------------------------------------------------------
adha <- holiday_dates("idul_adha")
holiday_dates("idul_adha", years = 2024:2028, details = TRUE)

## ----other-dates--------------------------------------------------------------
easter_dates(2025:2026, offset = -2)   # Good Friday
my_holiday <- as.Date(c("2024-03-11", "2025-03-29", "2026-03-19"))

## ----window-------------------------------------------------------------------
w <- holiday_window(adha, window = c(-3, 7), y = sapi)
window(w, start = c(2020, 6), end = c(2020, 9))

## ----auto, eval = FALSE-------------------------------------------------------
# fit <- lunarcast(sapi)                          # tries one holiday of every calendar
# fit <- lunarcast(sapi, country = "Indonesia")   # the moving holidays of Indonesia

## ----detect-------------------------------------------------------------------
country_holidays("Indonesia")
found <- lunarcast(sapi, country = "Indonesia", trend = "stochastic", season = "none")
found

## ----fit----------------------------------------------------------------------
hol <- list(adha  = holiday_dates("idul_adha"),
            fitri = holiday_dates("idul_fitri"))
fit <- lunarcast(sapi, hol,
                 window = list(adha = c(-3, 7), fitri = c(-28, 3)),
                 effect = list(adha = "two-level", fitri = "constant"),
                 trend = "stochastic", season = "none")
fit

## ----effects------------------------------------------------------------------
eff <- holiday_effects(fit)
head(eff, 4)
autoplot(fit)

## ----forecast-----------------------------------------------------------------
fc <- forecast(fit, h = 13)
autoplot(fc, include = 60)
fc$future_effects
round(cbind(forecast = fc$mean, lower = fc$lower[, "95%"],
            upper = fc$upper[, "95%"]), 1)

## ----scenario-----------------------------------------------------------------
sc <- forecast(fit, h = 13, level2 = list(adha = log(2)))
round(cbind(model = fc$mean, scenario = sc$mean)[5:7, ], 1)

## ----classic------------------------------------------------------------------
classic <- calvar_classic(sapi, adha, trend = "stochastic", season = "sarima")
classic

## ----classic-window-----------------------------------------------------------
calvar_classic(sapi, adha, trend = "stochastic", season = "stochastic",
               design = "window",
               window = list(before = c(-14, -1), holiday = c(0, 3)))

## ----tidy---------------------------------------------------------------------
head(tidy(fit))
glance(fit)[, c("nobs", "AICc", "errors", "structure")]
aug <- augment(fit)
head(aug)

## ----augment-plot-------------------------------------------------------------
ggplot(subset(aug, date >= as.Date("2021-01-01")), aes(date)) +
  geom_line(aes(y = .observed, colour = "observed")) +
  geom_line(aes(y = .fitted, colour = "fitted"), linetype = "dashed") +
  scale_colour_manual(values = c(observed = "grey20", fitted = "#2c5d8f")) +
  labs(x = NULL, y = "Google Trends index", colour = NULL)

## ----tsibble, eval = requireNamespace("tsibble", quietly = TRUE)--------------
sapi_tbl <- tsibble::as_tsibble(sapi)
sapi_tbl
fit_tbl <- lunarcast(sapi_tbl, hol,
                     window = list(adha = c(-3, 7), fitri = c(-28, 3)),
                     effect = list(adha = "two-level", fitri = "constant"),
                     trend = "stochastic", season = "none")
all.equal(holiday_effects(fit_tbl), holiday_effects(fit))

## ----rolling, eval = FALSE----------------------------------------------------
# models <- list(
#   classic = function(y, h)
#     forecast(calvar_classic(y, adha, "stochastic", "stochastic"), h = h)$mean,
#   lunarcast  = function(y, h) forecast(lunarcast(y, hol), h = h)$mean
# )
# r <- rolling_origin(sapi, adha, models, first = 2012)
# rolling_summary(r)

