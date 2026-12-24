# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-24_

## Önceki adım
**Aşama 20: yeni arayüz ve 1.2.0** (2026-12-24): Ana ekran dört bölüm (Günün Soruları, Öğrenme Modları, Pratik Modları, Ekip Modu), asimetrik kartlar, Barlow yazı tipi, tüm ekranlar aynı dilde. YKS/KPSS'de adil değerlendirme, konu istatistiği ve akıllı tekrar.

## Şu an
**1.2.0 ve yeni mağaza sayfası incelemede** (2026-12-24): İmzalı 1.2.0+3 paketi kapalı test kanalında; mağaza metinleri, telefon ve tablet görüntüleri 1.2.0'a göre yenilenip aynı incelemeye eklendi. Google onayından sonra kendiliğinden yayınlanır. Play bağlantısı ve kullanımı: `docs/PLAY_PUBLISH.md`.

## Sonraki adım
YKS'ye yeni konular (akarsular, ovalar, barajlar, nüfus).

## Notlar
- material → `material_ui` geçişi yapıldı (Aşama 14). `MaterialApp`'e `AppLocalizations.localizationsDelegates` verme: üretilen liste SDK'nın eski Material yerelleştirmesini içerir, `material_ui` widget'ları onu görmez (`lib/app/app.dart`). Testlerde de `material_ui`/`cupertino_ui` temsilcileri kullanılır. `dart fix --apply` yerine `--code=<kural>` ile sınırlı kullan.
- Flutter 3.50.1'e geçilmiş; `material.dart` kullanımdan kaldırma uyarıları (`flutter analyze` ~64 info) Aşama 14'te topluca çözülecek. Bunların dışında analiz temiz.
- Windows'ta `flutter test` tüm paketle birlikte koşunca Dart VM bir kez iş parçacığı açamadı; `flutter test --concurrency=2` sorunsuz.

## Verilen kararlar
- 2026-12-24 — Yeni sürümde arayüz değiştiyse mağaza sayfası güncellemesi sürümle aynı anda incelemeye gönderilir.
- 2026-12-24 — Bire bir çevrimiçi yarışma yapılmayacak.
- 2026-12-24 — Ana ekran dört bölüm ve asimetrik kartlardan oluşur; hazır şablon görünümlü (ikon + başlık + gri kart) ekranlardan kaçınılır.
- 2026-12-11 — Ses efektleri kendi aracımızla sentezlenir, varsayılan açık, Ayarlar'dan kapatılır.
- 2026-12-11 — YKS/KPSS modları önce Türkiye haritasıyla; soru biçimleri: haritada işaretli yer + şık, metin soru + şık, haritada bul.
- 2026-12-06 — Ekip Modu'nda oylama sözlü yapılır, uygulamaya yalnızca elenen kişi girilir.
- 2026-12-06 — Elenen Ajan ülkeyi arama listesinden tahmin eder; bilirse Ajan kazanır.
- 2026-12-06 — Ekip Modu'nda eleme turunda pas hakkı var; oy eşitliği de pas sayılır.

## Çalışma biçimi
- Claude aşamaları sırayla, durmadan ilerletir. Commit ve push için izin sormaz.
- İzin gerektiren işler ve elle yapılması gerekenler aşağıdaki listeye yazılır ve sonraya bırakılır.

## Kullanıcıdan beklenenler (izin / elle)
- **YKS/KPSS içeriğini gözden geçirme** (Aşama 19): `assets/data/tr/exam.json` ders kitabı bilgilerinden elle yazıldı. Özellikle göl oluşum türleri (Eğirdir/Beyşehir tektonik, Abant heyelan set olarak yazıldı; bazı kitaplarda farklı), tarım ürünlerinin bölgeleri (tütün Ege) ve genel bilgi sorularına bir öğretmen veya güncel kaynakla bakılmalı. Yanlış görünen bir şey olursa bana söylemen yeterli.
- Ses efektlerini gerçek telefonda dinleme (Aşama 18): sesler hoş mu, yüksek mi, açılış sesi animasyonla uyumlu mu? Sessiz modda çalmadığını kontrol et. Değiştirmek için `tool/build_sounds.dart`.
- Haritada bul'daki kıta çerçevesinin rengi/kalınlığı telefonda yeterince belirgin mi? (Aşama 17)
- Gerçek telefonda kontrol: iki parmakla yakınlaştırma parmakların arasındaki noktaya göre doğal hissettiriyor mu? (Aşama 8)
- Gerçek telefonda Sınır Komşusu Modu: özellikle Rusya ve Çin gibi 28 şıklı sorular rahat kullanılıyor mu? (Aşama 9)
- Zorluk etiketlerini gözden geçirme (Aşama 11): kapalı testten gelen istatistiklerle; hangi ülkelerin çok karıştırıldığına bakılıp `difficulty` değerleri ayarlanmalı
- Futbolcu listesine göz atma (Aşama 12): `assets/data/footballers.json` otomatik seçildi. Yanlış/uygunsuz isim görürsen Wikidata kimliğini (`id`) `tool/footballers_overrides.json` içindeki `exclude` listesine ekleyip `dart run tool/fetch_footballers.dart` çalıştır (ör. Arda Güler'in Wikidata etiketi bozuk olduğu için elendi; `add` ile eklenebilir)
- Gerçek cihazda TalkBack ile bir tur oynama ve en büyük yazı boyutunda menüye göz atma; tablet veya yatay telefonda pratik ekranlarına bakma (Aşama 13)
- **Aşama 15 — kapalı test (elle):** (gerçek telefonda reklam ve AB onay denemesi 2026-12-07 yapıldı) dahili test → kapalı test (en az 12 testçi, Google Grubu); 14 gün; üretim erişimi başvurusu. Yüklenecek dosyalar ve form cevapları hazır: `play-store/` (ekran görüntüleri emülatörden alındı, AAB 1.1.0+2 imzalı)
- Play Console: `play-store/README.md` sırasıyla (uygulama içeriği, mağaza girişi, kapalı test, AAB yükle, testçileri davet et). `symbols-1.1.0+2.zip` dosyasını güvenli bir yere yedekle
- Web sürümünü dene (Aşama 16): https://yerdema.github.io/Globsi/app/ masaüstü Chrome'da (küre akıcı mı, tekerlek/klavye çalışıyor mu) ve iPhone Safari'de (Paylaş > Ana Ekrana Ekle, uçak modunda açılıyor mu); gizlilik politikası adresi hâlâ açılıyor mu
- Profil modunda ölçüm (Aşama 14): `flutter run --profile` ile orta segment telefonda açılış süresi ve küre sürüklemede 60 fps korunuyor mu? DevTools > Performance
- Gradle 9.5.0'a yükseltme: `android/gradle/wrapper/gradle-wrapper.properties` içinde `gradle-9.3.1-all.zip` → `gradle-9.5.0-all.zip` (ilk derlemede ~200 MB iner; bağlantı yavaştı, Flutter şimdilik yalnızca uyarıyor)
- Her yayında `build/symbols/` klasörünü sürüm numarasıyla repo dışına yedekleme (gizlenmiş derlemenin çökme yığınlarını çözmek için)
- Ekip Modu'nu gerçek bir grupla deneme: sorular eğlenceli mi, geri sayım yeterli mi, rol ekranı başkasına görünüyor mu? (Aşama 10)
- Bilgi kartındaki ülke bilgilerine göz atma: özellikle elle düzeltilen diller ve para birimleri (`tool/country_facts_overrides.json`). Yanlış görünen bir şey varsa not et.
