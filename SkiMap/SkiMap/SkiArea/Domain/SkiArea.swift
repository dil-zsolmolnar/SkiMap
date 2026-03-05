import Foundation

// MARK: - Domain Namespace

enum SkiArea {}

// MARK: - Item

extension SkiArea {
    struct Item: Codable, Identifiable, Sendable {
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

// MARK: - Filter

extension SkiArea {
    struct Filter: Sendable {
        let predicate: @Sendable (Item) -> Bool

        func matches(_ item: Item) -> Bool {
            predicate(item)
        }

        func combined(with other: Filter) -> Filter {
            Filter { item in
                self.matches(item) && other.matches(item)
            }
        }

        static let hasWebsite = Filter { !$0.websites.isEmpty }

        static func all(_ filters: [Filter]) -> Filter {
            filters.dropFirst().reduce(filters[0]) { $0.combined(with: $1) }
        }
    }
}

// MARK: - Place

extension SkiArea {
    struct Place: Codable, Sendable {
        var iso3166_2: String?
        var iso3166_1Alpha2: String?
        var localized: Localized?

        struct Localized: Codable, Sendable {
            var en: LocalizedInfo?
        }

        struct LocalizedInfo: Codable, Sendable {
            var region: String?
            var country: String?
            var locality: String?
        }
    }
}

// MARK: - Source

extension SkiArea {
    struct Source: Codable, Sendable {
        var id: FlexibleID?
        var type: String?
    }

    enum FlexibleID: Codable, Sendable {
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
    struct Statistics: Codable, Sendable {
        var maxElevation: Double?
        var minElevation: Double?
        var runs: RunStatistics?
        var lifts: LiftStatistics?
    }

    struct RunStatistics: Codable, Sendable {
        var byActivity: [String: ActivityRuns]?
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct ActivityRuns: Codable, Sendable {
        var byDifficulty: [String: DifficultyStats]?
    }

    struct DifficultyStats: Codable, Sendable {
        var count: Int?
        var lengthInKm: Double?
    }

    struct LiftStatistics: Codable, Sendable {
        var byType: [String: LiftTypeStats]?
        var maxElevation: Double?
        var minElevation: Double?
    }

    struct LiftTypeStats: Codable, Sendable {
        var count: Int?
    }
}
