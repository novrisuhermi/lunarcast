#' Dates of moving holidays in Indonesia
#'
#' Dates of Eid al-Fitr (Idul Fitri, 1 Syawal), Eid al-Adha (Idul Adha,
#' 10 Zulhijah) and the Chinese New Year (Imlek) in Indonesia, with the status
#' and the source of every date. Eid al-Fitr is available from 1962, Eid
#' al-Adha from 2004 and the Chinese New Year from 1962, all of them up to
#' 2050. For other holidays or countries, pass your own vector of dates to
#' [lunarcast()].
#'
#' @details
#' The Islamic dates are those observed by the Government of Indonesia; other
#' countries and some organisations may celebrate one day earlier or later.
#' The column `status` of the detailed table says how a date was obtained:
#'
#' * `"official"`: decided by the Minister of Religious Affairs after the moon
#'   sighting session (*sidang isbat*). The decisions for 1962 to 2019 are
#'   compiled in Kementerian Agama RI (2019); later dates are the decisions
#'   announced after each session. Both Eid al-Adha occurrences of 2006
#'   (10 January and 31 December) are included.
#' * `"scheduled"`: taken from the joint ministerial decree (SKB) on the
#'   national holidays of the coming year (currently 2027, SKB No. 1205/2026,
#'   3/2026 and 2/2026) and still to be confirmed by the moon sighting
#'   session.
#' * `"projected"`: computed from the lunar crescent visibility criteria that
#'   the Ministry has used since 2022 (Neo-MABIMS). The new month starts after
#'   the first evening on which, at sunset somewhere in Indonesia, the
#'   altitude of the Moon is at least 3 degrees and its elongation from the
#'   Sun at least 6.4 degrees. This rule reproduces all official dates from
#'   2022 to 2026 and the dates scheduled for 2027, but a projected date can
#'   still differ by one day from the date that will be decided. `close_call`
#'   marks the dates for which the criteria are met or missed by less than
#'   half a degree.
#' * `"calendar"`: the Chinese New Year, the first day of the year in the
#'   Chinese calendar, which follows fixed astronomical rules.
#'
#' The script that builds the table, with the complete list of sources, is
#' `data-raw/holidays_id.py` in the package repository.
#'
#' @param holiday One of `"idul_adha"`, `"idul_fitri"` or `"imlek"`.
#' @param years Optional vector of Gregorian years to keep, for example
#'   `2004:2027`. By default all available years are returned.
#' @param details If `TRUE`, return a data frame with the status and the source
#'   of every date instead of the dates only.
#' @return A sorted `Date` vector or, with `details = TRUE`, a data frame with
#'   the columns `date`, `calendar_year` (the Hijri year, or the year of the
#'   Chinese calendar for `"imlek"`), `status`, `source` (`"KMA"` for a
#'   decision of the Minister of Religious Affairs, `"SKB"` for the joint
#'   ministerial decree, `"MABIMS"` for the visibility criteria and
#'   `"Chinese calendar"`) and `close_call`.
#' @references Kementerian Agama RI (2019). *Keputusan Menteri Agama RI:
#'   1 Ramadan, Syawal dan Zulhijjah 1381 H - 1440 H / 1962 - 2019 M*.
#'   Direktorat Jenderal Bimbingan Masyarakat Islam, Jakarta.
#' @seealso [easter_dates()] for Easter-based holidays and [holiday_window()]
#'   to turn dates into regressors.
#' @examples
#' holiday_dates("idul_adha", years = 2020:2027)
#' # Eid al-Adha moves about 11 days earlier every year
#' diff(holiday_dates("idul_adha", years = 2020:2027))
#' # status and source of recent and coming dates
#' holiday_dates("idul_fitri", years = 2025:2029, details = TRUE)
#' @export
holiday_dates <- function(holiday = c("idul_adha", "idul_fitri", "imlek"),
                          years = NULL, details = FALSE) {
  holiday <- match.arg(holiday)
  tab <- .holidays_id[.holidays_id$holiday == holiday, -1]
  if (!is.null(years))
    tab <- tab[as.integer(format(tab$date, "%Y")) %in% as.integer(years), ]
  rownames(tab) <- NULL
  if (isTRUE(details)) tab else tab$date
}

#' Dates of Easter and related moveable feasts
#'
#' Easter Sunday in the Gregorian calendar, computed with the anonymous
#' Gregorian algorithm (Meeus/Jones/Butcher). Related holidays follow from an
#' offset in days: `-2` for Good Friday, `39` for Ascension Day and `49` for
#' Pentecost.
#'
#' @param years Integer vector of years (1583 or later).
#' @param offset Days relative to Easter Sunday.
#' @return A `Date` vector.
#' @examples
#' easter_dates(2024:2027)
#' easter_dates(2024:2027, offset = -2)   # Good Friday
#' @export
easter_dates <- function(years, offset = 0) {
  if (!is.numeric(years) || anyNA(years) || any(years < 1583))
    stop("`years` must be Gregorian years (1583 or later).", call. = FALSE)
  yr <- as.integer(years)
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
