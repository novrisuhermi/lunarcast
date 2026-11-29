# Dates of moving holidays

Dates of holidays whose Gregorian date moves from year to year: Islamic,
Chinese, Korean, Vietnamese, Hindu, Hebrew and Christian holidays, with
the status and the source of every date.
[`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
lists the holidays, the years covered and where they are observed. For a
holiday that is not in the catalogue, or dates observed in another
country, pass your own vector of dates to
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md).

## Usage

``` r
holiday_dates(holiday, years = NULL, details = FALSE)
```

## Arguments

- holiday:

  Name of a holiday from
  [`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md),
  for example `"idul_fitri"`, `"chinese_new_year"`, `"diwali"` or
  `"easter"`. `"imlek"` is accepted for the Chinese New Year.

- years:

  Optional vector of Gregorian years to keep, for example `2004:2027`.
  By default all available years are returned (1950 to 2050 for holidays
  computed with
  [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)).

- details:

  If `TRUE`, return a data frame with the status and the source of every
  date instead of the dates only.

## Value

A sorted `Date` vector or, with `details = TRUE`, a data frame with the
columns `date`, `calendar_year` (the year in the holiday's own
calendar), `status`, `source` and `close_call`.

## Details

The column `status` of the detailed table says how a date was obtained:

- `"official"`: Indonesian Eid al-Fitr and Eid al-Adha (`"idul_fitri"`,
  `"idul_adha"`) as decided by the Minister of Religious Affairs after
  the moon sighting session (*sidang isbat*). The decisions for 1962 to
  2019 are compiled in Kementerian Agama RI (2019); later dates are the
  decisions announced after each session. Both Eid al-Adha occurrences
  of 2006 (10 January and 31 December) are included.

- `"scheduled"`: taken from the Indonesian joint ministerial decree
  (SKB) on the national holidays of the coming year (currently 2027, SKB
  No. 1205/2026, 3/2026 and 2/2026), still to be confirmed by the moon
  sighting session.

- `"projected"`: later Indonesian dates, computed from the crescent
  visibility criteria that the Ministry has used since 2022 (Neo-MABIMS:
  at sunset somewhere in Indonesia the altitude of the Moon is at least
  3 degrees and its elongation from the Sun at least 6.4 degrees). The
  rule reproduces all official dates from 2022 to 2026 and the dates
  scheduled for 2027, but a projected date can still differ by one day
  from the date that will be decided. `close_call` marks the dates for
  which the criteria are met or missed by less than half a degree.

- `"calendar"`: dates that follow from the rules of a calendar. The
  Islamic holidays without the prefix `idul_` follow the Umm al-Qura
  calendar of Saudi Arabia (where the dates of Eid are confirmed by moon
  sighting and can differ by a day). The Chinese holidays are computed
  from astronomical new moons and solar terms for the time zone of China
  (UTC+8) and agree with the published tables for 1950 to 2050; Seollal
  and Chuseok are the dates of the Korea Astronomy and Space Science
  Institute, and Tet is computed like the Chinese calendar for the time
  zone of Vietnam (UTC+7). Hebrew holidays follow the arithmetic rules
  of the Hebrew calendar (the first full day; observance starts the
  evening before), and Easter and the holidays that depend on it are
  computed with
  [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
  for any year (by default 1950 to 2050).

- `"table"`: Diwali, from the dates distributed with the R package
  'seasonal' (Sax and Eddelbuettel, 2018), compiled from the US Census
  Bureau and the Ministry of Statistics and Programme Implementation of
  India; regional observance can differ by a day.

The script that builds the table, with the complete list of sources, is
`data-raw/holidays.py` in the package repository.

## References

Kementerian Agama RI (2019). *Keputusan Menteri Agama RI: 1 Ramadan,
Syawal dan Zulhijjah 1381 H - 1440 H / 1962 - 2019 M*. Direktorat
Jenderal Bimbingan Masyarakat Islam, Jakarta.

Reingold, E. M. and Dershowitz, N. (2018). *Calendrical Calculations:
The Ultimate Edition* (4th ed.). Cambridge University Press.
[doi:10.1017/9781107415058](https://doi.org/10.1017/9781107415058)

Sax, C. and Eddelbuettel, D. (2018). Seasonal adjustment by
X-13ARIMA-SEATS in R. *Journal of Statistical Software*, 87(11), 1-17.
[doi:10.18637/jss.v087.i11](https://doi.org/10.18637/jss.v087.i11)

## See also

[`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md);
[`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
for Easter-based holidays;
[`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
to turn dates into regressors.

## Examples

``` r
holiday_dates("idul_adha", years = 2020:2027)
#> [1] "2020-07-31" "2021-07-20" "2022-07-10" "2023-06-29" "2024-06-17"
#> [6] "2025-06-06" "2026-05-27" "2027-05-17"
# Eid al-Adha moves about 11 days earlier every year
diff(holiday_dates("idul_adha", years = 2020:2027))
#> Time differences in days
#> [1] 354 355 354 354 354 355 355
# status and source of recent and coming dates
holiday_dates("idul_fitri", years = 2025:2029, details = TRUE)
#>         date calendar_year    status source close_call
#> 1 2025-03-31          1446  official    KMA      FALSE
#> 2 2026-03-21          1447  official    KMA      FALSE
#> 3 2027-03-10          1448 scheduled    SKB      FALSE
#> 4 2028-02-27          1449 projected MABIMS      FALSE
#> 5 2029-02-15          1450 projected MABIMS      FALSE
# other calendars
holiday_dates("chinese_new_year", years = 2024:2028)
#> [1] "2024-02-10" "2025-01-29" "2026-02-17" "2027-02-06" "2028-01-26"
holiday_dates("chuseok", years = 2024:2028)
#> [1] "2024-09-17" "2025-10-06" "2026-09-25" "2027-09-15" "2028-10-03"
holiday_dates("diwali", years = 2024:2028)
#> [1] "2024-11-01" "2025-10-21" "2026-11-08" "2027-10-29" "2028-10-17"
```
