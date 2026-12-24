# Google Play'e yayın

`.github/workflows/play-publish.yml`, Play Console hesabındaki tüm uygulamaların
sürümlerini Google Play Developer API ile yükler. Mantık
`tool/play/play_publish.py` içindedir. İş akışı yalnızca bu depodadır; diğer
uygulamaların imzalı paketleri de buradan gönderilir.

## Kurulum (2026-12-24, yapıldı)

- Google Cloud projesi: `globsi-play-publish` (faturalandırma kapalı).
- Servis hesabı: `globsi-publisher@globsi-play-publish.iam.gserviceaccount.com`.
- Play Console izinleri uygulama başına verilir ve altı uygulamada aynıdır
  (Globsi, Şebbo, Kabaca, Resulü Ekrem'in Hayatı, Exparter, Hamamcan): uygulama
  bilgilerini görüntüleme, test kanallarına yayınlama, mağazadaki varlığı ve
  politika beyanlarını yönetme. Üretime yayınlama ve finansal veri izni yoktur.
- **JSON anahtarı yoktur.** Google, `github` kimlik havuzundaki `globsi-repo`
  sağlayıcısı üzerinden yalnızca bu deponun `play-publish.yml` iş akışına
  güvenir. Dosyanın adı değişirse sağlayıcının koşulu da değişmelidir.

## Sürüm gönderme

1. O uygulamanın imzalı AAB'sini ve `notes.json` dosyasını (`{"tr-TR": "...", "en-US": "..."}`,
   dil başına en fazla 500 karakter) bu depoda taslak bir GitHub sürümüne ekle.
   Her uygulama için ayrı etiket kullan (ör. `kabaca-v1.4.0`) ve sürümü
   yayınlama: depo herkese açıktır.
2. Actions > **Play publish** > Run workflow, `package` alanında uygulamayı seç:
   - `check`: tüm uygulamalarda bağlantıyı dener, hiçbir şeyi değiştirmez.
   - `draft`: AAB'yi yükler, sürüm Play Console'da taslak olarak bekler.
   - `publish`: sürümü incelemeye gönderir. Önce `draft` yapılmışsa aynı AAB
     yeniden yüklenmez.

`alpha` kapalı test, `internal` dahili testtir. İncelemede bekleyen bir
değişiklik varsa iş akışı onu iptal etmez, hata verir; `cancel_review`
işaretliyse incelemeyi iptal edip tüm değişiklikleri yeniden gönderir. Üretim
sürümü bilerek kapsam dışıdır.

## Mağaza sayfası (Globsi)

**Kural:** Yeni sürümde arayüz değiştiyse mağaza metinleri ve ekran görüntüleri
yenilenir ve sürümle aynı anda incelemeye gider (`publish` + `with_listing`).

Kaynak `docs/store/`: `listing_{tr,en}.md` içindeki üç kod bloğu (ad, kısa
açıklama, tam açıklama), `screenshots/{tr,en}/` (telefon),
`screenshots-tablet/{tr,en}/` (7 ve 10 inç), öne çıkan görseller. Simge Play
Console'dan elle değiştirilir.
Tablet görüntüleri web derlemesinden 1280×720, 2x ölçekle çekilir.

- `listing-diff`: Play'dekiyle farkı yazar, hiçbir şeyi değiştirmez.
- `listing`: yalnızca mağaza sayfasını incelemeye gönderir.

## Yeni uygulama ekleme

1. Play Console > Kullanıcılar ve izinler > `globsi-publisher` > Uygulama ekle:
   yukarıdaki izinleri ver.
2. Paket adını `play_publish.py` içindeki `PACKAGES` listesine ve iş akışındaki
   `package` seçeneklerine ekle.
