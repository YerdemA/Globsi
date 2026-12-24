# Google Play'e yayın

`.github/workflows/play-publish.yml`, `com.yerdema.globsi` sürümlerini Google
Play Developer API ile yükler. Mantık `tool/play/play_publish.py` içindedir.

## Kurulum (2026-12-24, yapıldı)

- Google Cloud projesi: `globsi-play-publish` (faturalandırma kapalı).
- Servis hesabı: `globsi-publisher@globsi-play-publish.iam.gserviceaccount.com`.
- Play Console izinleri (yalnızca Globsi): uygulama bilgilerini görüntüleme, test
  kanallarına yayınlama, mağazadaki varlığı ve politika beyanlarını yönetme.
  Üretime yayınlama ve finansal veri izni yoktur.
- **JSON anahtarı yoktur.** Google, `github` kimlik havuzundaki `globsi-repo`
  sağlayıcısı üzerinden yalnızca bu deponun `play-publish.yml` iş akışına
  güvenir. Dosyanın adı değişirse sağlayıcının koşulu da değişmelidir.

## Sürüm gönderme

1. İmzalı AAB'yi ve `notes.json` dosyasını (`{"tr-TR": "...", "en-US": "..."}`,
   dil başına en fazla 500 karakter) taslak bir GitHub sürümüne ekle.
2. Actions > **Play publish** > Run workflow:
   - `check`: bağlantıyı dener, hiçbir şeyi değiştirmez.
   - `draft`: AAB'yi yükler, sürüm Play Console'da taslak olarak bekler.
   - `publish`: sürümü incelemeye gönderir. Önce `draft` yapılmışsa aynı AAB
     yeniden yüklenmez.

`alpha` kapalı test, `internal` dahili testtir. İncelemede bekleyen bir
değişiklik varsa iş akışı onu iptal etmez, hata verir. Üretim sürümü bilerek
kapsam dışıdır.
