import Foundation

@MainActor
@Observable
final class SkiAreaRepository {
    private(set) var skiAreas: [SkiArea.Item] = []

    func loadIfNeeded() async throws {
        guard skiAreas.isEmpty else { return }

        let items = try await Task.detached {
            guard let url = Bundle.main.url(forResource: "ski_areas", withExtension: "json") else {
                throw SkiAreaError.resourceNotFound
            }
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([SkiArea.Item].self, from: data)
        }.value

        skiAreas = items
    }
}

enum SkiAreaError: Error {
    case resourceNotFound
}
