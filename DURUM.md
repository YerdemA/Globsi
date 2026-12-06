# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-06_

## Önceki adım
**Aşama 14 — Optimizasyon ve güvenlik** tamamlandı (profil ölçümü hariç, kullanıcıda). Bayraklar 667 KB (derleyici ayarı; Sırbistan arması hatası da düzeldi), yayın APK'sı 21,9 MB, material_ui geçişi, `flutter analyze` temiz, izinler azaltıldı, düz HTTP kapalı, bozuk kayıt verisi testleri, sır taraması temiz, gizlilik politikası güncel. Öncesinde Aşama 13 (erişilebilirlik ve geniş ekran) bitti.

## Şu an
**Aşama 16 — Web sürümü.** (Aşama 15'in hazırlık kısmı bitti; kalanı elle, aşağıdaki listede.)

## Sonraki adım
Aşama 15'in elle yapılacak kısmı (kapalı test) ve yol haritası sonrası işler.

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
- **Aşama 15 — kapalı test (elle):** gerçek reklam ID'leri ve AB onay formuyla son deneme (`docs/ADS_TEST_CHECKLIST.md`); yeni modların ekran görüntülerini cihazdan alıp `docs/store/screenshots/{tr,en}/` altına koy ve `dart run tool/store/strip_png_alpha.dart`; Play Console'a güncel açıklamalar (`docs/store/listing_*.md`), veri güvenliği, içerik derecelendirmesi; dahili test → kapalı test (en az 12 testçi, Google Grubu, `docs/TESTER_GUIDE.md`); 14 gün; üretim erişimi başvurusu. AAB için yayın komutu `docs/RELEASE_CHECKLIST.md` adım 6 (sürüm 1.1.0+2)
- v1.1-dev dalını main'e birleştirme kararı (izin gerekir)
- Profil modunda ölçüm (Aşama 14): `flutter run --profile` ile orta segment telefonda açılış süresi ve küre sürüklemede 60 fps korunuyor mu? DevTools > Performance
- Gradle 9.5.0'a yükseltme: `android/gradle/wrapper/gradle-wrapper.properties` içinde `gradle-9.3.1-all.zip` → `gradle-9.5.0-all.zip` (ilk derlemede ~200 MB iner; bağlantı yavaştı, Flutter şimdilik yalnızca uyarıyor)
- Her yayında `build/symbols/` klasörünü sürüm numarasıyla repo dışına yedekleme (gizlenmiş derlemenin çökme yığınlarını çözmek için)
- Ekip Modu'nu gerçek bir grupla deneme: sorular eğlenceli mi, geri sayım yeterli mi, rol ekranı başkasına görünüyor mu? (Aşama 10)
- Bilgi kartındaki ülke bilgilerine göz atma: özellikle elle düzeltilen diller ve para birimleri (`tool/country_facts_overrides.json`). Yanlış görünen bir şey varsa not et.
