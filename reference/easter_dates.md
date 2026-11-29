# Dates of Easter and related moveable feasts

Easter Sunday in the Gregorian calendar, computed with the anonymous
Gregorian algorithm (Meeus/Jones/Butcher), or Orthodox Easter, computed
with the Julian computus and converted to the Gregorian calendar.
Related holidays follow from an offset in days: `-2` for Good Friday,
`39` for Ascension Day and `49` for Pentecost.

## Usage

``` r
easter_dates(years, offset = 0, type = c("western", "orthodox"))
```

## Arguments

- years:

  Integer vector of years (1583 or later).

- offset:

  Days relative to Easter Sunday.

- type:

  `"western"` (default) or `"orthodox"`.

## Value

A `Date` vector.

## Examples

``` r
easter_dates(2024:2027)
#> [1] "2024-03-31" "2025-04-20" "2026-04-05" "2027-03-28"
easter_dates(2024:2027, offset = -2)   # Good Friday
#> [1] "2024-03-29" "2025-04-18" "2026-04-03" "2027-03-26"
easter_dates(2024:2027, type = "orthodox")
#> [1] "2024-05-05" "2025-04-20" "2026-04-12" "2027-05-02"
```
