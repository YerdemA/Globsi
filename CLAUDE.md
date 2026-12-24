# Globsi — Claude Code Proje Rehberi

Globsi, Android için çevrimdışı çalışan bir coğrafya öğrenme uygulamasıdır. Kullanıcı ülkelerin konumlarını döndürülebilir bir küre üzerinde keşfeder, bayrakları öğrenir ve iki pratik moduyla kendini test eder.

- **Geliştirici:** Yusuf Erdem Aykaç (GitHub: `YerdemA`)
- **Paket adı:** `com.yerdema.globsi`
- **Platform:** Android (minSdk 26, Android 8.0; yalnızca vektör adaptif ikon) ve web (GitHub Pages, PWA, reklamsız; `/Globsi/app/`)
- **Diller:** Türkçe (varsayılan) + İngilizce
- **Hedef:** Küçük APK boyutu, akıcı performans, sade ve anlaşılır arayüz, kullanıcıyı rahatsız etmeyen reklam

Bu dosya projenin kalıcı kararlarını içerir. Aşamalı iş planı `docs/ROADMAP.md` dosyasındadır. Her oturumda önce kökteki `DURUM.md` dosyasına (önceki / şu anki / sonraki adım), sonra ROADMAP'teki güncel aşamaya bak. Her iş adımının sonunda `DURUM.md` güncellenir.

---

## 1. İlk sürüm kapsamı (v1.0)

1. **Küre (Keşfet):** Döndürülebilir, yakınlaştırılıp uzaklaştırılabilir 3B görünümlü dünya küresi. Bir ülkeye dokununca ülke vurgulanır ve alttan bir **bilgi kartı** açılır: ülke adı, bayrak, başkent, kıta.
2. **Bayrak öğrenme modu:** İki alt görünüm:
   - **Liste/ızgara:** Kıtaya göre gruplu bayraklar. Dokununca detay açılır.
   - **Kart çevirme:** Bayrak gösterilir, dokununca kart çevrilip ülke adı ve kısa bilgi çıkar, kaydırarak sonrakine geçilir. Kıta seçilebilir.
3. **Harita pratiği:** Kürede rastgele bir ülke vurgulanır ve 4 isim şıkkı sunulur. Kullanıcı seçer, doğru cevap gösterilir.
4. **Bayrak pratiği:** Rastgele bir bayrak gösterilir ve 4 isim şıkkı sunulur. Kullanıcı seçer, doğru cevap gösterilir.

**Kapsam dışı (v1.0):** Hesap/giriş, bulut senkronizasyonu, iOS, çevrimiçi skor tablosu, sesli içerik, uygulama içi satın alma.

---

## 2. Teknoloji yığını

| Alan | Seçim |
|---|---|
| Framework | Flutter (en güncel stable), Dart null-safety. Material/Cupertino widget'ları `material_ui` / `cupertino_ui` paketlerinden (`package:flutter/material.dart` kullanılmaz) |
| Durum yönetimi | `flutter_riverpod` |
| Yönlendirme | `go_router` |
| Bayrak çizimi | `vector_graphics` (SVG'ler derlemede `vector_graphics_compiler` asset transformer'ı ile ikili formata çevrilir; çalışma anında SVG ayrıştırıcı yok). Seçenekler: `--no-optimize-overdraw` (açıkken dosyalar büyür ve Sırbistan armasında siyah lekeler çıkar) ve `--use-half-precision-control-points`; görünüm `test/data/flag_compile_options_test.dart` ile denetlenir |
| Yerel kayıt | `shared_preferences` (istatistik JSON olarak). İhtiyaç büyürse Hive'a geçilebilir. |
| Yerelleştirme | `flutter_localizations` + `intl`, ARB dosyaları (`lib/l10n/app_tr.arb`, `app_en.arb`) |
| Reklam | `google_mobile_ads` + Google UMP onay akışı |
| Test | `flutter_test`, mantık katmanı için birim testleri |

Yeni bir paket eklemeden önce gerekli olup olmadığını sorgula. APK boyutu önemlidir. Küre çizimi için harici 3B/WebView paketi **kullanılmaz**.

---

## 3. Klasör yapısı

