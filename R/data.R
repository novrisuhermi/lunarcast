#' Google Trends search interest for "sapi"
#'
#' Monthly Google Trends index (0--100) for the Indonesian keyword "sapi"
#' (cattle), January 2004 to November 2025. Interest peaks around Eid
#' al-Adha, when cattle are bought for the sacrifice (qurban), so the series
#' is a textbook case of a moving-holiday effect that also changes over the
#' years.
#'
#' @format A monthly `ts` of length 263.
#' @source Google Trends (<https://trends.google.com>), retrieved by the
#'   package author. Google Trends computes its index from a sample of the
#'   searches and scales it so that the largest value of the requested period
#'   is 100, so a later download of the same query can differ slightly.
#' @examples
#' plot(sapi)
"sapi"


#' Google Trends index of seven Indonesian keywords
#'
#' Monthly Google Trends index for Indonesia of seven keywords whose searches
#' peak around Ramadan, Eid al-Fitr (Lebaran) or Eid al-Adha: `kurma` (dates,
#' eaten to break the fast), `peci` (the cap worn for the Eid prayers),
#' `ketupat` (rice cake served on Lebaran), `sarung` (sarong), `sate` (satay,
#' grilled from the sacrificial meat of Eid al-Adha), `opor_ayam` (chicken
#' curry served on Lebaran) and `lebaran` (Eid al-Fitr itself).
#'
#' @format A monthly `ts` matrix from January 2004 to October 2026 with seven
#'   integer columns. Each keyword is scaled separately so that its largest
#'   value is 100; some keywords have zeros in the early years, when the
#'   search volume was too low.
#' @source Google Trends (<https://trends.google.com>), retrieved by the
#'   package author in November 2026; the partial month of November 2026 is
#'   left out. Google Trends computes its index from a sample of the searches,
#'   so a later download of the same keyword can differ slightly.
#' @seealso [sapi], another Google Trends series.
#' @examples
#' head(window(trends_id, start = c(2025, 1)))
"trends_id"

#' Exports and imports of China
#'
#' Monthly exports and imports of China from July 1983 to December 2013, in
#' units of 100 million US dollars. Both fall in the month of the Chinese New
#' Year, which moves between late January and the middle of February, as
#' factories and ports close for the Spring Festival.
#'
#' @format A monthly `ts` matrix with the columns `imports` and `exports`.
#' @source China Customs. Distributed with the R package 'seasonal' (Sax and
#'   Eddelbuettel, 2018; GPL-3), from which the series are taken.
#' @references Sax, C. and Eddelbuettel, D. (2018). Seasonal adjustment by
#'   X-13ARIMA-SEATS in R. *Journal of Statistical Software*, 87(11), 1-17.
#'   \doi{10.18637/jss.v087.i11}
#' @examples
#' head(china_trade)
"china_trade"

#' Index of industrial production of India
#'
#' Monthly index of industrial production (IIP) of India from April 2005 to
#' November 2014. Production dips in the month of Diwali, which falls in
#' October or November.
#'
#' @format A monthly `ts`.
#' @source Central Statistics Office of the Ministry of Statistics and
#'   Programme Implementation, India. Distributed with the R package
#'   'seasonal' (Sax and Eddelbuettel, 2018; GPL-3), from which the series is
#'   taken.
#' @references Sax, C. and Eddelbuettel, D. (2018). Seasonal adjustment by
#'   X-13ARIMA-SEATS in R. *Journal of Statistical Software*, 87(11), 1-17.
#'   \doi{10.18637/jss.v087.i11}
#' @examples
#' india_iip
"india_iip"
