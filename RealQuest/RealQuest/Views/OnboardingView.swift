import SwiftUI

struct OnboardingView: View {
    @Environment(GameStore.self) private var store
    @State private var page = 0
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    private struct Page {
        let symbol: String
        let title: String
        let text: String
    }

    private let pages: [Page] = [
        Page(symbol: "iphone.slash",
             title: "Ekran bağımlılığını oyuna çevir",
             text: "Her gün sana gerçek hayatta yapman için küçük, eğlenceli görevler veriyoruz. Klasik bir yapılacaklar listesi değil."),
        Page(symbol: "map.fill",
             title: "Şehrini keşfet",
             text: "Yeni sokaklar, yeni insanlar, yeni anlar. Tamamladığın keşifler haritanda iz bırakır."),
        Page(symbol: "figure.hiking",
             title: "Karakterin seninle büyür",
             text: "Görevleri bitirdikçe XP kazan, seviye atla ve gezginin hikâyesinin yeni bölümlerini aç."),
    ]

    var body: some View {
        ZStack {
            Theme.heroGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        pageView(pages[index]).tag(index)
                    }
                    nameView.tag(pages.count)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    if page < pages.count {
                        withAnimation { page += 1 }
                    } else {
                        store.finishOnboarding(name: name)
                    }
                } label: {
                    Text(page < pages.count ? "Devam" : "Maceraya Başla")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.white, in: Capsule())
                        .foregroundStyle(Theme.deepTeal)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .foregroundStyle(.white)
        .onChange(of: page) { _, newValue in
            nameFocused = newValue == pages.count
        }
    }

    private func pageView(_ page: Page) -> some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: page.symbol)
                .font(.system(size: 64, weight: .bold))
                .frame(width: 150, height: 150)
                .background(Color.white.opacity(0.18), in: Circle())
            Text(page.title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(page.text)
                .font(.title3)
                .multilineTextAlignment(.center)
                .opacity(0.9)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    private var nameView: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "figure.walk")
                .font(.system(size: 64, weight: .bold))
                .frame(width: 150, height: 150)
                .background(Color.white.opacity(0.18), in: Circle())
            Text("Gezginin adı ne?")
                .font(.largeTitle.bold())
            TextField("", text: $name, prompt: Text("Adın").foregroundStyle(Color.white.opacity(0.6)))
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .textInputAutocapitalization(.words)
                .submitLabel(.go)
                .focused($nameFocused)
                .onSubmit { store.finishOnboarding(name: name) }
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            Text("İstersen boş bırakabilirsin.")
                .font(.footnote)
                .opacity(0.8)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }
}

#Preview {
    OnboardingView()
        .environment(GameStore(inMemory: true))
}
