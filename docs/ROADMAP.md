# Globsi — Geliştirme Yol Haritası

Her aşama, bir öncekinin kabul kriterleri sağlandıktan sonra başlar. Tamamlanan maddeleri `[x]` ile işaretle.

---

## Aşama 0 — Proje kurulumu
- [x] `flutter create --org com.yerdema --project-name globsi --platforms android .`
- [x] Paketler: flutter_riverpod, go_router, flutter_svg, shared_preferences, intl, flutter_localizations, google_mobile_ads
- [x] Lint kuralları, `analysis_options.yaml`
- [x] `CLAUDE.md` ile uyumlu klasör yapısı
- [x] TR/EN ARB dosyaları ve `flutter gen-l10n` kurulumu
- [x] Tema (açık/koyu), go_router ile boş 4 ekranlı ana menü
- [x] `.gitignore`: ham geo verisi, build çıktıları, keystore

**Kabul:** Uygulama açılıyor, ana menüden 4 boş ekrana gidiliyor, dil değişince menü metinleri değişiyor, `flutter analyze` temiz.

---

## Aşama 1 — Veri hattı
- [x] Natural Earth 1:50m Admin-0 indirme talimatı (README'ye)
- [x] `tool/build_geo_data.dart`: sadeleştirme + kompakt ikili format + bounding box
- [x] `assets/data/countries.json`: 195 + tartışmalı ülkeler, TR/EN ad ve başkent, kıta, durum, zorluk, `isTiny`, centroid, `similarTo`
- [x] Gerekli bayrak SVG'lerinin kopyalanması (flag-icons, MIT)
- [x] `docs/ATTRIBUTIONS.md`
- [x] Veri doğrulama testi: her ülkenin geo verisi, bayrağı ve her iki dilde adı var, kodlar benzersiz
- [x] Repository katmanı: `CountryRepository` (meta + geo yükleme, önbellek)

**Kabul:** Doğrulama testi geçiyor, geo varlığı 1.5 MB altında, KKTC/Kıbrıs sınır kararı `CLAUDE.md` içine yazılmış.

---

## Aşama 2 — Küre (Keşfet)
- [x] `core/geo`: ortografik projeksiyon, ters projeksiyon, ufuk kırpma, point-in-polygon (birim testli)
- [x] `GlobePainter`: okyanus, ülke dolguları, sınır çizgileri, vurgulanan ülke, küçük ülke dairesi
- [x] Sürükleyerek döndürme + atalet, pinch zoom, sınır değerleri
- [x] Dokunarak ülke seçme → bilgi kartı (ad, bayrak, başkent, kıta)
- [x] `focusOn(countryId)` animasyonu
- [x] Performans: bounding box eleme, Path önbelleği, RepaintBoundary

**Kabul:** Gerçek bir orta segment Android cihazda sürükleme akıcı (profil modunda ölçülmüş). Vatikan ve Monako yakın zoomda seçilebiliyor. Arka yüzdeki ülkeler görünmüyor, ufukta kırpma düzgün.

> Durum (2026-10-30): Vatikan/Monako seçimi, arka yüz ve ufuk kırpma emülatörde ve testlerde doğrulandı. Akıcılık gerçek telefonda elle denendi ve onaylandı. Masaüstü ölçümünde kare başına yol üretimi tüm zoom aralığında ≤ 4 ms.

---

## Aşama 3 — Bayrak öğrenme modu
- [x] Kıtaya göre gruplu ızgara, dile göre doğru alfabetik sıralama
- [x] Bayrak detay ekranı/kartı
- [x] Kart çevirme görünümü: çevirme animasyonu, kaydırarak geçiş, kıta seçimi, karıştır
- [x] Detaydan "Kürede göster" → Keşfet ekranında `focusOn`

**Kabul:** Tüm bayraklar doğru ülkeyle eşleşiyor, liste kaydırması takılmıyor (SVG önbellek), kart modu tek elle rahat kullanılıyor.

---

## Aşama 4 — Pratik motoru ve modlar
- [x] Saf Dart `QuestionGenerator` + `RoundState` (enjekte edilebilir `Random`)
- [x] Filtre ekranı: kıta (çoklu), zorluk, benzer şıklar anahtarı
- [x] Bayrak pratiği ekranı
- [x] Harita pratiği ekranı (küre widget'ının etkileşimsiz/yarı etkileşimli modu, `focusOn` ile)
- [x] Cevap geri bildirimi (renk + ikon), "Devam" butonu
- [x] Tur özeti: skor, yanlışlar listesi, "Tekrar oyna" / "Ana menü"
- [x] Birim testleri: tekrar yok, doğru şık her zaman var, filtre uyumu, küçük havuz davranışı

**Kabul:** Her filtre kombinasyonunda 10 soruluk tur sorunsuz tamamlanıyor. Motor testleri geçiyor.

---

## Aşama 5 — Yerel istatistik
- [x] `StatsService`: ülke × mod doğru/yanlış, en iyi skorlar, toplam tur
- [x] Tur sonunda kayıt
- [x] Basit istatistik ekranı (genel doğruluk oranı, en çok karıştırılan ülkeler)
- [x] Ayarlar: istatistikleri sıfırla (onaylı)

**Kabul:** Uygulama kapanıp açılınca veriler korunuyor, sıfırlama çalışıyor.

---

## Aşama 6 — Reklamlar
- [x] AdMob uygulama kaydı ve reklam birimleri — ID'ler `--dart-define` ve `-PADMOB_APP_ID` ile veriliyor
- [ ] Gerçek ID'lerle ve AB onay formuyla son deneme (`docs/ADS_TEST_CHECKLIST.md`) → **Aşama 15'e taşındı**
- [x] UMP onay akışı + Ayarlar'da "Gizlilik seçenekleri"
- [x] `AdService`: banner yerleşimleri ve interstitial sıklık kuralları (`CLAUDE.md` §8)
- [x] Debug'da test ID'leri
- [x] Reklam yüklenemediğinde akışın bozulmadığının testi

**Kabul:** §8'deki tüm kurallar manuel test listesinde tek tek doğrulanmış.

---

## Aşama 7 — Cilalama ve yayın hazırlığı
- [x] Uygulama ikonu ve açılış ekranı (adaptif + temalı ikon, Android 12 splash)
- [x] Ayarlar > Hakkında: sürüm, lisanslar, gizlilik politikası (uygulama içi)
- [x] Gizlilik politikası sayfası (AdMob nedeniyle zorunlu) — `docs/privacy-policy/`; iletişim e-postası ve GitHub Pages elle (`docs/RELEASE_CHECKLIST.md`)
- [x] `flutter build appbundle --release`, R8/küçültme açık, APK/AAB boyutu kontrolü (arm64 APK 23 MB)
- [ ] Play Console: mağaza açıklaması TR/EN, ekran görüntüleri, veri güvenliği formu (reklam kimliği), hedef kitle beyanı — materyaller hazır (`docs/store/`, `docs/RELEASE_CHECKLIST.md`), girişler elle → **Aşama 15'e taşındı**
- [ ] Kapalı test sürümü → **Aşama 15'e taşındı**

**Kabul:** Kapalı test kanalına yüklendi, gerçek cihazda baştan sona akış hatasız.

> Karar (2026-12-06): Kapalı test ve Play Console girişleri yeni özelliklerden sonraya, Aşama 15'e alındı. Aşama 6 ve 7'nin açık maddeleri orada kapatılır; Aşama 8'e bu maddeler açıkken geçilebilir.

---

## v1.1 ve sonrası (plan: 2026-12-06)

Sıralama mantığı: önce verisi ve altyapısı hazır olan işler, sonra yeni oyun modları, sonra veri toplama gerektiren işler. Sonda optimizasyon/güvenlik, ardından Play Store kapalı test ve web yayını gelir.

Benzer uygulamalardan (Seterra, GeoWiz, miniAtlas, Worldly) çıkan genel eğilimler: günlük görev ve rozetler, aralıklı tekrar (spaced repetition), çok sayıda kısa mod ve yazarak cevaplama. Kullanıcı yorumlarında en sık şikâyet edilenler ise reklam yoğunluğu, ödeme duvarı, haritada dokunma hassasiyeti ve eksik bölgeler. Globsi'nin bu konularda zaten iyi durumda olduğu noktalar: seyrek reklam, 202 ülke, küçük ülke toleransı ve çevrimdışı çalışma. Bunları koruyarak ilerliyoruz.

Tüm yeni modlar için geçerli kurallar:
- Soru ve oyun ekranlarında reklam yok (`CLAUDE.md` §8).
- Metinler ARB'den gelir, mantık saf Dart ve birim testli olur.
- Pratik moduna benzeyen modlar mevcut motoru ve filtre ekranını kullanır.

---

## Aşama 8 — Hızlı iyileştirmeler
Eski fikir havuzundan, az iş gerektiren ve her kullanıcının fark edeceği maddeler.
- [x] Pratik filtrelerinin hatırlanması (`shared_preferences`, mod başına)
- [x] Kart destesinin karışık başlaması (şu an hep Abhazya ile başlıyor)
- [x] İki parmakla yakınlaştırmanın parmakların ortasına göre olması (`GlobeCamera.zoomedAbout`)
- [x] Keşfet'te ülke arama (`core/data/country_search.dart`, `core/ui/country_search_delegate.dart`): yazınca öneri listesi çıkar, seçilince `focusOn` ve bilgi kartı açılır. TalkBack kullanıcıları için de alternatif olur.
- [x] Bilgi kartına nüfus, yüzölçümü, para birimi ve resmî dil eklenmesi (kartta "Daha fazla bilgi" ile açılır; bayrak detayında hep görünür) (`countries.json` yeni alanları; kaynak kamu malı veya CC0 olmalı, ör. Wikidata; `ATTRIBUTIONS.md`'ye işlenir). Ekip modundaki sorulara cevap verirken de işe yarar.

> Durum (2026-12-06): Tüm maddeler tamam. Gerçek cihazda pinch hissi elle denenmeli (bkz. `DURUM.md`).

**Kabul:** Filtreler uygulama yeniden açılınca korunuyor. Pinch'te parmak altındaki nokta yerinde kalıyor. Aramayla 202 ülkenin hepsine ulaşılabiliyor ve sıralama/eşleşme Türkçe karakterlerde doğru (ör. "isvic" yazınca "İsviçre" bulunuyor).

---

## Aşama 9 — Sınır Komşusu Modu
Rastgele bir ülke adı ve bayrağıyla gösterilir. Altında, komşu sayısının 2 katı kadar ülke adı listelenir; gerçek komşular da bu listededir. Kullanıcı istediği kadar ülke seçip onaylar. Ardından gerçek komşular ve doğruluk oranı gösterilir.

Veri hazır: `neighbors` alanı `tool/build_geo_data.dart` tarafından üretiliyor ve §4.2 sınır kararlarına uyuyor (ör. Gürcistan'ın komşularında Abhazya ve Güney Osetya var).

- [x] Motor (saf Dart, `engine/neighbor_question.dart`):
  - Komşusu olmayan ülkeler (adalar) havuzdan çıkarılır.
  - Şık sayısı = 2 × komşu sayısı, en az 4. Bu yüzden tek komşulu ülkelerde (ör. Haiti) 1 doğru + 3 yanlış şık olur.
  - Yanlış şıklar mümkün olduğunca yakından seçilir: önce komşuların komşuları, sonra centroid'e en yakın ülkeler. Böylece soru kolayca tahmin edilemez.
  - Şıklar karıştırılır, şık listesinde tekrar olmaz.
- [x] Puanlama: `doğru seçilen / (gerçek komşu sayısı + yanlış seçilen)`. Bu oran hem eksik bırakılan komşuları hem yanlış işaretlemeyi cezalandırır. Ekranda ayrıca "5 komşudan 4'ünü buldun, 1 yanlış" gibi açık bir özet gösterilir.
- [x] Ekran: bayrak + ad, seçilebilir çip ızgarası (Rusya ve Çin'de 28 şık olduğu için kaydırılabilir), "Onayla" butonu. Sonuçta doğru seçilenler yeşil, yanlışlar kırmızı, kaçırılanlar ayrı bir işaretle gösterilir; renkle birlikte ikon da kullanılır.
- [x] Sonuçta küçük küre: ülke ve komşuları vurgulanmış hâlde (`focusOn`, `fit: true`)
- [x] Mevcut filtreler (kıta, zorluk), 10 soruluk tur, tur özeti ve istatistik (`neighbors` modu)
- [x] Birim testleri: doğru komşuların hepsi şıklarda var, şık sayısı kurala uyuyor, puanlama sınır durumları (hiç seçmeme, hepsini seçme)

> Durum (2026-12-06): Tamam. Uygulama: `engine/neighbor_round.dart`, `neighbor_practice_screen.dart`, `neighbor_question_view.dart`. Tur skoru tam isabet sayısıdır (istatistikte "doğru" = tam isabet); özet ortalama doğruluğu da gösterir. Gerçek telefonda 28 şıklı soru (Rusya, Çin) elle denenmeli.

**Kabul:** Tüm uygun ülkelerde soru üretiliyor, 28 şıklı soru küçük ekranda kullanılabiliyor, istatistik ekranında yeni mod görünüyor.

---

## Aşama 10 — Ekip Modu (Ajan / Subay)
Tek telefonla, elden ele oynanan çevrimdışı bir grup oyunu.

**Akış:**
1. "Kaç kişi oynayacaksınız?" sorusu ve sayı girişi gösterilir (en az 3, en fazla 12).
2. "Telefonu kimse görmeyecek şekilde tutun, size bir rol verilecek." açıklaması ve **Başla** butonu gösterilir.
3. Başla'ya basılınca rol ekranı açılır:
   - **Subay:** ülke adı, bayrağı ve rol açıklaması.
   - **Ajan:** ülke ve bayrak yok, yalnızca rol açıklaması ("Ülkeyi bilmiyorsun, belli etme").
   - Sağ altta **Sonraki** butonu bulunur.
4. Sonraki'ye basılınca 5 saniyelik geri sayım başlar. Bu sürede ekranda hiçbir ülke görünmez; arkadaşlar telefonu birbirine verir.
5. Geri sayım bitince telefonu alan kişinin rolü gösterilir. Bu döngü herkes rolünü öğrenene kadar sürer.
6. Son kişide Sonraki yerine **Oyuna Başla** butonu çıkar.
7. Oyun başlayınca soru havuzundan rastgele bir soru gelir (ör. "Bu ülkenin en önemli sektörü nedir?"). Herkes sırayla sözlü cevap verir. **Sonraki** ile yeni bir soru gelir; bir oyunda aynı soru tekrar gelmez.
8. 3. sorudan sonra ve sonraki her sorudan sonra bir eleme yapılır. Grup oylamayla Ajan olduğunu düşündüğü kişiyi seçer. Elenen kişinin rolü açıklanır: Ajan ise ülkeyi tahmin eder ve oyun biter, Subay ise oyun devam eder.

**Kurallar:**
- 1 kişiye rastgele Ajan rolü verilir, kalan herkes Subay olur. Tüm Subaylara aynı ülke gösterilir.
- Ajan elenirse ülkeyi tahmin eder: bilirse Ajan, bilemezse Subaylar kazanır. Tek Subay kalırsa Ajan kazanır.
- Pas veya oy eşitliğinde kimse elenmez, oyun sonraki soruyla sürer.
- 3 kişilik oyunda ilk elemede bir Subay giderse oyun hemen Ajan'ın zaferiyle biter. Bu kurala uygundur, ama oyuncu sayısı ekranında kısaca belirtilmeli.

**Görevler:**
- [x] Saf Dart oyun durumu (`features/party/engine/`): rol dağıtımı (enjekte `Random`), soru sırası, eleme ve kazanma koşulu. Birim testli.
- [x] Soru havuzu: ülkeden bağımsız, sözlü cevaplanabilen en az 40 soru (TR/EN, ARB veya `assets/data/party_questions.json`). Sorular Ajan'ı zorlayacak kadar ülkeye özgü olmalı, ama Subay'ın ülkeyi açık etmesini gerektirmemeli.
- [x] Ülke havuzu: varsayılan olarak zorluk 1–2; "Zor ülkeler de çıksın" anahtarı (kıta filtresi sonraya bırakıldı).
- [x] Gizlilik ayrıntıları: geri sayımda ve uygulama arka plana alındığında rol gizlenir. Rol ekranında yanlışlıkla iki kez basılmasın diye kısa bir kilit konur. Geri tuşu onay ister.
- [x] Eleme ekranı: oyuncular numarayla listelenir (isimler sonraya bırakıldı). Seçilen kişinin rolünü uygulama açıklar, böylece elenen kişi yalan söyleyemez.
- [x] Ajan'ın tahmin ekranı: elenince ülke arama listesinden tek seçim, ardından sonuç.
- [x] Oyun sonu ekranı: kazanan taraf, Ajan'ın kim olduğu ve ülke. "Tekrar oyna" seçeneği aynı oyuncu sayısıyla başlar.
- [x] Ana menüye üçüncü bölüm: **Arkadaşlarla** (Ekip Modu)

**Kararlar (2026-12-06):**
- Oylama uygulama dışında sözlü yapılır. Uygulamaya yalnızca elenen kişi girilir, rolünü uygulama açıklar.
- Ajan elendiğinde ülkeyi tahmin etme hakkı vardır. Ülkeyi Aşama 8'deki ülke arama listesinden seçer (şıklı değil, böylece şans payı olmaz). Doğru bilirse Ajan kazanır, bilemezse Subaylar kazanır.
- Eleme turunda "pas" hakkı vardır: grup kimseyi elemeden sonraki soruya geçebilir. Oylarda eşitlik çıkarsa da pas sayılır. Eleme ekranında oyuncu listesinin yanında "Pas / eşitlik" seçeneği bulunur.

> Durum (2026-12-06): Tamam. Uygulama: `features/party/` (motor `engine/party_game.dart`, sorular `assets/data/party_questions.json`, 50 soru). Oyuncu isimleri ve kıta filtresi ileride eklenebilir. Gerçek grupla elle denenmeli.

**Kabul:** 3, 4 ve 12 oyunculu oyunlar baştan sona sorunsuz oynanıyor. Rol hiçbir geçiş anında başka oyuncuya görünmüyor. Kazanma koşulları (Ajan'ın tahmini dahil) testlerle doğrulanmış.

---

## Aşama 11 — Öğrenmeyi derinleştirme
Benzer uygulamaların kullanıcıyı geri getiren özellikleri. Hepsi cihazda çalışır, hesap gerektirmez.
- [x] **Başkent pratiği:** başkentler zaten veride var. Mevcut motorda yeni bir mod olarak eklendi ("Bu ülkenin başkenti?"). Ters yön ("X hangi ülkenin başkenti?") sonraya bırakıldı.
- [x] **Haritada bul:** ülke adı verilir, kullanıcı küreye dokunur ve onaylar. Cevaptan sonra doğru ülkeye `focusOn` ile gidilir, yanlış seçim ikinci renkle kalır (`find_question_view.dart`, mod `find`).
- [x] **Akıllı tekrar:** sık yanlış yapılan ve uzun süredir sorulmayan ülkelerin seçilme ağırlığı artar (basit Leitner kutuları, `core/stats/review_schedule.dart`). Harita, bayrak, başkent ve haritada bul turlarının hepsi bu ağırlığı kullanır. Sınır komşusu modu henüz kullanmıyor.
- [x] **Günlük meydan okuma:** tarihten türetilen tohumla herkese aynı 10 soru (4 bayrak, 3 harita, 3 başkent), internet gerekmeden. Takvimde tamamlanan günler ve günlük seri gösterilir; günde bir sonuç saklanır (`engine/daily_challenge.dart`, `daily_screen.dart`). Aynı sorular yalnızca aynı veri sürümünde garanti.
- [x] **Seri ve rozetler:** günlük seri (günlük meydan okumada); 19 rozet (tur sayısı, doğru sayısı, kusursuz tur, kıta ve dünya bayrakları, harita, başkent, komşular, seri). Rozetler mevcut istatistik ve günlük geçmişten hesaplanır (`features/stats/badges.dart`); ayrıca bir şey saklanmadığı için istatistik JSON'u `version: 1`'de kaldı, taşıma gerekmedi. Kazanılan rozet tur özetinde duyurulur, liste İstatistik ekranındadır.
- [x] Yeni soru tipleri: addan bayrak seçme (`flagPick`, 2×2 bayrak ızgarası) ve "hangisi komşusu değil?" (`oddNeighbor`, en az 3 komşusu olan ülkeler). Ana menüye kart eklenmedi; Bayrak Pratiği ve Sınır Komşuları kurulum ekranında "Soru tipi" seçicisiyle açılır, son seçim hatırlanır (`practice_variants_screen.dart`).
- [ ] Zorluk etiketlerinin kendi istatistiklerimizle ve test sonuçlarıyla gözden geçirilmesi

**Kabul:** Akıllı tekrar testlerle doğrulanmış (yanlış yapılan ülke belirgin biçimde daha sık geliyor). Günlük sorular aynı gün iki cihazda aynı. İstatistik taşıma testi geçiyor (şema değişmediği için gerek kalmadı).

---

## Aşama 12 — Futbol Modu
Bir bayrak gösterilir, kullanıcı 4 futbolcudan hangisinin o ülkenin milli takımında oynadığını bulur.
- [x] Veri: `assets/data/footballers.json` (ad, milli takım ülke kodu, isteğe bağlı mevki). Ülke başına 3–10 tanınmış oyuncu, elle seçilir.
  - Kaynak: Wikidata (CC0). Gerekirse Wikidata'dan aday listesi çeken bir `tool/` betiği yazılır ve son liste elle ayıklanır.
  - **Fotoğraf ve kulüp/federasyon logoları kullanılmaz** (telif ve marka hakkı). Yalnızca isim kullanılır.
- [x] Ölçüt: oyuncunun temsil ettiği milli takım esas alınır, doğum yeri değil (ör. çifte vatandaşlar).
- [x] Havuz yalnızca oyuncusu olan ülkelerden oluşur (FIFA üyesi olmayan KKTC, Abhazya, Somaliland vb. doğal olarak dışarıda kalır). Yanlış şıklar diğer ülkelerin oyuncularıdır; "benzer şıklar" açıkken aynı kıtadan seçilir.
- [x] Mevcut motor, filtreler, tur özeti ve istatistik
- [x] Veri doğrulama testi: her oyuncunun ülke kodu geçerli, aynı isim iki kez yok

> Durum (2026-12-06): Tamam. `tool/fetch_footballers.dart` Wikidata'dan "spor için ülke" (P1532) ile çeker; ülke başına Wikipedia dil sayısına göre en tanınmış 8 oyuncu (az oyunculu ülkelerde eşik düşer, en az 3). Birden çok ülkesi olan, Latin harfli adı olmayan ve Amerikan futbolu oyuncusu olarak da işaretli kişiler elenir. Sonuç: 156 ülke, 1065 oyuncu. Birleşik Krallık dışarıda (tek milli takımı yok). Liste otomatik seçildi; elle göz atılması kullanıcıya bırakıldı. Mevki bilgisi eklenmedi.

**Kabul:** En az 100 ülke için oyuncu verisi var, tüm filtre kombinasyonlarında tur tamamlanıyor, kaynaklar `ATTRIBUTIONS.md`'de.

---

## Aşama 13 — Erişilebilirlik ve geniş ekran
- [x] TalkBack ile tüm akışlar (küreden seçim yerine arama/liste alternatifi, Aşama 8)
- [x] Büyük yazı boyutunda taşma kontrolü (en büyük sistem ölçeğiyle)
- [x] Koyu tema kontrast kontrolü (WCAG AA)
- [x] Tablet ve yatay ekran: pratikte küre ve şıklar yan yana, bayrak ızgarası daha çok sütunlu. Web sürümünde masaüstü için de gerekli (Aşama 16).

> Durum (2026-12-06): Tamam. `test/a11y/accessibility_test.dart` tüm ana ekranlarda (açık ve koyu tema) Flutter'ın dokunma hedefi, etiket ve WCAG metin kontrastı kurallarını; %200 yazıda, yatay telefonda ve tablette taşma olmadığını; ekran okuyucu eylemleriyle baştan sona bir tur oynanabildiğini sınar. Küre ekran okuyucuya etiketlenir, ülke seçimi için arama yolu gösterilir. Bayrak seçme kutuları ve çevirmeli kart ekran okuyucuyla kullanılabilir hale geldi. Soru ekranları geniş ekranda iki sütun (`core/ui/split_layout.dart`), büyük yazıda kayar (`core/ui/fill_or_scroll.dart`). Metin ağırlıklı sayfalar 720 dp ile sınırlı (`core/ui/readable_width.dart`). Ana menü tablette iki sütun, Keşfet'te bilgi kartı yanda. Gerçek cihazda TalkBack denemesi kullanıcıya bırakıldı.

**Kabul:** TalkBack ile bir tur baştan sona oynanabiliyor; 200% yazı ölçeğinde taşma yok.

---

## Aşama 14 — Optimizasyon ve güvenlik
**Boyut ve performans**
- [x] Bayrak boyutu: bayraklar şu an 1,3 MB, bunun 287 KB'ı yalnızca Sırbistan arması. En büyük 10–15 bayrak sadeleştirilir (görsel karşılaştırma testiyle).
- [x] APK/AAB boyut raporu (`--analyze-size`) ve kullanılmayan varlık/paket temizliği
- [ ] Profil modunda ölçüm: açılış süresi, küre sürükleme, yeni modlar. Orta segment cihazda 60 fps hedefi korunuyor mu?
- [x] Bellek: uzun oturumda bayrak önbelleği ve `GlobePathCache` büyümesi
- [x] `flutter pub outdated` ve bağımlılık güncellemeleri; Flutter stable sürüm yükseltmesi
- [x] Flutter 3.50 ile gelen kullanımdan kaldırma uyarıları: `package:flutter/material.dart` ve `Global*Localizations` artık `material_ui` / `cupertino_ui` paketlerine taşınıyor (`flutter analyze` ~64 info). Geçiş tek seferde yapılır.

**Güvenlik ve gizlilik**
- [x] Release derlemede `--obfuscate --split-debug-info` (sembol dosyaları repoya girmez, yedeklenir)
- [x] İzin denetimi: manifestte yalnızca `INTERNET`, `ACCESS_NETWORK_STATE` ve reklam kimliği olmalı; gereksiz izin varsa kaldırılır.
- [x] `network_security_config`: düz HTTP kapalı
- [x] Sır taraması: anahtarlar, `key.properties` ve gerçek reklam ID'leri git geçmişinde yok (ör. `gitleaks`)
- [x] Bozuk veya elle değiştirilmiş `shared_preferences` verisinde uygulamanın çökmediğinin testi
- [x] Gizlilik politikası ve veri güvenliği formunun yeni modlarla (veri toplanmadığı) tutarlılığı
- [ ] `flutter analyze` temiz, tüm testler geçiyor, ROADMAP kabul kriterleri gözden geçirilmiş

> Durum (2026-12-07):
> - **Bayraklar:** Derlenmiş bayraklar APK'da 1,26 MB'tan 667 KB'a indi (sıkıştırılmış; ham 2,56 MB → 1,24 MB). SVG'ler değiştirilmedi. Derleyicinin kapsama (overdraw) iyileştiricisi kapatıldı: dosyaları büyütüyordu ve Sırbistan armasına siyah lekeler ekliyordu (hata). Kontrol noktaları yarım duyarlıkta. `test/data/flag_compile_options_test.dart` her bayrağı 800×600'de iki şekilde çizip 4×4 bloklarla karşılaştırır; en büyük fark %0,02.
> - **Boyut:** arm64 APK, yayın komutuyla (`--obfuscate --split-debug-info`) 21,9 MB; sembolsüz derleme 23,1 MB.
> - **Bellek:** `GlobePathCache` tek kare tutar. `vector_graphics` resimleri referans sayımıyla ekrandaki widget'lara bağlı tutar.
> - **Bağımlılıklar:** Kısıtlar içinde güncellendi, AGP 9.1.1. Gradle 9.5.0'a yükseltme bekliyor (indirme çok yavaştı; Flutter şimdilik yalnızca uyarıyor).
> - **material_ui geçişi:** `material_ui` / `cupertino_ui` doğrudan bağımlılık (zaten dolaylıydı, boyut değişmedi). `flutter analyze` hiç bulgu vermiyor.
> - **İzinler:** Birleşik manifestten `FOREGROUND_SERVICE`, `ACCESS_ADSERVICES_TOPICS` ve `ACCESS_ADSERVICES_ATTRIBUTION` kaldırıldı. `WAKE_LOCK` WorkManager için kaldı. Düz HTTP kapalı.
> - **Sır taraması:** `git log -p` ile yapıldı: anahtar dosyası, parola ya da gerçek AdMob kimliği yok, yalnızca Google'ın test kimlikleri var.
> - **Bozuk kayıt verisi:** Yanlış tür, anlamsız değer ve yarım JSON durumları testlerle sınanıyor; okumalar `SafePreferences` üzerinden.
> - **Kullanıcıya bırakılan:** Profil modunda gerçek cihaz ölçümü.

**Kabul:** Bayrak varlıkları ≤ 700 KB, arm64 APK büyümemiş (yeni modlara rağmen ≤ 23 MB), sır taraması temiz.

---

## Aşama 15 — Play Store kapalı test
Aşama 6 ve 7'den taşınan maddeler buradadır.

**Önemli kural:** 13 Kasım 2023'ten sonra açılan kişisel geliştirici hesapları, üretime çıkmadan önce **en az 12 testçinin 14 gün kesintisiz katıldığı** bir kapalı test yapmak zorundadır. Testçi etkileşimi yetersizse başvuru reddedilip 14 günlük süre baştan başlayabilir. Kurallar değişebileceği için Play Console yardım sayfası başlamadan önce yeniden kontrol edilmeli.

- [ ] Gerçek reklam ID'leri ve AB onay formuyla son deneme (`docs/ADS_TEST_CHECKLIST.md`)
- [ ] Play Console girişleri: mağaza açıklaması TR/EN (yeni modlarla güncellenmiş), ekran görüntüleri (`flutter test tool/store/render_store_assets_test.dart` + alfa temizliği), veri güvenliği formu, hedef kitle beyanı, içerik derecelendirmesi
- [ ] Önce dahili test (internal testing) ile hızlı bir duman testi
- [ ] Kapalı test kanalı: en az 12 testçi (hedef 15–20, düşenler olabilir). Testçi listesi Google Grubu ile yönetilir.
- [ ] Testçilere kısa bir görev listesi: her modu bir kez oynayın, Ekip Modu'nu arkadaşlarla deneyin, geri bildirim formunu doldurun
- [ ] 14 gün boyunca geri bildirim toplama ve düzeltme sürümleri (sürüm kodu her yüklemede artar)
- [ ] Üretim erişimi başvurusu (Play Console'daki test soruları cevaplanır)

> Durum (2026-12-07): Hazırlık tamam: mağaza açıklamaları TR/EN yeni modlarla güncellendi (`docs/store/listing_*.md`), testçi rehberi `docs/TESTER_GUIDE.md`, 1.1.0 sürüm notu `docs/RELEASE_CHECKLIST.md` içinde, sürüm 1.1.0+2. Kalanların hepsi Play Console'da ve gerçek cihazda elle yapılır (DURUM.md > Kullanıcıdan beklenenler). Yeni ekran görüntüleri (günlük meydan okuma, Ekip Modu, yeni pratik modları) cihazdan alınmalı.

**Kabul:** 14 gün tamamlandı, üretim erişimi alındı, testçilerden gelen kritik hatalar kapandı.

---

## Aşama 16 — Web yayınına hazırlık (bilgisayar ve iOS için)
Hedef: GitHub Pages üzerinden ücretsiz, iOS Safari'de ana ekrana eklenebilen (PWA) bir sürüm. Repo herkese açık olduğu için Pages ücretsizdir.

- [x] `flutter create --platforms web .` ile web hedefinin eklenmesi
- [x] Platform engelleri:
  - `google_mobile_ads` yalnızca Android/iOS'u destekler. Web'de reklam servisi koşullu import ile boş bir uygulamaya bağlanır; web sürümü reklamsızdır.
  - `Isolate.run` web'de çalışmaz (`globe_providers.dart`). Web'de `compute` veya doğrudan çağrı kullanılır.
  - UMP onay akışı web'de devre dışı bırakılır.
- [x] Masaüstü kontrolleri: fare tekerleğiyle yakınlaştırma, sürükleme, klavyeyle şık seçme (1–4 tuşları)
- [ ] Performans: CanvasKit/skwasm ile `CustomPainter` ölçümü (masaüstü Chrome ve iPhone Safari)
- [x] Gizlilik politikasına web bölümü (reklam yok, veri yalnızca tarayıcıda)
- [x] Dağıtım: GitHub Actions ile `flutter build web --release --base-href /Globsi/app/`.
  - Pages şu an `main` / `/docs` klasöründen yayın yapıyor ve gizlilik politikası adresi (`/Globsi/privacy-policy/`) uygulamada sabit. Bu adres bozulmamalı.
  - Öneri: Pages kaynağı "GitHub Actions" yapılır; iş akışı `docs/` içeriğini ve web derlemesini (`/app/` altına) birlikte yayınlar.
- [x] PWA manifesti, ikonlar (logo geometrisinden), çevrimdışı önbellek
- [x] README'ye web bağlantısı

> Durum (2026-12-07): Kod tarafı tamam. Web derlemesi çalışıyor, dosyalar yerel bir Pages kopyasında doğru adreslerden sunuluyor, gizlilik politikası adresi korunuyor. Tarayıcı eklentisi bağlı olmadığı için uygulama Chrome'da açılıp oynanamadı. Performans ölçümü (masaüstü Chrome, iPhone Safari) ile Pages kaynağının "GitHub Actions" yapılması kullanıcıya bırakıldı. İş akışı yalnızca `main`'e gönderimde çalışır (dalı birleştirmek izin ister).

**Kabul:** `https://yerdema.github.io/Globsi/app/` adresinde uygulama masaüstü Chrome'da ve iPhone Safari'de açılıyor. Küre akıcı, tüm modlar oynanabiliyor ve gizlilik politikası adresi hâlâ çalışıyor.

---

## Aşama 17 — Haritada bul: ipucu ve gizli seçim (istek: 2026-12-11)
- [x] Cevaplamadan önce dokunulan ülkenin adı yazılmaz ("Ülke seçildi" yazar); ad cevaptan sonra, yanlışsa gösterilir.
- [x] Her soruda **Kıtayı göster** ipucu: doğru ülkenin kıtası kürede tek bir dış çizgiyle çerçevelenir (kıyılar + kıta dışına bakan kara sınırları; `GlobeView.outlineIds`), küre kıtanın ortasına döner (`core/geo/mean_direction.dart`). İpucu puanı etkilemez, sonraki soruda sıfırlanır.

> Durum (2026-12-12): Tamam. Gerçek telefonda çizginin kalınlığı ve rengi (açık temada koyu turuncu, koyuda kehribar) gözden geçirilmeli.

---

## Aşama 18 — Ses efektleri (istek: 2026-12-11)
Karar (2026-12-11): sesler kendi aracımızla sentezlenir (lisans derdi yok), varsayılan **açık**, Ayarlar'dan kapatılabilir.
- [x] `tool/build_sounds.dart`: açılış, dokunma, doğru, yanlış, tur sonu ve rozet seslerini saf Dart ile sentezleyip `assets/sounds/*.wav` (16 kHz, 16 bit mono) yazar. Toplam 111 KB (hedef 60 KB'tı; 8 bit/µ-law tarayıcılarda güvenilir çalmadığı için 16 bit'te kalındı).
- [x] Paket eklenmedi: Android'de `SoundPool` (`android/.../SoundEffects.kt`, `globsi/sound` kanalı), web'de Web Audio (`web` paketi, zaten dolaylı bağımlılıktı). Dart tarafı `core/sound/sound_effects.dart` (`Sfx`, `SoundPlayer`, `soundEffectsProvider`, `playSfx`); yüklenemeyen ses sessizce atlanır.
- [x] Çalma noktaları: açılış animasyonu, ana menü kartları, Keşfet'te ülke seçimi, kart çevirme, Haritada bul ve Sınır Komşuları seçimleri (dokunma), doğru/yanlış (pratik, günlük, komşular), tur sonu, yeni rozet. Ekip Modu sessiz.
- [x] Ayarlar: "Ses efektleri" anahtarı (`soundEffects`). Android'de telefon sessiz/titreşimdeyse çalmaz.
- [x] Web: tarayıcı ilk dokunuştan önce ses çalmadığı için açılış sesi web'de atlanır.
- [x] Testler: ayar kapalıyken çalınmaz, bozuk ayar açık sayılır, sesler belirli ve depodaki dosyalarla aynı, pratik turunda doğru/yanlış/tur sonu/rozet sesleri çalınıyor.

**Kabul:** Sesler kısa ve rahatsız etmiyor, kapatılabiliyor, APK en fazla ~0,5 MB büyüyor.

---

## Aşama 19 — YKS/KPSS Türkiye coğrafyası (istek: 2026-12-11)
Karar (2026-12-11): önce **Türkiye**; üç soru biçimi de: haritada işaretli yer + 4 şık, metin soru + 4 şık, haritada bul.
- [x] Veri: Türkiye il sınırları (Natural Earth admin-1 1:10m, kamu malı) → `assets/geo/turkey.geo.bin` (92 KB, `tool/build_turkey_geo.dart`); iller, plakalar ve 7 bölge `assets/data/tr/provinces.json`.
- [x] Türkiye haritası: ayrı bir düz harita yerine küre Türkiye'ye dönük ve yakın çizilir (bu ölçekte düz görünür); dokunma, yakınlaştırma, il adları ve hit-test hazır kodla gelir. Çevredeki dünya `GlobeView.backdrop` ile tek renk. Keşif ekranı: ile dokununca ad, plaka, bölge; bölgenin diğer illeri gölgelenir.
- [x] Konu verisi `assets/data/tr/exam.json`: iller (bölge, plaka, haritada göster/bul), tarım ürünleri (18), iklim tipleri (4, bitki örtüsü ve yağış mevsimi), göller (24, oluşum türü), dağlar (12), boğaz ve körfezler (11), elle yazılmış 33 genel bilgi sorusu (yağış, rüzgârlar, madenler, enerji, uç noktalar).
- [x] Motor (`engine/exam_round.dart`): konular sırayla soru verir; haritada bil, haritada bul, özellik, ters (plaka) ve elle yazılmış soru türleri. Birim testli (verinin tutarlılığı dahil).
- [x] Ana menüde "Sınava Hazırlık" bölümü: Türkiye Haritası ve YKS/KPSS Coğrafya (konu seçici, 10 soru, özet; seçim hatırlanır).
- [x] Göller su olarak çizilir: Natural Earth 1:10m lakes katmanından Türkiye içindeki 7 göl ve baraj gölü (Van, Tuz, Eğirdir, Beyşehir, Atatürk, Keban…), `~` ile başlayan seçilemeyen ögeler. Küçük göller (Burdur, Salda…) bu ölçekte yok; yerleri daireyle işaretlenir.
- [x] İstatistik ve akıllı tekrar (konu başına; `exam_stats.dart`, 2026-12-24).
- [ ] YKS/KPSS rozeti.
- [ ] Daha fazla konu: akarsular, ovalar, platolar, baraj ve santraller, nüfus ve şehirler, turizm.
- [ ] Dünya konuları (dünya iklim tipleri, önemli boğaz ve kanallar), mevcut küre üzerinde.
- [ ] İçeriğin bir coğrafya öğretmeni veya güncel YKS kaynağıyla gözden geçirilmesi.

**Kabul:** Her konu için en az 20 soru üretilebiliyor, veriler kaynaklı ve `ATTRIBUTIONS.md`'de, Türkiye haritası orta segment cihazda akıcı.

---

## Aşama 20 — Yeni arayüz ve 1.2.0 (istek: 2026-12-24)
- [x] Son eklenen işlerin denetimi: YKS/KPSS "haritada bul" sorularında birden çok doğru il kabul edilir (`alsoIn`), tartışmalı göl türleri yanlış şık olmaz (`avoid`), Türkiye haritası her ekran oranına sığar.
- [x] Ana ekran: Günün Soruları, Öğrenme Modları, Pratik Modları, Ekip Modu; her bölümün renk ailesi (`lib/app/mode_colors.dart`), uygulamanın kendi harita ve bayraklarından çizilen kartlar (`lib/app/mode_art.dart`).
- [x] Ortak parçalar (`features/practice/round_widgets.dart`): soru başlığı, geri bildirim, skor, kurulum afişi.
- [x] Barlow yazı tipi (Latin alt kümesi, ~200 KB), koyu temada daha temiz küre renkleri, harita pratiğinde daha geniş çerçeve.
- [x] Ekip Modu rol ekranında Ajan ve Subay uzaktan aynı görünür.
- [x] Erişilebilirlik testleri yeni ekranlarla.
- [ ] İmzalı 1.2.0+3 AAB'nin derlenip kapalı test kanalına yüklenmesi (elle).

**Kabul:** Tüm testler geçiyor, analiz temiz, ekranlar açık/koyu temada, %200 yazıda ve geniş ekranda taşmıyor.

---

## Uzun vadeli fikir havuzu
- iOS mağaza sürümü (web sürümünün ilgisine göre)
- Reklamsız sürüm için tek seferlik satın alma
- Ülke adlarının sesli telaffuzu
- Ana ekran widget'ı: "Günün bayrağı"
- Yazarak cevaplama modu (şıksız, ülke adını yazma)
