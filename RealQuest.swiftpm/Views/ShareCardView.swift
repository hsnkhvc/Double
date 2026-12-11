import SwiftUI

/// Tamamlanan görev için paylaşılabilir görsel kart (4:5).
/// `ImageRenderer` ile 3 kat ölçekte çizilir: 1080×1350 piksel.
struct ShareCardView: View {
    let celebration: Celebration
    let playerName: String
    var photo: UIImage? = nil

    static let size = CGSize(width: 360, height: 450)

    private var quest: Quest { celebration.quest }

    var body: some View {
        ZStack {
            background

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                    Text("GERÇEK HAYAT GÖREVLERİ")
                        .tracking(1.2)
                }
                .font(.system(size: 11, weight: .heavy))
                .opacity(0.9)

                Spacer(minLength: 0)

                Label(quest.category.title, systemImage: quest.category.symbol)
                    .font(.system(size: 13, weight: .bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.22), in: Capsule())

                Text(quest.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .lineLimit(5)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)

                HStack(spacing: 10) {
                    statPill(symbol: "checkmark.seal.fill", text: "Tamamlandı")
                    statPill(symbol: "sparkles", text: "+\(celebration.xp) XP")
                    if celebration.streak > 1 {
                        statPill(symbol: "flame.fill", text: "\(celebration.streak) gün")
                    }
                }
                .padding(.top, 16)

                Text("\(playerName) · \(Date.now.formatted(date: .long, time: .omitted))")
                    .font(.system(size: 12, weight: .semibold))
                    .opacity(0.85)
                    .padding(.top, 14)
            }
            .foregroundStyle(.white)
            .padding(26)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipped()
    }

    @ViewBuilder
    private var background: some View {
        if let photo {
            Color.black
                .overlay {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                }
                .overlay {
                    LinearGradient(colors: [.black.opacity(0.35), .clear, .black.opacity(0.8)],
                                   startPoint: .top, endPoint: .bottom)
                }
        } else {
            LinearGradient(colors: [quest.category.color, quest.category.color.opacity(0.8), Theme.plum],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: quest.category.symbol)
                        .font(.system(size: 180, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.12))
                        .offset(x: 40, y: 40)
                }
        }
    }

    private func statPill(symbol: String, text: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.system(size: 12, weight: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.18), in: Capsule())
    }
}

#Preview {
    ShareCardView(
        celebration: Celebration(quest: QuestCatalog.daily[0], xp: 40, newLevel: nil, streak: 5),
        playerName: "Gezgin"
    )
}
