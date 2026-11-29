# Panduan lunarcast (Bahasa Indonesia)

Panduan ini merangkum ide dan cara pakai lunarcast dalam bahasa
Indonesia. Penjelasan lengkap ada di
[`vignette("theory")`](https://novrisuhermi.github.io/lunarcast/articles/theory.md)
dan contoh lengkap di
[`vignette("lunarcast")`](https://novrisuhermi.github.io/lunarcast/articles/lunarcast.md).

## Masalahnya: hari raya yang bergeser

Tahun Hijriah sekitar 354 hari, sedangkan tahun Masehi sekitar 365 hari.
Akibatnya Idul Fitri dan Idul Adha maju sekitar **11 hari setiap
tahun**, dan pada data bulanan efeknya pindah ke bulan sebelumnya
kira-kira setiap **2,8 tahun**. Imlek dan Paskah juga bergeser, meski
dalam rentang sekitar satu bulan.

## Model variasi kalender klasik

Model yang umum dipakai adalah regresi dengan galat ARIMA dan dummy
bulan hari raya:

Y_t = \beta_0 + \beta_1 t + S_t + \alpha V_t + N_t, \qquad V_t = 1
\text{ jika bulan } t \text{ memuat hari raya.}

Model ini berasumsi bahwa (1) hari raya hanya memengaruhi bulan yang
memuatnya, (2) efeknya sama setiap tahun, dan (3) efeknya aditif.
Ketiganya tidak berlaku pada data pencarian “sapi”: Idul Adha 31 Juli
2020 justru memuncak di Agustus, efeknya hampir nol pada 2004 lalu lebih
dari tiga kali lipat sekitar 2015–2019, dan sisa efek yang tidak
tertangkap dummy bocor ke komponen musiman sehingga muncul “puncak
hantu” di bulan lama setelah hari raya pindah bulan.

Selain dummy bulan hari raya, model klasik di lunarcast punya dua desain
kalender lain melalui argumen `design`:

- **Dummy *lead–lag*** (`design = "leadlag"`): dummy terpisah untuk
  bulan sebelum, bulan, dan bulan sesudah hari raya.
- **Jendela proporsional** (`design = "window"`; Bell dan Hillmer,
  1983): porsi hari dari sebuah jendela yang jatuh di bulan t. Bawaannya
  memakai jendela w hari sebelum Idul Adha (masa membeli hewan kurban),
  dengan w dipilih dengan AICc dari 7, 14, 21, dan 28 hari, serta
  jendela Idul Adha dan tiga hari tasyrik:

\alpha\_{\text{sebelum}}\\,\mathrm{PRE}\_t(w) + \alpha\_{\text{hari
raya}}\\,\mathrm{HOL}\_t .

Jendela proporsional memperbaiki asumsi pertama (waktu), tetapi efeknya
tetap sama setiap tahun.

## Yang dilakukan lunarcast

1.  **Regresor jendela.** Dummy diganti dengan porsi hari dalam jendela
    \[D\_{hj} + a_h,\\ D\_{hj} + b_h\] di sekitar hari raya yang jatuh
    di setiap bulan: w\_{hj,t} = \frac{\|W\_{hj} \cap
    P_t\|}{\|W\_{hj}\|}. Jendela (a_h, b_h) dipilih otomatis. Jendela
    (0, 0) sama dengan dummy klasik.
2.  **Efek multiplikatif.** Pada skala log, hari raya mengalikan level
    dengan e^{\alpha}, bukan menambah angka tetap.
3.  **Efek dua level.** Setiap kejadian punya efek sendiri \alpha\_{hj}
    (level 1), dan efek kejadian berikutnya diramal dari deret efek
    sebelumnya (level 2): \hat\alpha\_{h,J+1} = g(\hat\alpha\_{h1},
    \ldots, \hat\alpha\_{hJ}), dengan g dipilih dari rata-rata,
    rata-rata tertimbang, *random walk*, SES, atau damped Holt lewat
    validasi silang. Pilihan lain adalah model *local level*
    (`level2 = "local"`) yang memperhitungkan galat baku setiap efek.
4.  **Struktur tren dan musiman.** Jenis tren ditentukan uji KPSS: tren
    stokastik selalu menjadi kandidat, sedangkan tren deterministik
    hanya bila uji menunjukkan deret stasioner di sekitar tren. Musiman
    (tanpa musiman, Fourier, dummy, atau SARMA) dipilih lewat ramalan
    satu tahun ke depan dari beberapa titik asal (validasi silang).
    Aturan satu galat baku memilih struktur paling sederhana yang
    galatnya masih dalam satu galat baku dari yang terbaik.
5.  **Outlier (opsional).** AO, LS, dan TC dideteksi di luar periode
    hari raya.

Model klasik adalah kasus khusus lunarcast: skala asli, jendela (0, 0),
efek konstan, satu hari raya, dan struktur yang ditetapkan.

## Instalasi

\
[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"lunarcast"``)`\
\
`# versi pengembangan`\
`# install.packages("pak")`\
`pak``::`[`pak`](https://rdrr.io/pkg/pak/man/pak.html)`(``"novrisuhermi/lunarcast"``)`

## Contoh pemakaian

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`lunarcast`](https://novrisuhermi.github.io/lunarcast/)`)`\
`hol`` ``<-`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha  ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_adha"``)``,`\
`            fitri ``=`` `[`holiday_dates`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)`(``"idul_fitri"``)``)`

[`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md)
memuat tanggal Idul Adha (sejak 2004), Idul Fitri, dan Imlek (sejak
1962) sampai 2050. Tanggal yang sudah lewat adalah ketetapan Menteri
Agama setelah sidang isbat, tahun depan mengikuti SKB hari libur
nasional, dan tahun-tahun berikutnya adalah proyeksi dengan kriteria
MABIMS yang masih bisa bergeser satu hari. Status dan sumber setiap
tanggal dapat dilihat dengan
`holiday_dates("idul_fitri", details = TRUE)`.

Spesifikasi otomatis penuh cukup dengan `lunarcast(sapi, hol)` (sekitar
satu menit). Agar contoh ini cepat, jendela, tipe efek, dan struktur
ditetapkan sesuai hasil pemilihan otomatis pada data `sapi`:

\
`fit`` ``<-`` `[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, ``hol``,`\
`                 window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``3``, ``7``)``, fitri ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``28``, ``3``)``)``,`\
`                 effect ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` ``"two-level"``, fitri ``=`` ``"constant"``)``,`\
`                 trend ``=`` ``"stochastic"``, season ``=`` ``"none"``)`\
`fit`\
`#> lunarcast: Regression with ARIMA(5,1,1) errors | AICc = -281.2 `\
`#> Structure (fixed): stochastic + none, d = 1`\
`#> `\
`#> adha: two-level effect, window [-3, +7] days, level 2 = wmean (CV-RMSE 0.12)`\
`#>       event  alpha     se ratio`\
`#>  2004-02-01 -0.228 0.1923 0.796`\
`#>  2005-01-21  0.139 0.1118 1.149`\
`#>  2006-01-10 -0.188 0.1045 0.829`\
`#>  2006-12-31 -0.422 0.2084 0.656`\
`#>  2007-12-20  0.220 0.0995 1.246`\
`#>  2008-12-08  0.269 0.0995 1.309`\
`#>  2009-11-27  0.536 0.1411 1.709`\
`#>  2010-11-17  0.524 0.1005 1.689`\
`#>  2011-11-06  0.606 0.1005 1.832`\
`#>  2012-10-26  0.861 0.1206 2.366`\
`#>  2013-10-15  0.973 0.0999 2.645`\
`#>  2014-10-05  0.886 0.1002 2.424`\
`#>  2015-09-24  1.089 0.1124 2.970`\
`#>  2016-09-12  1.141 0.0995 3.129`\
`#>  2017-09-01  1.317 0.1177 3.733`\
`#>  2018-08-22  1.123 0.0994 3.073`\
`#>  2019-08-11  1.152 0.1003 3.164`\
`#>  2020-07-31  1.025 0.1278 2.787`\
`#>  2021-07-20  1.000 0.0994 2.718`\
`#>  2022-07-10  0.957 0.0998 2.604`\
`#>  2023-06-29  1.149 0.1215 3.155`\
`#>  2024-06-17  0.891 0.0995 2.438`\
`#>  2025-06-06  0.855 0.1012 2.350`\
`#> `\
`#> fitri: constant effect, window [-28, +3] days`\
`#>  alpha     se ratio`\
`#>   0.16 0.0298  1.17`

Kolom `ratio` adalah efek multiplikatif setiap Idul Adha. Grafik efek
per kejadian beserta ramalan untuk kejadian berikutnya:

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fit``)`

![](panduan-indonesia_files/figure-html/unnamed-chunk-3-1.png)

Ramalan 13 bulan ke depan, termasuk Idul Adha 27 Mei 2026:

\
`fc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``)`\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``fc``, include ``=`` ``60``)`

