# Holiday calendars

Many holidays follow a lunar or lunisolar calendar, so their Gregorian
date changes from year to year. In monthly data such a holiday matters
whenever it moves to another month.
[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
gives the dates of the most important moving holidays of Asia, the
Middle East and the Christian world, and
[`holiday_catalog()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_catalog.md)
lists them.

``` r

library(lunarcast)
library(ggplot2)
cat <- holiday_catalog()
knitr::kable(cat[, c("holiday", "name", "calendar", "observed_in", "first", "last")])
```

| holiday | name | calendar | observed_in | first | last |
|:---|:---|:---|:---|---:|---:|
| idul_fitri | Eid al-Fitr (Idul Fitri) | Islamic (Indonesia) | Indonesia | 1962 | 2050 |
| idul_adha | Eid al-Adha (Idul Adha) | Islamic (Indonesia) | Indonesia | 2004 | 2050 |
| eid_al_fitr | Eid al-Fitr | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| eid_al_adha | Eid al-Adha | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| ramadan_start | First day of Ramadan | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| islamic_new_year | Islamic New Year | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| mawlid | Mawlid (birthday of the Prophet) | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| isra_miraj | Isra and Mi’raj | Islamic (Umm al-Qura) | Saudi Arabia; a reference for other Muslim countries | 1950 | 2050 |
| chinese_new_year | Chinese New Year (Spring Festival) | Chinese | China, Taiwan, Hong Kong, Macau, Singapore, Malaysia, Indonesia | 1950 | 2050 |
| lantern_festival | Lantern Festival | Chinese | China, Taiwan | 1950 | 2050 |
| qingming | Qingming (Tomb-Sweeping Day) | Chinese | China, Taiwan, Hong Kong, Macau | 1950 | 2050 |
| dragon_boat | Dragon Boat Festival | Chinese | China, Taiwan, Hong Kong, Macau | 1950 | 2050 |
| mid_autumn | Mid-Autumn Festival | Chinese | China, Taiwan, Hong Kong, Macau | 1950 | 2050 |
| seollal | Seollal (Korean New Year) | Korean | South Korea | 1950 | 2050 |
| chuseok | Chuseok | Korean | South Korea | 1950 | 2050 |
| tet | Tet (Vietnamese New Year) | Vietnamese | Vietnam | 1968 | 2050 |
| diwali | Diwali | Hindu | India, Nepal, Singapore, Malaysia, Sri Lanka | 1950 | 2030 |
| passover | Passover (first day) | Hebrew | Israel | 1950 | 2050 |
| shavuot | Shavuot (first day) | Hebrew | Israel | 1950 | 2050 |
| rosh_hashanah | Rosh Hashanah (first day) | Hebrew | Israel | 1950 | 2050 |
| yom_kippur | Yom Kippur | Hebrew | Israel | 1950 | 2050 |
| sukkot | Sukkot (first day) | Hebrew | Israel | 1950 | 2050 |
| hanukkah | Hanukkah (first day) | Hebrew | Israel | 1950 | 2050 |
| easter | Easter Sunday | Christian (Gregorian computus) | Many countries | 1583 | NA |
| good_friday | Good Friday | Christian (Gregorian computus) | Many countries | 1583 | NA |
| ascension | Ascension Day | Christian (Gregorian computus) | Many countries | 1583 | NA |
| pentecost | Pentecost | Christian (Gregorian computus) | Many countries | 1583 | NA |
| orthodox_easter | Orthodox Easter Sunday | Christian (Julian computus) | Orthodox Christian countries | 1583 | NA |

## How the holidays move

``` r

sel <- c(idul_fitri = "Eid al-Fitr (Indonesia)", chinese_new_year = "Chinese New Year",
         chuseok = "Chuseok (Korea)", diwali = "Diwali (India)",
         passover = "Passover", easter = "Easter")
moves <- do.call(rbind, lapply(names(sel), function(h) {
  d <- holiday_dates(h, years = 2000:2030)
  data.frame(holiday = factor(sel[[h]], sel), date = d,
             day = as.numeric(format(d, "%j")))
}))
first <- cumsum(c(1, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30))
ggplot(moves, aes(date, day)) +
  geom_hline(yintercept = first, colour = "grey88") +
  geom_point(aes(colour = holiday), size = 1.4, show.legend = FALSE) +
  facet_wrap(vars(holiday), ncol = 2) +
  scale_y_continuous(breaks = first[c(1, 4, 7, 10)] + 14,
                     labels = month.abb[c(1, 4, 7, 10)], limits = c(1, 366)) +
  labs(x = NULL, y = NULL, title = "Dates of six moving holidays, 2000 to 2030") +
  theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank())
```

![](holiday-calendars_files/figure-html/move-1.png)

The Islamic calendar is purely lunar: its year has 354 or 355 days, so
Eid al-Fitr comes about 11 days earlier every year and passes through
all seasons in 33 years. The other calendars are lunisolar: a leap month
is added about every third year to keep the holidays in the same season,
so they stay within a band of about a month. They still switch between
two months, which is what matters for monthly data: the Chinese New Year
falls in January or February, Chuseok in September or October, Diwali in
October or November, and Passover and Easter in March or April.

## Where the dates come from

`holiday_dates(details = TRUE)` shows the status and the source of every
date. For Indonesia the past dates of Eid al-Fitr and Eid al-Adha are
the decisions of the Minister of Religious Affairs, the coming year
follows the official holiday calendar, and later years are projected
with the crescent visibility criteria that the Ministry uses:

``` r

holiday_dates("idul_fitri", years = 2025:2030, details = TRUE)
#>         date calendar_year    status source close_call
#> 1 2025-03-31          1446  official    KMA      FALSE
#> 2 2026-03-21          1447  official    KMA      FALSE
#> 3 2027-03-10          1448 scheduled    SKB      FALSE
#> 4 2028-02-27          1449 projected MABIMS      FALSE
#> 5 2029-02-15          1450 projected MABIMS      FALSE
#> 6 2030-02-04          1451 projected MABIMS      FALSE
```

The other Islamic holidays follow the Umm al-Qura calendar of Saudi
Arabia. The day of Eid is decided by moon sighting in every country, so
the dates of two countries can differ by a day. Indonesia compared with
the Umm al-Qura calendar:

``` r

fitri_id <- holiday_dates("idul_fitri", years = 2004:2026)
fitri_uq <- holiday_dates("eid_al_fitr", years = 2004:2026)
table(`Indonesia minus Umm al-Qura (days)` = as.numeric(fitri_id - fitri_uq))
#> Indonesia minus Umm al-Qura (days)
#>  0  1 
#> 17  6
```

The dates agree in 17 of the 23 years from 2004 to 2026; in the other
years Eid al-Fitr in Indonesia fell one day later. For an Indonesian
series the official Indonesian dates are the right choice.

The Chinese, Korean and Vietnamese calendars use the same rules but the
time zones of Beijing, Seoul and Hanoi. A new moon shortly before
midnight in one time zone falls on the next day in another, so the New
Year occasionally differs, and sometimes by a whole month when a leap
month is placed differently:

``` r

yrs <- 1968:2050
ny <- data.frame(year = yrs,
                 chinese = holiday_dates("chinese_new_year", years = yrs),
                 korean = holiday_dates("seollal", years = yrs),
                 vietnamese = holiday_dates("tet", years = yrs))
subset(ny, chinese != korean | chinese != vietnamese)
#>    year    chinese     korean vietnamese
#> 1  1968 1968-01-30 1968-01-30 1968-01-29
#> 2  1969 1969-02-17 1969-02-17 1969-02-16
#> 18 1985 1985-02-20 1985-02-20 1985-01-21
#> 21 1988 1988-02-17 1988-02-18 1988-02-17
#> 30 1997 1997-02-07 1997-02-08 1997-02-07
#> 40 2007 2007-02-18 2007-02-18 2007-02-17
#> 60 2027 2027-02-06 2027-02-07 2027-02-06
#> 61 2028 2028-01-26 2028-01-27 2028-01-26
#> 63 2030 2030-02-03 2030-02-03 2030-02-02
```

Christian holidays are computed for any year:
[`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md)
gives Western and Orthodox Easter, and Good Friday, Ascension Day and
Pentecost follow from an offset in days.

