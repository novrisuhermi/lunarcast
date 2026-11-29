"""Dates of moving holidays: the internal table of holiday_dates().

Writes data-raw/holidays.csv, which data-raw/holidays.R turns into
R/sysdata.rda.  Requires:
  pip install ephem lunardate korean_lunar_calendar hijridate convertdate

Calendars and sources
---------------------
Indonesia (idul_fitri, idul_adha)
  official   Decisions of the Minister of Religious Affairs after the isbat
             session (Keputusan Menteri Agama, KMA). 1962-2019: Kementerian
             Agama RI (2019), "Keputusan Menteri Agama RI: 1 Ramadan, Syawal
             dan Zulhijjah 1381 H - 1440 H / 1962 - 2019 M", Direktorat
             Jenderal Bimbingan Masyarakat Islam, Jakarta. The recapitulation
             of that book prints 16 December 2002 for 1 Syawal 1423 H, a typing
             error for 6 December 2002 (a Friday, as printed). Idul Adha
             1425 H: KMA 15/2005. 2020-2026: the KMA announced after each
             isbat session.
  scheduled  Joint ministerial decree (SKB) No. 1205/2026, 3/2026 and 2/2026
             on the national holidays of 2027.
  projected  Neo-MABIMS criteria (used by the Ministry since 2022): at sunset
             somewhere in Indonesia the apparent altitude of the Moon is at
             least 3 degrees and its geocentric elongation at least 6.4
             degrees; the month starts on the next day.
Umm al-Qura (eid_al_fitr, eid_al_adha, ramadan_start, islamic_new_year,
  mawlid, isra_miraj): the official calendar of Saudi Arabia, from the tables
  in the Python package hijridate.
Chinese calendar (chinese_new_year, lantern_festival, qingming, dragon_boat,
  mid_autumn): computed from new moons and solar terms for UTC+8 with the
  rules of the Chinese calendar (GB/T 33661-2017) and checked against the
  tables of the Python package lunardate.
Korean calendar (seollal, chuseok): tables of the Korea Astronomy and Space
  Science Institute (KASI), from the Python package korean_lunar_calendar;
  checked against the same computation for the time zone of Korea.
Vietnamese calendar (tet): the same computation for UTC+7, the time zone of
  the Vietnamese calendar since 1968.
Hindu calendar (diwali): dates distributed with the R package seasonal
  (Sax and Eddelbuettel, 2018), compiled from the US Census Bureau (genhol)
  and the Indian Ministry of Statistics and Programme Implementation.
Hebrew calendar (passover, shavuot, rosh_hashanah, yom_kippur, sukkot,
  hanukkah): arithmetic rules of the Hebrew calendar (Python package
  convertdate); the first full day of each holiday.
"""
import csv, math, datetime as dt
import ephem
from lunardate import LunarDate
from korean_lunar_calendar import KoreanLunarCalendar
from hijridate import Hijri
from convertdate import hebrew

D = dt.date
FIRST, LAST = 1950, 2050
rows = []
def add(holiday, date, cal_year, status, source, close=False):
    if FIRST <= date.year <= LAST or holiday == "idul_fitri":
        rows.append((holiday, date.isoformat(), cal_year, status, source, "TRUE" if close else "FALSE"))

# ---- Indonesia: official decisions and Neo-MABIMS projections --------------
SITES = [("Sabang", 5.894, 95.319), ("Lhoknga", 5.466, 95.242), ("Medan", 3.595, 98.672),
         ("Padang", -0.947, 100.417), ("Enggano", -5.395, 102.240),
         ("Pelabuhan Ratu", -7.030, 106.550), ("Jakarta", -6.175, 106.827),
         ("Pontianak", -0.026, 109.342), ("Yogyakarta", -7.797, 110.370),
         ("Surabaya", -7.257, 112.752), ("Denpasar", -8.650, 115.217),
         ("Makassar", -5.147, 119.432), ("Kupang", -10.178, 123.607),
         ("Manado", 1.474, 124.842), ("Ambon", -3.695, 128.181),
         ("Jayapura", -2.533, 140.717), ("Merauke", -8.493, 140.401)]
