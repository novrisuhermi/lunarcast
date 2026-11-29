# Moving-holiday window regressors

Computes, for every period of a series, the share of each holiday window
`[date + window[1], date + window[2]]` (in days) that falls in that
period: \$\$w\_{j,t} = \|W_j \cap P_t\| / \|W_j\|,\$\$ where \\W_j\\ is
the window around occurrence \\j\\ and \\P_t\\ the set of days of period
\\t\\. For monthly and quarterly data the share is relative to the
length of the window (Bell and Hillmer, 1983); for weekly and finer data
it is relative to the shorter of the window and the period, so that a
day or an hour inside the window gets the value 1.

## Usage

``` r
holiday_window(dates, window = c(0, 0), y, h = 0, per_event = FALSE)
```

## Arguments

- dates:

  `Date` vector of holiday occurrences (sorted and without duplicates on
  return).

- window:

  Numeric `c(pre, post)` in days relative to each date, e.g. `c(-3, 7)`
  for three days before to seven days after. `c(0, 0)` reproduces the
  usual dummy for the period containing the holiday.

- y:

  The series that defines the periods: a monthly or quarterly `ts`, or a
  tsibble or data frame with a date or time column for weekly, daily or
  sub-daily data.

- h:

  Number of future periods to append.

- per_event:

  If `TRUE`, one column per occurrence; otherwise their sum (one column
  named `holiday`).

## Value

A `ts` matrix with `length(y) + h` rows.

## Examples

``` r
w <- holiday_window(holiday_dates("idul_adha"), c(-3, 7), sapi)
# Eid al-Adha on 31 July 2020: most of the window falls in August
window(w, start = c(2020, 6), end = c(2020, 9))
#>            Jun       Jul       Aug       Sep
#> 2020 0.0000000 0.3636364 0.6363636 0.0000000
```
