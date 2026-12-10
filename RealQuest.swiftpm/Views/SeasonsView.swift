import SwiftUI

struct SeasonsView: View {
    @Environment(GameStore.self) private var store
    @State private var paywallSeason: QuestSeason?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Temalı maceralar gerçek hayatını bir hikâyeye dönüştürür. Her sezonu bitirince özel bir unvan kazanırsın.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ForEach(QuestCatalog.seasons) { season in
                        if store.isUnlocked(season) {
                            NavigationLink(value: season) { SeasonCard(season: season) }
                                .buttonStyle(.plain)
                        } else {
                            Button { paywallSeason = season } label: { SeasonCard(season: season) }
                                .buttonStyle(.plain)
                        }
                    }

                    SectionHeader(title: "Yakında")
                        .padding(.top, 8)

                    ComingSoonCard(symbol: "person.3.fill",
                                   title: "Arkadaş Grupları",
                                   text: "Arkadaşlarınla ortak görevler, takım skorları ve birlikte açılan maceralar.")
                    ComingSoonCard(symbol: "building.2.fill",
                                   title: "Özel Şehir Paketleri",
                                   text: "İstanbul, İzmir, Ankara ve daha fazlası için yerel rehberlerle hazırlanmış görev rotaları.")
                }
                .padding()
                .readableWidth()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Maceralar")
            .navigationDestination(for: QuestSeason.self) { SeasonDetailView(season: $0) }
            .navigationDestination(for: Quest.self) { QuestDetailView(quest: $0) }
            .sheet(item: $paywallSeason) { season in
                PaywallView(season: season)
            }
        }
    }
}

struct SeasonCard: View {
    let season: QuestSeason
    @Environment(GameStore.self) private var store

    var body: some View {
        let unlocked = store.isUnlocked(season)
        let progress = store.progress(of: season)
        let finished = progress.total > 0 && progress.done == progress.total

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: season.symbol)
                    .font(.title.weight(.bold))
                Spacer()
                if !unlocked {
                    Label("Premium", systemImage: "lock.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.25), in: Capsule())
                } else if finished {
                    Label("Tamamlandı", systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.25), in: Capsule())
                }
            }
            Text(season.title)
                .font(.title2.bold())
            Text(season.subtitle)
                .font(.subheadline)
                .opacity(0.9)
                .fixedSize(horizontal: false, vertical: true)
            XPBar(fraction: Double(progress.done) / Double(max(progress.total, 1)), tint: .white, height: 8)
            HStack {
                Text("\(progress.done)/\(progress.total) görev")
                Spacer()
                Label("Unvan: \(season.reward)", systemImage: "rosette")
            }
            .font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(
            LinearGradient(colors: season.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
        )
    }
}

struct SeasonDetailView: View {
    let season: QuestSeason
    @Environment(GameStore.self) private var store

    var body: some View {
        let progress = store.progress(of: season)

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SeasonCard(season: season)

                if progress.done == progress.total {
                    Label("Tebrikler! \"\(season.reward)\" unvanını kazandın.", systemImage: "rosette")
                        .font(.headline)
                        .foregroundStyle(Theme.sunset)
                        .card()
                }

                SectionHeader(title: "Görevler")

                ForEach(season.quests) { quest in
                    NavigationLink(value: quest) {
                        QuestCard(quest: quest, isCompleted: store.isDone(quest))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .readableWidth()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(season.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ComingSoonCard: View {
    let symbol: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(Theme.teal)
                .frame(width: 44, height: 44)
                .background(Theme.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.headline)
                    Text("YAKINDA")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.sunset.opacity(0.2), in: Capsule())
                        .foregroundStyle(Theme.sunset)
                }
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }
}

struct PaywallView: View {
    let season: QuestSeason?
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 54))
                        .foregroundStyle(.white)
                        .frame(width: 110, height: 110)
                        .background(Theme.heroGradient, in: Circle())

                    VStack(spacing: 8) {
                        Text("Gerçek Hayat Premium")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        if let season {
                            Text("\"\(season.title)\" macerası ve daha fazlası Premium ile açılır.")
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        FeatureRow(symbol: "flag.checkered", title: "Premium görev sezonları",
                                   text: "Her ay yeni temalı maceralar ve özel unvanlar.")
                        FeatureRow(symbol: "building.columns.fill", title: "Şehir paketleri",
                                   text: "Yaşadığın şehre özel keşif rotaları.")
                        FeatureRow(symbol: "person.3.fill", title: "Arkadaş grupları",
                                   text: "Arkadaşlarınla ortak görevler ve takım skorları.")
                        FeatureRow(symbol: "book.closed.fill", title: "Genişletilmiş hikâye",
                                   text: "Gezginin hikâyesinde ek bölümler.")
                    }
                    .card()

                    Button {
                        store.unlockPremium()
                        dismiss()
                    } label: {
                        Text("Premium'u Aç")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)

                    Text("Demo sürüm: Gerçek bir ödeme alınmaz. Yayın öncesi StoreKit abonelikleriyle değiştirilecek.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(24)
                .readableWidth(560)
            }
            .background(Color(.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Kapat") { dismiss() }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let symbol: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Theme.teal)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    SeasonsView()
        .environment(GameStore(inMemory: true))
        .environment(LocationManager())
}
