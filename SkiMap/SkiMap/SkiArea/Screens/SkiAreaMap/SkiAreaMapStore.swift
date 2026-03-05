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
    private let weatherRepository: WeatherRepository

    init(repository: SkiAreaRepository, weatherRepository: WeatherRepository) {
        self.repository = repository
        self.weatherRepository = weatherRepository
    }

    var selectedSkiArea: SkiArea.Item? {
        guard let id = selectedSkiAreaID else { return nil }
        return allSkiAreas.first { $0.id == id }
    }

    func hasWeather(for skiAreaID: String) -> Bool {
        weatherRepository.hasWeather(for: skiAreaID)
    }

    func weather(for skiAreaID: String) -> SkiArea.Weather? {
        weatherRepository.weather(for: skiAreaID)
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

    private static let maxWeatherFetchCount = 20

    func fetchWeatherForVisibleAreas() async {
        guard visibleSkiAreas.count <= Self.maxWeatherFetchCount else { return }

        await withTaskGroup(of: Void.self) { group in
            for skiArea in visibleSkiAreas where !weatherRepository.hasWeather(for: skiArea.id) {
                group.addTask { @MainActor in
                    await self.weatherRepository.fetchWeather(for: skiArea)
                }
            }
        }
    }
}
