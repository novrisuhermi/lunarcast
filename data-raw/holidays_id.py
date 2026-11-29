"""Indonesian moving holidays: official dates and projections.

Writes data-raw/holidays_id.csv, which data-raw/holidays.R turns into the
internal table used by holiday_dates().  Requires: pip install ephem lunardate

Sources
-------
official   Idul Fitri (1 Syawal) and Idul Adha (10 Zulhijah) as decided by the
           Minister of Religious Affairs after the isbat session (Keputusan
           Menteri Agama, KMA).  1962-2019: Kementerian Agama RI (2019),
           "Keputusan Menteri Agama RI: 1 Ramadan, Syawal dan Zulhijjah
           1381 H - 1440 H / 1962 - 2019 M", Direktorat Jenderal Bimbingan
           Masyarakat Islam, Jakarta.  The recapitulation of that book prints
           16 December 2002 for 1 Syawal 1423 H, a typing error for
           6 December 2002 (a Friday, as printed).  Idul Adha 1425 H:
           KMA 15/2005.  2020-2026: the KMA announced after each isbat session.
scheduled  Joint ministerial decree (SKB) No. 1205/2026, 3/2026 and 2/2026 on
           national holidays in 2027; to be confirmed by the isbat sessions.
projected  First day of the month computed from the Neo-MABIMS criteria used
           by the Ministry since 2022: at sunset the apparent altitude of the
           Moon is at least 3 degrees and its geocentric elongation at least
           6.4 degrees somewhere in Indonesia.  The month starts on the day
           after the first evening on which the criteria are met.
calendar   Chinese New Year (Imlek): first day of the Chinese calendar year.
"""
import csv, math, datetime as dt
import ephem
from lunardate import LunarDate

D = dt.date
SITES = [("Sabang", 5.894, 95.319), ("Lhoknga", 5.466, 95.242), ("Medan", 3.595, 98.672),
         ("Padang", -0.947, 100.417), ("Enggano", -5.395, 102.240),
         ("Pelabuhan Ratu", -7.030, 106.550), ("Jakarta", -6.175, 106.827),
         ("Pontianak", -0.026, 109.342), ("Yogyakarta", -7.797, 110.370),
         ("Surabaya", -7.257, 112.752), ("Denpasar", -8.650, 115.217),
         ("Makassar", -5.147, 119.432), ("Kupang", -10.178, 123.607),
         ("Manado", 1.474, 124.842), ("Ambon", -3.695, 128.181),
         ("Jayapura", -2.533, 140.717), ("Merauke", -8.493, 140.401)]

FITRI = {  # Hijri year: 1 Syawal
 1381: D(1962,3,8), 1382: D(1963,2,25), 1383: D(1964,2,15), 1384: D(1965,2,3), 1385: D(1966,1,23),
 1386: D(1967,1,12), 1387: D(1968,1,1), 1388: D(1968,12,21), 1389: D(1969,12,11), 1390: D(1970,11,30),
 1391: D(1971,11,19), 1392: D(1972,11,7), 1393: D(1973,10,27), 1394: D(1974,10,17), 1395: D(1975,10,6),
 1396: D(1976,9,25), 1397: D(1977,9,15), 1398: D(1978,9,4), 1399: D(1979,8,24), 1400: D(1980,8,12),
 1401: D(1981,8,1), 1402: D(1982,7,22), 1403: D(1983,7,12), 1404: D(1984,6,30), 1405: D(1985,6,20),
 1406: D(1986,6,9), 1407: D(1987,5,29), 1408: D(1988,5,17), 1409: D(1989,5,7), 1410: D(1990,4,26),
 1411: D(1991,4,16), 1412: D(1992,4,5), 1413: D(1993,3,25), 1414: D(1994,3,14), 1415: D(1995,3,3),
 1416: D(1996,2,20), 1417: D(1997,2,9), 1418: D(1998,1,30), 1419: D(1999,1,19), 1420: D(2000,1,8),
 1421: D(2000,12,27), 1422: D(2001,12,16), 1423: D(2002,12,6), 1424: D(2003,11,25), 1425: D(2004,11,14),
 1426: D(2005,11,3), 1427: D(2006,10,24), 1428: D(2007,10,13), 1429: D(2008,10,1), 1430: D(2009,9,20),
 1431: D(2010,9,10), 1432: D(2011,8,31), 1433: D(2012,8,19), 1434: D(2013,8,8), 1435: D(2014,7,28),
 1436: D(2015,7,17), 1437: D(2016,7,6), 1438: D(2017,6,25), 1439: D(2018,6,15), 1440: D(2019,6,5),
 1441: D(2020,5,24), 1442: D(2021,5,13), 1443: D(2022,5,2), 1444: D(2023,4,22), 1445: D(2024,4,10),
 1446: D(2025,3,31), 1447: D(2026,3,21)}
