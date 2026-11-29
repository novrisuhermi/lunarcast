## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>",
                      fig.width = 7, fig.height = 3.4)
ggplot2::theme_set(ggplot2::theme_minimal(base_size = 11))

## ----setup, message = FALSE---------------------------------------------------
library(lunarcast)

## ----drift--------------------------------------------------------------------
library(lunarcast)
library(ggplot2)
adha  <- holiday_dates("idul_adha", years = 2004:2027)
drift <- data.frame(date = adha, day = as.numeric(format(adha, "%j")))
first <- cumsum(c(1, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30))
ggplot(drift, aes(date, day)) +
  geom_hline(yintercept = first, colour = "grey85") +
  geom_point(colour = "darkorange", size = 2) +
  scale_y_continuous(breaks = first + 14, labels = month.abb, limits = c(1, 366),
                     expand = c(0, 0)) +
  labs(x = NULL, y = NULL, title = "Eid al-Adha drifts through the Gregorian year") +
  theme(panel.grid.major.y = element_blank(), panel.grid.minor = element_blank())

## ----ratio--------------------------------------------------------------------
y     <- as.numeric(sapi)
yr    <- floor(time(sapi) + 1e-6)
hmon  <- holiday_window(adha, c(-3, 7), sapi)[, 1] > 0   # months touched by the holiday
ratio <- tapply(seq_along(y), yr, function(i) max(y[i][hmon[i]]) / median(y[i][!hmon[i]]))
rt    <- data.frame(year = as.numeric(names(ratio)), ratio = as.numeric(ratio))
ggplot(rt, aes(year, ratio)) +
  geom_hline(yintercept = 1, linetype = "dotted", colour = "grey40") +
  geom_line(colour = "grey65") +
  geom_point(colour = "#2c5d8f", size = 2) +
  labs(x = NULL, y = "Holiday month / median month",
       title = "The holiday effect changes over time")

## ----window-------------------------------------------------------------------
w <- holiday_window(adha, window = c(-3, 7), y = sapi)
window(w, start = c(2020, 6), end = c(2020, 9))

## ----split, eval = FALSE------------------------------------------------------
# lunarcast(sapi, list(adha = adha),
#           window = list(adha = list(before = c(-14, -1), holiday = c(0, 3))))

