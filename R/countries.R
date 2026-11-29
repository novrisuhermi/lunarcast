.country_sets <- local({
  islamic <- c("eid_al_fitr", "eid_al_adha", "ramadan_start")
  chinese <- c("chinese_new_year", "qingming", "dragon_boat", "mid_autumn")
  hebrew  <- c("passover", "rosh_hashanah", "yom_kippur", "sukkot", "hanukkah")
  sets <- list(
    Indonesia = c("idul_fitri", "idul_adha", "chinese_new_year", "easter"),
    Malaysia = c("eid_al_fitr", "eid_al_adha", "chinese_new_year", "diwali"),
    Singapore = c("chinese_new_year", "eid_al_fitr", "eid_al_adha", "diwali", "easter"),
    Brunei = c("eid_al_fitr", "eid_al_adha", "chinese_new_year"),
    China = chinese, Taiwan = chinese,
    "Hong Kong" = c(chinese, "easter"), Macau = c(chinese, "easter"),
    "South Korea" = c("seollal", "chuseok"), Vietnam = "tet",
    India = c("diwali", "eid_al_fitr", "eid_al_adha"),
    Pakistan = islamic, Bangladesh = islamic, "Saudi Arabia" = islamic,
    "United Arab Emirates" = islamic, Qatar = islamic, Kuwait = islamic,
    Bahrain = islamic, Oman = islamic, Egypt = islamic, Jordan = islamic,
    Morocco = islamic, Turkey = islamic,
    Israel = hebrew,
    "United States" = "easter", "United Kingdom" = "easter", Germany = "easter",
    France = "easter", Italy = "easter", Spain = "easter", Netherlands = "easter",
    Australia = "easter", "New Zealand" = "easter", Canada = "easter",
    Brazil = "easter", Mexico = "easter", Philippines = "easter",
    Greece = "orthodox_easter", Russia = "orthodox_easter",
    Romania = "orthodox_easter", Serbia = "orthodox_easter",
    Bulgaria = "orthodox_easter", Ukraine = "orthodox_easter",
    Cyprus = "orthodox_easter")
  sets
})

# Candidates when no country is given: one holiday of every calendar
.global_candidates <- c("eid_al_fitr", "eid_al_adha", "chinese_new_year", "mid_autumn",
                        "diwali", "easter", "orthodox_easter", "passover", "rosh_hashanah")

.country_codes <- c(ID = "Indonesia", MY = "Malaysia", SG = "Singapore",
                    BN = "Brunei", CN = "China", TW = "Taiwan", HK = "Hong Kong",
                    MO = "Macau", KR = "South Korea", KOREA = "South Korea",
                    VN = "Vietnam", IN = "India", PK = "Pakistan",
                    BD = "Bangladesh", SA = "Saudi Arabia",
                    AE = "United Arab Emirates", UAE = "United Arab Emirates",
                    QA = "Qatar", KW = "Kuwait", BH = "Bahrain", OM = "Oman",
                    EG = "Egypt", JO = "Jordan", MA = "Morocco", TR = "Turkey",
                    IL = "Israel", US = "United States", USA = "United States",
                    GB = "United Kingdom", UK = "United Kingdom", DE = "Germany",
                    FR = "France", IT = "Italy", ES = "Spain", NL = "Netherlands",
                    AU = "Australia", NZ = "New Zealand", CA = "Canada",
                    BR = "Brazil", MX = "Mexico", PH = "Philippines",
                    GR = "Greece", RU = "Russia", RO = "Romania", RS = "Serbia",
                    BG = "Bulgaria", UA = "Ukraine", CY = "Cyprus")

#' Candidate moving holidays of a country
#'
#' The moving holidays that [lunarcast()] tries when `holidays = "auto"`: the
#' holidays of the database that are public holidays or major festivals in
#' the country and move between months.
#'
#' @param country A country name (for example `"Indonesia"` or
#'   `"South Korea"`) or a two-letter code (`"ID"`, `"KR"`). With `NULL`, the
#'   candidates of every supported country are returned.
#' @return A character vector of holiday names for [holiday_dates()], or for
#'   `country = NULL` a data frame with the columns `country` and `holidays`.
#' @details Islamic holidays use the Indonesian official dates for Indonesia
#'   and the Umm al-Qura calendar elsewhere; for the dates observed in another
#'   country, pass them yourself as a named list of dates.
#' @examples
#' country_holidays("Indonesia")
#' country_holidays("KR")
#' head(country_holidays())
#' @export
country_holidays <- function(country = NULL) {
  if (is.null(country))
    return(data.frame(country = names(.country_sets),
                      holidays = vapply(.country_sets, paste, character(1),
                                        collapse = ", "),
                      row.names = NULL, stringsAsFactors = FALSE))
  if (!is.character(country) || length(country) != 1)
    stop("`country` must be one country name or code.", call. = FALSE)
  key <- toupper(trimws(country))
  nm  <- if (key %in% names(.country_codes)) .country_codes[[key]] else
    names(.country_sets)[toupper(names(.country_sets)) == key][1]
  if (is.null(nm) || is.na(nm))
    stop(sprintf("No candidate holidays for '%s'. Supported: %s. Otherwise name the ",
                 country, paste(names(.country_sets), collapse = ", ")),
         "holidays, e.g. holidays = c(\"eid_al_fitr\", \"eid_al_adha\").", call. = FALSE)
  .country_sets[[nm]]
}
