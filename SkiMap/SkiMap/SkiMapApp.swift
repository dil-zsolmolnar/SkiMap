import SwiftUI

@main
struct SkiMapApp: App {
    let mainCoordinator: MainCoordinator

    init() {
        let repository = SkiAreaRepository(filter: .hasWebsite)
        self.mainCoordinator = MainCoordinator(skiAreaRepository: repository)
    }

    var body: some Scene {
        WindowGroup {
            MainFlow(coordinator: mainCoordinator)
        }
    }
}
