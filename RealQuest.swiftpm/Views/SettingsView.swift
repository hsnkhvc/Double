import SwiftUI

struct SettingsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Profil") {
                    TextField("Adın", text: Binding(
                        get: { store.state.playerName },
                        set: { store.setName($0) }
                    ))
                    .textInputAutocapitalization(.words)
                }

                Section {
                    Toggle("Günlük hatırlatıcı", isOn: Binding(
                        get: { store.state.remindersEnabled },
                        set: { store.setReminders(enabled: $0) }
                    ))
                    if store.state.remindersEnabled {
                        Picker("Saat", selection: Binding(
                            get: { store.state.reminderHour },
                            set: { store.setReminderHour($0) }
                        )) {
                            ForEach(6..<23, id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }
                    }
                } header: {
                    Text("Bildirimler")
                } footer: {
                    Text("Her gün seçtiğin saatte yeni görevlerin hazır olduğunu hatırlatırız.")
                }

                Section("Premium") {
                    if store.state.isPremium {
                        Label("Premium aktif", systemImage: "crown.fill")
                            .foregroundStyle(Theme.sunset)
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            Label("Premium'a göz at", systemImage: "crown")
                        }
                    }
                }

                Section {
                    Button("Tüm ilerlemeyi sıfırla", role: .destructive) {
                        confirmReset = true
                    }
                } footer: {
                    Text("Görevler, XP, notlar ve harita anıları silinir.")
                }
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Bitti") { dismiss() }
                }
            }
            .confirmationDialog("Tüm ilerleme silinsin mi?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Sıfırla", role: .destructive) {
                    store.resetAll()
                    dismiss()
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text("Bu işlem geri alınamaz.")
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView(season: nil)
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(GameStore(inMemory: true))
}
