test_that("holiday dates are sorted and complete", {
  for (h in c("idul_adha", "idul_fitri", "imlek")) {
    d <- holiday_dates(h)
    expect_s3_class(d, "Date")
    expect_false(is.unsorted(d))
    expect_equal(anyDuplicated(d), 0)
  }
  expect_length(holiday_dates("idul_adha", years = 2004:2027), 25)   # 2006 twice
  expect_true(all(diff(holiday_dates("idul_adha")) %in% 353:356))
  expect_true(all(diff(holiday_dates("idul_fitri")) %in% 353:356))
  expect_equal(range(as.integer(format(holiday_dates("idul_fitri"), "%Y"))),
               c(1962L, 2050L))
})

test_that("official and scheduled dates are the government decisions", {
  f <- holiday_dates("idul_fitri", details = TRUE)
  a <- holiday_dates("idul_adha", details = TRUE)
  pick <- function(tab, yr) tab$date[format(tab$date, "%Y") == yr]
  expect_named(f, c("date", "calendar_year", "status", "source", "close_call"))
  expect_equal(pick(f, "1962"), as.Date("1962-03-08"))
  expect_equal(pick(f, "2002"), as.Date("2002-12-06"))
  expect_equal(pick(f, "2011"), as.Date("2011-08-31"))
  expect_equal(pick(f, "2023"), as.Date("2023-04-22"))
  expect_equal(pick(f, "2026"), as.Date("2026-03-21"))
  expect_equal(pick(a, "2005"), as.Date("2005-01-21"))
  expect_equal(pick(a, "2006"), as.Date(c("2006-01-10", "2006-12-31")))
  expect_equal(pick(a, "2026"), as.Date("2026-05-27"))
  expect_equal(f$calendar_year[f$date == as.Date("2026-03-21")], 1447L)
  expect_true(all(f$status[f$date < as.Date("2027-01-01")] == "official"))
  expect_equal(f$status[format(f$date, "%Y") == "2027"], "scheduled")
  expect_equal(pick(f, "2027"), as.Date("2027-03-10"))
  expect_equal(pick(a, "2027"), as.Date("2027-05-17"))
  expect_true(all(f$status[f$date > as.Date("2028-01-01")] == "projected"))
  expect_false(any(f$close_call[f$status != "projected"]))
})

test_that("Chinese New Year dates follow the Chinese calendar", {
  i <- holiday_dates("imlek", details = TRUE)
  expect_setequal(i$status, "calendar")
  expect_equal(holiday_dates("imlek", years = c(2000, 2026, 2027)),
               as.Date(c("2000-02-05", "2026-02-17", "2027-02-06")))
  expect_true(all(format(i$date, "%m%d") >= "0121" & format(i$date, "%m%d") <= "0220"))
})

test_that("Easter dates match known values", {
  expect_equal(easter_dates(c(2000, 2019, 2024, 2025, 2026, 2027)),
               as.Date(c("2000-04-23", "2019-04-21", "2024-03-31",
                         "2025-04-20", "2026-04-05", "2027-03-28")))
  expect_equal(easter_dates(2025, offset = -2), as.Date("2025-04-18"))
  expect_error(easter_dates(1500), "1583")
})
