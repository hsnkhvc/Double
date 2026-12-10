# Gerçek Hayat Görevleri (RealQuest)

Ekran bağımlılığını oyuna çeviren bir iOS uygulaması. Kullanıcıya her gün gerçek
hayatta yapacağı küçük görevler verir; görevler tamamlandıkça karakter seviye
atlar, özellikleri gelişir ve hikâyenin yeni bölümleri açılır.

## Özellikler

- **Günlük görevler:** Her gün farklı kategorilerden 3 görev (Keşif, Sosyal,
  Dijital Detoks, Farkındalık, Gelişim). Son 7 günde yapılanlar tekrar gelmez.
  Beğenmediğin görevi günde 2 kez değiştirebilirsin.
- **Telefonsuz zamanlayıcı:** "Bir saat sosyal medya kullanma" gibi görevlerde
  zamanlayıcı başlar, uygulama kapalıyken de çalışır, süre dolunca bildirim gelir.
  Görev ancak süre bitince tamamlanabilir.
- **Karakter ve hikâye:** XP, seviye, unvanlar (Çaylak Gezgin → Bilge Gezgin),
  5 özellik (Merak, Bağ, Odak, Huzur, Güç) ve seviyeyle açılan 7 hikâye bölümü.
- **Seri:** Kesintisiz görev yapılan gün sayısı.
- **Anı defteri:** Her göreve not ekleyebilirsin.
- **Keşif haritası:** Konumlu görevler tamamlandığında haritana iz bırakır.
- **Temalı maceralar (sezonlar):** Ücretsiz "İlk Adımlar" + Premium
  "Şehrin Sırları", "Dijital Oruç Haftası", "Cesaret Sezonu". Sezonu bitirince unvan kazanılır.
- **Premium ekranı:** Gelir modeli için hazır ekran. Şu an *demo*: düğme kilidi
  ücretsiz açar (gerçek ödeme yok).
- **Hatırlatıcı:** Seçilen saatte günlük bildirim.
- Arkadaş grupları ve şehir paketleri "Yakında" olarak gösteriliyor.

## Çalıştırma

Gereksinimler: **Xcode 16+**, iOS **17.0+**.

1. `RealQuest/RealQuest.xcodeproj` dosyasını Xcode ile aç.
2. *Signing & Capabilities* altında kendi Team'ini seç
   (gerekirse `com.example.realquest` paket kimliğini değiştir).
3. Bir iPhone simülatörü ya da cihaz seçip **Run** (⌘R).

Proje Xcode 16'nın klasör senkronizasyonunu kullanır: `RealQuest/RealQuest/`
altına eklediğin her dosya otomatik olarak projeye dahil olur.

## Yapı

```
RealQuest/RealQuest/
├── App/          Uygulama girişi, tema
├── Models/       Görev, sezon, seviye/unvan/hikâye modelleri, görev kataloğu
├── Store/        GameStore (@Observable, JSON ile kalıcı durum)
├── Services/     Bildirimler, konum
└── Views/        Bugün, Maceralar, Karakter, Harita, Ayarlar, Onboarding
```

Veriler cihazda `Documents/realquest-state.json` dosyasında tutulur.

## Sonraki adımlar

- Premium için StoreKit 2 abonelikleri
- Arkadaş grupları için backend (ör. CloudKit / Firebase)
- Widget ile günün görevlerini ana ekranda gösterme
- Yerelleştirme (İngilizce)
