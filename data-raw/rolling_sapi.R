# Rolling-origin evaluation stored in inst/extdata/rolling_sapi.csv.
# Origins at the end of 2011, ..., 2024; test years 2012, ..., 2025.
# The full run takes about two hours on a laptop. With the environment variable
# LUNARCAST_ONLY=1 only the lunarcast models are recomputed (about 40 minutes)
# and the stored forecasts of the classical models are kept.
# Last full run: version 0.3.1.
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
                   trend = c("linear", "linear", "stochastic", "stochastic", "linear",
                             "stochastic"),
                   season = c("dummies", "fourier", "dummies", "fourier", "sarima",
                              "sarima"))
classic_design <- function(design) {
  m <- lapply(seq_len(6), function(i) {
    force(i)
    function(y, h) forecast(calvar_classic(y, adha, spec$trend[i], spec$season[i],
                                           design = design), h = h)$mean
  })
  setNames(m, paste0("classic_", spec$model, "_", design))
}
classic_models <- c(classic_design("month"), classic_design("leadlag"),
                    classic_design("window"))

# lunarcast: the seasonal structure by AICc, without seasonality, and by
# cross-validation (the default); both Eids always kept; two windows
lunarcast_models <- list(
  lunarcast_aicc  = function(y, h) forecast(lunarcast(y, hol, select = "aicc"), h = h)$mean,
  lunarcast_none  = function(y, h)
    forecast(lunarcast(y, hol, season = "none", select = "aicc"), h = h)$mean,
  lunarcast       = function(y, h) forecast(lunarcast(y, hol), h = h)$mean,
  lunarcast_keep  = function(y, h) forecast(lunarcast(y, hol, detect = Inf), h = h)$mean,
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