```
lib/
  main.dart
  app/                 # MaterialApp, tema, router, l10n kurulumu
  core/
    geo/               # projeksiyon matematiği, rotasyon, hit-test (saf Dart, Flutter'a bağımsız)
    data/              # varlık yükleme, modeller, repository'ler
    stats/             # yerel istatistik modeli ve servisi
    ads/               # reklam servisi ve sıklık kontrolü
    ui/                # birden çok özellikte kullanılan küçük widget'lar (ör. FlagImage)
  features/
    globe/             # küre ekranı, GlobePainter, bilgi kartı
    flags_learn/       # liste/ızgara + kart çevirme
    practice/          # ortak pratik motoru + harita/bayrak modları + tur özeti
    settings/          # dil, istatistik sıfırlama, gizlilik/onay
    stats/             # istatistik ekranı
  l10n/
assets/
  geo/countries.geo.bin   # (veya .json) sadeleştirilmiş sınır verisi
  data/countries.json     # ülke meta verisi
  flags/*.svg             # ISO kodlu bayraklar
tool/
  build_geo_data.dart     # ham GeoJSON → uygulama formatı dönüştürücü
docs/
  ROADMAP.md
  ATTRIBUTIONS.md         # veri/varlık lisansları
test/
```

**Kural:** `core/geo` ve pratik motorunun mantığı UI'dan bağımsız, saf Dart olmalı ve birim testleriyle doğrulanmalıdır.

---

## 4. Veri

### 4.1 Kaynaklar ve lisanslar
- **Sınırlar:** Natural Earth Admin-0, **1:50m** ölçeği (kamu malı). Geometri `map_subunits` katmanından, Golan/Abhazya/Güney Osetya iç hatları `breakaway_disputed_areas` katmanından, etiket noktaları `countries` katmanından alınır. 1:110m küçük ülkeleri içermediği için kullanılmaz.
- **Bayraklar:** `lipis/flag-icons` SVG seti (MIT), v7.6.0. Yalnızca ihtiyaç duyulan 4x3 SVG'ler kopyalanır (`tool/copy_flags.dart`). Sette olmayan KKTC, Somaliland, Abhazya ve Güney Osetya bayrakları Wikimedia Commons'tan (kamu malı) alınıp `tool/flags_extra/` içinde tutulur.
- **Futbolcular:** Wikidata (CC0), `tool/fetch_footballers.dart`.
- **Ülke bilgileri:** Nüfus (ve yılı), yüzölçümü, para birimleri ve resmî diller Wikidata'dan (CC0) `tool/fetch_country_facts.dart` ile çekilir. Elle düzeltmeler `tool/country_facts_overrides.json` içindedir ve Wikidata'nın önüne geçer; diller ana dil önce sıralanır, kartta ilk 3 gösterilir.
- Tüm kaynaklar `docs/ATTRIBUTIONS.md` dosyasında ve uygulamanın Ayarlar > Hakkında bölümünde belirtilir.

