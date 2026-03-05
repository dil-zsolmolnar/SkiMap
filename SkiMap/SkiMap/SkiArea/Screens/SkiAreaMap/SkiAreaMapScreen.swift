import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    @Bindable var store: SkiAreaMapStore

    var body: some View {
        Map(selection: $store.selectedSkiAreaID) {
            ForEach(store.visibleSkiAreas) { skiArea in
                Annotation(
                    skiArea.name ?? "",
                    coordinate: CLLocationCoordinate2D(
                        latitude: skiArea.latitude,
                        longitude: skiArea.longitude
                    )
                ) {
                    SnowDepthMarker(
                        fraction: store.weather(for: skiArea.id)?.snowDepthFraction
                    )
                    .tag(skiArea.id)
                }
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

// MARK: - Snow Depth Marker

private struct SnowDepthMarker: View {
    static let size: CGFloat = 32

    var fraction: Double?

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(.darkGray))

            if let fraction {
                Circle()
                    .fill(.blue)
                    .clipShape(BottomFill(fraction: fraction))
            }

            Image(systemName: "mountain.2.fill")
                .font(.system(size: 14))
                .foregroundStyle(.white)
        }
        .frame(width: Self.size, height: Self.size)
    }
}

private struct BottomFill: Shape {
    var fraction: Double

    func path(in rect: CGRect) -> Path {
        let fillHeight = rect.height * fraction
        return Path(
            CGRect(
                x: rect.minX,
                y: rect.maxY - fillHeight,
                width: rect.width,
                height: fillHeight
            )
        )
    }
}
