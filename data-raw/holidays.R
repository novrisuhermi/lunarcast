# Internal table of Indonesian moving holidays (R/sysdata.rda), used by
# holiday_dates(). The CSV is written by data-raw/holidays_id.py, which holds
# the official dates with their sources and computes the projections.
tab <- read.csv("data-raw/holidays_id.csv", stringsAsFactors = FALSE)
tab$date <- as.Date(tab$date)
tab$calendar_year <- as.integer(tab$calendar_year)
tab$close_call <- as.logical(tab$close_call)
.holidays_id <- tab[order(tab$holiday, tab$date), ]
rownames(.holidays_id) <- NULL
save(.holidays_id, file = "R/sysdata.rda", compress = "bzip2", version = 2)
