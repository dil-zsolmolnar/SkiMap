import SwiftUI

@main
struct SkiMapApp: App {
    let mainCoordinator: MainCoordinator

    init() {
        let repository = SkiAreaRepository(filter: .hasWebsite)
        let weatherRepository = WeatherRepository()
        self.mainCoordinator = MainCoordinator(
            skiAreaRepository: repository,
            weatherRepository: weatherRepository
        )
    }

    var body: some Scene {
        WindowGroup {
            MainFlow(coordinator: mainCoordinator)
        }
    }
}
