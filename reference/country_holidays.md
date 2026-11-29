# Candidate moving holidays of a country

The moving holidays that
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
tries when `holidays = "auto"`: the holidays of the database that are
public holidays or major festivals in the country and move between
months.

## Usage

``` r
country_holidays(country = NULL)
```

## Arguments

- country:

  A country name (for example `"Indonesia"` or `"South Korea"`) or a
  two-letter code (`"ID"`, `"KR"`). With `NULL`, the candidates of every
  supported country are returned.

## Value

A character vector of holiday names for
[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md),
or for `country = NULL` a data frame with the columns `country` and
`holidays`.

## Details

Islamic holidays use the Indonesian official dates for Indonesia and the
Umm al-Qura calendar elsewhere; for the dates observed in another
country, pass them yourself as a named list of dates.

## Examples

``` r
country_holidays("Indonesia")
#> [1] "idul_fitri"       "idul_adha"        "chinese_new_year" "easter"          
country_holidays("KR")
#> [1] "seollal" "chuseok"
head(country_holidays())
#>     country                                                   holidays
#> 1 Indonesia            idul_fitri, idul_adha, chinese_new_year, easter
#> 2  Malaysia         eid_al_fitr, eid_al_adha, chinese_new_year, diwali
#> 3 Singapore chinese_new_year, eid_al_fitr, eid_al_adha, diwali, easter
#> 4    Brunei                 eid_al_fitr, eid_al_adha, chinese_new_year
#> 5     China        chinese_new_year, qingming, dragon_boat, mid_autumn
#> 6    Taiwan        chinese_new_year, qingming, dragon_boat, mid_autumn
```
