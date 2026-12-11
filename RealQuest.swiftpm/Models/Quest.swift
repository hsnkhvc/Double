import SwiftUI
import CoreLocation

enum QuestCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case exploration, social, detox, mindfulness, growth

    var id: String { rawValue }

    var title: String {
        switch self {
        case .exploration: "Keşif"
        case .social: "Sosyal"
        case .detox: "Dijital Detoks"
        case .mindfulness: "Farkındalık"
        case .growth: "Gelişim"
        }
    }

    /// Karakterin bu kategoriyle gelişen özelliği.
    var attributeName: String {
        switch self {
        case .exploration: "Merak"
        case .social: "Bağ"
        case .detox: "Odak"
        case .mindfulness: "Huzur"
        case .growth: "Güç"
        }
    }

    var symbol: String {
        switch self {
        case .exploration: "map.fill"
        case .social: "person.2.fill"
        case .detox: "iphone.slash"
        case .mindfulness: "sun.horizon.fill"
        case .growth: "flame.fill"
        }
    }

    var color: Color {
        switch self {
        case .exploration: Theme.teal
        case .social: Theme.coral
        case .detox: Theme.plum
        case .mindfulness: Theme.sunset
        case .growth: Theme.sky
        }
    }
}

struct Quest: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let category: QuestCategory
    let xp: Int
    /// Dolu ise görev, telefonsuz geçirilecek bir süre (dakika) içerir.
    var timerMinutes: Int? = nil
    /// Tamamlanınca konum haritaya eklenebilir.
    var tracksLocation: Bool = false
    /// Bir sezona (temalı macera) aitse sezon kimliği.
    var seasonID: String? = nil
}

struct CompletedQuest: Codable, Identifiable, Hashable {
    var id = UUID()
    let questID: String
    let date: Date
    var note: String?
    var latitude: Double?
    var longitude: Double?
    let xp: Int
    /// Anı defterine eklenen fotoğrafın dosya adı (bkz. PhotoStore).
    var photoFileName: String? = nil

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct ActiveTimer: Codable, Equatable {
    let questID: String
    let endDate: Date
}

struct QuestSeason: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]
    let isPremium: Bool
    /// Sezon bitince kazanılan unvan.
    let reward: String
    let quests: [Quest]

    static func == (lhs: QuestSeason, rhs: QuestSeason) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct Celebration: Identifiable {
    let id = UUID()
    let quest: Quest
    let xp: Int
    let newLevel: Int?
    let streak: Int
    var photoFileName: String? = nil
}
