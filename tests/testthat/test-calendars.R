test_that("the catalogue lists every holiday and every holiday has dates", {
  cat <- holiday_catalog()
  expect_equal(anyDuplicated(cat$holiday), 0)
  expect_true(all(c("holiday", "name", "calendar", "observed_in", "first", "last",
                    "source") %in% names(cat)))
  for (h in cat$holiday) {
    d <- holiday_dates(h, years = 2000:2030)
    expect_s3_class(d, "Date")
    expect_false(is.unsorted(d))
    expect_gt(length(d), 25)
  }
  expect_error(holiday_dates("christmas"), "holiday_catalog")
  expect_error(holiday_dates(), "holiday_catalog")
})

test_that("dates of other calendars match published dates", {
  known <- c(chinese_new_year = "2026-02-17", lantern_festival = "2025-02-12",
             qingming = "2025-04-04", dragon_boat = "2025-05-31",
             mid_autumn = "2025-10-06", seollal = "2026-02-17",
             chuseok = "2025-10-06", tet = "2026-02-17",
             eid_al_fitr = "2025-03-30", eid_al_adha = "2025-06-06",
             ramadan_start = "2025-03-01", passover = "2025-04-13",
             rosh_hashanah = "2025-09-23", yom_kippur = "2025-10-02",
             hanukkah = "2025-12-15", diwali = "2023-11-12",
             orthodox_easter = "2024-05-05", good_friday = "2025-04-18")
  for (h in names(known)) {
    d <- as.Date(known[[h]])
    expect_true(d %in% holiday_dates(h, years = as.integer(format(d, "%Y"))), label = h)
  }
  # the Vietnamese New Year of 1985 came a month before the Chinese one
  expect_equal(holiday_dates("tet", years = 1985), as.Date("1985-01-21"))
  expect_equal(holiday_dates("chinese_new_year", years = 1985), as.Date("1985-02-20"))
  expect_equal(holiday_dates("imlek", years = 2027), as.Date("2027-02-06"))
  expect_equal(easter_dates(2024:2027, type = "orthodox"),
               as.Date(c("2024-05-05", "2025-04-20", "2026-04-12", "2027-05-02")))
  e <- holiday_dates("easter", details = TRUE)
  expect_equal(range(e$calendar_year), c(1950L, 2050L))
})