### 4.2 Ülke kapsamı
- 193 BM üyesi + Vatikan + Filistin = **195**
- **Tartışmalı/kısmen tanınan ülkeler de dahil:** Kosova, Tayvan, KKTC, Batı Sahra (SADR), Somaliland, Abhazya, Güney Osetya. Toplam **202**. Kesin liste `countries.json` içinde `status` alanıyla tutulur. Özel kodlar: `XK` Kosova, `NCY` KKTC, `SML` Somaliland, `ABH` Abhazya, `OST` Güney Osetya.
- **Sınır kararı (2026-10-28):** Natural Earth varsayılan görüşü temel alınır; fiili kontrolün BM görüşünden ayrıldığı yerlerde BM görüşü uygulanır. 1:50m ölçeğinde POV geometri varyantı olmadığı için düzeltmeler `tool/build_geo_data.dart` içinde yapılır:
  - **Kıbrıs/KKTC:** NE varsayılanı. KKTC ayrı poligon, aralarında sınır çizgisi var.
  - **Kırım → Ukrayna** (NE'de Rusya alt birimi `RUC`).
  - **Golan Tepeleri → Suriye** (NE'de İsrail'e bağlı; İsrail ateşkes hattından bölünür).
  - **Abhazya ve Güney Osetya** Gürcistan'dan ayrı ülke olarak bölünür.
  - Diğer tüm sınırlar (Keşmir, Batı Sahra vb.) NE varsayılanıdır. Yeni bir istisna eklenmeden önce kullanıcıya sorulur.

### 4.3 `countries.json` şeması
```json
{
  "id": "TR",              // ISO 3166-1 alpha-2; resmi kodu olmayanlarda özel kod (ör. "XK" Kosova, "NCY" KKTC)
  "iso3": "TUR",
  "name": { "tr": "Türkiye", "en": "Türkiye" },
  "capital": { "tr": "Ankara", "en": "Ankara" },
  "continent": "europe",   // africa | asia | europe | north_america | south_america | oceania
  "status": "un_member",   // un_member | observer | partially_recognized
  "difficulty": 1,          // 1 kolay, 2 orta, 3 zor
  "isTiny": false,          // alan < 3000 km² (araç üretir); küçük ülke işaretleme ve zorluk mantığı için
  "centroid": [39.0, 35.0], // [lat, lon], kameranın döneceği ve dairenin çizileceği nokta (araç üretir, her zaman ülkenin içinde)
  "flag": "tr.svg",
  "similarTo": ["TN"],      // karıştırılabilir bayraklar (şık üretimi için ipucu, elle)
  "neighbors": ["GE", "SY"], // kara sınırı komşuları (araç üretir)
  "population": 85372377,   // Wikidata (fetch_country_facts üretir)
  "populationYear": 2024,
  "areaKm2": 783562,        // 100 km² altında 2 ondalık
  "currencies": [{ "code": "TRY", "name": { "tr": "Türk lirası", "en": "Turkish lira" } }],
  "languages": [{ "tr": "Türkçe", "en": "Turkish" }]
}
```

Kıta ataması tutarlı olmalı. İki kıtalı ülkeler tek bir birincil kıtaya atanır: **Türkiye → europe**, Rusya → europe, Kıbrıs ve KKTC → europe, Kazakistan → asia, Gürcistan/Ermenistan/Azerbaycan/Abhazya/Güney Osetya → asia, Mısır → africa, Panama ve Karayipler → north_america. Zorluk etiketleri ilk aşamada nüfus, alan ve tanınırlığa göre elle/yarı otomatik belirlenir.

### 4.4 Geo veri hattı (`tool/build_geo_data.dart`)
1. Ham Natural Earth GeoJSON'u oku (indirme talimatı `README.md`). Koordinatlar mikro-dereceye yuvarlanır, ~3 m'den yakın köşeler birleştirilir ki komşu sınırlar birebir eşleşsin.
2. §4.2 sınır kararlarını uygula.
3. Topolojiye duyarlı Douglas–Peucker sadeleştirmesi (mapshaper gibi): halkalar komşularla paylaşılan yaylara bölünür, her yay bir kez sadeleştirilir; böylece komşular arasında boşluk/örtüşme olmaz. Küçük halkalar çökmesin diye sadeleştirilmez. Varsayılan tolerans 0.01° (~1 km). Hedef: tüm sınır verisi **< 1.5 MB** (şu an ~1.0 MB).
4. Float32 kodlu kompakt ikili formata yaz (`lib/core/geo/geo_codec.dart` formatı belgeler): ülkeler + seçilemeyen diğer karalar (Grönland, Antarktika vb., id `_` + NE kodu), poligon başına bounding box, ayrıca bir kez saklanan sınır çizgileri (kıyı/kara, sahip ülkeler). Aynı ülke içindeki hatlar (ör. Kırım) ve antimeridyen/kutup kesim çizgileri sınır olarak yazılmaz.
5. `countries.json` içindeki üretilen alanlar (`centroid`, `isTiny`, `neighbors`) güncellenir.
6. Çıktı `assets/geo/` altına yazılır. Ham veri repoya eklenmez (`.gitignore`).

---

## 5. Küre çizimi (en kritik teknik bölüm)

- **Yöntem:** Ortografik projeksiyon + `CustomPainter`. Küre bir daire, ülkeler bu dairenin içine projekte edilmiş poligonlar.
- **Rotasyon:** Merkez enlem/boylam (`centerLat`, `centerLon`) ile tutulur. Sürükleme hareketi bu değerleri değiştirir. Bırakınca hafif bir atalet (fling) animasyonu olur. Enlem ±90° ile sınırlanır.
- **Zoom:** Pinch ile ölçek 1.0–~40x arası. Yakın zoomda Vatikan ve Monako gibi ülkeler seçilebilir olmalı.
- **Görünürlük:** Arka yarıküredeki noktalar (merkez ile açısal mesafe > 90°) kırpılır. Ufuk çizgisinde poligonlar düzgün kesilmeli.
- **Performans:**
  - Görünmeyen ülkeleri önce bounding box testiyle ele. Kürede bu, poligon başına önceden hesaplanmış **sınırlayıcı küresel başlık** (merkez vektör + açısal yarıçap) ile yapılır; antimeridyende de çalışır ve yakın zoomda ekran dışını da eler.
  - Projeksiyonu her karede tüm noktalar için yeniden hesaplama, sadece görünür ülkeler için yap. Köşeler yüklemede bir kez birim vektöre çevrilir; karede yalnızca 3×3 rotasyon yapılır.
  - **Ayrıntı seviyeleri (LOD):** Yüklemede her halka/sınır için 0.03°, 0.1°, 0.2° toleranslı kaba kopyalar üretilir (`level_of_detail.dart`); hatası ≤ 0.7 px olan en kaba seviye kullanılır. Ayrıca yarım pikselden yakın ardışık noktalar atlanır.
  - Dolgular renk grubu başına tek even-odd `Path` olarak çizilir; komşular farklı renk alır (DSatur boyama).
  - `Path` nesnelerini rotasyon değişmediği sürece önbelleğe al (`GlobePathCache`). `RepaintBoundary` kullan.
  - Geometri hazırlığı (~100 ms) `Isolate.run` ile arka planda yapılır.
  - Hedef: orta segment Android cihazda sürükleme sırasında 60 fps.
- **Hit-test:** Dokunulan ekran noktasını ters projeksiyonla enlem/boylama çevir, sonra point-in-polygon ile ülkeyi bul. Küçük ülkeler için centroid'e yakınlık toleransı uygula: 24 dp; dokunuş başka bir ülkenin üstündeyse yarısı (Roma'ya dokunmak Vatikan'ı seçmesin).
- **Ülke isimleri:** Keşfet'te yakınlaşınca (zoom 1.5'tan itibaren) ekranın ortasındaki ülkelerin adları dokunmadan görünür; çakışmada merkeze yakın olan kalır (`core/geo/country_labels.dart`, `features/globe/globe_labels.dart`). Harita pratiğinde gösterilmez, cevabı ele verir.
- **Küçük ülkeler:** `isTiny: true` olan ülkeler vurgulandığında etrafına renkli bir daire çizilir. Harita pratiğinde kamera ülkeye döner; çevre görünsün diye yakınlaşma zoom 6 ile sınırlıdır.
- **Animasyonlu odaklama:** `focusOn(countryId)` fonksiyonu küreyi centroid'e döndürür ve gerekirse yakınlaşır (harita pratiği ve bilgi kartı için ortak). Varsayılan: ülke ekranın ~%10'undan küçük görünecekse yakınlaşır. Harita pratiği (`MapPrompt`) ülkeyi ~%24 ile çerçeveler ve küçük ülkelerde yakınlaşmayı sınırlar ki çevresi görünsün.

