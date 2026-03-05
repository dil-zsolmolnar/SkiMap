import Foundation
import MapKit

@MainActor
@Observable
final class SkiAreaMapStore {
    private static let maxVisibleAnnotations = 200

    private(set) var visibleSkiAreas: [SkiArea.Item] = []
    var selectedSkiAreaID: String?
    private var allSkiAreas: [SkiArea.Item] = []

    private let repository: SkiAreaRepository

    init(repository: SkiAreaRepository) {
        self.repository = repository
    }

    var selectedSkiArea: SkiArea.Item? {
        guard let id = selectedSkiAreaID else { return nil }
        return allSkiAreas.first { $0.id == id }
    }

    func load() {
        allSkiAreas = repository.skiAreas
    }

    func updateVisibleRegion(_ region: MKCoordinateRegion) {
        let center = region.center
        let span = region.span

        let minLat = center.latitude - span.latitudeDelta / 2
        let maxLat = center.latitude + span.latitudeDelta / 2
        let minLon = center.longitude - span.longitudeDelta / 2
        let maxLon = center.longitude + span.longitudeDelta / 2

        let filtered = allSkiAreas.lazy.filter { item in
            item.latitude >= minLat && item.latitude <= maxLat
                && item.longitude >= minLon && item.longitude <= maxLon
        }

        visibleSkiAreas = Array(filtered.prefix(Self.maxVisibleAnnotations))
    }
}
