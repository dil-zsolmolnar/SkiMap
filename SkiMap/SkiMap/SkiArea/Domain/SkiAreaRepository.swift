import Foundation
import SwiftData

// MARK: - GeoJSON Envelope

private struct GeoJSONFeatureCollection: Decodable {
    var features: [GeoJSONFeature]
}

private struct GeoJSONFeature: Decodable {
    var properties: SkiAreaItem
    var geometry: GeoJSONGeometry
}

private enum GeoJSONGeometry: Decodable {
    case point(longitude: Double, latitude: Double)
    case polygon(coordinates: [[[Double]]])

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
                throw DecodingError.dataCorruptedError(
                    forKey: .coordinates, in: container,
                    debugDescription: "Point coordinates must have at least 2 values"
                )
            }
            self = .point(longitude: coords[0], latitude: coords[1])
        case "Polygon":
            let coords = try container.decode([[[Double]]].self, forKey: .coordinates)
            self = .polygon(coordinates: coords)
        default:
            throw DecodingError.dataCorruptedError(
                forKey: .type, in: container,
                debugDescription: "Unsupported geometry type: \(type)"
            )
        }
    }

    var latitude: Double {
        switch self {
        case .point(_, let latitude):
            return latitude
        case .polygon(let coordinates):
            guard let ring = coordinates.first, !ring.isEmpty else { return 0 }
            return ring.map { $0[1] }.reduce(0, +) / Double(ring.count)
        }
    }

    var longitude: Double {
        switch self {
        case .point(let longitude, _):
            return longitude
        case .polygon(let coordinates):
            guard let ring = coordinates.first, !ring.isEmpty else { return 0 }
            return ring.map { $0[0] }.reduce(0, +) / Double(ring.count)
        }
    }
}

// MARK: - Error

enum SkiAreaImportError: Error {
    case resourceNotFound
}

// MARK: - Repository

@MainActor
@Observable
final class SkiAreaRepository {
    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func importIfNeeded() async throws {
        let context = modelContainer.mainContext
        let count = try context.fetchCount(FetchDescriptor<SkiAreaItem>())
        guard count == 0 else { return }

        let container = modelContainer
        try await Task.detached {
            guard let url = Bundle.main.url(forResource: "ski_areas", withExtension: "geojson") else {
                throw SkiAreaImportError.resourceNotFound
            }

            let data = try Data(contentsOf: url)
            let featureCollection = try JSONDecoder().decode(GeoJSONFeatureCollection.self, from: data)

            let context = ModelContext(container)
            context.autosaveEnabled = false

            for feature in featureCollection.features {
                let item = feature.properties
                item.latitude = feature.geometry.latitude
                item.longitude = feature.geometry.longitude
                context.insert(item)
            }

            try context.save()
        }.value
    }
}
