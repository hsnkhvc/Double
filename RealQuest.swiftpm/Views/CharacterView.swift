import SwiftUI

struct CharacterView: View {
    @Environment(GameStore.self) private var store
    @State private var showSettings = false
    @State private var selectedChapter: StoryChapter?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    avatarCard
                    statsRow
                    attributesCard
                    storyCard
                    journalCard
                }
                .padding()
                .readableWidth()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Karakter")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape.fill") }
                        .accessibilityLabel("Ayarlar")
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(item: $selectedChapter) { StoryChapterView(chapter: $0) }
        }
    }

    // MARK: Avatar

    private var avatarCard: some View {
        let rank = store.rank
        let progress = store.levelProgress
        let nextRank = Rank.all.first { $0.minLevel > store.level }

        return VStack(spacing: 12) {
            Image(systemName: rank.symbol)
                .font(.system(size: 60, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 130, height: 130)
                .background(Theme.heroGradient, in: Circle())
                .overlay(alignment: .bottomTrailing) {
                    Text("\(store.level)")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Theme.sunset, in: Circle())
                        .overlay(Circle().stroke(Color(.secondarySystemGroupedBackground), lineWidth: 4))
                }
            Text(store.displayName)
                .font(.title.bold())
            Text(rank.title)
                .font(.headline)
                .foregroundStyle(Theme.teal)
            if !store.earnedTitles.isEmpty {
                Text(store.earnedTitles.joined(separator: " · "))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.sunset)
            }
            XPBar(fraction: progress.fraction)
                .padding(.top, 4)
            HStack {
                Text("\(progress.current)/\(progress.needed) XP")
                Spacer()
                if let nextRank {
                    Text("Sonraki unvan: \(nextRank.title) (Sv. \(nextRank.minLevel))")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .card()
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatTile(value: "\(store.state.completed.count)", label: "Görev", symbol: "checkmark.seal.fill", tint: Theme.teal)
            StatTile(value: "\(store.streak)", label: "Gün seri", symbol: "flame.fill", tint: Theme.coral)
            StatTile(value: "\(store.totalXP)", label: "Toplam XP", symbol: "sparkles", tint: Theme.sunset)
        }
    }

    // MARK: Özellikler

    private var attributesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Özellikler").font(.headline)
            ForEach(QuestCategory.allCases) { category in
                let count = store.completionCount(in: category)
                let attributeLevel = count / 3 + 1
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label(category.attributeName, systemImage: category.symbol)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(category.color)
                        Spacer()
                        Text("Sv. \(attributeLevel)")
                            .font(.subheadline.weight(.bold))
                    }
                    XPBar(fraction: Double(count % 3) / 3, tint: category.color, height: 8)
                }
            }
            Text("Her kategoride 3 görev, ilgili özelliği bir seviye yükseltir.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .card()
    }

    // MARK: Hikâye

    private var storyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Gezginin Hikâyesi").font(.headline)
                Spacer()
                Text("\(store.unlockedChapters.count)/\(StoryChapter.all.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            ForEach(StoryChapter.all) { chapter in
                let unlocked = chapter.level <= store.level
                Button {
                    if unlocked { selectedChapter = chapter }
                } label: {
                    HStack(spacing: 12) {
                        Text("\(chapter.id)")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(unlocked ? Theme.plum : Color.gray.opacity(0.5), in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(unlocked ? chapter.title : "Kilitli bölüm")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(unlocked ? Color.primary : Color.secondary)
                            if !unlocked {
                                Text("Seviye \(chapter.level)'de açılır")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: unlocked ? "book.fill" : "lock.fill")
                            .foregroundStyle(unlocked ? Theme.plum : Color.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!unlocked)
            }
        }
        .card()
    }

    // MARK: Anı defteri

    private var journalCard: some View {
        let recent = Array(store.state.completed.reversed().prefix(4))

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Anı Defteri").font(.headline)
                Spacer()
                if !store.state.completed.isEmpty {
                    NavigationLink("Tümü") { JournalView() }
                        .font(.subheadline.weight(.semibold))
                }
            }
            if recent.isEmpty {
                Text("Tamamladığın görevler ve notların burada birikecek.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(recent) { record in
                    JournalRow(record: record)
                }
            }
        }
        .card()
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
            Text(value)
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct JournalRow: View {
    let record: CompletedQuest

    var body: some View {
        let quest = QuestCatalog.quest(withID: record.questID)
        let category = quest?.category ?? .exploration

        HStack(alignment: .top, spacing: 12) {
            Image(systemName: category.symbol)
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(category.color, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(quest?.title ?? "Görev")
                    .font(.subheadline.weight(.semibold))
                Text(record.date.formatted(date: .abbreviated, time: .shortened) + " · +\(record.xp) XP")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let note = record.note {
                    Text("“\(note)”")
                        .font(.footnote)
                        .italic()
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
            if let fileName = record.photoFileName, let image = PhotoStore.image(named: fileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityLabel("Görev fotoğrafı")
            }
            if record.coordinate != nil {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(Theme.teal)
            }
        }
    }
}

struct JournalView: View {
    @Environment(GameStore.self) private var store

    var body: some View {
        List {
            ForEach(Array(store.state.completed.reversed())) { record in
                JournalRow(record: record)
                    .padding(.vertical, 4)
            }
        }
        .navigationTitle("Anı Defteri")
    }
}

struct StoryChapterView: View {
    let chapter: StoryChapter
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Bölüm \(chapter.id)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Theme.plum)
                        .textCase(.uppercase)
                    Text(chapter.title)
                        .font(.largeTitle.bold())
                    Text(chapter.text)
                        .font(.system(.title3, design: .serif))
                        .lineSpacing(6)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    CharacterView()
        .environment(GameStore(inMemory: true))
        .environment(LocationManager())
}