---

## 6. Pratik motoru

- Tur: **10 soru**. Tur sonunda skor özeti ve yanlış cevaplanan ülkelerin listesi gösterilir (listeden ülkeye dokununca bilgi kartı açılır).
- **Filtreler** (tur başlamadan seçilir):
  - Kıta: tümü veya bir/birden fazla kıta
  - Zorluk: kolay / orta / zor / karışık
  - Benzer şıklar: açıkken yanlış şıklar aynı kıtadan, komşu ülkelerden veya `similarTo` listesinden seçilir. Kapalıyken havuzdan rastgele seçilir.
    - Öncelik sırası: bayrak modunda `similarTo` → komşular → aynı kıta; harita modunda komşular → aynı kıta (bayrak benzerliği haritada anlamsız). Havuz 4'ten küçükse şıklar tüm ülkelerden tamamlanır.
- Bir turda aynı ülke iki kez sorulmaz. Şıklar karıştırılır ve şık listesinde tekrar olmaz.
- Filtre sonucu havuzda 10'dan az ülke kalırsa tur kısaltılır ve kullanıcıya bildirilir.
- Cevaptan sonra: doğru şık yeşil, yanlış seçilen kırmızı. "Devam" ile sonraki soruya geçilir (otomatik geçiş yok).
- **Akıllı tekrar:** `core/stats/review_schedule.dart` (Leitner kutuları, mod başına; `shared_preferences` anahtarı `review`, istatistik sıfırlanınca o da silinir). Yanlış → kutu 0, doğru → bir üst kutu; ağırlıklar 6 / 3 / 1.5 / 1 / 0.5, vakti gelen ülke ×2, hiç sorulmamış 1. `QuestionGenerator.weight` ile ağırlıklı çekiliş yapılır.
- Motor saf Dart'tır (`QuestionGenerator`, `RoundState`) ve rastgelelik testlerde sabitlenebilmesi için `Random` enjekte edilir. Konum: `lib/features/practice/engine/`.
- Turdan geri tuşuyla çıkmak onay ister. Özetten "Tekrar oyna" (aynı filtre), "Filtreleri değiştir" ve "Ana menü".
- Filtreler mod başına `shared_preferences` içinde hatırlanır (`practiceFilter.<mod>`).
- **Başkent pratiği** (`capital`): ülke (bayrak + ad) gösterilir, şıklar başkent adlarıdır; aynı başkent adını paylaşan ülkeler (Lefkoşa) aynı soruda şık olmaz.
- **Haritada bul** (`find`): ülke adı verilir, kullanıcı küreye dokunup onaylar (`Question.openAnswer`, şık yok, "benzer şıklar" yok). Cevaptan sonra küre doğru ülkeye döner. Cevaptan önce seçilen ülkenin adı yazılmaz. "Kıtayı göster" ipucu cevabın kıtasını kürede tek dış çizgiyle çerçeveler (`GlobeView.outlineIds`); puanı etkilemez.
- **Günün Soruları** (kodda daily challenge; `engine/daily_challenge.dart`, `daily_screen.dart`): tohum `yyyymmdd`, 4 bayrak + 3 harita + 3 başkent sorusu, şık üretimi "benzer şıklar" açık; akıllı tekrar ağırlığı kullanılmaz (herkese aynı sorular). Günde ilk sonuç saklanır (`daily` anahtarı), tekrar oynanmaz. Banner yalnızca özet ekranında olur, interstitial gösterilmez. Takvim ve günlük seri giriş ekranındadır.
- **Soru tipleri:** Bayrak Pratiği'nde "Bayrağı tanı" (`flag`) / "Bayrağı seç" (`flagPick`, ad verilir, 2×2 bayrak; şıklar ekran okuyucuya numarayla okunur), Sınır Komşuları'nda "Tüm komşular" (`neighbors`) / "Komşu olmayan" (`oddNeighbor`: 3 komşu + 1 komşu olmayan; benzer şıklar açıkken komşunun komşusu). Seçici kurulum ekranında, son seçim `practiceType.<grup>` ile hatırlanır. `Question.asked` istatistikte sayılan ülkedir (komşu olmayan sorusunda `subject`).
- **Futbol** (`football`): bayrak + ülke adı, şıklar dört ülkenin birer futbolcusu (`Question.optionLabels`); cevaptan sonra her oyuncunun ülkesi yazılır. Havuz yalnızca oyuncusu olan ülkeler. Veri `assets/data/footballers.json` (`tool/fetch_footballers.dart`, Wikidata P1532; düzeltmeler `tool/footballers_overrides.json`). Fotoğraf/logo yok.
- **Sınır Komşusu Modu** (`engine/neighbor_round.dart`): kara komşusu olmayanlar sorulmaz; şık sayısı 2 × komşu (en az 4), yanlış şıklar önce komşuların komşuları, sonra en yakın ülkeler. Puan `doğru / (komşu + yanlış)`; tur skoru ve istatistikte "doğru" tam isabettir. "Benzer şıklar" bu modda yoktur.

