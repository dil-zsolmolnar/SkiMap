import Foundation

@MainActor
@Observable
final class MainCoordinator {
    enum Tab {
        case map
        case list
    }

    var selectedTab: Tab = .map

    private(set) var skiAreaRepository: SkiAreaRepository
    private let weatherRepository: WeatherRepository

    @ObservationIgnored
    lazy var skiAreaMapStore: SkiAreaMapStore = {
        SkiAreaMapStore(repository: skiAreaRepository, weatherRepository: weatherRepository)
    }()

    init(skiAreaRepository: SkiAreaRepository, weatherRepository: WeatherRepository) {
        self.skiAreaRepository = skiAreaRepository
        self.weatherRepository = weatherRepository
    }

    var isDataLoaded: Bool {
        skiAreaRepository.isLoaded
    }

    func loadData() async {
        do {
            try await skiAreaRepository.loadIfNeeded()
        } catch {
            print("Ski area load failed: \(error)")
        }
    }
}
