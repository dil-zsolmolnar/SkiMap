import Foundation

// MARK: - GeoJSON DTOs

private struct GeoJSONFeatureCollection: Decodable {
    var features: [GeoJSONFeature]
}

private struct GeoJSONFeature: Decodable {
    var properties: GeoJSONProperties
    var geometry: GeoJSONGeometry
}

private struct GeoJSONProperties: Decodable {
    var id: String
    var name: String?
    var status: String?
    var activities: [String]?
    var websites: [String]?
    var wikidataID: String?
    var runConvention: String?
    var places: [SkiArea.Place]?
    var sources: [SkiArea.Source]?
    var statistics: SkiArea.Statistics?
}

private struct GeoJSONGeometry: Decodable {
    var latitude: Double
    var longitude: Double

    private enum CodingKeys: String, CodingKey {
        case type, coordinates
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "Point":
            let coords = try container.decode([Double].self, forKey: .coordinates)
            guard coords.count >= 2 else {
                latitude = 0; longitude = 0; return
            }
            longitude = coords[0]
            latitude = coords[1]

        case "Polygon":
            let coords = try container.decode([[[Double]]].self, forKey: .coordinates)
            let ring = coords.first ?? []
            guard !ring.isEmpty else {
                latitude = 0; longitude = 0; return
            }
            latitude = ring.map { $0[1] }.reduce(0, +) / Double(ring.count)
            longitude = ring.map { $0[0] }.reduce(0, +) / Double(ring.count)

        case "MultiPolygon":
            let coords = try container.decode([[[[Double]]]].self, forKey: .coordinates)
            let allPoints = coords.compactMap(\.first).flatMap { $0 }
            guard !allPoints.isEmpty else {
                latitude = 0; longitude = 0; return
            }
            latitude = allPoints.map { $0[1] }.reduce(0, +) / Double(allPoints.count)
            longitude = allPoints.map { $0[0] }.reduce(0, +) / Double(allPoints.count)

        default:
            latitude = 0; longitude = 0
        }
    }
}

// MARK: - Repository

@MainActor
@Observable
final class SkiAreaRepository {
    private(set) var skiAreas: [SkiArea.Item] = []

    func loadIfNeeded() async throws {
        guard skiAreas.isEmpty else { return }

        let items = try await Task.detached {
            guard let url = Bundle.main.url(forResource: "ski_areas", withExtension: "geojson") else {
                throw SkiAreaError.resourceNotFound
            }
            let data = try Data(contentsOf: url)
            let collection = try JSONDecoder().decode(GeoJSONFeatureCollection.self, from: data)
            return collection.features.map(Self.map)
        }.value

        skiAreas = items
    }

    private static func map(_ feature: GeoJSONFeature) -> SkiArea.Item {
        let props = feature.properties
        return SkiArea.Item(
            id: props.id,
            name: props.name,
            status: props.status,
            activities: props.activities ?? [],
            websites: props.websites ?? [],
            wikidataID: props.wikidataID,
            runConvention: props.runConvention,
            latitude: feature.geometry.latitude,
            longitude: feature.geometry.longitude,
            places: props.places ?? [],
            sources: props.sources ?? [],
            statistics: props.statistics
        )
    }
}

// MARK: - Error

enum SkiAreaError: Error {
    case resourceNotFound
}
