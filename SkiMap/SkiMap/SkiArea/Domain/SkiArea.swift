import Foundation

// MARK: - Domain Namespace

enum SkiArea {}

// MARK: - Item

extension SkiArea {
    struct Item: Codable, Identifiable {
        var id: String
        var name: String?
        var status: String?
        var activities: [String]
        var websites: [String]
        var wikidataID: String?
        var runConvention: String?
        var latitude: Double
        var longitude: Double
        var places: [Place]
        var sources: [Source]
        var statistics: Statistics?
    }
}

// MARK: - Place

extension SkiArea {
    struct Place: Codable {
        var iso3166_2: String?
        var iso3166_1Alpha2: String?
        var localized: Localized?

        struct Localized: Codable {
            var en: LocalizedInfo?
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
        var id: FlexibleID?
        var type: String?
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
        var maxElevation: Double?
        var minElevation: Double?
        var runs: RunStatistics?
        var lifts: LiftStatistics?
    }

    struct RunStatistics: Codable {
        var byActivity: [String: ActivityRuns]?
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct ActivityRuns: Codable {
        var byDifficulty: [String: DifficultyStats]?
    }

    struct DifficultyStats: Codable {
        var count: Int?
        var lengthInKm: Double?
    }

    struct LiftStatistics: Codable {
        var byType: [String: LiftTypeStats]?
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct LiftTypeStats: Codable {
        var count: Int?
    }
}
