# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-06_

## Önceki adım
**Aşama 9 — Sınır Komşusu Modu** tamamlandı: motor + testler, çoklu seçimli soru ekranı, cevaptan sonra komşuların vurgulandığı küçük küre, tur özeti, istatistik, ana menü kartı.

## Şu an
**Aşama 10 — Ekip Modu (Ajan / Subay).** Saf Dart oyun durumu, soru havuzu, rol dağıtma akışı, eleme (pas / eşitlik), Ajan'ın tahmini.

## Sonraki adım
Aşama 11 — Öğrenmeyi derinleştirme.

## Notlar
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
- Bilgi kartındaki ülke bilgilerine göz atma: özellikle elle düzeltilen diller ve para birimleri (`tool/country_facts_overrides.json`). Yanlış görünen bir şey varsa not et.
