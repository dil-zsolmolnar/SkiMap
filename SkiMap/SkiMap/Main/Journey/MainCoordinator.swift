import Foundation

@MainActor
@Observable
final class MainCoordinator {
    enum Tab {
        case map
        case list
    }

    var selectedTab: Tab = .map
    private(set) var isDataLoaded = false

    private let skiAreaRepository: SkiAreaRepository

    @ObservationIgnored
    lazy var skiAreaMapStore: SkiAreaMapStore = {
        SkiAreaMapStore(repository: skiAreaRepository)
    }()

    init(skiAreaRepository: SkiAreaRepository) {
        self.skiAreaRepository = skiAreaRepository
    }

    func loadData() async {
        do {
            try await skiAreaRepository.loadIfNeeded()
        } catch {
            print("Ski area load failed: \(error)")
        }
        isDataLoaded = true
    }
}
