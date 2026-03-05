import Foundation
import SwiftData

// MARK: - Domain Namespace

enum SkiArea {}

// MARK: - SwiftData Model

@Model
final class SkiAreaItem {
    @Attribute(.unique) var id: String
    var name: String?
    var status: String
    var activities: [String]
    var websites: [String]
    var latitude: Double
    var longitude: Double
    var wikidataID: String?
    var runConvention: String?
    var places: [SkiArea.Place]
    var sources: [SkiArea.Source]
    var statistics: SkiArea.Statistics?

    init(
        id: String,
        name: String? = nil,
        status: String,
        activities: [String] = [],
        websites: [String] = [],
        latitude: Double = 0,
        longitude: Double = 0,
        wikidataID: String? = nil,
        runConvention: String? = nil,
        places: [SkiArea.Place] = [],
        sources: [SkiArea.Source] = [],
        statistics: SkiArea.Statistics? = nil
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.activities = activities
        self.websites = websites
        self.latitude = latitude
        self.longitude = longitude
        self.wikidataID = wikidataID
        self.runConvention = runConvention
        self.places = places
        self.sources = sources
        self.statistics = statistics
    }
}

// MARK: - Decodable (from GeoJSON properties)

extension SkiAreaItem: Decodable {
    enum CodingKeys: String, CodingKey {
        case id, name, status, activities, websites
        case wikidataID, runConvention, places, sources, statistics
    }

    convenience init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(String.self, forKey: .id),
            name: try container.decodeIfPresent(String.self, forKey: .name),
            status: try container.decode(String.self, forKey: .status),
            activities: try container.decodeIfPresent([String].self, forKey: .activities) ?? [],
            websites: try container.decodeIfPresent([String].self, forKey: .websites) ?? [],
            wikidataID: try container.decodeIfPresent(String.self, forKey: .wikidataID),
            runConvention: try container.decodeIfPresent(String.self, forKey: .runConvention),
            places: try container.decodeIfPresent([SkiArea.Place].self, forKey: .places) ?? [],
            sources: try container.decodeIfPresent([SkiArea.Source].self, forKey: .sources) ?? [],
            statistics: try container.decodeIfPresent(SkiArea.Statistics.self, forKey: .statistics)
        )
    }
}

// MARK: - Place

extension SkiArea {
    struct Place: Codable {
        var iso3166_2: String
        var iso3166_1Alpha2: String
        var localized: Localized

        struct Localized: Codable {
            var en: LocalizedInfo
        }

        struct LocalizedInfo: Codable {
            var region: String?
            var country: String?
            var locality: String?
        }
    }
}

// MARK: - Source

extension SkiArea {
    struct Source: Codable {
        var id: FlexibleID
        var type: String
    }

    enum FlexibleID: Codable {
        case int(Int)
        case string(String)

        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let intValue = try? container.decode(Int.self) {
                self = .int(intValue)
            } else {
                self = .string(try container.decode(String.self))
            }
        }

        func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            switch self {
            case .int(let value): try container.encode(value)
            case .string(let value): try container.encode(value)
            }
        }
    }
}

// MARK: - Statistics

extension SkiArea {
    struct Statistics: Codable {
        var runs: RunStatistics?
        var lifts: LiftStatistics?
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct RunStatistics: Codable {
        var byActivity: [String: ActivityRuns]
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct ActivityRuns: Codable {
        var byDifficulty: [String: DifficultyStats]
    }

    struct DifficultyStats: Codable {
        var count: Int
        var lengthInKm: Double
        var maxElevation: Double?
        var minElevation: Double?
        var snowmakingLengthInKm: Double?
        var snowfarmingLengthInKm: Double?
        var combinedElevationChange: Double?
    }

    struct LiftStatistics: Codable {
        var byType: [String: LiftTypeStats]
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct LiftTypeStats: Codable {
        var count: Int
        var lengthInKm: Double
        var maxElevation: Double?
        var minElevation: Double?
        var combinedElevationChange: Double?
    }
}
