import Foundation

// MARK: - Repository

@MainActor
@Observable
final class SkiAreaRepository {
    private(set) var skiAreas: [SkiArea.Item] = []
    private(set) var isLoaded = false

    private let filter: SkiArea.Filter

    init(filter: SkiArea.Filter) {
        self.filter = filter
    }

    func loadIfNeeded() async throws {
        guard !isLoaded else { return }
        let all = try await SkiAreaLoader().load()
        skiAreas = all.filter(filter.matches)
        isLoaded = true
    }
}

// MARK: - Loader

private actor SkiAreaLoader {
    func load() throws -> [SkiArea.Item] {
        guard let url = Bundle.main.url(forResource: "ski_areas", withExtension: "json") else {
            throw SkiAreaError.resourceNotFound
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([SkiArea.Item].self, from: data)
    }
}

// MARK: - Error

enum SkiAreaError: Error {
    case resourceNotFound
}