FITRI = {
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
ADHA = {
 1424: D(2004,2,1), 1425: D(2005,1,21), 1426: D(2006,1,10), 1427: D(2006,12,31), 1428: D(2007,12,20),
 1429: D(2008,12,8), 1430: D(2009,11,27), 1431: D(2010,11,17), 1432: D(2011,11,6), 1433: D(2012,10,26),
 1434: D(2013,10,15), 1435: D(2014,10,5), 1436: D(2015,9,24), 1437: D(2016,9,12), 1438: D(2017,9,1),
 1439: D(2018,8,22), 1440: D(2019,8,11), 1441: D(2020,7,31), 1442: D(2021,7,20), 1443: D(2022,7,10),
 1444: D(2023,6,29), 1445: D(2024,6,17), 1446: D(2025,6,6), 1447: D(2026,5,27)}
SKB = {1448: {"idul_fitri": D(2027,3,10), "idul_adha": D(2027,5,17)}}

def sunset(lat, lon, day):
    o = ephem.Observer(); o.lat, o.lon = str(lat), str(lon); o.elevation = 0
    o.pressure = 0; o.horizon = '-0:34'
    o.date = dt.datetime(day.year, day.month, day.day, 12) - dt.timedelta(hours=lon / 15.0)
    return o.next_setting(ephem.Sun())

def hilal(lat, lon, day):
    t = sunset(lat, lon, day)
    o = ephem.Observer(); o.lat, o.lon = str(lat), str(lon); o.elevation = 0
    o.pressure = 1010; o.temp = 27; o.date = t
    alt = math.degrees(ephem.Moon(o).alt)
    s, m = ephem.Sun(), ephem.Moon(); s.compute(t); m.compute(t)
    return alt, math.degrees(ephem.separation((s.g_ra, s.g_dec), (m.g_ra, m.g_dec))), t

def margin(day, conj):
    best = -1e9
    for _, lat, lon in SITES:
        alt, el, t = hilal(lat, lon, day)
        if t >= conj: best = max(best, min(alt - 3.0, el - 6.4))
    return best

def month_start(conj):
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

for hy, d in FITRI.items(): add("idul_fitri", d, hy, "official", "KMA")
for hy, d in ADHA.items():  add("idul_adha", d, hy, "official", "KMA")
for hy in range(1443, 1448):
    assert month_start(conj_before(FITRI[hy]))[0] == FITRI[hy], hy
    assert month_start(conj_before(ADHA[hy] - dt.timedelta(days=9)))[0] == ADHA[hy] - dt.timedelta(days=9), hy
conj, hy, month = conj_before(FITRI[1447]), 1447, 10
while True:
    first, close = month_start(conj)
    if first.year > LAST: break
    ev = {10: ("idul_fitri", first), 12: ("idul_adha", first + dt.timedelta(days=9))}.get(month)
    if ev and hy > 1447 and ev[1].year <= LAST:
        if hy in SKB:
            assert SKB[hy][ev[0]] == ev[1], (hy, ev)
            add(ev[0], ev[1], hy, "scheduled", "SKB")
        else:
            add(ev[0], ev[1], hy, "projected", "MABIMS", close)
    conj = ephem.next_new_moon(ephem.Date(conj + 1))
    month += 1
    if month == 13: month, hy = 1, hy + 1

# ---- Umm al-Qura ------------------------------------------------------------
UQ = {"ramadan_start": (9, 1), "eid_al_fitr": (10, 1), "eid_al_adha": (12, 10),
      "islamic_new_year": (1, 1), "mawlid": (3, 12), "isra_miraj": (7, 27)}
for hy in range(1369, 1477):
    for name, (m, d) in UQ.items():
        try: g = Hijri(hy, m, d).to_gregorian()
        except Exception: continue
        add(name, D(g.year, g.month, g.day), hy, "calendar", "Umm al-Qura")

# ---- Chinese, Korean and Vietnamese lunisolar calendars ----------------------
def local_date(t, tz):
    return (ephem.Date(t).datetime() + dt.timedelta(hours=tz)).date()

def sun_lon(t):
    s = ephem.Sun(); s.compute(t)
    e = ephem.Ecliptic(ephem.Equatorial(s.g_ra, s.g_dec, epoch=t), epoch=t)
    return math.degrees(e.lon) % 360.0

def term(deg, near):
    """Time at which the apparent longitude of the Sun is `deg`, near date `near`."""
    f = lambda t: (sun_lon(t) - deg + 180.0) % 360.0 - 180.0
    a = ephem.Date(dt.datetime(near.year, near.month, near.day)) - 12
    b = a + 24
    assert f(a) < 0 < f(b), (deg, near)
    for _ in range(45):
        m = 0.5 * (a + b)
        if f(m) < 0: a = m
        else: b = m
    return ephem.Date(0.5 * (a + b))

ZHONGQI = [(300, (1, 20)), (330, (2, 19)), (0, (3, 20)), (30, (4, 20)), (60, (5, 21)),
           (90, (6, 21)), (120, (7, 23)), (150, (8, 23)), (180, (9, 23)), (210, (10, 23)),
           (240, (11, 22))]
_cache = {}
def lunar_months(Y, tz):
    """Start dates and labels (month, leap) of the months from month 11 of
    year Y-1 to month 10 (or a leap 10) of year Y."""
    key = (Y, tz)
    if key in _cache: return _cache[key]
    ws1 = local_date(term(270, D(Y - 1, 12, 21)), tz)
    ws2 = local_date(term(270, D(Y, 12, 21)), tz)
    nms, t = [], ephem.Date(dt.datetime(Y - 1, 11, 1))
    while True:
        t = ephem.next_new_moon(t)
        d = local_date(t, tz)
        if d > D(Y + 1, 1, 31): break
        nms.append(d)
        t = ephem.Date(t + 1)
    m0 = max(d for d in nms if d <= ws1)
    mN = max(d for d in nms if d <= ws2)
    months = [d for d in nms if m0 <= d <= mN]
    n = len(months) - 1
    zq = [local_date(term(L, D(Y, mo, da)), tz) for L, (mo, da) in ZHONGQI]
    leap = None
    if n == 13:
        leap = next(i for i in range(1, 13) if not any(months[i] <= z < months[i + 1] for z in zq))
    labels, num = [(11, False)], 11
    for i in range(1, n):
        if i == leap: labels.append((num, True))
        else:
            num = num % 12 + 1
            labels.append((num, False))
    _cache[key] = (months[:n], labels)
    return _cache[key]

def lunar_to_solar(Y, month, day, tz):
    months, labels = lunar_months(Y, tz)
    return months[labels.index((month, False))] + dt.timedelta(days=day - 1)

CHINESE = {"chinese_new_year": (1, 1), "lantern_festival": (1, 15),
           "dragon_boat": (5, 5), "mid_autumn": (8, 15)}
bad = []
for Y in range(FIRST, LAST + 1):
    for name, (m, d) in CHINESE.items():
        mine = lunar_to_solar(Y, m, d, 8)
        ref = LunarDate(Y, m, d).to_solar_date()
        if mine != ref: bad.append((name, Y, mine, ref))
        add(name, ref, Y + 2697, "calendar", "Chinese calendar")
    add("qingming", local_date(term(15, D(Y, 4, 5)), 8), Y + 2697, "calendar", "Chinese calendar")
print("Chinese calendar, computed vs lunardate, mismatches 1950-2050:", bad)

bad = []
for Y in range(FIRST, LAST + 1):
    for name, (m, d) in {"seollal": (1, 1), "chuseok": (8, 15)}.items():
        c = KoreanLunarCalendar(); c.setLunarDate(Y, m, d, False)
        ref = D.fromisoformat(c.SolarIsoFormat())
        tz = 8.5 if 1955 <= Y <= 1961 else 9
        mine = lunar_to_solar(Y, m, d, tz)
        if mine != ref: bad.append((name, Y, mine, ref))
        add(name, ref, Y + 2333, "calendar", "KASI")
print("Korean calendar, computed vs KASI, mismatches 1950-2050:", bad)

tet = {Y: lunar_to_solar(Y, 1, 1, 7) for Y in range(1968, LAST + 1)}
for Y, d in tet.items(): add("tet", d, Y, "calendar", "Vietnamese calendar")
print("Tet 1968, 1985, 2007, 2026:", tet[1968], tet[1985], tet[2007], tet[2026])
assert (tet[1968], tet[1985], tet[2007]) == (D(1968, 1, 29), D(1985, 1, 21), D(2007, 2, 17))

# ---- Hindu: Diwali (table from the R package seasonal) -----------------------
for r in csv.DictReader(open("data-raw/diwali_seasonal.csv")):
    d = D.fromisoformat(r["date"]); add("diwali", d, d.year, "table", "seasonal")

# ---- Hebrew calendar ----------------------------------------------------------
HEB = {"passover": (1, 15, 3760), "shavuot": (3, 6, 3760), "rosh_hashanah": (7, 1, 3761),
       "yom_kippur": (7, 10, 3761), "sukkot": (7, 15, 3761), "hanukkah": (9, 25, 3761)}
for Y in range(FIRST, LAST + 1):
    for name, (m, d, off) in HEB.items():
        g = D(*hebrew.to_gregorian(Y + off, m, d))
        add(name, g, Y + off, "calendar", "Hebrew calendar")
chk = {(r[0], r[1]) for r in rows}
for h, d in [("passover", "2025-04-13"), ("rosh_hashanah", "2025-09-23"), ("yom_kippur", "2025-10-02"),
             ("hanukkah", "2025-12-15"), ("eid_al_fitr", "2025-03-30"), ("eid_al_adha", "2025-06-06"),
             ("chinese_new_year", "2026-02-17"), ("mid_autumn", "2025-10-06"), ("seollal", "2026-02-17"),
             ("chuseok", "2025-10-06"), ("qingming", "2025-04-04"), ("dragon_boat", "2025-05-31")]:
    assert (h, d) in chk, (h, d)

rows.sort(key=lambda r: (r[0], r[1]))
with open("data-raw/holidays.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["holiday", "date", "calendar_year", "status", "source", "close_call"])
    w.writerows(rows)
from collections import Counter
print(len(rows), "rows;", dict(Counter(r[0] for r in rows)))