---

## 6.1 Ekip Modu (Ajan / Subay)

- Tek telefonla elden ele oynanan çevrimdışı grup oyunu: `features/party/`. Motor saf Dart: `engine/party_game.dart` (`PartyGame`, değişmez durum, `Random` enjekte).
- 3–12 oyuncu. Bir kişi Ajan, kalanlar Subay; Subaylar aynı ülkeyi (ad + bayrak) görür, Ajan görmez. Roller sırayla gösterilir, arada 5 saniyelik boş geri sayım olur; uygulama arka plana giderse rol gizlenir.
- Sorular `assets/data/party_questions.json` (TR/EN, ülkeden bağımsız). Havuz bitince sıra baştan döner.
- 3. sorudan sonra her sorunun ardından eleme. Oylama sözlü yapılır, uygulamaya yalnızca elenen girilir ve rolü uygulama açıklar. **Pas** hakkı vardır; oy eşitliği de pas sayılır.
- Ajan elenirse ülkeyi arama listesinden tahmin eder: bilirse Ajan, bilemezse Subaylar kazanır. Tek Subay kalırsa Ajan kazanır.
- Ülke havuzu varsayılan zorluk 1–2, isteğe bağlı zorlar da. İstatistik tutulmaz, reklam gösterilmez.

## 6.2 YKS/KPSS Türkiye coğrafyası

