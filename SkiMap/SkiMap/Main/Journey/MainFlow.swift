import SwiftUI

struct MainFlow: View {
    @Bindable var coordinator: MainCoordinator

    var body: some View {
        Group {
            if coordinator.isDataLoaded {
                TabView(selection: $coordinator.selectedTab) {
                    Tab("Map", systemImage: "map", value: MainCoordinator.Tab.map) {
                        SkiAreaMapScreen(store: coordinator.skiAreaMapStore)
                    }
                    Tab("List", systemImage: "list.bullet", value: MainCoordinator.Tab.list) {
                        SkiAreaListScreen()
                    }
                }
            } else {
                ProgressView()
            }
        }
        .task {
            await coordinator.loadData()
        }
    }
}
