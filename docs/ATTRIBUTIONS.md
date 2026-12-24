# Veri ve varlık kaynakları

Bu liste uygulamadaki Ayarlar > Hakkında bölümünde de gösterilir.

## Ülke sınırları — Natural Earth

- Kaynak: [Natural Earth](https://www.naturalearthdata.com/) 1:50m Cultural
  Vectors (Admin-0 map subunits, breakaway and disputed areas, countries),
  [nvkelso/natural-earth-vector](https://github.com/nvkelso/natural-earth-vector)
  GeoJSON sürümü.
- Lisans: Kamu malı (public domain).
- Değişiklikler: Sadeleştirildi; Kırım Ukrayna'ya, Golan Tepeleri Suriye'ye
  atandı; Abhazya ve Güney Osetya Gürcistan'dan ayrıldı (bkz. `CLAUDE.md`
  §4.2).

> Made with Natural Earth. Free vector and raster map data @ naturalearthdata.com.

## Türkiye il sınırları — Natural Earth

- Kaynak: Natural Earth 1:10m Admin-1 States, Provinces (aynı GeoJSON deposu).
- Lisans: Kamu malı. Yalnızca Türkiye'nin 81 ili alındı ve sadeleştirildi
  (`tool/build_turkey_geo.dart`). İl bölge atamaları ve plaka kodları
  resmî listelerden elle yazıldı (`assets/data/tr/provinces.json`).

## YKS/KPSS soruları

`assets/data/tr/exam.json` içindeki bilgiler (tarım ürünlerinin öne çıkan
illeri, göl oluşum türleri, dağlar, iklim tipleri, genel bilgiler) ortaöğretim
coğrafya müfredatındaki yaygın bilgilerden elle derlendi; dış bir veri seti
kopyalanmadı. Göl ve dağ konumları yaklaşık koordinatlardır.

## Ülke bilgileri — Wikidata

- Kaynak: [Wikidata](https://www.wikidata.org/) (nüfus ve yılı, yüzölçümü,
  para birimleri, resmî diller). `tool/fetch_country_facts.dart` ile çekilir.
- Lisans: CC0 1.0 (kamu malı adaması).
- Değişiklikler: Elle düzeltmeler `tool/country_facts_overrides.json`
  içindedir (ana dillerin öne alınması, eski para birimlerinin çıkarılması,
  Türkçe adlar, birkaç hatalı değer).


## Futbolcular — Wikidata

- Kaynak: [Wikidata](https://www.wikidata.org/): mesleği futbolcu olan
  kişilerin "spor için ülke" (P1532) değeri ve İngilizce adı.
  `tool/fetch_footballers.dart` ile çekilir; ülke başına en çok Wikipedia
  dilinde maddesi olan 8 oyuncu seçilir.
- Lisans: CC0 1.0 (kamu malı adaması).
- Yalnızca isimler kullanılır; fotoğraf, kulüp veya federasyon logosu yoktur.
- Değişiklikler: `tool/footballers_overrides.json` (çıkarılan ülkeler ve
  oyuncular, elle eklenenler). Birleşik Krallık'ın tek bir milli takımı
  olmadığı için dışarıda bırakıldı.

## Yazı tipi — Barlow

- Kaynak: [Barlow](https://github.com/google/fonts/tree/main/ofl/barlow) ve
  Barlow Semi Condensed, Jeremy Tribby.
- Lisans: SIL Open Font License 1.1 (`assets/fonts/OFL.txt`; uygulamada
  Hakkında > Lisanslar).
- Değişiklik: Yalnızca Latin harfleri alındı (`README.md` > Yazı tipi).

## Bayraklar — flag-icons

- Kaynak: [lipis/flag-icons](https://github.com/lipis/flag-icons) v7.6.0,
  `flags/4x3` SVG'leri.
- Lisans: MIT

```text
The MIT License (MIT)

Copyright (c) 2013 Panayiotis Lipiridis

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of
the Software, and to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS
FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

## Ek bayraklar — Wikimedia Commons

flag-icons setinde bulunmayan bayraklar Wikimedia Commons'tan alındı. Hepsi
kamu malıdır. Yalnızca ölçeklenebilmeleri için `viewBox` eklendi.

| Dosya | Commons sayfası |
|---|---|
| `ncy.svg` | [Flag of the Turkish Republic of Northern Cyprus.svg](https://commons.wikimedia.org/wiki/File:Flag_of_the_Turkish_Republic_of_Northern_Cyprus.svg) |
| `sml.svg` | [Flag of Somaliland.svg](https://commons.wikimedia.org/wiki/File:Flag_of_Somaliland.svg) |
| `abh.svg` | [Flag of the Republic of Abkhazia.svg](https://commons.wikimedia.org/wiki/File:Flag_of_the_Republic_of_Abkhazia.svg) |
| `ost.svg` | [Flag of South Ossetia.svg](https://commons.wikimedia.org/wiki/File:Flag_of_South_Ossetia.svg) |

## Ses efektleri

`assets/sounds/*.wav` dışarıdan alınmadı: `tool/build_sounds.dart` ile sinüs
dalgalarından sentezlendi ve projenin parçasıdır. Lisans gerektirmez.
