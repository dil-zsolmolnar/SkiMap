import MapKit
import SwiftUI

struct SkiAreaMapScreen: View {
    @Bindable var store: SkiAreaMapStore

    var body: some View {
        NavigationStack {
            Map(position: $store.cameraPosition, selection: $store.selectedSkiAreaID) {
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
                .presentationSizing(.form.fitted(horizontal: false, vertical: true))
                .presentationDragIndicator(.visible)
            }
            .navigationTitle("Ski Areas")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $store.searchQuery, prompt: "Search ski areas")
            .searchSuggestions {
                ForEach(store.searchResults) { item in
                    Button {
                        store.focusOnSkiArea(item)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name ?? "")
                                .font(.body)
                            if let location = locationText(for: item) {
                                Text(location)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .onChange(of: store.searchQuery) {
                store.updateSearchResults()
            }
            .task {
                store.load()
            }
        }
    }

    // MARK: - Helpers

    private func locationText(for item: SkiArea.Item) -> String? {
        guard let place = item.places.first,
              let en = place.localized?.en else { return nil }
        return [en.locality, en.region, en.country]
            .compactMap { $0 }
            .joined(separator: ", ")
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
