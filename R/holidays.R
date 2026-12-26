# Holidays whose dates are computed for any year (Western and Orthodox Easter)
.easter_family <- c(easter = 0, good_friday = -2, ascension = 39,
                    pentecost = 49, orthodox_easter = 0)

.holiday_info <- data.frame(
  holiday = c("idul_fitri", "idul_adha",
              "eid_al_fitr", "eid_al_adha", "ramadan_start", "islamic_new_year",
              "mawlid", "isra_miraj",
              "chinese_new_year", "lantern_festival", "qingming", "dragon_boat",
              "mid_autumn", "seollal", "chuseok", "tet", "diwali",
              "passover", "shavuot", "rosh_hashanah", "yom_kippur", "sukkot",
              "hanukkah",
              "easter", "good_friday", "ascension", "pentecost", "orthodox_easter"),
  name = c("Eid al-Fitr (Idul Fitri)", "Eid al-Adha (Idul Adha)",
           "Eid al-Fitr", "Eid al-Adha", "First day of Ramadan", "Islamic New Year",
           "Mawlid (birthday of the Prophet)", "Isra and Mi'raj",
           "Chinese New Year (Spring Festival)", "Lantern Festival",
           "Qingming (Tomb-Sweeping Day)", "Dragon Boat Festival",
           "Mid-Autumn Festival", "Seollal (Korean New Year)", "Chuseok",
           "Tet (Vietnamese New Year)", "Diwali",
           "Passover (first day)", "Shavuot (first day)", "Rosh Hashanah (first day)",
           "Yom Kippur", "Sukkot (first day)", "Hanukkah (first day)",
           "Easter Sunday", "Good Friday", "Ascension Day", "Pentecost",
           "Orthodox Easter Sunday"),
  calendar = c(rep("Islamic (Indonesia)", 2), rep("Islamic (Umm al-Qura)", 6),
               rep("Chinese", 5), rep("Korean", 2), "Vietnamese", "Hindu",
               rep("Hebrew", 6), rep("Christian (Gregorian computus)", 4),
               "Christian (Julian computus)"),
  observed_in = c(rep("Indonesia", 2),
                  rep("Saudi Arabia; a reference for other Muslim countries", 6),
                  "China, Taiwan, Hong Kong, Macau, Singapore, Malaysia, Indonesia",
                  "China, Taiwan", "China, Taiwan, Hong Kong, Macau",
                  "China, Taiwan, Hong Kong, Macau",
                  "China, Taiwan, Hong Kong, Macau", "South Korea", "South Korea",
                  "Vietnam", "India, Nepal, Singapore, Malaysia, Sri Lanka",
                  rep("Israel", 6), rep("Many countries", 4),
                  "Orthodox Christian countries"),
  stringsAsFactors = FALSE)

#' Catalog of the available moving holidays
#'
#' Lists the holidays whose dates [holiday_dates()] provides: their calendar,
#' where they are observed, the years covered and the sources of the dates.
#'
#' @return A data frame with the columns `holiday` (the name to use in
#'   [holiday_dates()]), `name`, `calendar`, `observed_in`, `first` and `last`
#'   (the years covered; `last` is `NA` for holidays computed for any year)
#'   and `source`.
#' @seealso [holiday_dates()]
#' @examples
#' holiday_catalog()[, c("holiday", "calendar", "first", "last")]
#' @export
holiday_catalog <- function() {
  info <- .holiday_info
  tab  <- .holiday_table
  yr   <- as.integer(format(tab$date, "%Y"))
  first <- last <- rep(NA_integer_, nrow(info))
  source <- character(nrow(info))
  for (i in seq_len(nrow(info))) {
    h <- info$holiday[i]
    if (h %in% names(.easter_family)) {
      first[i]  <- 1583L
      source[i] <- if (h == "orthodox_easter") "Julian computus" else "Gregorian computus"
    } else {
      k <- tab$holiday == h
      first[i]  <- min(yr[k])
      last[i]   <- max(yr[k])
      source[i] <- paste(unique(tab$source[k]), collapse = ", ")
    }
  }
  data.frame(info, first = first, last = last, source = source,
             stringsAsFactors = FALSE)
}

