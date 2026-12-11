import SwiftUI
import CoreLocation
import PhotosUI

struct QuestDetailView: View {
    let quest: Quest

    @Environment(GameStore.self) private var store
    @Environment(LocationManager.self) private var location
    @Environment(\.dismiss) private var dismiss

    @State private var note = ""
    @State private var saveLocation = true
    @State private var isCompleting = false
    @State private var celebration: Celebration?
    @State private var photo: UIImage?
    @State private var photoItem: PhotosPickerItem?
    @State private var showCamera = false

    private var isDone: Bool { store.isDone(quest) }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                hero
                chips

                if isDone {
                    doneSection
                } else {
                    if quest.timerMinutes != nil {
                        TimerSection(quest: quest)
                    }
                    journalSection
                    actionSection
                }
            }
            .padding()
            .readableWidth()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(quest.category.title)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .sheet(item: $celebration, onDismiss: { dismiss() }) { item in
            CelebrationView(celebration: item, playerName: store.displayName)
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraPicker { image in photo = image }
                .ignoresSafeArea()
        }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    photo = image
                }
            }
        }
    }

    // MARK: Bölümler

    private var hero: some View {
        VStack(spacing: 14) {
            Image(systemName: quest.category.symbol)
                .font(.system(size: 42, weight: .bold))
                .frame(width: 90, height: 90)
                .background(Color.white.opacity(0.2), in: Circle())
            Text(quest.title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(quest.detail)
                .multilineTextAlignment(.center)
                .opacity(0.92)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [quest.category.color, quest.category.color.opacity(0.75), Theme.plum],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                InfoChip(symbol: "sparkles", text: "\(quest.xp) XP", tint: quest.category.color)
                InfoChip(symbol: "arrow.up.forward", text: "+\(quest.category.attributeName)", tint: quest.category.color)
                if let minutes = quest.timerMinutes {
                    InfoChip(symbol: "timer", text: "\(minutes) dk", tint: quest.category.color)
                }
                if quest.tracksLocation {
                    InfoChip(symbol: "mappin.and.ellipse", text: "Haritaya eklenir", tint: quest.category.color)
                }
                if let seasonID = quest.seasonID, let season = QuestCatalog.season(withID: seasonID) {
                    InfoChip(symbol: season.symbol, text: season.title, tint: quest.category.color)
                }
            }
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Anı Defteri", systemImage: "book.closed.fill")
                .font(.headline)
            TextField("Bu an nasıldı? Birkaç kelime yaz (isteğe bağlı)", text: $note, axis: .vertical)
                .lineLimit(3...6)
                .padding(12)
                .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            photoSection
            if quest.tracksLocation {
                Toggle(isOn: $saveLocation) {
                    Label("Konumu haritama ekle", systemImage: "mappin.and.ellipse")
                }
                .tint(quest.category.color)
            }
        }
        .card()
    }

    @ViewBuilder
    private var photoSection: some View {
        if let photo {
            PhotoThumbnail(image: photo, height: 200)
                .overlay(alignment: .topTrailing) {
                    Button {
                        self.photo = nil
                        photoItem = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, .black.opacity(0.55))
                    }
                    .padding(8)
                    .accessibilityLabel("Fotoğrafı kaldır")
                }
        } else {
            HStack(spacing: 10) {
                if CameraPicker.isAvailable {
                    Button { showCamera = true } label: {
                        Label("Fotoğraf çek", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity)
                    }
                }
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Label("Galeriden seç", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
            }
            .font(.subheadline.weight(.medium))
            .buttonStyle(.bordered)
            .buttonBorderShape(.roundedRectangle(radius: 12))
            .tint(quest.category.color)
        }
    }

    private var actionSection: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let ready = isReady(at: context.date)
            VStack(spacing: 12) {
                Button(action: complete) {
                    HStack {
                        if isCompleting {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "checkmark.seal.fill")
                        }
                        Text("Görevi Tamamla")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.roundedRectangle(radius: 18))
                .tint(quest.category.color)
                .disabled(!ready || isCompleting)

                if !ready {
                    Text("Tamamlamak için önce zamanlayıcıyı bitir.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if store.canReroll(quest) {
                    Button {
                        store.reroll(quest)
                        dismiss()
                    } label: {
                        Label("Başka bir görev ver (\(store.rerollsLeft) hak)", systemImage: "arrow.triangle.2.circlepath")
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private var doneSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text(quest.seasonID == nil ? "Bu görevi bugün tamamladın!" : "Bu görevi tamamladın!")
                .font(.headline)
            if let record = store.latestRecord(for: quest) {
                if let fileName = record.photoFileName, let image = PhotoStore.image(named: fileName) {
                    PhotoThumbnail(image: image, height: 220)
                }
                Text(record.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let note = record.note {
                    Text("“\(note)”")
                        .italic()
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .card()
    }

    // MARK: Mantık

    private func isReady(at date: Date) -> Bool {
        guard quest.timerMinutes != nil else { return true }
        guard let timer = store.timer(for: quest) else { return false }
        return timer.endDate <= date
    }

    private func complete() {
        isCompleting = true
        Task {
            var coordinate: CLLocationCoordinate2D?
            if quest.tracksLocation && saveLocation {
                coordinate = await location.currentCoordinate()
            }
            let result = store.complete(quest, note: note, coordinate: coordinate, photo: photo)
            isCompleting = false
            celebration = result
        }
    }
}

// MARK: - Zamanlayıcı

struct TimerSection: View {
    let quest: Quest
    @Environment(GameStore.self) private var store

    var body: some View {
        let minutes = quest.timerMinutes ?? 0

        VStack(spacing: 16) {
            if let timer = store.timer(for: quest) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let total = Double(minutes * 60)
                    let remaining = max(0, timer.endDate.timeIntervalSince(context.date))
                    let fraction = total > 0 ? 1 - remaining / total : 1

                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .stroke(quest.category.color.opacity(0.2), lineWidth: 14)
                            Circle()
                                .trim(from: 0, to: fraction)
                                .stroke(quest.category.color, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1), value: fraction)
                            VStack(spacing: 4) {
                                Text(TimeFormat.clock(remaining))
                                    .font(.system(size: 38, weight: .bold, design: .rounded).monospacedDigit())
                                Text(remaining > 0 ? "Telefonu bırak, hayatı yaşa" : "Harika! Süre doldu")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(width: 210, height: 210)

                        if remaining > 0 {
                            Button("Vazgeç", role: .destructive) { store.cancelTimer() }
                                .font(.subheadline)
                        }
                    }
                }
            } else if let other = store.state.activeTimer,
                      let otherQuest = QuestCatalog.quest(withID: other.questID) {
                Image(systemName: "hourglass")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("Şu anda \"\(otherQuest.title)\" görevinin zamanlayıcısı çalışıyor.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                Button("O zamanlayıcıyı iptal et", role: .destructive) { store.cancelTimer() }
                    .font(.subheadline)
            } else {
                Image(systemName: "timer")
                    .font(.largeTitle)
                    .foregroundStyle(quest.category.color)
                Text("\(minutes) dakikalık görev")
                    .font(.headline)
                Text("Zamanlayıcıyı başlat ve telefonu bir kenara koy. Süre dolunca bildirim alacaksın.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button {
                    store.startTimer(for: quest)
                } label: {
                    Label("Zamanlayıcıyı Başlat", systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.roundedRectangle(radius: 14))
                .tint(quest.category.color)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

// MARK: - Kutlama

struct CelebrationView: View {
    let celebration: Celebration
    let playerName: String
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false
    @State private var shareImage: Image?

    private var shareText: String {
        "Bugün \"\(celebration.quest.title)\" görevini gerçek hayatta tamamladım! 🌟 #GerçekHayatGörevleri"
    }

    private var leveledUp: Bool { celebration.newLevel != nil }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: leveledUp ? "crown.fill" : "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(leveledUp ? Theme.sunset : Theme.teal)
                .scaleEffect(appeared ? 1 : 0.3)
                .symbolEffect(.bounce, value: appeared)

            Text(leveledUp ? "Seviye Atladın!" : "Görev Tamamlandı!")
                .font(.title.bold())

            Text("+\(celebration.xp) XP · +1 \(celebration.quest.category.attributeName)")
                .font(.title3.bold())
                .foregroundStyle(celebration.quest.category.color)

            if let level = celebration.newLevel {
                Text("Artık Seviye \(level): \(Rank.forLevel(level).title). Karakter sekmesinde yeni hikâye bölümlerine göz at.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            if celebration.streak > 1 {
                Label("\(celebration.streak) günlük seri!", systemImage: "flame.fill")
                    .font(.headline)
                    .foregroundStyle(Theme.coral)
            }

            HStack(spacing: 12) {
                Group {
                    if let shareImage {
                        ShareLink(item: shareImage,
                                  message: Text(shareText),
                                  preview: SharePreview(celebration.quest.title, image: shareImage)) {
                            Label("Paylaş", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                    } else {
                        ShareLink(item: shareText) {
                            Label("Paylaş", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
                .buttonStyle(.bordered)

                Button {
                    dismiss()
                } label: {
                    Text("Devam").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
            .padding(.top, 8)
        }
        .padding(28)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { appeared = true }
        }
        .task { renderShareCard() }
    }

    /// Paylaşım kartını görsele çevirir (1080×1350 piksel).
    private func renderShareCard() {
        let photo = celebration.photoFileName.flatMap(PhotoStore.image(named:))
        let renderer = ImageRenderer(content: ShareCardView(celebration: celebration, playerName: playerName, photo: photo))
        renderer.scale = 3
        if let uiImage = renderer.uiImage {
            shareImage = Image(uiImage: uiImage)
        }
    }
}

#Preview {
    NavigationStack {
        QuestDetailView(quest: QuestCatalog.daily[16])
    }
    .environment(GameStore(inMemory: true))
    .environment(LocationManager())
}
