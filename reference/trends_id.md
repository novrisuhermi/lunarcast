# Google Trends index of seven Indonesian keywords

Monthly Google Trends index for Indonesia of seven keywords whose
searches peak around Ramadan, Eid al-Fitr (Lebaran) or Eid al-Adha:
`kurma` (dates, eaten to break the fast), `peci` (the cap worn for the
Eid prayers), `ketupat` (rice cake served on Lebaran), `sarung`
(sarong), `sate` (satay, grilled from the sacrificial meat of Eid
al-Adha), `opor_ayam` (chicken curry served on Lebaran) and `lebaran`
(Eid al-Fitr itself).

## Usage

``` r
trends_id
```

## Format

A monthly `ts` matrix from January 2004 to October 2026 with seven
integer columns. Each keyword is scaled separately so that its largest
value is 100; some keywords have zeros in the early years, when the
search volume was too low.

## Source

Google Trends (<https://trends.google.com>), retrieved by the package
author in November 2026; the partial month of November 2026 is left out.
Google Trends computes its index from a sample of the searches, so a
later download of the same keyword can differ slightly.

## See also

[sapi](https://novrisuhermi.github.io/lunarcast/reference/sapi.md),
another Google Trends series.

## Examples

``` r
head(window(trends_id, start = c(2025, 1)))
#>          kurma peci ketupat sarung sate opor_ayam lebaran
#> Jan 2025    19   38      10     35   49         7       6
#> Feb 2025    39   53      18     41   44         9      11
#> Mar 2025    62   75      32     74   44        29      60
#> Apr 2025    17   38      23     40   51        10      14
#> May 2025    13   35      11     33   46         6       6
#> Jun 2025    12   34      11     32   71         9       5
```
