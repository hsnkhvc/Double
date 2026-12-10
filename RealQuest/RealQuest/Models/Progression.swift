import Foundation

enum Leveling {
    /// Seviye L'ye ulaşmak için gereken toplam XP: 0, 100, 300, 600, 1000, ...
    static func xpRequired(forLevel level: Int) -> Int {
        50 * level * (level - 1)
    }

    static func level(forXP xp: Int) -> Int {
        var level = 1
        while xpRequired(forLevel: level + 1) <= xp { level += 1 }
        return level
    }
}

struct Rank {
    let title: String
    let symbol: String
    let minLevel: Int

    static let all: [Rank] = [
        Rank(title: "Çaylak Gezgin", symbol: "figure.walk", minLevel: 1),
        Rank(title: "Meraklı Kâşif", symbol: "figure.hiking", minLevel: 3),
        Rank(title: "Cesur Maceracı", symbol: "figure.climbing", minLevel: 5),
        Rank(title: "Şehir Efsanesi", symbol: "figure.run", minLevel: 8),
        Rank(title: "Bilge Gezgin", symbol: "figure.mind.and.body", minLevel: 12),
    ]

    static func forLevel(_ level: Int) -> Rank {
        all.last { $0.minLevel <= level } ?? all[0]
    }
}

struct StoryChapter: Identifiable {
    let id: Int
    let level: Int
    let title: String
    let text: String

    static let all: [StoryChapter] = [
        StoryChapter(id: 1, level: 1, title: "Uyanış",
            text: "Ekranın mavi ışığı yavaşça söndüğünde, uzun zamandır duymadığın bir ses fark ettin: pencerenin dışındaki dünya. Kuşlar, uzaktan gelen bir çay bardağı tıkırtısı, rüzgârın taşıdığı bir kahkaha.\n\nİçindeki küçük gezgin uyandı. \"Hadi,\" dedi, \"dışarıda seni bekleyen bir macera var.\""),
        StoryChapter(id: 2, level: 2, title: "İlk Sokak",
            text: "Her gün önünden geçtiğin o sokağa ilk kez saptın. Duvardaki solmuş bir afiş, pencerede uyuyan bir kedi, köşedeki eski bir saatçi.\n\nŞehir sana küçük bir sır fısıldadı: \"Ben sandığından çok daha büyüğüm. Bakmayı bilene her gün yeni bir yüzümü gösteririm.\""),
        StoryChapter(id: 3, level: 3, title: "Kayıp Harita",
            text: "Bir kitapçının tozlu rafında katlanmış, elle çizilmiş bir harita buldun. Üzerinde tanıdık sokaklar vardı ama bazı yerler işaretlenmişti: küçük yıldızlar, okunaksız notlar.\n\nBelki de harita bir yeri değil, bir yaşama biçimini gösteriyordu. Yıldızları birer birer bulma zamanı."),
        StoryChapter(id: 4, level: 5, title: "Yabancının Gülüşü",
            text: "Bir yabancıya söylediğin tek bir güzel söz, onun gününü değiştirdi. Gülümsemesi senin de gününü değiştirdi.\n\nHaritadaki ilk yıldızın anlamını o an çözdün: Maceralar yalnızca yerlerde değil, insanlarda saklıdır."),
        StoryChapter(id: 5, level: 7, title: "Sessizlik Ustası",
            text: "Telefonun çekmecede, sen bir bankta oturuyorsun. İlk dakikalar huzursuzdu; ellerin bir şey arıyordu. Sonra sessizlik açıldı ve içinden bir dünya çıktı: rüzgârın sesi, yaprakların gölgesi, kendi düşüncelerin.\n\nArtık dikkatini kimseye kaptırmıyorsun. Bu senin süper gücün."),
        StoryChapter(id: 6, level: 10, title: "Şehrin Kalbi",
            text: "Haritadaki yıldızların çoğu artık senin anılarınla dolu. Sokaklar seni tanıyor; simitçi selam veriyor, kedi peşinden geliyor.\n\nBir gece yüksek bir tepeden şehre bakarken anladın: Şehrin kalbi, onu gerçekten yaşayanların adımlarında atar."),
        StoryChapter(id: 7, level: 15, title: "Efsane",
            text: "Bir gün haritanın son yıldızına vardın. Orada bir not vardı, senin el yazınla: \"Sıradaki gezgine bu haritayı bırak.\"\n\nEfsaneler doğmaz, yürüyerek yapılır. Artık sen de birinin ilk sokağısın."),
    ]
}
