import SwiftUI

struct TodayView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PlayerHeaderCard()

                    if let timer = store.state.activeTimer,
                       let quest = QuestCatalog.quest(withID: timer.questID) {
                        NavigationLink(value: quest) {
                            ActiveTimerBanner(quest: quest, endDate: timer.endDate)
                        }
                        .buttonStyle(.plain)
                    }

                    SectionHeader(title: "Bugünün Görevleri",
                                  trailing: "\(store.todaysDoneCount)/\(store.todaysQuests.count)")

                    ForEach(store.todaysQuests) { quest in
                        NavigationLink(value: quest) {
                            QuestCard(quest: quest, isCompleted: store.isDone(quest))
                        }
                        .buttonStyle(.plain)
                    }

                    if !store.todaysQuests.isEmpty && store.todaysDoneCount == store.todaysQuests.count {
                        AllDoneCard()
                    } else if store.rerollsLeft > 0 {
                        Label("Bir görev sana uymadıysa içine girip değiştirebilirsin (\(store.rerollsLeft) hak).",
                              systemImage: "arrow.triangle.2.circlepath")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .readableWidth()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Bugün")
            .navigationDestination(for: Quest.self) { QuestDetailView(quest: $0) }
        }
    }
}

struct PlayerHeaderCard: View {
    @Environment(GameStore.self) private var store

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Günaydın"
        case 12..<18: "İyi günler"
        default: "İyi akşamlar"
        }
    }

    var body: some View {
        let rank = store.rank
        let progress = store.levelProgress

        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.85))
                    Text(store.displayName)
                        .font(.title.bold())
                    Text("\(rank.title) · Seviye \(store.level)")
                        .font(.subheadline.weight(.semibold))
                }
                Spacer()
                Image(systemName: rank.symbol)
                    .font(.system(size: 30, weight: .bold))
                    .frame(width: 64, height: 64)
                    .background(Color.white.opacity(0.2), in: Circle())
            }

            XPBar(fraction: progress.fraction, tint: .white)

            HStack {
                Label("\(progress.current)/\(progress.needed) XP", systemImage: "sparkles")
                Spacer()
                Label("\(store.streak) gün seri", systemImage: "flame.fill")
            }
            .font(.footnote.weight(.semibold))

            if store.streak > 0 {
                Label(
                    store.restDayUsedThisWeek
                        ? "Bu haftaki dinlenme günün kullanıldı. Bu hafta bir gün daha atlarsan serin sıfırlanır."
                        : "Haftada bir gün ara verebilirsin, serin bozulmaz.",
                    systemImage: store.restDayUsedThisWeek ? "bed.double.fill" : "shield.lefthalf.filled"
                )
                .font(.caption)
                .foregroundStyle(Color.white.opacity(0.85))
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(Theme.heroGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

struct ActiveTimerBanner: View {
    let quest: Quest
    let endDate: Date

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = max(0, endDate.timeIntervalSince(context.date))
            HStack(spacing: 14) {
                Image(systemName: remaining > 0 ? "hourglass" : "checkmark.seal.fill")
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(remaining > 0 ? "Görev sürüyor" : "Süre doldu, tamamla!")
                        .font(.caption.bold())
                        .opacity(0.85)
                    Text(quest.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }
                Spacer()
                Text(TimeFormat.clock(remaining))
                    .font(.title3.monospacedDigit().bold())
            }
            .foregroundStyle(.white)
            .padding()
            .background(
                LinearGradient(colors: [Theme.plum, Theme.coral], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
        }
    }
}

struct AllDoneCard: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(Theme.sunset)
            Text("Bugünlük tüm görevler tamam!")
                .font(.headline)
            Text("Yarın yeni görevler seni bekliyor. Bu arada Maceralar sekmesindeki sezonlara göz atabilirsin.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card()
    }
}

#Preview {
    TodayView()
        .environment(GameStore(inMemory: true))
        .environment(LocationManager())
}