- **Türkiye Haritası** (Öğrenme Modları; `features/turkey/turkey_explore_screen.dart`, ile dokununca ad, plaka, bölge) ve **YKS/KPSS Coğrafya** (Pratik Modları; `exam_screen.dart`).
- Harita: ayrı bir düz harita yok; küre Türkiye'ye dönük ve yakın (`turkeyCameraFor`, ekrana sığacak yakınlıkta) çizilir. İller `assets/geo/turkey.geo.bin` (Natural Earth 1:10m admin-1, `tool/build_turkey_geo.dart`), çevredeki dünya `GlobeView.backdrop` ile tek renk çizilir (dünya verisindeki `TR` atlanır). İl kimliği iki haneli plaka (`"06"`). Göller (1:10m lakes) `~` ile başlayan seçilemeyen ögelerdir ve su rengiyle çizilir (`isWater`).
- İller ve bölgeler: `assets/data/tr/provinces.json` (`Province`, `Region`).
- Sorular: `assets/data/tr/exam.json` (konular: iller (veriden üretilir), tarım ürünleri, iklim tipleri, göller, dağlar, boğaz/körfezler + elle yazılmış genel bilgiler). Motor saf Dart: `engine/exam_data.dart`, `engine/exam_round.dart` (`ExamQuestionGenerator`, `Random` enjekte). Soru türleri: haritada gösterileni bil (4 şık), haritada bul (ile dokun, ad cevaptan önce yazılmaz), özellik sorusu ("hangi bölgede", "oluşum türü"), ters soru ("plakası 34 olan il"), elle yazılmış soru. Konular sırayla soru verir; az ögeli konu (iklim) aynı ögeyi başka soru türüyle tekrar sorabilir.
- Seçilen konular `examTopics` ile hatırlanır. İstatistik konu başınadır (`exam_stats.dart`, anahtar `examStats`, İstatistik ekranında), akıllı tekrar `review` içinde `exam` modudur. `alsoIn`: haritada bul sorusunda ayrıca kabul edilen iller; `avoid`: tartışmalı olduğu için yanlış şık yapılmayan değerler. Banner yalnızca özet ekranında.
- Yeni bilgi eklerken yalnızca ders kitaplarında yerleşik, tartışmasız bilgiler kullanılır; emin olunmayan sınıflandırma (ör. dağların oluşum türü dörtten az seçenekli) elle yazılmış soru olarak eklenir.

## 7. İstatistik (yalnızca cihazda)

- Ülke ve mod bazında doğru/yanlış sayıları
- Mod ve filtre kombinasyonu başına en iyi tur skoru
- Toplam tamamlanan tur sayısı (reklam sıklığı da bunu kullanır)
- Ayarlar'dan "İstatistikleri sıfırla" seçeneği
- **Rozetler:** `features/stats/badges.dart` (saf) istatistik ve günlük geçmişten hesaplanır, ayrıca saklanmaz. Yeni kazanılan rozet tur özetinde gösterilir; tüm rozetler İstatistik ekranının sonunda. Sıfırlama istatistik, akıllı tekrar ve günlük geçmişi birlikte siler.
- Hesap yok, veri cihazdan çıkmaz
- Uygulama: `core/stats/practice_stats.dart` (saf model) + `StatsService` (Riverpod Notifier). Tüm veri `shared_preferences` içinde tek bir JSON değeri (`stats`, `version: 1`); bozuk/eski veri boş istatistikle açılır. Tur, son sorudan "Sonuçları gör"e basılınca kaydedilir. Ekran: ana menüdeki grafik ikonu → `/stats`.

---

## 8. Reklam politikası (kesin kurallar)

Amaç: gelir elde ederken kullanıcıyı kaçırmamak.

