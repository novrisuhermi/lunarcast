# Rolling-origin evaluation stored in inst/extdata/rolling_sapi.csv.
# Origins at the end of 2011, ..., 2024; test years 2012, ..., 2025.
# The full run takes about an hour and a half on a laptop. With the
# environment variable LUNARCAST_ONLY=1 only the lunarcast models are
# recomputed and the stored forecasts of the classical models are kept.
library(lunarcast)
adha  <- holiday_dates("idul_adha")
hol   <- list(adha = adha, fitri = holiday_dates("idul_fitri"))
out   <- "inst/extdata/rolling_sapi.csv"
only_lunarcast <- nzchar(Sys.getenv("LUNARCAST_ONLY"))

# Classical models: six structures and three calendar designs. With the
# window design the length of the window before the holiday is chosen by
# AICc at every origin.
spec <- data.frame(model = c("linear_dummies", "linear_fourier", "stochastic_dummies",
                             "stochastic_fourier", "linear_sarima", "stochastic_sarima"),
                   trend = rep(c("deterministic", "stochastic"), 3)[c(1, 1, 2, 2, 1, 2)],
                   season = c("dummy", "fourier", "dummy", "fourier", "stochastic",
                              "stochastic"))
classic_design <- function(design, suffix) {
  m <- lapply(seq_len(6), function(i) {
    force(i)
    function(y, h) forecast(calvar_classic(y, adha, spec$trend[i], spec$season[i],
                                           design = design), h = h)$mean
  })
  setNames(m, paste0("classic_", spec$model, suffix))
}
classic_models <- c(classic_design("dummy", "_month"),
                    classic_design("leadlag", "_leadlag"),
                    classic_design("window", "_window"))

# The lunarcast variants share the calendar (windows and effect types)
# selected at each origin and differ only in the trend/seasonal structure.
cache <- new.env()
base_fit <- function(y) {
  key <- as.character(length(y))
  if (is.null(cache[[key]])) {
    message("origin: end of ", end(y)[1])
    cache[[key]] <- lunarcast(y, hol, select = "aicc")
  }
  cache[[key]]
}
lunarcast_variant <- function(...) {
  function(y, h) {
    base <- base_fit(y)
    fit  <- lunarcast(y, hol, window = base$window, effect = base$effect, ...)
    forecast(fit, h = h)$mean
  }
}
lunarcast_models <- list(
  lunarcast_aicc  = function(y, h) forecast(base_fit(y), h = h)$mean,
  lunarcast_none  = lunarcast_variant(season = "none", select = "aicc"),
  lunarcast       = lunarcast_variant(),
  # two proportional windows for Eid al-Adha: 14 days before and the holiday
  lunarcast_split = function(y, h)
    forecast(lunarcast(y, hol, window = list(adha = list(before = c(-14, -1),
                                                        holiday = c(0, 3)))),
             h = h)$mean
)

models <- if (only_lunarcast) lunarcast_models else c(classic_models, lunarcast_models)
r <- rolling_origin(sapi, adha, models, first = 2012)
r$pred <- round(r$pred, 4)
if (only_lunarcast) {
  old <- read.csv(out)
  r <- rbind(old[!old$model %in% names(lunarcast_models), ], r)
}
write.csv(r, Sys.getenv("LUNARCAST_OUT", out), row.names = FALSE)
