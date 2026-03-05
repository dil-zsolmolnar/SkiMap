import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    @Bindable var store: SkiAreaMapStore

    var body: some View {
        Map(selection: $store.selectedSkiAreaID) {
            ForEach(store.visibleSkiAreas) { skiArea in
                Marker(
                    skiArea.name ?? "",
                    systemImage: "mountain.2.fill",
                    coordinate: CLLocationCoordinate2D(
                        latitude: skiArea.latitude,
                        longitude: skiArea.longitude
                    )
                )
                .tint(markerColor(for: skiArea.id))
                .tag(skiArea.id)
            }
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            store.updateVisibleRegion(context.region)
            Task {
                await store.fetchWeatherForVisibleAreas()
            }
        }
        .sheet(item: Binding(
            get: { store.selectedSkiArea },
            set: { _ in store.selectedSkiAreaID = nil }
        )) { skiArea in
            SkiAreaCardView(
                skiArea: skiArea,
                weather: store.weather(for: skiArea.id)
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .task {
            store.load()
        }
    }

    private static let noSnowColor = Color(.darkGray)
    private static let fullSnowColor = Color.blue

    private func markerColor(for skiAreaID: String) -> Color {
        guard let weather = store.weather(for: skiAreaID) else {
            return Self.noSnowColor
        }
        return Self.noSnowColor.mix(with: Self.fullSnowColor, by: weather.snowDepthFraction)
    }
}
