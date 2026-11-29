# Dates of moving holidays in Indonesia

Dates of Eid al-Fitr (Idul Fitri, 1 Syawal), Eid al-Adha (Idul Adha, 10
Zulhijah) and the Chinese New Year (Imlek) in Indonesia, with the status
and the source of every date. Eid al-Fitr is available from 1962, Eid
al-Adha from 2004 and the Chinese New Year from 1962, all of them up to
2050. For other holidays or countries, pass your own vector of dates to
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md).

## Usage

``` r
holiday_dates(
  holiday = c("idul_adha", "idul_fitri", "imlek"),
  years = NULL,
  details = FALSE
)
```

## Arguments

- holiday:

  One of `"idul_adha"`, `"idul_fitri"` or `"imlek"`.

- years:

  Optional vector of Gregorian years to keep, for example `2004:2027`.
  By default all available years are returned.

- details:

  If `TRUE`, return a data frame with the status and the source of every
  date instead of the dates only.

## Value

A sorted `Date` vector or, with `details = TRUE`, a data frame with the
columns `date`, `calendar_year` (the Hijri year, or the year of the
Chinese calendar for `"imlek"`), `status`, `source` (`"KMA"` for a
decision of the Minister of Religious Affairs, `"SKB"` for the joint
ministerial decree, `"MABIMS"` for the visibility criteria and
`"Chinese calendar"`) and `close_call`.

## Details

The Islamic dates are those observed by the Government of Indonesia;
other countries and some organisations may celebrate one day earlier or
later. The column `status` of the detailed table says how a date was
obtained:

- `"official"`: decided by the Minister of Religious Affairs after the
  moon sighting session (*sidang isbat*). The decisions for 1962 to 2019
  are compiled in Kementerian Agama RI (2019); later dates are the
  decisions announced after each session. Both Eid al-Adha occurrences
  of 2006 (10 January and 31 December) are included.

- `"scheduled"`: taken from the joint ministerial decree (SKB) on the
  national holidays of the coming year (currently 2027, SKB No.
  1205/2026, 3/2026 and 2/2026) and still to be confirmed by the moon
  sighting session.

- `"projected"`: computed from the lunar crescent visibility criteria
  that the Ministry has used since 2022 (Neo-MABIMS). The new month
  starts after the first evening on which, at sunset somewhere in
  Indonesia, the altitude of the Moon is at least 3 degrees and its
  elongation from the Sun at least 6.4 degrees. This rule reproduces all
  official dates from 2022 to 2026 and the dates scheduled for 2027, but
  a projected date can still differ by one day from the date that will
  be decided. `close_call` marks the dates for which the criteria are
  met or missed by less than half a degree.

- `"calendar"`: the Chinese New Year, the first day of the year in the
  Chinese calendar, which follows fixed astronomical rules.

The script that builds the table, with the complete list of sources, is
`data-raw/holidays_id.py` in the package repository.

## References

Kementerian Agama RI (2019). *Keputusan Menteri Agama RI: 1 Ramadan,
Syawal dan Zulhijjah 1381 H - 1440 H / 1962 - 2019 M*. Direktorat
Jenderal Bimbingan Masyarakat Islam, Jakarta.

## See also

[`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
for Easter-based holidays and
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
```
