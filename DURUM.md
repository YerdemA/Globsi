# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-06_

## Önceki adım
**Aşama 12 — Futbol Modu** tamamlandı: Wikidata'dan 156 ülke / 1065 futbolcu (`tool/fetch_footballers.dart`), mevcut motorla futbol sorusu, veri doğrulama testleri. Öncesinde **Aşama 11** (başkent, haritada bul, akıllı tekrar, günlük meydan okuma, rozetler, yeni soru tipleri) bitti.

## Şu an
**Aşama 13 — Erişilebilirlik ve geniş ekranlar.**

## Sonraki adım
Aşama 14 — Optimizasyon ve güvenlik.

## Notlar
- `dart fix --apply` KULLANMA: Flutter 3.50'de material → material_ui geçişini de uygular ve pubspec'e paket ekler (Aşama 14 işi). Lint düzeltmeleri elle yapılır.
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
- Ekip Modu'nu gerçek bir grupla deneme: sorular eğlenceli mi, geri sayım yeterli mi, rol ekranı başkasına görünüyor mu? (Aşama 10)
- Bilgi kartındaki ülke bilgilerine göz atma: özellikle elle düzeltilen diller ve para birimleri (`tool/country_facts_overrides.json`). Yanlış görünen bir şey varsa not et.
