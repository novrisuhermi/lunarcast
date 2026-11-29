# Catalogue of the available moving holidays

Lists the holidays whose dates
[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
provides: their calendar, where they are observed, the years covered and
the sources of the dates.

## Usage

``` r
holiday_catalog()
```

## Value

A data frame with the columns `holiday` (the name to use in
[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)),
`name`, `calendar`, `observed_in`, `first` and `last` (the years
covered; `last` is `NA` for holidays computed for any year) and
`source`.

## See also

[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)

## Examples

``` r
holiday_catalog()[, c("holiday", "calendar", "first", "last")]
#>             holiday                       calendar first last
#> 1        idul_fitri            Islamic (Indonesia)  1962 2050
#> 2         idul_adha            Islamic (Indonesia)  2004 2050
#> 3       eid_al_fitr          Islamic (Umm al-Qura)  1950 2050
#> 4       eid_al_adha          Islamic (Umm al-Qura)  1950 2050
#> 5     ramadan_start          Islamic (Umm al-Qura)  1950 2050
#> 6  islamic_new_year          Islamic (Umm al-Qura)  1950 2050
#> 7            mawlid          Islamic (Umm al-Qura)  1950 2050
#> 8        isra_miraj          Islamic (Umm al-Qura)  1950 2050
#> 9  chinese_new_year                        Chinese  1950 2050
#> 10 lantern_festival                        Chinese  1950 2050
#> 11         qingming                        Chinese  1950 2050
#> 12      dragon_boat                        Chinese  1950 2050
#> 13       mid_autumn                        Chinese  1950 2050
#> 14          seollal                         Korean  1950 2050
#> 15          chuseok                         Korean  1950 2050
#> 16              tet                     Vietnamese  1968 2050
#> 17           diwali                          Hindu  1950 2030
#> 18         passover                         Hebrew  1950 2050
#> 19          shavuot                         Hebrew  1950 2050
#> 20    rosh_hashanah                         Hebrew  1950 2050
#> 21       yom_kippur                         Hebrew  1950 2050
#> 22           sukkot                         Hebrew  1950 2050
#> 23         hanukkah                         Hebrew  1950 2050
#> 24           easter Christian (Gregorian computus)  1583   NA
#> 25      good_friday Christian (Gregorian computus)  1583   NA
#> 26        ascension Christian (Gregorian computus)  1583   NA
#> 27        pentecost Christian (Gregorian computus)  1583   NA
#> 28  orthodox_easter    Christian (Julian computus)  1583   NA
```
