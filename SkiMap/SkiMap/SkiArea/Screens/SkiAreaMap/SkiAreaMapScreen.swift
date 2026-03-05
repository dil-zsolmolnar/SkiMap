import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    @Bindable var store: SkiAreaMapStore

    var body: some View {
        Map(selection: $store.selectedSkiAreaID) {
            ForEach(store.visibleSkiAreas) { skiArea in
                Marker(
                    skiArea.name ?? "",
                    coordinate: CLLocationCoordinate2D(
                        latitude: skiArea.latitude,
                        longitude: skiArea.longitude
                    )
                )
                .tint(store.hasWeather(for: skiArea.id) ? .blue : .red)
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
}