ADHA = {   # Hijri year: 10 Zulhijah (1 Zulhijah of the KMA plus nine days)
 1424: D(2004,2,1), 1425: D(2005,1,21), 1426: D(2006,1,10), 1427: D(2006,12,31), 1428: D(2007,12,20),
 1429: D(2008,12,8), 1430: D(2009,11,27), 1431: D(2010,11,17), 1432: D(2011,11,6), 1433: D(2012,10,26),
 1434: D(2013,10,15), 1435: D(2014,10,5), 1436: D(2015,9,24), 1437: D(2016,9,12), 1438: D(2017,9,1),
 1439: D(2018,8,22), 1440: D(2019,8,11), 1441: D(2020,7,31), 1442: D(2021,7,20), 1443: D(2022,7,10),
 1444: D(2023,6,29), 1445: D(2024,6,17), 1446: D(2025,6,6), 1447: D(2026,5,27)}
SKB = {1448: {"idul_fitri": D(2027,3,10), "idul_adha": D(2027,5,17)}}
LAST_YEAR = 2050

def sunset(lat, lon, day):
    o = ephem.Observer(); o.lat, o.lon = str(lat), str(lon); o.elevation = 0
    o.pressure = 0; o.horizon = '-0:34'          # upper limb, standard refraction
    o.date = dt.datetime(day.year, day.month, day.day, 12) - dt.timedelta(hours=lon / 15.0)
    return o.next_setting(ephem.Sun())

def hilal(lat, lon, day):
    """Apparent altitude of the Moon's centre and geocentric elongation at sunset."""
    t = sunset(lat, lon, day)
    o = ephem.Observer(); o.lat, o.lon = str(lat), str(lon); o.elevation = 0
    o.pressure = 1010; o.temp = 27; o.date = t
    alt = math.degrees(ephem.Moon(o).alt)
    s, m = ephem.Sun(), ephem.Moon(); s.compute(t); m.compute(t)
    return alt, math.degrees(ephem.separation((s.g_ra, s.g_dec), (m.g_ra, m.g_dec))), t

def margin(day, conj):
    """Largest margin by which the criteria are met at any site (degrees)."""
    best = -1e9
    for _, lat, lon in SITES:
        alt, el, t = hilal(lat, lon, day)
        if t >= conj: best = max(best, min(alt - 3.0, el - 6.4))
    return best

def month_start(conj):
    """First day of the month following conjunction `conj`, and a close-call flag."""
    day = (conj.datetime() + dt.timedelta(hours=7)).date() - dt.timedelta(days=1)
    prev = -1e9
    for _ in range(5):
        mg = margin(day, conj)
        if mg >= 0:
            return day + dt.timedelta(days=1), (mg < 0.5 or prev > -0.5)
        prev, day = mg, day + dt.timedelta(days=1)
    raise RuntimeError("criteria not met")

def conj_before(first):
    return ephem.previous_new_moon(ephem.Date(dt.datetime(first.year, first.month, first.day, 12) + dt.timedelta(days=1.5)))

rows = []
for hy, d in FITRI.items(): rows.append(("idul_fitri", d, hy, "official", "KMA", False))
for hy, d in ADHA.items():  rows.append(("idul_adha", d, hy, "official", "KMA", False))

# the criteria reproduce every official date since they were adopted (2022)
for hy in range(1443, 1448):
    assert month_start(conj_before(FITRI[hy]))[0] == FITRI[hy], hy
    assert month_start(conj_before(ADHA[hy] - dt.timedelta(days=9)))[0] == ADHA[hy] - dt.timedelta(days=9), hy

conj, hy, month = conj_before(FITRI[1447]), 1447, 10          # Syawal is month 10
while True:
    first, close = month_start(conj)
    if first.year > LAST_YEAR: break
    ev = {10: ("idul_fitri", first), 12: ("idul_adha", first + dt.timedelta(days=9))}.get(month)
    if ev and hy > 1447 and ev[1].year <= LAST_YEAR:
        if hy in SKB:
            assert SKB[hy][ev[0]] == ev[1], (hy, ev)
            rows.append((ev[0], ev[1], hy, "scheduled", "SKB", False))
        else:
            rows.append((ev[0], ev[1], hy, "projected", "MABIMS", close))
    conj = ephem.next_new_moon(ephem.Date(conj + 1))
    month += 1
    if month == 13: month, hy = 1, hy + 1

for y in range(1962, LAST_YEAR + 1):                           # Kongzili year = year + 551
    rows.append(("imlek", LunarDate(y, 1, 1).to_solar_date(), y + 551, "calendar", "Chinese calendar", False))

rows.sort(key=lambda r: (r[0], r[1]))
with open("data-raw/holidays_id.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["holiday", "date", "calendar_year", "status", "source", "close_call"])
    for r in rows: w.writerow([r[0], r[1].isoformat(), r[2], r[3], r[4], "TRUE" if r[5] else "FALSE"])
print(len(rows), "rows written")
