# Data sets of the case studies.
#
# trends_id: monthly Google Trends index for seven Indonesian keywords,
#   retrieved by the package author (the same series as in the web app
#   https://novrisuhermi.github.io/apps/calendar-variation/). November 2026,
#   a partial month at retrieval, is left out.
# china_trade, india_iip: from the R package seasonal (Sax and Eddelbuettel,
#   2018), file data/seasonal.RData of https://github.com/christophsax/seasonal
#   (GPL-3): exports and imports of China (China Customs) and the index of
#   industrial production of India (Ministry of Statistics and Programme
#   Implementation).
tr <- read.csv("data-raw/trends_id.csv", check.names = FALSE)
trends_id <- ts(as.matrix(tr[, -1]), start = c(2004, 1), frequency = 12)
storage.mode(trends_id) <- "integer"

e <- new.env()
load("data-raw/seasonal.RData", envir = e)   # downloaded from the URL above
china_trade <- cbind(imports = e$imp, exports = e$exp)
india_iip <- e$iip

usethis_save <- function(x, name) {
  assign(name, x)
  save(list = name, file = file.path("data", paste0(name, ".rda")),
       compress = "xz", version = 2)
}
usethis_save(trends_id, "trends_id")
usethis_save(china_trade, "china_trade")
usethis_save(india_iip, "india_iip")
