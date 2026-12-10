import SwiftUI
import MapKit

struct JourneyMapView: View {
    @Environment(GameStore.self) private var store
    @State private var position: MapCameraPosition = .automatic

    private struct Pin: Identifiable {
        let id: UUID
        let title: String
        let coordinate: CLLocationCoordinate2D
        let category: QuestCategory
    }

    private var pins: [Pin] {
        store.mappedCompletions.compactMap { record in
            guard let coordinate = record.coordinate,
                  let quest = QuestCatalog.quest(withID: record.questID) else { return nil }
            return Pin(id: record.id, title: quest.title, coordinate: coordinate, category: quest.category)
        }
    }

    var body: some View {
        let mapPins = pins

        NavigationStack {
            Map(position: $position) {
                UserAnnotation()
                ForEach(mapPins) { pin in
                    Annotation(pin.title, coordinate: pin.coordinate) {
                        Image(systemName: pin.category.symbol)
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(pin.category.color, in: Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            .shadow(radius: 3)
                    }
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .overlay(alignment: .bottom) {
                if mapPins.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "map")
                            .font(.largeTitle)
                            .foregroundStyle(Theme.teal)
                        Text("Haritan henüz boş")
                            .font(.headline)
                        Text("Konum işaretli keşif görevlerini tamamladığında anıların burada iz bırakır.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(20)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding()
                } else {
                    Label("\(mapPins.count) keşif noktası", systemImage: "mappin.and.ellipse")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.bottom, 12)
                }
            }
            .navigationTitle("Harita")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

#Preview {
    JourneyMapView()
        .environment(GameStore(inMemory: true))
}
