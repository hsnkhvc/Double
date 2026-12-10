import Foundation

/// Diske kaydedilen tüm oyun durumu.
struct GameState: Codable {
    var playerName = ""
    var hasOnboarded = false
    var completed: [CompletedQuest] = []
    var dailyDay = ""
    var dailyQuestIDs: [String] = []
    var rerollsUsed = 0
    var isPremium = false
    var activeTimer: ActiveTimer?
    var remindersEnabled = false
    var reminderHour = 9

    init() {}

    enum CodingKeys: String, CodingKey {
        case playerName, hasOnboarded, completed, dailyDay, dailyQuestIDs, rerollsUsed
        case isPremium, activeTimer, remindersEnabled, reminderHour
    }

    // Eksik alanlara tolerans: ileride yeni alan eklendiğinde eski kayıtlar bozulmasın.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        playerName = try c.decodeIfPresent(String.self, forKey: .playerName) ?? ""
        hasOnboarded = try c.decodeIfPresent(Bool.self, forKey: .hasOnboarded) ?? false
        completed = try c.decodeIfPresent([CompletedQuest].self, forKey: .completed) ?? []
        dailyDay = try c.decodeIfPresent(String.self, forKey: .dailyDay) ?? ""
        dailyQuestIDs = try c.decodeIfPresent([String].self, forKey: .dailyQuestIDs) ?? []
        rerollsUsed = try c.decodeIfPresent(Int.self, forKey: .rerollsUsed) ?? 0
        isPremium = try c.decodeIfPresent(Bool.self, forKey: .isPremium) ?? false
        activeTimer = try c.decodeIfPresent(ActiveTimer.self, forKey: .activeTimer)
        remindersEnabled = try c.decodeIfPresent(Bool.self, forKey: .remindersEnabled) ?? false
        reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 9
    }
}