![](panduan-indonesia_files/figure-html/unnamed-chunk-4-1.png)

\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``ramalan ``=`` ``fc``$``mean``, bawah ``=`` ``fc``$``lower``[``, ``"95%"``]``, atas ``=`` ``fc``$``upper``[``, ``"95%"``]``)``, ``1``)`\
`#>          ramalan bawah atas`\
`#> Dec 2025    20.8  16.1 26.9`\
`#> Jan 2026    21.5  15.9 29.0`\
`#> Feb 2026    22.5  16.2 31.3`\
`#> Mar 2026    24.2  17.3 33.8`\
`#> Apr 2026    21.3  15.1 30.0`\
`#> May 2026    45.3  31.5 65.0`\
`#> Jun 2026    30.0  21.1 42.9`\
`#> Jul 2026    21.0  14.7 29.9`\
`#> Aug 2026    21.0  14.6 30.2`\
`#> Sep 2026    21.0  14.6 30.4`\
`#> Oct 2026    21.1  14.5 30.7`\
`#> Nov 2026    21.1  14.4 31.0`\
`#> Dec 2026    21.1  14.3 31.2`

Skenario: bagaimana jika Idul Adha berikutnya menggandakan level?

\
`sc`` ``<-`` `[`forecast`](https://rdrr.io/pkg/generics/man/forecast.html)`(``fit``, h ``=`` ``13``, level2 ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`log`](https://rdrr.io/r/base/Log.html)`(``2``)``)``)`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``model ``=`` ``fc``$``mean``, skenario ``=`` ``sc``$``mean``)``[``5``:``7``, ``]``, ``1``)`\
`#>      model skenario`\
`#> [1,]  21.3     21.3`\
`#> [2,]  45.3     36.5`\
`#> [3,]  30.0     26.8`

## Model klasik dan perbandingan

\
`m6`` ``<-`` `[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``sapi``, ``hol``$``adha``, trend ``=`` ``"stochastic"``, season ``=`` ``"stochastic"``)`\
`m6`\
`#> Classical calendar variation model: stochastic trend + stochastic seasonality `\
`#> Calendar design: holiday dummy `\
`#> Regression with ARIMA(1,1,1)(1,0,2)[12] errors | AICc = 1708.9 `\
`#> Holiday effects (same every year, original scale):`\
`#>     term estimate   se`\
`#>  holiday    18.92 2.01`

Model yang sama dengan jendela proporsional, di sini 14 hari sebelum
Idul Adha serta hari raya dan tiga hari tasyrik (secara bawaan panjang
jendela sebelum hari raya dipilih otomatis dengan AICc):

\
`m6w`` ``<-`` `[`calvar_classic`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md)`(``sapi``, ``hol``$``adha``, trend ``=`` ``"stochastic"``, season ``=`` ``"stochastic"``,`\
`                      design ``=`` ``"window"``,`\
`                      window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``before ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``14``, ``-``1``)``, holiday ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``3``)``)``)`\
`m6w`\
`#> Classical calendar variation model: stochastic trend + stochastic seasonality `\
`#> Calendar design: proportional windows: before [-14, -1] days, holiday [0, +3] days `\
`#> Regression with ARIMA(2,1,2)(2,0,0)[12] errors | AICc = 1654 `\
`#> Holiday effects (same every year, original scale):`\
`#>     term estimate    se`\
`#>   before    5.895 2.185`\
`#>  holiday   22.082 1.651`

Enam struktur dikali tiga desain menghasilkan 18 model, yang dapat
diestimasi sekaligus dengan
`calvar_classic_all(sapi, hol$adha, design = c("dummy", "leadlag", "window"))`.

Di
[`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)
sendiri, satu hari raya juga dapat diberi beberapa jendela proporsional
dengan efek masing-masing, misalnya 14 hari sebelum Idul Adha dan hari
raya beserta hari tasyrik:

\
[`lunarcast`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md)`(``sapi``, ``hol``[``"adha"``]``,`\
`          window ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``adha ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``before ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``-``14``, ``-``1``)``, holiday ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``3``)``)``)``)`

Pada evaluasi *rolling origin* 14 tahun (2012–2025) untuk data `sapi`,
jendela proporsional memperbaiki semua struktur klasik, tetapi galat di
bulan hari raya hampir tidak berubah karena efeknya tetap sama setiap
tahun. lunarcast, yang membiarkan efek berubah antarkejadian,
menghasilkan galat yang jauh lebih kecil, terutama di bulan hari raya.
Angka dan rinciannya ada di artikel [From the classical model to
lunarcast](https://novrisuhermi.github.io/lunarcast/articles/classic-vs-lunarcast.html).

## Fungsi utama

| Fungsi | Kegunaan |
|:---|:---|
| [`lunarcast()`](https://novrisuhermi.github.io/lunarcast/reference/lunarcast.md) | model variasi kalender dua level otomatis |
| [`forecast()`](https://rdrr.io/pkg/generics/man/forecast.html) | ramalan dan skenario |
| [`holiday_effects()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_effects.md) | tabel efek per kejadian |
| [`calvar_classic()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic.md), [`calvar_classic_all()`](https://novrisuhermi.github.io/lunarcast/reference/calvar_classic_all.md) | model variasi kalender klasik m1–m6 dengan desain dummy, *lead–lag*, atau jendela proporsional |
| [`holiday_dates()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_dates.md), [`easter_dates()`](https://novrisuhermi.github.io/lunarcast/reference/easter_dates.md) | tanggal hari raya |
| [`holiday_window()`](https://novrisuhermi.github.io/lunarcast/reference/holiday_window.md) | regresor jendela |
| [`rolling_origin()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_origin.md), [`rolling_summary()`](https://novrisuhermi.github.io/lunarcast/reference/rolling_summary.md) | evaluasi *rolling origin* |
| [`forecast_accuracy()`](https://novrisuhermi.github.io/lunarcast/reference/forecast_accuracy.md) | RMSE, MAE, MAPE, sMAPE |