1. **Soru ekranlarında ve küre etkileşimi sırasında hiçbir reklam gösterilmez.**
2. **Banner:** Ana menü, bayrak listesi ve tur özeti ekranlarının altında tek adaptive banner (en fazla 60 dp yükseklik; büyük "large anchored" boyut kullanılmaz). Küre, kart çevirme ve pratik soru ekranlarında banner yok.
3. **Interstitial (tam ekran):** Çok nadir (karar 2026-10-29). Yalnızca tur özeti ekranından çıkarken, **en az 5 tamamlanmış turda bir**, en az **10 dakika** aralıkla, **oturum başına en fazla 1**. İlk oturumda hiç gösterilmez. Değerler `core/ads/interstitial_policy.dart` içinde.
4. Reklam yüklenemezse akış asla bekletilmez veya bozulmaz.
5. Debug derlemelerde her zaman Google test reklam ID'leri kullanılır. Gerçek ID'ler `--dart-define` veya derleme yapılandırmasıyla verilir, koda yazılmaz. Release derlemede birim ID'leri verilmezse reklamlar tamamen kapalıdır (bkz. README).
6. AB/İngiltere kullanıcıları için uygulama açılışında UMP onay formu. Ayarlar'da "Gizlilik seçenekleri" butonu.
7. **Karar (2026-10-29): Uygulama çocuklara yönelik olarak işaretlenmez** (Families politikası dışı). Eğitim içeriği olduğu için reklam içerik derecesi yine de **PG** ile sınırlanır (`maxAdContentRating`).
8. Manuel test listesi: `docs/ADS_TEST_CHECKLIST.md`.

---

## 8.1 Web sürümü

