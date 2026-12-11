import Foundation
import CoreLocation
import UIKit
import Observation

@MainActor
@Observable
final class GameStore {
    static let dailyQuestCount = 3
    static let maxRerolls = 2

    private(set) var state: GameState
    private let fileURL: URL
    private let inMemory: Bool

    init(inMemory: Bool = false) {
        let url = URL.documentsDirectory.appending(path: "realquest-state.json")
        fileURL = url
        self.inMemory = inMemory
        if !inMemory,
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(GameState.self, from: data) {
            state = decoded
        } else {
            state = GameState()
        }
        refreshDailyIfNeeded()
    }

    // MARK: - Kalıcılık

    private func update(_ change: (inout GameState) -> Void) {
        change(&state)
        save()
    }

    private func save() {
        guard !inMemory else { return }
        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("GameStore kaydedilemedi: \(error)")
        }
    }

    // MARK: - Profil

    func finishOnboarding(name: String) {
        update {
            $0.playerName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            $0.hasOnboarded = true
        }
    }

    func setName(_ name: String) {
        update { $0.playerName = name }
    }

    var displayName: String {
        let name = state.playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Gezgin" : name
    }

    // MARK: - Günlük görevler

    private static func dayKey(_ date: Date = .now) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    /// Gün değiştiyse yeni günlük görevleri seçer.
    func refreshDailyIfNeeded() {
        let today = Self.dayKey()
        guard state.dailyDay != today || state.dailyQuestIDs.isEmpty else { return }
        let picks = pickDailyQuests()
        update {
            $0.dailyDay = today
            $0.dailyQuestIDs = picks.map(\.id)
            $0.rerollsUsed = 0
        }
    }

    private func recentlyCompletedIDs(days: Int = 7) -> Set<String> {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        return Set(state.completed.filter { $0.date >= cutoff }.map(\.questID))
    }

    /// Her biri farklı kategoriden, son günlerde yapılmamış görevler seçer.
    private func pickDailyQuests() -> [Quest] {
        let recent = recentlyCompletedIDs()
        var result: [Quest] = []
        for category in QuestCategory.allCases.shuffled() where result.count < Self.dailyQuestCount {
            let pool = QuestCatalog.daily.filter { $0.category == category }
            let fresh = pool.filter { !recent.contains($0.id) }
            if let quest = (fresh.isEmpty ? pool : fresh).randomElement() {
                result.append(quest)
            }
        }
        return result
    }

    var todaysQuests: [Quest] {
        state.dailyQuestIDs.compactMap(QuestCatalog.quest(withID:))
    }

    var todaysDoneCount: Int {
        todaysQuests.filter { isDone($0) }.count
    }

    var rerollsLeft: Int { max(0, Self.maxRerolls - state.rerollsUsed) }

    func canReroll(_ quest: Quest) -> Bool {
        quest.seasonID == nil && rerollsLeft > 0 && !isDone(quest) && state.dailyQuestIDs.contains(quest.id)
    }

    /// Günlük görevi aynı kategoriden başka bir görevle değiştirir.
    func reroll(_ quest: Quest) {
        guard canReroll(quest), let index = state.dailyQuestIDs.firstIndex(of: quest.id) else { return }
        let excluded = Set(state.dailyQuestIDs).union(recentlyCompletedIDs())
        let pool = QuestCatalog.daily.filter { !excluded.contains($0.id) }
        let sameCategory = pool.filter { $0.category == quest.category }
        guard let replacement = (sameCategory.isEmpty ? pool : sameCategory).randomElement() else { return }
        if state.activeTimer?.questID == quest.id { cancelTimer() }
        update {
            $0.dailyQuestIDs[index] = replacement.id
            $0.rerollsUsed += 1
        }
    }

    // MARK: - Tamamlama

    /// Günlük görevler için "bugün yapıldı mı", sezon görevleri için "hiç yapıldı mı".
    func isDone(_ quest: Quest) -> Bool {
        if quest.seasonID != nil {
            return state.completed.contains { $0.questID == quest.id }
        }
        return state.completed.contains { $0.questID == quest.id && Calendar.current.isDateInToday($0.date) }
    }

    func latestRecord(for quest: Quest) -> CompletedQuest? {
        state.completed.last { $0.questID == quest.id }
    }

    @discardableResult
    func complete(_ quest: Quest, note: String?, coordinate: CLLocationCoordinate2D?, photo: UIImage? = nil) -> Celebration? {
        guard !isDone(quest) else { return nil }
        let levelBefore = level
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        let photoFileName = photo.flatMap(PhotoStore.save)
        let record = CompletedQuest(
            questID: quest.id,
            date: .now,
            note: (trimmed?.isEmpty ?? true) ? nil : trimmed,
            latitude: coordinate?.latitude,
            longitude: coordinate?.longitude,
            xp: quest.xp,
            photoFileName: photoFileName
        )
        let clearsTimer = state.activeTimer?.questID == quest.id
        update {
            $0.completed.append(record)
            if clearsTimer { $0.activeTimer = nil }
        }
        if clearsTimer { NotificationManager.cancelTimerNotification() }
        let levelAfter = level
        return Celebration(
            quest: quest,
            xp: quest.xp,
            newLevel: levelAfter > levelBefore ? levelAfter : nil,
            streak: streak,
            photoFileName: photoFileName
        )
    }

    // MARK: - İlerleme

    var totalXP: Int { state.completed.reduce(0) { $0 + $1.xp } }

    var level: Int { Leveling.level(forXP: totalXP) }

    var rank: Rank { Rank.forLevel(level) }

    var levelProgress: (current: Int, needed: Int, fraction: Double) {
        let base = Leveling.xpRequired(forLevel: level)
        let next = Leveling.xpRequired(forLevel: level + 1)
        let current = totalXP - base
        let needed = max(1, next - base)
        return (current, needed, Double(current) / Double(needed))
    }

    /// Kesintisiz görev yapılan gün sayısı. Haftada bir dinlenme günü seriyi bozmaz.
    var streak: Int { streakInfo.count }

    var streakInfo: StreakInfo {
        let calendar = Calendar.current
        let days = Set(state.completed.map { calendar.startOfDay(for: $0.date) })
        return Self.streakInfo(completionDays: days, now: .now, calendar: calendar)
    }

    /// Güncel seri içinde bu haftanın dinlenme günü kullanıldı mı?
    var restDayUsedThisWeek: Bool {
        guard let week = Calendar.current.dateInterval(of: .weekOfYear, for: .now) else { return false }
        return streakInfo.restDays.contains { week.contains($0) }
    }

    struct StreakInfo {
        /// Görev yapılan gün sayısı (dinlenme günleri sayılmaz).
        var count = 0
        /// Seriyi koruyan, görev yapılmamış günler.
        var restDays: Set<Date> = []
    }

    /// Seriyi bugünden geriye doğru sayar.
    /// - Bugün henüz bitmediği için bugün görev yapılmamış olması seriyi bozmaz.
    /// - Görev yapılmamış tek bir gün, o haftanın dinlenme günü sayılır (haftada en fazla bir).
    /// - Art arda iki gün atlanırsa ya da aynı hafta ikinci kez atlanırsa seri biter.
    static func streakInfo(completionDays days: Set<Date>, now: Date, calendar: Calendar) -> StreakInfo {
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return StreakInfo() }
        var info = StreakInfo()
        var restWeeks: Set<Date> = []
        var day = days.contains(today) ? today : yesterday
        while true {
            if days.contains(day) {
                info.count += 1
            } else {
                guard let previous = calendar.date(byAdding: .day, value: -1, to: day),
                      days.contains(previous),
                      let week = calendar.dateInterval(of: .weekOfYear, for: day)?.start,
                      !restWeeks.contains(week) else { break }
                restWeeks.insert(week)
                info.restDays.insert(day)
            }
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return info
    }

    func completionCount(in category: QuestCategory) -> Int {
        state.completed.filter { QuestCatalog.quest(withID: $0.questID)?.category == category }.count
    }

    var mappedCompletions: [CompletedQuest] {
        state.completed.filter { $0.coordinate != nil }
    }

    var unlockedChapters: [StoryChapter] {
        StoryChapter.all.filter { $0.level <= level }
    }

    // MARK: - Sezonlar

    func isUnlocked(_ season: QuestSeason) -> Bool {
        !season.isPremium || state.isPremium
    }

    func progress(of season: QuestSeason) -> (done: Int, total: Int) {
        let done = season.quests.filter { isDone($0) }.count
        return (done, season.quests.count)
    }

    var earnedTitles: [String] {
        QuestCatalog.seasons
            .filter { let p = progress(of: $0); return p.total > 0 && p.done == p.total }
            .map(\.reward)
    }

    /// Demo: Gerçek uygulamada StoreKit satın alımıyla değiştirilecek.
    func unlockPremium() {
        update { $0.isPremium = true }
    }

    // MARK: - Zamanlayıcı

    func timer(for quest: Quest) -> ActiveTimer? {
        state.activeTimer?.questID == quest.id ? state.activeTimer : nil
    }

    func startTimer(for quest: Quest) {
        guard let minutes = quest.timerMinutes else { return }
        let end = Date.now.addingTimeInterval(TimeInterval(minutes * 60))
        update { $0.activeTimer = ActiveTimer(questID: quest.id, endDate: end) }
        let title = quest.title
        Task {
            if await NotificationManager.requestAuthorization() {
                NotificationManager.scheduleTimerDone(questTitle: title, at: end)
            }
        }
    }

    func cancelTimer() {
        update { $0.activeTimer = nil }
        NotificationManager.cancelTimerNotification()
    }

    // MARK: - Hatırlatıcılar

    func setReminders(enabled: Bool) {
        update { $0.remindersEnabled = enabled }
        guard enabled else {
            NotificationManager.cancelDailyReminder()
            return
        }
        let hour = state.reminderHour
        Task {
            if await NotificationManager.requestAuthorization() {
                NotificationManager.scheduleDailyReminder(hour: hour)
            } else {
                update { $0.remindersEnabled = false }
            }
        }
    }

    func setReminderHour(_ hour: Int) {
        update { $0.reminderHour = hour }
        if state.remindersEnabled {
            NotificationManager.scheduleDailyReminder(hour: hour)
        }
    }

    // MARK: - Sıfırlama

    func resetAll() {
        NotificationManager.cancelDailyReminder()
        NotificationManager.cancelTimerNotification()
        PhotoStore.deleteAll()
        update { $0 = GameState() }
        refreshDailyIfNeeded()
    }
}
