import SwiftUI

struct XPBar: View {
    var fraction: Double
    var tint: Color = Theme.teal
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(tint.opacity(0.25))
                Capsule()
                    .fill(tint)
                    .frame(width: max(height, geo.size.width * min(max(fraction, 0), 1)))
            }
        }
        .frame(height: height)
        .animation(.spring(), value: fraction)
    }
}

struct CategoryBadge: View {
    let category: QuestCategory

    var body: some View {
        Text(category.title)
            .font(.caption2.bold())
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(category.color.opacity(0.15), in: Capsule())
            .foregroundStyle(category.color)
    }
}

struct InfoChip: View {
    let symbol: String
    let text: String
    var tint: Color = Theme.teal

    var body: some View {
        Label(text, systemImage: symbol)
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(tint.opacity(0.12), in: Capsule())
            .foregroundStyle(tint)
    }
}

struct QuestCard: View {
    let quest: Quest
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: quest.category.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(quest.category.color.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(quest.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .strikethrough(isCompleted, color: .secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    CategoryBadge(category: quest.category)
                    Label("\(quest.xp) XP", systemImage: "sparkles")
                    if let minutes = quest.timerMinutes {
                        Label("\(minutes) dk", systemImage: "timer")
                    }
                    if quest.tracksLocation {
                        Image(systemName: "mappin.and.ellipse")
                    }
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .labelStyle(.titleAndIcon)
            }

            Spacer(minLength: 0)

            Image(systemName: isCompleted ? "checkmark.circle.fill" : "chevron.right")
                .font(isCompleted ? Font.title2 : Font.footnote.weight(.bold))
                .foregroundStyle(isCompleted ? Color.green : Color.secondary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .opacity(isCompleted ? 0.75 : 1)
        .contentShape(Rectangle())
    }
}

/// Fotoğrafı verilen yükseklikte, kırpılmış ve köşeleri yuvarlatılmış gösterir.
struct PhotoThumbnail: View {
    let image: UIImage
    var height: CGFloat = 200

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel("Görev fotoğrafı")
    }
}

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.title2.bold())
            Spacer()
            if let trailing {
                Text(trailing).font(.subheadline.weight(.semibold)).foregroundStyle(.secondary)
            }
        }
    }
}

struct CardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

extension View {
    func card() -> some View { modifier(CardBackground()) }
}

extension View {
    /// iPad'de içeriği okunabilir genişlikte ortalar.
    func readableWidth(_ maxWidth: CGFloat = 720) -> some View {
        frame(maxWidth: maxWidth).frame(maxWidth: .infinity)
    }
}
