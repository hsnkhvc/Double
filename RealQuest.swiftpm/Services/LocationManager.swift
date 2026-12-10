import Foundation
import CoreLocation
import Observation

/// Keşif görevlerini haritaya eklemek için tek seferlik konum alır.
@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let manager = CLLocationManager()
    @ObservationIgnored private var authContinuations: [CheckedContinuation<Void, Never>] = []
    @ObservationIgnored private var locationContinuations: [CheckedContinuation<CLLocationCoordinate2D?, Never>] = []

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorizationStatus = manager.authorizationStatus
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }

    /// Gerekirse izin ister, ardından mevcut konumu döndürür (izin yoksa nil).
    @MainActor
    func currentCoordinate() async -> CLLocationCoordinate2D? {
        if authorizationStatus == .notDetermined {
            await withCheckedContinuation { continuation in
                authContinuations.append(continuation)
                manager.requestWhenInUseAuthorization()
            }
        }
        guard isAuthorized else { return nil }
        return await withCheckedContinuation { continuation in
            locationContinuations.append(continuation)
            manager.requestLocation()
        }
    }

    @MainActor
    private func finishLocationRequests(with coordinate: CLLocationCoordinate2D?) {
        let pending = locationContinuations
        locationContinuations.removeAll()
        pending.forEach { $0.resume(returning: coordinate) }
    }

    // MARK: CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            guard status != .notDetermined else { return }
            let pending = self.authContinuations
            self.authContinuations.removeAll()
            pending.forEach { $0.resume() }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let coordinate = locations.last?.coordinate
        Task { @MainActor in self.finishLocationRequests(with: coordinate) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.finishLocationRequests(with: nil) }
    }
}