- Reklam servisi koşullu import ile seçilir: `core/ads/ad_platform.dart` (AdMob) / `ad_platform_web.dart` (`NoAdService`). Web'de `google_mobile_ads` derlenmez, onay formu yoktur.
- Isolate yok: geometri hazırlığı `compute` ile (web'de aynı iş parçacığında).
- Masaüstü: fare tekerleği küreyi yakınlaştırır; soru ekranlarında 1–4 şık seçer, Enter onaylar/devam eder (`features/practice/question_keys.dart`).
- PWA: `web/manifest.json`, simgeler logo geometrisinden (`tool/store/render_store_assets_test.dart`), çevrimdışı önbellek `web/offline_sw.js`; Flutter'ın kendi service worker'ı `web/flutter_bootstrap.js` ile kapalı.
- Dağıtım: `.github/workflows/pages.yml` (`docs/` kökte, uygulama `/app/` altında; gizlilik politikası adresi değişmez).

## 9. Arayüz ve tasarım

- Material 3, açık ve koyu tema. Renkler ikondan gelir (`lib/app/theme.dart`): gece indigosu yüzeyler, ana renk turkuaz, ikinci renk kehribar.
- Tema: Ayarlar'dan sistem/açık/koyu (`features/settings/theme_mode_provider.dart`).
- Açılış: Android splash'ten devam eden kısa animasyon, dokununca geçilir, uygulama her başladığında oynar (`features/intro/intro_overlay.dart`). Sistem animasyonları kapalıysa atlanır.
- Ses efektleri: `core/sound/sound_effects.dart` (`playSfx(context, Sfx.tap)` veya `soundEffectsProvider`). Sesler `tool/build_sounds.dart` ile sentezlenir (`assets/sounds/`, paket yok: Android `SoundPool` kanalı, web Web Audio). Varsayılan açık, Ayarlar'dan kapanır; telefon sessizdeyse çalmaz. Soru ekranlarında yalnızca kısa dokunma ve doğru/yanlış sesleri.
- Ad yazısı: `core/ui/globsi_wordmark.dart` (o harfi gezegen gibi yuvarlak, üstünde yıldız; ek yazı tipi yok).
- Yazı tipi: gövde Barlow, başlıklar Barlow Semi Condensed 700 (`assets/fonts/`, Latin alt kümesi; yenileme komutu README'de).
- Ana ekran dört bölüm: **Günün Soruları** (koparmalı takvim kartı), **Öğrenme Modları** (Keşfet, Bayrakları Öğren, Türkiye Haritası), **Pratik Modları** (Harita, Bayrak, Başkent, Sınır Komşuları, Futbol, YKS/KPSS, Haritada Bul), **Ekip Modu**. Her bölümün kendi renk ailesi vardır (`app/mode_colors.dart`: kehribar, deniz/turkuaz, indigo, mercan). Kartlar farklı boydadır ve iç içe oturur; çizimleri uygulamanın kendi harita ve bayraklarındandır (`app/mode_art.dart`). Büyük yazıda veya çok dar ekranda düz listeye döner.
- Hazır şablon görünümünden kaçın: ikon + başlık + gri kart ızgarası, süs amaçlı ikon, degrade ve gölge kullanılmaz. Metin sola yaslıdır.
- Tur ekranlarının ortak parçaları `features/practice/round_widgets.dart` (soru başlığı ve soru başına işaret, geri bildirim, skor, mod afişi, ana düğme); yeni mod bunları kullanır.
- Ekip Modu rol ekranında Ajan ve Subay aynı renk ve yerleşimdedir; uzaktan bakan rolü anlamamalı.
- Tüm metinler ARB dosyalarından gelir. Koda sabit Türkçe/İngilizce metin yazılmaz.
- Ülke adı sıralaması dile göre yapılır (Türkçe sıralamada Ç, Ğ, İ, Ö, Ş, Ü doğru konumda olmalı). Dart'ta yerel collation olmadığı için `core/data/name_collation.dart` kullanılır.
- Erişilebilirlik: dokunma hedefleri en az 48dp. Doğru/yanlış sadece renkle değil ikonla da belirtilir. `test/a11y/a11y_checks.dart` (ekran listesi; kontrast ayrı klasörde, yazı tipleri yüklenmeden ölçülür) kurallar, kontrast (açık/koyu), %200 yazı ve geniş ekranlarda taşma için tüm yeni ekranlara eklenir.
- Geniş ekran: genişlik ≥ 600 ve yataysa soru ekranları resim solda, metin/şıklar sağda (`core/ui/split_layout.dart`); büyük yazıda sayfa kayar (`core/ui/fill_or_scroll.dart`); metin ağırlıklı sayfalar `ReadableWidth` (720 dp). Ana menü ≥ 840 dp'de iki sütun; Keşfet'te bilgi kartı yanda.

---

## 10. Kod kuralları

- `flutter analyze` hiç bulgu vermemeli ("No issues found"). `very_good_analysis` veya `flutter_lints` kuralları uygulanır.
- Widget'lar küçük ve tek sorumlu. İş mantığı provider/servislerde.
- Geo matematiği ve pratik motoru için birim testi zorunlu.
- Commit mesajları İngilizce, Conventional Commits biçiminde (`feat:`, `fix:`, `refactor:` …).
- Bir aşama bitmeden diğerine geçme. Her aşama sonunda ROADMAP'teki kabul kriterlerini kontrol et ve işaretle.

## 11. Yayın

- İkon: `android/app/src/main/res/drawable/ic_launcher_foreground.xml` (adaptif, 108 dp tuval) ve aynı geometriyle `lib/core/ui/app_logo.dart`. Mağaza görselleri: `flutter test tool/store/render_store_assets_test.dart` → `docs/store/`, ardından `dart run tool/store/strip_png_alpha.dart` (Play öne çıkan görsel ve ekran görüntülerinde alfa kanalı kabul etmez).
- Release: `--obfuscate --split-debug-info=build/symbols` ile (semboller repo dışında yedeklenir, README). R8 + kaynak küçültme açık; keep kuralları `android/app/proguard-rules.pro` (WorkManager/Room — olmadan açılışta çöker). İmzalama `android/key.properties` ile (yoksa debug anahtarı).
- Sürüm: `pubspec.yaml` `version` ile `lib/app/app_info.dart` `appVersion` aynı olmalı (test kontrol eder).
- Gizlilik politikası: `assets/legal/privacy_{tr,en}.md` tek kaynak; `dart run tool/build_privacy_page.dart` → `docs/privacy-policy/index.html` (GitHub Pages).
- Elle yapılacaklar ve Play Console girişleri: `docs/RELEASE_CHECKLIST.md`.

## 12. Sık kullanılan komutlar

```bash
flutter pub get
flutter analyze
flutter test
dart run tool/build_geo_data.dart
dart run tool/fetch_country_facts.dart   # ağ gerekir; Wikidata
dart run tool/fetch_footballers.dart     # ağ gerekir; Wikidata
dart run tool/build_sounds.dart          # ses efektlerini yeniden üretir
flutter gen-l10n
flutter run --release
flutter build appbundle --release
```
