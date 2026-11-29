# Internal table of moving holidays (R/sysdata.rda) used by holiday_dates()
# and holiday_catalog(). The CSV is written by data-raw/holidays.py, which
# documents the sources and computes the calendar-based dates.
tab <- read.csv("data-raw/holidays.csv", stringsAsFactors = FALSE)
tab$date <- as.Date(tab$date)
tab$calendar_year <- as.integer(tab$calendar_year)
tab$close_call <- as.logical(tab$close_call)
.holiday_table <- tab[order(tab$holiday, tab$date), ]
rownames(.holiday_table) <- NULL
save(.holiday_table, file = "R/sysdata.rda", compress = "xz", version = 2)
