# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-06_

## Önceki adım
**Yayın hazırlığı** (2026-12-07): v1.1-dev → main birleştirildi, GitHub Pages kaynağı "GitHub Actions" yapıldı; web sürümü https://yerdema.github.io/Globsi/app/ adresinde yayında, gizlilik politikası adresi çalışıyor. Emülatörden TR/EN telefon (8'er) ve tablet (4'er) ekran görüntüleri alındı. İmzalı 1.1.0+2 AAB (gerçek reklam kimlikleriyle) ve semboller, mağaza metinleri, görseller, sürüm notları, uygulama içeriği form cevapları ve testçi davet metni yerel `play-store/` klasöründe (git dışı).

## Şu an
Kodlanabilir işler bitti. Sıra Play Console'da: `play-store/README.md` adımları.

## Sonraki adım
Kapalı test sürecinden gelecek geri bildirimler.

## Notlar
- material → `material_ui` geçişi yapıldı (Aşama 14). `MaterialApp`'e `AppLocalizations.localizationsDelegates` verme: üretilen liste SDK'nın eski Material yerelleştirmesini içerir, `material_ui` widget'ları onu görmez (`lib/app/app.dart`). Testlerde de `material_ui`/`cupertino_ui` temsilcileri kullanılır. `dart fix --apply` yerine `--code=<kural>` ile sınırlı kullan.
- Flutter 3.50.1'e geçilmiş; `material.dart` kullanımdan kaldırma uyarıları (`flutter analyze` ~64 info) Aşama 14'te topluca çözülecek. Bunların dışında analiz temiz.
- Windows'ta `flutter test` tüm paketle birlikte koşunca Dart VM bir kez iş parçacığı açamadı; `flutter test --concurrency=2` sorunsuz.

## Açık kararlar
- Yok.

## Verilen kararlar
- 2026-12-06 — Ekip Modu'nda oylama sözlü yapılır, uygulamaya yalnızca elenen kişi girilir.
- 2026-12-06 — Elenen Ajan ülkeyi arama listesinden tahmin eder; bilirse Ajan kazanır.
- 2026-12-06 — Ekip Modu'nda eleme turunda pas hakkı var; oy eşitliği de pas sayılır.

## Çalışma biçimi
- Claude aşamaları sırayla, durmadan ilerletir. Commit ve push için izin sormaz.
- İzin gerektiren işler ve elle yapılması gerekenler aşağıdaki listeye yazılır ve sonraya bırakılır.

## Kullanıcıdan beklenenler (izin / elle)
- Gerçek telefonda kontrol: iki parmakla yakınlaştırma parmakların arasındaki noktaya göre doğal hissettiriyor mu? (Aşama 8)
- Gerçek telefonda Sınır Komşusu Modu: özellikle Rusya ve Çin gibi 28 şıklı sorular rahat kullanılıyor mu? (Aşama 9)
- Zorluk etiketlerini gözden geçirme (Aşama 11): kapalı testten gelen istatistiklerle; hangi ülkelerin çok karıştırıldığına bakılıp `difficulty` değerleri ayarlanmalı
- Futbolcu listesine göz atma (Aşama 12): `assets/data/footballers.json` otomatik seçildi. Yanlış/uygunsuz isim görürsen Wikidata kimliğini (`id`) `tool/footballers_overrides.json` içindeki `exclude` listesine ekleyip `dart run tool/fetch_footballers.dart` çalıştır (ör. Arda Güler'in Wikidata etiketi bozuk olduğu için elendi; `add` ile eklenebilir)
- Gerçek cihazda TalkBack ile bir tur oynama ve en büyük yazı boyutunda menüye göz atma; tablet veya yatay telefonda pratik ekranlarına bakma (Aşama 13)
- **Aşama 15 — kapalı test (elle):** gerçek reklam ID'leri ve AB onay formuyla gerçek telefonda son deneme (`docs/ADS_TEST_CHECKLIST.md`); dahili test → kapalı test (en az 12 testçi, Google Grubu); 14 gün; üretim erişimi başvurusu. Yüklenecek dosyalar ve form cevapları hazır: `play-store/` (ekran görüntüleri emülatörden alındı, AAB 1.1.0+2 imzalı)
- Play Console: `play-store/README.md` sırasıyla (uygulama içeriği, mağaza girişi, kapalı test, AAB yükle, testçileri davet et). `symbols-1.1.0+2.zip` dosyasını güvenli bir yere yedekle
- Web sürümünü dene (Aşama 16): https://yerdema.github.io/Globsi/app/ masaüstü Chrome'da (küre akıcı mı, tekerlek/klavye çalışıyor mu) ve iPhone Safari'de (Paylaş > Ana Ekrana Ekle, uçak modunda açılıyor mu); gizlilik politikası adresi hâlâ açılıyor mu
- Profil modunda ölçüm (Aşama 14): `flutter run --profile` ile orta segment telefonda açılış süresi ve küre sürüklemede 60 fps korunuyor mu? DevTools > Performance
- Gradle 9.5.0'a yükseltme: `android/gradle/wrapper/gradle-wrapper.properties` içinde `gradle-9.3.1-all.zip` → `gradle-9.5.0-all.zip` (ilk derlemede ~200 MB iner; bağlantı yavaştı, Flutter şimdilik yalnızca uyarıyor)
- Her yayında `build/symbols/` klasörünü sürüm numarasıyla repo dışına yedekleme (gizlenmiş derlemenin çökme yığınlarını çözmek için)
- Ekip Modu'nu gerçek bir grupla deneme: sorular eğlenceli mi, geri sayım yeterli mi, rol ekranı başkasına görünüyor mu? (Aşama 10)
- Bilgi kartındaki ülke bilgilerine göz atma: özellikle elle düzeltilen diller ve para birimleri (`tool/country_facts_overrides.json`). Yanlış görünen bir şey varsa not et.
