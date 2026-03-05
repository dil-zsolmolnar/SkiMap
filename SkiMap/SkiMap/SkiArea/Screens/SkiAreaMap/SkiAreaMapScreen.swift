import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    var store: SkiAreaMapStore

    var body: some View {
        Map {
            ForEach(store.skiAreas) { skiArea in
                Marker(
                    skiArea.name ?? "",
                    coordinate: CLLocationCoordinate2D(
                        latitude: skiArea.latitude,
                        longitude: skiArea.longitude
                    )
                )
            }
        }
        .task {
            store.load()
        }
    }
}
