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
                .tag(skiArea.id)
            }
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            store.updateVisibleRegion(context.region)
        }
        .sheet(item: Binding(
            get: { store.selectedSkiArea },
            set: { _ in store.selectedSkiAreaID = nil }
        )) { skiArea in
            SkiAreaCardView(skiArea: skiArea)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .task {
            store.load()
        }
    }
}