#' Dates of moving holidays
#'
#' Dates of holidays whose Gregorian date moves from year to year: Islamic,
#' Chinese, Korean, Vietnamese, Hindu, Hebrew and Christian holidays, with the
#' status and the source of every date. [holiday_catalog()] lists the
#' holidays, the years covered and where they are observed. For a holiday that
#' is not in the catalog, or dates observed in another country, pass your
#' own vector of dates to [lunarcast()].
#'
#' @details
#' The column `status` of the detailed table says how a date was obtained:
#'
#' * `"official"`: Indonesian Eid al-Fitr and Eid al-Adha (`"idul_fitri"`,
#'   `"idul_adha"`) as decided by the Minister of Religious Affairs after the
#'   moon sighting session (*sidang isbat*). The decisions for 1962 to 2019
#'   are compiled in Kementerian Agama RI (2019); later dates are the
#'   decisions announced after each session. Both Eid al-Adha occurrences of
#'   2006 (10 January and 31 December) are included.
#' * `"scheduled"`: taken from the Indonesian joint ministerial decree (SKB)
#'   on the national holidays of the coming year (currently 2027, SKB
#'   No. 1205/2026, 3/2026 and 2/2026), still to be confirmed by the moon
#'   sighting session.
#' * `"projected"`: later Indonesian dates, computed from the crescent
#'   visibility criteria that the Ministry has used since 2022 (Neo-MABIMS:
#'   at sunset somewhere in Indonesia the altitude of the Moon is at least 3
#'   degrees and its elongation from the Sun at least 6.4 degrees). The rule
#'   reproduces all official dates from 2022 to 2026 and the dates scheduled
#'   for 2027, but a projected date can still differ by one day from the
#'   date that will be decided. `close_call` marks the dates for which the
#'   criteria are met or missed by less than half a degree.
#' * `"calendar"`: dates that follow from the rules of a calendar. The
#'   Islamic holidays without the prefix `idul_` follow the Umm al-Qura
#'   calendar of Saudi Arabia (where the dates of Eid are confirmed by moon
#'   sighting and can differ by a day). The Chinese holidays are computed
#'   from astronomical new moons and solar terms for the time zone of China
#'   (UTC+8) and agree with the published tables for 1950 to 2050; Seollal
#'   and Chuseok are the dates of the Korea Astronomy and Space Science
#'   Institute, and Tet is computed like the Chinese calendar for the time
#'   zone of Vietnam (UTC+7). Hebrew holidays follow the arithmetic rules of
#'   the Hebrew calendar (the first full day; observance starts the evening
#'   before), and Easter and the holidays that depend on it are computed with
#'   [easter_dates()] for any year (by default 1950 to 2050).
#' * `"table"`: Diwali, from the dates distributed with the R package
#'   'seasonal' (Sax and Eddelbuettel, 2018), compiled from the US Census
#'   Bureau and the Ministry of Statistics and Programme Implementation of
#'   India; regional observance can differ by a day.
#'
#' The script that builds the table, with the complete list of sources, is
#' `data-raw/holidays.py` in the package repository.
#'
#' @param holiday Name of a holiday from [holiday_catalog()], for example
#'   `"idul_fitri"`, `"chinese_new_year"`, `"diwali"` or `"easter"`.
#'   `"imlek"` is accepted for the Chinese New Year.
#' @param years Optional vector of Gregorian years to keep, for example
#'   `2004:2027`. By default all available years are returned (1950 to 2050
#'   for holidays computed with [easter_dates()]).
#' @param details If `TRUE`, return a data frame with the status and the
#'   source of every date instead of the dates only.
#' @return A sorted `Date` vector or, with `details = TRUE`, a data frame with
#'   the columns `date`, `calendar_year` (the year in the holiday's own
#'   calendar), `status`, `source` and `close_call`.
#' @references
#' Kementerian Agama RI (2019). *Keputusan Menteri Agama RI: 1 Ramadan,
#' Syawal dan Zulhijjah 1381 H - 1440 H / 1962 - 2019 M*. Direktorat Jenderal
#' Bimbingan Masyarakat Islam, Jakarta.
#'
#' Reingold, E. M. and Dershowitz, N. (2018). *Calendrical Calculations: The
#' Ultimate Edition* (4th ed.). Cambridge University Press.
#' \doi{10.1017/9781107415058}
#'
#' Sax, C. and Eddelbuettel, D. (2018). Seasonal adjustment by
#' X-13ARIMA-SEATS in R. *Journal of Statistical Software*, 87(11), 1-17.
#' \doi{10.18637/jss.v087.i11}
#' @seealso [holiday_catalog()]; [easter_dates()] for Easter-based holidays;
#'   [holiday_window()] to turn dates into regressors.
#' @examples
#' holiday_dates("idul_adha", years = 2020:2027)
#' # Eid al-Adha moves about 11 days earlier every year
#' diff(holiday_dates("idul_adha", years = 2020:2027))
#' # status and source of recent and coming dates
#' holiday_dates("idul_fitri", years = 2025:2029, details = TRUE)
#' # other calendars
#' holiday_dates("chinese_new_year", years = 2024:2028)
#' holiday_dates("chuseok", years = 2024:2028)
#' holiday_dates("diwali", years = 2024:2028)
#' @export
holiday_dates <- function(holiday, years = NULL, details = FALSE) {
  if (missing(holiday) || !is.character(holiday) || length(holiday) != 1)
    stop("`holiday` must be the name of one holiday; see holiday_catalog().",
         call. = FALSE)
  if (holiday == "imlek") holiday <- "chinese_new_year"
  if (!holiday %in% .holiday_info$holiday)
    stop(sprintf("Unknown holiday '%s'; see holiday_catalog().", holiday),
         call. = FALSE)
  if (holiday %in% names(.easter_family)) {
    yrs  <- if (is.null(years)) 1950:2050 else sort(unique(as.integer(years)))
    orth <- holiday == "orthodox_easter"
    tab  <- data.frame(
      date = easter_dates(yrs, offset = .easter_family[[holiday]],
                          type = if (orth) "orthodox" else "western"),
      calendar_year = yrs, status = "calendar",
      source = if (orth) "Julian computus" else "Gregorian computus",
      close_call = FALSE, stringsAsFactors = FALSE)
  } else {
    tab <- .holiday_table[.holiday_table$holiday == holiday, -1]
    if (!is.null(years))
      tab <- tab[as.integer(format(tab$date, "%Y")) %in% as.integer(years), ]
  }
  rownames(tab) <- NULL
  if (isTRUE(details)) tab else tab$date
}

