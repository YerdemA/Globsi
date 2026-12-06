# Globsi — Durum

Bu dosya kısa tutulur: bir önceki adım, şu anki adım ve sonraki adım. Her iş adımının sonunda güncellenir. "Şu an" bölümü "Önceki"ye kayar, "Sonraki" bölümü "Şu an" olur. Ayrıntılı plan `docs/ROADMAP.md` içindedir.

_Son güncelleme: 2026-12-06_

## Önceki adım
**Yol haritası yenilendi** (Aşama 8–16), `DURUM.md` eklendi. Çalışma dalı: `v1.1-dev`.

## Şu an
**Aşama 8 — Hızlı iyileştirmeler.** Tamamlananlar: filtrelerin mod başına hatırlanması, karışık başlayan kart destesi, parmakların ortasına göre yakınlaştırma, Keşfet'te ülke arama (TR/EN, Türkçe karakter duyarsız).

## Sonraki adım
Aşama 8'in son maddesi: bilgi kartına nüfus, yüzölçümü, para birimi ve resmî dil (Wikidata, CC0). Ardından Aşama 9 — Sınır Komşusu Modu.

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
- Yok.
