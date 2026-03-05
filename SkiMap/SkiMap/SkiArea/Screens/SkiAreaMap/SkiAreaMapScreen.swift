import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    var store: SkiAreaMapStore

    var body: some View {
        Map {
            ForEach(store.visibleSkiAreas) { skiArea in
                Marker(
                    skiArea.name ?? "",
                    coordinate: CLLocationCoordinate2D(
                        latitude: skiArea.latitude,
                        longitude: skiArea.longitude
                    )
                )
            }
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            store.updateVisibleRegion(context.region)
        }
        .task {
            store.load()
        }
    }
}
