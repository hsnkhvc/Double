# Gerçek Hayat Görevleri (RealQuest)

Ekran bağımlılığını oyuna çeviren bir iOS uygulaması. Kullanıcıya her gün gerçek
hayatta yapacağı küçük görevler verir; görevler tamamlandıkça karakter seviye
atlar, özellikleri gelişir ve hikâyenin yeni bölümleri açılır.

## Özellikler

- **Günlük görevler:** 110 görevlik havuzdan her gün farklı kategorilerden 3 görev (Keşif, Sosyal,
  Dijital Detoks, Farkındalık, Gelişim). Son 7 günde yapılanlar tekrar gelmez.
  Beğenmediğin görevi günde 2 kez değiştirebilirsin.
- **Telefonsuz zamanlayıcı:** "Bir saat sosyal medya kullanma" gibi görevlerde
  zamanlayıcı başlar, uygulama kapalıyken de çalışır, süre dolunca bildirim gelir.
  Görev ancak süre bitince tamamlanabilir.
- **Karakter ve hikâye:** XP, seviye, unvanlar (Çaylak Gezgin → Bilge Gezgin),
  5 özellik (Merak, Bağ, Odak, Huzur, Güç) ve seviyeyle açılan 7 hikâye bölümü.
- **Seri:** Kesintisiz görev yapılan gün sayısı. Haftada bir dinlenme günü
  seriyi bozmaz; art arda iki gün ya da aynı hafta ikinci kez atlanırsa seri sıfırlanır.
- **Anı defteri:** Her göreve not ve fotoğraf (kamera ya da galeri) ekleyebilirsin.
- **Paylaşım kartı:** Tamamlanan görev, fotoğrafınla birlikte 1080×1350 görsel kart olarak paylaşılır.
- **Keşif haritası:** Konumlu görevler tamamlandığında haritana iz bırakır.
- **Temalı maceralar (sezonlar):** Ücretsiz "İlk Adımlar" + Premium
  "Şehrin Sırları", "Dijital Oruç Haftası", "Cesaret Sezonu". Sezonu bitirince unvan kazanılır.
- **Premium ekranı:** Gelir modeli için hazır ekran. Şu an *demo*: düğme kilidi
  ücretsiz açar (gerçek ödeme yok).
- **Hatırlatıcı:** Seçilen saatte günlük bildirim.
- Arkadaş grupları ve şehir paketleri "Yakında" olarak gösteriliyor.

## Çalıştırma

Proje bir **Swift Playgrounds uygulama paketi** (`RealQuest.swiftpm`), iOS **17.0+**.

- **iPad:** Swift Playgrounds uygulamasında `RealQuest.swiftpm` klasörünü aç ve ▶︎ ile çalıştır.
- **Mac:** `RealQuest.swiftpm` klasörünü Xcode 16+ veya Swift Playgrounds ile aç.

Paket kimliği, sürüm, izinler ve ikon `RealQuest.swiftpm/Package.swift` içinde
tanımlı. Bunları Playgrounds'taki *Uygulama Ayarları* ekranından da değiştirebilirsin.

## Yapı

```
RealQuest.swiftpm/
├── Package.swift  Uygulama ayarları (kimlik, sürüm, izinler)
├── App/           Uygulama girişi, tema
├── Models/        Görev, sezon, seviye/unvan/hikâye modelleri, görev kataloğu
├── Store/         GameStore (@Observable, JSON ile kalıcı durum)
├── Services/      Bildirimler, konum
└── Views/         Bugün, Maceralar, Karakter, Harita, Ayarlar, Onboarding
```

Veriler cihazda `Documents/realquest-state.json` dosyasında, anı fotoğrafları
`Documents/photos/` klasöründe tutulur.

## Sonraki adımlar

- Premium için StoreKit 2 abonelikleri
- Arkadaş grupları için backend (ör. CloudKit / Firebase)
- Widget ile günün görevlerini ana ekranda gösterme
- Yerelleştirme (İngilizce)