# Dates of a holiday for the series y: Easter and the holidays that depend on it
# are computed for the years of the series if these are not in 1950 to 2050
.dates_for <- function(holiday, y) {
  if (!holiday %in% names(.easter_family)) return(holiday_dates(holiday))
  yr <- as.integer(format(as.Date(.time_label(y, c(1, length(y)))), "%Y"))
  holiday_dates(holiday, years = max(1583, min(1950, yr[1] - 1)):max(2050, yr[2] + 25))
}

#' Dates of Easter and related movable feasts
#'
#' Easter Sunday in the Gregorian calendar, computed with the anonymous
#' Gregorian algorithm (Meeus/Jones/Butcher), or Orthodox Easter, computed
#' with the Julian computus and converted to the Gregorian calendar. Related
#' holidays follow from an offset in days: `-2` for Good Friday, `39` for
#' Ascension Day and `49` for Pentecost.
#'
#' @param years Integer vector of years (1583 or later).
#' @param offset Days relative to Easter Sunday.
#' @param type `"western"` (default) or `"orthodox"`.
#' @return A `Date` vector.
#' @examples
#' easter_dates(2024:2027)
#' easter_dates(2024:2027, offset = -2)   # Good Friday
#' easter_dates(2024:2027, type = "orthodox")
#' @export
easter_dates <- function(years, offset = 0, type = c("western", "orthodox")) {
  type <- match.arg(type)
  if (!is.numeric(years) || anyNA(years) || any(years < 1583))
    stop("`years` must be Gregorian years (1583 or later).", call. = FALSE)
  yr <- as.integer(years)
  if (type == "orthodox") {
    a <- yr %% 4
    b <- yr %% 7
    cc <- yr %% 19
    d <- (19 * cc + 15) %% 30
    e <- (2 * a + 4 * b - d + 34) %% 7
    month <- (d + e + 114) %/% 31
    day   <- (d + e + 114) %% 31 + 1
    shift <- yr %/% 100 - yr %/% 400 - 2      # Julian to Gregorian
    return(as.Date(sprintf("%04d-%02d-%02d", yr, month, day)) + shift + offset)
  }
  a  <- yr %% 19
  b  <- yr %/% 100
  cc <- yr %% 100
  d  <- b %/% 4
  e  <- b %% 4
  f  <- (b + 8) %/% 25
  g  <- (b - f + 1) %/% 3
  h  <- (19 * a + b - d - g + 15) %% 30
  i  <- cc %/% 4
  k  <- cc %% 4
  l  <- (32 + 2 * e + 2 * i - h - k) %% 7
  m  <- (a + 11 * h + 22 * l) %/% 451
  month <- (h + l - 7 * m + 114) %/% 31
  day   <- (h + l - 7 * m + 114) %% 31 + 1
  as.Date(sprintf("%04d-%02d-%02d", yr, month, day)) + offset
}