``` r

data.frame(western = easter_dates(2025:2030),
           orthodox = easter_dates(2025:2030, type = "orthodox"))
#>      western   orthodox
#> 1 2025-04-20 2025-04-20
#> 2 2026-04-05 2026-04-12
#> 3 2027-03-28 2027-05-02
#> 4 2028-04-16 2028-04-16
#> 5 2029-04-01 2029-04-08
#> 6 2030-04-21 2030-04-28
```

## Using other dates

A holiday that is not in the catalogue, or the dates observed in a
particular country or region, is simply a vector of dates. For example,
the first days of Hari Raya Aidilfitri in Malaysia could be passed to
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
like any other holiday:

``` r

raya <- as.Date(c("2019-06-05", "2020-05-24", "2021-05-13", "2022-05-02",
                  "2023-04-22", "2024-04-10", "2025-03-31"))
fit <- lunarcast(y, list(raya = raya))
```

## From dates to regressors

[`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md)
turns dates into window regressors: the share of a window around each
occurrence that falls in every month. For the Chinese New Year and a
window from 14 days before to 7 days after it, the share is split
between January and February in years with an early New Year:

``` r

w <- holiday_window(holiday_dates("chinese_new_year"), c(-14, 7), china_trade[, "exports"])
round(window(ts(w[, 1], start = start(china_trade), frequency = 12),
             start = c(2008, 1), end = c(2013, 3)), 2)
#>       Jan  Feb  Mar  Apr  May  Jun  Jul  Aug  Sep  Oct  Nov  Dec
#> 2008 0.36 0.64 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2009 0.91 0.09 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2010 0.05 0.95 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2011 0.55 0.45 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2012 1.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00
#> 2013 0.23 0.77 0.00
```
